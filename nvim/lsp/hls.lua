return {
  cmd = { 'haskell-language-server-wrapper', '--lsp' },
  filetypes = { 'haskell', 'lhaskell', 'cabal' },
  root_markers = { 'hie.yaml', 'cabal.project', 'stack.yaml', '.git' },
  settings = {
    haskell = {
      formattingProvider = 'ormolu',
    },
  },

  on_attach = function(_, bufnr)
    vim.api.nvim_create_autocmd('BufWritePre', {
      group = vim.api.nvim_create_augroup('HlsFormat' .. bufnr, { clear = true }),
      buffer = bufnr,
      callback = function()
        vim.lsp.buf.format({ bufnr = bufnr, name = 'hls', async = false })
      end,
    })
  end,
}
