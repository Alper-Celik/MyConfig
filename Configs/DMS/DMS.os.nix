{ inputs, pkgs, ... }: {
  imports = [
    inputs.dms-plugin-registry.nixosModules.default
    inputs.dankcalendar.nixosModules.default
  ];
  programs.dank-calendar = {
    enable = true;
    systemd.enable = true;
  };
  environment.systemPackages = with pkgs; [
    inotify-tools
    qrencode
    zbar
    tesseract
    img2pdf
    adw-gtk3 # DMS GTK theming patches a copy of this with matugen colors

    pulseaudio # for pactl for bluetooth codec changing in dms
    # plasma-apply-colorscheme: DMS flips DankMatugen/DankMatugenDark through it
    kdePackages.plasma-workspace
  ];

  # Qt apps use the KDE platform theme with Breeze, whose colors come from DMS's
  # kcolorscheme matugen template (~/.local/share/color-schemes/DankMatugen*.colors).
  # Bootstrap once after rebuild: `plasma-apply-colorscheme DankMatugenDark`;
  # DMS then follows mode switches on its own.
  qt = {
    enable = true;
    platformTheme = "kde";
    style = "breeze";
  };

  programs.dms-shell = {
    enable = true;
    package = inputs.dms.packages.${pkgs.stdenv.hostPlatform.system}.default;
    systemd.enable = true;
    systemd.restartIfChanged = true;
    plugins = {
      wallpaperBing.enable = true;
      dankKDEConnect.enable = true;
      wallpaperCarousel.enable = true;
      #      qrGenerator.enable = true;
      dankscale.enable = true;
      kaomojiPicker.enable = true;
      emojiLauncher.enable = true;
      dankCalendarAgenda.enable = true;
    };
  };

  # The shell is the most latency-sensitive thing on the desktop after the
  # compositor: 10x the default user-service weight, so a build in a terminal
  # (those scopes run at CPUWeight 20) or any busy app cannot make the bar,
  # launcher or OSD stutter.
  systemd.user.services.dms.serviceConfig.CPUWeight = 1000;
}
