local gh = require("nvimdots.utils.pack").gh

vim.pack.add({
  gh("saghen/blink.cmp", { version = vim.version.range("1.*") }),
  gh("rafamadriz/friendly-snippets"),
}, { confirm = false })

---@diagnostic disable: missing-fields
require("blink.cmp").setup(
  {
    keymap = {
      preset = "enter",
      -- 候補の移動→スニペット移動→カッコの外へと移動(neotab)
      ["<Tab>"] = {
        "select_next",
        "snippet_forward",
        function ()
          vim.api.nvim_feedkeys(vim.keycode("<Plug>(neotab-out)"), "mi", false)
        end,
      },
      ["<S-Tab>"] = {
        "select_prev",
        "snippet_backward",
        function ()
          vim.api.nvim_feedkeys(vim.keycode("<Plug>(neotab-reverse)"), "mi", false)
        end,
      },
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
  } --[[@as blink.cmp.Config]]
)
