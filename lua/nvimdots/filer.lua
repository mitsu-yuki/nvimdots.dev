local gh = require("nvimdots.utils.pack").gh

vim.pack.add({ gh("FylerOrg/fyler.nvim"), gh("nvim-mini/mini.nvim") }, { confirm = false })

require("fyler").setup({
  kind = "floating",
  kind_presets = {
    floating = { border = "rounded" },
  },
  ui = {
    hidden_items = { switches = {} },
  },
  integrations = { icon = "mini_icons" },
})
