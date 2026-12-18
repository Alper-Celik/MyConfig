-- ai generated
local function open_jjui(cwd)
  vim.cmd("tabnew")
  Snacks.terminal({ "jjui" }, { cwd = cwd, win = { position = "current" } })
end

return {
  {
    "nicolasgb/jj.nvim",
    version = "*",
    config = function()
      require("jj").setup({})
    end,
    keys = {
      { "<leader>js", "<cmd>J status<cr>", desc = "jj Status" },
      { "<leader>jS", "<cmd>J split<cr>", desc = "jj Split" },
      { "<leader>jl", "<cmd>J log<cr>", desc = "jj Log" },
      { "<leader>jd", "<cmd>Jdiff<cr>", desc = "jj Diff (File)" },
      { "<leader>jD", "<cmd>J diff<cr>", desc = "jj Diff (Change)" },
      { "<leader>jb", "<cmd>J annotate_line<cr>", desc = "jj Blame Line" },
      { "<leader>ja", "<cmd>J annotate<cr>", desc = "jj Annotate File" },
      { "<leader>jB", "<cmd>Jbrowse<cr>", mode = { "n", "x" }, desc = "jj Browse (open)" },
      { "<leader>jc", "<cmd>J commit<cr>", desc = "jj Commit" },
      { "<leader>jn", "<cmd>J new<cr>", desc = "jj New" },
      { "<leader>ju", "<cmd>J undo<cr>", desc = "jj Undo" },
      { "<leader>jr", "<cmd>J redo<cr>", desc = "jj Redo" },
    },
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
