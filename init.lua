require("vim._core.ui2").enable({})
require("options")

require('plugins.oil')
require('plugins.mini')
require('plugins.lsp')
require('plugins.java')

require("keymaps")
require("buffer_picker").setup()

vim.keymap.set("n", "<leader>r", ":RecentFile<cr>", {})

require("prompter")
require("autos")
require("formatting")

vim.api.nvim_create_autocmd('ColorScheme', {
    callback = function()
        for _, group in ipairs({
            'Normal', 'NormalNC', 'NormalFloat', 'FloatBorder', 'SignColumn',
            'EndOfBuffer', 'LineNr', 'FoldColumn', 'StatusLine', 'StatusLineNC',
        }) do
            vim.api.nvim_set_hl(0, group, vim.tbl_extend('force',
                vim.api.nvim_get_hl(0, { name = group, link = false }), { bg = 'NONE' }))
        end
    end,
})
vim.cmd.colorscheme('catppuccin')

vim.cmd("packadd nvim.undotree")
vim.keymap.set('n', '<leader>u', vim.cmd.Undotree, { noremap = true })

vim.pack.add({ "file://" .. vim.fn.expand("~/refactorer.nvim") })
-- vim.opt.runtimepath:prepend(vim.fn.expand("~/refactorer.nvim"))
require("refactorer").setup()
