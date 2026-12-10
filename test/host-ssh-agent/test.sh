#!/bin/bash
# Needs Docker Desktop (or OrbStack) with an SSH agent on the host; not run in CI.
# Run with: devcontainer features test -f host-ssh-agent
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "SSH_AUTH_SOCK points at the forwarded socket" test "$SSH_AUTH_SOCK" = /run/host-services/ssh-auth.sock
check "socket is open to everyone" test "$(stat -c %a /run/host-services/ssh-auth.sock)" = 666
check "GitHub host keys are trusted" grep -q '^github.com ssh-ed25519 ' /etc/ssh/ssh_known_hosts
# 0 = keys listed, 1 = agent reachable but empty; 2 = no agent
check "agent answers" bash -c 'ssh-add -l >/dev/null 2>&1; [ $? -ne 2 ]'

reportResults
