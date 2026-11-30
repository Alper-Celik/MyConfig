# Runs as Wireshark's capture child: the GUI execs whatever "dumpcap" it
# finds on PATH, which is this shim. The GUI forks it with the capture
# options as argv, stdout already wired to the GUI's data pipe, and the
# sync pipe write end as an inherited fd whose number arrives in "-Z <n>".
#
# Suidless capture: start a PID-1 transient service via systemd-run --pipe
# (stdio fd-passed over D-Bus; the desktop polkit agent prompts), let PID 1
# drop to the invoking user with only cap_net_raw+cap_net_admin, then hand
# the GUI sync pipe to dumpcap inside the service via SCM_RIGHTS over that
# socket — dumpcap writes the GUI's own pipe directly, zero copies.
# Control only ever arrives as signals (SIGINT/SIGTERM), never via stdin.
import os
import signal
import socket
import subprocess
import sys

# Store paths substituted at build time by the Nix module.
SYSTEMD = "@systemd@"
RENUMBER = "@renumber@"
DUMPCAP = "@dumpcap@"


def main() -> int:
    args = sys.argv[1:]

    # Pull "-Z <n>" out of argv: <n> is the fd number of the GUI's sync
    # pipe write end in THIS process. Everything else goes to dumpcap
    # untouched. Manual use without -Z (plain terminal) skips the relay.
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

    # The sync pipe must reach the service, but a pipe write end fails
    # systemd's stdin slot type check (stdin must be readable), and both
    # writable slots are taken (stdout = data pipe, stderr = diagnostics).
    # A socketpair is bidirectional, so it legally occupies the stdin slot
    # AND doubles as the channel over which the real sync pipe fd is
    # passed to the wrapper inside the service.
    ours = theirs = None
    if sync_fd is not None:
        ours, theirs = socket.socketpair()

    # Identity for the unit and the privilege drop; the shim itself is
    # unprivileged, so these are just the invoking user's own ids.
    uid = os.getuid()
    gid = os.getgid()
    # Unique per invocation: two simultaneous captures must not collide.
    unit = f"wireshark-dumpcap-{uid}-{os.getpid()}"

    # The GUI knows only THIS process's pid and signals it directly
    # (its fork child). dumpcap actually lives inside the transient unit
    # under PID 1, so the signal must be re-addressed to the unit's
    # MainPID.
    def forward(signum, _frame):
        try:
            # Ask PID 1 which process currently leads the unit; it is
            # unreadable/0 while the unit is still starting up.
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
    # PAMName=), AmbientCapabilities= raises inheritable/bounding and then
    # sets the ambient set, so dumpcap execs with just net_raw+net_admin —
    # the same caps the old setcap wrapper granted, minus the group.
    cmd = [
        SYSTEMD + "/bin/systemd-run",
        # --pipe: fd-pass our 0/1/2 over D-Bus so the service's stdio IS
        #        our stdio (stdout = GUI data pipe, stderr = terminal).
        # --wait: block here and return dumpcap's real exit status.
        # --collect: clean the unit up after it exits.
        # --same-dir: keep cwd (relative -w paths resolve as typed).
        "--pipe", "--wait", "--collect", "--quiet", "--same-dir",
        "--unit", unit,
        "--uid", str(uid), "--gid", str(gid),
        "--property=AmbientCapabilities=cap_net_raw cap_net_admin",
        "--",
    ]
    # GUI mode: the renumber wrapper receives the sync pipe over the stdin
    # socket (SCM_RIGHTS) and execs dumpcap with the received fd. Manual
    # mode (no -Z): dumpcap directly with plain inherited stdio.
    if theirs is not None:
        cmd += [RENUMBER, DUMPCAP]
    else:
        cmd += [DUMPCAP]
    cmd += rest

    # The socket end is the child's stdin; systemd-run fd-passes it to the
    # service. stdout/stderr are inherited untouched (GUI pipes / terminal).
    if theirs is not None:
        proc = subprocess.Popen(cmd, stdin=theirs.fileno())
        # Drop our duplicate of the socket end right after spawn.
        theirs.close()
        # Hand the REAL GUI sync pipe to the wrapper over the socket
        # (SCM_RIGHTS). From there dumpcap writes the GUI's pipe directly.
        # If the wrapper died early the send fails and the wait below
        # surfaces the unit's failure.
        try:
            socket.send_fds(ours, [b"R"], [sync_fd])
        except OSError:
            pass
        ours.close()
    else:
        proc = subprocess.Popen(cmd, stdin=subprocess.DEVNULL)

    # Interruptible by the signal handlers above (PEP 475: a handler runs,
    # then the wait resumes). The socketpair is fully closed on our side by
    # now, so EOF/exit propagation to the GUI is purely the shim's exit.
    rc = proc.wait()
    # Propagate dumpcap's status so the GUI's waitpid sees the truth.
    return rc


sys.exit(main())
