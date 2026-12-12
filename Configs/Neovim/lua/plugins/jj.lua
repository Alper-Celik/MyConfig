-- ai generated
local function open_jjui(cwd)
	vim.cmd("tabnew")
	Snacks.terminal({ "jjui" }, { cwd = cwd, win = { position = "current" } })
end

-- jj.nvim: drive jj from neovim. jj commands at <leader>j, remote/git-flavored
-- ones at <leader>g (ghlite owns <leader>gp*, snacks lazygit/jjui owns gg/gG).
return {
	{
		"nicolasgb/jj.nvim",
		version = "*",
		dependencies = { "folke/snacks.nvim" },
		config = function()
			require("jj").setup({})

			local cmd = require("jj.cmd")
			local diff = require("jj.diff")
			local picker = require("jj.picker")
			local annotate = require("jj.annotate")

			-- jj commands
			vim.keymap.set("n", "<leader>jl", cmd.log, { desc = "JJ log" })
			vim.keymap.set("n", "<leader>js", cmd.status, { desc = "JJ status" })
			vim.keymap.set("n", "<leader>jd", cmd.describe, { desc = "JJ describe" })
			vim.keymap.set("n", "<leader>jc", "<cmd>J commit<cr>", { desc = "JJ commit (describe + new)" })
			vim.keymap.set("n", "<leader>jn", cmd.new, { desc = "JJ new" })
			vim.keymap.set("n", "<leader>je", cmd.edit, { desc = "JJ edit" })
			vim.keymap.set("n", "<leader>ju", cmd.undo, { desc = "JJ undo" })
			vim.keymap.set("n", "<leader>jU", cmd.redo, { desc = "JJ redo" })
			vim.keymap.set("n", "<leader>jr", cmd.rebase, { desc = "JJ rebase" })
			vim.keymap.set("n", "<leader>jS", cmd.squash, { desc = "JJ squash" })
			vim.keymap.set("n", "<leader>ja", cmd.abandon, { desc = "JJ abandon" })
			vim.keymap.set("n", "<leader>jf", cmd.fetch, { desc = "JJ fetch" })
			vim.keymap.set("n", "<leader>jp", cmd.push, { desc = "JJ push" })
			vim.keymap.set("n", "<leader>jbc", cmd.bookmark_create, { desc = "JJ bookmark create" })
			vim.keymap.set("n", "<leader>jbd", cmd.bookmark_delete, { desc = "JJ bookmark delete" })
			vim.keymap.set("n", "<leader>jbm", cmd.bookmark_move, { desc = "JJ bookmark move" })
			vim.keymap.set("n", "<leader>jD", function()
				diff.open_vdiff()
			end, { desc = "JJ diff buffer vs parent" })
			vim.keymap.set("n", "<leader>jh", function()
				picker.file_history()
			end, { desc = "JJ file history" })
			vim.keymap.set("n", "<leader>jx", function()
				picker.conflict()
			end, { desc = "JJ conflicts" })

			-- remote/git-flavored
			vim.keymap.set("n", "<leader>go", cmd.open_pr, { desc = "JJ open PR/MR" })
			vim.keymap.set("n", "<leader>gO", function()
				cmd.open_pr({ list_bookmarks = true })
			end, { desc = "JJ open PR/MR (pick bookmark)" })
			vim.keymap.set("n", "<leader>gy", "<cmd>J browse<cr>", { desc = "JJ browse file on remote" })
			vim.keymap.set("n", "<leader>ga", annotate.file, { desc = "JJ annotate (blame)" })
			vim.keymap.set("n", "<leader>gA", annotate.line, { desc = "JJ annotate line" })
		end,
	},
	{
		"folke/snacks.nvim",
		keys = {
			{
				"<leader>jj",
				function()
					open_jjui(vim.fs.root(0, ".jj") or LazyVim.root.git())
				end,
				desc = "jjui (Root Dir)",
			},
			{
				"<leader>jJ",
				function()
					open_jjui()
				end,
				desc = "jjui (cwd)",
			},
		},
	},
}
