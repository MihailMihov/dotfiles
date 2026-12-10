vim.o.cursorline = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = 'yes'
vim.o.termguicolors = true
vim.o.undofile = true

vim.cmd.colorscheme('retrobox')

vim.lsp.enable({ 'clangd', 'lua_ls', 'hls' })

local fmt_group = vim.api.nvim_create_augroup('LspFormat', { clear = true })
vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if not client or not client:supports_method('textDocument/formatting') then
			return
		end
		vim.api.nvim_clear_autocmds({ group = fmt_group, buffer = args.buf })
		vim.api.nvim_create_autocmd('BufWritePre', {
			group = fmt_group,
			buffer = args.buf,
			callback = function()
				vim.lsp.buf.format({ bufnr = args.buf, id = client.id, async = false })
			end,
		})
	end,
})

vim.api.nvim_create_autocmd('FileType', {
	callback = function()
		pcall(vim.treesitter.start)
	end,
})
