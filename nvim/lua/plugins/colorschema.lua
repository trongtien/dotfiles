return {
    {
        lazy = false,
        priority = 1000,
        "tjdevries/colorbuddy.nvim",
        config = function()
            vim.cmd.colorscheme "gruvbuddy"
        end,
    },
    {
        "rose-pine/neovim",
        name = "rose-pine",
        lazy = false,
        config = function()
            local colorRosePine = require("rose-pine")
            colorRosePine.setup({
                styles = { italic = false, transparency = true },
                highlight_groups = { Normal = { bg = "#101010" } },
            })
            -- vim.cmd.colorscheme("rose-pine-moon")
        end,
    }
}
