local Snacks = require("snacks")
local MapUtils = require("utils.remap_mapping")


Snacks.setup({
    indent = { enabled = true },
    scroll = { enabled = false },
    icons = {
        ui = {
            hidden = "󰌑 ", -- any nerd font glyph you prefer
        },
    },
    picker = {
        enabled = true,
        sources = {
            files = { hidden = true },
            grep = { hidden = true }
        },
        layouts = {
            default = { layout = { width = 0.9, height = 0.9 } },
        }
    },
    notifier = { enabled = true },
    statuscolumn = { enabled = true },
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


-- Hannlde git config
MapUtils.remap_plugin({



})

-- Hannlde file
MapUtils.remap_plugin({
    { "sf", Snacks.picker.files, desc = "Find files" },
    { "sr", Snacks.picker.grep,  desc = "Live grep" },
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
