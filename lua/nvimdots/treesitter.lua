local gh = require("nvimdots.utils.pack").gh
local group = vim.api.nvim_create_augroup("nvimdots.treesitter", { clear = true })

-- PackChangedはvim.pack.add()より前に書く必要がある
vim.api.nvim_create_autocmd("PackChanged", {
  group = group,
  ---@param ev vim.api.keyset.create_autocmd.callback_args
  callback = function (ev)
    ---@type vim.event.packchanged.data
    local data = ev.data
    if data.spec.name ~= "nvim-treesitter" or data.kind ~= "update" then
      return
    end
    if not data.active then
      vim.cmd.packadd("nvim-treesitter")
    end
    vim.cmd("TSUpdate")
  end,
})

vim.pack.add({
  gh("nvim-treesitter/nvim-treesitter"),
}, { confirm = false })

require("nvim-treesitter").install({
  -- Neovim
  "lua",
  "luadoc",
  "vim",
  "vimdoc",
  "query",
  -- Go
  "go",
  "gomod",
  "gosum",
  "gowork",
  -- setting files
  "yaml",
  "json",
  "toml",
  "dockerfile",
  "make",
  "kconfig",
  "git_config",
  "gitattributes",
  "gitignore",
  -- text
  "markdown",
  "markdown_inline",
  "diff",
  "gitcommit",
  "git_rebase",
  "regex",
  -- other lang
  "bash",
  "c",
  "cpp",
  "rust",
  "python",
  "perl",
  "julia",
  -- web
  "html",
  "css",
  "javascript",
  "typescript",
  "svelte",
  "vue",
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function (args)
    if not pcall(vim.treesitter.start, args.buf) then
      return
    end
    vim.opt_local.foldmethod = "expr"
    vim.opt_local.foldexpr = "v:lua vim.treesitter.foldexpr()"
  end,
})

vim.opt.foldlevel = 99
