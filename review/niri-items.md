# Niri Review Items

Complete this list from the installed Niri defaults and the current reference
files. Keep each row in the Phase 2 component review record and do not collapse
unrelated decisions into one approval.

## Session and Safety

| ID | Review item | Current reference | Initial recommendation |
| --- | --- | --- | --- |
| `NIRI-SESSION-001` | GDM session entry and `niri-session` environment | GDM is the intended greeter; GNOME remains recovery | Keep Fedora default |
| `NIRI-SESSION-002` | Graphical systemd and D-Bus user session | Omarchy currently supplies session startup | Verify default, then keep the working path |
| `NIRI-SESSION-003` | Default exit/logout behavior | Current workflow returns to the greeter | Verify and keep |
| `NIRI-SESSION-004` | XWayland compatibility | Required for X11-only applications | Install `xwayland-satellite` separately and review |
| `NIRI-SESSION-005` | Default config ownership and update behavior | Current files are Omarchy/user-owned | Keep package defaults separate from user overrides |

## Layout and Appearance

| ID | Review item | Current reference | Initial recommendation |
| --- | --- | --- | --- |
| `NIRI-LAYOUT-001` | Default layout mode | Scrolling layout | Keep Niri default |
| `NIRI-LAYOUT-002` | Gaps | 3 px | Adopt current if default differs |
| `NIRI-LAYOUT-003` | Default column width | 0.50 | Adopt current |
| `NIRI-LAYOUT-004` | Width presets | 0.29, 0.49, 0.69, 0.99 | Adopt current after syntax validation |
| `NIRI-LAYOUT-005` | Focus centering | No forced center in current config | Review default; do not assume |
| `NIRI-LAYOUT-006` | Border width and active gradient | 3 px, green/blue 45-degree gradient | Review visual default before adopting |
| `NIRI-LAYOUT-007` | Focus ring | Current behavior comes from Hyprland border settings | Review Niri default separately |
| `NIRI-LAYOUT-008` | Window corners, blur, animation | Square corners; Omarchy blur enabled | Treat as visual preference, not functional parity |
| `NIRI-LAYOUT-009` | Floating/fullscreen/maximize behavior | Used through current bindings | Verify Niri defaults before adding bindings |
| `NIRI-LAYOUT-010` | Master-layout toggle | Current Hyprland-only behavior | Drop; never recreate with Hyprland tooling |
| `NIRI-LAYOUT-011` | Pseudo/promote/groups | Current Hyprland-specific actions | Drop unless a native Niri design is explicitly approved |

## Outputs and Workspaces

| ID | Review item | Current reference | Initial recommendation |
| --- | --- | --- | --- |
| `NIRI-OUTPUT-001` | Acer output name, mode, position | 3440x1440 near 120 Hz at right | Capture exact Niri output data first |
| `NIRI-OUTPUT-002` | Samsung output name, mode, rotation, position | 1920x1080 near 74.973 Hz, portrait at left | Capture exact Niri output data first |
| `NIRI-OUTPUT-003` | Scale | 1 | Keep default if correct |
| `NIRI-OUTPUT-004` | Workspace 1 assignment | Samsung | Adopt only after per-output behavior is understood |
| `NIRI-OUTPUT-005` | Workspace 2 assignment | Acer | Adopt only after per-output behavior is understood |
| `NIRI-OUTPUT-006` | 10-bit output | Requested in current Hyprland config | Leave driver default unless installed Niri documents support |
| `NIRI-OUTPUT-007` | SDR brightness | Current request is 0.85 | Do not assume an equivalent exists |
| `NIRI-OUTPUT-008` | VRR | Acer requested; currently inactive | Test disabled first, then on demand |
| `NIRI-OUTPUT-009` | Hotplug and suspend/resume | Must preserve both displays | Validate before approval |

## Input and Bindings

| ID | Review item | Current reference | Initial recommendation |
| --- | --- | --- | --- |
| `NIRI-INPUT-001` | Keyboard repeat rate/delay | 40 / 250 ms | Adopt current if Niri exposes both settings |
| `NIRI-INPUT-002` | Pointer acceleration | Flat | Adopt current |
| `NIRI-INPUT-003` | Touchpad scroll factor | 0.4 | Adopt current if supported |
| `NIRI-INPUT-004` | Disable while typing | Enabled | Adopt current |
| `NIRI-INPUT-005` | Three-finger drag | Hyprland `drag_3fg = 1` | Drop initially; no hidden helper |
| `NIRI-BIND-001` | HJKL focus | Super+H/J/K/L | Adopt current intent using native Niri actions |
| `NIRI-BIND-002` | Shift+H/J/K/L movement | Swap/move windows | Review each direction separately |
| `NIRI-BIND-003` | Consume/expel | Super+Slash | Adopt current intent using native Niri actions |
| `NIRI-BIND-004` | Width presets | Super+R and Super+Shift+R | Adopt current intent |
| `NIRI-BIND-005` | Column movement | Shift+Comma/Period | Adopt current intent |
| `NIRI-BIND-006` | Workspace navigation | Super+Comma/Period | Resolve per-output semantics explicitly |
| `NIRI-BIND-007` | Fullscreen/windowed fullscreen | Existing displaced bindings | Review native Niri defaults first |
| `NIRI-BIND-008` | Floating/maximize | Existing displaced bindings | Review native Niri defaults first |
| `NIRI-BIND-009` | Volume/media keys | 2% volume wrapper and media controls | Review with Noctalia installed, not in Niri alone |
| `NIRI-BIND-010` | App launchers | Ghostty/Yazi/music/editor commands | Add only after applications are individually validated |
| `NIRI-BIND-011` | `hyprsunset` autostart | Current Hyprland autostart | Drop; Noctalia owns the night-light decision |

## Approval Rule

The initial recommendations are not approvals. The user and agent must record a
decision for every row, including rows that keep the default. The Niri phase
cannot advance while any item is blank or `BLOCKED`.
