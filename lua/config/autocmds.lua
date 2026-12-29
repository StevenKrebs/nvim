-- Core autocmds
-- These toggle small pieces of editor state that should always exist.

vim.api.nvim_create_autocmd("VimEnter", {
	once = true,
	callback = function()
		local root = Snacks.git.get_root()
		if root then
			vim.fn.chdir(root)
		end
	end,
})

vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave" }, {
	callback = function(args)
		-- Closing a picker can fire InsertLeave in the window it returns to.
		if vim.bo[args.buf].buftype == "" then
			vim.wo[0][0].relativenumber = args.event == "InsertLeave"
		end
	end,
})

vim.api.nvim_create_autocmd("TermOpen", {
	callback = function(args)
		-- Keep Sidekick sessions out of Neovim's terminal command replay.
		if vim.bo[args.buf].filetype == "sidekick_terminal" then
			vim.api.nvim_buf_set_name(args.buf, "")
		end
		vim.wo[0][0].number = false
		vim.wo[0][0].relativenumber = false
		vim.cmd("startinsert")
	end,
})

-- Buffer lifecycle
-- Return to the dashboard once the final file closes without ending terminal jobs.

local dashboard_on_last_buffer = vim.api.nvim_create_augroup("dashboard_on_last_buffer", { clear = true })
local pending_dashboard = false

local function is_file_buffer(buf)
	return vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= ""
end

local function has_listed_file(exclude)
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= exclude and vim.bo[buf].buflisted and is_file_buffer(buf) then
			return true
		end
	end
	return false
end

local function is_empty_placeholder(buf)
	return vim.api.nvim_buf_get_name(buf) == ""
		and vim.bo[buf].buflisted
		and vim.bo[buf].buftype == ""
		and vim.bo[buf].filetype == ""
		and not vim.bo[buf].modified
		and vim.api.nvim_buf_line_count(buf) == 1
		and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
end

vim.api.nvim_create_autocmd("BufDelete", {
	group = dashboard_on_last_buffer,
	callback = function(args)
		if is_file_buffer(args.buf) then
			pending_dashboard = not has_listed_file(args.buf)
		end
	end,
})

vim.api.nvim_create_autocmd("SafeState", {
	group = dashboard_on_last_buffer,
	callback = function()
		if not pending_dashboard then
			return
		end

		if has_listed_file() then
			pending_dashboard = false
			return
		end

		local current_buf = vim.api.nvim_get_current_buf()
		if not is_empty_placeholder(current_buf) then
			return
		end

		pending_dashboard = false
		for _, win in ipairs(vim.api.nvim_list_wins()) do
			if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "snacks_dashboard" then
				return
			end
		end

		Snacks.dashboard.open({ buf = current_buf, win = 0 })
	end,
})

-- User commands

vim.api.nvim_create_user_command("PackUpdate", function()
	vim.pack.update()
	vim.notify("Plugin update review opened", vim.log.levels.INFO)
end, { desc = "Review plugin updates" })
