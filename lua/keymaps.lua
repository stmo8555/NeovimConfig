local set = vim.keymap.set

set('n', '<Esc>', '<cmd>nohlsearch<CR>', { silent = true, desc = 'Clear search highlight' })

-- maybe remove
set("n", "<C-j>", function() vim.fn.append(vim.fn.line("."), "") end, { desc = "Insert blank line below" })
set("n", "<C-k>", function() vim.fn.append(vim.fn.line(".") - 1, "") end, { desc = "Insert blank line above" })

-- set('n', '<Space>', '<Nop>', { silent = true, desc = 'Disable Space key' })
-- set('v', '<Space>', '<Nop>', { silent = true, desc = 'Disable Space key' })

set('n', '<leader>o', ":update<cr> :source<cr>", { silent = true, desc = 'Reload open file'})
set('n', '<leader>w', ':write<CR>', { silent = true, desc = 'Write current buffer' })
set('n', '<leader>q', ':q<CR>', { silent = true, desc = 'Quit current window' })

set('i', 'jj', '<Esc>', { silent = true, desc = 'Exit insert mode' })
set('n', '<C-q>', '@q', { silent = true, desc = 'Replay q macro' })

set({ 'n', 'v', 'x' }, 'D', '"_d', { silent = true, desc = 'Delete without yanking' })

set('n', '<C-Left>', ':vertical resize -5<CR>', { silent = true, desc = 'Decrease window width' })
set('n', '<C-Right>', ':vertical resize +5<CR>', { silent = true, desc = 'Increase window width' })

set("n", "grn", function() require("plugins.rename_float").rename() end, { desc = "LSP rename float" })

local MiniPick = require("mini.pick")

set('n', '<leader>ff', ':Pick files<CR>', { silent = true, desc = 'Find files' })
set('n', '<leader>fh', ':Pick help<CR>', { silent = true, desc = 'Find help' })
set('n', '<leader>fg', ':Pick grep_live<CR>', { silent = true, desc = 'Live grep' })
set("n", "<leader>fn",
    function() MiniPick.builtin.files({}, { source = { cwd = vim.fn.stdpath("config"), }, }) end,
    { desc = "Pick files from Neovim config" })
set("n", "<leader>fl",
    function() MiniPick.builtin.files({}, { source = { cwd = vim.fn.expand('%:p:h') }, }) end,
    { desc = "Pick files locally" })
set("n", "<leader>fd", function()
    vim.fn["fzf#run"](vim.fn["fzf#wrap"]({
        source = [[find . \( -path '*/.git' -o -path '*/target' -o -path '*/build' ]] ..
            [[-o -path '*/node_modules' -o -path '*/.idea' -o -path '*/out' \) -prune -o -type d -print]],
        sink = function(dir) require("oil").open(dir) end,
    }))
end, { desc = "Find directory (fzf, open in Oil)" })

set('n', '<leader>e', ':Oil<CR>', { silent = true, desc = 'Open file explorer' })

set('n', '<leader>lf', vim.lsp.buf.format, { desc = 'Format buffer' })


--" Swap two windows:
set('n', '<C-W>X', '<Cmd>WinShift swap<CR>', { desc = 'Swap windows' })

set("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center cursor" })
set("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center cursor" })

set("n", "n", "nzzzv", { desc = "Next search result and center cursor" })
set("n", "N", "Nzzzv", { desc = "Previous search result and center cursor" })


set("n", "<leader>m", function() require("arena").toggle() end, { desc = "Toggle Arena" })

vim.keymap.set('n', 'gz', function()
    if vim.g.pane_zoomed then
        vim.cmd('wincmd =')
        vim.g.pane_zoomed = false
    else
        vim.cmd('wincmd |')
        vim.g.pane_zoomed = true
    end
end, { desc = 'Toggle window zoom' })

vim.keymap.set("n", "<leader>dd", function()
    vim.diagnostic.setqflist()
    vim.cmd("copen")
end, { silent = true })

vim.keymap.set("n", "<leader>de", function()
    vim.diagnostic.open_float(nil, {
        scope = "line",
        focus = true,
        border = "rounded",
        source = true,
    })
end, { desc = "Show diagnostic details" })

set('n', '<leader>c', function()
    if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
        vim.cmd.cclose()
    else
        vim.cmd.copen()
    end
end, { silent = true, desc = 'Toggle quickfix list' })

vim.keymap.set({ 'n', 'v', 'x' }, 'D', '"_d', { silent = true, desc = 'Delete without yanking' })
