# Current Configuration Snapshot

Captured on 2026-08-24 from the current Omarchy installation.

This directory is a materialized reference snapshot. It is not a target Fedora
configuration and must not be copied wholesale.

The target has no Hyprland components. Files under `hypr-reference/` are kept
only because they describe the current scrolling workflow, display geometry,
input behavior, and Omarchy-specific bindings that must be reviewed before
being translated to Niri.

## Included

- `hypr-reference/`: current personal Hyprland and Omarchy integration files.
- `omarchy/`: current Omarchy shell configuration.
- `ghostty/`, `tmux/`, `herdr/`, `yazi/`, `jj/`, and `git/`: portable workflow configuration.
- `mise/`: current user-level developer tool declarations.
- `nvim/`: materialized current Neovim configuration and personal overlay.
- `shell/`: current Bash startup file; no current `.zshrc` exists.
- `system/`: current filesystem and Snapper configuration.

## Deliberately Excluded

- Browser profiles, caches, cookies, and local credential databases.
- SSH private keys, agent state, and host-specific connection state.
- Herdr sockets, logs, `session.json`, and release notes.
- Jujutsu repository state under `~/.config/jj/repos`.
- Omarchy runtime state under `~/.local/state/omarchy`.
- Generated package-manager metadata and service runtime state.

## Sensitive Values

The Git and Jujutsu files contain the current author name and email because
those are part of the current workflow configuration. Review or redact them
before placing this directory in a public repository.

The filesystem snapshot contains current device UUIDs. Treat it as local
machine documentation, not a portable installation file.
