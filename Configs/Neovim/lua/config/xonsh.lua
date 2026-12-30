-- xonsh-lsp (xonsh-language-server) delegates Python analysis to Astral's ty.
-- Both xonsh-lsp and ty are installed by language-tools in Neovim.home.nix.
vim.filetype.add({
  extension = { xsh = "xonsh" },
  filename = { [".xonshrc"] = "xonsh", ["xonshrc"] = "xonsh" },
})

vim.lsp.config("xonsh_lsp", {
  cmd = { "xonsh-lsp" },
  filetypes = { "xonsh" },
  root_markers = { ".xonshrc", "xonshrc", ".git" },
  init_options = {
    pythonBackend = "ty",
  },
  settings = {
    environment = {
      python = vim.fn.exepath("python3"),
    },
  },
})

vim.lsp.enable("xonsh_lsp")
