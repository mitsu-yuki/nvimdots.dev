local group = vim.api.nvim_create_augroup("nvimdots.completion", { clear = true })

vim.opt.completeopt = "menuone,noselect,popup,fuzzy"
vim.opt.autocomplete = true
vim.opt.complete = ".^5,w^5,b^5,u^5"

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
    -- 補完を提供しないサーバーでは何もしない
    if not client:supports_method("textDocument/completion") then
      return
    end

    -- 自動補完対象の文字を増やす
    local provider = client.server_capabilities.completionProvider
    local chars = provider.triggerCharacters or {}
    for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):gmatch(".") do
      table.insert(chars, c)
    end
    provider.triggerCharacters = chars

    vim.bo[args.buf].autocomplete = false
    vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
  end,
})

-- keymaps

-- 入力待ちのキーよりも先に処理をさせるヘルパー
local function feed(keys)
  vim.api.nvim_feedkeys(vim.keycode(keys), "ni", false)
end

vim.keymap.set("i", "<Tab>", function()
  if vim.fn.pumvisible() == 1 then
    feed("<C-n>")
  elseif vim.snippet.active({ direction = 1 }) then
    vim.snippet.jump(1)
  else
    feed("<Tab>")
  end
end, { desc = "Select next item or jump to next snippet field" })

vim.keymap.set("i", "<S-Tab>", function()
  if vim.fn.pumvisible() == 1 then
    feed("<C-p>")
  elseif vim.snippet.active({ direction = -1 }) then
    vim.snippet.jump(-1)
  else
    feed("<S-Tab>")
  end
end, { desc = "Select prev item or jump to next snippet field" })

vim.keymap.set("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
    return "<C-y>"
  end
  return "<CR>"
end, { expr = true, desc = "Confirm selected item" })
