# Changelog

## 0.0.2 — 2026-12-28

- **Theme palette from Aether** — new inspector `THEME PALETTE` block with a
  16-color OKLab median-cut ANSI palette (Aether normal mode, dark/light),
  `COLORS FROM` chips for `Mixed` (equal-weight blend of every display's
  current wallpaper) or any individual display, and `Apply theme`.
- **Omarchy theme apply** — `Apply theme` writes the Omarchy v4 user theme
  `~/.config/omarchy/themes/haven/colors.toml` (preserving the current
  background image) and runs `OMARCHY_THEME_SKIP_BACKGROUND=1 omarchy theme set
  haven`, so shell/app colors change while wallpapers and display assignments
  stay untouched. Rollback: switch back to any Omarchy theme.
- **CLI** — `haven theme [--display NAME|all] [--light] [--preview]` sharing
  the same extractor and theme writer.
- **Wave-H brand refresh** — new Haven icon (`assets/haven.svg`,
  `assets/haven-512.png`), monochrome marks and dark/light wordmarks, with the
  brand guide in `assets/BRAND.md`; the briefing and screenshots are included.
- **Docs & verification** — recipe/contracts updated (`_shared/research/COLOR.md`,
  `DESIGN.md`, `MODEL.md`), 63 Blood tests (model 3, core 33, shell 16,
  cards 11), plugin assignment test, `_tools/check.sh`, `_tools/build.sh`,
  `links.py` clean, refreshed screenshots including `shots/theme-dp4.png`;
  live theme apply verified and restored.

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
