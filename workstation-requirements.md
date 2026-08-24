# Generic Workstation Requirements

This document describes required behavior without depending on Omarchy, Arch,
Fedora, or a specific desktop shell.

## Operating Principles

- Conventional Linux administration suitable for LFCS practice.
- Terminal-first operation with selected GUI fallbacks.
- Low maintenance and a current, but not intentionally bleeding-edge, package base.
- Btrfs root filesystem with compressed subvolumes and recoverable snapshots.
- Configuration stored as ordinary files that can be version controlled.
- No desktop distribution layer that silently installs a large application bundle.

## Core Desktop

| Capability | Required behavior | Current implementation | Fedora/Niri candidate |
| --- | --- | --- | --- |
| Compositor | Keyboard-driven scrolling columns, multiple monitors, floating fallback | Hyprland scrolling layout | Niri |
| Desktop shell | Bar, launcher, notifications, tray, audio, network, Bluetooth, lock, idle, power | Omarchy Quickshell | Noctalia v5 or a smaller Waybar stack |
| Login | Reliable graphical session selection and recovery session | SDDM | GDM initially; evaluate Noctalia Greeter later |
| Terminal | Wayland-native terminal with CSI-u and remote shell support | Ghostty | Ghostty |
| Interactive shell | Completion, history, fuzzy selection, directory jumping | Bash | Zsh with `fzf` and `zoxide` |
| Editor | Terminal editor with language support and remote clipboard | Neovim/LazyVim | Neovim with personal overlay |
| Multiplexing | Persistent agent workspaces and conventional remote multiplexing | Herdr and tmux | Herdr through Mise plus tmux |
| Files | TUI-first browsing with a GUI fallback | Yazi and Nautilus | Yazi and Nautilus |
| Browsers | Firefox-family primary and Chromium-family secondary | Zen and Brave | Zen and Brave |

Nautilus is not merely a fallback application in the Niri candidate. Niri's
recommended GNOME portal configuration uses Nautilus for file chooser dialogs,
so retaining it reduces portal customization.

## Scrolling Workflow

- Default column width is approximately one half of the active output.
- Width presets are 29%, 49%, 69%, and 99%.
- `Super+H/J/K/L` moves focus left/down/up/right.
- Shifted HJKL moves columns or windows.
- `Super+R` and `Super+Shift+R` cycle column widths forward and backward.
- `Super+/` consumes or expels a window from the previous column.
- `Super+Shift+,/.` moves columns left and right.
- Workspace navigation remains available from `Super+,/.`.
- Fullscreen, full-width, and floating operations remain distinct.
- The compositor must not take the terminal chords used by tmux and Herdr.

Master layout, pseudo-tiling, and Hyprland window groups are optional. They are
not part of the generic requirement because the stated daily workflow is the
scrolling layout.

## Displays

| Display | Required configuration |
| --- | --- |
| Acer ED340CU | 3440x1440 at 120 Hz, landscape, scale 1, primary work output |
| Samsung LF24T35 | 1920x1080 at 74.973 Hz, rotated 90 degrees, left of Acer, scale 1 |

Additional display requirements:

- Prefer 10-bit output when the compositor and driver negotiate it safely.
- Verify adaptive sync on the Acer rather than enabling it globally.
- Preserve fixed output placement and stable named workspace placement.
- Avoid global toolkit scaling because both current displays use scale 1.

## Terminal Workflow

The shared tmux and Herdr model is a required behavior:

| Concept | tmux | Herdr | Shared chords |
| --- | --- | --- | --- |
| Prefix | session prefix | workspace prefix | `Ctrl+Space` |
| Vertical/horizontal split | pane split | pane split | `Alt+Enter`, `Alt+Shift+Enter` |
| Pane focus | pane focus | pane focus | `Ctrl+Alt+Arrow` |
| Pane resize | pane resize | pane resize | `Ctrl+Alt+Shift+Arrow` |
| Window/tab selection | window | tab | `Alt+1..9`, `Alt+Left/Right` |
| Session/workspace selection | session | workspace | `Alt+Up/Down` |

