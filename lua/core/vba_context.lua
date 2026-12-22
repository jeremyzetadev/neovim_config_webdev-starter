-- Current procedure for VBA / Visual Basic buffers (filetype "vb").
-- No language server exists for VBA in Neovim, so scan upward from the cursor
-- for the nearest Sub/Function/Property header. VBA procedures cannot nest,
-- so the first header (or End line) found decides the answer.
local M = {}

local MAX_SCAN = 3000 -- lines to look back
local cache = {}      -- [bufnr] = { tick, line, result }

local function module_name(bufnr)
  for _, l in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 40, false)) do
    local name = l:match '^%s*[Aa]ttribute%s+VB_Name%s*=%s*"([^"]+)"'
    if name then return name end
  end
  return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ':t:r')
end

-- Returns name, icon if `line` is a procedure header.
local function parse_header(line)
  local l = line:lower()
  local i = l:match '^%s*()'
  for _, scope in ipairs { 'public', 'private', 'friend' } do
    local j = l:match('^' .. scope .. '%s+()', i)
    if j then i = j break end
  end
  i = l:match('^static%s+()', i) or i
  local j, icon = l:match('^sub%s+()', i), '󰊕 '
  if not j then j = l:match('^function%s+()', i) end
  if not j then j, icon = l:match('^property%s+[gls]et%s+()', i), ' ' end
  if not j then return nil end
  local name = line:match('^([%w_]+)', j)
  return name, icon
end

local function is_end(line)
  local w = line:lower():match '^%s*end%s+(%a+)'
  return w == 'sub' or w == 'function' or w == 'property'
end

function M.get_location(bufnr, row)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  row = row or vim.api.nvim_win_get_cursor(0)[1]
  local tick = vim.api.nvim_buf_get_changedtick(bufnr)
  local c = cache[bufnr]
  if c and c.tick == tick and c.row == row then return c.result end

  local first = math.max(0, row - MAX_SCAN)
  local lines = vim.api.nvim_buf_get_lines(bufnr, first, row, false)
  local proc, icon
  for k = #lines, 1, -1 do
    local l = lines[k]
    -- an End line above the cursor means we're between procedures
    if k < #lines and is_end(l) then break end
    proc, icon = parse_header(l)
    if proc then break end
  end

  local result = ' ' .. module_name(bufnr)
  if proc then result = result .. ' > ' .. icon .. proc end
  cache[bufnr] = { tick = tick, row = row, result = result }
  return result
end

vim.api.nvim_create_autocmd('BufWipeout', {
  callback = function(ev) cache[ev.buf] = nil end,
})

return M
