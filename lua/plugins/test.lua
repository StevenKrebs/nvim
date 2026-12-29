local map = vim.keymap.set
local python = require("config.python")
local neotest

local function project_root(path, markers)
	local start = path and path ~= "" and vim.fs.dirname(path) or vim.fn.getcwd()
	local match = vim.fs.find(markers, { path = start, upward = true })[1]
	return match and vim.fs.dirname(match) or start
end

local function js_root(path)
	return project_root(path, {
		"package.json",
		"pnpm-workspace.yaml",
		"package-lock.json",
		"yarn.lock",
		"bun.lock",
		"bun.lockb",
		"jest.config.ts",
		"jest.config.mts",
		"jest.config.cts",
		"jest.config.js",
		"jest.config.mjs",
		"jest.config.cjs",
		"vitest.config.ts",
		"vitest.config.mts",
		"vitest.config.cts",
		"vitest.config.js",
		"vitest.config.mjs",
		"vitest.config.cjs",
	})
end

local function current_path()
	return vim.api.nvim_buf_get_name(0)
end

local function get_neotest()
	if not neotest then
		local plugin = require("neotest")
		local vitest = require("neotest-vitest")({
			filter_dir = function(name)
				return not vim.tbl_contains({ ".git", ".next", "dist", "node_modules" }, name)
			end,
		})
		local is_vitest_test_file = vitest.is_test_file
		vitest.is_test_file = function(path)
			local ok, result = pcall(is_vitest_test_file, path)
			if not ok then
				vim.schedule(function()
					vim.notify_once("Vitest discovery skipped: " .. tostring(result), vim.log.levels.WARN)
				end)
				return false
			end
			return result
		end

		plugin.setup({
			adapters = {
				require("neotest-python")({
					python = python.resolve,
					dap = { justMyCode = false },
				}),
				require("neotest-rust")({
					args = { "--no-capture" },
				}),
				require("neotest-jest")({
					cwd = js_root,
				}),
				vitest,
			},
		})
		neotest = plugin
	end
	return neotest
end

local function run_project()
	get_neotest().run.run(project_root(current_path(), {
		".git",
		"pyproject.toml",
		"Cargo.toml",
		"package.json",
		"pnpm-workspace.yaml",
		"jest.config.ts",
		"jest.config.mts",
		"jest.config.cts",
		"jest.config.js",
		"jest.config.mjs",
		"jest.config.cjs",
		"vitest.config.ts",
		"vitest.config.mts",
		"vitest.config.cts",
		"vitest.config.js",
		"vitest.config.mjs",
		"vitest.config.cjs",
	}))
end

map("n", "<leader>ta", function()
	get_neotest().run.attach()
end, { desc = "Attach to test" })
map("n", "<leader>td", function()
	get_neotest().run.run({ strategy = "dap" })
end, { desc = "Debug nearest test" })
map("n", "<leader>tf", function()
	get_neotest().run.run(current_path())
end, { desc = "Run file tests" })
map("n", "<leader>tn", function()
	get_neotest().run.run()
end, { desc = "Run nearest test" })
map("n", "<leader>to", function()
	get_neotest().output.open({ enter = true, auto_close = true })
end, { desc = "Open test output" })
map("n", "<leader>tO", function()
	get_neotest().output_panel.toggle()
end, { desc = "Toggle test output panel" })
map("n", "<leader>tr", function()
	run_project()
end, { desc = "Run project tests" })
map("n", "<leader>ts", function()
	get_neotest().summary.toggle()
end, { desc = "Toggle test summary" })
map("n", "<leader>tx", function()
	get_neotest().run.stop()
end, { desc = "Stop tests" })
