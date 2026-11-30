local group = vim.api.nvim_create_augroup("nvimdots.editor", { clear = true })

vim.keymap.set("i", "<C-c>", "<ESC>", { desc = "Exit insert mode (trigger InsertLeave)" })

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"

vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  ---@param args vim.api.keyset.create_autocmd.callback_args
  callback = function (args)
    local dir = vim.fn.fnamemodify(args.file, ":p:h")
    if dir:find("^%l+://") then
      return
    end
    if vim.fn.isdirectory(dir) == 0 then
      vim.fn.mkdir(dir, "p")
    end
  end,
})
