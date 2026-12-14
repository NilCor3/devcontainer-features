# devcontainer-features

Personal [Dev Container Features](https://containers.dev/implementors/features/), added to every dev container through VS Code's `dev.containers.defaultFeatures` (or the CLI's `--additional-features`), or through a personal overlay (host-home, which needs `${localEnv:HOME}` expanded), so project repos stay free of personal setup.

## personal-state

`ghcr.io/nilcor3/devcontainer-features/personal-state:1`

Keeps shell state across rebuilds in a volume per dev container (`personal-state-${devcontainerId}`, mounted at `/var/lib/personal-state`).

| Env var | Value | Used by |
|---|---|---|
| `PERSONAL_STATE_DIR` | `/var/lib/personal-state` | your shell config, e.g. `HISTFILE=$PERSONAL_STATE_DIR/.zsh_history` |
| `_ZO_DATA_DIR` | `/var/lib/personal-state/zoxide` | zoxide |

The Feature doesn't set `HISTFILE` itself: bash and zsh share that name but not the file format.

The volume is keyed on the container's identity (the folder and config file), so it survives rebuilds, and each project gets its own. Remove one with `docker volume rm personal-state-<id>`.

On a Linux host the Dev Containers CLI changes the container user's uid to the host user's after the Features are built (`updateRemoteUserUID`), which would leave the state folder owned by the old uid and unwritable. A start-up hook (`entrypoint`, running as the container's start user) gives it back to the user by name when its owner is off. Docker Desktop on macOS doesn't change the uid.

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

## host-home

`ghcr.io/nilcor3/devcontainer-features/host-home:1`

Moves the container user's home to the host's home path, so `~` is `/Users/me` in the container too, and folders mounted at their host paths (host-path, `/Users/me/dev/repo`) sit inside `~`. `cd ~/dev/repo`, `pwd` and paths in tools' output read the same on both sides. Only the path is shared: the home is still the container's own folder, and nothing else of the host home is mounted.

- Runs at image build, as root: `usermod -m -d <hostHome>` moves what the image put in the old home and updates `/etc/passwd`. It can't happen later: `usermod` refuses once the user runs processes.
- The old home (`/home/vscode`) stays as a link to the new one, for project configs, scripts and later Features that hardcode it.
- Skipped when `hostHome` is empty or relative, or the user is root. Needs `usermod` (on Alpine: the `shadow` package).
- **List it in a devcontainer.json, not in `dev.containers.defaultFeatures`.** Only a devcontainer.json expands `${localEnv:HOME}`; `--additional-features` (which defaultFeatures become) passes it as written, and the build then fails with `Bad substitution`.

```jsonc
// devcontainer.json (or a personal overlay merged onto it)
"features": {
  "ghcr.io/nilcor3/devcontainer-features/host-home:1": { "hostHome": "${localEnv:HOME}" }
},
// Paths into the home follow it
"mounts": ["source=claude-code-config,target=${localEnv:HOME}/.claude,type=volume"]
```

## Development

```sh
devcontainer features test -f personal-state   # needs Docker
devcontainer features test -f host-path        # needs Docker
devcontainer features test -f host-home        # needs Docker
devcontainer features test -f host-ssh-agent   # needs Docker Desktop/OrbStack with an agent; not in CI
```

Releases: bump `version` in `src/<id>/devcontainer-feature.json` and push to `main`; the Release workflow publishes to ghcr.io.
