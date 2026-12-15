return {
	{ "nvim-tree/nvim-web-devicons", lazy = true },
	-- {
	-- 	"phha/zenburn.nvim",
	-- 	priority = 1000,
	-- 	config = function()
	-- 		require("zenburn").setup()
	-- 		vim.cmd([[colorscheme zenburn]])
	-- 	end,
	-- },
	-- {
	-- 	"folke/tokyonight.nvim",
	-- 	lazy = false,
	-- 	priority = 1000,
	-- 	opts = {},
	-- 	config = function()
	-- 		vim.cmd([[colorscheme tokyonight]])
	-- 	end,
	-- },
	{
		"catppuccin/nvim",
		name = "catppuccin",
		priority = 1000,
		config = function()
			require("catppuccin").setup({
				-- listed explicitly below; skips scanning installed plugins every startup
				auto_integrations = false,
				integrations = {
					blink_cmp = {
						enabled = true,
						style = "bordered",
					},
					mason = true,
					nvim_surround = true,
					rainbow_delimiters = true,
					snacks = {
						enabled = true,
					},
					flash = true,
					render_markdown = true,
					mini = {
						enabled = true,
					},
					lsp_trouble = true,
					grug_far = true,
					octo = true,
					treesitter_context = true,
				},
			})
			vim.cmd([[colorscheme catppuccin]])
		end,
	},
}
