require("vim._core.ui2").enable({})
require("options")

require('plugins.undotree')
require('plugins.move')

require("keymaps")
require("prompter")

require("buffer_picker").setup()
vim.keymap.set("n", "<leader>r", ":RecentFile<cr>", {})

vim.cmd.colorscheme("catppuccin")
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })

require("lsp")
require("netrw")
require("formatting")
require("statusline")
require("find")
require("grep")
require("autocommands")

