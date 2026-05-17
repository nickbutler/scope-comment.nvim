local M = {}

-- Matches separator lines in any comment style: ----------, ##########, //////////
local sep_pattern = '^[%-#/]+: line=(%d+)$'

local function trim_empty(lines)
  while #lines > 0 and lines[1] == '' do table.remove(lines, 1) end
  while #lines > 0 and lines[#lines] == '' do lines[#lines] = nil end
  return lines
end

-- Parse a fixture file into an initial buffer state and a list of test cases.
-- Returns: initial (list of strings), cases ({ line = N, expected = {...} }, ...)
function M.parse_fixture(path)
  local file_lines = {}
  for line in io.lines(path) do
    file_lines[#file_lines + 1] = line
  end

  local segments = {}
  local current = { line_num = nil, content = {} }

  for _, l in ipairs(file_lines) do
    local n = l:match(sep_pattern)
    if n then
      segments[#segments + 1] = current
      current = { line_num = tonumber(n), content = {} }
    else
      current.content[#current.content + 1] = l
    end
  end
  segments[#segments + 1] = current

  local initial = trim_empty(segments[1].content)
  local cases = {}
  for i = 2, #segments do
    cases[#cases + 1] = {
      line = segments[i].line_num,
      expected = trim_empty(segments[i].content),
    }
  end

  return initial, cases
end

local ext_to_ft = {
  lua  = 'lua',
  py   = 'python',
  js   = 'javascript',
  ts   = 'typescript',
  rb   = 'ruby',
  rs   = 'rust',
  go   = 'go',
  java = 'java',
  c    = 'c',
  cpp  = 'cpp',
  cs   = 'cs',
  sh   = 'sh',
}

function M.ft_from_path(path)
  local ext = path:match('%.(%w+)$')
  return ext_to_ft[ext] or 'text'
end

local ft_to_commentstring = {
  lua        = '-- %s',
  python     = '# %s',
  javascript = '// %s',
  typescript = '// %s',
  ruby       = '# %s',
  rust       = '// %s',
  go         = '// %s',
  java       = '// %s',
  c          = '// %s',
  cpp        = '// %s',
  cs         = '// %s',
  sh         = '# %s',
}

function M.commentstring_from_ft(ft)
  return ft_to_commentstring[ft] or '# %s'
end

return M
