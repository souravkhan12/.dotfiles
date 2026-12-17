local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

augroup("user-highlight-yank", { clear = true })
autocmd("TextYankPost", {
  group = "user-highlight-yank",
  callback = function()
    vim.hl.on_yank({ higroup = "IncSearch", timeout = 150 })
  end,
})

augroup("user-restore-cursor", { clear = true })
autocmd("BufReadPost", {
  group = "user-restore-cursor",
  pattern = "*",
  callback = function()
    local row, col = unpack(vim.api.nvim_buf_get_mark(0, '"'))
    if row > 0 and row <= vim.api.nvim_buf_line_count(0) then
      pcall(vim.api.nvim_win_set_cursor, 0, { row, col })
    end
  end,
})

-- Rebalance splits when the terminal is resized
augroup("user-resize", { clear = true })
autocmd("VimResized", {
  group = "user-resize",
  command = "tabdo wincmd =",
})

-- Close helper windows with plain `q`
augroup("user-close-q", { clear = true })
autocmd("FileType", {
  group = "user-close-q",
  pattern = { "help", "qf", "man", "lspinfo", "checkhealth", "notify", "git", "fugitive" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close" })
  end,
})

-- Only show the cursorline in the focused window
augroup("user-cursorline", { clear = true })
autocmd({ "WinEnter", "BufEnter" }, {
  group = "user-cursorline",
  callback = function() vim.wo.cursorline = true end,
})
autocmd("WinLeave", {
  group = "user-cursorline",
  callback = function() vim.wo.cursorline = false end,
})

augroup("user-markdown", { clear = true })
autocmd("FileType", {
  group = "user-markdown",
  pattern = "markdown",
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.conceallevel = 2
  end,
})

-- ── Autosave (VS Code style) ──────────────────────────────────────
-- Saves 1s after you stop editing (normal mode), when leaving insert mode,
-- switching buffers, or when the terminal loses focus. Saving triggers
-- conform's format_on_save. Toggle with <leader>ua.
vim.g.autosave = false -- disabled; toggle on with <leader>ua
local autosave_timer = vim.uv.new_timer()

local function autosave(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  if not vim.g.autosave or not vim.api.nvim_buf_is_valid(buf) then return end
  local bo = vim.bo[buf]
  if bo.buftype ~= "" or not bo.modifiable or bo.readonly or not bo.modified then return end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" or vim.fn.filereadable(name) == 0 and vim.fn.isdirectory(vim.fn.fnamemodify(name, ":h")) == 0 then return end
  if vim.fn.mode():match("^[iR]") then return end -- never save mid-typing
  vim.api.nvim_buf_call(buf, function() vim.cmd("silent! lockmarks update") end)
end

augroup("user-autosave", { clear = true })
autocmd({ "InsertLeave", "TextChanged" }, {
  group = "user-autosave",
  callback = function(ev)
    autosave_timer:stop()
    autosave_timer:start(1000, 0, vim.schedule_wrap(function() autosave(ev.buf) end))
  end,
})
autocmd({ "BufLeave", "FocusLost", "VimLeavePre" }, {
  group = "user-autosave",
  nested = true, -- so the write fires BufWritePre → format on save
  callback = function(ev) autosave(ev.buf) end,
})

vim.keymap.set("n", "<leader>ua", function()
  vim.g.autosave = not vim.g.autosave
  vim.notify("Autosave " .. (vim.g.autosave and "on" or "off"))
end, { desc = "Toggle autosave" })
