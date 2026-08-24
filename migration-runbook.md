# Fedora and Niri Migration Runbook

This runbook is designed for an agent and the user to execute together. It is
not permission to modify the current Omarchy installation. Commands that
install packages, enable services, or write system configuration belong in the
Fedora VM or target installation only.

The current reference snapshot is in [`current-config/`](current-config/).
Files there describe the existing behavior; they are not a Fedora
configuration to copy wholesale.

## Non-Negotiable Rules

1. Never install, configure, launch, or depend on Hyprland, `hyprsunset`, or
   another Hyprland component in the Fedora target. `current-config/hypr-reference/`
   is historical source material only.
2. Install one component per phase. A component may be a package, a single
   repository, or one tightly coupled Fedora base layer explicitly named by the
   phase.
3. Start with the component's defaults. Do not copy the current configuration
   before observing the installed default.
4. Capture the installed version, package source, default files, services,
   runtime output, and a minimal default behavior test.
5. Compare the captured defaults with the relevant files under
   `current-config/`. Review each meaningful difference with the user.
6. Do not create a target override until the review record says `APPROVED`.
7. After approval, make the smallest target-specific configuration, validate it
   with the component's own validator, and test the behavior before continuing.
8. If a default or configuration is unclear, stop with `BLOCKED` and ask one
   focused question. Do not silently infer a Hyprland equivalent.
9. Keep GDM and GNOME available as the recovery session until the final cutover
   gate passes.

## Status Model

Use one status from `review/phase-status.md` for every phase:

| Status | Meaning |
| --- | --- |
| `NOT_STARTED` | No package or component action has occurred. |
| `INSTALLED_DEFAULT` | The component is installed and still uses defaults. |
| `CAPTURED` | Version, source, defaults, services, and behavior evidence are recorded. |
| `REVIEW_PENDING` | The comparison is ready for the user and agent to review. |
| `APPROVED` | The reviewed changes are explicitly approved. |
| `CONFIGURED` | Only approved target overrides have been written. |
| `VALIDATED` | Configuration and acceptance tests passed. |
| `BLOCKED` | A failure or unanswered question prevents safe continuation. |

`REVIEW_PENDING` is a stop. The agent must not continue to the next component
or make target customizations until the user approves or rejects the listed
items.

## Standard Phase Protocol

Every installation phase follows this exact sequence. The phase-specific
sections below add the component-specific commands and review items.

### Before Installation

- Confirm the phase is the next `NOT_STARTED` phase.
- Confirm the preceding phase is `VALIDATED`.
- Record the Fedora release, kernel, current user, hostname, boot mode, and
  network status in the phase evidence directory.
- Write the exact install command into the phase record before running it.
- Confirm that the command does not install a Hyprland package or enable a
  Hyprland service.

Suggested evidence commands:

```bash
cat /etc/fedora-release
uname -r
id
bootctl status --no-pager
nmcli general status
```

### Install Defaults

- Install only the named component from the approved source.
- Do not enable optional services or add personal configuration in the same
  step.
- Start the component only as needed to observe its default behavior.
- Preserve the recovery session and existing network access.

Typical Fedora package evidence:

```bash
rpm -q <package>
dnf repoquery --info <package>
rpm -ql <package>
systemctl list-unit-files --type=service --type=socket --type=timer
systemctl --user list-unit-files --type=service --type=socket --type=timer
```

### Capture Defaults

For every file or setting observed, record:

- Source path or command.
- Owner, mode, and whether the file is generated.
- Package or service that owns it.
- Version and package source.
- Whether it is a default, a recommended example, or an active override.
- A SHA-256 hash for text/config files copied into evidence.

Use `rpm -ql` and package documentation to find defaults. If a default is
generated at first launch, capture it after the first launch and label it
`generated-default`; do not treat generated caches or runtime state as portable
configuration.

### Compare and Review

Create a phase record using `review/item-template.md`. Each difference gets a
stable item ID and one decision:

