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

vim.keymap.set({ "n" }, "<leader>si", function()
    vim.snippet.expand("${1:variable} = ${1:variable} + 1$0")
end, { noremap = true })
vim.keymap.set({ "n" }, "<leader>sd", function()
    vim.snippet.expand("${1:variable} = ${1:variable} - 1$0")
end, { noremap = true })
vim.keymap.set({ "n" }, "<leader>sp", function()
    vim.snippet.expand("package is ${1:name}\nend ${1:name};$0")
end, { noremap = true })

