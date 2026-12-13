return {
  -- blink as main engine
  {
    "saghen/blink.cmp",
    dependencies = {
      {
        "L3MON4D3/LuaSnip",
        version = "v2.*",
        dependencies = { "rafamadriz/friendly-snippets" },
        config = function()
          local ls = require "luasnip"
          -- re-evaluate function/dynamic nodes while typing, not only on InsertLeave
          ls.setup { update_events = "TextChanged,TextChangedI" }

          local vscode = require "luasnip.loaders.from_vscode"
          vscode.lazy_load() -- friendly-snippets
          require("luasnip.loaders.from_lua").lazy_load() -- ~/.config/nvim/luasnippets/<ft>.lua
          -- repo-local VSCode snippets (e.g. bevy templates ship .vscode/bevy.code-snippets)
          for _, path in ipairs(vim.fn.glob(".vscode/*.code-snippets", false, true)) do
            vscode.load_standalone { path = path }
          end

          vim.keymap.set({ "i", "s" }, "<C-j>", function()
            if ls.choice_active() then ls.change_choice(1) end
          end, { desc = "Cycle snippet choice" })
        end,
      },
    },
    version = "1.*",
    opts = function(_, opts)
      -- no dropdown in vim.ui.input prompts (dressing.nvim), e.g. the LSP rename box
      opts.enabled = function() return vim.bo.filetype ~= "DressingInput" end
      opts.keymap = { preset = "enter" }
      opts.snippets = { preset = "luasnip" }
    end,
  },
}
