# Fedora and Niri Migration Analysis

Analysis date: 2026-08-24

## Conclusion

Fedora 44 with Niri is a strong fit for the stated workstation and LFCS goals.
Fedora currently packages Niri 26.04, Snapper, Btrfs Assistant, and Noctalia in
its normal repositories. The current Fedora 44 Noctalia build is
`5.0.0~beta.9`, so it should be treated as a trial component. This avoids the
stale/orphaned Fedora Hyprland path while keeping a conventional system based on
DNF, systemd, SELinux, NetworkManager, firewalld, and standard filesystem
administration.

Niri directly covers most of the current scrolling workflow. The meaningful
losses are the master-layout toggle, pseudo-tiling, Hyprland groups, exact
`promote` behavior, and globally ordered workspaces across monitors. None of
those are essential to the stated daily scrolling workflow.

## Recommended Fedora Starting Point

Start with Fedora Workstation and add Niri as a second session rather than
building from a minimal netinstall immediately.

Reasons:

- GDM can start Niri directly and leaves GNOME as a recovery session.
- The GNOME portal stack, keyring, Nautilus, and polkit integration already exist.
- The fallback GUI requirement is satisfied without assembling a settings stack
  during the first migration.
- The system remains conventional for LFCS study.
- Once the Niri session is proven, unused GNOME applications can be reviewed
  without risking the initial migration.

A minimal Fedora netinstall is a later optimization, not the safest first move.

## Current Hyprland Behavior

The personal compositor configuration is concentrated in:

- `~/.config/hypr/looknfeel.lua`
- `~/.config/hypr/bindings.lua`
- `~/.config/hypr/monitors.lua`
- `~/.config/hypr/input.lua`
- `~/.config/hypr/autostart.lua`

The rest of the effective desktop behavior comes from Omarchy defaults and
should not be translated wholesale.

Current scrolling settings:

```text
default layout: scrolling
default column width: 0.50
width presets: 0.29, 0.49, 0.69, 0.99
gaps: 3 px
border: 3 px
corners: square
```

## Scrolling Mapping

| Current Hyprland behavior | Niri 26.04 action or setting | Result |
| --- | --- | --- |
| `column_width = 0.5` | `default-column-width { proportion 0.5; }` | Direct |
| Widths 0.29/0.49/0.69/0.99 | `preset-column-widths` | Direct |
| `Super+H/L` focus left/right | `focus-column-left/right` | Direct |
| `Super+J/K` focus down/up | `focus-window-down/up` | Direct |
| Shift+H/L horizontal swap | `swap-window-left/right` | Close |
| Shift+J/K vertical swap | `move-window-down/up` | Close |
| `consume_or_expel prev` | `consume-or-expel-window-left` | Direct |
| `colresize +conf` | `switch-preset-column-width` | Direct |
| `colresize -conf` | `switch-preset-column-width-back` | Direct |
| `swapcol l/r` | `move-column-left/right` | Direct, but no edge wrapping |
| Previous/next workspace | `focus-workspace-up/down` | Per-monitor rather than global |
| Real fullscreen | `fullscreen-window` | Direct |
| Client/windowed fullscreen | `toggle-windowed-fullscreen` | Direct |
| Full-width/maximized | `maximize-window-to-edges` | Close |
| Toggle floating | `toggle-window-floating` | Direct |
| `promote` | No exact native action | Requires redesign or IPC script |
| Move focused window left/right | Consume/expel, swap, or move column | Intent must be selected |
| Pseudo window | No equivalent | Drop |
| Master/scrolling workspace toggle | No master layout | Drop |
| Hyprland groups | Niri tabbed columns are related, not identical | Redesign if needed |

Niri is inherently a scrolling compositor. Removing the master-layout controls
will simplify the current binding set substantially.

## Draft Niri Layout and Bindings

This is an analysis draft, not a validated live configuration:

