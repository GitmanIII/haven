# Changelog

## Unreleased

- **Saved Haven themes under Favorites** — applying a palette now saves it as
  a Haven-owned theme folder `~/.config/haven/themes/theme-NNN/` (`theme.json`
  with id/name/light/16 colors + generated `colors.toml`); identical
  palettes/modes reuse the existing folder, otherwise themes are auto-named
  `Theme 1`, `Theme 2`, …. The Favorites tab shows a `SAVED THEMES` section
  (16-swatch preview + `Apply`/`Active` badge; clicking re-applies with the
  Haven overlay helper and updates the active id). Converted the existing
  current palette into `theme-001` and removed the old single
  `~/.config/haven/theme/` file. Status/CLI copy is `Theme applied — Theme N`.
- **`~/Pictures/Haven` for downloads** — default wallpaper directory changed
  from `~/Pictures/Wallhaven` to `~/Pictures/Haven`; moved the existing folder
  and updated live assignment paths.
- **Local images out of Wallpapers** — removed the `Local` tab; local library
  downloads are no longer merged into `All`/Wallpapers and never labeled
  `Local` (still stored for `is_local`, downloaded state and palette paths;
  favorited local items show only via Favorites).
- **Resolution control de-duplicated** — removed the redundant
  `Resolution At least Exact Any` segmented control from the display strip;
  the filter-bar `Resolution` chip remains the single mode selector.
- **Tests/docs** — 72 Blood tests (core saved-theme folders/load/dedupe/active detection + apply_theme/apply_saved_theme helper invocation + new default output dir; shell saved-theme lifecycle/scene, local tab/count removals), DESIGN/MODEL/README/CONTEXT/COLOR/OMARCHY updated; live
  screenshots checked (Wallpapers without Local, Favorites with Theme 1
  Active, no display-strip Resolution control).

- **Haven no longer registers a theme in Omarchy** — `Apply theme` /
  `haven theme` now writes Haven-owned `~/.config/haven/theme/colors.toml` and
  applies it as a palette overlay on the active Omarchy runtime theme through
  the installed helper `~/.local/lib/haven/haven-theme-apply`. No
  `~/.config/omarchy/themes/haven` user theme is created, nothing is added to
  Omarchy's theme picker, and the Omarchy `theme.name`, selected background,
  and stock theme files stay untouched. Selecting any Omarchy theme or
  `omarchy theme refresh` clears the overlay. Status is now
  `Haven palette applied`; the helper releases the Omarchy theme lock before
  app retints. Restored the previous Tokyo Night / Liftoff theme and removed
  the generated `haven` user theme and stale picker preview.
- **Check** — `_tools/check.sh`, `_tools/test.sh` 69/69, `_tools/build.sh`,
  `links.py` clean; live CLI apply verified without creating an Omarchy theme
  and restored Tokyo Night colors + Liftoff background afterwards.

## 0.0.3 — 2026-12-28

- **Apply theme applies chosen wallpapers** — clicking `Apply theme` now first
  sets every display's pending chosen wallpaper (download if needed, write
  assignments, refresh the per-display service), leaving displays without a
  pending choice untouched, then writes/applies the new user theme with
  `OMARCHY_THEME_SKIP_BACKGROUND=1` so both wallpapers and theme land together.
  The busy state runs until both finish; partial failures report readable
  theme/wallpaper errors, and the palette source re-keys after picks become
  Local downloads.
- **Single-display Set never overwrites the other display** — `apply_display`
  now requires the per-display background service (`haven.wallpaper`); without
  it, `Set for DP-4` / `haven set <id> --display DP-4` fails with
  `Per-display service isn't installed — can't set DP-4 without changing the
  other display.` instead of calling global `omarchy theme bg set`. The
  `haven.wallpaper` plugin was reinstalled/re-enabled and verified live for
  independent wallpapers on both displays, with a cache-buster reload so
  in-place theme swaps cannot leave an unassigned screen stale or black.
- **Tests/docs** — 69 Blood tests (core +1: single-display plan/no fallback and
  preserving the other display's assignment; shell +1: Apply-theme pending
  picks order/omission and success/partial/theme-failure statuses + busy
  lifecycle); DESIGN/MODEL/README/OMARCHY updated; plugin validate/qmllint +
  assignment-logic test clean; live plugin/theme/Set/Clear verified.
- **Load more survives display switches** — each display target (and
  `All displays`) remembers its last loaded search pages for the current
  query, so switching monitors and back restores pages added with `Load more`
  and reselects that display's pending choice (including choices picked from a
  later page). Paging appends now dedupe by id, a fresh query cancels any
  pending append, and `Refresh` clears the target memory.
- **No more greyed-out cards after loading many pages** — thumbnails are now a
  bounded working set around the results scroll viewport (plus the selected
  wallpaper and assigned display wallpapers). Images scrolled out of range are
  released from the GPU with `Window.release_image` and re-decoded on return,
  keeping Haven well under the UI host's 256-image table instead of running
  out of slots after ~10 pages.
- **Theme mixer pending picks** — clicking a card while a display is the target
  remembers it as that display's pending choice without downloading or applying
  it. The display chip shows the pending id in accent, switching displays
  reselects each display's choice, and `Mixed` / per-display `THEME PALETTE`
  sources now blend chosen wallpapers (format-true thumbnail until Local, full
  file once downloaded) so picking HDMI-A-2's wallpaper and then DP-4's mixes
  both palettes before either is applied. Choosing a card for `All displays`
  does not create a per-display choice; applying and clearing keep choices in
  sync.
- **New user theme save** — `Apply theme` / `haven theme` writes only a new
  user Omarchy theme at `~/.config/omarchy/themes/haven` (never stock
  `/usr/share/omarchy/themes/*`) and reports `Saved new theme — haven`.
- **Tests/docs** — 64 Blood tests (shell +1: pending choices, Mixed/Display
  paths, reselection, fallback), core test asserts stock theme dirs untouched;
  DESIGN/MODEL/README updated.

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
