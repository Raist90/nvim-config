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

-- Loaded at startup, in the order their setup runs (see the plugin setup
-- sections further down this file).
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
-- The "Deferred plugins" section below runs :packadd on each of these when
-- its trigger fires.
vim.pack.add({
  "https://github.com/folke/which-key.nvim",
  "https://github.com/folke/flash.nvim",
  "https://github.com/kdheepak/lazygit.nvim",
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/esmuellert/codediff.nvim",
}, { load = function() end })

-- Load Neovim core
require("core")

-- ===========================================================================
-- Plugin setup, run once at startup.
-- Plugins are installed by vim.pack above; this part only configures them.
-- Order matters where noted: catppuccin sets the colorscheme first, blink loads
-- before the LSP config that reads its capabilities.
-- ===========================================================================

-- ---------------------------------------------------------------------------
-- Colorscheme, first so every other plugin inherits it
-- ---------------------------------------------------------------------------
require("catppuccin").setup({
  float = {
    solid = true,
    transparent = true,
  },
  styles = {
    -- keywords = { "bold" },
    -- functions = { "bold" },
  },
  no_italic = true,
  transparent_background = true,
  integrations = {
    blink_cmp = {
      style = "bordered",
    },
    diffview = true,
    fzf = true,
    neotree = true,
    dashboard = true,
    notify = true,
    treesitter = true,
    which_key = true,
    gitsigns = {
      enabled = true,
      transparent = true,
    },
    mason = true,
    mini = {
      enabled = true,
    },
    snacks = {
      enabled = true,
      -- indent_scope_color = "surface2",
      indent_scope_color = "lavender",
    },
    flash = true,
  },
  custom_highlights = function(colors)
    return {
      CursorLineNr = { fg = colors.text, style = { "bold" } },
      WinSeparator = { fg = colors.surface0 },

      BlinkCmpMenuBorder = { link = "FloatBorder" },

      LazyGitBorder = { fg = colors.lavender },

      WinbarActive = { bg = colors.surface0, fg = colors.blue, style = { "bold" } },
      WinbarInactive = { fg = colors.subtext1, style = { "bold" } },
      WinbarModeActive = { bg = colors.blue, fg = colors.base, style = { "bold" } },
      WinbarModeInactive = { bg = colors.subtext0, fg = colors.base },
      WinbarSeparator = { fg = colors.surface0 },
      WinbarSeparatorActive = { bg = colors.surface0, fg = colors.blue },
      WinbarSeparatorInactive = { fg = colors.subtext0 },

      Statusline = { fg = colors.text, bg = "NONE" },
      StatuslineGit = { bg = "NONE", fg = colors.blue, style = { "bold" } },
      StatuslineLSP = { bg = "NONE", fg = colors.text },
      StatuslineLSPBracket = { bg = "NONE", fg = colors.blue, style = { "bold" } },
      StatuslineError = { fg = colors.red },
      StatuslineWarn = { fg = colors.yellow },
      StatuslineInfo = { fg = colors.sky },
      StatuslineHint = { fg = colors.teal },
      StatuslineTime = { fg = colors.text, style = { "bold" } },

      LsplorerNormal = { fg = colors.text },
      LsplorerNormalNC = { fg = colors.subtext0 },
      LsplorerDirectory = { fg = colors.blue },
      LsplorerDirectoryNC = { fg = colors.subtext0 },
      LsplorerSelected = { fg = colors.text },
      LsplorerWinbarActive = { fg = colors.blue },
      LsplorerWinbarInactive = { fg = colors.subtext0 },

      GitSignsCurrentLineBlame = { fg = colors.overlay1 },
    }
  end,
})
vim.cmd("colorscheme catppuccin-mocha")

