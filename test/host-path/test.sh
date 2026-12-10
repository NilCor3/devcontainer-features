#!/bin/bash
# Run with: devcontainer features test -f host-path
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

# The host path isn't visible in the container, so look for a second mount of a
# folder with the workspace's name (the first is $PWD, under /workspaces).
host_mount() {
  awk '{ print $2 }' /proc/mounts | while read -r target; do
    if [ "$target" != "$PWD" ] && [ "${target##*/}" = "${PWD##*/}" ]; then
      echo "$target"
    fi
  done | head -n 1
}

check "workspace is also mounted at its host path" test -n "$(host_mount)"
check "the host path shows the workspace" test "$(ls -A "$(host_mount)")" = "$(ls -A "$PWD")"

reportResults
