vim.opt_local.makeprg = "ruff check --output-format concise --color never -- %:S"
vim.opt_local.errorformat = "%f:%l:%c: %m,%-G%.%#"

vim.b.undo_ftplugin = (vim.b.undo_ftplugin and vim.b.undo_ftplugin .. " | " or "")
    .. "setlocal makeprg< errorformat<"
