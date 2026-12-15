vim.loader.enable()

vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.hidden = true
vim.o.relativenumber = true
vim.o.number = true
vim.o.errorbells = false
vim.o.smartindent = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.swapfile = false
vim.o.backup = false
vim.o.undodir = vim.fn.stdpath("state") .. "/undo"
vim.o.undofile = true
vim.o.incsearch = true
vim.o.scrolloff = 6
vim.o.sidescrolloff = 8
vim.o.colorcolumn = "100"
vim.o.signcolumn = "yes"
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.o.termguicolors = true
vim.o.mouse = "a"
vim.o.laststatus = 3
vim.o.mousemodel = "extend"
vim.opt.smoothscroll = true
-- 0.13 refreshes diagnostic `current_line` on CursorHold, which fires after 'updatetime' ms
vim.o.updatetime = 250
vim.diagnostic.config({ virtual_text = { current_line = true } })
-- 0.13's builtin directory browser would open alongside the Snacks explorer
vim.g.loaded_nvim_dir_plugin = 1
-- disable netrw for nvimtree
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

if vim.fn.has("win32") == 1 or vim.fn.has("win64") == 1 then
	local powershell_options = {
		shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell",
		shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;",
		shellredir = "-RedirectStandardOutput %s -NoNewWindow -Wait",
		shellpipe = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode",
		shellquote = "",
		shellxquote = "",
	}

	for option, value in pairs(powershell_options) do
		vim.opt[option] = value
	end
end

-- Don't save terminals, window size, window position on screen, blank buffers,or help
vim.opt.sessionoptions = {
  "buffers",
  "curdir",
  "folds",
  "globals",
  "tabpages",
  "winsize",
  "skiprtp",
  "localoptions",
}
