{
  config,
  lib,
  pkgs,
  ...
}:
let
  cf = import ./lib.nix { inherit lib pkgs; };
  jsonFormat = pkgs.formats.json { };
  tomlFormat = pkgs.formats.toml { };
  gtkTheme = {
    package = pkgs.adw-gtk3;
    name = "adw-gtk3-dark";
  };

  # Pywalfox consumes ~/.cache/wal/colors.json. Keep the same role mapping as
  # DMS's built-in pywalfox template, but render it from the semantic Carbonfox
  # palette instead of matugen.
  inherit (cf) dark light;
  pywalfoxColors = {
    wallpaper = "";
    alpha = "100";
    colors = {
      color0 = dark.background;
      color1 = light.surfaceContainerHighest;
      color2 = light.surfaceContainerLowest;
      color3 = light.primary;
      color4 = dark.tertiaryFixed;
      color5 = light.secondary;
      color6 = dark.onTertiaryFixed;
      color7 = light.surfaceDim;
      color8 = light.secondaryText;
      color9 = dark.errorContainer;
      color10 = dark.primary;
      color11 = dark.onErrorContainer;
      color12 = dark.onPrimaryFixedVariant;
      color13 = dark.secondary;
      color14 = dark.inversePrimary;
      color15 = dark.surfaceText;
    };
  };
in
{
  # GTK: Carbonfox semantic named colours over adw-gtk3 (not Stylix base16).
  gtk = {
    enable = true;
    colorScheme = "dark";
    font = {
      package = config.stylix.fonts.sansSerif.package;
      name = config.stylix.fonts.sansSerif.name;
      size = config.stylix.fonts.sizes.applications;
    };
    gtk3.theme = gtkTheme;
    gtk4.theme = gtkTheme;
    gtk3.extraCss = cf.gtkCss dark;
    gtk4.extraCss = cf.gtkCss dark;
  };
  home.pointerCursor.gtk.enable = true;

  # KDE/Plasma colour schemes. The HM activation in Desktop.home.nix applies
  # Carbonfox to kdeglobals so Qt/KDE apps outside a Plasma session (e.g. Niri)
  # also see it immediately.
  xdg.dataFile = {
    "color-schemes/Carbonfox.colors".text = cf.kdeScheme "Carbonfox" "Carbonfox" dark;
    "color-schemes/CarbonfoxLight.colors".text = cf.kdeScheme "CarbonfoxLight" "Carbonfox Light" light;

    # Vicinae themes; Configs/Vicinae/settings.json selects these names.
    "vicinae/themes/carbonfox-dark.toml".source = tomlFormat.generate "vicinae-carbonfox-dark.toml" (
      cf.vicinaeTheme "Carbonfox Dark" "dark" dark
    );
    "vicinae/themes/carbonfox-light.toml".source = tomlFormat.generate "vicinae-carbonfox-light.toml" (
      cf.vicinaeTheme "Carbonfox Light" "light" light
    );
  };

  # omp themes; Configs/Omp/config.yml selects these names.
  home.file = {
    ".omp/agent/themes/carbonfox-dark.json".source = jsonFormat.generate "omp-carbonfox-dark.json" (
      cf.ompTheme "carbonfox-dark" dark
    );
    ".omp/agent/themes/carbonfox-light.json".source = jsonFormat.generate "omp-carbonfox-light.json" (
      cf.ompTheme "carbonfox-light" light
    );

    # Obsidian: keep the old snippet filenames so existing vault
    # appearance.json enabledCssSnippets stay valid, but generate semantic
    # Carbonfox CSS (both dark and light) instead of DMS matugen output.
    "Projects/MyNotes/.obsidian/snippets/dms-matugen.css".text = cf.obsidianCss;
    "Notes/.obsidian/snippets/dms-matugen.css".text = cf.obsidianCss;

    ".cache/wal/colors.json".source = jsonFormat.generate "wal-colors.json" pywalfoxColors;
  };

  # Push the static palette to a running Pywalfox extension on activation when
  # available; failure (no Firefox/extension) is harmless.
  home.activation.pywalfoxUpdate = lib.hm.dag.entryAfter [ "writeBoundary" "linkGeneration" ] ''
    if [ -x "${pkgs.pywalfox-native}/bin/pywalfox" ]; then
      ${pkgs.coreutils}/bin/timeout 2 "${pkgs.pywalfox-native}/bin/pywalfox" dark >/dev/null 2>&1 || true
      ${pkgs.coreutils}/bin/timeout 2 "${pkgs.pywalfox-native}/bin/pywalfox" update >/dev/null 2>&1 || true
    fi
  '';
}
