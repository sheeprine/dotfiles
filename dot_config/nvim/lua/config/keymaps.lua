-- Remap leader to space
vim.g.mapleader = " "

-- Set go down one caracter even on same line
vim.keymap.set("n", "j", "gj")
vim.keymap.set("n", "k", "gk")

-- Built-in undotree (Neovim >= 0.12), replaces mbbill/undotree
vim.cmd.packadd("nvim.undotree")
vim.keymap.set("n", "<leader>u", vim.cmd.Undotree)
