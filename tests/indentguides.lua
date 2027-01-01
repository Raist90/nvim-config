vim.opt.rtp:prepend(vim.fn.getcwd())
vim.o.columns = 120
vim.o.lines = 30
vim.o.list = true
vim.o.listchars = "tab:» ,trail:·,nbsp:␣"

-- Give the two guide sources distinct colors so the regression test can see
-- whether blank and indented lines render through the same highlight.
vim.api.nvim_set_hl(0, "Whitespace", { fg = 0x45475a })
vim.api.nvim_set_hl(0, "IndentGuide", { fg = 0x313244 })

require("indentguides")

local failures = 0

local function fail(message)
  failures = failures + 1
  io.stderr:write("FAIL: " .. message .. "\n")
end

local function eq(actual, expected, message)
  if actual ~= expected then
    fail(string.format("%s: expected %q, got %q", message, tostring(expected), tostring(actual)))
  end
end

local function truthy(value, message)
  if not value then
    fail(message)
  end
end

local function item_count(str, key)
  local count = 0
  for item in str:gmatch("[^,]+") do
    if item:match("^([^:]+):") == key then
      count = count + 1
    end
  end
  return count
end

local function item_value(str, key)
  for item in str:gmatch("[^,]+") do
    local k, value = item:match("^([^:]+):(.*)$")
    if k == key then
      return value
    end
  end
end

local function setup_buf(lines, opts)
  opts = opts or {}
  if #vim.api.nvim_list_wins() > 1 then
    vim.cmd("only!")
  end
  vim.o.columns = 120
  vim.cmd("enew!")
  local buf = vim.api.nvim_get_current_buf()
  vim.wo.number = false
  vim.wo.relativenumber = false
  vim.wo.signcolumn = "no"
  vim.wo.foldcolumn = "0"
  vim.wo.wrap = false
  vim.wo.breakindent = false
  vim.wo.cursorline = false
  vim.wo.list = true
  vim.wo.listchars = vim.o.listchars
  vim.bo.swapfile = false
  local expandtab = opts.expandtab ~= false
  local sw = opts.shiftwidth or 2
  local ts = opts.tabstop or 2
  vim.cmd(string.format("setlocal %s shiftwidth=%d tabstop=%d", expandtab and "expandtab" or "noexpandtab", sw, ts))
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo.filetype = opts.ft or "text"
  if vim.bo.filetype == "lua" then
    local ok, err = pcall(vim.treesitter.start, buf, "lua")
    truthy(ok, "expected lua treesitter parser to start: " .. tostring(err))
  end
  return buf
end

local function screen_pos(row, col, win)
  local target = win or vim.api.nvim_get_current_win()
  local info = vim.fn.getwininfo(target)[1]
  return info.winrow + row - 1, info.textoff + col + 1
end

local function cell(row, col, win)
  vim.cmd("redraw!")
  local screen_row, screen_col = screen_pos(row, col, win)
  return vim.fn.screenstring(screen_row, screen_col)
end

local function attr(row, col, win)
  vim.cmd("redraw!")
  local screen_row, screen_col = screen_pos(row, col, win)
  return vim.fn.screenattr(screen_row, screen_col)
end

local function screen_cell(screen_row, col, win)
  vim.cmd("redraw!")
  local target = win or vim.api.nvim_get_current_win()
  local info = vim.fn.getwininfo(target)[1]
  return vim.fn.screenstring(screen_row, info.textoff + col + 1)
end

