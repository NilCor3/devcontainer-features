#!/bin/sh
# Create the state folder owned by the container user. Docker copies a folder's
# contents and ownership into a new, empty named volume mounted over it, so the
# volume is writable by that user without a chown at start.
set -eu

dir=/var/lib/personal-state
user=${_REMOTE_USER:-root}

mkdir -p "$dir/zoxide"
chown -R "$user:" "$dir"
chmod 700 "$dir"
