local neogit = setmetatable({}, {
	__index = function(_, key)
		return require("neogit")[key]
	end,
})
local gitsigns = require("gitsigns")
local conflict = require("git-conflict")

vim.g.gitcommit_summary_length = 72 -- git-commit-summary-max-length

gitsigns.setup({
	signs_staged_enable = false, -- diff-hl-show-staged-changes nil
})

package.preload["neogit"] = function()
	local mod = dofile(vim.api.nvim_get_runtime_file("lua/neogit.lua", false)[1])
	package.loaded["neogit"] = mod
	mod.setup({
		kind = "replace",
		integrations = { codediff = true, snacks = true },
		diff_viewer = "codediff",
		status = { recent_commit_count = 15 }, -- magit-log-section-commit-count
		-- Phím giống magit + evil-collection trong Doom
		mappings = {
			popup = {
				["p"] = "PushPopup", -- p push (Neogit mặc định là pull)
				["P"] = false,
				["F"] = "PullPopup", -- F pull
				["O"] = "ResetPopup", -- O reset
				["X"] = false,
				["_"] = "RevertPopup", -- _ revert
				["v"] = false,
				["%"] = "WorktreePopup", -- % / * worktree
				["*"] = "WorktreePopup",
				["w"] = false,
			},
			status = {
				["X"] = "Untrack", -- X untrack
				["K"] = false,
				["|"] = "Command", -- | git command
				["Q"] = false,
				["gr"] = "RefreshBuffer", -- gr refresh
				["<c-r>"] = false,
				["yr"] = "ShowRefs", -- yr show refs
				["ys"] = "YankSelected", -- ys copy section value
				["y"] = false,
				["Y"] = false,
				["<c-j>"] = "NextSection", -- C-j / C-k / ] / [ di chuyển section
				["<c-k>"] = "PreviousSection",
				["]"] = "NextSection",
				["["] = "PreviousSection",
				["]c"] = false,
				["[c"] = false,
				["z1"] = "Depth1", -- z1..z4 thay cho 1..4
				["z2"] = "Depth2",
				["z3"] = "Depth3",
				["z4"] = "Depth4",
				["1"] = false,
				["2"] = false,
				["3"] = false,
				["4"] = false,
			},
		},
	})
	return mod
end
require("utils.later")(function()
	require("neogit")
end)

conflict.setup({ default_mappings = false })

-- magit-save-repository-buffers 'dontask
local function save_all()
	vim.cmd("silent! wall")
end

local function popup(name)
	return function()
		save_all()
		neogit.open({ name })
	end
end

local function action(name, fn, args)
	return function()
		save_all()
		neogit.action(name, fn, args)()
	end
end

-- magit-show-refs
local function show_refs()
	require("neogit.lib.async").void(function()
		local git = require("neogit.lib.git")
		require("neogit.buffers.refs_view").new(git.refs.list_parsed(), git.repo.worktree_root):open()
	end)()
end

-- magit-log-trace-definition: log các commit đổi hàm tại con trỏ
local function log_function()
	local node = vim.treesitter.get_node()
	while node and not node:type():find("function") and not node:type():find("method") do
		node = node:parent()
	end
	if not node then
		return vim.notify("Không tìm thấy hàm tại con trỏ", vim.log.levels.WARN)
	end
	local s, _, e = node:range()
	vim.cmd(("%d,%dNeogitLogCurrent"):format(s + 1, e + 1))
end

local function has_conflict()
	return vim.fn.search([[^<<<<<<< ]], "nwc") > 0
end

-- magit-ediff-dwim: file đang conflict thì mở 3-way merge, không thì diff với HEAD
local function ediff()
	vim.cmd(has_conflict() and "CodeDiff merge %" or "CodeDiff file HEAD")
end

-- smerge-keep-current: giữ phần conflict mà con trỏ đang đứng
local function keep_current()
	local start = vim.fn.search([[^\(<<<<<<<\||||||||\|=======\)]], "bcnW")
	if start == 0 then
		return vim.notify("Con trỏ không nằm trong conflict", vim.log.levels.WARN)
	end
	local marker = vim.fn.getline(start):sub(1, 1)
	conflict.choose(({ ["<"] = "ours", ["|"] = "base", ["="] = "theirs" })[marker])
end

local map = vim.keymap.set
map("n", "]n", function()
	conflict.find_next("ours")
end, { desc = "Conflict kế tiếp" })
map("n", "[n", function()
	conflict.find_prev("ours")
end, { desc = "Conflict trước" })

local keys = {
	{ "g", popup(nil), "Neogit status" },
	{ "k", gitsigns.blame_line, "Blame dòng hiện tại" },
	{ "h", gitsigns.preview_hunk_inline, "Preview hunk" },
	{ "a", action("log", "log_all_branches", { "--graph", "--decorate" }), "Log tất cả branch" },
	{ "i", action("rebase", "interactively"), "Rebase interactive" },
	{ "p", action("push", "to_pushremote"), "Push" },
	{ "P", action("pull", "from_upstream"), "Pull" },
	{ "w", popup("worktree"), "Worktree" },
	{ "x", popup("cherry_pick"), "Cherry-pick" },
	{ "X", popup("reset"), "Reset" },
	-- diff
	{ "dd", action("diff", "unstaged"), "Diff chưa stage" },
	{ "ds", action("diff", "staged"), "Diff đã stage" },
	{ "df", "<cmd>CodeDiff file HEAD<cr>", "Diff file hiện tại" },
	{ "dr", action("diff", "range"), "Diff với branch/commit" },
	{ "de", ediff, "Ediff file (3 cửa sổ)" },
	-- stash
	{ "zz", action("stash", "both"), "Stash tất cả" },
	{ "zs", popup("stash"), "Stash (menu)" },
	{ "zl", action("stash", "list"), "Danh sách stash" },
	{ "zp", action("stash", "pop"), "Pop stash" },
	{ "za", action("stash", "apply"), "Apply stash" },
	-- merge conflict
	{ "mn", function() conflict.find_next("ours") end, "Conflict kế tiếp" },
	{ "mN", function() conflict.find_prev("ours") end, "Conflict trước" },
	{ "mu", function() conflict.choose("ours") end, "Giữ của mình (upper)" },
	{ "ml", function() conflict.choose("theirs") end, "Giữ của họ (lower)" },
	{ "ma", function() conflict.choose("both") end, "Giữ cả hai" },
	{ "mc", keep_current, "Giữ bản tại con trỏ" },
	{ "me", "<cmd>CodeDiff merge %<cr>", "Ediff 3-way" },
	{ "mm", popup("merge"), "Merge (menu)" },
	-- list
	{ "lb", show_refs, "Branches & tags" },
	{ "lf", "<cmd>NeogitLogCurrent<cr>", "Log file hiện tại" },
	{ "lt", log_function, "Log hàm tại con trỏ" },
}
for _, k in ipairs(keys) do
	map("n", "<leader>g" .. k[1], k[2], { desc = k[3] })
end

-- Commit buffer: :q = commit (with-editor-finish), :q! = huỷ (with-editor-cancel)
vim.api.nvim_create_autocmd("FileType", {
	pattern = "gitcommit",
	callback = function(args)
		vim.keymap.set("c", "<CR>", function()
			if vim.fn.getcmdtype() == ":" then
				local cmd = vim.fn.getcmdline()
				if cmd == "q" then
					return "<C-u>normal ZZ<CR>"
				elseif cmd == "q!" then
					return "<C-u>normal ZQ<CR>"
				end
			end
			return "<CR>"
		end, { buffer = args.buf, expr = true })
	end,
})
