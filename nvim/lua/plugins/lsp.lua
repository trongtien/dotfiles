vim.lsp.config("*", {
	capabilities = {
		workspace = {
			fileOperations = {
				didRename = true,
				willRename = true,
			},
		},
	},
})

vim.lsp.enable({
	"eslint",
	"oxlint",
	"lua_ls",
	"cssls",
	"vtsls",
	"tailwindcss",
	"glsl_analyzer",
	"rust_analyzer",
	"clangd",
	"csharp_ls",
	"gopls",
	"pyright",
	"bashls",
	"sqls",
})

-- message lỗi hiện ở cuối mọi dòng có lỗi (giống flyover bên Emacs)
vim.diagnostic.config({
	severity_sort = true,
	virtual_text = { spacing = 2, prefix = "●" },
	float = { border = "rounded" },
})

require("mason").setup()
require("mason-tool-installer").setup({
	ensure_installed = {
		"tree-sitter-cli",
		"lua-language-server",
		"prettier",
		"prettierd",
		"selene",
		"shellcheck",
		"shfmt",
		"stylua",
		"eslint-lsp",
		"oxlint",
		"oxfmt",
		"tailwindcss-language-server",
		"vtsls",
		"copilot-language-server",
		"rust-analyzer",
		"csharp-language-server",
		"gopls",
		"pyright",
		"bash-language-server",
		"sqls",
	},
	auto_update = false,
	run_on_start = true,
	start_delay = 3000, -- không tranh CPU lúc đang mở file
})
