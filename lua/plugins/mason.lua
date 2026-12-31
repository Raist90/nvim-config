require("mason").setup({
  ui = {
    icons = {
      package_installed = "✓",
      package_pending = "➜",
      package_uninstalled = "✗",
    },
    border = "single",
  },
})

require("mason-lspconfig").setup({
  -- list of lsp for mason to install
  ensure_installed = {
    "html",
    "cssls",
    "eslint",
    "jsonls",
    "yamlls",
    "tailwindcss",
    "lua_ls",
    "graphql",
    "emmet_language_server",
    "bashls",
    "mdx_analyzer",
    "gopls",
    "marksman",
    "vue_ls",
    "vtsls",
    "prismals",
  },
})

require("mason-tool-installer").setup({
  -- list of formatter and linter for mason to install
  ensure_installed = {
    "markdownlint",
    "stylua", -- lua formatter
    "shfmt", -- sh formatter with bash support
    "pgformatter", -- sql formatter
  },
})
