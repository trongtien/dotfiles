return {
    "nvim-treesitter/nvim-treesitter",
    dependencies = {
        { "reasonml-editor/tree-sitter-reason" },
    },

    build = ":TSUpdate",
    branch = "main",
    lazy = false,
    config = function()
        local ensure_installed = {
            "astro",
            "bash",
            "c",
            "cmake",
            "cpp",
            "css",
            "diff",
            "fish",
            "gitignore",
            "go",
            "graphql",
            "html",
            "http",
            "java",
            "javascript",
            "jsdoc",
            "json",
            "lua",
            "luadoc",
            "luap",
            "markdown",
            "markdown_inline",
            "php",
            "printf",
            "python",
            "query",
            "regex",
            "rust",
            "scss",
            "sql",
            "svelte",
            "toml",
            "tsx",
            "typescript",
            "vim",
            "vimdoc",
            "xml",
            "yaml",
        }

        local ts = require("nvim-treesitter")
        ts.install(ensure_installed)

        local function start(buf)
            if pcall(vim.treesitter.start, buf) then
                vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end

        vim.api.nvim_create_autocmd("FileType", {
            callback = function(args)
                local lang = vim.treesitter.language.get_lang(args.match)
                if not lang then
                    return
                end
                -- auto install
                if
                    not vim.list_contains(ts.get_installed(), lang)
                    and vim.list_contains(ts.get_available(), lang)
                then
                    ts.install(lang):await(vim.schedule_wrap(function()
                        if vim.api.nvim_buf_is_valid(args.buf) then
                            start(args.buf)
                        end
                    end))
                    return
                end
                start(args.buf)
            end,
        })
    end,
}
