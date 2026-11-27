vim.g.netrw_banner = 0
vim.g.netrw_altfile = 1 -- netrw buffers never become the alternate file
vim.g.netrw_bufsettings = "noma nomod nu nobl nowrap ro rnu"

vim.keymap.set("n", "<leader>e", function()
	if vim.bo.filetype == "netrw" then return vim.cmd("buffer #") end
	local name = vim.fn.expand("%:t")
	vim.cmd("Explore")
	vim.fn.search("^\\V" .. vim.fn.escape(name, "\\") .. "\\[*@=|]\\?\\$", "cw")
end, { desc = "Toggle netrw in file's directory" })

local function open_in_right_split()
	local left = vim.api.nvim_get_current_win()
	local previous = vim.fn.bufnr("#")

	-- Use netrw's own entry handling, but force its split to the right.
	local altv = vim.g.netrw_altv
	vim.g.netrw_altv = 1
	local ok, err = pcall(vim.cmd.normal, "v")
	vim.g.netrw_altv = altv
	if not ok then error(err) end

	if vim.api.nvim_get_current_win() ~= left and vim.api.nvim_buf_is_valid(previous) then
		vim.api.nvim_win_set_buf(left, previous)
	end
end

vim.api.nvim_create_autocmd("FileType", {
	pattern = "netrw",
	callback = function()
		vim.keymap.set("n", "<C-c>", "<cmd>buffer #<cr>", { buffer = true })
		vim.keymap.set("n", "<C-v>", open_in_right_split, {
			buffer = true,
			desc = "Open in right split and restore previous buffer",
		})
	end,
})
