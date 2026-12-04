local group = vim.api.nvim_create_augroup("nvimdots.editor", { clear = true })
local gh = require("nvimdots.utils.pack").gh

vim.pack.add({
  gh("nvim-mini/mini.nvim"),
}, { confirm = false })

-- line number
vim.opt.number = true
vim.opt.relativenumber = true
-- signcolumn
vim.opt.signcolumn = "yes"

-- indent (global)
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2

-- window split
vim.opt.splitright = true
vim.opt.splitbelow = true

-- show replace result
vim.opt.inccommand = "split"

-- clipboard
vim.opt.clipboard = "unnamedplus"

-- detect character code
vim.opt.fileencodings = "ucs-bom,utf-8,iso-2022-jp,euc-jp,cp932"

-- CursorHoldが発火するまでの時間
vim.opt.updatetime = 200

-- show whitespace charactor
vim.opt.list = true
vim.opt.listchars = { trail = "·", tab = "──", nbsp = "␣" }

-- mkdir.nvimのかわり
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

-- keymap
vim.keymap.set("i", "<C-c>", "<ESC>", { desc = "Exit insert mode (trigger InsertLeave)" })

-- search
vim.keymap.set("n", "*", function ()
  local pattern = [[\<]] .. vim.fn.expand("<cword>") .. [[\>]]
  vim.fn.setreg("/", pattern)
  vim.fn.histadd("/", pattern)
  vim.v.searchforward = 1
  vim.v.hlsearch = 1
end, { desc = "Highlight word under cursor (no jump)" }
)

-- disable new line comment
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function ()
    vim.opt_local.formatoptions:remove({ "r", "o" })
  end,
})

-- register
vim.keymap.set("n", "x", '"_x', { desc = "Delete char (no yank)" })
vim.keymap.set("x", "p", "P", { desc = "Put (keep register)" })
vim.keymap.set({ "n", "x" }, "-", '"_', { desc = "Use blackhole register" })
-- insert mode
-- 左右の移動でundoとドットリピートを区切らない
vim.keymap.set("i", "<Left>", "<C-g>U<Left>", { desc = "Move left (keep undo block)" })
vim.keymap.set("i", "<Right>", "<C-g>U<Right>", { desc = "Move right (keep undo block)" })
-- <C-v>を誤っても入力しない
vim.keymap.set("i", "<C-v>", "", { desc = "Ignore <C-v>" })
vim.keymap.set("i", "<C-v><C-v>", "<C-v>", { desc = "Insert literal char" })

-- コマンドラインウィンドウを開かない
vim.keymap.set("n", "q:", "<Nop>", { desc = "Disable cmdline window" })

-- plugin
local trailspace = require("mini.trailspace")
trailspace.setup()
