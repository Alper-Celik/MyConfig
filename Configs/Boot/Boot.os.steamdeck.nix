{ ... }:
{
  boot.loader = {
    efi.canTouchEfiVariables = true;
    timeout = 5;
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
  };

  # The Deck's panel is natively portrait (800x1280) and the device is held in
  # landscape, so an unrotated framebuffer console reads sideways. Rotate fbcon
  # 90 degrees clockwise; unl0kr (fork in Overlays/buffybox.nix, which carries
  # upstream's rotation support) reads /sys/class/graphics/fbcon/rotate at
  # startup and rotates its UI to match, so both the TTY and the unlock prompt
  # come up upright.
  boot.kernelParams = [ "fbcon=rotate:1" ];
}