-- listchars stays entirely user owned
do
  setup_buf({ "  foo" }, { ft = "text", shiftwidth = 2 })
  local lcs = vim.wo.listchars
  eq(item_value(lcs, "leadmultispace"), nil, "no leadmultispace injected for spaces")
  eq(item_value(lcs, "leadtab"), nil, "no leadtab injected for spaces")
  eq(item_value(lcs, "trail"), "·", "trail preserved")
  eq(item_value(lcs, "nbsp"), "␣", "nbsp preserved")
  eq(item_value(lcs, "tab"), "» ", "tab preserved")

  setup_buf({ "\tfoo" }, { ft = "text", shiftwidth = 4, tabstop = 4, expandtab = false })
  lcs = vim.wo.listchars
  eq(item_value(lcs, "leadmultispace"), nil, "no leadmultispace injected for tabs")
  eq(item_value(lcs, "leadtab"), nil, "no leadtab injected for tabs")
  eq(item_value(lcs, "tab"), "» ", "tab still preserved for tabs buffer")
  eq(item_count(lcs, "tab"), 1, "single tab entry")

  local custom = "leadmultispace:▏  ,trail:·,nbsp:␣,tab:» "
  vim.wo.listchars = custom
  vim.cmd("setlocal shiftwidth=4")
  eq(vim.wo.listchars, custom, "user listchars untouched when shiftwidth changes")
end

-- screen: indented lines get extmark guides
do
  setup_buf({ "local t = {", "  a = 1,", "    b = 2,", "}" }, { ft = "text", shiftwidth = 2 })
  eq(cell(2, 0), "│", "guide at first indent level")
  eq(cell(2, 1), " ", "padding after guide")
  eq(cell(2, 2), "a", "text after indent")
  eq(cell(3, 0), "│", "guide at level 1 on deeper line")
  eq(cell(3, 2), "│", "guide at level 2 on deeper line")
  eq(cell(3, 4), "b", "text after double indent")
  eq(cell(1, 0), "l", "unindented line has no guide")
end

-- blank and indented guides use the same highlight
do
  setup_buf({ "  foo", "", "  bar" }, { ft = "text", shiftwidth = 2 })
  eq(cell(1, 0), "│", "indented guide present")
  eq(cell(2, 0), "│", "blank guide present")
  eq(attr(1, 0), attr(2, 0), "blank and indented guides share one highlight")
end

-- screen: blank lines use treesitter and shiftwidth
do
  setup_buf({
    "function f()",
    "",
    "  if x then",
    "    ",
    "    foo()",
    "",
    "  end",
    "",
    "end",
  }, { ft = "lua", shiftwidth = 2 })
  eq(cell(2, 0), "│", "blank after function opening")
  eq(cell(2, 1), " ", "blank guide padding")
  eq(cell(4, 0), "│", "whitespace line inside if, level 1")
  eq(cell(4, 2), "│", "whitespace line inside if, level 2")
  eq(cell(4, 1) ~= "·", true, "whitespace line hides trail dots")
  eq(cell(4, 3) ~= "·", true, "whitespace line hides trail dots at second level")
  eq(cell(6, 0), "│", "blank before if end, level 1")
  eq(cell(6, 2), "│", "blank before if end, level 2")
  eq(cell(8, 0), "│", "blank before function end, level 1")
  eq(cell(8, 2) ~= "│", true, "blank before function end has no second level")
end

-- screen: top-level blank lines get no guides
do
  setup_buf({ "local a = 1", "", "local b = 2" }, { ft = "lua", shiftwidth = 2 })
  eq(cell(2, 0) ~= "│", true, "top-level blank line has no guides")
end

-- screen: fallback without parser uses neighbor indents
do
  setup_buf({ "  foo", "", "  bar" }, { ft = "text", shiftwidth = 2 })
  eq(cell(2, 0), "│", "fallback blank line uses neighbor indent")
  eq(cell(2, 2) ~= "│", true, "fallback blank line stops at one level")

  setup_buf({ "  foo", "", "    bar" }, { ft = "text", shiftwidth = 2 })
  eq(cell(2, 0), "│", "fallback blank line between different indents")
  eq(cell(2, 2), "│", "fallback blank line adds shiftwidth when indents differ")
end

