-- Open the quickfix/location list entry under the cursor in a vertical split
vim.keymap.set('n', '<C-v>', function()
  local idx = vim.fn.line('.')
  local is_loclist = vim.fn.getwininfo(vim.fn.win_getid())[1].loclist == 1
  vim.cmd('wincmd p') -- go back to the window you came from
  vim.cmd('vsplit')
  vim.cmd((is_loclist and 'll ' or 'cc ') .. idx)
end, { buffer = true, desc = 'Open qf entry in vsplit' })
