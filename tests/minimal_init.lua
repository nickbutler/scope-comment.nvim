-- Bootstrap mini.nvim (provides mini.test)
local mini_path = vim.fn.stdpath('data') .. '/site/pack/test/start/mini.nvim'
if not vim.uv.fs_stat(mini_path) then
  vim.system({
    'git', 'clone', '--filter=blob:none',
    'https://github.com/echasnovski/mini.nvim', mini_path,
  }):wait()
end
vim.opt.rtp:prepend(mini_path)

-- Add the plugin itself
vim.opt.rtp:prepend(vim.fn.fnamemodify('.', ':p'))

-- Add tests/ so helpers can be required
vim.opt.rtp:prepend(vim.fn.fnamemodify('tests', ':p'))

-- Suppress plugin notifications so they don't pollute test output
vim.notify = function() end
