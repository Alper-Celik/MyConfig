# Suidless capture for Wireshark/tshark: the GUI execs our shim as its
# "dumpcap" and hands it the sync pipe as an inherited fd whose number
# arrives in "-Z <n>". The shim starts a PID-1 transient service
# (systemd-run --pipe: stdio fd-passed over D-Bus, the desktop polkit
# agent prompts, no setuid binary anywhere). PID 1 drops the unit to the
# invoking user with only cap_net_raw+cap_net_admin, and the shim hands
# the GUI sync pipe to dumpcap inside the service via SCM_RIGHTS over the
# fd-passed socket — dumpcap writes the GUI's own pipe directly, zero
# copies, no relay threads. dumpcap rejects "-Z 0" and a pipe write end
# fails systemd's stdin slot check, hence the bidirectional socketpair on
# stdin: legal there, and doubles as the fd-pass channel.
{ pkgs, lib, ... }:
let
  # Runs inside the service: receives the sync pipe over stdin and execs
  # dumpcap with the received (nonzero) fd number. See dumpcap-z.py.
  dumpcap-z = pkgs.writers.writePython3 "dumpcap-z" { } ./dumpcap-z.py;

  # The shim: Wireshark's "dumpcap" on PATH. See dumpcap.py.
  dumpcap-shim = pkgs.writers.writePython3Bin "dumpcap" { flakeIgnore = [ "E501" ]; } (lib.replaceStrings
    [ "@systemd@" "@renumber@" "@dumpcap@" ]
    [
      "${pkgs.systemd}"
      "${dumpcap-z}"
      "${pkgs.wireshark}/bin/dumpcap"
    ]
    (builtins.readFile ./dumpcap.py));
in
{
  programs.wireshark = {
    enable = true;
    # Capture goes through the suidless systemd-run relay (polkit prompt
    # via the desktop agent) instead of a setcap wrapper + wireshark group.
    dumpcap.enable = false;
    package = pkgs.symlinkJoin {
      name = "wireshark-suidless";
      paths = [ pkgs.wireshark ];
      postBuild = ''
        ln -sf ${dumpcap-shim}/bin/dumpcap $out/bin/dumpcap
      '';
    };
  };
}
