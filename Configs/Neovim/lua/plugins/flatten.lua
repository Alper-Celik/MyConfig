-- ai generated
-- flatten.nvim: files and `nvim -d` diffs spawned inside a terminal buffer
-- (jj describe via $EDITOR, `jj diff --tool nvimdiff`, git commit) open in the
-- running instance instead of a nested one. nvim's native `jjdescription`
-- filetype is added to `block_for` so jj waits for the message to be written;
-- gitcommit/gitrebase are flatten's defaults, restated here since setting
-- block_for replaces it.
return {
  "willothy/flatten.nvim",
  lazy = false,
  priority = 1001,
  opts = {
    block_for = {
      gitcommit = true,
      gitrebase = true,
      jjdescription = true,
    },
  },
  config = function(_, opts)
    require("flatten").setup(opts)
  end,
}
