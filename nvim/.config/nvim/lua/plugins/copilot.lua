return {
  -- GitHub Copilot: on-demand inline ghost-text (<M-]>) + suggestion panel.
  -- Not wired into nvim-cmp, so the completion menu has no AI entries. First-time setup:
  --   :Copilot auth   (opens a GitHub device-login in your browser)
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    opts = {
      -- nvm's `node` is v20 (< 22, which copilot.lua requires) and the nvm
      -- shell function isn't available to Neovim's vim.system. Pin to the
      -- homebrew node (v26) so version detection is independent of PATH/nvm.
      -- Falls back to whatever `node` is on PATH (e.g. nvm on macOS).
      copilot_node_command = vim.fn.executable("/opt/homebrew/bin/node") == 1 and "/opt/homebrew/bin/node"
        or (vim.fn.exepath("node") ~= "" and vim.fn.exepath("node") or "node"),
      suggestion = {
        enabled = true,
        auto_trigger = false, -- manual: <M-]> to request a suggestion
        keymap = {
          accept = "<M-l>",
          accept_word = "<M-w>",
          accept_line = "<M-j>",
          next = "<M-]>",
          prev = "<M-[>",
          dismiss = "<C-]>",
        },
      },
      panel = {
        enabled = true,
        auto_refresh = true,
        keymap = {
          open = "<M-CR>",
          accept = "<CR>",
          refresh = "gr",
          jump_next = "]]",
          jump_prev = "[[",
        },
        layout = { position = "right", ratio = 0.4 },
      },
      filetypes = {
        ["*"] = true,
        markdown = true,
        gitcommit = true,
      },
    },
  },
}
