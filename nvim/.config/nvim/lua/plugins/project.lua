-- Tools for working across large TS / React / Next / React Native repos.

-- Nearest package.json dir (monorepo package root) for a file path.
local function package_root(path)
  return vim.fs.root(path, { "package.json" }) or vim.fn.getcwd()
end

return {
  -- Project-wide search & replace with live preview (VS Code's search panel).
  -- Supports rg flags + globs (e.g. Files filter: `src/**/*.tsx`).
  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    opts = { headerMaxWidth = 80 },
    keys = {
      {
        "<leader>sr",
        function()
          local grug = require("grug-far")
          local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
          grug.open({
            transient = true,
            prefills = { filesFilter = ext and ext ~= "" and "*." .. ext or nil },
          })
        end,
        mode = { "n", "x" },
        desc = "Search & replace (project)",
      },
      {
        "<leader>sR",
        function()
          require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } })
        end,
        mode = { "n", "x" },
        desc = "Search & replace (this file)",
      },
    },
  },

  -- Pin the 4–5 files you're actively working on and jump between them
  -- instantly, instead of fuzzy-finding page.tsx #17 every time.
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = { settings = { save_on_toggle = true } },
    keys = function()
      local keys = {
        { "<leader>H", function() require("harpoon"):list():add() end, desc = "Harpoon: pin file" },
        {
          "<leader>j",
          function()
            local h = require("harpoon")
            h.ui:toggle_quick_menu(h:list())
          end,
          desc = "Harpoon: menu",
        },
      }
      for i = 1, 5 do
        table.insert(keys, {
          "<leader>" .. i,
          function() require("harpoon"):list():select(i) end,
          desc = "Harpoon: file " .. i,
        })
      end
      return keys
    end,
  },

  -- Per-directory sessions: reopen a project with its buffers & splits.
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    keys = {
      { "<leader>qs", function() require("persistence").load() end, desc = "Restore session (this dir)" },
      { "<leader>qS", function() require("persistence").select() end, desc = "Pick session" },
      { "<leader>ql", function() require("persistence").load({ last = true }) end, desc = "Restore last session" },
      { "<leader>qd", function() require("persistence").stop() end, desc = "Don't save this session" },
    },
  },

  -- LSP only reports errors in *open* files. This runs `tsc --noEmit` on
  -- the whole project and puts every type error in Trouble/quickfix.
  {
    "dmmulroy/tsc.nvim",
    cmd = { "TSC", "TSCOpen", "TSCClose", "TSCStop" },
    opts = {
      auto_open_qflist = true,
      use_trouble_qflist = true,
      pretty_errors = true,
    },
    keys = {
      { "<leader>ct", "<cmd>TSC<cr>", desc = "Typecheck project (tsc)" },
    },
  },

  -- Run Jest / Vitest tests from the editor, with results shown inline.
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "nvim-neotest/neotest-jest",
      "marilari88/neotest-vitest",
    },
    config = function()
      require("neotest").setup({
        adapters = {
          require("neotest-vitest"),
          require("neotest-jest")({
            -- run from the package that owns the test (monorepo-safe)
            cwd = function(path) return package_root(path) end,
            jestConfigFile = function(path)
              local root = package_root(path)
              for _, name in ipairs({ "jest.config.ts", "jest.config.js", "jest.config.cjs", "jest.config.mjs" }) do
                if vim.uv.fs_stat(root .. "/" .. name) then return root .. "/" .. name end
              end
            end,
          }),
        },
        status = { virtual_text = true },
        output = { open_on_run = false },
        quickfix = { open = false },
      })
    end,
    keys = {
      { "<leader>tn", function() require("neotest").run.run() end, desc = "Test nearest" },
      { "<leader>tt", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Test file" },
      { "<leader>tl", function() require("neotest").run.run_last() end, desc = "Re-run last test" },
      { "<leader>tw", function() require("neotest").watch.toggle(vim.fn.expand("%")) end, desc = "Watch file" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Test summary" },
      { "<leader>to", function() require("neotest").output.open({ enter = true, auto_close = true }) end, desc = "Test output" },
      { "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Test output panel" },
      { "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop tests" },
      { "]T", function() require("neotest").jump.next({ status = "failed" }) end, desc = "Next failed test" },
      { "[T", function() require("neotest").jump.prev({ status = "failed" }) end, desc = "Prev failed test" },
    },
  },
}
