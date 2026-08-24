# Minimal Linux Port

A distro-neutral specification for a minimal software-engineering workstation.
The target prioritizes maintenance simplicity, fewer background services,
strict necessity, and runtime efficiency without giving up a broad polyglot
development workflow.

## Current Direction

Fedora 44 with Niri is the leading candidate. It keeps a conventional Linux
system for LFCS, networking, system administration, and cloud study while
providing an officially packaged scrolling compositor. The target remains a
generic functionality specification until the migration is tested.

## Current System

- Omarchy 4.0.0 on Arch Linux
- 988 Pacman packages: 196 explicit and 792 dependencies
- 2 foreign packages: `brave-origin-bin` and `zen-browser-bin`
- No orphaned Pacman dependencies
- Mise manages Node, Go, Codex, OpenCode, Pi, and Playwright
- Cargo installs `cargo-modules` and `rustlings`
- No Flatpak, Snap, AppImage, pipx, or uv-managed tools found

## Decision States

- `core`: required for the system, hardware, or primary engineering workflow
- `keep`: intentionally installed and regularly useful
- `on-demand`: install per project or only when needed
- `replace`: retain the capability through a different implementation
- `candidate`: leading target pending migration testing
- `trial`: evaluate with a fallback because stability is not yet established
- `remove`: agreed to be absent from the target configuration
- `undecided`: awaiting review

## Review Method

The review starts with explicitly installed packages and capability groups.
Dependencies follow the retained roots rather than being reviewed as 792
independent choices. Usage evidence is confidence-ranked because the current
installation and available logs are only about nine days old.

See [decisions.md](decisions.md) for the decision log.

## Analysis

- [Generic workstation requirements](workstation-requirements.md)
- [Fedora and Niri migration analysis](fedora-niri-migration.md)
- [Migration checklist](migration-checklist.md)
- [Install-defaults-review runbook](migration-runbook.md)
- [Current configuration snapshot](current-config/)
- [Migration phase status](review/phase-status.md)
