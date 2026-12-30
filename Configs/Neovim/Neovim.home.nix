{
  config,
  pkgs,
  pkgs-unstable,
  pkgs-stable,
  neovim-nightly,
  my-lib,
  my-pkgs,
  specialArgs,
  ...
}:
let
  current-dir = "Configs/Neovim";
  outOfStrore =
    x: config.lib.file.mkOutOfStoreSymlink (my-lib.maybeOutOfStore specialArgs current-dir x);

  language-tools = with pkgs; [
    # tools for configration loading
    git
    gnutar
    gzip
    gcc
    cmake
    gnumake
    tree-sitter
    nodejs
    pnpm
    fzf
    ripgrep
    fd
    curl
    cargo
    rust-analyzer
    rustfmt

    golangci-lint
    gopls
    go

    lsof

    clang-tools
    nixfmt
    codespell
    deadnix
    pkgs-unstable.roslyn-ls
    netcoredbg
    nixd
    nil
    buildifier
    starpls
    kdePackages.qtdeclarative
    # cmake-language-server
    beancount
    beanquery
    beanprice
    fava

    python3 # interpreter reported to xonsh-lsp's ty backend
    ty # Python type checker behind xonsh-lsp's Python support
    my-pkgs.xonsh-lsp

    lazygit
    delta # git-delta diff pager

    # pdftoppm/pdfinfo/pdftotext for pdfreader.nvim.
    pkgs."poppler-utils"
  ];
in
{
  home.sessionVariables = {
    # Existing session variables
  };

  home.packages = language-tools ++ [
    neovim-nightly
    pkgs.neovide
  ];

  xdg.configFile.nvim.source = outOfStrore ".";
  #xdg.configFile.nvim.source = ./.;

}
