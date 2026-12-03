local gh = require("nvimdots.utils.pack").gh

vim.pack.add({
  gh("nvim-mini/mini.nvim"),
  gh("kawre/neotab.nvim"),
}, { confirm = false })

local pairs = require("mini.pairs")
pairs.setup({
  modes = { insert = true, command = true, terminal = false },
})

require("neotab").setup({
  tabkey = "",
  reverse_key = "",
})