```kdl
layout {
    gaps 3

    default-column-width { proportion 0.5; }
    preset-column-widths {
        proportion 0.29
        proportion 0.49
        proportion 0.69
        proportion 0.99
    }

    center-focused-column "never"

    focus-ring {
        off
    }

    border {
        on
        width 3
        active-gradient from="#33ccffee" to="#00ff99ee" angle=45
    }
}

binds {
    Mod+H { focus-column-left; }
    Mod+J { focus-window-down; }
    Mod+K { focus-window-up; }
    Mod+L { focus-column-right; }

    Mod+Shift+H { swap-window-left; }
    Mod+Shift+J { move-window-down; }
    Mod+Shift+K { move-window-up; }
    Mod+Shift+L { swap-window-right; }

    Mod+Slash { consume-or-expel-window-left; }
    Mod+R { switch-preset-column-width; }
    Mod+Shift+R { switch-preset-column-width-back; }
    Mod+Shift+Comma { move-column-left; }
    Mod+Shift+Period { move-column-right; }

    Mod+Comma { focus-workspace-up; }
    Mod+Period { focus-workspace-down; }

    Mod+F { fullscreen-window; }
    Mod+Ctrl+F { toggle-windowed-fullscreen; }
    Mod+Alt+F { maximize-window-to-edges; }
    Mod+T { toggle-window-floating; }
}
```

The gradient, action, and width syntax above was checked against Niri 26.04
source and documentation. The complete file must still pass `niri validate`
with the installed Fedora build before it replaces the generated default.

## Multi-Monitor Translation

Current outputs reported by Hyprland:

| Connector | Display | Current mode | Logical position |
| --- | --- | --- | --- |
| `DP-1` | Acer ED340CU | 3440x1440 at 119.998 Hz | 0,0 |
| `HDMI-A-1` | Samsung LF24T35 | 1920x1080 at 74.973 Hz, rotated 90 degrees | -1080,0 |

Equivalent relative placement can avoid negative coordinates by shifting both
outputs right:

```kdl
output "Samsung Electric Company LF24T35 HCNR501668" {
    mode "1920x1080@74.973"
    scale 1
    transform "90"
    position x=0 y=0

    // Recommended for the narrow portrait output.
    layout {
        default-column-width { proportion 0.99; }
    }
}

output "Acer Technologies ED340CU J0 54520961D3W01" {
    mode "3440x1440@119.998"
    scale 1
    transform "normal"
    position x=1080 y=0
    focus-at-startup

    // Enable only after `niri msg outputs` confirms support.
    // variable-refresh-rate on-demand=true
}

workspace "1" {
    open-on-output "Samsung Electric Company LF24T35 HCNR501668"
}

workspace "2" {
    open-on-output "Acer Technologies ED340CU J0 54520961D3W01"
}
```

Important differences:

- Niri has an independent vertical workspace strip on each output.
- `focus-workspace-up/down` stays on the focused output instead of traversing a
  global numbered sequence.
- Exact refresh strings must be taken from `niri msg outputs` after installation.
- Current Niri 26.04 has no stable setting equivalent to Hyprland's
  `sdrbrightness = 0.85`.
- Explicit 10-bit link control is documented for a later Niri release. Leave it
  to the driver initially and verify the negotiated format.
- Hyprland has VRR mode configured, but both current outputs report VRR inactive.
  Niri should enable VRR only on the Acer and only after runtime verification.

Using nearly full width on the portrait output is a recommended improvement.
The current global 50% default creates a very narrow portrait column.

## Input Translation

The input settings translate as follows:

- Keyboard repeat rate 40 and delay 250 ms.
- Flat pointer acceleration profile.
- Touchpad scroll factor 0.4.
- Disable touchpad while typing.
- No direct equivalent for Hyprland's three-finger window drag is documented in
  Niri 26.04. Drop it initially rather than hiding an untested gesture helper in
  the migration.

The comment in the current Hyprland file is inaccurate: the active setting
`disable_while_typing = true` disables the touchpad while typing.

## Portable Configurations

| Current configuration | Migration |
| --- | --- |
| `~/.config/ghostty/config` | Copy, then replace optional Omarchy theme include with a static or Noctalia-managed theme |
| `~/.config/tmux/tmux.conf` | Copy unchanged; validate tmux version and CSI-u support |
| `~/.config/herdr/config.toml` | Copy unchanged; install Herdr through Mise |
| Personal Neovim overlay | Copy; remove Omarchy theme-state symlink and retain OSC 52/wl-clipboard logic |
| `~/.config/git/config` | Copy after deciding whether identity belongs in the public repository |
| `~/.config/jj/config.toml` | Copy identity only; do not copy repository state |
| `~/.config/yazi/yazi.toml` | Copy unchanged |
| Browser profiles | Prefer browser sync; do not copy caches |

