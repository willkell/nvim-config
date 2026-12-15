return {
	{
		"mrjones2014/smart-splits.nvim",
		lazy = false,
		opts = {
			ignored_filetypes = { "nofile", "quickfix", "prompt" },
			ignored_buftypes = { "nofile" },
		},
	},
	{
		"kylechui/nvim-surround",
		version = "^3.0.0", -- Use for stability; omit to use `main` branch for the latest features
		event = "VeryLazy",
		config = function()
			require("nvim-surround").setup()
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons", "f-person/git-blame.nvim" },
		event = "VeryLazy",
		init = function()
			vim.g.lualine_laststatus = vim.o.laststatus
			if vim.fn.argc(-1) > 0 then
				-- set an empty statusline till lualine loads
				vim.o.statusline = " "
			else
				-- hide the statusline on the starter page
				vim.o.laststatus = 0
			end
		end,
		config = function()
			local git_blame = require("gitblame")
			vim.o.laststatus = vim.g.lualine_laststatus
			require("lualine").setup({
				options = {
					globalstatus = vim.o.laststatus == 3,
					disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" } },
				},
				sections = {
					lualine_c = {
						{
							"filename",
							file_status = true,
							path = 4,
						},
					},
					lualine_x = {
						{ git_blame.get_current_blame_text, cond = git_blame.is_blame_text_available },
						"filetype",
					},
					lualine_y = {
						"lsp_status",
					},
				},
				-- buffer list (replaces the unmaintained bufferline.nvim)
				tabline = {
					lualine_a = { { "buffers", symbols = { alternate_file = "" } } },
					lualine_z = { { "tabs", cond = function() return vim.fn.tabpagenr("$") > 1 end } },
				},
				extensions = { "lazy", "mason", "trouble" },
			})

			-- like bufferline's always_show_bufferline = false: only show with 2+ buffers (or 2+ tabs)
			local function update_tabline()
				local many = #vim.fn.getbufinfo({ buflisted = 1 }) > 1 or vim.fn.tabpagenr("$") > 1
				vim.o.showtabline = many and 2 or 0
			end
			vim.api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufWipeout", "BufEnter", "TabNew", "TabClosed" }, {
				group = vim.api.nvim_create_augroup("lualine_tabline", { clear = true }),
				callback = function()
					vim.schedule(update_tabline) -- deleted buffers are still listed until the event finishes
				end,
			})
			vim.api.nvim_create_autocmd("OptionSet", {
				group = "lualine_tabline",
				pattern = "buflisted",
				callback = function()
					vim.schedule(update_tabline)
				end,
			})
			update_tabline()
		end,
	},
	{
		"stevearc/conform.nvim",
		cmd = { "ConformInfo" },
		keys = {
			{
				-- Customize or remove this keymap to your liking
				"<leader>=",
				function()
					require("conform").format({ async = true })
				end,
				mode = "",
				desc = "Format buffer",
			},
		},
		init = function()
			vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
		end,
		config = function()
			require("conform").setup({
				formatters_by_ft = {
					lua = { "stylua" },
					-- Conform will run multiple formatters sequentially
					python = { "black" },
					javascript = { "prettier" },
					typescript = { "prettier" },
					typescriptreact = { "prettier" },
					html = { "prettier" },
					typst = { "typstyle" },
					json = { "prettier" },
					sql = { "sql-formatter" },
					nix = { "nixfmt" },
					rust = { "rustfmt"}
				},
			})
		end,
	},
	{
		"folke/flash.nvim",
		event = "VeryLazy",
		---@type Flash.Config
		opts = {
			labels = "ciaehtnsqyouldwzbkxfmpgvj",
			treesitter = {
				labels = "ciaehtnsqyouldwzbkxfmpgvj",
			},
		},
		-- stylua: ignore
		keys = {
			{ "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
			{ "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
			{ "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
			{ "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
			{ "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
		},
		specs = {
			{
				"folke/snacks.nvim",
				opts = {
					picker = {
						win = {
							input = {
								keys = {
									["<a-s>"] = { "flash", mode = { "n", "i" } },
									["s"] = { "flash" },
								},
							},
						},
						actions = {
							flash = function(picker)
								require("flash").jump({
									pattern = "^",
									label = { after = { 0, 0 } },
									search = {
										mode = "search",
										exclude = {
											function(win)
												return vim.bo[vim.api.nvim_win_get_buf(win)].filetype
													~= "snacks_picker_list"
											end,
										},
									},
									action = function(match)
										local idx = picker.list:row2idx(match.pos[1])
										picker.list:_move(idx, true, true)
									end,
								})
							end,
						},
					},
				},
			},
		},
	},
	{ "nvim-treesitter/nvim-treesitter-context", opts = {}, event = "VeryLazy" },
	{
		"nmac427/guess-indent.nvim",
		event = "VeryLazy",
		config = function()
			require("guess-indent").setup({})
		end,
	},
	{
		"MagicDuck/grug-far.nvim",
		cmd = { "GrugFar", "GrugFarWithin" },
		-- Note (lazy loading): grug-far.lua defers all it's requires so it's lazy by default
		-- additional lazy config to defer loading is not really needed...
		config = function()
			-- optional setup call to override plugin options
			-- alternatively you can set options with vim.g.grug_far = { ... }
			require("grug-far").setup({
				-- options, see Configuration section below
				-- there are no required options atm
			})
		end,
	},
	{
		"gbprod/yanky.nvim",
		dependencies = { "folke/snacks.nvim" },
		keys = {
			{ "p", "<Plug>(YankyPutAfter)", mode = { "n", "x" }, desc = "Put after" },
			{ "P", "<Plug>(YankyPutBefore)", mode = { "n", "x" }, desc = "Put before" },
			{ "gp", "<Plug>(YankyGPutAfter)", mode = { "n", "x" }, desc = "Put after and leave cursor after text" },
			{ "gP", "<Plug>(YankyGPutBefore)", mode = { "n", "x" }, desc = "Put before and leave cursor after text" },
			{ "<C-p>", "<Plug>(YankyPreviousEntry)", mode = "n", desc = "Previous yank" },
			{ "<C-n>", "<Plug>(YankyNextEntry)", mode = "n", desc = "Next yank" },
			---@diagnostic disable-next-line: undefined-field (source is registered by yanky at runtime)
			{ "<leader>sy", function() Snacks.picker.yanky() end, mode = { "n", "x" }, desc = "Yank History" },
		},
		opts = {
			system_clipboard = {
				sync_with_ring = false,
			},
		},
	},
}
