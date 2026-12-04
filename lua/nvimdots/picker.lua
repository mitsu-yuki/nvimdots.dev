local gh = require("nvimdots.utils.pack").gh

vim.pack.add({ gh("folke/snacks.nvim") }, { confirm = false })

local snacks = require("snacks")

---@type snacks.picker.Config
snacks.config.picker = {
  enabled = true,
  focus = "list",
  sources = {
    grep = { focus = "input" },
  },
}

if not snacks.did_setup then
  snacks.setup()
end

-- keymap
vim.keymap.set("n", "<C-f>", function ()
  snacks.picker.files()
end, { desc = "Pick file" }
)

vim.keymap.set("n", "<C-g>", function ()
  snacks.picker.grep()
end, { desc = "Live grep" }
)

vim.keymap.set({ "n", "x" }, "<C-t>g", function ()
  snacks.picker.grep_word()
end, { desc = "Grep word under cursor" }
)

vim.keymap.set("n", "<leader>b", function ()
  snacks.picker.buffers()
end, { desc = "Pick buffer" }
)
