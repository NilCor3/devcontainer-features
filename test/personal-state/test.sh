#!/bin/bash
# Run with: devcontainer features test -f personal-state
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "state dir is set" test "$PERSONAL_STATE_DIR" = /var/lib/personal-state
check "zoxide dir is set" test "$_ZO_DATA_DIR" = /var/lib/personal-state/zoxide
check "state dir is a mounted volume" grep -q " /var/lib/personal-state " /proc/mounts
check "state dir is writable" touch "$PERSONAL_STATE_DIR/probe"
check "zoxide dir is writable" touch "$_ZO_DATA_DIR/probe"

reportResults
