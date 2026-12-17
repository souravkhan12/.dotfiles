vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- No plugin here uses remote-plugin hosts; disabling them skips the provider
-- probes at startup and silences the :checkhealth vim.provider warnings.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

require("config.options").setup()
require("config.keymaps")
require("config.autocmds")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "lazy.nvim clone failed.\n", "ErrorMsg" },
			{ "Install git and retry: nvim\n", "WarningMsg" },
		}, false, {})
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = {
		{ import = "plugins" },
	},
	install = { colorscheme = { "catppuccin", "habamax" } },
	checker = { enabled = true, notify = false },
	change_detection = { notify = false },
	rocks = { enabled = false }, -- no plugin needs luarocks; silences :checkhealth error
	ui = { border = "rounded" },
	performance = {
		rtp = {
			disabled_plugins = {
				"gzip",
				"matchit",
				-- matchparen kept enabled: highlights the matching bracket
				"tarPlugin",
				"tohtml",
				"tutor",
				"zipPlugin",
			},
		},
	},
})
