return {
	{
		"nvim-tree/nvim-web-devicons",
		opts = {
			override_by_extension = {
				blood = { icon = "", color = "#dc1f3a", cterm_color = "160", name = "Blood" },
			},
		},
	},
	{
		url = "https://codeberg.org/andyg/leap.nvim",
		enabled = false,
		disabled = true,

		config = function()
			require("leap").add_default_mappings()
		end,
	},
	{
		"mbbill/undotree",
		keys = {
			{ "<Leader>u", "<cmd>UndotreeToggle<CR>", desc = "[u]ndotree toggle" },
		},
	},
	{
		"NvChad/nvim-colorizer.lua",
		opts = {
			user_default_options = {
				RRGGBBAA = true,
				names = false,
			},
		},
		event = "BufReadPost",
	},
	{
		"rmagatti/alternate-toggler",
		keys = {
			{
				"<leader>tt",
				"<cmd> lua require('alternate-toggler').toggleAlternate()<cr>",
				desc = "toggle boolean",
			},
		},
		opts = {
			alternates = {
				["☑️"] = "❌",
				["yes"] = "no",
			},
		},
	},
	{
		"windwp/nvim-autopairs",
		config = function()
			require("nvim-autopairs").setup({})
		end,
	},
}
