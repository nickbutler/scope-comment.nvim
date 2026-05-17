local MiniTest = require('mini.test')
local T = MiniTest.new_set()

local scope_comment = require('scope-comment')
local helpers = require('helpers')

-- Helpers

local function make_buf(lines, ft, commentstring)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_current_buf(buf)
  vim.bo[buf].filetype = ft
  vim.bo[buf].commentstring = commentstring or '-- %s'
  -- Explicitly parse so vim.treesitter.get_node() works in headless mode.
  -- pcall: parser may not be installed for all filetypes; indent fallback handles those.
  pcall(function() vim.treesitter.get_parser(buf, ft):parse() end)
  return buf
end

local function get_lines(buf)
  return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
end

local function set_cursor(line)
  vim.api.nvim_win_set_cursor(0, { line, 0 })
end

-- Tests

T['comment_inner_block'] = MiniTest.new_set()

T['comment_inner_block']['comments inner lines of a lua function'] = function()
  local buf = make_buf({
    'local function foo()',
    '  local x = 1',
    '  return x',
    'end',
  }, 'lua')

  set_cursor(2)
  scope_comment.comment_inner_block()

  local lines = get_lines(buf)
  MiniTest.expect.equality(lines[1], 'local function foo()')
  MiniTest.expect.equality(lines[4], 'end')
  assert(lines[2]:match('^%s*%-%-'), 'line 2 should be commented, got: ' .. lines[2])
  assert(lines[3]:match('^%s*%-%-'), 'line 3 should be commented, got: ' .. lines[3])
end

T['comment_inner_block']['comments inner lines of a lua if statement'] = function()
  local buf = make_buf({
    'if x > 0 then',
    '  do_something()',
    '  do_other()',
    'end',
  }, 'lua')

  set_cursor(2)
  scope_comment.comment_inner_block()

  local lines = get_lines(buf)
  MiniTest.expect.equality(lines[1], 'if x > 0 then')
  MiniTest.expect.equality(lines[4], 'end')
  assert(lines[2]:match('^%s*%-%-'), 'line 2 should be commented, got: ' .. lines[2])
  assert(lines[3]:match('^%s*%-%-'), 'line 3 should be commented, got: ' .. lines[3])
end

T['comment_inner_block']['does not comment opening or closing lines'] = function()
  local buf = make_buf({
    'local function foo()',
    '  local x = 1',
    'end',
  }, 'lua')

  set_cursor(2)
  scope_comment.comment_inner_block()

  local lines = get_lines(buf)
  MiniTest.expect.equality(lines[1], 'local function foo()')
  MiniTest.expect.equality(lines[3], 'end')
end

T['comment_inner_block']['notifies when block body is empty'] = function()
  local buf = make_buf({
    'local function foo()',
    'end',
  }, 'lua')

  local notified = false
  local orig = vim.notify
  vim.notify = function(msg, level)
    if msg:match('empty') then notified = true end
    orig(msg, level)
  end

  set_cursor(1)
  scope_comment.comment_inner_block()
  vim.notify = orig

  MiniTest.expect.equality(notified, true)
  local lines = get_lines(buf)
  MiniTest.expect.equality(lines[1], 'local function foo()')
  MiniTest.expect.equality(lines[2], 'end')
end

T['comment_inner_block']['restores cursor position after commenting'] = function()
  local buf = make_buf({
    'local function foo()',
    '  local x = 1',
    '  return x',
    'end',
  }, 'lua')

  set_cursor(2)
  scope_comment.comment_inner_block()

  local cursor = vim.api.nvim_win_get_cursor(0)
  MiniTest.expect.equality(cursor[1], 2)
end

T['comment_inner_block']['falls back to indent when no treesitter block matches'] = function()
  local buf = make_buf({
    'vim.pack.add({',
    '  gh("nvim-lua/plenary.nvim"),',
    '  gh("nvim-tree/nvim-web-devicons"),',
    '})',
  }, 'lua')

  set_cursor(2)
  scope_comment.comment_inner_block()

  local lines = get_lines(buf)
  MiniTest.expect.equality(lines[1], 'vim.pack.add({')
  MiniTest.expect.equality(lines[4], '})')
  assert(lines[2]:match('^%s*%-%-'), 'line 2 should be commented, got: ' .. lines[2])
  assert(lines[3]:match('^%s*%-%-'), 'line 3 should be commented, got: ' .. lines[3])
end

