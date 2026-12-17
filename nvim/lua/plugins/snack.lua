local Snacks = require("snacks")
local MapUtils = require("utils.remap_mapping")
vim.g.snacks_animate = false

Snacks.setup({
    bigfile = { enabled = true }, -- ignore lsp tresitter file big
    indent = { enabled = false },
    scroll = { enabled = false },
    icons = {
        ui = {
            hidden = "󰌑 ", -- any nerd font glyph you prefer
        },
    },
    picker = {
        enabled = true,
        layout = { preset = "telescope" },
        win = {
            input = {
                keys = {
                    -- consult :preview-key "C-SPC"
                    ["<C-Space>"] = { "toggle_preview", mode = { "i", "n" } },
                },
            },
        },
        sources = {
            files = { hidden = true },
            grep = { hidden = true },
            select = { layout = { preset = "vertico" } },
            explorer = {
                layout = {
                    hidden = { "input" },
                    auto_hide = { "input" },
                    layout = { width = 30, min_width = 30 },
                },
                icons = {
                    files = { dir = "▸ ", dir_open = "▾ ", file = "  " },
                    tree = { vertical = "  ", middle = "  ", last = "  " },
                },
            },
        },
        layouts = (function()
            local layout = {
                box = "vertical",
                backdrop = false,
                position = "bottom",
                width = 0,
                height = 19, -- 1 viền + 1 ô nhập + 17 dòng (vertico-count 17)
                border = "top",
                title = " {title} {live} {flags}",
                title_pos = "left",
                { win = "input", height = 1, border = "none" },
                {
                    box = "horizontal",
                    { win = "list", border = "none" },
                    { win = "preview", title = "{preview}", width = 0.6, border = "left" },
                },
            }
            return {
                vertico = { preview = "main", hidden = { "preview" }, layout = layout },
            }
        end)()
    },
    notifier = { enabled = true },
    statuscolumn = { enabled = false },
    words = { enabled = true },
    lazygit = {
        enabled = true,
        configure = true, -- auto-sets nvim-remote preset & syncs theme
        theme = {
            activeBorderColor = { fg = "WarningMsg", bold = true },
        },
    }
})

-- Handle lsp
MapUtils.remap_plugin({
    {
        "gI",
        function()
            local clients = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })
            if #clients > 0 then
                local params = vim.lsp.util.make_position_params(0, "utf-16")
                clients[1]:request("workspace/executeCommand", {
                    command = "typescript.goToSourceDefinition",
                    arguments = { params.textDocument.uri, params.position },
                }, function(err, result)
                    if err then
                        vim.notify("goToSourceDefinition: " .. err.message, vim.log.levels.ERROR)
                        return
                    end
                    if result and #result > 0 then
                        vim.lsp.util.show_document(result[1], "utf-16", { focus = true })
                    else
                        vim.notify("No source definition found", vim.log.levels.INFO)
                    end
                end, 0)
            else
                vim.lsp.buf.implementation()
            end
        end,
        desc = "Goto Source Definition / Implementation",
    },
    {
        "gd",
        function()
            Snacks.picker.lsp_definitions({ jump = { reuse_win = false } })
        end,
        desc = "LSP Goto Definition",
    },
    { "gD", Snacks.picker.lsp_declarations,     desc = "LSP Goto Declaration" },
    { "gy", Snacks.picker.lsp_type_definitions, desc = "LSP Goto T[y]pe Definition" },
    { "gr", Snacks.picker.lsp_references,       desc = "LSP Goto Definition" },
    { "K",  vim.lsp.buf.hover,                  desc = "Hover" },
    { "gK", vim.lsp.buf.signature_help,         desc = "Signature Help" },
    {
        "<c-k>",
        vim.lsp.buf.signature_help,
        desc = "Signature Help",
        mode = "i",
    },
    { "<leader>ek", vim.diagnostic.open_float, desc = "Show line diagnostics" },
    {
        "<c-j>",
        function()
            vim.diagnostic.jump({ count = 1, float = true })
        end,
        desc = "Jump to next diagnostic",
        mode = "n",
    },
    {
        "<leader>ca",
        vim.lsp.buf.code_action,
        desc = "Code Action",
        mode = { "n", "x" },
    },
    { "<leader>cr", vim.lsp.buf.rename,        desc = "Rename" },
    {
        "<leader>f",
        vim.lsp.buf.format
        ,
        desc = "Format code",
        mode = { "n", "x" },
    },

    { "<leader>cR", Snacks.rename.rename_file, desc = "Rename File" }
})


-- Handle docker
-- `[[` / `]]` map global ở terminal mode làm trễ phím `[` `]` (đổi tab của lazydocker),
-- nên map lại riêng trong cửa sổ này để gửi phím đi ngay
local function send_key(key)
    return {
        key,
        function()
            return key
        end,
        mode = "t",
        expr = true,
    }
end

MapUtils.remap_plugin({
    {
        "<leader>d",
        function()
            if vim.fn.executable("lazydocker") == 0 then
                vim.notify("Chưa cài lazydocker (xem README)", vim.log.levels.ERROR)
                return
            end
            Snacks.terminal("lazydocker", {
                win = { keys = { prev_tab = send_key("["), next_tab = send_key("]") } },
            })
        end,
        desc = "Lazydocker",
    },
})

-- Hannlde file
MapUtils.remap_plugin({
    { "sf", Snacks.picker.files, desc = "Find files" },
    { "sr", Snacks.picker.grep,  desc = "Live grep" },
    { "sw", Snacks.picker.grep_word, desc = "Grep word at point" },
    { "<leader><leader>", Snacks.picker.commands, desc = "M-x" },
    {
        "<leader>e",
        function()
            local explorer = Snacks.picker.get({ source = "explorer" })[1]
            if explorer then
                explorer:close()
            else
                Snacks.explorer()
            end
        end,
        desc = "File tree (toggle)",
    },
    {
        "<leader>E",
        function()
            Snacks.explorer.reveal()
        end,
        desc = "File tree (find file)",
    },
    {
        "sb",
        function()
            Snacks.picker.buffers({
                confirm = function(picker, item)
                    picker:close()
                    if not item then
                        return
                    end
                    -- If the buffer is already shown in a window (any tab),
                    -- jump to that window instead of opening it here.
                    vim.schedule(function()
                        for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
                            for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
                                if vim.api.nvim_win_get_buf(win) == item.buf then
                                    vim.api.nvim_set_current_tabpage(tab)
                                    vim.api.nvim_set_current_win(win)
                                    return
                                end
                            end
                        end
                        vim.api.nvim_set_current_buf(item.buf)
                    end)
                end,
            })
        end,
        desc = "List buffers",
    },
    { "se", Snacks.picker.diagnostics,        desc = "Diagnostics" },
    { "sc", Snacks.picker.lsp_incoming_calls, desc = "LSP incoming calls" },
    { "sn", Snacks.picker.notifications,      desc = "Notifications" },
    {
        "sh",
        Snacks.picker.git_diff,
        desc = "Git Diff (Hunks)",
    },
    {
        "]]",
        function()
            Snacks.words.jump(vim.v.count1)
        end,
        desc = "Next Reference",
        mode = { "n", "t" },
    },
    {
        "[[",
        function()
            Snacks.words.jump(-vim.v.count1)
        end,
        desc = "Prev Reference",
        mode = { "n", "t" },
    }
})