Ghostty must keep the CSI-u encodings for Shift+Enter and Alt+Shift+Enter.
The compositor should leave the terminal-level chords unbound.

## Networking and Administration

| Capability | Preferred interface | GUI fallback |
| --- | --- | --- |
| Network management | `nmcli`, `nmtui` | Noctalia network panel or `nm-connection-editor` |
| Bluetooth | `bluetoothctl` or a Bluetooth TUI | Noctalia Bluetooth panel or Blueman |
| Remote access | OpenSSH client and server | None required |
| Private networking | Tailscale CLI and service | Optional tray/panel status |
| Firewall | `firewall-cmd` and nftables concepts | `firewall-config` only if needed |
| Service management | `systemctl`, `journalctl` | Cockpit only for lab use, not as a local dependency |
| Storage | `lsblk`, `findmnt`, `btrfs`, `snapper` | GNOME Disks and Btrfs Assistant |

Fedora's firewalld should replace UFW. It reinforces the Fedora/RHEL tooling
used in administration study while retaining nftables underneath.

## Development and Cloud

- Git and Jujutsu are first-class version-control tools.
- Docker Engine, Buildx, and Compose remain available.
- Podman is useful as an additional Fedora/RHEL and cloud-learning tool, but it
  should not silently replace Docker where exact Docker behavior is required.
- Mise manages selected language runtimes and portable developer CLIs.
- QEMU/KVM and libvirt provide Rocky/Alma and Ubuntu LFCS lab machines.
- Project environments should remain conventional unless a project has a
  concrete reason to adopt containers or another environment manager.

## Storage and Recovery

The current machine provides the behavior to preserve:

- LUKS-encrypted Btrfs system volume.
- Zstd compression.
- Separate root, home, package-cache, and log subvolumes.
- Snapper snapshots of root before system updates.
- Five retained recovery snapshots and no timeline snapshots.
- Boot entries synchronized with snapshots through Limine.
- Zram plus a Btrfs swap file for hibernation.

The generic Fedora target should use:

- LUKS2 encryption and Btrfs for the system volume.
- Separate root and home subvolumes.
- Separate `/var/log`, `/var/lib/docker`, and `/var/lib/libvirt/images`
  subvolumes so root rollback does not rewind logs, containers, or VM disks.
- Zstd compression.
- Snapper root snapshots before DNF upgrades, retaining roughly five known-good
  recovery points.
- A monthly Btrfs scrub timer.
- Btrfs Assistant as the optional GUI recovery tool.
- Independent backups for home data; snapshots on the same disk are not backups.
- Hibernation only after a real disk-backed swap and resume path is tested;
  Fedora's default zram alone cannot provide it.

Bootable snapshot selection is not assumed. Fedora's default Btrfs installation
explicitly provides no automatic snapshots or rollback, and its separate boot
filesystem is outside root snapshots. The initial recovery design should use a
Fedora live/rescue environment and documented Snapper rollback procedure rather
than adding a fragile GRUB snapshot integration.

## Audio, Clipboard, and Capture

- PipeWire and WirePlumber provide audio and screen-capture routing.
- `wpctl` replaces Omarchy audio wrappers.
- `playerctl` provides media control.
- `wl-clipboard` supports Yazi, Neovim, Ghostty, and shell workflows.
- Niri's portal stack provides window and monitor screencasting.
- Niri's built-in screenshot actions can replace much of the Omarchy capture wrapper.
- OCR, annotation, and recording should be added only if their workflows remain useful.

## Configuration That Must Not Be Migrated as State

- Omarchy runtime state under `~/.local/state/omarchy`.
- Herdr sockets, logs, release notes, and `session.json`.
- Jujutsu repository state under `~/.config/jj/repos`.
- Browser caches.
- Docker's `/var/lib/docker` directory as a raw file copy.
- Generated Hyprland workspace-layout files.
- Pacman hooks, AUR metadata, and Omarchy update hooks.
