local ts = require("nvim-treesitter")
local ensure_installed = {
	"astro",
	"bash",
	"c",
	"cmake",
	"cpp",
	"css",
	"diff",
	"fish",
	"gitignore",
	"go",
	"graphql",
	"html",
	"http",
	"java",
	"javascript",
	"jsdoc",
	"json",
	"lua",
	"luadoc",
	"luap",
	"markdown",
	"markdown_inline",
	"php",
	"printf",
	"python",
	"query",
	"regex",
	"rust",
	"scss",
	"sql",
	"svelte",
	"toml",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"xml",
	"yaml",
}

-- cài parser còn thiếu, sau khi đã vẽ màn hình
require("utils.later")(function()
	ts.install(ensure_installed)
end)

local function start(buf)
	local ok = pcall(vim.treesitter.start, buf)
	if ok then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end
	return ok
end

local unavailable = {} -- filetype không có parser (picker, oil, thông báo...), khỏi dò lại mỗi lần mở

vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(args.match)
		-- parser đã có thì bật luôn, không phải quét thư mục parser
		if not lang or unavailable[lang] or start(args.buf) then
			return
		end
		if not vim.list_contains(ts.get_available(), lang) then
			unavailable[lang] = true
			return
		end
		-- auto install
		if not vim.list_contains(ts.get_installed(), lang) then
			ts.install(lang):await(vim.schedule_wrap(function()
				if vim.api.nvim_buf_is_valid(args.buf) then
					start(args.buf)
				end
			end))
		end
	end,
})
