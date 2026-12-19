-- Autocomplete giống corfu trong Doom (corfu-auto t, delay 0.1, prefix 2,
-- preselect 'prompt, preview-current nil, cycle t, count 16).
local PAGE = 16

return {
    "saghen/blink.cmp",
    version = "1.*",
    -- snippet cho java, lua, html, css, js/ts... (nguồn "snippets")
    dependencies = { "rafamadriz/friendly-snippets" },
    config = function()
        local cmp = require("blink.cmp")

        local custom_keymap = {
            preset = "none",
            ["<C-Space>"] = { "show" },
            ["<C-@>"] = { "show" },
            ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
            ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
            ["<C-n>"] = { "select_next", "show" },
            ["<C-p>"] = { "select_prev", "fallback" },
            ["<C-j>"] = { "select_next", "fallback" },
            ["<C-k>"] = { "select_prev", "fallback" },
            ["<C-d>"] = {
                function(cmp)
                    return cmp.select_next({ count = PAGE })
                end,
                "fallback",
            },
            ["<C-u>"] = {
                function(cmp)
                    return cmp.select_prev({ count = PAGE })
                end,
                "fallback",
            },
            -- RET: chèn nếu đã chọn, chưa chọn thì xuống dòng
            ["<CR>"] = { "accept", "fallback" },
            -- C-h: bật/tắt docs (corfu-popupinfo-toggle)
            ["<C-h>"] = {
                function(cmp)
                    if not cmp.is_visible() then
                        return
                    end
                    if cmp.is_documentation_visible() then
                        return cmp.hide_documentation()
                    end
                    return cmp.show_documentation()
                end,
                "fallback",
            },
        }
        cmp.setup({
            keymap=custom_keymap,
            appearance = { nerd_font_variant = "mono" },
            completion = {
                list = {
                    max_items = 200,
                    selection = { preselect = false, auto_insert = false },
                    cycle = { from_bottom = true, from_top = true },
                },
                menu = {
                    max_height = PAGE,
                    -- delay 0.1s khi tự bật, bấm tay thì hiện ngay
                    auto_show_delay_ms = function(ctx)
                        return ctx.trigger.initial_kind == "manual" and 0 or 100
                    end,
                },
                documentation = { auto_show = true, auto_show_delay_ms = 500 },
                ghost_text = { enabled = false },
            },
            sources = {
                default = { "lsp", "path", "snippets" },
                min_keyword_length = function(ctx)
                    return ctx.trigger.initial_kind == "manual" and 0 or 2
                end,
            },
            fuzzy = { implementation = "prefer_rust_with_warning" },
        })
    end,
}
