return {
	{
		"LazyVim/LazyVim",
		opts = function()
			-- Set cursor colors via highlight groups
			vim.api.nvim_set_hl(0, "Cursor", { fg = "#000000", bg = "#00ff00" }) -- green cursor
			vim.api.nvim_set_hl(0, "iCursor", { fg = "#000000", bg = "#ffff00" }) -- red for insert mode

			-- Tell Neovim to use these highlights
			vim.opt.guicursor = "n-v-c:block-Cursor,i-ci-ve:ver25-iCursor,r-cr:hor20,o:hor50"
		end,
	},
}
