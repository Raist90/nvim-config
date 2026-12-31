-- Plugin setup, run once at startup. Order matters where noted.
-- Each module configures a plugin installed by vim.pack in init.lua.

require("plugins.catppuccin") -- colorscheme, first so every other plugin inherits it
require("plugins.snacks")
require("plugins.lazydev")
require("plugins.blink")
require("plugins.copilot")
require("plugins.fzf")
require("plugins.treesitter")
require("plugins.mason")
require("plugins.lsp")
require("plugins.conform")
require("plugins.gitsigns")
require("plugins.comment")
require("plugins.mini-pairs")
require("plugins.mini-files")
require("plugins.zen")

-- These four load on first use instead of at startup.
require("plugins.which-key")
require("plugins.flash")
require("plugins.lazygit")
require("plugins.codediff")
