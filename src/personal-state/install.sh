#!/bin/sh
# Create the state folder owned by the container user. Docker copies a folder's
# contents and ownership into a new, empty named volume mounted over it, so the
# volume is writable by that user without a chown at start.
#
# Except on a Linux host: the Dev Containers CLI then changes the user's uid to
# the host user's (updateRemoteUserUID) after this ran, and the folder keeps the
# old uid. entrypoint.sh gives it back, by name, at container start.
set -eu

dir=/var/lib/personal-state
user=${_REMOTE_USER:-root}

mkdir -p "$dir/zoxide"
chown -R "$user:" "$dir"
chmod 700 "$dir"

share=/usr/local/share/personal-state
mkdir -p "$share"
printf '%s\n' "$user" >"$share/user"
cp entrypoint.sh "$share/entrypoint.sh"
chmod 755 "$share/entrypoint.sh"
