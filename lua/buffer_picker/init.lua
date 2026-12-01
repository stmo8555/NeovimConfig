-- TODO: Expand duplicate buffer paths only as far as needed to distinguish them.
-- TODO: Fix buffer pinning.
-- TODO: Mark buffers with unsaved changes in the picker.
-- TODO: Toggle frequency, recency, and final score beside each buffer to explain its ranking.
local M = {}

local attached = {}
local buffers_to_show = 5
local main_buf = -1
local plugin_window = -1
local frequency_factor = 1
local oldness_penalty = 0.5

local function file_name(buf, add_dir)
    local path = vim.api.nvim_buf_get_name(buf)
    if add_dir then
        local dir = vim.fn.fnamemodify(path, ":h:t")
        local file = vim.fn.fnamemodify(path, ":t")
        return dir .. "/" .. file
    end
    return vim.fn.fnamemodify(path, ":t")
end

local function regular_buffer(buf)
    local name = file_name(buf, false)
    if name == "" then
        return false
    end

    if not vim.api.nvim_buf_is_loaded(buf) then
        return false
    end
    if vim.bo[buf].buftype ~= "" then
        return false
    end
    if not vim.bo[buf].buflisted then
        return false
    end

    return true
end

local function add_buffer(buf)
    if not regular_buffer(buf) then
        return
    end

    for _, val in ipairs(attached) do
        if val.bufnr == buf then
            return
        end
    end

    attached[#attached + 1] = { bufnr = buf, order = 0, frequency = 1 }

    for _, val in ipairs(attached) do
        if val.bufnr ~= buf then
            val.order = val.order + 1
        end
    end

    vim.api.nvim_buf_attach(buf, false, {
        on_detach = function(_, _)
            local order
            for i, val in ipairs(attached) do
                if val.bufnr == buf then
                    order = val.order
                    table.remove(attached, i)
                    break
                end
            end

            assert(order, "The buffer that detached didnt belong to our supervised buffers")

            for _, val in ipairs(attached) do
                if val.order > order then
                    val.order = val.order - 1
                end
            end
        end,
    })
end

local function visit_buffer(buf)
    if not regular_buffer(buf) then
        return
    end

    add_buffer(buf)

    for _, val in ipairs(attached) do
        if val.bufnr == buf then
            val.frequency = val.frequency + 1

            if val.order ~= 0 then
                for _, other in ipairs(attached) do
                    if other.bufnr ~= buf then
                        other.order = other.order + 1
                    end
                end
                val.order = 0
            end

            return
        end
    end
end

local function most_wanted(left, right)
    local left_score = left.frequency * frequency_factor - left.order * oldness_penalty
    local right_score = right.frequency * frequency_factor - right.order * oldness_penalty
    return left_score > right_score
end

function M.open()
    if vim.api.nvim_win_is_valid(plugin_window) then
        return
    end

    main_buf = vim.api.nvim_get_current_buf()

    local plugin_buf = vim.api.nvim_create_buf(false, true)

    table.sort(attached, most_wanted)

    local max_val = 1
    local names = {}
    for i = 1, math.min(buffers_to_show, #attached) do
        local name = file_name(attached[i].bufnr, false)

        if names[name] then
            local line_index = names[name].line
            local new_name = file_name(names[name].bufnr, true)

            max_val = math.max(max_val, vim.fn.strdisplaywidth(new_name))

            vim.api.nvim_buf_set_text(plugin_buf, line_index, 0, line_index, -1, { new_name })
            name = file_name(attached[i].bufnr, true)
        end

        vim.api.nvim_buf_set_lines(plugin_buf, i - 1, i, false, { name })

        if attached[i].bufnr == main_buf then
            local ns = vim.api.nvim_create_namespace("BufferPicker")
            vim.api.nvim_buf_set_extmark(plugin_buf, ns, i - 1, 0, {
                sign_text = ">",
                sign_hl_group = "CursorLineNr",
            })
        end

        names[name] = { bufnr = attached[i].bufnr, line = i - 1 }
        max_val = math.max(max_val, vim.fn.strdisplaywidth(name))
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

    vim.keymap.set("n", "<c-v>", function()
        if #attached == 0 then
            vim.notify_once("No buffers are loaded")
            return
        end
        local row = vim.api.nvim_win_get_cursor(plugin_window)[1]
        vim.api.nvim_win_close(plugin_window, true)
        local buf = attached[row].bufnr
        vim.api.nvim_open_win(buf, true, { split = "right" })
    end, { buffer = plugin_buf, desc = "Enter buffer in right split" })

    vim.keymap.set("n", "<cr>", function()
        if #attached == 0 then
            vim.notify_once("No buffers are loaded")
            return
        end
        local row = vim.api.nvim_win_get_cursor(plugin_window)[1]
        vim.api.nvim_win_close(plugin_window, true)
        local buf = attached[row].bufnr
        vim.api.nvim_win_set_buf(0, buf)
    end, { buffer = plugin_buf, desc = "Enter buffer" })

    vim.keymap.set("n", "dd", function()
        local row_col = vim.api.nvim_win_get_cursor(plugin_window)
        local row = row_col[1]

        vim.api.nvim_buf_delete(attached[row].bufnr, {})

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
            if event.event == "BufAdd" then
                add_buffer(event.buf)
            else
                visit_buffer(event.buf)
            end
        end
    })

    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        add_buffer(buf)
    end
    visit_buffer(vim.api.nvim_get_current_buf())

    vim.keymap.set("n", opts.key or "<leader>b", function()
        if vim.api.nvim_win_is_valid(plugin_window) then
            vim.api.nvim_win_close(plugin_window, true)
        else
            M.open()
        end
    end, { desc = "Open buffer picker" })

    vim.api.nvim_create_user_command("RecentFile", function()
        if #attached == 0 then
            vim.notify_once("No buffers are loaded")
            return
        end

        if #attached == 1 then
            vim.notify_once("Only one buffer loaded")
            return
        end

        for _, val in ipairs(attached) do
            if val.order == 1 then
                vim.api.nvim_win_set_buf(0, val.bufnr)
                return
            end
        end
    end, {})

    vim.api.nvim_create_user_command("PB", function()
        vim.print(attached)
    end, {})
end

M.setup()
return M
