-- Nearest package.json above the current buffer (monorepo package root),
-- falling back to the cwd. Used by the "in package" pickers below.
local function package_root()
  local buf = vim.api.nvim_buf_get_name(0)
  local root = buf ~= "" and vim.fs.root(buf, { "package.json" }) or nil
  return root or vim.uv.cwd()
end

return {
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    version = "*",
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
      },
      -- live_grep with rg flags in the prompt: `useState -g "*.tsx"` / `foo -t ts`
      "nvim-telescope/telescope-live-grep-args.nvim",
    },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>fg", function() require("telescope").extensions.live_grep_args.live_grep_args() end, desc = "Grep workspace (with rg args)" },
      { "<leader>fw", "<cmd>Telescope grep_string<cr>", mode = { "n", "x" }, desc = "Grep word / selection" },
      { "<leader>fb", "<cmd>Telescope buffers sort_mru=true ignore_current_buffer=true<cr>", desc = "Buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
      { "<leader>fr", "<cmd>Telescope oldfiles only_cwd=true<cr>", desc = "Recent files (project)" },
      { "<leader>fR", "<cmd>Telescope resume<cr>", desc = "Resume last picker" },
      { "<leader>fs", "<cmd>Telescope git_status<cr>", desc = "Changed files (git)" },
      { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Keymaps" },
      { "<leader>fd", "<cmd>Telescope diagnostics bufnr=0<cr>", desc = "Buffer diagnostics" },
      { "<leader>fD", "<cmd>Telescope diagnostics<cr>", desc = "Workspace diagnostics" },
      { "<leader>/", "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Fuzzy buffer" },
      -- Monorepo: scope to the package the current file lives in
      {
        "<leader>fp",
        function()
          local root = package_root()
          require("telescope.builtin").find_files({ cwd = root, prompt_title = "Files in " .. vim.fs.basename(root) })
        end,
        desc = "Find files (current package)",
      },
      {
        "<leader>fP",
        function()
          local root = package_root()
          require("telescope.builtin").live_grep({ cwd = root, prompt_title = "Grep in " .. vim.fs.basename(root) })
        end,
        desc = "Grep (current package)",
      },
    },
    config = function()
      local t = require("telescope")
      local lga_actions = require("telescope-live-grep-args.actions")
      t.setup({
        defaults = {
          prompt_prefix = "  \u{f002}  ",
          selection_caret = "\u{f054} ",
          entry_prefix = "  ",
          sorting_strategy = "ascending",
          layout_strategy = "flex",
          layout_config = {
            height = 0.85,
            width = 0.88,
            prompt_position = "top",
            horizontal = { preview_width = 0.55 },
          },
          borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
          -- rg/fd already respect .gitignore; these catch repos that forget to
          -- ignore build output (Next, Expo, native builds, turbo caches).
          file_ignore_patterns = {
            "%.git/", "node_modules/", "%.next/", "%.expo/", "%.turbo/",
            "ios/Pods/", "android/build/", "android/app/build/", "coverage/",
          },
          path_display = { "filename_first" },
          vimgrep_arguments = {
            "rg", "--color=never", "--no-heading", "--with-filename", "--line-number",
            "--column", "--smart-case", "--hidden", "--glob=!**/.git/*",
          },
          -- Don't syntax-highlight huge previews (minified bundles, lockfiles)
          preview = { filesize_limit = 0.5, treesitter = { disable = { "json" } } },
          cache_picker = { num_pickers = 10 },
        },
        pickers = {
          find_files = {
            find_command = { "fd", "--type", "f", "--hidden", "--exclude", ".git", "--strip-cwd-prefix" },
          },
        },
        extensions = {
          live_grep_args = {
            auto_quoting = true,
            mappings = {
              i = {
                ["<C-k>"] = lga_actions.quote_prompt(), -- "foo" → "foo" then add flags
                ["<C-g>"] = lga_actions.quote_prompt({ postfix = " --iglob " }),
                ["<C-t>"] = lga_actions.quote_prompt({ postfix = " -t ts " }),
              },
            },
          },
        },
      })
      pcall(t.load_extension, "fzf")
      pcall(t.load_extension, "live_grep_args")
    end,
  },
}
