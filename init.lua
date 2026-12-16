vim.loader.enable()

-- shortcut: Bufferline and Plenary still call if_nil, remove this when both migrate.
vim.F.if_nil = vim.nonnil or vim.F.if_nil

vim.filetype.add({
	extension = {
		gotmpl = "gotmpl",
		mdx = "markdown.mdx",
	},
})

-- Must be set before any keymaps or plugins load
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	-- Foundation
	"https://github.com/echasnovski/mini.nvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/folke/sidekick.nvim",
	"https://github.com/okram78/vahti.nvim",

	-- UI (`plugins.ui`)
	"https://github.com/lewis6991/gitsigns.nvim",
	"https://github.com/numToStr/Comment.nvim",
	"https://github.com/folke/persistence.nvim",
	"https://github.com/rebelot/kanagawa.nvim",
	"https://github.com/akinsho/bufferline.nvim",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/RRethy/vim-illuminate",
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
	"https://github.com/folke/flash.nvim",
	"https://github.com/folke/which-key.nvim",
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/folke/trouble.nvim",
	"https://github.com/tpope/vim-fugitive",
	"https://github.com/willfish/herdr-navigator.nvim",

	-- LSP / completion / syntax (`plugins.lsp`)
	{ src = "https://github.com/Saghen/blink.lib", version = "main" },
	{ src = "https://github.com/Saghen/blink.cmp", version = "main" },
	"https://github.com/SmiteshP/nvim-navic",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/mfussenegger/nvim-lint",
	"https://github.com/nvim-lua/plenary.nvim",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/nvim-treesitter/nvim-treesitter-textobjects",

	-- Debug (`plugins.dap`)
	"https://github.com/mfussenegger/nvim-dap",
	"https://github.com/JarnDev/autodap.nvim",
	"https://github.com/nvim-neotest/nvim-nio",
	"https://github.com/rcarriga/nvim-dap-ui",
	"https://github.com/theHamsta/nvim-dap-virtual-text",

	-- Tests (`plugins.test`)
	"https://github.com/antoinemadec/FixCursorHold.nvim",
	"https://github.com/nvim-neotest/neotest",
	"https://github.com/nvim-neotest/neotest-python",
	"https://github.com/nvim-neotest/neotest-jest",
	"https://github.com/rouge8/neotest-rust",
	"https://github.com/marilari88/neotest-vitest",
})

require("vahti").setup({
	startup_delay = 5000,
	check_interval = 0,
})

vim.api.nvim_create_user_command("VahtiCheck", function()
	local started = require("vahti").check(true)
	if not started then
		vim.notify("A plugin update check is already in progress.", vim.log.levels.WARN, { title = "vahti.nvim" })
	end
end, { desc = "Check vim.pack plugins for updates", force = true })

vim.cmd("packadd nvim.undotree")
vim.cmd("packadd nvim.difftool")

-- Work around Neovim 0.12 bug: MenuPopup assert error in vim/ui.lua _get_urls
pcall(vim.api.nvim_clear_autocmds, { event = "MenuPopup", group = "nvim_defaults" })

-- Foundational plugin setup
-- These must be available before the broader UI module is loaded.
require("mini.icons").setup({
	file = {
		[".keep"] = { glyph = "󰊢", hl = "MiniIconsGrey" },
	},
})

local statuscolumn = require("mini.statuscolumn")
statuscolumn.setup({
	content = statuscolumn.gen_content.main({
		{ fold = "%C", lnum = "%l", sign = "%s" },
		{ format = "=lfs", sep = "" },
		{ ltype = "virt", lnum = "•" },
		{ ltype = "wrap", lnum = "↳" },
	}),
})

package.preload["nvim-web-devicons"] = function()
	require("mini.icons").mock_nvim_web_devicons()
	return package.loaded["nvim-web-devicons"]
end

require("mini.pairs").setup()
require("mini.surround").setup()
require("mini.ai").setup()

local helpers = {}

-- Buffer state helpers
-- These keep the restart-on-last-buffer logic readable in `config.autocmds`.
function helpers.is_real_file_buffer(buf, exclude_buf)
	return vim.api.nvim_buf_is_valid(buf)
		and vim.bo[buf].buflisted
		and buf ~= exclude_buf
		and vim.bo[buf].buftype == ""
		and vim.api.nvim_buf_get_name(buf) ~= ""
end

-- Return whether any listed, named file buffers remain after excluding one.
function helpers.has_real_file_buffers(exclude_buf)
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if helpers.is_real_file_buffer(buf, exclude_buf) then
			return true
		end
	end
	return false
end

-- Detect the empty placeholder buffer Neovim lands on after the final file closes.
function helpers.is_synthetic_empty_buffer(buf)
	return vim.api.nvim_buf_get_name(buf) == ""
		and vim.bo[buf].buflisted
		and vim.bo[buf].buftype == ""
		and vim.bo[buf].filetype == ""
end

-- Build the Ghostty window title from the active buffer directory or cwd.
function helpers.ghostty_title()
	local bufname = vim.api.nvim_buf_get_name(0)
	local dir = bufname ~= "" and vim.fn.fnamemodify(bufname, ":h:t") or vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
	return dir .. " - nvim"
end

package.loaded["config.helpers"] = helpers

require("config.options")
require("config.keymaps")
require("herdr-navigator").setup()
require("config.autocmds")
-- make sure to load plugins.ui first!
require("plugins.ui")
require("plugins.lsp")
require("plugins.dap")
require("plugins.test")
