#!/bin/sh
# Container start: Docker Desktop's forwarded agent socket is root-only (0660
# root:root), so the non-root container user can't reach it. Open it up; it is a
# bind mount of a VM-side proxy, so nothing on the Mac changes. Anything in this
# container can then ask the host agent to sign; the agent's own approval prompt
# (Bitwarden) is the gate.
sock=/run/host-services/ssh-auth.sock
if [ -S "$sock" ]; then
  chmod 666 "$sock" 2>/dev/null || sudo -n chmod 666 "$sock" 2>/dev/null || \
    echo "host-ssh-agent: can't open $sock to the container user" >&2
fi
exec "$@"
