return {
  -- Render markdown inline in the buffer: headings, bullets, checkboxes,
  -- code blocks, tables, callouts. Raw text shows on the cursor line / insert mode.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {
      file_types = { "markdown" },
      render_modes = { "n", "c", "t" },
      code = { sign = false, width = "block", right_pad = 1 },
      heading = { sign = false },
    },
    keys = {
      { "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Markdown render (toggle)" },
    },
  },

  -- Live preview in the browser, synced to cursor scroll.
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
    ft = { "markdown" },
    build = "cd app && npx --yes yarn install",
    init = function()
      vim.g.mkdp_auto_close = 1 -- close preview tab when leaving the buffer
    end,
    keys = {
      { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Markdown preview (browser)" },
    },
  },
}
