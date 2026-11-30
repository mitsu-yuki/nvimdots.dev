local gh = require("nvimdots.utils.pack").gh

vim.pack.add({
  gh("saghen/blink.lib"),
  gh("saghen/blink.pairs", { version = vim.version.range("*") }),
  gh("kawre/neotab.nvim"),
}, { confirm = false })

vim.g.loaded_matchparen = 1

require("blink.pairs").download():pwait(60000)

require("blink.pairs").setup({
  mappings = {
    enabled = true,
    cmdline = true,
  },
  highlights = {
    enabled = false,
    cmdline = true,
    matchparen = {
      enabled = true,
    },
  },
})

require("neotab").setup({
  tabkey = "",
  reverse_key = "",
})
