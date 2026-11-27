-- The bundled Ada ftplugin maps <Leader>al / <Leader>aj in insert mode,
-- which with leader = space makes every typed space wait for timeoutlen.
for _, lhs in ipairs({ '<leader>al', '<leader>aj' }) do
    pcall(vim.keymap.del, 'i', lhs, { buffer = 0 })
end

local use_alire = true

if use_alire then
    vim.opt_local.makeprg = "alr build -- -U"
else
    vim.opt_local.makeprg = "gprbuild -U"
end

vim.o.shiftwidth = 3
vim.o.tabstop = 3
