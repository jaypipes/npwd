-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set("n", "<S-t>", ":tabnew<CR>")
vim.keymap.set("n", "<Tab>", ":tabnext<CR>")
vim.keymap.set("n", "<S-Tab>", ":tabprevious<CR>")

-- Navigate by word in normal mode with Ctrl+Arrow
vim.keymap.set("n", "<C-Left>", "b")
vim.keymap.set("n", "<C-Right>", "w")

-- Format text in V-LINE and normal mode with gq
vim.keymap.set("n", "g", "g", { noremap = true, nowait = true })
vim.keymap.set("n", "gq", "gq", { noremap = true })
vim.keymap.set("v", "gq", "gq", { noremap = true })
