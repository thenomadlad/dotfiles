-- Keep `mod name;` declarations in sync with .rs files, and expand a skeleton in new bevy files.
-- A new empty buffer is caught natively (BufNewFile/BufReadPost). nvim has no create/delete/rename
-- events, so each crate's src/ is watched on disk: neo-tree, a shell, git or an agent all land there.
local M = {}

-- the plugin() stub is a choice: <C-j> swaps it for nothing, <Tab> keeps it
local function expand_bevy_skeleton()
  local ls = require "luasnip"
  local sn, t, i, c = ls.snippet_node, ls.text_node, ls.insert_node, ls.choice_node
  ls.snip_expand(ls.snippet("", {
    t { "use bevy::prelude::*;", "", "" },
    c(1, {
      sn(nil, { t { "pub(super) fn plugin(app: &mut App) {", "    app." }, i(1, "add_systems(Update, system)"), t { ";", "}" } }),
      t "",
    }),
  }))
end

local function mod_decl(line)
  return line:match "^%s*mod%s+([%w_]+)%s*[;{]" or line:match "^%s*pub[^=]-%smod%s+([%w_]+)%s*[;{]"
end

local function find_cargo(dir) return vim.fs.find("Cargo.toml", { upward = true, path = dir })[1] end

-- the module a path stands for, as (dir it is declared from, name); path may already be gone,
-- so anything not ending in .rs is taken as a directory
local function module_of(path)
  path = vim.fs.normalize(vim.fn.fnamemodify(path, ":p")):gsub("/$", "")
  local dir, name = vim.fs.dirname(path), vim.fs.basename(path)
  if name:match "%.rs$" then
    name = name:sub(1, -4)
    if name == "mod" then dir, name = vim.fs.dirname(dir), vim.fs.basename(dir) end
  end
  if name:match "^[%a_][%w_]*$" then return dir, name end
end

local function module_exists(dir, name)
  return vim.fn.filereadable(dir .. "/" .. name .. ".rs") == 1 or vim.fn.filereadable(dir .. "/" .. name .. "/mod.rs") == 1
end

-- the file that must declare module `name` living in `dir`
local function parent_of(dir, name)
  local cargo = find_cargo(dir)
  if not cargo then return end
  local src = vim.fs.dirname(cargo) .. "/src"
  if not vim.startswith(dir .. "/", src .. "/") or vim.startswith(dir .. "/", src .. "/bin/") then return end
  if dir == src and (name == "lib" or name == "main") then return end

  local candidates = dir == src and { src .. "/lib.rs", src .. "/main.rs" } or { dir .. ".rs", dir .. "/mod.rs" }
  for _, p in ipairs(candidates) do
    if vim.fn.filereadable(p) == 1 then return p end
  end
end

-- edit `path` through a buffer: reuse an open one, else load a hidden one and wipe it after.
-- fn(buf, lines) returns true when it changed the buffer.
local function edit_file(path, fn)
  local existed = vim.fn.bufexists(path) == 1
  local buf = vim.fn.bufadd(path)
  local ei = vim.o.eventignore
  vim.o.eventignore = "all" -- no FileType/LSP/our own BufReadPost for a throwaway buffer
  local ok, err = pcall(vim.fn.bufload, buf)
  vim.o.eventignore = ei
  if not ok then return vim.notify(err, vim.log.levels.WARN) end

  local dirty = vim.bo[buf].modified
  if fn(buf, vim.api.nvim_buf_get_lines(buf, 0, -1, false)) then
    if dirty then
      vim.notify(path .. " had unsaved changes; left the mod edit unsaved", vim.log.levels.WARN)
    else
      vim.api.nvim_buf_call(buf, function() vim.cmd "silent noautocmd write" end)
    end
  end
  if not existed then vim.api.nvim_buf_delete(buf, { force = true }) end
end

-- row of `mod name;` (1-based), and the row a new declaration goes after
local function scan(lines, name)
  local found, last_mod, header = nil, nil, 0
  for n, line in ipairs(lines) do
    local decl = mod_decl(line)
    if decl == name then found = found or n end
    if decl and line:find ";%s*$" then last_mod = n end
    if header == n - 1 and (line:match "^//!" or line:match "^#!%[") then header = n end
  end
  return found, last_mod, header
