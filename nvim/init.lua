vim.o.cursorline = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = 'yes'
vim.o.termguicolors = true
vim.o.undofile = true

vim.cmd.colorscheme('retrobox')

vim.lsp.enable({ 'clangd', 'lua_ls', 'hls' })
