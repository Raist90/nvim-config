require("copilot").setup({
  suggestion = {
    enabled = false,
    auto_trigger = true,
    keymap = {
      accept = "<Tab>",
      accept_word = false,
      accept_line = false,
      next = "<M-]>",
      prev = "<M-[>",
      dismiss = "<C-]>",
    },
  },
  filetypes = {
    markdown = true,
    yaml = true,
  },
})
