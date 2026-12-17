-- nvim-treesitter `main` branch (the `master` branch is frozen and breaks on
-- Neovim 0.12+). `main` has no `nvim-treesitter.configs`: parsers are installed
-- via require("nvim-treesitter").install() and highlighting is started per
-- buffer with vim.treesitter.start(). Requires the `tree-sitter` CLI.
local parsers = {
  "bash", "c", "css", "html", "javascript", "json", "lua", "markdown",
  "markdown_inline", "python", "query", "regex", "rust", "tsx", "typescript",
  "vim", "vimdoc", "yaml",
  -- web / RN project extras
  "jsdoc", "scss", "graphql", "prisma", "toml", "dockerfile", "diff",
  "gitignore", "gitcommit", "git_rebase", "git_config", "kotlin", "swift",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.install(parsers)

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
        callback = function(args)
          local buf, ft = args.buf, args.match
          local lang = vim.treesitter.language.get_lang(ft) or ft
          -- auto_install: fetch a parser the first time we see a filetype
          if not vim.tbl_contains(ts.get_installed(), lang)
            and vim.tbl_contains(ts.get_available(), lang) then
            ts.install(lang)
          end
          if pcall(vim.treesitter.start, buf, lang) then
            -- TS indent + bracket fallback for half-typed code (see config/indent.lua)
            require("config.indent").attach(buf, lang)
          end
        end,
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      for lhs, query in pairs({
        af = "@function.outer", ["if"] = "@function.inner",
        ac = "@class.outer", ic = "@class.inner",
        aa = "@parameter.outer", ia = "@parameter.inner",
      }) do
        vim.keymap.set({ "x", "o" }, lhs, function()
          select.select_textobject(query, "textobjects")
        end, { desc = "TS " .. query })
      end

      local move = require("nvim-treesitter-textobjects.move")
      local modes = { "n", "x", "o" }
      vim.keymap.set(modes, "]f", function() move.goto_next_start("@function.outer", "textobjects") end, { desc = "Next function" })
      vim.keymap.set(modes, "[f", function() move.goto_previous_start("@function.outer", "textobjects") end, { desc = "Prev function" })
      -- uppercase: `]c`/`[c` are gitsigns hunks
      vim.keymap.set(modes, "]C", function() move.goto_next_start("@class.outer", "textobjects") end, { desc = "Next class" })
      vim.keymap.set(modes, "[C", function() move.goto_previous_start("@class.outer", "textobjects") end, { desc = "Prev class" })
    end,
  },

  -- Sticky header showing the enclosing component / function / JSX parent
  -- while you scroll through long files. `[x` jumps up to it.
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = { max_lines = 3, multiline_threshold = 1, trim_scope = "inner" },
    keys = {
      { "[x", function() require("treesitter-context").go_to_context(vim.v.count1) end, desc = "Jump to context" },
      { "<leader>ux", "<cmd>TSContext toggle<cr>", desc = "Toggle sticky context" },
    },
  },

  -- Built-in `gc` uses one commentstring per filetype, so in .tsx it writes
  -- `// …` inside JSX. This makes it emit `{/* … */}` in JSX regions.
  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    event = { "BufReadPost", "BufNewFile" },
    opts = { enable_autocmd = false },
    config = function(_, opts)
      require("ts_context_commentstring").setup(opts)
      local get_option = vim.filetype.get_option
      ---@diagnostic disable-next-line: duplicate-set-field
      vim.filetype.get_option = function(filetype, option)
        return option == "commentstring"
            and require("ts_context_commentstring.internal").calculate_commentstring()
          or get_option(filetype, option)
      end
    end,
  },
}
