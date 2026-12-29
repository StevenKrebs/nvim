-- Theme and statusline colors
-- Follow Stow's link so the palette works before the next activation.
local theme_file = debug.getinfo(1, "S").source:sub(2)
local theme_dir = vim.fs.dirname(vim.uv.fs_realpath(theme_file) or theme_file)
local graphite_path = vim.fs.joinpath(theme_dir, "../../../graphite.json")
local graphite = vim.json.decode(table.concat(vim.fn.readfile(graphite_path), "\n"))
local ansi = graphite.ansi

require("kanagawa").setup({
	colors = {
		theme = {
			all = { ui = { bg_gutter = "none" } },
			wave = {
				ui = {
					bg = graphite.background,
					fg = graphite.foreground,
					bg_p1 = graphite.panel,
					bg_p2 = graphite.raised,
					bg_visual = graphite.selection,
					nontext = graphite.border,
					whitespace = graphite.border,
					float = { fg_border = graphite.border },
				},
				syn = { string = ansi.green },
				-- Kanagawa replaces the terminal palette as a list.
				term = {
					ansi.black,
					ansi.red,
					ansi.green,
					ansi.yellow,
					ansi.blue,
					ansi.magenta,
					ansi.cyan,
					ansi.white,
					ansi.brightBlack,
					ansi.brightRed,
					ansi.brightGreen,
					ansi.brightYellow,
					ansi.brightBlue,
					ansi.brightMagenta,
					ansi.brightCyan,
					ansi.brightWhite,
					"#ffa066",
					"#ff5d62",
				},
			},
		},
	},
	overrides = function(colors)
		local theme = colors.theme
		local c = require("kanagawa.lib.color")

		local function diag_color(color)
			return { fg = color, bg = c(color):blend(theme.ui.bg, 0.95):to_hex() }
		end

		return {
			Pmenu = { fg = theme.ui.shade0, bg = theme.ui.bg_p1 },
			PmenuSel = { fg = "NONE", bg = theme.ui.bg_p2 },
			PmenuSbar = { bg = theme.ui.bg_m1 },
			PmenuThumb = { bg = theme.ui.bg_p2 },
			NormalFloat = { bg = "none" },
			FloatBorder = { bg = "none" },
			FloatTitle = { bg = "none" },
			NormalDark = { fg = theme.ui.fg_dim, bg = theme.ui.bg_m3 },
			DiagnosticVirtualTextHint = diag_color(theme.diag.hint),
			DiagnosticVirtualTextInfo = diag_color(theme.diag.info),
			DiagnosticVirtualTextWarn = diag_color(theme.diag.warning),
			DiagnosticVirtualTextError = diag_color(theme.diag.error),
		}
	end,
})

-- Use Wave on Rex's graphite background.
local in_rex = (vim.env.REX_BLOCK or "") ~= "" or vim.env.TERM == "xterm-rex"
local in_tui = vim.iter(vim.api.nvim_list_uis()):any(function(ui)
	local client = vim.api.nvim_get_chan_info(ui.chan).client
	return client and client.name == "nvim-tui"
end)
vim.cmd.colorscheme(in_rex and in_tui and "kanagawa-wave" or "chatgpt-graphite")
