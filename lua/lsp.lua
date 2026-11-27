vim.pack.add({
    "https://github.com/neovim/nvim-lspconfig.git",
    "https://github.com/mason-org/mason.nvim.git",
    {
        src = "https://github.com/nvim-treesitter/nvim-treesitter",
        version = "main"
    },
    "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
    {
        src = 'https://github.com/saghen/blink.cmp',
        version = "v1"
    },
    "https://github.com/rafamadriz/friendly-snippets",
})

require('blink.cmp').setup({
    fuzzy = { implementation = "prefer_rust" },

    keymap = { preset = 'default' },

    appearance = {
        use_nvim_cmp_as_default = false,
        nerd_font_variant = 'mono',
    },

    completion = {
        accept = {
            auto_brackets = {
                -- Parameterless Ada subprograms are called without parentheses.
                blocked_filetypes = { 'ada' },
            },
        },
        menu = {
            draw = {
                columns = {
                    { "label" },
                    -- { "label",      "label_description", gap = 1 },
                    -- { "kind" },
                    { "source_name" },
                },
            },
        },
    },

    signature = { enabled = true },
})

require "nvim-treesitter".install({
    "ada", "lua"
})

require "mason".setup({
    ui = {
        icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗"
        }
    }
})

local lsps = {
    "lua_ls",
    "ada_ls",
}


local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = require('blink.cmp').get_lsp_capabilities(capabilities)


vim.lsp.config('*', {
    capabilities = capabilities
})

vim.lsp.enable(lsps)


vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        pcall(vim.treesitter.start, args.buf)
    end,
})

vim.keymap.set({ "x", "o" }, "af", function()
    require "nvim-treesitter-textobjects.select".select_textobject("@function.outer", "textobjects")
end, { desc = "Select outer function" })

vim.keymap.set({ "x", "o" }, "if", function()
    require "nvim-treesitter-textobjects.select".select_textobject("@function.inner", "textobjects")
end, { desc = "Select inner function" })


vim.diagnostic.config({ virtual_text = true })

-- vim.cmd("set completeopt+=noselect,fuzzy")
vim.cmd("set completeopt+=noselect")
