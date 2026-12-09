#!/bin/bash
# The volume must be writable by a non-root remote user without a chown.
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "runs as vscode" test "$(id -un)" = vscode
check "state dir owned by vscode" test "$(stat -c %U /var/lib/personal-state)" = vscode
check "state dir is writable" touch /var/lib/personal-state/probe
check "zoxide dir is writable" touch /var/lib/personal-state/zoxide/probe

reportResults