-- guides do not depend on list mode
do
  setup_buf({ "  foo", "", "  bar" }, { ft = "text", shiftwidth = 2 })
  vim.wo.list = false
  eq(cell(1, 0), "│", "indented guide with list off")
  eq(cell(2, 0), "│", "blank guide with list off")
end

-- partial indentation and whitespace-only lines
do
  setup_buf({ "   foo" }, { ft = "text", shiftwidth = 2 })
  eq(cell(1, 0), "│", "guide on partial indent")
  eq(cell(1, 1), " ", "padding on partial indent")
  eq(cell(1, 2), " ", "remainder stays whitespace")
  eq(cell(1, 3), "f", "text starts after partial indent")

  setup_buf({ "  foo", "   ", "  bar" }, { ft = "text", shiftwidth = 2 })
  eq(cell(2, 0), "│", "whitespace-only line gets guide")
  eq(cell(2, 1), " ", "whitespace-only line guide padding")
  eq(cell(2, 2) ~= "│", true, "whitespace-only partial indent has no second guide")
end

-- tabs: guide columns follow display width
do
  setup_buf({ "\tfoo", "", "\tbar" }, { ft = "text", expandtab = false, shiftwidth = 4, tabstop = 4 })
  eq(cell(1, 0), "│", "tab guide at column 0")
  eq(cell(1, 1), " ", "tab guide padding")
  eq(cell(1, 4), "f", "text after tab")
  eq(cell(2, 0), "│", "blank line between tabs gets guide")

  setup_buf({ "\tfoo", "", "\tbar" }, { ft = "text", expandtab = false, shiftwidth = 2, tabstop = 4 })
  eq(cell(1, 0), "│", "tab with shiftwidth 2, level 1")
  eq(cell(1, 1), " ", "tab with shiftwidth 2, padding 1")
  eq(cell(1, 2), "│", "tab with shiftwidth 2, level 2")
  eq(cell(1, 3), " ", "tab with shiftwidth 2, padding 2")
  eq(cell(1, 4), "f", "text after tab with shiftwidth 2")
  eq(cell(2, 0), "│", "blank line between tabs, level 1")
  eq(cell(2, 2), "│", "blank line between tabs, level 2")
end

-- option changes during a session
do
  setup_buf({ "  foo" }, { ft = "text", shiftwidth = 2 })
  eq(cell(1, 0), "│", "guide before shiftwidth change")
  vim.bo.shiftwidth = 4
  eq(cell(1, 0), " ", "guide removed after shiftwidth grows")
  vim.bo.shiftwidth = 2
  eq(cell(1, 0), "│", "guide restored after shiftwidth shrinks")
  vim.bo.shiftwidth = 0
  vim.bo.tabstop = 2
  eq(cell(1, 0), "│", "shiftwidth 0 falls back to tabstop")
end

-- edits invalidate cached indents
do
  local buf = setup_buf({ "  foo", "", "  bar" }, { ft = "text", shiftwidth = 2 })
  eq(cell(2, 0), "│", "blank guide before edit")
  eq(cell(2, 2) ~= "│", true, "single level before edit")
  vim.api.nvim_buf_set_lines(buf, 2, 3, false, { "    bar" })
  eq(cell(2, 0), "│", "blank guide after edit, level 1")
  eq(cell(2, 2), "│", "blank guide after edit, level 2")
end

-- cursorline and visual selection keep guides visible
do
  setup_buf({ "  foo", "", "  bar" }, { ft = "text", shiftwidth = 2 })
  vim.wo.cursorline = true
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  eq(cell(1, 0), "│", "guide on cursorline indented row")
  eq(cell(2, 0), "│", "blank guide with cursorline enabled")
  vim.api.nvim_win_set_cursor(0, { 2, 0 })
  eq(cell(2, 0), "│", "guide on cursorline blank row")
  vim.cmd("normal! ggV2j")
  eq(cell(1, 0), "│", "indented guide inside visual selection")
  eq(cell(2, 0), "│", "blank guide inside visual selection")
  vim.cmd("normal! \27")
