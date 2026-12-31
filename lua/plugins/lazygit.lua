-- Deferred: loaded by the first LazyGit* command or <leader>gg.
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
