local wezterm = require('wezterm')

-- file:// links from these hosts open over ssh; this machine and any other host open here
local ssh_hosts = { superbench = 'aditya@superbench.taildc84ad.ts.net' }
local this_host = wezterm.hostname():lower():match('^[^.]*')

local function unescape(s)
  return (s:gsub('%%(%x%x)', function(hex) return string.char(tonumber(hex, 16)) end))
end

-- Escape a path for nvim's :edit, as fnameescape() does
local function ex_escape(path)
  return (path:gsub('[%s%*%?%[{`%$\\%%#\'"|!<]', '\\%0'))
end

-- Runs in zsh -i on the host that has the file, outside tmux: hand the :edit to an nvim pane
-- (current window first) and select it, or wopen_nvim one beside the active pane.
-- Ctrl-\ Ctrl-N reaches normal mode from any mode (insert, cmdline, terminal) before the :edit.
-- nvim is found on the pane's tty, as tmux.conf's is_vim does: in wopen_nvim's loop, tmux's
-- pane_current_command names the loop's zsh, not nvim.
local EDIT = [[
panes=$(tmux list-panes -s -F '#{window_active}#{pane_active} #{pane_id} #{pane_tty}') || exit 1
pane=$(printf '%s\n' "$panes" | sort -r | while read -r _ id tty; do
  ps -o state= -o comm= -t "$tty" | grep -iqE '^[^TXZ ]+ +(\S+/)?n?vim$' && { echo "$id"; break; }
done)
if [ -z "$pane" ]; then
  cd "$(tmux display -p '#{pane_current_path}')" && TMUX_PANE=$(tmux display -p '#{pane_id}') wopen_nvim -c "$1"
  exit
fi
tmux send-keys -t "$pane" 'C-\' C-n \; send-keys -t "$pane" -l ":$1" \; send-keys -t "$pane" Enter \; select-window -t "$pane" \; select-pane -t "$pane"
]]

-- Open a file:// link in tmux's nvim pane. Some tools append :line or :line:col to the path.
local function open_file_uri(uri)
  local host, path = uri:match('^file://([^/]*)(/.*)$')
  if not path then return end
  path = unescape(path)
  local file, line = path:match('^(.-):(%d+)[:%d]*$')
  if file then path = file end
  local edit = 'edit ' .. (line and ('+' .. line .. ' ') or '') .. ex_escape(path)

  local args = { 'zsh', '-ic', EDIT, 'zsh', edit }
  host = host:lower()
  local remote = host ~= this_host and ssh_hosts[host]
  if remote then
    args = { 'ssh', remote, wezterm.shell_join_args(args) }
  end
  -- in the background: zsh -i takes most of a second, and the GUI waits for run_child_process
  wezterm.background_child_process(args)
end

wezterm.on('open-uri', function(window, pane, uri)
  if uri:sub(1, 7) == 'mailto:' then
    return false
  end
  if uri:sub(1, 7) == 'file://' then
    open_file_uri(uri)
    return false
  end
end)

return function(config)
  config.font_size = 13
  config.color_scheme = "Tokyo Night"

  config.tab_bar_at_bottom = true
end