| Decision | Meaning |
| --- | --- |
| `KEEP_DEFAULT` | The Fedora/component default is sufficient. |
| `ADOPT_CURRENT` | Reproduce the current behavior after checking portability. |
| `CHANGE` | Use a deliberately modified behavior with a written reason. |
| `DROP` | Do not carry the current behavior forward. |
| `DEFER` | Leave the default in place and revisit after real use. |
| `BLOCKED` | The behavior or risk cannot be decided yet. |

Review order:

1. Safety and recovery behavior.
2. Login/session startup and service ownership.
3. Hardware and display behavior.
4. Keyboard, pointer, and application bindings.
5. Appearance and convenience settings.
6. Performance and background-service cost.

The agent records the observed default and a recommendation. The user confirms
the decision. A recommendation is not approval.

### Configure and Validate

- Write only the approved changes.
- Keep target configuration in a target-specific directory or documented
  system path; never edit `current-config/` as evidence.
- Run the component's syntax checker before restarting the session or service.
- Test both the changed behavior and the recovery path.
- Update the phase record to `CONFIGURED`, then `VALIDATED` only after the
  acceptance tests pass.
- Commit no package or configuration change to the next phase while this phase
  is `REVIEW_PENDING`, `BLOCKED`, or merely `CONFIGURED`.

## Phase 0: Decisions and Safety

No component is installed in this phase.

Resolve or explicitly defer:

- Fedora Workstation 44 versus a later supported release at execution time.
- Whether boot-menu snapshot selection is mandatory.
- Whether hibernation is mandatory.
- Whether Chromium is needed after Brave is validated.
- Whether `.local`/mDNS discovery is used.
- Ghostty COPR versus a source build.
- Noctalia beta versus a temporary standalone shell.
- Whether the existing global Mise Playwright declaration can be removed after
  checking project manifests.

Required evidence:

- A readable backup on separate storage with a sample restore.
- Browser sync/credential verification for Zen and Brave.
- Current package, service, network, firewall, Tailscale, audio, Bluetooth,
  display, LUKS, Btrfs, and Snapper inventory.
- A review of `current-config/MANIFEST.md` for omitted or sensitive paths.

Gate: the old installation remains bootable and remote recovery access is
documented before disk work begins.

## Phase 1: Fedora Base and Storage

The Fedora installer is the single base-system component for this phase. Do not
install Niri, Noctalia, Ghostty, or third-party repositories yet.

### Default Procedure

- Install Fedora Workstation using UEFI, LUKS2, and Btrfs.
- Keep the Fedora installer defaults unless the approved storage review calls
  for the documented custom subvolumes.
- Boot GNOME first and verify graphics, both displays, audio, networking, USB,
  Secure Boot state, and SELinux.
- Record the installer-created layout before changing it.

### Storage Review

Compare Fedora's default Btrfs layout with the current
`current-config/system/fstab` and `current-config/system/snapper-root`.
Review separately:

- `/`, `/home`, `/var/log`, `/var/lib/docker`, and `/var/lib/libvirt/images`.
- `/boot`, `/boot/efi`, zram, and any disk-backed swap.
- Compression, mount options, free space, and nested subvolume boundaries.
- Snapper root-only scope, number cleanup near five, disabled timeline, and the
  fact that `/boot` is outside root snapshots.
- Manual live/rescue rollback versus boot-menu snapshot selection.

Gate: the layout has enough space, hibernation is either tested or explicitly
deferred, and the written rollback procedure accounts for `/boot`.

## Phase 2: Niri

Install only the Fedora `niri` package, initially version `26.04` if that is
the available supported build. Leave the default configuration unchanged for
the first login.

### Default Capture

Record:

```bash
rpm -q niri
rpm -ql niri
niri --version
niri --help
niri msg outputs
niri msg workspaces
```

Capture the installed example/default KDL path, GDM session entry,
`niri-session` environment behavior, and any user/systemd units. Do not assume
the default file path or syntax from a different Niri version. Use the installed
version as the source of truth.

