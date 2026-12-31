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
|| . .||   ||. . || || . .||   ||. . || || . .||   ||. . || ||. . . . . . . ||
||. . ||   || . .|| ||. . ||   || . .|| ||. . ||   || . .|| || . | . . . . .||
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

vim.keymap.set("n", "<leader>c", function()
  require("snacks").bufdelete()
end, { desc = "Delete Buffer" })

vim.keymap.set("n", "<leader>bc", function()
  require("snacks").bufdelete.other()
end, { desc = "Delete Other Buffers" })
