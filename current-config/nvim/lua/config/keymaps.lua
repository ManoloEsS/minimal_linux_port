-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Prevent a quick Esc followed by j/k from triggering LazyVim's line-moving
-- Alt-j/Alt-k mappings (terminals encode Alt as an Escape-prefixed sequence).
vim.keymap.set({ "n", "i", "v" }, "<A-j>", "<Nop>", { desc = "Disable Alt-j" })
vim.keymap.set({ "n", "i", "v" }, "<A-k>", "<Nop>", { desc = "Disable Alt-k" })
