local gh = require("nvimdots.utils.pack").gh
local group = vim.api.nvim_create_augroup("nvimdots.lsp", { clear = true })

vim.pack.add({ gh("neovim/nvim-lspconfig") }, { confirm = false })

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = false,
  virtual_lines = {
    format = function (d)
      return string.format("%s (%s: %s)", d.message, d.source, d.code)
    end,
  },
  float = { source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "\u{f057}",
      [vim.diagnostic.severity.WARN] = "\u{f071}",
      [vim.diagnostic.severity.INFO] = "\u{f05a}",
      [vim.diagnostic.severity.HINT] = "\u{ea61}",
    },
  },
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function (args)
    if vim.v.cmdbang == 1 then
      return
    end
    if #vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/formatting" }) == 0 then
      return
    end
    vim.lsp.buf.format({ bufnr = args.buf, timeout_ms = 1000 })
  end,
})

vim.lsp.enable({
  "emmylua_ls",
  "gopls",
  "golangci_lint_ls",
  "codebook",
})
