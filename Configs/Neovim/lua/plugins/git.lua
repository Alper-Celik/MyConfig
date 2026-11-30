return {
  {
    "daliusd/ghlite.nvim",
    dependencies = { "lewis6991/async.nvim" },
    config = function()
      require("ghlite").setup({

        open_command = "xdg-open",
      })
    end,

    keys = {
      { "<leader>gps", ":GHLitePRList<cr>", silent = true, desc = "PR List" },
      -- { '<leader>us', ':GHLitePRSelect<cr>',        silent = true, desc = 'PR Select' },
      { "<leader>gpo", ":GHLitePRCheckout<cr>", silent = true, desc = "PR Checkout" },
      { "<leader>gpv", ":GHLitePRView<cr>", silent = true, desc = "PR View" },
      { "<leader>gpu", ":GHLitePRLoadComments<cr>", silent = true, desc = "PR Load Comments" },
      { "<leader>gpp", ":GHLitePRDiff<cr>", silent = true, desc = "PR Diff" },
      { "<leader>gpl", ":GHLitePRDiffview<cr>", silent = true, desc = "PR Diffview" },
      { "<leader>gpa", ":GHLitePRAddComment<cr>", silent = true, desc = "PR Add comment" },
      {
        "<leader>gpa",
        ":GHLitePRAddComment<cr>",
        mode = "x",
        silent = true,
        desc = "PR Add comment",
      },
      { "<leader>gpc", ":GHLitePRUpdateComment<cr>", silent = true, desc = "PR Update comment" },
      { "<leader>gpd", ":GHLitePRDeleteComment<cr>", silent = true, desc = "PR Delete comment" },
      { "<leader>gpr", ":GHLitePRResolveComment<cr>", silent = true, desc = "PR Resolve comment thread" },
      { "<leader>gpR", ":GHLitePRUnresolveComment<cr>", silent = true, desc = "PR Unresolve comment thread" },
      { "<leader>gpg", ":GHLitePROpenComment<cr>", silent = true, desc = "PR Open comment" },
    },
  },

  -- ai generated start
  {
    "NeogitOrg/neogit",
    cmd = "Neogit",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "sindrets/diffview.nvim",
    },
    keys = {
      -- take over LazyVim's lazygit bindings
      {
        "<leader>gg",
        function()
          require("neogit").open({ cwd = LazyVim.root.git() })
        end,
        desc = "Neogit (Root Dir)",
      },
      {
        "<leader>gG",
        function()
          require("neogit").open()
        end,
        desc = "Neogit (cwd)",
      },
      {
        "<leader>gl",
        function()
          require("neogit").open({ "log", cwd = LazyVim.root.git() })
        end,
        desc = "Neogit Log (Root Dir)",
      },
      {
        "<leader>gL",
        function()
          require("neogit").open({ "log" })
        end,
        desc = "Neogit Log (cwd)",
      },
      {
        "<leader>gc",
        function()
          require("neogit").open({ "commit", cwd = LazyVim.root.git() })
        end,
        desc = "Neogit Commit Popup (Root Dir)",
      },
      {
        "<leader>gZ",
        function()
          require("neogit").open({ "stash", cwd = LazyVim.root.git() })
        end,
        desc = "Neogit Stash Popup (Root Dir)",
      },
      {
        "<leader>gf",
        function()
          vim.api.nvim_cmd({ cmd = "DiffviewFileHistory", args = { vim.fn.expand("%:p") } }, {})
        end,
        desc = "File History (Diffview)",
      },
      {
        "<leader>gr",
        function()
          require("neogit").action("log", "reflog_head")()
        end,
        desc = "Neogit Reflog (HEAD)",
      },
    },
    opts = {},
  },
  -- ai generated end
}
