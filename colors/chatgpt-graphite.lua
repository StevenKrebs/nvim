vim.o.background = "dark"
vim.o.termguicolors = true
vim.cmd.highlight("clear")
vim.g.colors_name = "chatgpt-graphite"

local bg = "#212121"
local recessed = "#171717"
local panel = "#303030"
local control = "#353535"
local border = "#434343"
local fg = "#ECECEC"
local muted = "#BDBDBD"
local dim = "#909090"
local blue = "#A8C3E0"
local quiet_blue = "#303D4A"
local selection = "#3C5065"
local rose = "#DFA3A3"
local sage = "#A7C9A5"
local sand = "#DCC4A0"
local lilac = "#C4B2D9"
local cyan = "#A5C9CB"
local diff_add = "#283629"
local diff_delete = "#432927"
local diff_text = "#403624"

local highlights = {
	Normal = { fg = fg, bg = bg },
	NormalNC = { link = "Normal" },
	NormalDark = { fg = muted, bg = recessed },
	NormalFloat = { fg = fg, bg = panel },
	FloatBorder = { fg = border, bg = panel },
	FloatTitle = { fg = blue, bg = panel, bold = true },
	FloatFooter = { fg = muted, bg = panel },
	WinSeparator = { fg = border },
	NonText = { fg = dim },
	Whitespace = { fg = border },
	LineNr = { fg = dim },
	CursorLineNr = { fg = blue, bold = true },
	CursorLine = { bg = panel },
	CursorColumn = { link = "CursorLine" },
	ColorColumn = { bg = panel },
	Folded = { fg = muted, bg = panel },
	FoldColumn = { link = "LineNr" },
	Visual = { bg = selection },
	QuickFixLine = { fg = fg, bg = selection },
	Search = { fg = fg, bg = quiet_blue },
	CurSearch = { fg = bg, bg = sand, bold = true },
	IncSearch = { link = "CurSearch" },
	MatchParen = { fg = blue, bg = quiet_blue, bold = true },
	Directory = { fg = blue },
	Title = { fg = blue, bold = true },
	StatusLine = { fg = fg, bg = recessed },
	StatusLineNC = { fg = muted, bg = recessed },
	TabLine = { fg = muted, bg = recessed },
	TabLineFill = { bg = recessed },
	TabLineSel = { fg = fg, bg = control },
	MsgArea = { fg = fg },
	MoreMsg = { fg = sage },
	ModeMsg = { fg = fg, bold = true },
	Question = { fg = blue },
	WarningMsg = { fg = sand },
	ErrorMsg = { fg = rose },
	Pmenu = { fg = fg, bg = panel },
	PmenuSel = { fg = fg, bg = selection },
	PmenuKind = { fg = cyan, bg = panel },
	PmenuKindSel = { fg = cyan, bg = selection },
	PmenuExtra = { fg = muted, bg = panel },
	PmenuExtraSel = { fg = muted, bg = selection },
	PmenuSbar = { bg = recessed },
	PmenuThumb = { bg = dim },
	PmenuMatch = { fg = blue, bold = true },
	PmenuMatchSel = { fg = blue, bold = true },

	Comment = { fg = muted, italic = true },
	Constant = { fg = sand },
	String = { fg = sage },
	Character = { link = "String" },
	Number = { fg = sand },
	Boolean = { link = "Constant" },
	Identifier = { fg = fg },
	Function = { fg = blue },
	Statement = { fg = lilac },
	Operator = { fg = fg },
	PreProc = { fg = rose },
	Type = { fg = cyan },
	Special = { fg = cyan },
	Delimiter = { fg = muted },
	Error = { fg = rose },
	Todo = { fg = sand, bold = true },
	["@variable"] = { fg = fg },
	["@variable.builtin"] = { fg = lilac },
	["@markup.link"] = { fg = blue, underline = true },
	["@markup.link.url"] = { link = "@markup.link" },

	DiagnosticVirtualTextError = { fg = rose, bg = diff_delete },
	DiagnosticVirtualTextWarn = { fg = sand, bg = diff_text },
	DiagnosticVirtualTextInfo = { fg = blue, bg = quiet_blue },
	DiagnosticVirtualTextHint = { fg = cyan, bg = quiet_blue },
	DiagnosticVirtualTextOk = { fg = sage, bg = diff_add },
	Added = { fg = sage },
	Changed = { fg = sand },
	Removed = { fg = rose },
	DiffAdd = { bg = diff_add },
	DiffChange = { bg = quiet_blue },
	DiffDelete = { fg = rose, bg = diff_delete },
	DiffText = { bg = diff_text, bold = true },

	BlinkCmpMenu = { link = "Pmenu" },
	BlinkCmpMenuBorder = { link = "FloatBorder" },
	BlinkCmpMenuSelection = { link = "PmenuSel" },
	BlinkCmpLabelMatch = { fg = blue, bold = true },
	BlinkCmpDoc = { link = "NormalFloat" },
	BlinkCmpDocBorder = { link = "FloatBorder" },
	BlinkCmpSignatureHelpBorder = { link = "FloatBorder" },
	SnacksPickerPreviewBorder = { link = "FloatBorder" },
	SnacksPickerPreviewTitle = { link = "FloatTitle" },
	SnacksPickerListCursorLine = { link = "Visual" },
}

for severity, color in pairs({ Error = rose, Warn = sand, Info = blue, Hint = cyan, Ok = sage }) do
	highlights["Diagnostic" .. severity] = { fg = color }
	highlights["DiagnosticUnderline" .. severity] = { sp = color, undercurl = true }
end

for name, spec in pairs(highlights) do
	vim.api.nvim_set_hl(0, name, spec)
end

local terminal = { bg, rose, sage, sand, blue, lilac, cyan, muted, dim, rose, sage, sand, blue, lilac, cyan, fg }
for index, color in ipairs(terminal) do
	vim.g["terminal_color_" .. (index - 1)] = color
end
