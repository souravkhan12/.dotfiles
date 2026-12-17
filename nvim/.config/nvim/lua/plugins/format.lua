return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "v" },
        desc = "Format buffer / selection",
      },
      {
        "<leader>uf",
        function()
          vim.g.disable_autoformat = not vim.g.disable_autoformat
          vim.notify("Format on save " .. (vim.g.disable_autoformat and "off" or "on"))
        end,
        desc = "Toggle format on save",
      },
    },
    opts = function()
      -- Big JS/TS repos: use the prettierd daemon (fast) with prettier as a
      -- fallback; if the project uses Biome (biome.json), use that instead.
      local function web(buf)
        if vim.fs.root(buf, { "biome.json", "biome.jsonc" }) then
          return { "biome-check" }
        end
        return { "prettierd", "prettier", stop_after_first = true }
      end
      return {
        formatters_by_ft = {
          lua = { "stylua" },
          javascript = web,
          typescript = web,
          javascriptreact = web,
          typescriptreact = web,
          json = web,
          jsonc = web,
          yaml = web,
          markdown = web,
          html = web,
          css = web,
          scss = web,
          less = web,
          graphql = web,
          vue = web,
          python = { "ruff_format", "ruff_organize_imports" },
          sh = { "shfmt" },
        },
        format_on_save = function(buf)
          if vim.g.disable_autoformat or vim.b[buf].disable_autoformat then return end
          return { timeout_ms = 1500, lsp_format = "fallback" }
        end,
      }
    end,
  },
}
