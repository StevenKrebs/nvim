-- Snacks powers the dashboard, picker, notifier, and several utility actions
-- used across the rest of the UI modules.
local function project_picker_cwd(opts)
	opts.cwd = opts.cwd or Snacks.git.get_root() or Snacks.git.get_root(vim.fn.getcwd())
end

-- shortcut: retry with the buffer's real path until Snacks handles symlinked paths.
vim.filetype.add({
	pattern = {
		[".+"] = {
			function(path, buf)
				if not buf or vim.bo[buf].filetype == "bigfile" then
					return
				end
				local real_path = vim.fs.normalize(vim.api.nvim_buf_get_name(buf))
				if
					path ~= real_path
					and vim.uv.fs_realpath(path) == real_path
					and vim.filetype.match({ buf = buf }) == "bigfile"
				then
					return "bigfile"
				end
			end,
			{ priority = 1 },
		},
	},
})

require("snacks").setup({
	bigfile = { enabled = true },
	indent = { enabled = true },
	notifier = {
		enabled = true,
		top_down = false,
		margin = { top = 0, right = 1, bottom = 1 },
	},
	styles = {
		notification = {
			wo = { wrap = true, linebreak = true },
		},
	},
	dashboard = {
		sections = {
			{ section = "header" },
			{
				title = "Files",
				padding = 1,
				{ icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
				{ icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.picker.files()" },
				{ icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.picker.grep()" },
			},
			{
				title = "Sessions",
				padding = 1,
				{
					icon = " ",
					key = "a",
					desc = "Open Agent",
					action = ":DashboardAgent",
				},
				{ icon = " ", key = "r", desc = "Restore Session", action = ":lua require('persistence').load()" },
				{
					icon = " ",
					key = "l",
					desc = "Last Session",
					action = ":lua require('persistence').load({ last = true })",
				},
				{
					icon = "󰱼 ",
					key = "s",
					desc = "Select Session",
					action = ":lua require('persistence').select()",
				},
			},
			{
				title = "Menu",
				padding = 1,
				{
					icon = " ",
					key = "c",
					desc = "Config",
					action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })",
				},
				{ icon = " ", key = "u", desc = "Check Plugin Updates", action = ":VahtiCheck" },
				{ icon = " ", key = "U", desc = "Review Plugin Updates", action = ":PackUpdate" },
				{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
			},
			{ title = "Recent Files", section = "recent_files", padding = 2 },
			{ title = "Projects", section = "projects", padding = 2 },
			{
				text = { { "  nvim v" .. tostring(vim.version()), hl = "SnacksDashboardFooter" } },
				align = "center",
				padding = 1,
			},
		},
		preset = {
			pick = function(cmd, opts)
				return Snacks.picker[cmd](opts)
			end,
			header = [[
                                                                   
      ████ ██████           █████      ██                 btw
     ███████████             █████                            
     █████████ ███████████████████ ███   ███████████  
    █████████  ███    █████████████ █████ ██████████████  
   █████████ ██████████ █████████ █████ █████ ████ █████  
 ███████████ ███    ███ █████████ █████ █████ ████ █████ 
██████  █████████████████████ ████ █████ █████ ████ ██████
]],
		},
	},
	picker = {
		enabled = true,
		sources = {
			select = {
				kinds = {
					sidekick_cli = {
						matcher = { sort_empty = true },
						sort = { fields = { "score:desc", "agent_priority", "idx" } },
						transform = function(item)
							item.agent_priority = item.item.tool.name == "opencode" and 0 or 1
						end,
					},
				},
			},
			explorer = {
				hidden = true,
				ignored = true,
				exclude = { ".DS_Store", "node_modules", ".git" },
				auto_close = false,
				jump = { close = false },
				actions = {
					toggle_preview_cycle = function(picker)
						local layout = vim.deepcopy(picker.resolved_layout)
						local hidden = layout.hidden or {}
						local is_hidden = vim.tbl_contains(hidden, "preview")

						hidden = vim.tbl_filter(function(win)
							return win ~= "preview"
						end, hidden)

						if is_hidden then
							-- no preview -> centered overlay preview
							layout.hidden = hidden
							layout.preview = "main"
						else
							-- overlay preview -> no preview
							table.insert(hidden, "preview")
							layout.hidden = hidden
							layout.preview = nil
						end

						picker:set_layout(layout)
					end,
				},
				win = {
					list = {
						keys = {
							["P"] = "toggle_preview_cycle",
						},
					},
					preview = {
						border = "rounded",
						title = "Preview of {preview}",
						title_pos = "center",
					},
				},
			},
			files = {
				config = project_picker_cwd,
				hidden = true,
				ignored = false,
			},
			grep = {
				config = project_picker_cwd,
			},
		},
	},
})
