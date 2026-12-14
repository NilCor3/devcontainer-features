#!/bin/bash
# A relative hostHome is skipped: the home stays where it is.
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "home unchanged" test "$(getent passwd vscode | cut -d: -f6)" = /home/vscode
check "old home is a real folder" test ! -L /home/vscode

reportResults
