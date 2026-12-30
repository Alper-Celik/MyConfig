{ pkgs, ... }:
{
  # xonsh is installed as an alternative shell only — the login shell stays
  # fish (users.users.alper.shell in Configs/Fish/Fish.os.nix). The rc lives
  # in XdgConfigFiles/xonsh/rc.xsh, auto-symlinked by XdgConfigFiles.nix.
  home.packages = [ pkgs.xonsh ];
}
