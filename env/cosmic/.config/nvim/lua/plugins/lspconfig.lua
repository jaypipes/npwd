return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      return vim.tbl_deep_extend("force", opts or {}, {
        inlay_hints = { enabled = false },
      })
    end,
  },
}