Start Niri with the default configuration and verify:

- GDM can select Niri and GNOME remains selectable.
- Graphical systemd and D-Bus user services start.
- Both monitors appear and can be used without custom output settings.
- A terminal, file chooser, clipboard, screenshot, and XWayland application
  work with defaults.
- Logout returns to GDM without losing the recovery session.

### Niri Item-by-Item Review

Review every item in `review/niri-items.md` before writing a target config.
Compare the default KDL with:

- `current-config/hypr-reference/looknfeel.lua`: gaps, borders, active gradient,
  square corners, scrolling layout, column width, and width presets.
- `current-config/hypr-reference/bindings.lua`: HJKL focus/movement, consume or
  expel, resizing, column movement, workspace navigation, fullscreen, floating,
  and application launchers.
- `current-config/hypr-reference/monitors.lua`: named outputs, modes, portrait
  rotation, relative placement, workspace assignments, 10-bit request, SDR
  brightness, and VRR.
- `current-config/hypr-reference/input.lua`: repeat rate/delay, flat pointer
  acceleration, touchpad scroll factor, disable-while-typing, and the missing
  three-finger drag equivalent.
- `current-config/hypr-reference/autostart.lua`: explicitly reject the
  `hyprsunset` autostart and decide the Noctalia night-light behavior in its own
  phase.

For outputs, use exact runtime values from `niri msg outputs`. Do not copy the
Hyprland `sdrbrightness = 0.85` or force 10-bit output unless the installed Niri
build documents and validates those settings. Test VRR on the Acer only after
the default session is stable.

### Approved Niri Configuration

Only after review approval, create a minimal target configuration containing
the approved layout, inputs, outputs, workspaces, and bindings. Validate it
before login:

```bash
niri validate -c ~/.config/niri/config.kdl
```

Then test ten cold logins, output hotplug, lock/unlock, and suspend/resume
before marking the phase `VALIDATED`.

## Phase 3: Session Support Components

Install and review each item below as its own sub-phase. Do not bundle them:

1. `xdg-desktop-portal-gtk`
2. `xdg-desktop-portal-gnome`
3. GNOME Keyring
4. A polkit authentication agent
5. `xwayland-satellite`

For each component, capture package ownership, systemd user behavior, portal
selection, and default behavior. Review screencasting, file chooser, Secret
Service, polkit prompts, and X11 application compatibility. The Niri phase
cannot be considered validated until these defaults work without Hyprland
helpers.

## Phase 4: Noctalia v5

Install only Noctalia from Fedora's package source. Treat Fedora's
`5.0.0~beta.9` package as a trial and keep GDM/GNOME available.

### Default Capture and Test

Record package version, installed files, user units, default config paths, IPC
commands, and the default behavior of:

- Bar and workspaces.
- Launcher and application discovery.
- Notifications and dismissal.
- Lock screen and idle timeout.
- Suspend/power actions.
- Audio and network controls.
- Bluetooth and tray behavior.
- Wallpaper and night light.
- Screenshot and screen-sharing integration.

Compare the defaults with `current-config/omarchy/shell.json`. Review the
current 300-second lock and 150-second screensaver values, widget list, clock
format, and workspace presentation individually. Do not transfer the
`hyprsunset` schedule. Approve a Noctalia gamma/night-light configuration only
after verifying it on both outputs.

Gate: lock, unlock, idle, notification, audio, network, Bluetooth, night light,
and recovery to GDM all work without a Hyprland process.

## Phase 5: Ghostty

Install Ghostty from the approved source, currently the `scottames/ghostty`
COPR candidate, as the only terminal component in this phase.

Capture package source/version, default config search paths, default font,
padding, cursor, shell integration, clipboard, CSI-u, and Wayland behavior.
Compare with `current-config/ghostty/config` item by item:

