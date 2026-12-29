local M = {}

function M.candidates(path)
	local cwd = vim.fn.getcwd()
	local file_dir = path and path ~= "" and vim.fs.dirname(vim.fs.abspath(path)) or cwd
	local root = vim.fs.root(file_dir, { "pyproject.toml", "setup.py", "setup.cfg", "uv.lock", ".git" }) or cwd
	local candidates, seen = {}, {}

	local function add(executable)
		if executable ~= "" and not seen[executable] and vim.fn.executable(executable) == 1 then
			seen[executable] = true
			table.insert(candidates, executable)
		end
	end

	local virtual_env = vim.env.VIRTUAL_ENV
	if virtual_env and virtual_env ~= "" then
		add(vim.fs.joinpath(virtual_env, "bin", "python"))
	end

	for _, dir in ipairs({ file_dir, root, cwd }) do
		add(vim.fs.joinpath(dir, ".venv", "bin", "python"))
		add(vim.fs.joinpath(dir, "venv", "bin", "python"))
	end

	add(vim.fn.exepath("python3"))
	add(vim.fn.exepath("python"))
	return candidates
end

function M.resolve(path)
	return M.candidates(path)[1] or "python3"
end

return M
