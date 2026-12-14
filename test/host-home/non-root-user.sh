#!/bin/bash
# The home moves to hostHome, keeps the image's files, and the old path links there.
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "runs as vscode" test "$(id -un)" = vscode
check "passwd has the new home" test "$(getent passwd vscode | cut -d: -f6)" = /Users/tester
check "HOME is the new home" test "$HOME" = /Users/tester
check "home owned by vscode" test "$(stat -c %U /Users/tester)" = vscode
check "the image's files moved along" test -f /Users/tester/.bashrc
check "home is writable" touch /Users/tester/probe
check "old home is a link" test "$(readlink /home/vscode)" = /Users/tester
check "old paths still resolve" test -f /home/vscode/probe

reportResults
