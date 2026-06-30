return {
	{
		"huyvohcmc/atlas.vim",
		lazy = false,
		priority = 1000,
		config = function()
			vim.cmd([[colorscheme atlas]])
		end,
	},
	{
		"ellisonleao/gruvbox.nvim",
		priority = 1000,
		config = true,
	},
}
