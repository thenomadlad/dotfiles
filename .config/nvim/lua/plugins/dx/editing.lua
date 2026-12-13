return {
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {},
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    event = "BufReadPost",
    main = "ibl",
    opts = {},
  },

  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "BufReadPost",
    opts = {
      enable = true,
      multiwindow = false,
      max_lines = 0,
      min_window_height = 0,
      line_numbers = true,
      multiline_threshold = 20,
      trim_scope = "outer",
      mode = "cursor",
      separator = nil,
      zindex = 20,
      on_attach = nil,
    },
  },

  {
    "aaronik/treewalker.nvim",
    keys = {
      {
        "<M-k>",
        "<cmd>Treewalker SwapUp<cr>",
        desc = "Move block up",
      },
      {
        "<M-j>",
        "<cmd>Treewalker SwapDown<cr>",
        desc = "Move block down",
      },
      {
        "<M-h>",
        "<cmd>Treewalker SwapLeft<cr>",
        desc = "Move block left",
      },
      {
        "<M-l>",
        "<cmd>Treewalker SwapRight<cr>",
        desc = "Move block right",
      },
    },
  },

  { "hat0uma/csvview.nvim", ft = "csv" },
}
