{
  inputs,
  lib,
  config,
  pkgs,
  pkgs-stable,
  my-pkgs,
  my-lib,
  specialArgs,
  ...
}:
let
  ompSystem = pkgs.stdenv.hostPlatform.system;

  # Upstream `omp` is a thin Bun build over a separate `omp-native` Rust build
  # and its cargo dependency build, all produced by crane. A derivation's
  # `requiredSystemFeatures` does not propagate into its inputs, so marking
  # only the outer package left `omp-native` building on the local deck.
  # Reconstruct crane from the same pinned toolchain; unwrapped it yields the
  # exact upstream derivations, then mark the two heavy builds.
  ompCraneLib =
    let
      ompPkgs = inputs.omp.inputs.nixpkgs.legacyPackages.${ompSystem};
      craneLib = (inputs.omp.inputs.crane.mkLib ompPkgs).overrideToolchain (
        (inputs.omp.inputs.rust-overlay.lib.mkRustBin { } ompPkgs).fromRustupToolchainFile
          "${inputs.omp}/rust-toolchain.toml"
      );
    in
    craneLib
    // {
      buildPackage = args: my-lib.markBigParallel (craneLib.buildPackage args);
      buildDepsOnly = args: my-lib.markBigParallel (craneLib.buildDepsOnly args);
    };

  ompUpstream = my-lib.markBigParallel (
    inputs.omp.packages.${ompSystem}.omp.override { craneLib = ompCraneLib; }
  );

  # Chromium for omp's builtin browser only -- pkgs.chromium itself is left
  # alone, because it is only ever broken when it is spawned from an
  # environment that exports a mismatched toolchain dir (a project devshell):
  # chromium's launcher keeps the inherited LD_LIBRARY_PATH and only appends to
  # it, so that entry shadows the binary's DT_RUNPATH and it dies before
  # main() with `libgcc_s.so.1: version GCC_16.0 not found`. Start this copy
  # from an empty LD_LIBRARY_PATH instead; chromium's own wrapper re-adds
  # libva/pipewire/wayland/gtk/krb5, everything else comes from the closure.
  browser = pkgs.symlinkJoin {
    pname = "chromium-for-omp";
    version = lib.getVersion pkgs.chromium;
    paths = [
      pkgs.chromium
      pkgs.chromium.sandbox
    ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    meta = pkgs.chromium.meta;
    postBuild = ''
      rm -f "$out/bin/chromium" "$out/bin/chromium-browser"
      makeWrapper ${pkgs.chromium}/bin/chromium "$out/bin/chromium" --unset LD_LIBRARY_PATH
      ln -s chromium "$out/bin/chromium-browser"
    '';
  };

  # zellij 0.46's `zellij terminal` GUI dlopens wayland/xkbcommon/fontconfig/GL
  # at runtime; the nixpkgs package ships no rpath for any of them, so it dies
  # with "The wayland library could not be loaded". Same wrapper pattern as
  # browser/omp above. The env leaks into zellij panes; benign, all libs are
  # from the same nixpkgs set.
  zellij-wrapped = pkgs.symlinkJoin {
    pname = "zellij-wrapped";
    version = lib.getVersion pkgs.zellij;
    paths = [ pkgs.zellij ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    meta = pkgs.zellij.meta;
    postBuild = ''
      for bin in zellij zellij-terminal; do
        wrapProgram "$out/bin/$bin" --prefix LD_LIBRARY_PATH ':' \
          ${lib.makeLibraryPath (
            with pkgs;
            [
              wayland
              fontconfig.lib
              libxkbcommon
              libGL
              mesa
            ]
          )}
      done
    '';
  };

  # zellij spawns every pane through default_shell; wrapping it in a
  # systemd-run scope gives each pane its own low-weight cgroup
  # (CPUWeight=10 vs the default 100), so one runaway pane cannot starve
  # the desktop, the zellij server, or sibling panes. Kitty and the
  # zellij server itself run unrestricted.
  zellij-pane-shell = pkgs.writeShellScriptBin "zellij-pane-shell" ''
    exec ${pkgs.systemd}/bin/systemd-run --user --scope -q --collect \
      -p CPUWeight=10 -p IOWeight=10 ${pkgs.fish}/bin/fish "$@"
  '';

  # omp's managed Chromium can not install itself on aarch64 (Chrome for
  # Testing publishes no linux/arm64 builds) and would download ~150 MB
  # elsewhere, so point puppeteer at the copy above.
  omp = pkgs.symlinkJoin {
    pname = "omp";
    version = lib.getVersion ompUpstream;
    paths = [ ompUpstream ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    meta = ompUpstream.meta;
    postBuild = ''
      rm -f "$out/bin/omp"
      makeWrapper ${ompUpstream}/bin/omp "$out/bin/omp" \
        --set PUPPETEER_EXECUTABLE_PATH ${browser}/bin/chromium
    '';
  };
in
{

  environment.systemPackages =
    with pkgs;
    with kdePackages;
    [
      perf

      patchelf
      libqalculate

      # version controll
      git
      lazygit
      jujutsu # jj VCS
      jjui # lazygit-style TUI for jj
      meld # 3-pane diff/merge GUI (jj diff-editor)
      delta # git-delta diff pager
      git-lfs
      hunk # review-first diff viewer TUI
      gh # github cli
      wrangler
      forgejo-cli

      restic
      rclone
      onedrive

      # networking
      wget
      curl
      httpie
      aria2
      speedtest-go

      newman

      networkmanagerapplet

      python3Packages.yt-dlp
      ffmpeg
      imagemagick
      ghostscript

      # manual
      man
      cht-sh
      tealdeer
      man-pages
      man-pages-posix
      # reuse

      gnupg
      openssh
      sshfs
      my-pass

      bash
      ncurses
      tmux
      zellij-wrapped
      zellij-pane-shell
      findutils
      psmisc

      # devenv
      deploy-rs
      just

      bat
      tree
      ripgrep
      fd
      comma
      fzf
      jq
      yq
      eza # fancy ls

      smartmontools

      htop
      btop
      nvtopPackages.full
      # compression
      zip
      unzip
      gnutar
      zstd

      # dev tools
      jdk17
      (maven.override { jdk_headless = jdk; })
      (gradle.override { java = jdk; })
      ## editors
      # (lowPrio pkgs.neovim) use home manager
      nano

      omp

      python3Packages.argcomplete
      ## compilers and runtimes
      ## debuggers
      gdb
      ## build tools
      gnumake
      ninja
      sccache # RUSTC_WRAPPER below: cached rustc invocations across builds

      ## networking
      ipcalc
      dig
      tcpdump

    ];
  environment.sessionVariables = {
    XDG_CACHE_HOME = "\${HOME}/.cache";
    XDG_CONFIG_HOME = "\${HOME}/.config";
    XDG_BIN_HOME = "\${HOME}/.local/bin";
    XDG_DATA_HOME = "\${HOME}/.local/share";
    # note: this doesn't replace PATH, it just adds this to it
    PATH = [
      "/home/alper/.cache/.bun/bin"
      "/home/alper/.local/bin"
    ];
  };
  documentation.dev.enable = true;

  programs.direnv.enable = true;

  programs.gnupg.agent = {
    enable = true;
    # pinentryFlavor = "qt";
  };

  programs.firejail = {
    enable = true;
  };
  security.sudo.extraConfig = "Defaults pwfeedback";
}
