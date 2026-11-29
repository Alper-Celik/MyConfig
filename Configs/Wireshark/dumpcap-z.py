# Runs INSIDE the transient service, after PID 1 has dropped to the
# invoking user with cap_net_raw+cap_net_admin. Its stdin is the shim's
# socketpair end: the shim uses it to hand over the real GUI sync pipe
# (SCM_RIGHTS fd passing).
#
# dumpcap rejects "-Z 0" (its -Z parser requires the fd number to be > 0),
# so the fd must not be stdin's slot — receiving it via SCM_RIGHTS puts it
# at a fresh, nonzero slot instead. After the handoff, stdin is replaced
# with /dev/null, the received fd is marked exec-safe and dumpcap is
# exec'd directly: from then on dumpcap writes the GUI's own sync pipe,
# with no copies and no relay.
import os
import socket
import sys

_, fds, _, _ = socket.recv_fds(socket.socket(fileno=0), 1, 1)
os.dup2(os.open("/dev/null", os.O_RDONLY), 0)
os.set_inheritable(fds[0], True)
os.execv(
    sys.argv[1], [sys.argv[1], "-Z", str(fds[0]), *sys.argv[2:]]
)