T['comment_inner_block']['indent fallback notifies when at zero indent'] = function()
  local buf = make_buf({
    'top_level_call()',
    'another_call()',
  }, 'lua')

  local notified = false
  local orig = vim.notify
  vim.notify = function(msg, level)
    if msg:match('no surrounding block') then notified = true end
    orig(msg, level)
  end

  set_cursor(1)
  scope_comment.comment_inner_block()
  vim.notify = orig

  MiniTest.expect.equality(notified, true)
end

T['select_inner_block'] = MiniTest.new_set({
  hooks = {
    pre_case = function()
      pcall(vim.keymap.del, 'x', 'if')
      pcall(vim.keymap.del, 'o', 'if')
    end,
  },
})

T['select_inner_block']['gcif comments inner lines of a function'] = function()
  scope_comment.setup({ keymap = false })

  local buf = make_buf({
    'local function foo()',
    '  local x = 1',
    '  return x',
    'end',
  }, 'lua')

  set_cursor(2)
  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes('gcif', true, false, true), 'x', false
  )

  local lines = get_lines(buf)
  MiniTest.expect.equality(lines[1], 'local function foo()')
  MiniTest.expect.equality(lines[4], 'end')
  assert(lines[2]:match('^%s*%-%-'), 'line 2 should be commented, got: ' .. lines[2])
  assert(lines[3]:match('^%s*%-%-'), 'line 3 should be commented, got: ' .. lines[3])
end

T['setup'] = MiniTest.new_set({
  hooks = {
    pre_case = function()
      -- Clean up any mappings set by previous cases
      pcall(vim.keymap.del, 'n', '<Leader>ci')
      pcall(vim.keymap.del, 'n', '<F12>')
      pcall(vim.keymap.del, 'x', 'if')
      pcall(vim.keymap.del, 'o', 'if')
      pcall(vim.keymap.del, 'x', 'is')
      pcall(vim.keymap.del, 'o', 'is')
    end,
  },
})

T['setup']['sets default keymap'] = function()
  scope_comment.setup({})
  MiniTest.expect.equality(vim.fn.mapcheck('<Leader>ci', 'n') ~= '', true)
end

T['setup']['accepts custom keymap'] = function()
  scope_comment.setup({ keymap = '<F12>' })
  MiniTest.expect.equality(vim.fn.mapcheck('<F12>', 'n') ~= '', true)
end

T['setup']['skips keymap when keymap = false'] = function()
  scope_comment.setup({ keymap = false })
  MiniTest.expect.equality(vim.fn.mapcheck('<Leader>ci', 'n'), '')
end

T['setup']['sets default textobject'] = function()
  scope_comment.setup({ keymap = false })
  MiniTest.expect.equality(vim.fn.mapcheck('if', 'x') ~= '', true)
  MiniTest.expect.equality(vim.fn.mapcheck('if', 'o') ~= '', true)
end

T['setup']['accepts custom textobject'] = function()
  scope_comment.setup({ keymap = false, textobject = 'is' })
  MiniTest.expect.equality(vim.fn.mapcheck('is', 'x') ~= '', true)
  MiniTest.expect.equality(vim.fn.mapcheck('is', 'o') ~= '', true)
end

T['setup']['skips textobject when textobject = false'] = function()
  scope_comment.setup({ keymap = false, textobject = false })
  MiniTest.expect.equality(vim.fn.mapcheck('if', 'x'), '')
  MiniTest.expect.equality(vim.fn.mapcheck('if', 'o'), '')
end

-- Fixture-driven tests: each file in tests/fixtures/ is parsed and run automatically.
T['fixtures'] = MiniTest.new_set()

local fixture_dir = vim.fn.fnamemodify('tests/fixtures', ':p')
local fixture_files = vim.fn.glob(fixture_dir .. '/*', false, true)

for _, path in ipairs(fixture_files) do
  local name = vim.fn.fnamemodify(path, ':t:r')
  local ft = helpers.ft_from_path(path)
  local cs = helpers.commentstring_from_ft(ft)
  local initial, cases = helpers.parse_fixture(path)

  T['fixtures'][name] = MiniTest.new_set()

  for _, case in ipairs(cases) do
    local label = 'line=' .. case.line
    T['fixtures'][name][label] = function()
      local buf = make_buf(initial, ft, cs)
      set_cursor(case.line)
      scope_comment.comment_inner_block()

      local lines = get_lines(buf)
      while #lines > 0 and lines[#lines] == '' do table.remove(lines) end

      MiniTest.expect.equality(lines, case.expected)
    end
  end
end

return T
