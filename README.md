# scope-comment.nvim

Comment the inner lines of the current code block, leaving the opening and closing lines untouched.

Uses Neovim's built-in treesitter — no external dependencies.

## Examples

**Lua function** — press `gcif` anywhere inside:

```lua
-- before
local function process(items)
  local result = {}
  for _, item in ipairs(items) do
    table.insert(result, item)
  end
  return result
end

-- after
local function process(items)
  -- local result = {}
  -- for _, item in ipairs(items) do
  --   table.insert(result, item)
  -- end
  -- return result
end
```

**JavaScript if block:**

```js
// before
if (isReady) {
  startJob()
  notifyUser()
}

// after
if (isReady) {
  // startJob()
  // notifyUser()
}
```

**Python class:**

```python
# before
class Greeter:
    def __init__(self, name):
        self.name = name

    def greet(self):
        print(f"Hello, {self.name}")

# after
class Greeter:
    # def __init__(self, name):
    #     self.name = name

    # def greet(self):
    #     print(f"Hello, {self.name}")
```

Press `gcif` again to uncomment.

## Requirements

- Neovim 0.10+
- A treesitter parser installed for your filetype (`:TSInstall <lang>`)

## Installation

**lazy.nvim**

```lua
{
  'nickbutler/scope-comment.nvim',
  config = true,
}
```

**vim.pack** (Neovim 0.11+)

```lua
vim.pack.add('https://github.com/nickbutler/scope-comment.nvim')
require('scope-comment').setup()
```

**Manual** — clone into your packpath:

```sh
git clone https://github.com/nickbutler/scope-comment.nvim \
  ~/.local/share/nvim/site/pack/plugins/start/scope-comment.nvim
```

Then call `require('scope-comment').setup()` in your config.

## Usage

The plugin provides two ways to interact with blocks:

**Text object (`if` by default)** — compose with any operator:

| Keys   | Effect                          |
|--------|---------------------------------|
| `gcif` | Comment inner block             |
| `vif`  | Visually select inner block     |
| `dif`  | Delete inner block              |
| `yif`  | Yank inner block                |

**Command keymap (`<Leader>ci` by default)** — comment inner block and restore cursor.

Calling either on an already-commented block toggles the comments off.

## Configuration

```lua
require('scope-comment').setup({
  -- Normal-mode keymap for the comment command. Set to false to disable.
  keymap = '<Leader>ci',   -- default

  -- Text object key (x and o modes). Set to false to disable.
  textobject = 'if',       -- default  →  gcif, vif, dif, yif, …

  -- Additional treesitter node types to treat as commentable blocks.
  -- These are merged with the built-in list.
  block_types = {},
})
```

### Supported block types (built-in)

| Category       | Node types                                                              |
|----------------|-------------------------------------------------------------------------|
| Functions      | `function`, `function_definition`, `function_declaration`, `method_definition`, `method_declaration`, `arrow_function`, `function_item`, `method` |
| Conditionals   | `if_statement`, `if_expression`, `else_clause`, `elsif_clause`, `if`, `unless` |
| Loops          | `for_statement`, `for_in_statement`, `for_expression`, `while_statement`, `while_expression`, `do_statement`, `repeat_statement`, `loop_expression`, `while`, `until`, `for` |
| Classes        | `class_definition`, `class_declaration`, `class_body`, `impl_item`     |
| Try / catch    | `try_statement`, `catch_clause`                                         |
| Generic        | `block`, `do_block`                                                     |

### Custom keymap

```lua
require('scope-comment').setup({ keymap = '<Leader>/' })
```

### No default keymaps (bind manually)

```lua
require('scope-comment').setup({ keymap = false, textobject = false })

local sc = require('scope-comment')
vim.keymap.set('n', '<Leader>ci', sc.comment_inner_block, { desc = 'Comment inner block' })
vim.keymap.set({ 'x', 'o' }, 'if', sc.select_inner_block, { desc = 'Inner block' })
```

### Extra block types

```lua
require('scope-comment').setup({
  block_types = { 'switch_statement', 'case_statement' },
})
```

## How it works

When triggered, the plugin:

1. Walks up the treesitter node tree from the cursor position until it finds a node whose type matches the block list.
2. If no matching node is found, falls back to indentation: walks up and down from the cursor to find the nearest lines with less indentation.
3. Selects the lines between the opening and closing lines (exclusive).
4. Applies `gc` (Neovim's built-in comment operator) to the selection.

The indent fallback makes it work anywhere indentation implies structure — table constructors, YAML, TOML, and so on.

Comment style is controlled by your `commentstring` setting, so it respects language-specific comment syntax automatically.

## Running tests

```sh
make test
```

Tests use [mini.test](https://github.com/echasnovski/mini.nvim) and run fully headless — no Neovim instance required.
