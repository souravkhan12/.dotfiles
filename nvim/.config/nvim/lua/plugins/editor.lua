return {
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    dependencies = { "hrsh7th/nvim-cmp" },
    config = function()
      local ap = require("nvim-autopairs")
      ap.setup({ check_ts = true })
      local cmp_autopairs = require("nvim-autopairs.completion.cmp")
      local cmp = require("cmp")
      cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
    end,
  },

  -- Detect each file's indent style (tabs vs 2/4 spaces) from its contents, so
  -- new lines match the existing code instead of the global shiftwidth=2.
  -- .editorconfig (built into Neovim) still wins when a project has one.
  {
    "NMAC427/guess-indent.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = { auto_cmd = true, override_editorconfig = false },
  },

  -- Commenting: Neovim ≥0.10 has built-in `gcc` / `gc{motion}` / visual `gc`,
  -- so Comment.nvim is no longer needed.

  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      label = { uppercase = false },
      modes = {
        char = { enabled = false },
      },
    },
    keys = {
      {
        "<leader>sj",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash jump",
      },
      {
        "<leader>sT",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash treesitter",
      },
    },
  },
}
