{
  inputs,
  lib,
  config,
  pkgs,
  pkgs-u,
  pkgs-s,
  specialArgs,
  my-lib,
  ...
}:
let
  # jj owns ~/.config/jj (it writes a repo registry there); only the config
  # file is symlinked so the dir stays a real directory
  configs = builtins.removeAttrs (builtins.readDir ./.) [
    "XdgConfigFiles.nix"
    "jj"
  ];
  current-dir = "XdgConfigFiles";
  outOfStrore =
    x: config.lib.file.mkOutOfStoreSymlink (my-lib.maybeOutOfStore specialArgs current-dir x);
in
{
  xdg.configFile = (builtins.mapAttrs (file: _: { source = outOfStrore file; }) configs) // {
    "jj/config.toml".source = ./jj/config.toml;
  };
}
