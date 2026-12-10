local auto = vim.api.nvim_create_autocmd

auto('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
    callback = function()
        vim.hl.on_yank()
    end,
})

auto("FileType", {
    pattern = "qf",
    callback = function(event)
        vim.keymap.set("n", "dd", function()
                local qf = vim.fn.getqflist()
                local line = vim.fn.line(".")
                table.remove(qf, line)
                vim.fn.setqflist(qf, "r")
                if #qf > 0 then
                    vim.api.nvim_win_set_cursor(0, { math.min(line, #qf), 0 })
                end
            end,
            { buffer = event.buf, desc = "Remove quickfix entry", })
    end
})

auto('FileType', {
    group = vim.api.nvim_create_augroup('no_auto_comment', {}),
    callback = function()
        vim.opt_local.formatoptions:remove({ 'c', 'r', 'o' })
    end,
})


auto('BufLeave', {
    desc = 'Save the buffer being left when switching buffers',
    group = vim.api.nvim_create_augroup('save_on_buf_leave', {}),
    callback = function(args)
        local buf = args.buf
        if vim.bo[buf].buftype ~= '' then return end
        if not vim.bo[buf].modifiable then return end
        if not vim.bo[buf].modified then return end
        if vim.api.nvim_buf_get_name(buf) == '' then return end

        vim.api.nvim_buf_call(buf, function()
            vim.cmd('silent! update')
        end)
    end,
})

auto('VimResized', { command = 'wincmd =' })
auto('BufWinEnter', {
    desc = 'Move help windows to the far right',
    callback = function(event)
        if vim.bo[event.buf].buftype == 'help' and vim.api.nvim_get_current_buf() == event.buf then
            vim.cmd('wincmd L')
            vim.wo.wrap = true
            vim.wo.linebreak = true
        end
    end,
})
