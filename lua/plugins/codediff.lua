-- Deferred: loaded by the first :CodeDiff command.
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
