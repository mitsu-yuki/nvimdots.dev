local gh = require("nvimdots.utils.pack").gh

vim.pack.add({
  gh("catppuccin/nvim", { name = "catppuccin" }),
  gh("mvllow/modes.nvim"),
  gh("xiyaowong/transparent.nvim"),
}, { confirm = false })

-- options
vim.opt.winborder = "rounded"
vim.opt.pumborder = "rounded"

vim.opt.laststatus = 3
vim.opt.cmdheight = 0
vim.opt.fillchars:append({ eob = " " })


local flavor = "mocha"

require("catppuccin").setup({
  flavor = flavor,
  float = { transparent = true},
  custom_highlights = function(colors)
    return {
      CursorLine = { bg = colors.none},
      LineNr = {fg = colors.overlay0},
    }
  end,
})

vim.cmd.colorscheme("catppuccin-nvim")