end

-- number column does not shift guide cells
do
  setup_buf({ "  foo", "", "  bar" }, { ft = "text", shiftwidth = 2 })
  vim.wo.number = true
  eq(cell(1, 0), "│", "indented guide with number column")
  eq(cell(2, 0), "│", "blank guide with number column")
  eq(attr(1, 0), attr(2, 0), "highlight match with number column")
end

-- horizontal scroll subtracts leftcol
do
  setup_buf({ "        foo" .. string.rep("x", 150) }, { ft = "text", shiftwidth = 2 })
  eq(cell(1, 0), "│", "guide before horizontal scroll")
  vim.cmd("normal! 4zl")
  eq(cell(1, 0), "│", "guide after scrolling leftcol")
  eq(cell(1, 1), " ", "padding after scrolled guide")
  eq(cell(1, 2), "│", "second visible guide after scroll")
  eq(cell(1, 4), "f", "text after scrolling")
end

-- per-window guides follow each buffer's indent settings
do
  local buf_a = setup_buf({ "    a" }, { ft = "text", shiftwidth = 2 })
  local buf_b = setup_buf({ "    a" }, { ft = "text", shiftwidth = 4 })
  local win_b = vim.api.nvim_get_current_win()
  vim.cmd("split")
  local win_a = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win_a, buf_a)
  eq(vim.api.nvim_win_get_buf(win_a), buf_a, "first window shows buffer A")
  eq(vim.api.nvim_win_get_buf(win_b), buf_b, "second window shows buffer B")
  eq(cell(1, 0, win_a), "│", "buffer A guide at column 0")
  eq(cell(1, 2, win_a), "│", "buffer A second guide")
  eq(cell(1, 0, win_b), "│", "buffer B guide at column 0")
  eq(cell(1, 2, win_b) ~= "│", true, "buffer B has no second guide")
end

-- wrapped lines repeat guides only with breakindent
do
  local line = "    " .. string.rep("word ", 12) .. "Z"
  setup_buf({ line }, { ft = "text", shiftwidth = 2 })
  local win = vim.api.nvim_get_current_win()
  vim.o.columns = 30
  vim.wo.wrap = true
  vim.wo.breakindent = true
  vim.cmd("redraw!")
  local info = vim.fn.getwininfo(win)[1]
  local first = info.winrow
  local last = vim.fn.screenpos(win, 1, #line).row
  truthy(last > first, "expected narrow line to wrap")
  for row = first, last do
    eq(screen_cell(row, 0), "│", "wrapped row guide at level 1")
    eq(screen_cell(row, 2), "│", "wrapped row guide at level 2")
  end
  local last_pos = vim.fn.screenpos(win, 1, #line)
  eq(screen_cell(last_pos.row, last_pos.col - info.textoff - 1), "Z", "wrapped continuation text preserved")
end

-- wrapped lines without breakindent do not repeat guides over continuation text
do
  local line = "    " .. string.rep("word ", 12) .. "Z"
  setup_buf({ line }, { ft = "text", shiftwidth = 2 })
  local win = vim.api.nvim_get_current_win()
  vim.o.columns = 30
  vim.wo.wrap = true
  vim.wo.breakindent = false
  vim.cmd("redraw!")
  local info = vim.fn.getwininfo(win)[1]
  local first = info.winrow
  local last = vim.fn.screenpos(win, 1, #line).row
  truthy(last > first, "expected narrow line to wrap without breakindent")
  eq(screen_cell(first, 0), "│", "first visual row still has guide")
  for row = first + 1, last do
    truthy(screen_cell(row, 0) ~= "│", "continuation row has no repeated guide without breakindent")
  end
end

if failures > 0 then
  io.stderr:write(string.format("%d test(s) failed\n", failures))
  vim.cmd("cquit 1")
else
  print("indentguides: all tests passed")
  vim.cmd("qall!")
end
