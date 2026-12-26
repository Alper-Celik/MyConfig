{ config, ... }:
{
  imports = [ ./Stylix-generic.nix ];
  stylix.targets.neovim.enable = false;
  stylix.targets.vscode.enable = false;
  stylix.targets.kitty.enable = false;
  stylix.targets.noctalia.enable = false;
  # KDE colours are generated from the semantic Carbonfox palette in
  # Configs/Carbonfox and Configs/Desktop; Stylix's base16 KDE scheme loses
  # context and contrast in several KDE roles.
  stylix.targets.kde.enable = false;
  # HACK: load session variables from home manager
  xdg.configFile."plasma-workspace/env/hm-session-vars.sh".text = ''
    . "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"
  '';
}
