# Fedora and Niri Migration Checklist

This is a staged validation plan, not an instruction to modify the live Omarchy
installation immediately. Stop at any failed acceptance gate and keep the
current disk bootable until the Fedora environment passes the final gate.

For the executable workflow, use [migration-runbook.md](migration-runbook.md).
It requires one component at a time, default capture before overrides, and an
explicit user review gate. The checklist below remains the broader acceptance
and recovery inventory.

## Phase 0: Resolve Open Decisions

- [ ] Decide whether boot-menu snapshot selection is mandatory. If yes, compare
  openSUSE before selecting Fedora.
- [ ] Decide whether hibernation is mandatory. If yes, allocate disk-backed swap
  and test kernel resume before cutover.
- [ ] Decide whether Chromium is still needed after Brave is installed.
- [ ] Decide whether `.local` discovery is used before removing Avahi/mDNS.
- [ ] Accept the Ghostty COPR trust boundary or choose a source-build process.
- [ ] Choose Noctalia beta or a temporary Waybar/fuzzel/mako desktop shell.

## Phase 1: Preserve and Record

- [ ] Confirm Zen and Brave sync state, bookmarks, passwords, extensions, and
  any browser-only credentials.
- [ ] Back up home data to a separate disk and verify a sample restore.
- [ ] Export the package inventory and enabled systemd services for reference.
- [ ] Record `lsblk -f`, `findmnt`, `/etc/fstab`, Btrfs subvolumes, Snapper
  configuration, boot entries, and LUKS UUIDs.
- [ ] Record `hyprctl monitors all`, input devices, audio devices, paired
  Bluetooth devices, NetworkManager connections, firewall rules, and Tailscale
  status.
- [ ] Preserve the source repositories behind the `desktop_omarchy` and
  `lazyvim-custom` symlinks.
- [ ] Remove secrets from any configuration that will enter this repository.
- [ ] Remove or make project-local the accidentally installed global Mise
  `playwright@1.62.1` after confirming no project depends on it.

Acceptance gate: the backup is readable without relying on the current root
filesystem, and the inventory contains enough information to reconnect network
and remote access.

## Phase 2: Rehearse in a VM

- [ ] Install Fedora Workstation 44 in a UEFI VM with LUKS2 and Btrfs.
- [ ] Add Niri and retain GNOME as the recovery session.
- [ ] Verify GDM starts `niri-session`, the graphical systemd environment, and
  the D-Bus user session correctly.
- [ ] Verify `xdg-desktop-portal-gtk`, `xdg-desktop-portal-gnome`, GNOME Keyring,
  Nautilus file chooser, polkit prompts, and `xwayland-satellite`.
- [ ] Install Noctalia and exercise lock, idle, notification, network,
  Bluetooth, audio, launcher, tray, wallpaper, and night-light behavior.
- [ ] Validate a candidate config with `niri validate` before login.
- [ ] Test root snapshots and a documented rollback in the VM, including a
  kernel update that changes `/boot`.
- [ ] Confirm SELinux remains enforcing after all setup steps.

Acceptance gate: the VM can boot after a deliberately reverted root snapshot,
and both the Niri and GNOME sessions remain usable.

## Phase 3: Storage Design

Use Fedora's installer custom storage flow. Keep the initial design simple and
do not attempt bootable GRUB snapshots in the first installation.

| Mount | Purpose | Snapshot relationship |
| --- | --- | --- |
| `/` | Fedora system | Snapper root configuration |
| `/home` | User data | Backed up separately; no automatic timeline snapshots initially |
| `/var/log` | Persistent diagnostics | Nested subvolume excluded from root rollback |
| `/var/lib/docker` | Containers and volumes | Nested subvolume excluded from root rollback |
| `/var/lib/libvirt/images` | VM disks | Nested subvolume excluded from root rollback |
| `/boot` | Fedora kernels and BLS entries | Separate filesystem; not covered by root snapshots |
| `/boot/efi` | UEFI system partition | Separate and not snapshotted |

- [ ] Use LUKS2 encryption around the Btrfs system volume.
- [ ] Use Zstd compression for ordinary Btrfs subvolumes.
- [ ] Size `/boot` for several retained Fedora kernels.
- [ ] If hibernation is required, add disk-backed swap using Fedora's supported
  Btrfs swap-file procedure and record the resume offset.
- [ ] Do not disable Fedora's default zram merely to mimic the current layout.

Acceptance gate: the proposed layout has enough free space, its excluded state
is intentional, and the recovery procedure explicitly accounts for `/boot`.

## Phase 4: Base System

- [ ] Fully update Fedora and reboot before adding third-party repositories.
- [ ] Confirm Secure Boot, GPU acceleration, audio, both monitors, Ethernet or
  Wi-Fi, and USB devices in GNOME first.
