-- Deferred: loaded on the first flash key press.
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
