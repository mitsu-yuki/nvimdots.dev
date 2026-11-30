local gh = require("nvimdots.utils.pack").gh

vim.pack.add({
  gh("catppuccin/nvim", { name = "catppuccin" }),
  gh("xiyaowong/transparent.nvim"),
  "https://git.sr.ht/~mellow/modes.nvim",
}, { confirm = false })

require("vim._core.ui2").enable({
  msg = {
    target = "msg",
    targets = {
      emsg = "pager",
      lua_error = "pager",
      echoerr = "pager",
      rpc_error = "pager",
    },
  },
})

-- options
vim.opt.winborder = "rounded"
vim.opt.pumborder = "rounded"

vim.opt.laststatus = 3
vim.opt.cmdheight = 0
vim.opt.fillchars:append({
  eob = " ",
  foldclose = "\u{f460}",
  foldopen = "\u{f47c}",
  foldsep = " ",
  foldinner = " ",
})

local flavour = "mocha"

vim.g.transparent_enabled = true

require("transparent").setup({
  extra_groups = {
    "NormalFloat",
    "FloatBorder",
    "FloatTitle",
    "Pmenu",
    "PmenuBorder",
    "PmenuKind",
    "PmenuSbar",
  },
})

require("catppuccin").setup({
  flavour = flavour,
  custom_highlights = function (colors)
    return { CursorLine = { bg = colors.none }, LineNr = { fg = colors.overlay0 } }
  end,
})

vim.cmd.colorscheme("catppuccin")

local palette = require("catppuccin.palettes").get_palette(flavour)
require("modes").setup({
  colors = {
    copy = palette.yellow,
    delete = palette.red,
    insert = palette.green,
    visual = palette.mauve,
  },
  line_opacity = {
    copy = 0,
    delete = 0,
    insert = 0.18,
    visual = 0.4,
  },
  set_cursor = true,
  set_number = false,
  set_signcolumn = false,
})
