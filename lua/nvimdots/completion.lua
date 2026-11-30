local gh = require("nvimdots.utils.pack").gh

vim.pack.add({
  gh("saghen/blink.cmp", { version = vim.version.range("1.*") }),
  gh("rafamadriz/friendly-snippets"),
}, { confirm = false })

require("blink.cmp").setup({
  keymap = {
    preset = "enter",
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
  },
  completion = {
    trigger = {
      show_on_backspace_in_keyword = true,
    },
    list = {
      selection = { preselect = false, auto_insert = true },
    },
    documentation = {
      auto_show = true,
    },
  },
  signature = { enabled = true },
  cmdline = {
    keymap = {
      preset = "cmdline",
      ["<CR>"] = { "accept", "fallback" },
    },
    completion = {
      list = {
        selection = { preselect = false, auto_insert = true },
      },
      menu = { auto_show = true },
    },
  },
})
