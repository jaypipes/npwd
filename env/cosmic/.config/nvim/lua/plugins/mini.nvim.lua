return {
  "nvim-mini/mini.nvim",
  version = "*",
  config = function()
    require("mini.icons").setup({
      file = { enable = false },
      filetype = { enable = false },
      dir = { enable = false },
    })
  end,
}
