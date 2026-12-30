{ pkgs, ... }:
pkgs.python3Packages.buildPythonPackage rec {
  pname = "tree-sitter-xonsh";
  version = "0.2.3";

  src = pkgs.fetchurl {
    url = "https://files.pythonhosted.org/packages/b0/a7/1a08999033c4a9e6d6070026938e09eba44493869c71d70d0a71dee32b09/tree_sitter_xonsh-0.2.3.tar.gz";
    hash = "sha256-MXn2QnYaxwnkrGQcKLhp5ptefvhV3Vd53PE18rcX7FE=";
  };

  format = "pyproject";
  build-system = with pkgs.python3Packages; [
    setuptools
    wheel
    tree-sitter
  ];

  # setup.py only builds the C extension; the build requirement pins the
  # old tree-sitter 0.21 while nixpkgs ships 0.25, which satisfies the
  # generated binding.
  postPatch = ''
    substituteInPlace pyproject.toml --replace-fail "tree-sitter~=0.21" "tree-sitter"
  '';

  meta = {
    description = "Xonsh grammar for tree-sitter";
    license = pkgs.lib.licenses.mit;
    homepage = "https://github.com/FoamScience/tree-sitter-xonsh";
  };
}
