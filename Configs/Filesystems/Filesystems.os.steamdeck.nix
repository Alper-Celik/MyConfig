{ ... }:
{
  boot.initrd = {
    luks.devices."cryptroot" = {
      device = "/dev/disk/by-label/deck-luks";
      allowDiscards = true;
      # YubiKey first, fall back to the unl0kr passphrase prompt.
      crypttabExtraOpts = [
        "fido2-device=auto"
        "token-timeout=20"
      ];
    };

    unl0kr = {
      enable = true;
      settings = {
        general = {
          animations = true;
          backend = "drm";
        };
        keyboard.layout = "numpad";
        textarea.obscured = true;
      };
    };

    # unl0kr-agent checks for /dev/dri/card* as soon as systemd asks for a
    # passphrase, but amdgpu only creates that node ~0.5s into the boot. The
    # upstream unit has no Restart=, so the default start burst (5 starts in
    # 10s) is already exhausted after ~100ms, the start limit kills the agent
    # and its path watcher, and the unlock prompt falls back to the text
    # console. Retry once a second until the DRM node exists instead.
    systemd.services."unl0kr-agent" = {
      unitConfig.StartLimitIntervalSec = 0;
      serviceConfig = {
        Restart = "on-failure";
        RestartSec = 1;
      };
    };

    # systemd's default console agent (systemd-ask-password-console) answers
    # the same ask-password request and prompts on /dev/tty1 via fbcon,
    # drawing over unl0kr's DRM output on the shared display. unl0kr-agent
    # already answers every request, so suppress the console agent in initrd.
    systemd.suppressedUnits = [
      "systemd-ask-password-console.path"
      "systemd-ask-password-console.service"
    ];
  };

  fileSystems."/" = {
    device = "/dev/mapper/cryptroot";
    fsType = "btrfs";
    options = [
      "subvol=@root"
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/.btrfs-root" = {
    device = "/dev/mapper/cryptroot";
    fsType = "btrfs";
    options = [
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/home" = {
    device = "/dev/mapper/cryptroot";
    fsType = "btrfs";
    options = [
      "subvol=@home"
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/nix" = {
    device = "/dev/mapper/cryptroot";
    fsType = "btrfs";
    options = [
      "subvol=@nix"
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/.swap-files" = {
    device = "/dev/mapper/cryptroot";
    fsType = "btrfs";
    options = [
      "subvol=@swap-files"
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/persistent" = {
    device = "/dev/mapper/cryptroot";
    fsType = "btrfs";
    neededForBoot = true;
    options = [
      "subvol=@persistent"
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/DECKBOOT";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };
}