The live files use symlinks into `desktop_omarchy` and `lazyvim-custom`.
Migration must preserve those source repositories or consolidate the desired
files into this project. Copying `~/.config` alone will leave broken links.

## Omarchy Replacements

| Omarchy behavior | Generic replacement |
| --- | --- |
| Audio volume wrapper | `wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+` or `2%-` |
| Omarchy menu and panels | Noctalia IPC, or fuzzel plus standalone tools |
| Notification controls | Noctalia IPC or `makoctl` |
| Window pop action | Niri floating action and optional window rules |
| Workspace layout toggle | Remove; Niri is always scrolling |
| Monitor scaling wrapper | Static Niri output config or `niri msg output` |
| Screenshot wrapper | Niri built-in screenshot actions |
| Screen sharing picker | Niri plus `xdg-desktop-portal-gnome` |
| Night light | Noctalia night-light service or a Niri-compatible standalone service |
| Theme runtime links | Noctalia templates or static application themes |
| Pacman/AUR updates | DNF, RPM repositories, and any explicitly chosen Flatpaks |

Noctalia conflicts with one current binding example: its documentation assigns
`Mod+Comma` to settings, while the current workflow uses that chord for the
previous workspace. Keep workspace navigation and put Noctalia settings on a
different chord.

## Required Niri Session Components

Niri's current documentation recommends:

- Start through GDM or `niri-session` so graphical systemd and D-Bus services work.
- `xdg-desktop-portal-gtk` for general portal behavior.
- `xdg-desktop-portal-gnome` for screencasting.
- GNOME Keyring for the Secret portal.
- Nautilus for the GNOME portal file chooser, unless the portal mapping is changed.
- A polkit authentication agent.
- `xwayland-satellite` for X11-only applications.

Noctalia can provide the bar, launcher, notifications, control center, lock,
idle handling, wallpaper, night light, and several hardware controls. Fedora 44
packages Noctalia in the default repositories, but the current package is beta.
Keep GDM and a recovery session until it proves reliable.

## Package Channels

Fedora does not currently package Ghostty, Yazi, or Jujutsu in its official
repositories. Use a bounded set of extra channels rather than a separate COPR
for every tool.

| Software | Recommended channel | Reason |
| --- | --- | --- |
| Niri, Noctalia, Snapper, Btrfs Assistant | Fedora repositories | Distribution-built and updated |
| Brave | Brave's official RPM repository | Upstream security updates through DNF; Brave prefers it over Flatpak |
| Zen | Upstream-linked Flathub package `app.zen_browser.zen` | Managed updates and upstream-endorsed Linux package |
| Ghostty | Upstream-listed `scottames/ghostty` COPR | Only practical Fedora-native build; community trust boundary |
| Yazi | `mise use -g yazi` | Reuses existing Mise and upstream release artifacts |
| Jujutsu | `mise use -g jj` | Reuses existing Mise and upstream release artifacts |
| Herdr | `mise use -g herdr` | Installation method documented by Herdr upstream |

This design has three non-Fedora distribution channels: Flathub, Brave's RPM
repository, and the Ghostty COPR. Mise remains the existing user-level developer
tool manager. Review all four explicitly during upgrades and backups.

The installed Mise registry currently resolves Yazi `26.8.15`, Jujutsu
`0.44.0`, and Herdr `0.8.2`; these lookups were verified without installing the
tools.

Rejected defaults:

- Do not use the Terra Ghostty bootstrap because its documented setup begins
  with `--nogpgcheck`.
- Do not use Yazi's Flatpak because upstream documents substantial file-manager
  limitations under the sandbox.
- Do not install the unrelated old `herdr` crate from crates.io.
- Do not use Brave's Flatpak while Brave recommends the native RPM over it for
  Chromium sandbox reasons.

The Ghostty COPR is the weakest package-source decision. Building Ghostty from
source removes the third-party binary trust but adds Zig-version and update
maintenance. Revisit this decision if Fedora gains an official package.

## Btrfs and Snapshots on Fedora

Fedora desktop installations use Btrfs by default, with root and home
subvolumes sharing the same filesystem. Fedora explicitly does not configure
automatic snapshots or rollback, and `/boot` remains separate.

