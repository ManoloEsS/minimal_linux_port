# Decision Log

Decisions describe the target configuration. A `remove` decision does not mean
the package or its user data has already been deleted from the current system.

| Date | Category | Software | Decision | Confidence | Rationale |
| --- | --- | --- | --- | --- | --- |
| 2026-08-23 | Browser | `zen-browser-bin` | keep | high | Primary browser, current default, recently active, and provides Firefox-engine coverage. |
| 2026-08-23 | Browser | `chromium` | undecided | medium | Earlier retained for manual testing, but the current stated daily Chromium-family browser is Brave. |
| 2026-08-24 | Browser | `brave-origin-bin` | keep | high | Current stated daily browser and Chromium-engine complement to Zen. This supersedes the earlier removal decision. |
| 2026-08-23 | Development tooling | Mise `playwright@1.62.1` | on-demand | high | Use Playwright as a pinned per-project dependency; remove the accidentally triggered global Mise installation. |
| 2026-08-23 | Terminal | `ghostty` | keep | high | Current default and active terminal; preserves customized tmux and TUI key handling. |
| 2026-08-23 | Terminal | `alacritty` | remove | high | Redundant after selecting Ghostty as the sole terminal. Removing it would save about 8.3 MiB. |
| 2026-08-23 | Terminal | `foot` | remove | high | Redundant after selecting Ghostty as the sole terminal. Removing it would save about 1.0 MiB. |
| 2026-08-23 | AI tooling | Mise `opencode` | keep | high | Actively used global coding agent and running during the inventory. |
| 2026-08-23 | AI tooling | Mise `pi` | keep | high | Frequently used in shell history and intentionally selected as a second global agent. |
| 2026-08-23 | AI tooling | Mise `codex` | remove | high | No direct usage evidence and redundant with the retained coding agents; currently occupies about 309 MiB. |
| 2026-08-23 | AI tooling | `openai-codex-desktop` | remove | high | Use ChatGPT through Zen instead of retaining a 1.25 GiB dedicated desktop package. |
| 2026-08-23 | Editor | `neovim` | core | high | Primary editor with strong shell and process evidence; also required by the selected Omarchy Neovim configuration. |
| 2026-08-23 | Markdown | `glow` | keep | high | Used terminal Markdown renderer that complements Neovim. |
| 2026-08-23 | Markdown | `obsidian` | remove | high | No post-install usage evidence and redundant with the selected Neovim/Glow workflow; removal would reclaim about 358.5 MiB with unique dependencies. |
| 2026-08-23 | Markdown | `typora` | remove | high | No post-install usage evidence and redundant with the selected Neovim/Glow workflow; removal would reclaim about 323.9 MiB. |
| 2026-08-23 | Markdown | `omawrite` | remove | high | Redundant with the selected Neovim/Glow workflow. |
| 2026-08-23 | Service | `tailscale` | keep | high | Heavy current activity and explicit shell usage. |
| 2026-08-23 | Service | OpenSSH server | keep | high | Recent inbound SSH sessions confirm active remote-access use. |
| 2026-08-24 | Service | Docker Engine | on-demand | high | Retain the official Docker RPM stack, but start the service only when required until a tested socket-activation design exists. |
| 2026-08-23 | Service | BlueZ Bluetooth service | keep | high | Two paired devices and active service evidence. |
| 2026-08-24 | Security | `ufw` to `firewalld` | replace | high | Use Fedora's native firewalld and nftables tooling while retaining policy around SSH, Tailscale, and container services. |
| 2026-08-23 | Printing | `cups` and practical print filters | keep | high | Retain basic local printing capability without the full discovery and GUI stack. |
| 2026-08-23 | Printing | `cups-browsed` | remove | high | No configured printers; automatic network-printer discovery is unnecessary. |
| 2026-08-23 | Printing | `cups-pdf` | remove | high | Applications already provide native PDF export and printing. |
| 2026-08-23 | Printing | `system-config-printer` | remove | high | Administer infrequent printer setup through CUPS instead of retaining a dedicated GUI. |
| 2026-08-23 | Network discovery | `avahi` and `nss-mdns` | undecided | low | Need to determine whether `.local` hostnames or Bonjour/mDNS discovery are part of the LAN workflow. |
| 2026-08-23 | Hardware service | `bolt` | keep | high | Intentionally retain Thunderbolt/USB4 device authorization despite no currently enrolled device. |
| 2026-08-23 | Hardware service | `power-profiles-daemon` | keep | high | Intentionally retain selectable power and performance profiles on the current desktop. |
| 2026-08-24 | Distribution | Fedora Workstation 44 | candidate | high | Conventional DNF, systemd, SELinux, NetworkManager, firewalld, and Btrfs administration align with LFCS study; GNOME provides a recovery session during migration. |
| 2026-08-24 | Compositor | Niri 26.04 | candidate | high | Official Fedora package and close native match for the active scrolling-column workflow. |
| 2026-08-24 | Desktop shell | Noctalia v5 | trial | medium | Fedora 44 packages it directly and it covers the Omarchy shell functions, but the current Fedora build is still a beta. |
| 2026-08-24 | Package source | Ghostty COPR | candidate | medium | Ghostty lists `scottames/ghostty` for Fedora, but it remains a third-party community binary rather than an official Fedora package. |
| 2026-08-24 | Package source | Zen Flatpak | candidate | high | Upstream links the Flathub package and Flatpak supplies managed updates on Fedora. |
| 2026-08-24 | Package source | Brave RPM repository | candidate | high | Brave's official Fedora repository is preferred over its Flatpak because Brave documents sandbox caveats for the Flatpak. |
| 2026-08-24 | Package source | Yazi, Jujutsu, and Herdr through Mise | candidate | medium | Reuse an existing tool manager and upstream release artifacts instead of enabling three additional unofficial COPRs. |

## Browser Data Safety

Zen and Brave are currently retained. If Chromium is later removed, verify any
testing profiles and local browser data first. Package removal and profile-data
cleanup remain separate operations.

## Terminal Data Safety

Removing Alacritty and Foot packages should not automatically delete
`~/.config/alacritty` or `~/.config/foot`. Those configurations can be archived
or removed separately after the package transition is verified.