- [ ] Enable OpenSSH only after restoring keys and reviewing `sshd_config`.
- [ ] Enable Tailscale and verify both local and tailnet SSH paths.
- [ ] Keep firewalld enabled; reproduce intent rather than translating UFW rules
  mechanically.
- [ ] Install development groups and virtualization support only as required.
- [ ] Install Docker from Docker's official Fedora RPM repository, but start it
  on demand during the initial validation.
- [ ] Verify Docker and libvirt state lives on the intended Btrfs subvolumes.

Acceptance gate: remote recovery access works, firewalld exposes only intended
services, and `getenforce` reports `Enforcing`.

## Phase 5: Desktop and Tools

- [ ] Install Niri 26.04 and Noctalia from Fedora repositories.
- [ ] Install Brave from Brave's official RPM repository.
- [ ] Install Zen from Flathub.
- [ ] Install Ghostty from the reviewed `scottames/ghostty` COPR.
- [ ] Install Yazi, Jujutsu, and Herdr through the existing Mise installation.
- [ ] Install Neovim, tmux, Git, Zsh, `fzf`, `zoxide`, `wl-clipboard`, `playerctl`,
  and the required Yazi preview helpers.
- [ ] Restore only the portable configuration listed in
  `workstation-requirements.md`.
- [ ] Replace Omarchy theme links, wrapper commands, and runtime-state links.
- [ ] Set Zsh as the login shell only after an interactive shell starts cleanly.

Acceptance gate: each retained application starts from a fresh login, receives
updates from its intended channel, and has no broken Omarchy symlink.

## Phase 6: Niri Hardware Validation

- [ ] Obtain exact output names and modes from `niri msg outputs`.
- [ ] Configure the Samsung portrait output at the left and the Acer ultrawide
  at the right without overlapping logical coordinates.
- [ ] Verify the Acer at 3440x1440 near 120 Hz and Samsung at 1920x1080 near
  74.973 Hz.
- [ ] Check the link format chosen by the driver; do not force 10-bit output
  through an undocumented setting.
- [ ] Test VRR on the Acer only, first disabled and then on demand.
- [ ] Verify suspend, wake, lock-before-suspend, DPMS, and monitor hotplug.
- [ ] Verify keyboard repeat, flat acceleration, touchpad scroll factor, and
  disable-while-typing. Accept that three-finger drag is initially absent.

Acceptance gate: ten cold logins and suspend/resume cycles complete without a
black screen, displaced output, unusable input, or missing unlock prompt.

## Phase 7: Workflow Validation

- [ ] Exercise every HJKL focus and movement binding with one and multiple
  windows per column.
- [ ] Exercise consume/expel, width presets, column swaps, named workspaces,
  fullscreen, maximize, floating, and cross-monitor movement.
- [ ] Confirm the per-output workspace model is acceptable in daily use.
- [ ] Confirm Ghostty preserves Shift+Enter and Alt+Shift+Enter CSI-u sequences.
- [ ] Confirm tmux and Herdr receive all shared Alt/Ctrl chords without Niri or
  Noctalia intercepting them.
- [ ] Test Zen and Brave WebRTC screen sharing through the Niri portal.
- [ ] Test screenshots, clipboard image/text transfer, notifications, media
  keys, 2% volume changes, audio-device switching, and Bluetooth reconnection.
- [ ] Test Yazi previews, GUI file chooser, removable media, Git, Jujutsu,
  Docker Compose, SSH agent behavior, and a libvirt LFCS VM.

Acceptance gate: perform normal engineering work for at least one week without
booting the old installation for a missing capability.

## Phase 8: Recovery Validation

- [ ] Configure Snapper for root with number cleanup near five and timeline
  snapshots disabled.
- [ ] Add and test the selected pre-DNF snapshot mechanism.
- [ ] Enable and test a monthly Btrfs scrub timer.
- [ ] Restore an individual file with Btrfs Assistant.
- [ ] Boot Fedora rescue/live media, unlock LUKS, mount the top-level Btrfs
  filesystem, and complete the documented root rollback procedure.
- [ ] Confirm `/boot`, logs, Docker data, VM disks, and home data have the
  expected post-rollback state.

Acceptance gate: recovery succeeds from written instructions without commands
that depend on shell history or the old Omarchy installation.

## Cutover

- [ ] Keep the old installation and its EFI entry intact through the validation
  week when disk space permits.
- [ ] Do not delete old browser profiles or configuration sources during cutover.
- [ ] Remove redundant applications and old package channels only after the
  Fedora replacement has passed its acceptance gate.
- [ ] Re-run the package and service inventory on Fedora and compare it with the
  generic requirements rather than attempting package-for-package parity.
