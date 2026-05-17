local M = {}

-- Node types that represent a commentable block across common languages.
-- Extend via setup() opts.block_types.
local DEFAULT_BLOCK_TYPES = {
  -- Functions
  'function', 'function_definition', 'function_declaration',
  'method_definition', 'method_declaration', 'arrow_function',
  'function_item',       -- Rust
  'method',              -- Ruby
  -- Conditionals
  'if_statement', 'if_expression', 'else_clause', 'elsif_clause',
  'if', 'unless',        -- Ruby
  -- Loops
  'for_statement', 'for_in_statement', 'for_expression',
  'while_statement', 'while_expression',
  'do_statement', 'repeat_statement',
  'loop_expression',     -- Rust
  'while', 'until', 'for', -- Ruby
  -- Classes / structs
  'class_definition', 'class_declaration', 'class_body',
  'impl_item',           -- Rust
  -- Try / catch
  'try_statement', 'catch_clause',
  -- Generic
  'block', 'do_block',
}

local block_types = vim.deepcopy(DEFAULT_BLOCK_TYPES)

local function find_block_node()
  local node = vim.treesitter.get_node()
  while node and not vim.tbl_contains(block_types, node:type()) do
    node = node:parent()
  end
  return node
end

local function get_line(lnum)
  return vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, false)[1] or ''
end

local function indent_of(line)
  return #(line:match('^%s*') or '')
end

-- Fallback: find the inner range by walking up/down from the cursor to find
-- the nearest lines with less indentation. Trims empty lines from the boundaries.
local function find_indent_range()
  local cursor_line = vim.api.nvim_win_get_cursor(0)[1]
  local buf_line_count = vim.api.nvim_buf_line_count(0)

  local cursor_indent = indent_of(get_line(cursor_line))
  if cursor_indent == 0 then return nil end

  local open_line
  for i = cursor_line - 1, 1, -1 do
    local text = get_line(i)
    if text:match('%S') and indent_of(text) < cursor_indent then
      open_line = i
      break
    end
  end

  local close_line
  for i = cursor_line + 1, buf_line_count do
    local text = get_line(i)
    if text:match('%S') and indent_of(text) < cursor_indent then
      close_line = i
      break
    end
  end

  if not open_line or not close_line then return nil end

  local inner_start = open_line + 1
  local inner_end = close_line - 1

  -- Trim empty lines from the boundaries of the selected range
  while inner_start <= inner_end and not get_line(inner_start):match('%S') do
    inner_start = inner_start + 1
  end
  while inner_end >= inner_start and not get_line(inner_end):match('%S') do
    inner_end = inner_end - 1
  end

  if inner_start > inner_end then return nil end

  return inner_start, inner_end
end

-- Returns inner_start, inner_end (both 1-indexed) for the surrounding block,
-- using treesitter first and falling back to indentation.
local function find_inner_range()
  local ok, node = pcall(find_block_node)
  if ok and node then
    local start_row, _, end_row, _ = node:range()
    local inner_start = start_row + 2

    -- Languages like Lua/JS end their block with a closing token (`end`, `}`)
    -- that sits at the same indent as the opening line. Python-style languages
    -- have no closing token — the last node line is body content, more indented
    -- than the opening. Use indentation to tell them apart.
    local opening_indent = indent_of(vim.api.nvim_buf_get_lines(0, start_row, start_row + 1, false)[1] or '')
    local last_indent    = indent_of(vim.api.nvim_buf_get_lines(0, end_row,   end_row   + 1, false)[1] or '')
    local inner_end = (last_indent <= opening_indent) and end_row or (end_row + 1)

    return inner_start, inner_end
  end
  return find_indent_range()
end

-- Selects the inner lines of the surrounding block (x and o mode text object).
function M.select_inner_block()
  local inner_start, inner_end = find_inner_range()
  if not inner_start then
    vim.notify('scope-comment: no surrounding block found', vim.log.levels.WARN)
    return
  end

  if inner_start > inner_end then
    vim.notify('scope-comment: block body is empty', vim.log.levels.INFO)
    return
  end

  vim.api.nvim_win_set_cursor(0, { inner_start, 0 })
  vim.cmd('normal! V')
  vim.api.nvim_win_set_cursor(0, { inner_end, 0 })
end

function M.comment_inner_block()
  local inner_start, inner_end = find_inner_range()
  if not inner_start then
    vim.notify('scope-comment: no surrounding block found', vim.log.levels.WARN)
    return
  end

  if inner_start > inner_end then
    vim.notify('scope-comment: block body is empty', vim.log.levels.INFO)
    return
  end

  local save_cursor = vim.api.nvim_win_get_cursor(0)
  vim.api.nvim_win_set_cursor(0, { inner_start, 0 })

  local lines_below = inner_end - inner_start
  local keys = vim.api.nvim_replace_termcodes(
    'V' .. (lines_below > 0 and lines_below .. 'j' or '') .. 'gc',
    true, false, true
  )
  -- 'x' mode: synchronous and respects mappings (unlike normal! which bypasses gc)
  vim.api.nvim_feedkeys(keys, 'x', false)

  vim.api.nvim_win_set_cursor(0, save_cursor)
end

function M.setup(opts)
  opts = opts or {}

  if opts.block_types then
    block_types = vim.list_extend(vim.deepcopy(DEFAULT_BLOCK_TYPES), opts.block_types)
  end

  if opts.keymap ~= false then
    local key = type(opts.keymap) == 'string' and opts.keymap or '<Leader>ci'
    vim.keymap.set('n', key, M.comment_inner_block, {
      desc = 'Comment inner block (scope-comment)',
    })
  end

  if opts.textobject ~= false then
    local key = type(opts.textobject) == 'string' and opts.textobject or 'if'
    vim.keymap.set({ 'x', 'o' }, key, M.select_inner_block, {
      desc = 'Inner block (scope-comment)',
    })
  end
end

return M
