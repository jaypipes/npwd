-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.g.lazyvim_tabline = {
  show_file_icon = false,
  show_file_icons = false,
  show_bufnr = true,
}
vim.opt.termguicolors = true
vim.opt.formatoptions = "croql"
vim.opt.textwidth = 80
vim.opt.wrapmargin = 0
