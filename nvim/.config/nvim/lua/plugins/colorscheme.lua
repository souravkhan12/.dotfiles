return {
  -- Active theme: transparent Catppuccin Mocha — matches iTerm, bat and fzf.
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "mocha", -- latte | frappe | macchiato | mocha
        transparent_background = true, -- let the terminal background show through
        float = { transparent = true, solid = false },
        term_colors = true,
        styles = { comments = { "italic" }, conditionals = { "italic" } },
        -- auto_integrations calls vim.pack.get() on Nvim 0.12+, which creates an
        -- empty site/pack/core/opt and trips :checkhealth lazy + vim.pack warnings.
        -- Integrations are listed explicitly below instead (same set it detected).
        auto_integrations = false,
        integrations = {
          cmp = true,
          gitsigns = true,
          neotree = true,
          telescope = { enabled = true },
          treesitter = true,
          treesitter_context = true,
          snacks = { enabled = true },
          which_key = true,
          mason = true,
          native_lsp = { enabled = true },
          diffview = true,
          flash = true,
          grug_far = true,
          harpoon = true,
          indent_blankline = { enabled = true },
          lsp_trouble = true,
          neotest = true,
          rainbow_delimiters = true,
          render_markdown = true,
        },
        custom_highlights = function(c)
          return {
            CursorLineNr = { fg = c.yellow, style = { "bold" } },
            FloatBorder = { fg = c.surface2, bg = c.none },
            NormalFloat = { bg = c.none },
            WinSeparator = { fg = c.surface1 },
            StatusLine = { bg = c.none },
            StatusLineNC = { bg = c.none },
            Pmenu = { bg = c.none },
            PmenuSel = { bg = c.surface1, style = { "bold" } },

            TelescopeBorder = { fg = c.surface2, bg = c.none },
            TelescopeTitle = { fg = c.base, bg = c.mauve, style = { "bold" } },
            TelescopePromptPrefix = { fg = c.mauve },
            TelescopeSelection = { fg = c.text, bg = c.surface1 },
            TelescopeSelectionCaret = { fg = c.mauve, bg = c.surface1 },

            CmpItemKindCopilot = { fg = c.teal },

            SnacksDashboardHeader = { fg = c.mauve },
            SnacksDashboardIcon = { fg = c.lavender },
            SnacksDashboardKey = { fg = c.peach },
            SnacksDashboardDesc = { fg = c.text },
            SnacksDashboardFooter = { fg = c.overlay0, style = { "italic" } },
          }
        end,
      })
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  -- Previous theme, kept installed: :colorscheme rose-pine
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = true,
    config = function()
      require("rose-pine").setup({
        variant = "main", -- main | moon | dawn
        dark_variant = "main",
        -- Stock foam (#9ccfd8) is a pale mint that washes out on a dark
        -- background; use a deeper, more saturated teal-green instead.
        palette = {
          main = { foam = "#4fb3a5" },
        },
        styles = {
          bold = true,
          italic = true,
          transparency = true, -- let the terminal background show through
        },
        highlight_groups = {
          CursorLineNr = { fg = "gold", bold = true },
          FloatBorder = { fg = "highlight_high", bg = "none" },
          NormalFloat = { bg = "none" },
          WinSeparator = { fg = "highlight_med" },
          StatusLine = { bg = "none" },
          StatusLineNC = { bg = "none" },
          Pmenu = { bg = "none" },
          PmenuSel = { bg = "highlight_med", bold = true },

          TelescopeBorder = { fg = "highlight_high", bg = "none" },
          TelescopeTitle = { fg = "base", bg = "rose", bold = true },
          TelescopePromptPrefix = { fg = "rose" },
          TelescopeSelection = { fg = "text", bg = "highlight_med" },
          TelescopeSelectionCaret = { fg = "rose", bg = "highlight_med" },

          CmpItemKindCopilot = { fg = "foam" },

          SnacksDashboardHeader = { fg = "rose" },
          SnacksDashboardIcon = { fg = "iris" },
          SnacksDashboardKey = { fg = "gold" },
          SnacksDashboardDesc = { fg = "text" },
          SnacksDashboardFooter = { fg = "muted", italic = true },
        },
      })
    end,
  },

  -- Alternate themes, kept installed as quick toggles (<leader>uC to browse):
  --   :colorscheme nord | tokyonight-night | rose-pine | catppuccin-macchiato
  --   light: :colorscheme catppuccin-latte  or  :set bg=light | colorscheme melange
  { "gbprod/nord.nvim", lazy = true, opts = { transparent = true } },
  { "folke/tokyonight.nvim", lazy = true, opts = { style = "night", transparent = true } },
  { "savq/melange-nvim", lazy = true },
}
