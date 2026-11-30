{ pkgs, pkgs-unstable, ... }:
{
  security.polkit.enable = true;
  # The auth_admin_keep window is hardcoded (5 min) in polkitd's authority
  # property default; shorten it to 1 min. Authority-wide: affects every
  # *_keep action on the system.
  security.polkit.package = pkgs.polkit.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/polkitbackend/polkitbackendinteractiveauthority.c \
        --replace-fail "5 * 60, /* default to 5 minutes */" "60, /* default to 1 minute */"
    '';
  });
  services.graphical-desktop.enable = true;

  environment.systemPackages = with pkgs; [
    pkgs-unstable.niri
    xwayland-satellite

    playerctl
    brightnessctl
  ];

  services.displayManager.defaultSession = "niri";
  services.displayManager.sessionPackages = [
    pkgs-unstable.niri
  ];

  environment.etc."xdg/menus/applications.menu".source =
    "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

  xdg.portal = {
    enable = true;

    config.niri = {
      default = [
        "gnome"
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = "kde";
      "org.freedesktop.impl.portal.Access" = "gtk";
      "org.freedesktop.impl.portal.Notification" = "gtk";
      "org.freedesktop.impl.portal.Screenshot" = "wlr";
    };

    # Recommended by upstream, required for screencast support
    # https://github.com/YaLTeR/niri/wiki/Important-Software#portals
    extraPortals = [
      pkgs.kdePackages.xdg-desktop-portal-kde
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-wlr
    ];
  };

  systemd.tmpfiles.rules = [
    "L+ /etc/nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json - - - - ${pkgs.writeText "nvidia-niri-fix.xml" ''
      {
          "rules": [
              {
                  "pattern": {
                      "feature": "procname",
                      "matches": "niri"
                  },
                  "profile": "Limit Free Buffer Pool On Wayland Compositors"
              }
          ],
          "profiles": [
              {
                  "name": "Limit Free Buffer Pool On Wayland Compositors",
                  "settings": [
                      {
                          "key": "GLVidHeapReuseRatio",
                          "value": 0
                      }
                  ]
              }
          ]
      }
    ''}"
  ];
}
