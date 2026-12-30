{ pkgs, ... }:
let
  tree-sitter-xonsh = import ./tree-sitter-xonsh.nix { inherit pkgs; };
in
pkgs.python3Packages.buildPythonApplication rec {
  pname = "xonsh-lsp";
  version = "0.2.3";

  src = pkgs.fetchFromGitHub {
    owner = "FoamScience";
    repo = "xonsh-language-server";
    rev = "v${version}";
    hash = "sha256-57jVMDFwtbfcfk1VaLqHra2zkjHfbvLvh5led9fa1f4=";
  };

  format = "pyproject";
  build-system = with pkgs.python3Packages; [
    hatchling
  ];

  dependencies = with pkgs.python3Packages; [
    pygls
    lsprotocol
    tree-sitter
    cattrs
    tree-sitter-xonsh
  ];

  meta = {
    description = "Language Server Protocol implementation for xonsh";
    license = pkgs.lib.licenses.mit;
    homepage = "https://github.com/FoamScience/xonsh-language-server";
    mainProgram = "xonsh-lsp";
  };
}
