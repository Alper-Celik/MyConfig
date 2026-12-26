{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.plasma = {
    enable = true;

    workspace = {
      clickItemTo = "select";
      # Semantic Carbonfox schemes are installed by Configs/Carbonfox.
      colorScheme = "Carbonfox";
      lookAndFeel = "org.kde.breezedark.desktop";
      theme = "breeze-dark";
      cursor = {
        theme = config.stylix.cursor.name;
        size = config.stylix.cursor.size;
      };
      iconTheme = config.stylix.icons.dark;
      wallpaper = config.stylix.image;
    };

    fonts = {
      general = {
        family = config.stylix.fonts.sansSerif.name;
        pointSize = config.stylix.fonts.sizes.applications;
      };
      fixedWidth = {
        family = config.stylix.fonts.monospace.name;
        pointSize = config.stylix.fonts.sizes.terminal;
      };
      menu = {
        family = config.stylix.fonts.sansSerif.name;
        pointSize = config.stylix.fonts.sizes.desktop;
      };
      toolbar = {
        family = config.stylix.fonts.sansSerif.name;
        pointSize = config.stylix.fonts.sizes.desktop;
      };
      windowTitle = {
        family = config.stylix.fonts.sansSerif.name;
        pointSize = config.stylix.fonts.sizes.desktop;
      };
    };

    # Keep KDE's gtkconfig daemon from overwriting the GTK theme/CSS.
    configFile."kded5rc"."Module-gtkconfig".autoload = false;
  };

  # Write the current colour scheme into kdeglobals after plasma-manager has
  # generated its config, so Qt/KDE apps outside a Plasma session (e.g. Niri)
  # get Carbonfox immediately instead of waiting for the Plasma startup script.
  home.activation.plasmaApplyCarbonfox =
    lib.hm.dag.entryAfter [ "configure-plasma" "linkGeneration" ]
      ''
        ${pkgs.kdePackages.plasma-workspace}/bin/plasma-apply-colorscheme Carbonfox >/dev/null 2>&1 || true
      '';
}
