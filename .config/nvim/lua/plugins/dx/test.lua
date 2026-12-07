-- Test runner: neotest, with rustaceanvim's Rust adapter (runs `cargo test`, no nextest needed).
-- <leader>r = "run"; <leader>t is taken by gitsigns toggles.
return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "mrcjkb/rustaceanvim",
    },
    config = function()
      require("neotest").setup {
        adapters = { require "rustaceanvim.neotest" },
      }
    end,
    keys = {
      { "<leader>rs", function() require("neotest").summary.toggle() end, desc = "Test summary panel" },
      { "<leader>rt", function() require("neotest").run.run() end, desc = "Run nearest test" },
      { "<leader>rf", function() require("neotest").run.run(vim.fn.expand "%") end, desc = "Run tests in file" },
      { "<leader>ra", function() require("neotest").run.run(vim.uv.cwd()) end, desc = "Run all tests" },
      { "<leader>rl", function() require("neotest").run.run_last() end, desc = "Run last test" },
      { "<leader>ro", function() require("neotest").output.open { enter = true } end, desc = "Test output" },
      { "<leader>rp", function() require("neotest").output_panel.toggle() end, desc = "Test output panel" },
    },
  },
}
