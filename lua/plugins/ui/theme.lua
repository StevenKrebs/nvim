-- Theme and statusline colors
require("kanagawa").setup({
	colors = {
		theme = {
			all = { ui = { bg_gutter = "none" } },
			wave = {
				ui = {
					bg = "#1e1e1e",
					bg_p1 = "#2a2a2a",
					bg_p2 = "#363636",
					nontext = "#545454",
					whitespace = "#545454",
					float = { fg_border = "#545454" },
				},
				syn = { string = "#76946a" },
				-- Kanagawa replaces the terminal palette as a list.
				term = {
					"#16161d", "#c34043", "#76946a", "#c0a36e",
					"#7e9cd8", "#957fb8", "#6a9589", "#c8c093",
					"#727169", "#e46876", "#76946a", "#e6c384",
					"#7fb4ca", "#b8b4d0", "#7aa89f", "#dcd7ba",
					"#ffa066", "#ff5d62",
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
