{
  inputs,
  pkgs,
  lib,
  config,
  my-lib,
  specialArgs,
  ...
}:
let
  current-dir = "Configs/Vicinae";
  outOfStrore =
    x: config.lib.file.mkOutOfStoreSymlink (my-lib.maybeOutOfStore specialArgs current-dir x);
in
{
  programs.vicinae = {
    #package = inputs.vicinae.packages.${pkgs.stdenv.hostPlatform.system}.default;
    enable = true;
    enableFirefoxIntegration = true;
    systemd = {
      enable = true;
    };
    settings = lib.mkForce { };
    extensions = with inputs.vicinae-extensions.packages.${pkgs.stdenv.hostPlatform.system}; [
      nix
      power-profile
      process-manager
      # bluetooth
      wifi-commander
      # systemd
      firefox
      niri
      player-pilot
      port-killer
      github
      flathub-search
      # dbus
      color-converter
      nerdfont-search
      wikipedia
      mullvad
      zoxide-recent-directories
      kaomojis
      niri-monitors
      dms-integration
      lorem-ipsum
      keepassxc
    ];
  };

  # Native messaging hosts for chromium: vicinae browser extension
  # (web store id kcmipingpfbohfjckomimmahknoddnke) + KeePassXC browser integration.
  # The nixpkgs vicinae package ships no etc/ manifests, so build the chromium
  # one here (nix/vicinae.nix upstream does the same in its postInstall).
  programs.chromium = {
    enable = true;
    package = null; # chromium itself comes from environment.systemPackages
    nativeMessagingHosts =
      [ pkgs.keepassxc ]
      ++ lib.optional (config.programs.vicinae.package != null) (
        pkgs.writeTextDir "etc/chromium/native-messaging-hosts/com.vicinae.vicinae.json" (
          builtins.toJSON {
            name = "com.vicinae.vicinae";
            description = "Vicinae Native Messaging Host";
            path = "${config.programs.vicinae.package}/libexec/vicinae/vicinae-browser-link";
            type = "stdio";
            allowed_origins = [ "chrome-extension://kcmipingpfbohfjckomimmahknoddnke/" ];
          }
        )
      );
  };

  xdg.configFile."vicinae".source = outOfStrore ".";

}
