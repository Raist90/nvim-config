-- Local plugin, not a git repository: loaded from disk instead of vim.pack.
vim.opt.rtp:prepend(vim.fn.expand("~/Examples/zen"))

require("zen").setup({
  window = {
    width = 120,
    height = 1,
  },
  zindex = 40,
})

vim.keymap.set("n", "<leader>Z", function()
  require("zen").toggle()
end, { desc = "Toggle Zen Mode" })