end

local function insert_decl(buf, lines, name)
  local _, last_mod, header = scan(lines, name)
  local row = last_mod or header
  local new = { "pub(crate) mod " .. name .. ";" }
  if not last_mod and (lines[row + 1] or "") ~= "" then table.insert(new, "") end
  vim.api.nvim_buf_set_lines(buf, row, row, false, new)
end

local function remove_decl(buf, lines, name)
  local row = scan(lines, name)
  if not row or not lines[row]:find ";%s*$" then return false end -- leave inline `mod x { }` alone
  vim.api.nvim_buf_set_lines(buf, row - 1, row, false, {})
  return true
end

-- declare the module at `path` if it exists (or `assume_exists`: a buffer not yet written)
local function declare(path, assume_exists)
  local dir, name = module_of(path)
  if not dir or not (assume_exists or module_exists(dir, name)) then return end
  local parent = parent_of(dir, name)
  if not parent then return end
  edit_file(parent, function(buf, lines)
    if scan(lines, name) then return false end
    insert_decl(buf, lines, name)
    return true
  end)
end

local function undeclare(path)
  local dir, name = module_of(path)
  if not dir or module_exists(dir, name) then return end
  local parent = parent_of(dir, name)
  if parent then edit_file(parent, function(buf, lines) return remove_decl(buf, lines, name) end) end
end

-- git writes files one by one during checkout/rebase; editing a parent mid-way would dirty the tree
local function git_busy(dir)
  local res = vim.system({ "git", "rev-parse", "--absolute-git-dir" }, { cwd = dir, text = true }):wait()
  return res.code == 0 and vim.uv.fs_stat(vim.trim(res.stdout) .. "/index.lock") ~= nil
end

local watchers = {} -- src dir -> fs_event handle
local pending = {} -- changed path -> true
local timer = vim.uv.new_timer()

-- Judge each path by what is on disk now, not by the event: a move or an atomic save fires
-- several events, and only the end state matters. declare/undeclare are no-ops when in sync, so
-- same-dir renames (already done by rust-analyzer via nvim-lsp-file-operations) cost nothing.
local function flush()
  local paths = vim.tbl_keys(pending)
  if #paths == 0 then return end
  if git_busy(vim.fs.dirname(paths[1])) then
    return timer:start(500, 0, vim.schedule_wrap(flush))
  end
  pending = {}
  for _, path in ipairs(paths) do
    if vim.uv.fs_stat(path) then declare(path) else undeclare(path) end
  end
end

-- ponytail: `recursive` works on macOS and Windows only; on Linux this sees src/ but not subdirs
local function watch(src)
  if watchers[src] or vim.fn.isdirectory(src) == 0 then return end
  local handle = vim.uv.new_fs_event()
  handle:start(src, { recursive = true }, function(err, filename, events)
    if err or not filename or not events.rename then return end
    -- .rs files and directories (no extension); skips editor temp files like `4913` or `x.rs~`
    if not (filename:match "%.rs$" or not filename:match "%.") then return end
    pending[src .. "/" .. filename] = true
    timer:start(300, 0, vim.schedule_wrap(flush)) -- restarting the timer is the debounce
  end)
  watchers[src] = handle
end

vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPost" }, {
  pattern = "*.rs",
  callback = function(args)
    local cargo = find_cargo(vim.fs.dirname(args.file))
    if not cargo then return end
    watch(vim.fs.dirname(cargo) .. "/src")

    local lines = vim.api.nvim_buf_get_lines(args.buf, 0, -1, false)
    if #lines > 1 or lines[1] ~= "" then return end

    declare(args.file, true)

    if not table.concat(vim.fn.readfile(cargo), "\n"):find "bevy" then return end
    vim.schedule(function()
      if vim.api.nvim_get_current_buf() == args.buf then expand_bevy_skeleton() end
    end)
  end,
})

return M
