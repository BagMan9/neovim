return {

	{
		"mini.ai",
		event = "VeryLazy",
		source = {
			type = "github",
			repo = "mini.ai",
			owner = "nvim-mini",
		},
		after = function(_, opts)
			opts = {
				n_lines = 500,
				custom_textobjects = {
					o = require("mini.ai").gen_spec.treesitter({ -- code block
						a = { "@block.outer", "@conditional.outer", "@loop.outer" },
						i = { "@block.inner", "@conditional.inner", "@loop.inner" },
					}),
					f = require("mini.ai").gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }), -- function
					c = require("mini.ai").gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }), -- class
					t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" }, -- tags
					d = { "%f[%d]%d+" }, -- digits
					e = { -- Word with case
						{
							"%u[%l%d]+%f[^%l%d]",
							"%f[%S][%l%d]+%f[^%l%d]",
							"%f[%P][%l%d]+%f[^%l%d]",
							"^[%l%d]+%f[^%l%d]",
						},
						"^().*()$",
					},
					g = Utils.ai_buffer, -- buffer
					u = require("mini.ai").gen_spec.function_call(), -- u for "Usage"
					U = require("mini.ai").gen_spec.function_call({ name_pattern = "[%w_]" }), -- without dot in function name
				},
			}
			require("mini.ai").setup(opts)
		end,
	},
	{
		"smart-splits.nvim",
		build = { useNixpkgs = "smart-splits-nvim" },
		dependencies = {
			{
				"backend-tmux",
				source = {
					type = "github",
					owner = "smart-splits-nvim",
					repo = "backend-tmux",
					branch = "master",
				},
			},
		},
		-- Not lazy: backend-tmux marks the pane @pane-is-vim when it loads.
		lazy = false,
		after = function()
			require("smart-splits").setup({
				mux = { backend = "smart-splits-backend-tmux" },
				move = {
					-- Reached only when neither nvim nor tmux has a pane that way.
					-- wm-focus is provided per host by the system config, which
					-- knows the window manager; where it is absent (ssh, no WM)
					-- the move stops.
					at_edge = function(ctx)
						if vim.fn.executable("wm-focus") == 1 then
							vim.system({ "wm-focus", ctx.direction })
						end
					end,
				},
			})
		end,
	},
	{
		"flash.nvim",
		source = {
			type = "github",
			owner = "folke",
			repo = "flash.nvim",
		},
		build = {
			nvimSkipModules = {
				"flash.docs",
			},
		},
		dependencies = {
			{
				"vim-repeat",
				source = {
					type = "github",
					repo = "vim-repeat",
					owner = "tpope",
				},
			},
		},
		lazy = false,
		event = "VeryLazy",
		opts = { modes = { char = { jump_labels = true } } },
		keys = {
			{
				"s",
				mode = { "n", "x", "o" },
				function()
					require("flash").jump()
				end,
				desc = "Flash",
			},
			{
				"S",
				mode = { "n", "o", "x" },
				function()
					require("flash").treesitter()
				end,
				desc = "Flash Treesitter",
			},
			{
				"r",
				mode = "o",
				function()
					require("flash").remote()
				end,
				desc = "Remote Flash",
			},
			{
				"R",
				mode = { "o", "x" },
				function()
					require("flash").treesitter_search()
				end,
				desc = "Treesitter Search",
			},
			{
				"<c-s>",
				mode = { "c" },
				function()
					require("flash").toggle()
				end,
				desc = "Toggle Flash Search",
			},
		},
		after = function(_, opts)
			require("flash").setup(opts)
		end,
	},
	{
		--NOTE: Not setting keys because I don't need it probably, do not forget
		"comment.nvim",
		source = {
			owner = "numtostr",
			repo = "comment.nvim",
			type = "github",
		},
		lazy = false,
		event = "VeryLazy",
		dependencies = {
			{ "nvim-ts-context-commentstring" },
		},
		after = function(_, opts)
			require("Comment").setup(opts)
		end,
	},
	{
		"nvim-surround",
		event = "LazyFile",
		source = {
			owner = "kylechui",
			repo = "nvim-surround",
			type = "github",
		},
		build = { useNixpkgs = "nvim-surround" },
		opts = {},
		keys = {
			{ "yz", "<Plug>(nvim-surround-normal)", mode = { "n" }, desc = "Add pair around motion" },
			{ "yzz", "<Plug>(nvim-surround-normal-cur)", mode = { "n" }, desc = "Add pair around current line" },
			{
				"yZ",
				"<Plug>(nvim-surround-normal-line)",
				mode = { "n" },
				desc = "Add pair around a motion, on new lines",
			},
			{
				"yZZ",
				"<Plug>(nvim-surround-normal-cur-line)",
				mode = { "n" },
				desc = "Add pair around the current line, on new lines",
			},
			{ "Z", "<Plug>(nvim-surround-visual)", mode = { "x" }, desc = "Add pair around a visual selection" },
			{
				"gZ",
				"<Plug>(nvim-surround-visual-line)",
				mode = { "x" },
				desc = "Add pair around a visual selection, on new lines",
			},
			{ "dz", "<Plug>(nvim-surround-delete)", mode = { "n" }, desc = "Delete a surrounding pair" },
			{ "cz", "<Plug>(nvim-surround-change)", mode = { "n" }, desc = "Change a surrounding pair" },
			{
				"cZ",
				"<Plug>(nvim-surround-normal-line)",
				mode = { "n" },
				desc = "Change a surrounding pair, putting replacements on new lines",
			},
		},
		after = function(_, opts)
			vim.g.nvim_surround_no_normal_mappings = true
			vim.g.nvim_surround_no_visual_mappings = true
			require("nvim-surround").setup(opts)
		end,
	},
	{
		"yanky.nvim",
		source = {
			type = "github",
			repo = "yanky.nvim",
			owner = "gbprod",
		},
		build = {
			useNixpkgs = "yanky-nvim",
		},
		event = "User LazyFile",
		opts = {
			highlight = { timer = 150 },
		},
		after = function(_, opts)
			require("yanky").setup(opts)
		end,
		keys = {
			{
				"<leader>p",
				function()
					vim.cmd([[YankyRingHistory]])
				end,
				mode = { "n", "x" },
				desc = "Open Yank History",
			},
			{ "y", "<Plug>(YankyYank)", mode = { "n", "x" }, desc = "Yank Text" },
			{ "p", "<Plug>(YankyPutAfter)", mode = { "n", "x" }, desc = "Put Text After Cursor" },
			{ "P", "<Plug>(YankyPutBefore)", mode = { "n", "x" }, desc = "Put Text Before Cursor" },
			{ "gp", "<Plug>(YankyGPutAfter)", mode = { "n", "x" }, desc = "Put Text After Selection" },
			{ "gP", "<Plug>(YankyGPutBefore)", mode = { "n", "x" }, desc = "Put Text Before Selection" },
			{ "[y", "<Plug>(YankyCycleForward)", desc = "Cycle Forward Through Yank History" },
			{ "]y", "<Plug>(YankyCycleBackward)", desc = "Cycle Backward Through Yank History" },
			{ "]p", "<Plug>(YankyPutIndentAfterLinewise)", desc = "Put Indented After Cursor (Linewise)" },
			{ "[p", "<Plug>(YankyPutIndentBeforeLinewise)", desc = "Put Indented Before Cursor (Linewise)" },
			{ "]P", "<Plug>(YankyPutIndentAfterLinewise)", desc = "Put Indented After Cursor (Linewise)" },
			{ "[P", "<Plug>(YankyPutIndentBeforeLinewise)", desc = "Put Indented Before Cursor (Linewise)" },
			{ ">p", "<Plug>(YankyPutIndentAfterShiftRight)", desc = "Put and Indent Right" },
			{ "<p", "<Plug>(YankyPutIndentAfterShiftLeft)", desc = "Put and Indent Left" },
			{ ">P", "<Plug>(YankyPutIndentBeforeShiftRight)", desc = "Put Before and Indent Right" },
			{ "<P", "<Plug>(YankyPutIndentBeforeShiftLeft)", desc = "Put Before and Indent Left" },
			{ "=p", "<Plug>(YankyPutAfterFilter)", desc = "Put After Applying a Filter" },
			{ "=P", "<Plug>(YankyPutBeforeFilter)", desc = "Put Before Applying a Filter" },
		},
	},
}
