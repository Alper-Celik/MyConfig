{ pkgs, ... }:
{
  # systemd creates /etc/machine-id very early in boot, so Impermanence's
  # regular `files` mechanism races it and fails activation ("A file already
  # exists at /etc/machine-id!"). Bind-mount the persistent copy in the initrd
  # before the new root is activated instead; the file then exists at boot and
  # survives the root rollback. The normal persist-files entries stay for all
  # other paths.
  boot.initrd.systemd.services.persist-machine-id = {
    description = "Bind mount persistent /etc/machine-id into the new root";
    wantedBy = [ "initrd.target" ];
    after = [
      "sysroot.mount"
      "sysroot-persistent.mount"
    ];
    before = [ "initrd-nixos-activation.service" ];
    unitConfig.DefaultDependencies = false;
    unitConfig.RequiresMountsFor = [ "/sysroot/persistent" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      set -eu
      ${pkgs.coreutils}/bin/mkdir -p /sysroot/etc /sysroot/persistent/etc
      if [ ! -s /sysroot/persistent/etc/machine-id ]; then
        printf 'uninitialized\n' > /sysroot/persistent/etc/machine-id
      fi
      if ! ${pkgs.util-linux}/bin/mountpoint -q /sysroot/etc/machine-id; then
        ${pkgs.coreutils}/bin/touch /sysroot/etc/machine-id
        ${pkgs.util-linux}/bin/mount --bind /sysroot/persistent/etc/machine-id /sysroot/etc/machine-id
      fi
    '';
  };

  environment.persistence."/persistent" = {
    hideMounts = true;
    directories = [
      "/opt/"
      "/var/log"
      "/var/lib/bluetooth"
      "/var/lib/nixos"
      "/var/lib/AccountsService"
      {
        directory = "/var/lib/colord";
        user = "colord";
        group = "colord";
        mode = "u=rwx,g=rx,o=";
      }
      "/var/lib/systemd/coredump"
      "/var/lib/systemd/backlight"

      "/etc/NetworkManager/system-connections"
    ];

    files = [
      "/usr/path"
    ];
  };
}
