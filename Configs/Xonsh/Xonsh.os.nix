{ pkgs, ... }:
{
  # Register xonsh in /etc/shells so it can be picked with chsh, without
  # changing the default user shell (still fish: Configs/Fish/Fish.os.nix).
  environment.shells = [ pkgs.xonsh ];
}
