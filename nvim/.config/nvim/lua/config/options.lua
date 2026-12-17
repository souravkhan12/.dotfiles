local M = {}

function M.setup()
  local opt = vim.opt

  opt.number = true
  opt.relativenumber = true
  opt.signcolumn = "yes"
  opt.cursorline = true
  opt.scrolloff = 8
  opt.sidescrolloff = 8

  opt.tabstop = 2
  opt.shiftwidth = 2
  opt.expandtab = true
  -- autoindent + each filetype's indentexpr (tree-sitter where available).
  -- No `smartindent`: it's a C-only heuristic that yanks lines starting with
  -- `#` to column 0 (yaml/python/shell comments) and fights indentexpr.
  opt.autoindent = true
  opt.smartindent = false
  opt.shiftround = true -- >> / << snap to multiples of shiftwidth

  opt.wrap = false
  opt.breakindent = true

  opt.ignorecase = true
  opt.smartcase = true

  opt.splitbelow = true
  opt.splitright = true

  opt.undofile = true
  opt.swapfile = false
  opt.backup = false

  opt.clipboard:append("unnamedplus")
  opt.termguicolors = true
  opt.timeoutlen = 300
  opt.updatetime = 250

  opt.list = true
  opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

  opt.confirm = true
  opt.mouse = "a"
  opt.completeopt = { "menu", "menuone", "noselect" }

  -- ── Look & feel ────────────────────────────────────────────────
  opt.showmode = false -- lualine already shows the mode
  opt.laststatus = 3 -- one global statusline
  opt.fillchars = { eob = " ", fold = " ", foldopen = "\u{f47c}", foldclose = "\u{f460}", foldsep = " ", diff = "╱" }
  opt.pumheight = 12 -- cap completion menu height
  opt.pumblend = 0
  opt.smoothscroll = true
  opt.inccommand = "split" -- live preview of :s/// in a split
  opt.shortmess:append({ I = true, c = true, W = true }) -- no intro screen / noisy messages
  opt.numberwidth = 3
  opt.cursorlineopt = "number,line"

  -- Treesitter folds, open by default (za / zc / zR to use them)
  opt.foldmethod = "expr"
  opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
  opt.foldlevel = 99
  opt.foldtext = ""
end

return M
