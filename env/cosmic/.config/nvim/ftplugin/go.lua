vim.bo.formatprg = ""
vim.bo.formatexpr = ""
vim.bo.textwidth = 80
vim.bo.formatoptions = "tcq"

-- Clear again after LSP attaches (it overrides the above)
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("GoFormat", {}),
  callback = function(ev)
    if vim.bo[ev.buf].filetype == "go" then
      vim.bo[ev.buf].formatprg = ""
      vim.bo[ev.buf].formatexpr = ""
    end
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.go",
  callback = function()
    vim.lsp.buf.format({ async = false })
  end,
})
