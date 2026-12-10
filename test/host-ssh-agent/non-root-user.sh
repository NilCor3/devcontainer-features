#!/bin/bash
# A non-root remote user must reach the agent with no sudo of its own.
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "runs as vscode" test "$(id -un)" = vscode
check "agent answers" bash -c 'ssh-add -l >/dev/null 2>&1; [ $? -ne 2 ]'

reportResults
