return {
	"stevearc/conform.nvim",
	config = function()
		local prettier = { "prettierd", "prettier", stop_after_first = true }
		require("conform").setup({
			formatters_by_ft = {
				lua = { "stylua" },
				go = { "goimports", "gofumpt" },
				python = { "isort", "black" },
				sh = { "shfmt" },
				javascript = prettier,
				javascriptreact = prettier,
				typescript = prettier,
				typescriptreact = prettier,
				json = prettier,
				jsonc = prettier,
				css = prettier,
				scss = prettier,
				html = prettier,
				yaml = prettier,
				markdown = prettier,
				odin = { "odinfmt" },
			},
			formatters = {
				odinfmt = { command = "odinfmt", args = { "-stdin" }, stdin = true },
			},
			default_format_opts = { lsp_format = "fallback" },
		})

		vim.keymap.set({ "n", "x" }, "<leader>f", function()
			require("conform").format({ async = true })
		end, { desc = "Format code" })
	end,
}
