-- Minimal indent guides: a decoration provider draws every guide as an
-- overlay extmark, so blank and indented lines share one highlight path.

local M = {}

local config = {
  char = "│",
  hl = "IndentGuide",
}

local ns = vim.api.nvim_create_namespace("indentguides")
local states = {}
local has_repeat_linebreak = vim.fn.has("nvim-0.10.0") == 1

local function is_blank(line)
  return line:match("^%s*$") ~= nil
end

local function leading_width(line, tabstop)
  local col = 0
  for i = 1, #line do
    local byte = line:byte(i)
    if byte == 32 then
      col = col + 1
    elseif byte == 9 then
      col = col + tabstop - (col % tabstop)
    else
      break
    end
  end
  return col
end

local function get_line(buf, row)
  local lines = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)
  return lines[1]
end

local function neighbor_indent(buf, row, step, tabstop)
  local last = vim.api.nvim_buf_line_count(buf) - 1
  local r = row + step
  while r >= 0 and r <= last do
    local line = get_line(buf, r)
    if line and not is_blank(line) then
      return leading_width(line, tabstop)
    end
    r = r + step
  end
end

local function ts_indent(buf, row, sw, tabstop)
  local ok, node = pcall(vim.treesitter.get_node, { bufnr = buf, pos = { row, 0 } })
  if not ok or not node then
    return nil
  end
  while node do
    local start_row, _, end_row = node:range()
    if start_row < row and end_row > row then
      local line = get_line(buf, start_row)
      if line then
        return leading_width(line, tabstop) + sw
      end
    end
    node = node:parent()
  end
end

local function blank_indent(buf, row, sw, tabstop)
  local prev = neighbor_indent(buf, row, -1, tabstop)
  local next_ = neighbor_indent(buf, row, 1, tabstop)
  local candidate = ts_indent(buf, row, sw, tabstop)
  if candidate then
    return math.min(candidate, math.max(prev or 0, next_ or 0))
  end
  local indent = math.min(prev or 0, next_ or 0)
  if (prev or 0) ~= (next_ or 0) and indent > 0 then
    indent = indent + sw
  end
  return indent
end

local function shiftwidth(buf)
  local sw = vim.bo[buf].shiftwidth
  if sw == 0 then
    sw = vim.bo[buf].tabstop
  end
  return sw
end

local function on_win(_, win, buf, top, bottom)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
    return false
  end
  local sw = shiftwidth(buf)
  if sw <= 0 then
    return false
  end
  local tabstop = math.max(vim.bo[buf].tabstop, 1)
  local tick = vim.b[buf].changedtick
  local state = states[win]
  if not state or state.buf ~= buf or state.tick ~= tick or state.sw ~= sw or state.tabstop ~= tabstop then
    state = { buf = buf, tick = tick, sw = sw, tabstop = tabstop, indents = {} }
    states[win] = state
  end
  local leftcol = vim.api.nvim_win_call(win, function()
    return vim.fn.winsaveview().leftcol or 0
  end)
  local repeat_linebreak = has_repeat_linebreak and vim.wo[win].wrap and vim.wo[win].breakindent or nil
  local lines = vim.api.nvim_buf_get_lines(buf, top, bottom + 1, false)
  for i, line in ipairs(lines) do
    local row = top + i - 1
    local blank = is_blank(line)
    local indent = state.indents[row]
    if indent == nil then
      if blank then
        indent = blank_indent(buf, row, sw, tabstop)
      else
        indent = leading_width(line, tabstop)
      end
      state.indents[row] = indent
    end
    local text = blank and (config.char .. string.rep(" ", sw - 1)) or config.char
    local levels = math.floor(indent / sw)
    for level = 1, levels do
      local col = (level - 1) * sw - leftcol
      if col >= 0 then
        vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
          virt_text = { { text, config.hl } },
          virt_text_pos = "overlay",
          virt_text_win_col = col,
          hl_mode = "combine",
          priority = 1,
          ephemeral = true,
          virt_text_repeat_linebreak = repeat_linebreak,
        })
      end
    end
  end
  return false
end

local function setup()
  vim.api.nvim_set_hl(0, config.hl, { link = "Comment", default = true })
  vim.api.nvim_set_decoration_provider(ns, { on_win = on_win })
end

M.setup = setup
setup()

return M
