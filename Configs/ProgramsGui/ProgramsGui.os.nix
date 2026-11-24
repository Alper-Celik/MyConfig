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
  # dumpcap rejects "-Z 0", but the sync socket arrives as the service's
  # stdin (fd 0). This renumbers it onto fd 3, which passes dumpcap's
  # "> 0" check, then execs the real dumpcap with the sync fd.
  dumpcap-z = pkgs.writeShellScript "dumpcap-z" ''
    program="$1"
    shift
    exec "$program" -Z 3 "$@" 3<&0
  '';

  # Suidless dumpcap: Wireshark execs this as its capture child with the sync
  # pipe write end as an fd number in "-Z <n>". The sync channel rides a
  # bidirectional socketpair on the stdin slot (a pipe write end fails
  # systemd's readability check, and dumpcap rejects "-Z 0"), renumbered onto
  # fd 3 inside the service so stderr stays real diagnostics. systemd-run
  # --pipe fd-passes stdio to a PID-1 transient service (polkit prompt via
  # dms agent, no setuid binary); the unit runs as the invoking user with
  # just the capture caps.
  dumpcap-shim = pkgs.writers.writePython3Bin "dumpcap" { flakeIgnore = [ "E501" ]; } ''
    import os
    import signal
    import socket
    import subprocess
    import sys
    import threading

    SYSTEMD = "${pkgs.systemd}"
    RENUMBER = "${dumpcap-z}"
    DUMPCAP = "${pkgs.wireshark}/bin/dumpcap"


    def main() -> int:
        # Wireshark's GUI execs this as its capture child. All capture
        # options arrive as argv; control only ever arrives as signals.
        args = sys.argv[1:]

        # Parse argv: "-Z <n>" (n = fd number of the GUI's sync pipe write
        # end, inherited from the GUI's fork) is pulled out and rewritten
        # later to match the service-side fd number. Everything else is
        # passed to dumpcap untouched.
        sync_fd = None
        rest = []
        i = 0
        while i < len(args):
            if args[i] == "-Z" and i + 1 < len(args) and args[i + 1].isdigit():
                sync_fd = int(args[i + 1])
                i += 2  # consumed the pair
            else:
                rest.append(args[i])
                i += 1

        # GUI mode (-Z present): the sync pipe must reach the service, but a
        # pipe write end fails systemd's stdin slot type check (readable fd
        # required), and both writable slots are taken (stdout = data pipe,
        # stderr = diagnostics). A socketpair is bidirectional, so it passes
        # the check: dumpcap writes the sync protocol into the service end,
        # and a pump thread copies it out to the GUI's real sync pipe.
        # Without -Z (manual dumpcap from a terminal) no relay is needed.
        ours = theirs = None
        if sync_fd is not None:
            ours, theirs = socket.socketpair()

        # Identity for the unit and the privilege drop; the shim itself is
        # unprivileged, so these are just the invoking user's own ids.
        uid = os.getuid()
        gid = os.getgid()
        # Unique per invocation: two simultaneous captures must not collide.
        unit = f"wireshark-dumpcap-{uid}-{os.getpid()}"

        # The GUI knows only THIS process's pid and signals it directly.
        # dumpcap actually lives inside the transient unit under PID 1, so
        # the signal must be re-addressed to the unit's MainPID.
        def forward(signum, _frame):
            try:
                # Ask PID 1 which process currently leads the unit
                # (unreadable/0 while it is still starting up).
                r = subprocess.run(
                    [SYSTEMD + "/bin/systemctl", "show", "--value",
                     "-p", "MainPID", unit],
                    capture_output=True, text=True, timeout=5,
                )
                pid = r.stdout.strip()
                if pid.isdigit() and pid != "0":
                    # dumpcap runs as our own uid after the drop, so an
                    # unprivileged kill() to it is permitted. Best effort:
                    # if the unit already exited there is nothing to stop.
                    os.kill(int(pid), signum)
            except Exception:
                pass  # never let signal handling kill the shim itself

        signal.signal(signal.SIGINT, forward)   # GUI stop button
        signal.signal(signal.SIGTERM, forward)  # GUI force-kill path

        # PID 1 does the privilege drop itself, exactly as for any service:
        # --uid/--gid set User=/Group= (no supplementary groups without
        # PAMName=), AmbientCapabilities= raises inheritable/bounding and
        # then sets the ambient set, so dumpcap execs with just
        # net_raw+net_admin — same caps the old setcap wrapper granted.
        cmd = [
            SYSTEMD + "/bin/systemd-run",
            # --pipe: fd-pass our 0/1/2 over D-Bus so the service's stdio IS
            #        our stdio (stdout = GUI data pipe, unchanged).
            # --wait: block here and return dumpcap's real exit status.
            # --collect: clean the unit up after it exits.
            # --same-dir: keep cwd (relative -w paths resolve as typed).
            "--pipe", "--wait", "--collect", "--quiet", "--same-dir",
            "--unit", unit,
            "--uid", str(uid), "--gid", str(gid),
            "--property=AmbientCapabilities=cap_net_raw cap_net_admin",
            "--",
        ]
        # GUI mode: the renumber wrapper dups the stdin socket (fd 0 in the
        # service) onto fd 3 and execs dumpcap with -Z 3. Manual mode:
        # dumpcap directly, plain stdio.
        if theirs is not None:
            cmd += [RENUMBER, DUMPCAP]
        else:
            cmd += [DUMPCAP]
        cmd += rest
        # Pass the socket end as the child's stdin; systemd-run fd-passes it
        # onward. stderr/stdout are inherited untouched (GUI pipes/terminal).
        if theirs is not None:
            proc = subprocess.Popen(cmd, stdin=theirs.fileno())
            # Load-bearing: this close drops our duplicate of the service
            # end; keeping it open would stop the pump from ever seeing EOF.
            theirs.close()
        else:
            proc = subprocess.Popen(cmd, stdin=subprocess.DEVNULL)

        if sync_fd is not None:

            def pump():
                # Copy the sync protocol from the service to the GUI. Runs
                # CONCURRENTLY with proc.wait(): dumpcap blocks once the
                # socket buffer fills, so nobody draining it would deadlock.
                while True:
                    # recv returns b"" exactly once: when dumpcap exited
                    # and the service end's last reference closed.
                    data = ours.recv(65536)
                    if not data:
                        break
                    # memoryview = zero-copy slice over the received bytes;
                    # a pipe write can be partial (buffer full / interrupt),
                    # so keep writing the unwritten tail until fully sent —
                    # a dropped tail would corrupt the SP_* record framing.
                    view = memoryview(data)
                    while view:
                        view = view[os.write(sync_fd, view):]
                # Close our socket end and the GUI-side fd so the GUI's
                # read() gets EOF — its dumpcap-liveness signal.
                ours.close()
                os.close(sync_fd)

            # Thread, not inline: must drain while the main thread waits.
            relay = threading.Thread(target=pump)
            relay.start()
            # Interruptible by the signal handlers above (PEP 475: a
            # handler runs, then the wait resumes).
            rc = proc.wait()
            # dumpcap is gone, socket EOF fired; join just reaps the thread.
            relay.join()
        else:
            rc = proc.wait()
        # Propagate dumpcap's status so the GUI's waitpid sees the truth.
        return rc


    sys.exit(main())
  '';
