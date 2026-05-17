local function process(items)
  local result = {}
  for _, item in ipairs(items) do
    table.insert(result, item)
  end
  return result
end

----------: line=2

local function process(items)
  -- local result = {}
  -- for _, item in ipairs(items) do
  --   table.insert(result, item)
  -- end
  -- return result
end

----------: line=4

local function process(items)
  local result = {}
  for _, item in ipairs(items) do
    -- table.insert(result, item)
  end
  return result
end