The closest maintainable equivalent to the current Omarchy setup is:

1. Install with LUKS2 encryption and Btrfs.
2. Create root and home subvolumes plus separate subvolumes for logs, Docker,
   and libvirt images.
3. Install Snapper from the Fedora repository.
4. Configure root-only snapshots with number cleanup and a limit near five.
5. Create a pre-upgrade snapshot through a documented DNF wrapper or service.
6. Enable periodic Btrfs scrub.
7. Install Btrfs Assistant for file restore and live-media recovery.
8. Keep home backups separate from snapshots.

Do not initially add GRUB snapshot boot entries. Fedora's separate boot files
and BLS/GRUB integration can diverge from a rolled-back root. Manual rollback
from rescue media is less convenient than the current Limine integration but is
more maintainable than adding an unofficial boot snapshot stack.

If selecting snapshots directly from the boot menu becomes a hard requirement,
Fedora is weaker than the current Omarchy design and openSUSE should be evaluated
before committing to the migration.

## Docker, Git, and Jujutsu

Docker officially supports Fedora 43 and 44 through Docker's RPM repository.
The exact Docker stack remains:

- Docker Engine
- Docker CLI
- containerd
- Buildx plugin
- Compose plugin

For lower idle overhead, do not enable Docker permanently until needed, or add
socket activation only after verifying it against Fedora's Docker packaging.
The Docker group grants root-equivalent daemon access; rootless Docker is worth
evaluating but should not be introduced during the first migration.

Git configuration is directly portable. Jujutsu configuration is portable and
the current candidate is Mise; repository state under `~/.config/jj/repos` is
not portable configuration.

Herdr provides a supported Mise installation path (`mise use -g herdr`), so it
does not require an Omarchy package on Fedora.

## Fedora-Specific Learning Benefits

This target reinforces the administration subjects that NixOS would abstract:

- DNF and RPM repositories.
- systemd services, sockets, timers, and journals.
- NetworkManager with `nmcli` and `nmtui`.
- firewalld and nftables.
- SELinux in enforcing mode.
- Btrfs, mounts, subvolumes, snapshots, and recovery.
- Podman alongside Docker.
- KVM/libvirt for Rocky/Alma and Ubuntu lab systems.

## Sources

- Niri packages: <https://packages.fedoraproject.org/pkgs/niri/niri/>
- Niri getting started: <https://niri-wm.github.io/niri/Getting-Started.html>
- Niri layout: <https://niri-wm.github.io/niri/Configuration%3A-Layout.html>
- Niri bindings: <https://niri-wm.github.io/niri/Configuration%3A-Key-Bindings.html>
- Niri outputs: <https://niri-wm.github.io/niri/Configuration%3A-Outputs.html>
- Niri required software: <https://niri-wm.github.io/niri/Important-Software.html>
- Niri screencasting: <https://niri-wm.github.io/niri/Screencasting.html>
- Fedora Btrfs design: <https://fedoraproject.org/wiki/Changes/BtrfsByDefault>
- Fedora Snapper package: <https://packages.fedoraproject.org/pkgs/snapper/snapper/>
- Fedora Btrfs Assistant package: <https://packages.fedoraproject.org/pkgs/btrfs-assistant/btrfs-assistant/>
- Fedora Noctalia package: <https://packages.fedoraproject.org/pkgs/noctalia/noctalia/>
- Docker Engine on Fedora: <https://docs.docker.com/engine/install/fedora/>
- Noctalia Fedora installation: <https://docs.noctalia.dev/noctalia/getting-started/installation/>
- Noctalia Niri integration: <https://docs.noctalia.dev/noctalia/compositor-settings/niri/>
- Ghostty Fedora packages: <https://ghostty.org/docs/install/binary#fedora>
- Yazi installation: <https://yazi-rs.github.io/docs/installation/>
- Jujutsu installation: <https://jj-vcs.github.io/jj/latest/install-and-setup/>
- Herdr installation: <https://herdr.dev/docs/install/>
- Brave Fedora installation: <https://brave.com/linux/>
- Zen download and Flatpak link: <https://zen-browser.app/download/>
- Mise registry: <https://mise.jdx.dev/registry.html>
