# devcontainer-features

Personal [Dev Container Features](https://containers.dev/implementors/features/), added to every dev container through VS Code's `dev.containers.defaultFeatures` (or the CLI's `--additional-features`), so project repos stay free of personal setup.

## personal-state

`ghcr.io/nilcor3/devcontainer-features/personal-state:1`

Keeps shell state across rebuilds in a volume per dev container (`personal-state-${devcontainerId}`, mounted at `/var/lib/personal-state`).

| Env var | Value | Used by |
|---|---|---|
| `PERSONAL_STATE_DIR` | `/var/lib/personal-state` | your shell config, e.g. `HISTFILE=$PERSONAL_STATE_DIR/.zsh_history` |
| `_ZO_DATA_DIR` | `/var/lib/personal-state/zoxide` | zoxide |

The Feature doesn't set `HISTFILE` itself: bash and zsh share that name but not the file format.

The volume is keyed on the container's identity (the folder and config file), so it survives rebuilds, and each project gets its own. Remove one with `docker volume rm personal-state-<id>`.

Since 1.1 the volume is created with the label `devcontainer.local_folder=<project folder>`, so `docker volume ls --filter label=devcontainer.local_folder` shows whose it is and when the folder is gone it's an orphan. The mount is written as a string for that: the Dev Containers CLI turns a mount *object* into `type,src,dst` and drops any other key, but passes a string to Docker as is (checked in CLI 0.92 and VS Code Dev Containers 0.486). Labels are only set when a volume is created; volumes from 1.0 keep their name and data, without the label. A project folder containing a comma would break the mount string.

```jsonc
// VS Code user settings.json
"dev.containers.defaultFeatures": {
  "ghcr.io/nilcor3/devcontainer-features/personal-state:1": {}
}
```

## host-ssh-agent

`ghcr.io/nilcor3/devcontainer-features/host-ssh-agent:1`

Docker Desktop and OrbStack forward the Mac's SSH agent at `/run/host-services/ssh-auth.sock`, but only root can use it. This Feature mounts it, sets `SSH_AUTH_SOCK`, and opens the socket to the container user at start (an `entrypoint` running as the container's start user, normally root). It also trusts GitHub's published host keys in `/etc/ssh/ssh_known_hosts`. Signing and pushing then work in any shell in the container, with no VS Code window attached.

- **Docker Desktop and OrbStack only.** Elsewhere the mount source is missing and the container won't start.
- Docker Desktop forwards the agent in *its own* launchd environment. To use a non-default agent (Bitwarden, 1Password), set it before Docker Desktop starts: `launchctl setenv SSH_AUTH_SOCK <socket>` (a LaunchAgent at login), then restart Docker Desktop.
- Anything in the container can ask the agent to sign or authenticate; the agent's own approval prompt is the gate.

## host-path

`ghcr.io/nilcor3/devcontainer-features/host-path:1`

Mounts the workspace folder a second time, at its host path (`/Users/me/dev/repo` as well as `/workspaces/repo`). A git worktree's `.git` file holds the absolute host path of the repo's `.git` folder, so git in a worktree inside the workspace (`repo/.worktrees/<branch>`) only works in the container when that path exists there.

- A project whose own `workspaceMount` already mounts the repo, or its parent, at the host path gets the same folder twice; both are the same files.
- Unlike `containerEnv`, which is fixed when the image is built, a Feature's `mounts` are resolved per container, so `${localWorkspaceFolder}` works there.

## Development

```sh
devcontainer features test -f personal-state   # needs Docker
devcontainer features test -f host-path        # needs Docker
devcontainer features test -f host-ssh-agent   # needs Docker Desktop/OrbStack with an agent; not in CI
```

Releases: bump `version` in `src/<id>/devcontainer-feature.json` and push to `main`; the Release workflow publishes to ghcr.io.
