local M = {}

local attached = {}
local stepper = 0
local buffers_to_show = 5
local main_buf = -1
local plugin_window = -1

local function file_name(buf, add_dir)
    local path = vim.api.nvim_buf_get_name(buf)
    if add_dir then
        local dir = vim.fn.fnamemodify(path, ":h:t")
        local file = vim.fn.fnamemodify(path, ":t")
        return dir .. "/" .. file
    end
    return vim.fn.fnamemodify(path, ":t")
end

local function attach(buf)
    local name = file_name(buf, false)
    if name == "" then
        return
    end

    if not vim.api.nvim_buf_is_loaded(buf) then
        return
    end
    if vim.bo[buf].buftype ~= "" then
        return
    end
    if not vim.bo[buf].buflisted then
        return
    end

    stepper = stepper + 1

    local same_file_name = {}
    for key, val in pairs(attached) do
        if val.bufnr == buf then
            attached[key].order = stepper
            return
        end

        if name == file_name(val.bufnr, false) then
            table.insert(same_file_name, key)
        end
    end

    local val = { bufnr = buf, order = stepper }

    if #same_file_name > 0 then
        for _, value in ipairs(same_file_name) do
            local buffer = attached[value]
            attached[value] = nil
            attached[file_name(buffer.bufnr, true)] = buffer
        end
        name = file_name(buf, true)
    end

    attached[name] = val

    if vim.tbl_count(attached) > buffers_to_show then
        local to_be_removed = nil
        for key, _ in pairs(attached) do
            if to_be_removed == nil then
                to_be_removed = key
            elseif attached[to_be_removed].order > val.order then
                to_be_removed = key
            end
        end

        attached[to_be_removed] = nil
    end

    vim.api.nvim_buf_attach(buf, false, {
        on_detach = function(_, _)
            if attached[file_name(buf, true)] then
                attached[file_name(buf, true)] = nil
            else
                attached[file_name(buf, false)] = nil
            end
            print("detached")
        end,
    })
end

function M.open()
    if vim.api.nvim_win_is_valid(plugin_window) then
        return
    end

    main_buf = vim.api.nvim_get_current_buf()

    local plugin_buf = vim.api.nvim_create_buf(false, true)
    local max_val = 1

    local line = 0
    for key, val in pairs(attached) do
        max_val = math.max(max_val, vim.fn.strdisplaywidth(key))
        vim.api.nvim_buf_set_lines(plugin_buf, line, line + 1, false, { key })
        if val.bufnr == main_buf then
            local ns = vim.api.nvim_create_namespace("BufferPicker")
            vim.api.nvim_buf_set_extmark(plugin_buf, ns, line, 0, {
                sign_text = ">",
                sign_hl_group = "CursorLineNr",
            })
        end
        line = line + 1
    end
    vim.bo[plugin_buf].modifiable = false

    local editor_width = vim.o.columns -- columns
    local editor_height = vim.o.lines  -- rows

    max_val = math.max(max_val + 10, math.floor(editor_width / 3))

    local opts = {
        height = buffers_to_show,
        width = math.min(max_val, editor_width),
        relative = "editor",
        col = editor_width / 2 - max_val / 2,
        row = editor_height / 2 - buffers_to_show / 2,
        title = "Buffers",
        title_pos = "center",
    }

    plugin_window = vim.api.nvim_open_win(plugin_buf, true, opts)
    vim.wo[plugin_window].signcolumn = "yes:1"
    local closure_variable = plugin_window

    vim.api.nvim_create_autocmd({ "WinLeave" }, {
        buffer = plugin_buf,
        callback = function()
            vim.schedule(function()
                if not vim.api.nvim_win_is_valid(closure_variable) then
                    return
                end
                vim.api.nvim_win_close(closure_variable, true)
            end)
        end,
    })

    vim.keymap.set("n", "<cr>", function()
        local row = vim.api.nvim_win_get_cursor(plugin_window)[1] - 1
        local name = vim.api.nvim_buf_get_lines(plugin_buf, row, row + 1, true)[1]

        vim.api.nvim_win_close(plugin_window, true)
        vim.api.nvim_win_set_buf(0, attached[name].bufnr)
    end, { buffer = plugin_buf, desc = "Enter buffer" })

    vim.keymap.set("n", "dd", function()
        local row_col = vim.api.nvim_win_get_cursor(plugin_window)
        local row = row_col[1] - 1

        local name = vim.api.nvim_buf_get_lines(plugin_buf, row, row + 1, true)[1]
        vim.api.nvim_buf_delete(attached[name].bufnr, {})

        vim.api.nvim_win_close(plugin_window, true)
        M.open()

        row_col[1] = math.max(1, row_col[1] - 1)
        vim.api.nvim_win_set_cursor(plugin_window, row_col)
    end, { buffer = plugin_buf, desc = "Close buffer" })

    vim.keymap.set("n", "q", function()
        vim.api.nvim_win_close(plugin_window, false)
    end, { buffer = plugin_buf, desc = "Close buffer picker" })
end

---@class BufferPickerOptions
---@field key? string Normal-mode mapping that opens the picker. Defaults to "<leader>b".

---Configure the buffer picker and register its keymap.
---@param opts? BufferPickerOptions
function M.setup(opts)
    opts = opts or {}

    vim.api.nvim_create_autocmd({ "BufAdd", "BufWinEnter" }, {
        group = vim.api.nvim_create_augroup("BufferPicker", { clear = true }),
        callback = function(event)
            attach(event.buf)
        end,
    })

    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        attach(buf)
    end

    vim.keymap.set("n", opts.key or "<leader>b", function()
        if vim.api.nvim_win_is_valid(plugin_window) then
            vim.api.nvim_win_close(plugin_window, true)
        else
            M.open()
        end
    end, { desc = "Open buffer picker" })
end

M.setup()
return M
