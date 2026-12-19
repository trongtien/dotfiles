return {
  { "nvim-lua/plenary.nvim" },
  {
   "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      "nvim-telescope/telescope-smart-history.nvim",
      "nvim-telescope/telescope-ui-select.nvim",
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({
        extensions = {
          ["ui-select"] = { require("telescope.themes").get_dropdown({}) },
        },
      })

      -- smart_history cần thêm "kkharji/sqlite.lua" nên chưa load ở đây
      pcall(telescope.load_extension, "fzf")
      pcall(telescope.load_extension, "ui-select")

      -- giữ phím cũ của Snacks.picker
      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "sf", builtin.find_files, { desc = "Find files" })
      vim.keymap.set("n", "sr", builtin.live_grep, { desc = "Live grep" })
      vim.keymap.set("n", "sw", builtin.grep_string, { desc = "Grep word at point" })
      vim.keymap.set("n", "<leader><leader>", builtin.commands, { desc = "M-x" })
    end,
  },
}
