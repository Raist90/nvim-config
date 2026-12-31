-- Deferred: loaded on VimEnter or on the first <leader>? press.
local loaded = false

local function load()
  if loaded then
    return
  end
  loaded = true
  vim.cmd.packadd("which-key.nvim")
  require("which-key").setup({
    -- delay between pressing a key and opening which-key (milliseconds)
    -- this setting is independent of vim.opt.timeoutlen
    delay = 0,
    preset = "helix",
    icons = {
      -- set icon mappings to true if you have a Nerd Font
      -- mappings = vim.g.have_nerd_font,
      mappings = false,
    },

    spec = {
      { "<leader>b", group = "Buffer" },
      { "<leader>f", group = "Find" },
      { "<leader>g", group = "Git" },
      { "<leader>h", group = "Hunk" },
      { "<leader>j", group = "Jump" },
      { "<leader>l", group = "LSP" },
      { "<leader>n", group = "Notification" },
      { "<leader>p", group = "Packages" },
      { "<leader>t", group = "Terminal" },
      { "<leader>q", group = "Quickfix" },
    },

    ---@type wk.Win.opts
    win = {
      border = "single",
    },
  })
end

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = load,
})

vim.keymap.set("n", "<leader>?", function()
  load()
  require("which-key").show({ global = false })
end, { desc = "Buffer Local Keymaps (which-key)" })
