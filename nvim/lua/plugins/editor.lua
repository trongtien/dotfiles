require("mini.pairs").setup() -- smartparens
require("todo-comments").setup() -- hl-todo
require("guess-indent").setup() -- whitespace +guess

-- whitespace +trim (ws-butler): khi lưu chỉ xoá khoảng trắng cuối dòng ở những dòng đã sửa
vim.api.nvim_create_autocmd("BufWritePre", {
	group = vim.api.nvim_create_augroup("TrimWhitespace", {}),
	callback = function(args)
		if not vim.bo[args.buf].modifiable or vim.bo[args.buf].binary then
			return
		end
		local function trim(first, last)
			vim.cmd(("keepjumps keeppatterns silent! %d,%ds/\\s\\+$//e"):format(first, last))
		end
		local view = vim.fn.winsaveview()
		local hunks = require("gitsigns").get_hunks(args.buf)
		if hunks then
			for _, h in ipairs(hunks) do
				if h.added.count > 0 then
					trim(h.added.start, h.added.start + h.added.count - 1)
				end
			end
		else
			trim(1, vim.api.nvim_buf_line_count(args.buf))
		end
		vim.fn.winrestview(view)
	end,
})
