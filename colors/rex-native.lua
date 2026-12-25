-- Keep colors as terminal slots so Rex owns their appearance in every pane.
vim.o.termguicolors = false
vim.cmd.highlight("clear")
vim.g.colors_name = "rex-native"

local function set(name, spec)
	vim.api.nvim_set_hl(0, name, spec)
end

local red, green, yellow, blue, magenta, cyan, muted = 1, 2, 3, 4, 5, 6, 8

local groups = {
	Normal = {},
	NormalFloat = {},
	NormalDark = {},
	FloatBorder = { ctermfg = cyan },
	FloatTitle = { ctermfg = blue, bold = true },
	WinSeparator = { ctermfg = muted },
	LineNr = {},
	CursorLineNr = { ctermfg = cyan, bold = true },
	CursorLine = { underline = true },
	Visual = { reverse = true },
	Search = { ctermfg = yellow, underline = true },
	CurSearch = { reverse = true, bold = true },
	MatchParen = { ctermfg = cyan, underline = true, bold = true },
	Directory = { ctermfg = blue },
	Title = { ctermfg = blue, bold = true },
	StatusLine = { reverse = true },
	StatusLineNC = { underline = true },
	TabLine = { underline = true },
	TabLineFill = {},
	TabLineSel = { reverse = true, bold = true },
	NonText = { ctermfg = muted },
	Whitespace = { ctermfg = muted },
	Pmenu = {},
	PmenuSel = { reverse = true },
	PmenuKind = { ctermfg = cyan },
	PmenuExtra = { ctermfg = muted },
	PmenuSbar = { underline = true },
	PmenuThumb = { ctermbg = cyan },
	PmenuMatch = { ctermfg = blue, bold = true },

	Comment = { italic = true },
	Constant = { ctermfg = yellow },
	String = { ctermfg = green },
	Number = { ctermfg = yellow },
	Identifier = {},
	Function = { ctermfg = blue },
	Statement = { ctermfg = magenta, bold = true },
	Operator = {},
	PreProc = { ctermfg = magenta },
	Type = { ctermfg = cyan },
	Special = { ctermfg = cyan },
	Delimiter = {},
	Todo = { ctermfg = yellow, bold = true },
	Added = { ctermfg = green },
	Changed = { ctermfg = yellow },
	Removed = { ctermfg = red },
	DiffAdd = { ctermfg = green },
	DiffChange = { ctermfg = yellow },
	DiffDelete = { ctermfg = red },
	DiffText = { ctermfg = yellow, bold = true, underline = true },
	["@variable"] = {},
	["@variable.builtin"] = { ctermfg = magenta },
	["@markup.link"] = { ctermfg = blue, underline = true },
}

for name, spec in pairs(groups) do
	set(name, spec)
end

local links = {
	NormalNC = "Normal",
	SignColumn = "Normal",
	FoldColumn = "LineNr",
	EndOfBuffer = "NonText",
	CursorColumn = "CursorLine",
	IncSearch = "CurSearch",
	QuickFixLine = "Visual",
	PmenuKindSel = "PmenuSel",
	PmenuExtraSel = "PmenuSel",
	PmenuMatchSel = "PmenuSel",
	["@markup.link.url"] = "@markup.link",
	BlinkCmpMenu = "Pmenu",
	BlinkCmpMenuBorder = "FloatBorder",
	BlinkCmpMenuSelection = "PmenuSel",
	BlinkCmpLabelMatch = "PmenuMatch",
	BlinkCmpDoc = "NormalFloat",
	BlinkCmpDocBorder = "FloatBorder",
	BlinkCmpSignatureHelpBorder = "FloatBorder",
	SnacksPickerPreviewBorder = "FloatBorder",
	SnacksPickerPreviewTitle = "FloatTitle",
	SnacksPickerBorder = "FloatBorder",
	SnacksPickerTitle = "FloatTitle",
	SnacksPickerMatch = "PmenuMatch",
	SnacksPickerListCursorLine = "Visual",
	GitSignsAdd = "Added",
	GitSignsChange = "Changed",
	GitSignsDelete = "Removed",
	BufferLineFill = "Normal",
	BufferLineBackground = "TabLine",
	BufferLineBufferSelected = "TabLineSel",
	BufferLineBufferVisible = "TabLine",
	BufferLineModified = "Changed",
	BufferLineModifiedSelected = "Changed",
	BufferLineIndicatorSelected = "CursorLineNr",
}

for name, target in pairs(links) do
	set(name, { link = target })
end

for name, color in pairs({ Error = red, Warn = yellow, Info = blue, Hint = cyan, Ok = green }) do
	local diagnostic = "Diagnostic" .. name
	set(diagnostic, { ctermfg = color })
	set("DiagnosticVirtualText" .. name, { link = diagnostic })
	set("DiagnosticSign" .. name, { link = diagnostic })
	set("DiagnosticUnderline" .. name, { ctermfg = color, underline = true })
end
