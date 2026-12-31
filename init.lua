-- Plugins are installed and updated by Neovim's built-in vim.pack.
-- Commands: :packupdate updates plugins, :packdel removes them,
-- :checkhealth vim.pack checks state. The lockfile is nvim-pack-lock.json.

-- Rebuild treesitter parsers after nvim-treesitter is installed or updated.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name ~= "nvim-treesitter" or ev.data.kind == "delete" then
      return
    end
    if not ev.data.active then
      vim.cmd.packadd("nvim-treesitter")
    end
    vim.cmd("TSUpdate")
  end,
})

-- Loaded at startup, in the order their setup runs (see lua/plugins/init.lua).
vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
  "https://github.com/folke/snacks.nvim",
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
  "https://github.com/fang2hou/blink-copilot",
  "https://github.com/folke/lazydev.nvim",
  { src = "https://github.com/zbirenbaum/copilot.lua", name = "copilot" },
  "https://github.com/ibhagwan/fzf-lua",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/williamboman/mason.nvim",
  "https://github.com/williamboman/mason-lspconfig.nvim",
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
  "https://github.com/b0o/schemastore.nvim",
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/numToStr/Comment.nvim",
  "https://github.com/JoosepAlviste/nvim-ts-context-commentstring",
  "https://github.com/nvim-mini/mini.pairs",
  "https://github.com/nvim-mini/mini.files",
})

-- Installed and tracked like the rest but not on the runtimepath at startup.
-- lua/plugins/*.lua runs :packadd on each of these when its trigger fires.
vim.pack.add({
  "https://github.com/folke/which-key.nvim",
  "https://github.com/folke/flash.nvim",
  "https://github.com/kdheepak/lazygit.nvim",
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/esmuellert/codediff.nvim",
}, { load = function() end })

-- Load Neovim core
require("core")
-- Configure plugins
require("plugins")
require("ui")
