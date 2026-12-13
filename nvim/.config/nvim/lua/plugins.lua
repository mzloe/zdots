-- Pure Minimal plugin stack managed by Neovim's built-in vim.pack
if vim.pack then
	vim.pack.add({
		"https://github.com/nvim-tree/nvim-web-devicons",
		"https://github.com/echasnovski/mini.statusline",
		"https://github.com/stevearc/oil.nvim",
		"https://github.com/ibhagwan/fzf-lua",
		"https://github.com/lewis6991/gitsigns.nvim",
		"https://github.com/nvim-treesitter/nvim-treesitter",
		"https://github.com/folke/which-key.nvim",
	}, { confirm = false })
end

local map = vim.keymap.set

-- Icons
local ok_icons, devicons = pcall(require, "nvim-web-devicons")
if ok_icons then
	devicons.setup({ default = true })
end

-- Flat minimal statusline (auto-adapts to every ze colorscheme)
local ok_sl, statusline = pcall(require, "mini.statusline")
if ok_sl then
	statusline.setup({ use_icons = true })
end

-- Buffer-style file browser (edit directories like normal text)
local ok_oil, oil = pcall(require, "oil")
if ok_oil then
	oil.setup({
		view_options = { show_hidden = true },
	})
	map("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory (Oil)" })
	map("n", "<leader>e", "<cmd>Oil<cr>", { desc = "File browser (Oil)" })
end

-- fzf-lua: bottom ivy drawer matching the Zsh fzf drawer
local ok_fzf, fzf = pcall(require, "fzf-lua")
if ok_fzf then
	fzf.setup({
		"ivy",
		winopts = {
			height = 0.42,
			border = "top",
			preview = {
				layout = "horizontal",
				horizontal = "right:55%",
				border = "border-left",
			},
		},
		fzf_opts = {
			["--layout"] = "reverse",
			["--info"] = "inline-right",
			["--prompt"] = "❯ ",
			["--pointer"] = "▸",
			["--marker"] = "✓",
		},
	})
	map("n", "<leader>ff", fzf.files, { desc = "Find files" })
	map("n", "<leader>fg", fzf.live_grep, { desc = "Live grep" })
	map("n", "<leader>fb", fzf.buffers, { desc = "Open buffers" })
	map("n", "<leader>fr", fzf.oldfiles, { desc = "Recent files" })
	map("n", "<leader>fh", fzf.help_tags, { desc = "Help tags" })
	map("n", "<leader>fk", fzf.keymaps, { desc = "Keymaps" })
	map("n", "<leader>/", fzf.blines, { desc = "Search current buffer" })
end

-- Git signs in the gutter + quick hunk actions
local ok_gs, gitsigns = pcall(require, "gitsigns")
if ok_gs then
	gitsigns.setup({
		signs = {
			add = { text = "│" },
			change = { text = "│" },
			delete = { text = "_" },
			topdelete = { text = "‾" },
			changedelete = { text = "~" },
		},
		on_attach = function(bufnr)
			local bmap = function(mode, lhs, rhs, desc)
				map(mode, lhs, rhs, { buffer = bufnr, desc = desc })
			end
			bmap("n", "]c", function() gitsigns.nav_hunk("next") end, "Next git hunk")
			bmap("n", "[c", function() gitsigns.nav_hunk("prev") end, "Previous git hunk")
			bmap("n", "<leader>gp", gitsigns.preview_hunk, "Preview git hunk")
			bmap("n", "<leader>gr", gitsigns.reset_hunk, "Reset git hunk")
			bmap("n", "<leader>gb", gitsigns.blame_line, "Blame line")
		end,
	})
end

-- Native Treesitter syntax highlighting when a parser is installed
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		pcall(vim.treesitter.start, args.buf)
	end,
})

-- Keybind cheat-sheet popup on Space pause
local ok_wk, wk = pcall(require, "which-key")
if ok_wk then
	wk.setup({
		preset = "helix",
		delay = 300,
	})
	wk.add({
		{ "<leader>f", group = "find" },
		{ "<leader>g", group = "git" },
		{ "<leader>b", group = "buffers" },
	})
end
