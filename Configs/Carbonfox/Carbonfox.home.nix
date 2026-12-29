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

  inherit (cf) dark light;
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
  };
}
