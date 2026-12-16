gh = function(x)
	return "https://github.com/" .. x
end

vim.pack.add({
	-- UI
	{ src = gh("rose-pine/neovim"), name = "rose-pine" },
	{ src = gh("folke/snacks.nvim") },
	{ src = gh("folke/trouble.nvim") },
	{ src = gh("nvim-lualine/lualine.nvim") },
	{ src = gh("b0o/incline.nvim") },
	{ src = gh("esmuellert/codediff.nvim") },
	{ src = gh("rachartier/tiny-cmdline.nvim") },

	-- Editor
	{ src = gh("nvimtools/none-ls.nvim") },
	{ src = gh("nvim-treesitter/nvim-treesitter") },
	{ src = gh("mks-h/treesitter-autoinstall.nvim") },
	{ src = gh("nvim-mini/mini.pairs") },
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("^1"), name="blink.cmp"  },
	{ src = gh("folke/todo-comments.nvim") },
	{ src = gh("lewis6991/gitsigns.nvim") },
	{ src = gh("linrongbin16/gitlinker.nvim") },
	{ src = gh("brenoprata10/nvim-highlight-colors") },
	{ src = gh("christoomey/vim-tmux-navigator") },
	{ src = gh("rafamadriz/friendly-snippets") },
	{ src = gh("NMAC427/guess-indent.nvim") },

	-- Git
	{ src = gh("nvim-lua/plenary.nvim") },
	{ src = gh("NeogitOrg/neogit") },
	{ src = gh("akinsho/git-conflict.nvim") },

	-- java
	{ src = gh("mfussenegger/nvim-jdtls") },

	-- LSP
	{ src = gh("neovim/nvim-lspconfig") },
	{ src = gh("mason-org/mason.nvim") },
	{ src = gh("WhoIsSethDaniel/mason-tool-installer.nvim") },

	-- Util
	{ src = gh("stevearc/oil.nvim") }
})

require("plugins.theme")
require("plugins.ui")
require("plugins.treesitter")
require("plugins.completion")
require("plugins.lsp")
require("plugins.oil")
require("plugins.snack")
require("plugins.git")
require("plugins.editor")
