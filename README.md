# scope-comment.nvim

Comment the inner lines of the current code block, leaving the opening and closing lines untouched.

```lua
local function greet(name)   -- unchanged
  print("Hello, " .. name)   -- commented
  print("How are you?")      -- commented
end                           -- unchanged
```

Uses Neovim's built-in treesitter — no external dependencies.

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

With the default setup, press `<Leader>ci` from anywhere inside a block to comment its inner lines.

Calling it again on an already-commented block toggles the comments off.

## Configuration

```lua
require('scope-comment').setup({
  -- Keymap to trigger the command. Set to false to disable.
  keymap = '<Leader>ci',   -- default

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

### No keymap (bind manually)

```lua
require('scope-comment').setup({ keymap = false })

vim.keymap.set('n', '<Leader>ci', require('scope-comment').comment_inner_block, {
  desc = 'Comment inner block',
})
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
2. Selects the lines between the first and last line of that node (exclusive — skipping the opening and closing lines).
3. Applies `gc` (Neovim's built-in comment operator) to the selection.

Comment style is controlled by your `commentstring` setting, so it respects language-specific comment syntax automatically.

## Running tests

```sh
make test
```

Tests use [mini.test](https://github.com/echasnovski/mini.nvim) and run fully headless — no Neovim instance required.
