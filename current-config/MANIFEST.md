# Snapshot Manifest

Source root: `/home/manoloess`
Captured: `2026-08-24`
Current desktop: Omarchy `4.0.0-1` on Arch Linux

## Materialized Sources

| Snapshot path | Source path | Purpose |
| --- | --- | --- |
| `hypr-reference/` | `/home/manoloess/.config/hypr/` | Historical behavior reference only; never install or run in the Fedora target |
| `omarchy/shell.json` | `/home/manoloess/.config/omarchy/shell.json` | Current bar, widget, idle-lock, and screensaver behavior |
| `omarchy/shell.toml` | `/home/manoloess/.config/omarchy/shell.toml` | Current Omarchy shell font setting |
| `ghostty/config` | `/home/manoloess/.config/ghostty/config` | Current terminal configuration |
| `tmux/tmux.conf` | `/home/manoloess/.config/tmux/tmux.conf` | Current terminal multiplexer configuration |
| `herdr/config.toml` | `/home/manoloess/.config/herdr/config.toml` | Current Herdr workflow configuration |
| `yazi/yazi.toml` | `/home/manoloess/.config/yazi/yazi.toml` | Current file-manager configuration |
| `jj/config.toml` | `/home/manoloess/.config/jj/config.toml` | Current Jujutsu identity configuration |
| `git/config` | `/home/manoloess/.config/git/config` | Current Git configuration |
| `mise/config.toml` | `/home/manoloess/.config/mise/config.toml` | Current user-level tool declarations |
| `nvim/` | `/home/manoloess/.config/nvim/` | Materialized Neovim configuration; see `nvim/SOURCE-MAP.md` |
| `shell/bashrc` | `/home/manoloess/.bashrc` | Current Bash bootstrap and aliases |
| `gtk/bookmarks` | `/home/manoloess/.config/gtk-3.0/bookmarks` | Current file-manager bookmarks |
| `voxtype/config.toml` | `/home/manoloess/.config/voxtype/config.toml` | Current voice-to-text configuration |
| `voxtype/voxtype.service` | `/home/manoloess/.config/systemd/user/voxtype.service` | Current user service definition |
| `system/fstab` | `/etc/fstab` | Current Btrfs mounts, EFI mount, and swapfile |
| `system/snapper-root` | `/etc/snapper/configs/root` | Current root snapshot policy |

## Symlink Handling

Files copied from symlinked configuration entries were materialized as regular
files. The original links and source repositories are recorded in
`nvim/SOURCE-MAP.md` and `README.md`; no target configuration should depend on
the Omarchy checkout or runtime theme state.

## Omitted Paths

- `/home/manoloess/.config/1Password/`, browser profiles, and credential stores.
- `/home/manoloess/.config/Codex/`, `/home/manoloess/.config/opencode/`, and other application state that may contain tokens or session data.
- `/home/manoloess/.config/jj/repos/`, Herdr logs/sockets/session state, and generated Omarchy state.
- `/home/manoloess/.local/state/omarchy/` except for the Neovim theme content materialized through the editor snapshot.
- Package caches, service enablement symlinks, sockets, logs, and machine-generated caches.

The Git and Jujutsu files retain the current author name and email for review;
redact them before publishing this snapshot outside the local project.
