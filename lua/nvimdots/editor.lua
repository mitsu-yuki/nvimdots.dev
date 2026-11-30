local group = vim.api.nvim_create_augroup("nvimdots.editor", { clear = true })

vim.keymap.set("i", "<C-c>", "<ESC>", { desc = "Exit insert mode (trigger InsertLeave)" })

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
