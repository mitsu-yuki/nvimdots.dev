local gh = require("nvimdots.utils.pack").gh

vim.pack.add({
  gh("catppuccin/nvim", { name = "catppuccin" }),
  gh("mvllow/modes.nvim"),
  gh("xiyaowong/transparent.nvim")
}, { confirm = false })

require("vim._core.ui2").enable()

-- options
vim.opt.winborder = "rounded"
vim.opt.pumborder = "rounded"

vim.opt.laststatus = 3
vim.opt.cmdheight = 0
vim.opt.fillchars:append({ eob = " " })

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
    "PmenuSbar"
  }
})

require("catppuccin").setup({
  flavour = flavour,
  custom_highlights = function (colors)
    return { CursorLine = { bg = colors.none }, LineNr = { fg = colors.overlay0 } }
  end
})

vim.cmd.colorscheme("catppuccin-nvim")
