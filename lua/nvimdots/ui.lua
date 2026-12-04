local gh = require("nvimdots.utils.pack").gh

vim.pack.add({
  gh("catppuccin/nvim", { name = "catppuccin" }),
  gh("xiyaowong/transparent.nvim"),
  gh("nvim-mini/mini.nvim"),
  gh("mvllow/modes.nvim"),
  gh("folke/snacks.nvim"),
}, { confirm = false })

-- message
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

-- color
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
    "BlinkCmpMenuBorder",
    "BlinkCmpScrollBarGutter",
  },
})
require("catppuccin").setup({
  flavour = flavour,
  custom_highlights = function (colors)
    return { CursorLine = { bg = colors.none }, LineNr = { fg = colors.overlay0 } }
  end,
  integrations = {
    blink_cmp = {
      style = "bordered",
    },
    mini = {
      enabled = true,
      indentscope_color = flavour,
    },
    snacks = {
      enabled = true,
      indent_scope_color = flavour,
    },
  },
})

vim.cmd.colorscheme("catppuccin-nvim")

-- mode color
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
  set_cursor = false,
  set_number = false,
  set_signcolumn = false,
})

-- icons
local icons = require("mini.icons")
icons.setup()
icons.mock_nvim_web_devicons()

-- statusline
vim.opt.showcmdloc = "statusline"
local statusline = require("mini.statusline")
---@return string
local function statusline_active()
  local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })
  local recording = vim.fn.reg_recording()
  if recording ~= "" then
    mode = ("%s (recording @%s)"):format(mode, recording)
  end
  return statusline.combine_groups({
    -- mode
    { hl = mode_hl, strings = { mode } },
    -- git, diagnostics
    {
      hl = "MinistatuslineDevinfo",
      strings = {
        statusline.section_git({ trunc_width = 120 }),
        statusline.section_diagnostics({ trunc_width = 120 }),
      },
    },
    "%<",                                                      -- 幅が足りないときはここから切り詰める
    { hl = "MinistatuslineFilename", strings = { "%f%m%r" } }, -- %f: 相対パス, %m: 変更([+])のやつ, %r: RO
    "%=",                                                      -- ここから右寄せ
    { hl = "MinistatuslineFilename", strings = { "%S" } },     -- 入力中のキー
    { hl = "MinistatuslineFileinfo", strings = { statusline.section_fileinfo({ trunc_width = 120 }) } },
    { hl = mode_hl, strings = { "%4p%%" } },
  })
end
statusline.setup({ content = { active = statusline_active } })

-- indent
local snacks = require("snacks")
---@type snacks.indent.Config | { }
snacks.config.indent = {
  enabled = true,
  animate = { enabled = false },
  chunk = {
    enabled = true,
    char = {
      corner_top = "╭",
      corner_bottom = "╰",
    },
  },
}
