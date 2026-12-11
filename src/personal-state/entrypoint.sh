#!/bin/sh
# Container start (as the container's start user, normally root): the state
# folder belongs to the user recorded at build time. On a Linux host the CLI
# changes that user's uid after the build, so the folder (and a volume made
# from it) still has the old uid. Give it back by name; only when it's off.
dir=/var/lib/personal-state
user=$(cat /usr/local/share/personal-state/user 2>/dev/null || true)
if [ -n "$user" ] && [ -d "$dir" ] && [ "$(stat -c %U "$dir" 2>/dev/null)" != "$user" ]; then
  chown -R "$user:" "$dir" 2>/dev/null || sudo -n chown -R "$user:" "$dir" 2>/dev/null ||
    echo "personal-state: can't give $dir to $user" >&2
fi
exec "$@"
