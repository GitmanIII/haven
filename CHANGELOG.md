# Changelog

## Unreleased — 2026-12-28

- Aether palette extraction and Omarchy theme apply: the inspector's new
  `THEME PALETTE` block extracts a 16-color ANSI palette from any display's
  current wallpaper or `Mixed` (equal-weight blend of all displays), previews
  it and applies the user theme `haven` without changing wallpapers. CLI:
  `haven theme [--display NAME|all] [--light] [--preview]`.

## 0.0.1 — 2026-12-28

First public snapshot of Haven, a Wallhaven wallpaper manager for Omarchy
(Hyprland + Quickshell) written in Blood 0.0.25.

- Wallhaven browsing (query, 12 colors, sort, purity, categories, pagination)
  with display-aware constraints (`At least`, `Exact`, `Any`) that mirror every
  Hyprland monitor's effective resolution and orientation.
- Format-true masonry overview and inspector: one shared tile scale for 16:9
  and 9:16 wallpapers (portrait is the landscape tile flipped 90°), real-aspect
  thumbnails, favorites, palette strips, tags and per-display Set/Clear rows.
- Per-display wallpapers through the bundled Quickshell service
  `haven.wallpaper` (`shell-plugin/background/`), cloned from Omarchy's
  `omarchy.background` and keyed serial-first, connector fallback.
- CLI (`haven monitors | search | set | tags`) sharing the same core.
- Favorites, local downloads and All tab merged with dedupe; JSON state under
  `~/.config/haven` and `~/.local/state/haven`.
- Packaging: `assets/haven.svg`, `assets/haven.desktop`, `_tools/install.sh`,
  `_tools/install-plugin.sh`.
- Project notes and architecture: `CONTEXT.md`, `AGENTS.md`, `README.md`,
  `_shared/design/DESIGN.md`, `_shared/contracts/MODEL.md`,
  `_shared/research/*`, `_swarm/*`, `workstreams/*/CONTEXT.md` and check logs.
- Verification: 48 Blood tests, plugin assignment logic test, `_tools/check.sh`,
  `_tools/build.sh`, `links.py` clean, screenshots in `shots/`.
