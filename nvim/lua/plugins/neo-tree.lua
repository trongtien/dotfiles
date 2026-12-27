-- Neo-tree: chỉ dùng làm cây file/folder (không buffers, git, diagnostics)
return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"MunifTanjim/nui.nvim",
		"nvim-tree/nvim-web-devicons",
	},
	-- lazy load: chỉ tải khi bấm <leader>e hoặc gọi :Neotree
	cmd = "Neotree",
	keys = {
		{
			"<leader>e",
			function()
				require("neo-tree.command").execute({ toggle = true, dir = vim.uv.cwd() })
			end,
			desc = "Explorer (Neo-tree)",
		},
	},
	opts = {
		sources = { "filesystem" },
		close_if_last_window = true,
		popup_border_style = "rounded",
		-- tắt những thứ không cần để nhẹ hơn
		enable_git_status = false,
		enable_diagnostics = false,
		sort_case_insensitive = true,
		source_selector = { winbar = false, statusline = false },

		default_component_configs = {
			file_size = { enabled = false },
			type = { enabled = false },
			last_modified = { enabled = false },
			created = { enabled = false },
			symlink_target = { enabled = false },
		},

		window = {
			position = "left",
			width = 32,
			mappings = {
				-- <space> là leader: bỏ để <leader>e đóng được cây ngay trong cửa sổ neo-tree
				["<space>"] = "none",
				-- s/S mặc định mở split, sẽ chặn sh/sl/ss/sv của bạn
				["s"] = "none",
				["S"] = "none",
				["<C-v>"] = "open_vsplit",
				["<M-h>"] = "open_split", -- giống oil
				["l"] = "open",
				["h"] = "close_node",
				-- d đưa vào thùng rác thay vì xóa vĩnh viễn (u: hoàn tác, U: khôi phục)
				["d"] = "trash",
			},
		},

		filesystem = {
			-- oil đang xử lý `nvim .` / `:e folder`, neo-tree không chiếm
			hijack_netrw_behavior = "disabled",
			follow_current_file = { enabled = true, leave_dirs_open = false },
			-- tự refresh khi file thay đổi ngoài nvim (chỉ theo dõi folder đang mở)
			use_libuv_file_watcher = true,
			async_directory_scan = "auto",
			scan_mode = "shallow",
			group_empty_dirs = false,
			filtered_items = {
				visible = false, -- bấm H để hiện/ẩn
				hide_dotfiles = false,
				hide_gitignored = false, -- không gọi git
				hide_by_name = { ".git", "node_modules", "dev-tools.locks", "dune.lock", "_build" },
				never_show = { ".DS_Store" },
			},
		},
	},
}
