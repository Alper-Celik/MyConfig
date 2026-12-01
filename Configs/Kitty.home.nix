{
  inputs,
  lib,
  config,
  pkgs,
  specialArgs,
  ...
}:
{
  programs.kitty = {
    enable = true;
    shellIntegration = {
      mode = "enabled";
      enableBashIntegration = true;
      enableZshIntegration = true;
      enableFishIntegration = true;
    };
    settings = {
      # Kitty and the zellij server run unrestricted; the limiting happens in
      # zellij-pane-shell (default_shell), which wraps each pane in a
      # systemd-run scope at CPUWeight 10 so a runaway pane cannot starve the
      # desktop or sibling panes. On pty close zellij detaches (default
      # on_force_close "detach") and the session server keeps running; the
      # session is reattached with `zellij attach` from a new terminal.
      shell = "zellij";
      # Background-only transparency (text stays opaque); niri's window rule
      # provides the blur behind it, matching zellij-terminal's opacity 0.9.
      # Byte-verified (2026-11-30, pty capture of zellij 0.46): zellij pane
      # bodies and nvim's cleared-Normal buffers emit DEFAULT background, so
      # background_opacity alone makes them translucent. Zellij chrome and
      # nvim statusline/floats paint explicit colors (#161616 etc.) and stay
      # opaque, which is the intended "content-only transparency" look.
      background_opacity = "0.9";
      # Sessions survive closing a kitty window, so never ask for
      # confirmation when closing.
      confirm_os_window_close = "0";
      # Tabs are zellij's job; hide kitty's tab bar.
      tab_bar_edge = "none";
      shell_integration = "enabled";
      allow_remote_control = true;

      # repaint_delay = 3; # 333,33333333333333 fps
      input_delay = 1;
    };
    font = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = lib.mkForce "JetBrainsMono Nerd Font Mono";
      size = lib.mkForce 9;
    };

    extraConfig = ''
      # DMS matugen theme (matugenTemplateKitty is on by default in DMS):
      # the shell regenerates ~/.config/kitty/dank-theme.conf on every wallpaper
      # or theme change; kitty live-reloads includes. Only colors/cursor are set
      # there, so background_opacity above is untouched.
      include dank-theme.conf



      # Font size. On the Turkish-Q layout '+' is Shift+4 and '=' is Shift+0, so bind the
      # shifted symbols (kitty matches them via its shifted-key fallback) and the unshifted
      # '-' as well. ctrl+shift+equal would need a layout where '=' is unshifted.
      map ctrl+plus change_font_size current +2.0
      map ctrl+shift+plus change_font_size current +2.0
      map ctrl+shift+4 change_font_size current +2.0
      map ctrl+shift+kp_add change_font_size current +2.0

      map ctrl+minus change_font_size current -2.0
      map ctrl+shift+minus change_font_size current -2.0
      map ctrl+shift+kp_subtract change_font_size current -2.0

      map ctrl+shift+backspace change_font_size current 0.0

    '';

  };
}
