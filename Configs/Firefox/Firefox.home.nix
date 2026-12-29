{ pkgs, config, ... }:
{

  # from https://github.com/redxtech/nixfiles/blob/6d7fd17375c5474436079c94c0ad3157531f2799/modules/home-manager/cli/gpg.nix#L101
  # archive https://web.archive.org/web/20240919103739/https://github.com/redxtech/nixfiles/blob/6d7fd17375c5474436079c94c0ad3157531f2799/modules/home-manager/cli/gpg.nix#L101
  # enable gpgme in firefox
  home.file.".mozilla/native-messaging-hosts/gpgmejson.json".source =
    let
      toJSON = pkgs.formats.json { };
    in
    toJSON.generate "gpgmejson.json" {
      name = "gpgmejson";
      description = "JavaScript binding for GnuPG";
      path = "${pkgs.gpgme.dev}/bin/gpgme-json";
      type = "stdio";
      allowed_extensions = [ "jid1-AQqSMBYb0a8ADg@jetpack" ];
    };

  # TODO: switch website tinting to coloreader (github:alexhulbert/coloreader,
  # Dark Reader fork with a palette-driven engine; themes Firefox UI too):
  #   1. flake input github:alexhulbert/coloreader -> import
  #      coloreader.homeModules.default, set services.coloreader.enable
  #      (+ .electron.enable for Spotify/Codex);
  #   2. matugen template ~/.cache/coloreader.json:
  #      {"v":1,"mode":"{{mode}}","bgDark":"{{colors.background.dark.hex}}",
  #       "fgDark":"{{colors.on_surface.dark.hex}}","bgLight":"{{colors.background.light.hex}}",
  #       "fgLight":"{{colors.on_surface.light.hex}}"};
  #   3. install its .xpi (self-distributed, GitHub Releases) once.
  # Replaces a hand-tinted Dark Reader (running both would double-process pages).

  programs.firefox = {
    enable = true;
    package = pkgs.firefox-bin;
    profiles."ev95osw2.default" = {
      isDefault = true;
      # This machine swaps hard: unload background tabs under memory pressure,
      # and use fewer content processes than the default 8 — each one costs a
      # baseline 100-200 MB before it holds a single tab.
      settings = {
        "browser.tabs.unloadOnLowMemory" = true;
        "dom.ipc.processCount" = 4;
      };
      # settings = {
      #   "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
      #   "browser.tabs.inTitlebar" = 0;
      # };
      # userChrome = ''
      #   /* hides the native tabs */
      #   #TabsToolbar {
      #     visibility: collapse;
      #   }
      # '';
    };
    nativeMessagingHosts = with pkgs; [
      gpgme
      kdePackages.plasma-browser-integration
    ];
    configPath = "${config.xdg.configHome}/mozilla/firefox";
  };
}
