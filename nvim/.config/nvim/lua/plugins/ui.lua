return {
  { "nvim-tree/nvim-web-devicons", lazy = true },

  -- File explorer sidebar ("newtree") — toggle with <leader>e (space+e)
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    cmd = "Neotree",
    keys = {
      { "<leader>e", "<cmd>Neotree toggle left<cr>", desc = "Explorer (toggle)" },
      { "<leader>o", "<cmd>Neotree focus<cr>", desc = "Explorer (focus)" },
    },
    opts = {
      close_if_last_window = true,
      -- Renaming/moving a file here updates every import that points at it
      event_handlers = {
        {
          event = "file_moved",
          handler = function(data) Snacks.rename.on_rename_file(data.source, data.destination) end,
        },
        {
          event = "file_renamed",
          handler = function(data) Snacks.rename.on_rename_file(data.source, data.destination) end,
        },
      },
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = false,
          -- huge dirs that make the tree slow / noisy; `H` still reveals them
          never_show = { ".DS_Store", ".git" },
          hide_by_name = { "node_modules", ".next", ".expo", ".turbo", "Pods" },
        },
      },
      window = {
        width = 32,
        mappings = {
          ["<space>"] = "none", -- keep <space> as leader, not neo-tree toggle
        },
      },
    },
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        theme = "catppuccin",
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        globalstatus = true,
        disabled_filetypes = { statusline = { "snacks_dashboard" } },
      },
      sections = {
        lualine_a = { { "mode", icon = "\u{e7c5}", separator = { left = "\u{e0b6}" }, right_padding = 2 } },
        lualine_b = { { "branch", icon = "\u{e725}" }, "diff" },
        lualine_c = {
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          { "filename", path = 1, symbols = { modified = " ●", readonly = " \u{f023}", unnamed = "[No Name]" } },
          { "diagnostics", symbols = { error = "\u{f057} ", warn = "\u{f071} ", info = "\u{f05a} ", hint = "󰌵 " } },
        },
        lualine_x = {
          {
            function()
              local names = {}
              for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
                if c.name ~= "copilot" then table.insert(names, c.name) end
              end
              return #names > 0 and ("\u{f085} " .. table.concat(names, ", ")) or ""
            end,
          },
        },
        lualine_y = { "progress" },
        lualine_z = { { "location", separator = { right = "\u{e0b4}" }, left_padding = 2 } },
      },
      extensions = { "neo-tree", "lazy", "mason", "trouble", "fugitive", "oil", "quickfix" },
    },
  },

  -- Start screen + pretty notifications + rename/input prompts
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      notifier = { enabled = true, timeout = 2500, style = "compact" },
      input = { enabled = true },
      quickfile = { enabled = true },
      bigfile = { enabled = true },
      words = { enabled = true }, -- highlight other uses of the word under cursor
      dashboard = {
        enabled = true,
        preset = {
          header = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]],
          keys = {
            { icon = "\u{f002} ", key = "f", desc = "Find file", action = ":Telescope find_files hidden=true" },
            { icon = "\u{f15b} ", key = "n", desc = "New file", action = ":ene | startinsert" },
            { icon = "\u{f0b0} ", key = "g", desc = "Grep text", action = ":Telescope live_grep" },
            { icon = "\u{f1da} ", key = "r", desc = "Recent files", action = ":Telescope oldfiles only_cwd=true" },
            { icon = "\u{f021} ", key = "s", desc = "Restore session", action = ":lua require('persistence').load()" },
            { icon = "\u{f07c} ", key = "e", desc = "Explorer", action = ":Neotree toggle left" },
            { icon = "\u{f013} ", key = "c", desc = "Config", action = ":lua require('telescope.builtin').find_files({ cwd = vim.fn.stdpath('config') })" },
            { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
            { icon = "\u{f011} ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header", padding = 1 },
          { section = "keys", gap = 1, padding = 1 },
          { icon = "\u{f1da} ", title = "Recent Files", section = "recent_files", cwd = true, indent = 2, padding = 1 },
          { section = "startup" },
        },
      },
    },
    keys = {
      { "<leader>un", function() Snacks.notifier.show_history() end, desc = "Notification history" },
      { "<leader>cR", function() Snacks.rename.rename_file() end, desc = "Rename file (updates imports)" },
      { "<leader>uC", "<cmd>Telescope colorscheme enable_preview=true<cr>", desc = "Pick colorscheme" },
      { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Next reference" },
      { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Prev reference" },
    },
  },

  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    opts = {
      options = {
        mode = "buffers",
        -- "slant" draws solid blocks that clash with a transparent background
        separator_style = { "", "" },
        indicator = { style = "underline" },
        diagnostics = "nvim_lsp",
        always_show_bufferline = false,
        show_buffer_close_icons = false,
        show_close_icon = false,
        modified_icon = "●",
        offsets = {
          { filetype = "neo-tree", text = " \u{f07c} Explorer", highlight = "Directory", text_align = "left", separator = true },
        },
      },
    },
    keys = {
      { "<leader>bp", "<cmd>BufferLinePick<cr>", desc = "Pick buffer" },
      { "<leader>b]", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
      { "<leader>b[", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev buffer" },
    },
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    event = { "BufReadPost", "BufNewFile" },
    main = "ibl",
    opts = {
      indent = { char = "│" },
      scope = { enabled = true, show_start = false, show_end = false },
      exclude = { filetypes = { "snacks_dashboard", "help", "lazy", "mason", "neo-tree", "Trouble" } },
    },
  },

  {
    "stevearc/oil.nvim",
    lazy = false,
    opts = {
      view_options = { show_hidden = true },
      keymaps = {
        ["<C-h>"] = false,
      },
    },
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "File browser (Oil)" },
    },
    init = function()
      -- Renaming a file in Oil updates its imports too
      vim.api.nvim_create_autocmd("User", {
        pattern = "OilActionsPost",
        callback = function(ev)
          for _, a in ipairs(ev.data.actions or {}) do
            if a.type == "move" then
              Snacks.rename.on_rename_file((a.src_url:gsub("^oil://", "")), (a.dest_url:gsub("^oil://", "")))
            end
          end
        end,
      })
    end,
  },

  {
    "folke/trouble.nvim",
    cmd = { "Trouble", "TroubleToggle" },
    opts = {
      focus = true,
      modes = {
        diagnostics = { auto_preview = false },
      },
    },
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (workspace)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Diagnostics (buffer)" },
      { "<leader>cs", "<cmd>Trouble symbols toggle<cr>", desc = "Document symbols" },
    },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      delay = 320,
      spec = {
        { "<leader>b", group = "buffers" },
        { "<leader>c", group = "code / typescript" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>h", group = "git hunks" },
        { "<leader>l", group = "lsp" },
        { "<leader>m", group = "markdown" },
        { "<leader>q", group = "session" },
        { "<leader>s", group = "search / replace / jump" },
        { "<leader>t", group = "tests" },
        { "<leader>u", group = "toggles" },
        { "<leader>w", group = "windows" },
        { "<leader>x", group = "trouble" },
        { "<leader><tab>", group = "tabs" },
      },
    },
  },
}
