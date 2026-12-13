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
	-- theo init.el của Doom
	"clangd",
	"csharp_ls",
	"gopls",
	"pyright",
	"bashls",
	"sqls",
})

-- giống flycheck: gạch chân + sign, message chỉ hiện ở dòng đang đứng
vim.diagnostic.config({
	severity_sort = true,
	virtual_text = { current_line = true },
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
		"jdtls",
		"csharp-language-server",
		"gopls",
		"pyright",
		"bash-language-server",
		"sqls",
	},
	auto_update = false,
	run_on_start = true,
})
