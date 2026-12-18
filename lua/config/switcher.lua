-- VSCode-style MRU buffer switcher
local M = {}

local config = {
    max_height = 10,
}

-- Buffers ordered by most recently used
local mru = {}
local ns = vim.api.nvim_create_namespace("config_switcher")

local function touch(bufnr)
    if not vim.api.nvim_buf_is_valid(bufnr) then
        return
    end
    for i, b in ipairs(mru) do
        if b == bufnr then
            table.remove(mru, i)
            break
        end
    end
    table.insert(mru, 1, bufnr)
end

local function is_listed(bufnr)
    return vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].buflisted
end

local function buffer_label(bufnr)
    local name = vim.api.nvim_buf_get_name(bufnr)
    if name == "" then
        local ft = vim.bo[bufnr].filetype
        name = ft ~= "" and ("[" .. ft .. "]") or "[No Name]"
    else
        name = vim.fn.fnamemodify(name, ":~:.")
    end
    if vim.bo[bufnr].modified then
        name = name .. " ●"
    end
    return name
end

local function collect_items()
    touch(vim.api.nvim_get_current_buf())
    local seen = {}
    local items = {}
    local function add(bufnr)
        if not seen[bufnr] and is_listed(bufnr) then
            seen[bufnr] = true
            items[#items + 1] = {
                bufnr = bufnr,
                label = buffer_label(bufnr),
            }
        end
    end
    for _, bufnr in ipairs(mru) do
        add(bufnr)
    end
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        add(bufnr)
    end
    return items
end

local function read_key()
    local ok, key = pcall(function()
        return vim.fn.getcharstr()
    end)
    if not ok then
        return nil
    end
    return vim.fn.keytrans(key)
end

--- Open the modeless MRU buffer picker.
--- Navigate with k/j or Up/Down, select with Enter, cancel with Esc.
function M.open()
    local items = collect_items()
    if #items == 0 then
        return
    end

    local selected = 1

    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].filetype = ""
    vim.bo[buf].modifiable = true

    local height = math.min(#items, config.max_height)
    local width = 30
    local lines = {}
    for i, item in ipairs(items) do
        lines[i] = " " .. item.label .. " "
        width = math.max(width, vim.fn.strdisplaywidth(lines[i]))
    end
    width = math.min(width, math.max(20, vim.o.columns - 4))
    for i, line in ipairs(lines) do
        local pad = width - vim.fn.strdisplaywidth(line)
        if pad > 0 then
            lines[i] = line .. string.rep(" ", pad)
        end
    end

    local win = vim.api.nvim_open_win(buf, false, {
        relative = "editor",
        width = width,
        height = height,
        row = 1,
        col = math.max(0, math.floor((vim.o.columns - width) / 2)),
        style = "minimal",
        border = "rounded",
        zindex = 50,
    })
    vim.wo[win].wrap = false
    vim.wo[win].cursorline = false

    local function render()
        local first = math.max(1, selected - height + 1)
        local view = {}
        for i = first, math.min(#items, first + height - 1) do
            view[#view + 1] = lines[i]
        end
        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, view)
        vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
        vim.api.nvim_buf_set_extmark(buf, ns, selected - first, 0, {
            end_col = #view[selected - first + 1],
            hl_group = "PmenuSel",
        })
        vim.bo[buf].modifiable = false
        vim.cmd("redraw")
    end

    local chosen = true
    render()

    while true do
        local key = read_key()
        if key == nil then
            chosen = false
            break
        elseif key == "<Down>" or key == "j" then
            selected = (selected % #items) + 1
            render()
        elseif key == "<Up>" or key == "k" then
            selected = ((selected - 2) % #items) + 1
            render()
        elseif key == "<CR>" or key == "<NL>" then
            break
        elseif key == "<Esc>" or key == "<C-C>" then
            chosen = false
            break
        end
    end

    if vim.api.nvim_win_is_valid(win) then
        pcall(vim.api.nvim_win_close, win, true)
    end
    if vim.api.nvim_buf_is_valid(buf) then
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
    vim.cmd("redraw")

    if chosen then
        local target = items[selected].bufnr
        if vim.api.nvim_buf_is_valid(target) then
            vim.api.nvim_set_current_buf(target)
        end
    end
end

function M.setup()
    local group = vim.api.nvim_create_augroup("ConfigSwitcher", { clear = true })
    vim.api.nvim_create_autocmd("BufEnter", {
        group = group,
        callback = function(args)
            touch(args.buf)
        end,
    })
    vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
        group = group,
        callback = function(args)
            for i = #mru, 1, -1 do
                if mru[i] == args.buf then
                    table.remove(mru, i)
                end
            end
        end,
    })
    touch(vim.api.nvim_get_current_buf())
end

return M
