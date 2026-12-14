#!/bin/bash
# Run with: devcontainer features test -f host-home
# Default options (empty hostHome): nothing changes.
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "no home under /Users" test ! -e /Users
check "home unchanged" test "$HOME" = "$(getent passwd "$(id -un)" | cut -d: -f6)"

reportResults
