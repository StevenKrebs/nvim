vim.o.termguicolors = false
vim.cmd.highlight("clear")
vim.g.colors_name = "rex-native"

-- Let Rex supply the foreground, background, cursor, and indexed colors.
for index = 0, 15 do
	vim.g["terminal_color_" .. index] = nil
end

local groups = {
	Normal = {},
	NormalNC = { link = "Normal" },
	NormalFloat = { link = "Normal" },
	SignColumn = { link = "Normal" },
	LineNr = { ctermfg = 8 },
	CursorLine = { ctermbg = 236 },
	Visual = { ctermbg = 237 },
	NonText = { ctermfg = 7 },
	EndOfBuffer = { ctermfg = 8 },
	FloatBorder = { ctermfg = 8 },
	WinSeparator = { ctermfg = 8 },
	Pmenu = { ctermbg = 236 },
	PmenuSel = { link = "Visual" },
	StatusLine = { ctermbg = 236 },
	StatusLineNC = { link = "StatusLine" },
	TabLine = { ctermfg = 8 },
	TabLineSel = { link = "StatusLine" },
	Comment = { ctermfg = 8, italic = true },
	Constant = { ctermfg = 3 },
	String = { ctermfg = 10 },
	Number = { ctermfg = 13 },
	Function = { ctermfg = 4 },
	Statement = { ctermfg = 5 },
	Operator = { ctermfg = 3 },
	Type = { ctermfg = 14 },
	Special = { ctermfg = 12 },
	Directory = { ctermfg = 4 },
}

for name, spec in pairs(groups) do
	vim.api.nvim_set_hl(0, name, spec)
end
