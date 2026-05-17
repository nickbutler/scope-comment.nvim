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

-- Selects the inner lines of the surrounding block (x and o mode text object).
function M.select_inner_block()
  local ok, node = pcall(find_block_node)
  if not ok or not node then
    vim.notify('scope-comment: no surrounding block found', vim.log.levels.WARN)
    return
  end

  local start_row, _, end_row, _ = node:range()
  local inner_start = start_row + 2
  local inner_end = end_row

  if inner_start > inner_end then
    vim.notify('scope-comment: block body is empty', vim.log.levels.INFO)
    return
  end

  vim.api.nvim_win_set_cursor(0, { inner_start, 0 })
  vim.cmd('normal! V')
  vim.api.nvim_win_set_cursor(0, { inner_end, 0 })
end

function M.comment_inner_block()
  local ok, node = pcall(find_block_node)
  if not ok or not node then
    vim.notify('scope-comment: no surrounding block found', vim.log.levels.WARN)
    return
  end

  local start_row, _, end_row, _ = node:range()

  -- Convert to 1-indexed vim lines, skipping the opening and closing lines
  local inner_start = start_row + 2
  local inner_end = end_row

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
