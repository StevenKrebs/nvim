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
	"https://github.com/CoreyKaylor/diffbandit.nvim",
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

require("diffbandit").setup({ git = { default_mode = "unstaged" } })

require("vahti").setup({
	startup_delay = 5000,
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

require("config.options")
require("config.keymaps")
require("config.autocmds")
-- make sure to load plugins.ui first!
require("plugins.ui")
require("plugins.lsp")
require("plugins.dap")
require("plugins.test")
