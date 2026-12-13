-- Palette doom-dracula (doom-themes/doom-dracula-theme.el)
local c = {
	bg = "#282a36",
	bg_alt = "#1e2029",
	base2 = "#373844",
	base3 = "#44475a",
	base4 = "#565761",
	base5 = "#6272a4",
	fg = "#f8f8f2",
	red = "#ff5555",
	orange = "#ffb86c",
	green = "#50fa7b",
	teal = "#0189cc",
	yellow = "#f1fa8c",
	blue = "#61bfff",
	magenta = "#ff79c6",
	violet = "#bd93f9",
	cyan = "#8be9fd",
	modeline = "#22242e", -- bg darken 0.15
	modeline_inactive = "#252732", -- bg darken 0.075
}

require("dracula").setup({
	colors = {
		bg = c.bg,
		fg = c.fg,
		selection = c.base3,
		comment = c.base5,
		menu = c.bg_alt,
		visual = c.base3,
		gutter_fg = c.base5,
	},
	overrides = {
		-- syntax (face categories của doom-dracula)
		Comment = { fg = c.base5 },
		["@comment"] = { link = "Comment" },
		Keyword = { fg = c.magenta },
		["@keyword"] = { fg = c.magenta },
		["@keyword.function"] = { fg = c.magenta },
		["@keyword.return"] = { fg = c.magenta },
		Function = { fg = c.green },
		["@function"] = { fg = c.green },
		["@function.call"] = { fg = c.green },
		["@function.method"] = { fg = c.teal },
		["@function.method.call"] = { fg = c.teal },
		["@function.builtin"] = { fg = c.orange },
		["@constructor"] = { fg = c.violet },
		Type = { fg = c.violet },
		["@type"] = { fg = c.violet },
		["@type.builtin"] = { fg = c.violet },
		Constant = { fg = c.cyan },
		["@constant"] = { fg = c.cyan },
		["@constant.builtin"] = { fg = c.cyan },
		String = { fg = c.yellow },
		["@string"] = { fg = c.yellow },
		Number = { fg = c.violet },
		["@number"] = { fg = c.violet },
		["@boolean"] = { fg = c.cyan },
		Operator = { fg = c.violet },
		["@operator"] = { fg = c.violet },
		["@variable"] = { fg = c.fg },
		["@variable.builtin"] = { fg = c.orange },

		-- editor
		CursorLine = { bg = c.bg_alt },
		LineNr = { fg = c.base5 },
		CursorLineNr = { fg = c.fg, bold = true },
		Visual = { bg = c.base3 },
		Search = { bg = c.base3, fg = c.fg, bold = true },
		IncSearch = { bg = c.violet, fg = c.bg },
		MatchParen = { fg = c.red, bold = true },
		WinSeparator = { fg = c.bg_alt },
		StatusLine = { bg = c.modeline, fg = c.fg },
		StatusLineNC = { bg = c.modeline_inactive, fg = c.base5 },
		NormalFloat = { bg = c.bg_alt },
		FloatBorder = { bg = c.bg_alt, fg = c.base4 },

		-- completion (corfu)
		Pmenu = { bg = c.bg_alt, fg = c.fg },
		PmenuSel = { bg = c.base3 },
		BlinkCmpMenu = { bg = c.bg_alt },
		BlinkCmpMenuBorder = { bg = c.bg_alt, fg = c.bg_alt },
		BlinkCmpMenuSelection = { bg = c.base3 },
		BlinkCmpLabelMatch = { fg = c.blue, bold = true },
		BlinkCmpDoc = { bg = c.bg_alt },
		BlinkCmpDocBorder = { bg = c.bg_alt, fg = c.bg_alt },

		-- picker (vertico/consult)
		SnacksPicker = { bg = c.bg },
		SnacksPickerBorder = { fg = c.base3, bg = c.bg },
		SnacksPickerTitle = { fg = c.violet, bold = true },
		SnacksPickerPrompt = { fg = c.violet },
		SnacksPickerListCursorLine = { bg = c.base3 },
		SnacksPickerMatch = { fg = c.blue, bold = true },
		SnacksPickerDir = { fg = c.base5 },

		-- vc-gutter
		GitSignsAdd = { fg = c.green },
		GitSignsChange = { fg = c.orange },
		GitSignsDelete = { fg = c.red },

		-- diagnostic (flycheck)
		DiagnosticError = { fg = c.red },
		DiagnosticWarn = { fg = c.yellow },
		DiagnosticInfo = { fg = c.blue },
		DiagnosticHint = { fg = c.green },
		DiagnosticUnderlineError = { undercurl = true, sp = c.red },
		DiagnosticUnderlineWarn = { undercurl = true, sp = c.yellow },
	},
})

vim.cmd.colorscheme("dracula")

-- doom-modeline: nền phẳng, không có khối màu theo mode
local function section(mode_color)
	return {
		a = { fg = mode_color, bg = c.modeline, gui = "bold" },
		b = { fg = c.fg, bg = c.modeline },
		c = { fg = c.fg, bg = c.modeline },
	}
end

return {
	colors = c,
	lualine = {
		normal = section(c.violet),
		insert = section(c.green),
		visual = section(c.orange),
		replace = section(c.red),
		command = section(c.magenta),
		inactive = {
			a = { fg = c.base5, bg = c.modeline_inactive },
			b = { fg = c.base5, bg = c.modeline_inactive },
			c = { fg = c.base5, bg = c.modeline_inactive },
		},
	},
}
