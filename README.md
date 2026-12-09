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

```jsonc
// VS Code user settings.json
"dev.containers.defaultFeatures": {
  "ghcr.io/nilcor3/devcontainer-features/personal-state:1": {}
}
```

## Development

```sh
devcontainer features test -f personal-state   # needs Docker
```

Releases: bump `version` in `src/<id>/devcontainer-feature.json` and push to `main`; the Release workflow publishes to ghcr.io.