-- ---------------------------------------------------------------------------
-- snacks.nvim
-- ---------------------------------------------------------------------------
---@diagnostic disable: missing-fields
require("snacks").setup({
  -- your configuration comes here
  -- or leave it empty to use the default settings
  -- refer to the configuration section below
  bigfile = { enabled = true },
  dashboard = {
    enabled = true,
    preset = {
      header = [[
=================     ===============     ===============   ========  ========
\ . . . . . . .\   //. . . . . . .\   //. . . . . . .\  \. . .\// . . //
||. . ._____. . .|| ||. . ._____. . .|| ||. . ._____. . .|| || . . .\/ . . .||
|| . .||   ||. . || ||. .||   ||. . || || . .||   ||. . || ||. . . . . . . ||
||. . ||   || . .|| ||. . ||   ||. .|| ||. . ||   ||. .|| || . | . . . . .||
|| . .||   ||. _-|| ||-_ .||   ||. . || || . .||   ||. _-|| ||-_.|\ . . . . ||
||. . ||   ||-'  || ||  `-||   || . .|| ||. . ||   ||-'  || ||  `|\_ . .|. .||
|| . _||   ||    || ||    ||   ||_ . || || . _||   ||    || ||   |\ `-_/| . ||
||_-' ||  .|/    || ||    \|.  || `-_|| ||_-' ||  .|/    || ||   | \  / |-_.||
||    ||_-'      || ||      `-_||    || ||    ||_-'      || ||   | \  / |  `||
||    `'         || ||         `'    || ||    `'         || ||   | \  / |   ||
||            .===' `===.         .==='.`===.         .===' /==. |  \/  |   ||
||         .=='   \_|-_ `===. .==='   _|_   `===. .===' _-|/   `==  \/  |   ||
||      .=='    _-'    `-_  `='    _-'   `-_    `='  _-'   `-_  /|  \/  |   ||
||   .=='    _-'          '-__\._-'         '-_./__-'         `' |. /|  |   ||
||.=='    _-'                                                     `' |  /==.||
=='    _-'                        N E O V I M                         \/   `==
\   _-'                                                                `-_   /
 `''                                                                      ``'
]],
    },
    -- The default layout ends with a "startup" section that reads
    -- lazy.nvim's stats. Override it so the dashboard works without lazy.
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
    },
  },
  indent = {
    enabled = true,
    indent = {
      hl = "SnacksIndent",
      -- char = "┊",
    },
    animate = {
      enabled = false,
    },
    scope = {
      enabled = true,
    },
  },
  input = { enabled = true },
  lazygit = { enabled = false },
  notifier = { enabled = true },
  quickfile = { enabled = false },
  picker = { enabled = false },
  scope = { enabled = true },
  statuscolumn = { enabled = false },
  terminal = {
    enabled = false,
    win = {
      height = 0.3,
    },
  },
  words = { enabled = false },
  zen = { enabled = false, toggles = { dim = false }, show = { statusline = true } },
  styles = {
    notification = {
      relative = "editor",
      border = "single",
    },
    notification_history = {
      relative = "editor",
      border = "single",
    },
    zen = {
      enter = true,
      fixbuf = false,
      minimal = false,
      width = 0.7,
      height = 0,
      backdrop = {
        transparent = false,
        blend = 70,
      },
      keys = { q = false },
      zindex = 40,
      wo = {
        winhighlight = "NormalFloat:Normal",
      },
      w = {
        snacks_main = true,
      },
    },
  },
})
---@diagnostic enable: missing-fields

vim.keymap.set("n", "<leader>c", function()
  require("snacks").bufdelete()
end, { desc = "Delete Buffer" })

vim.keymap.set("n", "<leader>bc", function()
  require("snacks").bufdelete.other()
end, { desc = "Delete Other Buffers" })

-- ---------------------------------------------------------------------------
-- lazydev.nvim
-- ---------------------------------------------------------------------------
-- Configures Lua LSP for your Neovim config, runtime and plugins
-- used for completion, annotations and signatures of Neovim apis
require("lazydev").setup({
  library = {
    -- Load luvit types when the `vim.uv` word is found
    { path = "${3rd}/luv/library", words = { "vim%.uv" } },
  },
})

-- ---------------------------------------------------------------------------
-- blink.cmp
-- ---------------------------------------------------------------------------
--- @type blink.cmp.Config
require("blink.cmp").setup({
  enabled = function()
    return not vim.tbl_contains({ "copilot-chat" }, vim.bo.filetype)
  end,

  -- 'default' (recommended) for mappings similar to built-in completions
  --   <c-y> to accept ([y]es) the completion.
  --    This will auto-import if your LSP supports it.
  --    This will expand snippets if the LSP sent a snippet.
  -- 'super-tab' for tab to accept
  -- 'enter' for enter to accept
  -- 'none' for no mappings
  --
  -- For an understanding of why the 'default' preset is recommended,
  -- you will need to read `:help ins-completion`
  --
  -- No, but seriously. Please read `:help ins-completion`, it is really good!
  --
  -- All presets have the following mappings:
  -- <tab>/<s-tab>: move to right/left of your snippet expansion
  -- <c-space>: Open menu or open docs if already open
  -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
  -- <c-e>: Hide menu
  -- <c-k>: Toggle signature help
  --
  -- See :h blink-cmp-config-keymap for defining your own keymap
  keymap = {
    preset = "none",
    ["<C-x>"] = { "show", "show_documentation", "hide_documentation" },
    ["<C-e>"] = { "hide", "fallback" },

    ["<Enter>"] = {
      function(cmp)
        if cmp.snippet_active() then
          return cmp.accept()
        else
          return cmp.select_and_accept()
        end
      end,
      "snippet_forward",
      "fallback",
    },

    ["<Up>"] = { "select_prev", "fallback" },
    ["<Down>"] = { "select_next", "fallback" },
    ["<C-p>"] = { "select_prev", "fallback_to_mappings" },
    ["<C-n>"] = { "select_next", "fallback_to_mappings" },

    -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
    --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
  },

  appearance = {
    -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
    -- Adjusts spacing to ensure icons are aligned
    nerd_font_variant = "mono",
    use_nvim_cmp_as_default = true,
  },

  completion = {
    -- By default, you may press `<c-space>` to show the documentation.
    -- Optionally, set `auto_show = true` to show the documentation after a delay.
    documentation = { auto_show = true, auto_show_delay_ms = 500, window = { border = "single" } },

    menu = {
      border = "single",
    },

    -- trigger = { prefetch_on_insert = false },
  },

  -- Shows a signature help window while you type arguments for a function
  signature = { enabled = false, window = { border = "single", show_documentation = true } },

  sources = {
    default = { "lsp", "copilot", "path", "lazydev" },
    providers = {
      copilot = { name = "copilot", module = "blink-copilot", score_offset = 100, async = true },
      lazydev = { module = "lazydev.integrations.blink", score_offset = 100 },
    },
  },

  -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
  -- which automatically downloads a prebuilt binary when enabled.
  --
  -- By default, we use the Lua implementation instead, but you may enable
  -- the rust implementation via `'prefer_rust_with_warning'`
  --
  -- See :h blink-cmp-config-fuzzy for more information
  fuzzy = { implementation = "prefer_rust_with_warning" },
})

-- ---------------------------------------------------------------------------
-- copilot.lua
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- fzf-lua
-- ---------------------------------------------------------------------------
local map = require("util").map

require("fzf-lua").setup({
  "default",
  actions = {
    files = {
      ["ctrl-h"] = require("fzf-lua").actions.toggle_ignore,
      ["enter"] = require("fzf-lua").actions.file_edit_or_qf,
      ["ctrl-r"] = require("fzf-lua").actions.toggle_hidden,
    },
  },
  grep = {
    hidden = false,
  },
  keymap = {
    buffers = {
      true,
      ["ctrl-q"] = "select-all+accept",
    },
    builtin = {
      true,
      ["<C-d>"] = "preview-page-down",
      ["<C-u>"] = "preview-page-up",
    },
    fzf = {
      true,
      ["ctrl-d"] = "preview-page-down",
      ["ctrl-u"] = "preview-page-up",
      ["ctrl-q"] = "select-all+accept",
    },
  },
  defaults = {
    file_icons = false,
  },
  fzf_opts = {
    ["--layout"] = "reverse",
  },
  winopts = {
    border = "single",
    preview = {
      border = "single",
    },
  },
})

map("<leader>ff", require("fzf-lua").files, "Find Files")
map("<leader>fw", require("fzf-lua").live_grep, "Find Words")
map("<leader>f/", require("fzf-lua").lgrep_curbuf, "Grep current buffer")
map("<leader>gh", require("fzf-lua").git_bcommits, "Git History")
map("<leader>fh", require("fzf-lua").git_hunks, "Find Git hunks")
map("<leader>fb", require("fzf-lua").buffers, "Find buffers")
map("<leader>fs", require("fzf-lua").lsp_document_symbols, "Find symbols")
map("<leader>fS", require("fzf-lua").lsp_workspace_symbols, "Find all symbols")
map("<leader>f?", require("fzf-lua").helptags, "Search help")
map("<leader>fd", require("fzf-lua").diagnostics_document, "Find diagnostics")
map("<leader>fD", require("fzf-lua").diagnostics_workspace, "Find all diagnostics")
map("gd", require("fzf-lua").lsp_definitions, "Goto definition")
map("gD", require("fzf-lua").lsp_declarations, "Goto declaration")
map("gI", require("fzf-lua").lsp_implementations, "Goto implementation")
map("gy", require("fzf-lua").lsp_definitions, "Goto type definition")
map("<leader>jj", require("fzf-lua").jumps, "Search jumplist")
map("<leader>ft", require("fzf-lua").colorschemes, "Search themes")
map("<leader>fc", require("fzf-lua").git_commits, "Search git commits")
map("<leader>fm", require("fzf-lua").manpages, "Search manpages")
map("grr", require("fzf-lua").lsp_references, "Find references")
map("<leader>fk", require("fzf-lua").keymaps, "Find keymaps")
map("<leader>fq", require("fzf-lua").quickfix, "Find quickfix items")
map("gra", function()
  -- https://github.com/ibhagwan/fzf-lua/issues/1295
  require("fzf-lua").lsp_code_actions({
    previewer = false,
  })
end, "LSP Code Actions")

require("fzf-lua").register_ui_select()

-- ---------------------------------------------------------------------------
-- nvim-treesitter
-- ---------------------------------------------------------------------------
-- https://mhpark.me/posts/update-treesitter-main/
local ts = require("nvim-treesitter")
local parsers = {
  "bash",
  "comment",
  "css",
  "diff",
  "dockerfile",
  "git_config",
  "gitcommit",
  "gitignore",
  "go",
  "html",
  "http",
  "javascript",
  "jsdoc",
  "json",
  "json5",
  "lua",
  "make",
  "markdown",
  "markdown_inline",
  "prisma",
  "regex",
  "scss",
  "sql",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "vue",
  "yaml",
}

for _, parser in ipairs(parsers) do
  ts.install(parser)
end

-- Not every tree-sitter parser is the same as the file type detected
-- So the patterns need to be registered more cleverly
local patterns = {}
for _, parser in ipairs(parsers) do
  local parser_patterns = vim.treesitter.language.get_filetypes(parser)
  for _, pp in pairs(parser_patterns) do
    table.insert(patterns, pp)
  end
end

vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.wo[0][0].foldmethod = "expr"
vim.api.nvim_command("set nofoldenable")

vim.api.nvim_create_autocmd("FileType", {
  pattern = patterns,
  callback = function()
    vim.treesitter.start()
  end,
})

-- ---------------------------------------------------------------------------
-- mason
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- LSP
-- ---------------------------------------------------------------------------
local on_attach = require("util").on_attach

local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = true })
local detach_augroup = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if
      not client
      or not client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf)
    then
      return
    end

    -- Several clients may attach to the same buffer; register once per buffer.
    if vim.b[event.buf].lsp_highlight_attached then
      return
    end
    vim.b[event.buf].lsp_highlight_attached = true

    -- The following two autocommands are used to highlight references of the
    -- word under your cursor when your cursor rests there for a little while.
    --    See `:help CursorHold` for information about when this is executed
    --
    -- When you move your cursor, the highlights will be cleared (the second autocommand).
    vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
      buffer = event.buf,
      group = highlight_augroup,
      callback = vim.lsp.buf.document_highlight,
    })

    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
      buffer = event.buf,
      group = highlight_augroup,
      callback = vim.lsp.buf.clear_references,
    })
  end,
})

-- Registered once (not per buffer), so detaching one buffer doesn't drop
-- the autocmds belonging to other buffers.
vim.api.nvim_create_autocmd("LspDetach", {
  group = detach_augroup,
  callback = function(event)
    vim.api.nvim_buf_call(event.buf, vim.lsp.buf.clear_references)
    vim.api.nvim_clear_autocmds({ group = highlight_augroup, buffer = event.buf })
    vim.b[event.buf].lsp_highlight_attached = nil
  end,
})

-- Diagnostic Config
-- See :help vim.diagnostic.Opts
vim.diagnostic.config({
  float = { border = "single", source = "if_many" },
  severity_sort = false,
  underline = true,
  virtual_lines = false,
  virtual_text = false,
})

-- LSP servers and clients are able to communicate to each other what features they support.
--  By default, Neovim doesn't support everything that is in the LSP specification.
--  When you add blink.cmp, luasnip, etc. Neovim now has *more* capabilities.
--  So, we create new capabilities with blink.cmp, and then broadcast that to the servers.
local capabilities = require("blink.cmp").get_lsp_capabilities()
-- enable snippet
capabilities.textDocument.completion.completionItem.snippetSupport = true

-- lsp server config

-- html: disable wrap line
vim.lsp.config("html", {
  settings = {
    html = {
      format = {
        wrapLineLength = 0,
      },
    },
  },
})
-- json: validate using schema and pull from schemastore
vim.lsp.config("jsonls", {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
})
-- lua: recognize "vim" and "mp" global
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim", "mp" },
      },
    },
  },
  on_attach = on_attach,
})

vim.lsp.config("vue_ls", {
  settings = {
    vue = {
      server = {
        includeLanguages = { "vue", "typescript" },
      },
    },
  },
  init_options = {
    -- https://github.com/mason-org/mason-lspconfig.nvim/issues/587
    typescript = {
      tsdk = "",
    },
    vue = {
      hybridMode = false,
    },
  },
  on_attach = on_attach,
})

vim.lsp.config("emmet_language_server", {
  filetypes = { "html", "css", "typescriptreact", "javascriptreact", "vue" },
})

vim.lsp.config("eslint", {
  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "vue",
    "graphql",
    "gql",
  },
})

-- ---------------------------------------------------------------------------
-- conform.nvim
-- ---------------------------------------------------------------------------
require("conform").setup({
  notify_on_error = false,
  format_on_save = function(bufnr)
    -- Disable "format_on_save lsp_fallback" for languages that don't
    -- have a well standardized coding style. You can add additional
    -- languages here or re-enable it for the disabled ones.
    local disable_filetypes = { c = true, cpp = true, sh = true }
    local lsp_format_opt
    if disable_filetypes[vim.bo[bufnr].filetype] then
      lsp_format_opt = "never"
    else
      lsp_format_opt = "fallback"
    end
    return {
      timeout_ms = 500,
      lsp_format = lsp_format_opt,
    }
  end,
  formatters_by_ft = {
    go = { "goimports" },
    lua = { "stylua" },
    markdown = { "markdownlint" },
    sql = { "pg_format" },
    -- Conform can also run multiple formatters sequentially
    -- python = { "isort", "black" },
    --
    -- You can use 'stop_after_first' to run the first available formatter from the list
    -- javascript = { "prettierd", "prettier", stop_after_first = true },
  },
})

-- Register the conform format command
vim.api.nvim_create_user_command("Format", function(args)
  local range = nil
  if args.count ~= -1 then
    local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
    range = {
      start = { args.line1, 0 },
      ["end"] = { args.line2, end_line:len() },
    }
  end
  require("conform").format({ async = true, lsp_format = "fallback", range = range })
end, { range = true })

-- ---------------------------------------------------------------------------
-- gitsigns.nvim
-- ---------------------------------------------------------------------------
-- Adds git related signs to the gutter, as well as utilities for managing changes
require("gitsigns").setup({
  current_line_blame = true,
  current_line_blame_opts = {
    virt_text = true,
    virt_text_pos = "eol",
    delay = 1000,
  },
  current_line_blame_formatter = "<author>, <author_time:%R> ",
  preview_config = {
    border = "single",
  },
  on_attach = function(bufnr)
    local gs = require("gitsigns")

    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end

    -- Navigation
    map("n", "]c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        gs.nav_hunk("next")
      end
    end, { desc = "Git: Next hunk" })

    map("n", "[c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        gs.nav_hunk("prev")
      end
    end, { desc = "Git: Previous hunk" })

    -- Actions
    map("n", "<leader>hs", gs.stage_hunk, { desc = "Git: Stage hunk" })
    map("n", "<leader>hr", gs.reset_hunk, { desc = "Git: Reset hunk" })

    map("v", "<leader>hs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { desc = "Git: Stage hunk (visual)" })

    map("v", "<leader>hr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { desc = "Git: Reset hunk (visual)" })

    map("n", "<leader>hS", gs.stage_buffer, { desc = "Git: Stage buffer" })
    map("n", "<leader>hR", gs.reset_buffer, { desc = "Git: Reset buffer" })
    map("n", "<leader>hp", gs.preview_hunk, { desc = "Git: Preview hunk" })
    map("n", "<leader>hi", gs.preview_hunk_inline, { desc = "Git: Preview hunk inline" })

    map("n", "<leader>hb", function()
      gs.blame_line({ full = true })
    end, { desc = "Git: Blame line (full)" })

    map("n", "<leader>hd", gs.diffthis, { desc = "Git: Diff against index" })

    map("n", "<leader>hD", function()
      gs.diffthis("~")
    end, { desc = "Git: Diff against last commit" })

    map("n", "<leader>hQ", function()
      gs.setqflist("all")
    end, { desc = "Git: Populate quickfix list (all hunks)" })
    map("n", "<leader>hq", gs.setqflist, { desc = "Git: Populate quickfix list (current file)" })

    -- Toggles
    map("n", "<leader>ht", gs.toggle_deleted, { desc = "Git: Toggle deleted" })

    -- Text object
    map({ "o", "x" }, "ih", gs.select_hunk, { desc = "Git: Select hunk" })
  end,
})

-- ---------------------------------------------------------------------------
-- Comment.nvim
-- ---------------------------------------------------------------------------
---@diagnostic disable-next-line: missing-fields
require("Comment").setup({
  pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
})

-- ---------------------------------------------------------------------------
-- mini.pairs
-- ---------------------------------------------------------------------------
require("mini.pairs").setup({})

-- ---------------------------------------------------------------------------
-- mini.files
-- ---------------------------------------------------------------------------
require("mini.files").setup({
  -- Disable icons
  content = { prefix = function() end },

  -- Open mini files in the current work directory
  vim.keymap.set("n", "<leader>e", function()
    local buf_name = vim.api.nvim_buf_get_name(0)
    local path = vim.fn.filereadable(buf_name) == 1 and buf_name or vim.fn.getcwd()
    MiniFiles.open(path)
    MiniFiles.reveal_cwd()
  end, { desc = "Open Files" }),

  mappings = {
    close = "q",
    reset = "<BS>",
  },

  options = {
    use_as_default_explorer = false,
  },
})

-- ---------------------------------------------------------------------------
-- zen (local plugin, not a git repository: loaded from disk instead of vim.pack)
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- Deferred plugins
-- Added with `{ load = function() end }` in init.lua, so they are installed and
-- tracked but not on the runtimepath. Each block runs :packadd when its trigger
-- fires, then sets the plugin up once.
-- ---------------------------------------------------------------------------

-- which-key: loaded on VimEnter or on the first <leader>? press.
do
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
end

-- flash.nvim: loaded on the first flash key press.
do
  local loaded = false

  local function load()
    if not loaded then
      loaded = true
      vim.cmd.packadd("flash.nvim")
      ---@type Flash.Config
      require("flash").setup({
        modes = {
          char = {
            enabled = false,
          },
        },
      })
    end
    return require("flash")
  end

  -- stylua: ignore start
  local function map(lhs, modes, action, desc)
    vim.keymap.set(modes, lhs, function()
      action(load())
    end, { desc = desc })
  end

  map("s", { "n", "x", "o" }, function(flash) flash.jump() end, "Flash")
  map("S", { "n", "x", "o" }, function(flash) flash.treesitter() end, "Flash Treesitter")
  map("r", "o", function(flash) flash.remote() end, "Remote Flash")
  map("R", { "o", "x" }, function(flash) flash.treesitter_search() end, "Treesitter Search")
  map("<c-s>", "c", function(flash) flash.toggle() end, "Toggle Flash Search")
  -- stylua: ignore end
end

-- lazygit.nvim: loaded by the first LazyGit* command or <leader>gg.
do
  local loaded = false

  local function load()
    if loaded then
      return
    end
    loaded = true
    vim.cmd.packadd("lazygit.nvim")
  end

  -- Placeholder commands that load the plugin, then hand over to the real ones,
  -- which :packadd defines with the same names and which replace these stubs.
  for _, name in ipairs({
    "LazyGit",
    "LazyGitConfig",
    "LazyGitCurrentFile",
    "LazyGitFilter",
    "LazyGitFilterCurrentFile",
  }) do
    vim.api.nvim_create_user_command(name, function()
      load()
      vim.cmd(name)
    end, {})
  end

  vim.keymap.set("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "LazyGit" })
end

-- codediff.nvim: loaded by the first :CodeDiff command.
do
  local loaded = false

  local function load()
    if loaded then
      return
    end
    loaded = true
    vim.cmd.packadd("nui.nvim")
    vim.cmd.packadd("codediff.nvim")
  end

  -- Placeholder command that loads the plugin, then calls the same entry point
  -- the real :CodeDiff command uses. :packadd replaces this stub.
  vim.api.nvim_create_user_command("CodeDiff", function(opts)
    load()
    require("codediff.commands").vscode_diff(opts)
  end, {
    nargs = "*",
    bang = true,
    range = true,
    complete = function(arg_lead, cmd_line)
      load()
      return require("codediff.commands").complete(arg_lead, cmd_line)
    end,
    desc = "Live code review workspace for Neovim",
  })
end

-- Load UI
require("ui")