- JetBrainsMono Nerd Font and size 12.
- Padding, opacity, cursor, and close behavior.
- Shift+Enter and Alt+Shift+Enter CSI-u sequences.
- Clipboard bindings and mouse scrolling.
- Dynamic Omarchy theme include, which must be replaced or deliberately
  deferred rather than left as a broken runtime link.

Validate the resulting config with Ghostty's installed diagnostics and test
tmux, Neovim, and remote SSH terminals before continuing.

## Phase 6: Shell and Terminal Workflow

Each item is a separate sub-phase:

1. Bash baseline and environment bootstrap.
2. Zsh, only if still approved after reviewing the actual Bash baseline.
3. tmux.
4. Herdr.
5. Yazi.
6. Neovim.

Start every component with its defaults, then compare respectively with
`current-config/shell/bashrc`, `tmux/tmux.conf`, `herdr/config.toml`,
`yazi/yazi.toml`, and `nvim/`. Preserve behavior only after confirming that it
does not depend on Omarchy paths, Hyprland IPC, generated theme state, or a
missing helper. Keep Git/Jujutsu identity separate from public configuration if
the project will be published.

For tmux and Herdr, test the shared prefix and every Alt/Ctrl chord in both
directions. For Neovim, use `nvim/SOURCE-MAP.md`, materialize the approved theme
source, and verify OSC 52/wl-clipboard behavior without copying plugin caches.

## Phase 7: Browsers and Developer Tools

Install and review each component separately:

1. Brave from the official RPM repository.
2. Zen from `app.zen_browser.zen` on Flathub.
3. Neovim dependencies and preview helpers not already present.
4. Jujutsu through Mise.
5. Herdr through Mise if not already installed in Phase 6.
6. Yazi through Mise if not already installed in Phase 6.
7. Other approved language/runtime tools from the Mise declaration.

For each tool, record the exact version and update source. Restore browser data
through sync or an explicit export, never by copying profiles or caches. Make
Playwright project-local and remove the accidental global declaration only
after project manifests have been checked.

## Phase 8: Network, Remote Access, and Services

Install and validate these one at a time, in this order:

1. OpenSSH server.
2. Tailscale.
3. firewalld policy.
4. Bluetooth/BlueZ.
5. CUPS and only the required print filters.
6. Docker's official Fedora RPM stack, initially on demand.
7. KVM/libvirt and the LFCS lab VM.
8. Voxtype and its user service, if still approved.

For each service capture default enablement, listening sockets, user/system
units, journal behavior, permissions, and resource cost. Reproduce firewall
intent in firewalld rather than translating UFW commands mechanically. Keep
Docker disabled until its subvolume, root/rootless decision, and Compose test
are approved. Verify both local and Tailscale SSH recovery before any firewall
cleanup.

## Phase 9: Recovery and Cutover

Install Snapper and Btrfs Assistant one at a time, observing Fedora defaults
before applying the approved root-only policy. Then separately implement and
test:

- Pre-DNF snapshot creation.
- Number cleanup near five.
- Disabled timeline snapshots.
- Monthly Btrfs scrub.
- Individual-file restore.
- LUKS unlock and live-media root rollback.
- `/boot`, home, logs, Docker, and libvirt state after rollback.

The old installation and EFI entry remain intact through at least one week of
normal engineering work. Final cutover requires all prior phases to be
`VALIDATED`, recovery to succeed from written instructions, and no daily task
to require the old desktop.

## Evidence Layout

Keep generated evidence outside `current-config/`, using one directory per
phase:

```text
evidence/
  phase-00-decisions/
  phase-01-fedora-base/
  phase-02-niri/
  phase-03-session-support/
  phase-04-noctalia/
  phase-05-ghostty/
  phase-06-workflow/
  phase-07-tools/
  phase-08-services/
  phase-09-recovery/
```

Each directory should contain the phase record, installed-version output,
default-file inventory, hashes, comparison notes, test results, and any failure
logs. Do not put tokens, browser databases, private keys, or raw runtime state
in evidence.