in
{

  environment.systemPackages =
    with pkgs;
    with kdePackages;
    [
      # media players and music
      vlc
      audacity
      haruna
      mpv
      jellyfin-mpv-shim
      fladder

      feishin
      puddletag
      kid3
      kdePackages.kasts
      easyeffects
      kdePackages.gwenview

      # obs-studio
      # musescore

      # utulities
      nextcloud-client
      kdePackages.dolphin
      kdePackages.konsole
      keepassxc
      gnucash
      ## browsers
      #firefox moved to home manager
      chromium
      vivaldi
      ## mail and chat
      thunderbird
      element-desktop
      # neochat
      telegram-desktop
      ## office suits
      collabora-desktop

      ## file mangement
      ark
      onedrivegui
      ## book managment
      # calibre

      # kcalc
      qalculate-qt
      # dev tools
      # jetbrains-toolbox
      jetbrains.rider
      # jetbrains.clion
      # jetbrains.pycharm

      # libresprite
      (my-lib.markBigParallel aseprite)
      ## editors
      kate
      obsidian
      ## accessibility
      accerciser
      kdePackages.accessibility-inspector
      ## debuggers
      seer
      hotspot

      ## networking
      postman

      ## download managers
      qbittorrent

      # cli depend on gui env
      wl-clipboard
      xclip
      libnotify
    ];
  programs.kclock.enable = true;
  programs.kdeconnect.enable = true;

  programs.partition-manager.enable = true;

  programs.gamemode.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.sessionVariables.ANDROID_HOME = "/home/alper/Android/Sdk/";

  programs.weylus = {
    enable = true;
    openFirewall = true;
    users = [ config.users.users.alper.name ];
  };

  programs.wireshark = {
    enable = true;
    # Capture goes through the suidless systemd-run relay (polkit prompt via
    # dms agent) instead of a setcap wrapper + wireshark group.
    dumpcap.enable = false;
    package = pkgs.symlinkJoin {
      name = "wireshark-suidless";
      paths = [ pkgs.wireshark ];
      postBuild = ''
        ln -sf ${dumpcap-shim}/bin/dumpcap $out/bin/dumpcap
      '';
    };
  };

  # needed for avaloniaui .net
  environment.sessionVariables.LD_LIBRARY_PATH = [
    "${pkgs.fontconfig.lib}/lib"
    "${pkgs.libX11}/lib"
    "${pkgs.libICE}/lib"
    "${pkgs.libSM}/lib"
  ];
}
