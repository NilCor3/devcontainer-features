#!/bin/sh
# Build time, as root: move the container user's home to the host's home path.
# It has to happen here: usermod refuses once the user runs processes, and at
# build time nothing does yet. Docker creates the folders mounted below the new
# home (~/dev/…) later, when the container is created, so the target is free now.
set -eu

home=${HOSTHOME:-}
user=${_REMOTE_USER:-root}

skip() { echo "host-home: $1; leaving the home where it is"; exit 0; }

[ -n "$home" ] || skip "no hostHome option"
case "$home" in
  /*) ;;
  *) skip "hostHome \"$home\" is not an absolute path" ;;
esac
[ "$user" != root ] || skip "the container user is root"

old=$(getent passwd "$user" | cut -d: -f6)
[ -n "$old" ] || { echo "host-home: no user $user" >&2; exit 1; }
[ "$old" != "$home" ] || skip "already at $home"
[ ! -e "$home" ] || { echo "host-home: $home already exists in the image" >&2; exit 1; }
command -v usermod >/dev/null 2>&1 || {
  echo "host-home: usermod is missing (on Alpine: apk add shadow); turn this Feature off for this image" >&2
  exit 1
}

mkdir -p "$(dirname "$home")"
# -m moves what the image put in the old home (shell rc files, oh-my-zsh, …)
usermod -m -d "$home" "$user"
# Paths that hardcode the old home keep working: project mounts and scripts, and
# Features installed after this one (their _REMOTE_USER_HOME is the old path).
ln -s "$home" "$old"
echo "host-home: $user's home is now $home ($old links there)"
