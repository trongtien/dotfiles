local servers = {
	"lua_ls",
	"vtsls", -- JS/TS
	"html",
	"cssls",
	"jsonls",
	"tailwindcss",
	"eslint",
	"oxlint",
	"gopls",
	"zls",
    "ols"
}

return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"saghen/blink.cmp",
		"williamboman/mason.nvim",
		"williamboman/mason-lspconfig.nvim",
		"WhoIsSethDaniel/mason-tool-installer.nvim",
	},
	config = function()
		vim.lsp.config("*", {
			capabilities = require("blink.cmp").get_lsp_capabilities({
				workspace = {
					fileOperations = { didRename = true, willRename = true },
				},
			}),
		})

		require("mason").setup()


		require("mason-lspconfig").setup({
			ensure_installed = servers,
			automatic_enable = servers,
		})

		-- message lỗi hiện ở cuối mọi dòng có lỗi (giống flyover bên Emacs)
		vim.diagnostic.config({
			severity_sort = true,
			virtual_text = { spacing = 2, prefix = "●" },
			float = { border = "rounded" },
		})

		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
			callback = function(args)
				local builtin = require("telescope.builtin")
				local function map(mode, lhs, rhs, desc, extra)
					local opts = vim.tbl_extend("force", { buffer = args.buf, desc = desc }, extra or {})
					vim.keymap.set(mode, lhs, rhs, opts)
				end

				map("n", "gd", function()
					builtin.lsp_definitions({ reuse_win = false })
				end, "LSP Goto Definition")

				map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
				map("n", "gD", vim.lsp.buf.declaration, "LSP Goto Declaration")
				map("n", "gy", builtin.lsp_type_definitions, "LSP Goto T[y]pe Definition")
				map("n", "gI", builtin.lsp_implementations, "LSP Goto Implementation")

				-- nowait: không chờ grn/gra/grr mặc định của nvim
				map("n", "gr", builtin.lsp_references, "LSP References", { nowait = true })
				map("n", "gK", vim.lsp.buf.signature_help, "Signature Help")
				map("n", "<leader>ek", vim.diagnostic.open_float, "Show line diagnostics")
				map("n", "<C-j>", function()
					vim.diagnostic.jump({ count = 1, float = true })
				end, "Jump to next diagnostic")

				map("n", "<leader>cr", vim.lsp.buf.rename, "Rename")
				map("n", "se", builtin.diagnostics, "Diagnostics")
				map("n", "sc", builtin.lsp_incoming_calls, "LSP incoming calls")
			end,
		})
	end,
}
