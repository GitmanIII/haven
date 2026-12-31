pass

> **Current snapshot (latest first, rounds are appended below as a log):**
> Release 0.0.4 + Round 23 — 95/95 tests pass, `_tools/check.sh` clean,
> `python3 -I _tools/links.py` 0 broken. Round 20: per-display wallpapers
> survive reboot with an animated Omarchy theme background — the plugin keeps
> Omarchy's background link on a still copy (`shadow-policy.sh`,
> `~/.local/state/haven/background/`) while assignments exist and restores it
> when cleared / on return to stock; user reboot confirmed. Installed.
> Round 19 — 90/90 tests pass, `_tools/check.sh` clean,
> `python3 -I _tools/links.py` 0 broken. Favorites removed: rail
> Wallpapers/Themes only, no heart buttons, no tab strip, no favorites.json;
> single Wallpapers feed (live text filter + Enter search). Installed; shots
> refreshed (`browse`, `target-dp4`, `target-dp4-exact`, `target-hdmi`,
> `theme-dp4`, `themes`) — verified no rail Favorites, no tab strip, no heart
> overlays/buttons.
> Round 18 — 91/91 tests pass, `_tools/check.sh` clean,
> `python3 -I _tools/links.py` 0 broken. Startup shows the right scale from
> the first frame: search/detail/thumbnail curl jobs run detached
> (`haven.core.net.start_get`/`poll_get`) and are polled from the 40 ms tick;
> `App.viewport_synced` gates the shell to a flat `boot` row in
> `theme.boot_bg()` until the compositor's real window size is seen, then the
> between-turns viewport check invalidates. Frame capture: flat boot frame
> ~0.8 s, wide skeleton ~1.9 s, results + thumbnails ~2.3 s, full ~2.8 s; the
> user's recording showed the old 1440×900-in-tiled-window flash at ~4.3 s.
> Round 17 — 88/88 tests pass, `_tools/check.sh` clean,
> `python3 -I _tools/links.py` 0 broken. Haven's logo follows the active
> theme: Omarchy icon-set overlays
> (`~/.config/omarchy/icons/{papercraft,arcade}/haven.svg.tpl`,
> `original/haven.svg`) draw the H in theme colors (dock/window icon via
> `omarchy-theme-set-icons` + hicolor link, redrawn on every palette apply);
> the in-app rail tile gradients from the active saved theme palette (ANSI
> 12 → 13). Screenshots: `shots/dock-themed.png`,
> `shots/brand-follows-theme.png`. Round 16 — 86/86 tests pass, `_tools/check.sh` clean,
> `python3 -I _tools/links.py` 0 broken. With the per-display service off
> (Omarchy defaults active), `Apply theme` with pending display picks and
> `Apply` on saved themes with wallpapers re-enable `haven.wallpaper` first
> (`haven.core.mode.enable_haven_wallpapers`), then apply — no more
> `Per-display service isn't installed` failures or stale snapshots. The Themes
> OMARCHY card inactive state has an `Enable Haven per-display wallpapers`
> button (`enable_haven`). Screenshots: `shots/themes-default.png`,
> `shots/themes-omarchy-enable.png`, `shots/themes-apply-autoenabled.png`,
> `shots/walls-apply-theme-autoenabled.png`. Round 15 — 84/84 tests pass, `_tools/check.sh` clean,
> `python3 -I _tools/links.py` 0 broken. Saved Haven themes snapshot the
> current per-display wallpapers (`wallpapers` in `theme.json`) when saved and
> `Apply` restores both palette and wallpapers (`✓ Theme applied — <name> ·
> wallpapers restored`; `· wallpapers saved (per-display service is off)` when
> the service is off; legacy palette-only themes leave wallpapers untouched);
> theme rows show `16 colors · Dark · <n> wallpapers`. Screenshots:
> `shots/themes-wallpapers.png`, `shots/themes-wallpapers-restored.png`,
> `shots/themes-wallpapers-service-off.png`. Round 14 — 81/81 tests pass, `_tools/check.sh` clean,
> `python3 -I _tools/links.py` 0 broken. Themes has an **OMARCHY** card with
> **Return to default Omarchy** (disables `haven.wallpaper`, re-enables
> `omarchy.background`, clears the Haven palette overlay via
> `omarchy theme refresh`; only Omarchy's own commands, no shell/menu/picker
> edits; leaves app/saved themes/downloads; card reports `Omarchy defaults are
> active` + re-enable command when the service is off). Screenshots:
> `shots/themes.png`, `shots/themes-omarchy-active.png`,
> `shots/themes-default.png`. Round 13 — 77/77 tests pass, `_tools/check.sh` clean,
> `python3 -I _tools/links.py` 0 broken, plugin assignment test 19 assertions.
> Black desktop after built-in Omarchy theme/wallpaper actions fixed at root
> cause (`pruneNativeSizes` dropped assigned native sizes; plugin now retains/
> re-probes assigned paths and helper refreshes background service); Omarchy's
> own theme/wallpaper manager remains intact; `_tools/uninstall.sh` restores
> stock defaults. Saved Haven themes live under `~/.config/haven/themes/<id>/`
> in a separate **Themes** rail tab (Apply/Active + Delete), with an optional
> `THEME NAME` field in the inspector (CLI `--name`); target switches
> automatically query/restore that monitor's wallpapers, while selecting/
> applying keeps the loaded page and exact scroll offset.
> Favorites is favorite wallpapers only; downloads default to `~/Pictures/Haven`;
> local images stay out of Wallpapers; the duplicate display-strip Resolution
> control is gone. Active Omarchy theme Tokyo Night + Liftoff; plugin
> `haven.wallpaper` installed/enabled. Screenshots: `shots/browse.png`,
> `shots/favorites.png`, `shots/themes.png`, `shots/theme-dp4.png`,
> `shots/target-dp4.png`, `shots/target-dp4-exact.png`, `shots/target-hdmi.png`.
> The original round-1 sections below mention the since-removed Displays view
> and 47 tests; the follow-up rounds supersede them (round 1: rail nav + no
> Displays view + format-true masonry; round 2: format-true thumbnails;
> round 3: one tile scale for 16:9/9:16, flipped; round 4: Aether theme palette
> extraction + Omarchy theme apply; round 6: theme mixer pending picks;
> round 7: per-target Load more memory + bounded GPU thumbnail working set;
> round 8: Apply theme applies pending wallpapers + per-display Set never
> global-fallbacks + plugin live; round 9: Haven palette overlay without an
> Omarchy theme entry; round 10: saved Haven theme folders + Haven downloads
> folder + local images out of Wallpapers + deduped Resolution control;
> round 11: separate Themes rail tab, theme naming + delete;
> round 12: target switch auto-queries/restores per monitor, selecting keeps
> page/scroll; round 13: plugin native-size prune black-screen fix + uninstall
> script + Omarchy update/rollback notes).

# 04_integration check — assemble, verify, package, document

Checked 2026-12-27 by the lead from `/home/emil/haven`, all Blood commands
through `_tools/*`.

## Gate

| Check | Result |
|---|---|
| `_tools/check.sh` | `ok: check` |
| `_tools/test.sh` | 47 picked, 47 passed, 0 failed, 0 refused (model 3, core 22, shell 10, cards 12) |
| `_tools/build.sh` | `ok: built haven.main -> bin/haven` (3.0 MB) |
| `python3 -I _tools/links.py` | 16 files, 27 links and inputs, 0 broken |
| `omarchy plugin validate shell-plugin/background` | exit 0 |
| `_tools/install-plugin.sh` (validate + qmllint via temp `qs` import dir + copy) | clean, no shell touch |
| `node shell-plugin/assignment_logic_test.mjs` | `ok assignment logic: 14 assertions` |
| `bin/haven` under `env -u LD_LIBRARY_PATH` | works: rpath embedded by `_tools/wgpu-cc` → `~/.local/wgpu-native/lib` |

## Integrated screenshots (inspected by the lead)

- `shots/browse.png` — Wallpapers view: rail with brand + Wallpapers/Displays/
  Favorites; top bar "Wallpapers · 24 shown · 50,738 on Wallhaven", tabs All 24 /
  Wallhaven 24 / Local 0 / Favorites 0, search with canvas magnifier; display
  strip All displays / HDMI-A-2 3840×2160 / DP-4 1440×2560 + At least·Exact·Any;
  12 color swatches, Resolution/All displays ≥ 1440×2160, Sort Latest, Purity
  SFW, Categories All, S/M/L; 3-column grid with fitted real thumbnails, heart
  buttons, 8-segment palette strips, selected accent card; inspector with
  preview, `6lglqw`, `3840 × 2160 · SFW · General · 11.9 MB · PNG`, 4×2 palette,
  `❯ haven set 6lglqw --display all` + `✓ per-display service active`, Set for
  all displays / Download only / Open page, HDMI-A-2 + DP-4 rows with Set, tags.
- `shots/displays.png` (`LOOK_ENV='HAVEN_VIEW=displays'`) — Displays view: map
  card with HDMI-A-2 landscape and DP-4 portrait drawn to Hyprland logical
  positions/scale, two-line scrim labels, manage rows with model names and
  Browse wallpapers buttons, hint line.
- `shots/target-dp4.png` (`LOOK_ENV='HAVEN_TARGET=2'`) — DP-4 selected: chip
  active, `Resolution DP-4 ≥ 1440×2560`, subtitle `24 shown · 2,583 on
  Wallhaven`, grid shows portrait 9:16 wallpapers fitted in cards, inspector
  `Set for DP-4`, `❯ haven set d8mgjj --display DP-4`, `✓ per-display service
  active`, DP-4/HDMI rows.
- `shots/ui-cards-{wallpapers,displays,states}.png` — component previews
  (incl. skeleton + empty state) from 03_ui_cards; `shots/shell-check*.png`
  from 02_ui_shell.

## CLI (live Wallhaven + Hyprland)

- `haven monitors` →
  `HDMI-A-2  3840×2160  landscape  -` and `DP-4  1440×2560  portrait  -`
  (DP-4 raw 2560×1440, transform 3 → swapped, portrait).
- `haven search mountains --display 1 --limit 3` → 16:9 ≥3840×2160 results
  (`pov9v3 5669×3189`, `mlv3r8 4802×2701`, `8g63wk 5803×3264`).
- `haven search --display all --exact --limit 3` → native for either display
  (`6lglqw 3840×2160`, `21wypm 3840×2160`, `mlv3k9 3840×2160`).
- `haven search mountains --display 2 --limit 2` → portrait results
  (`6lemdw 3240×5760`, `3qrj7v 1440×2560`).
- `haven tags 6lglqw` → 8 tag names (`Red Dead Redemption 2`, `canoes`, …).

## Live per-display plugin verification (and restore)

1. `_tools/install-plugin.sh --enable` installed and enabled `haven.wallpaper`
   at `~/.config/omarchy/plugins/haven.wallpaper`; `omarchy plugin list` showed
   `omarchy.background disabled`, `haven.wallpaper enabled`;
   `omarchy-shell background assignments` → `{"version":1,"displays":{}}`.
   (Final id `haven.wallpaper`; `keepLoaded` removed; install script disables
   other `clonedFrom: omarchy.background` services and runs `shell reloadPlugins`
   so fresh service code owns the `background` target — see OMARCHY.md.)
2. `~/.local/bin/haven set 6lglqw --display HDMI-A-2` → `Set on HDMI-A-2 —
   /home/emil/Pictures/Wallhaven/6lglqw.png` (12.4 MB PNG downloaded).
   `haven set d8mgjj --display DP-4` → `Set on DP-4 —
   /home/emil/Pictures/Wallhaven/d8mgjj.jpg` (1.1 MB).
   `~/.config/haven/backgrounds.json` and `omarchy-shell background
   assignments` held both serial keys (`LG Electronics:LG ULTRAGEAR+:502NTNH45639`
   / `LG Electronics:LG ULTRAGEAR:010NTQDHH228`) and both connector keys
   (`HDMI-A-2`, `DP-4`); `haven monitors` listed `6lglqw` / `d8mgjj`.
3. `grim` desktop capture confirmed both screens rendered their own wallpaper
   simultaneously (lake/canoe 6lglqw around windows on HDMI-A-2; portrait
   d8mgjj behind windows on DP-4), including from a fresh `haven.wallpaper`
   instance after `shell reloadPlugins`.
4. Restored the user's desktop: emptied `backgrounds.json`, ran
   `omarchy theme bg set ~/.local/state/omarchy/current/theme/backgrounds/0-liftoff.webp`
   and `omarchy-shell -q background refresh`; `grim` showed Liftoff on both
   displays again and `assignments` was `{"version":1,"displays":{}}`. Removed
   test artifacts (`~/.config/haven`, `~/.local/state/haven`, `~/.cache/haven`,
   `~/Pictures/Wallhaven`, temp plugin copies/backups).
5. `haven.wallpaper` remains installed and enabled (stock behavior when no
   assignments); `omarchy.background` is disabled. Rollback documented in the
   README: `omarchy plugin disable haven.wallpaper && omarchy plugin enable
   omarchy.background`.

## Packaging

- `_tools/install.sh` installed `~/.local/bin/haven`, the hicolor icon
  `haven.svg`, and `~/.local/share/applications/haven.desktop` (absolute Exec).
  `~/.local/bin/haven monitors` runs cleanly without `LD_LIBRARY_PATH`.
- `README.md`: features, run/build/install, per-display plugin + rollback, owned
  files, dev/ICM map, checks, limits, credits.
- `main.blood`: args → `haven.core.cli.main`, no args → `haven.ui.runtime.main`.

## Known limits / notes

- GUI pointer interactions (typing a search, clicking Set in the inspector,
  Load more, tabs) are covered by headless `Scene` tests and state tests; the
  live apply proof used the CLI, which calls the same `core.apply` functions the
  GUI update path calls. The desktop was left on the original theme background
  with no Haven state, so screenshots show 0 assigned.
- Full wallpaper downloads run synchronously in the UI turn after a painted
  busy state (no crash, just a short pause on slow links).
- Palette previews are Wallhaven `colors` padded to 8 tones; no theme extraction.
- NSFW results need `WALLHAVEN_API_KEY` or `api_key` in `~/.config/haven/config.json`.
- Thumbnails are Wallhaven's `large` (432×243), used for cards and inspector.

---

## Follow-up round (2026-12-27, live bug fixes from the user)

Reported after the first live launch:
1. On Favorites you could not switch back to Wallpapers directly via the rail
   (only via Displays → Wallpapers).
2. Favorites → Displays → Wallpapers landed on the Favorites tab instead of All.
3. The Displays view/rail item is redundant — removed. Wallpapers in the
   overview must show their real format (e.g. 1440p portrait for DP-4 as tall
   portrait cards, not a portrait strip boxed inside a landscape card).

Changes:
- `src/ui/msg.blood`: `Nav { Wallpapers, Favorites }` (no `Displays`), removed
  `Msg.BrowseDisplay`.
- `src/ui/state.blood`: removed `show_displays` and `display_vms`; added
  `App.nav(nav)` — `Nav.Wallpapers` always calls `set_tab(All)`,
  `Nav.Favorites` calls `set_tab(Favorites)`; subtitle no longer has a Displays
  branch.
- `src/ui/runtime.blood`: `.Nav(nav)` → `App.nav(nav)`; removed `HAVEN_VIEW`
  hook and the `.BrowseDisplay` branch; `.ClearDisplay` stays.
- `src/ui/widgets.blood` + `src/ui/shell.blood`: rail has only Wallpapers and
  Favorites; top bar always shows tabs + search; removed `displays_view`.
- Deleted `src/ui/display_map.blood` and `haven.ui.vm.DisplayVm`.
- `src/ui/inspector.blood`: a display row whose wallpaper is current shows a
  success dot by the name and (when not busy) a `Clear` button emitting
  `Msg.ClearDisplay(display_index)` — clearing stays possible without the
  Displays view.
- `src/ui/cards.blood`: `grid` is now a format-true masonry — `cols`
  top-aligned columns dealt round-robin (`col = i % cols`, slot = `i / cols`);
  image box height = `max(96, (card_w - 16) * clamp(h / w, 0.45, 1.85))`
  (fallback 0.5625 when dims are 0), with fitted image. Landscape 16:9 cards
  are short; 9:16 portrait cards are tall. `image_height` exported.
- Tests: `tests/ui_cards_tests.blood` updated — masonry/format tests (landscape
  vs portrait image-box heights, column stacking, 2-column variant), inspector
  Clear test, display-map tests removed. `tests/ui_shell_tests.blood` — new
  rail-navigation state test and a headless Scene test that draws
  `rail` + `top_bar`, clicks `nav_favorites`, `tab_favorites` and
  `nav_wallpapers` (Activate and pointer path) and asserts Favorites →
  Wallpapers lands on All and no `nav_displays` exists.
- Docs updated: `_shared/design/DESIGN.md`, `_shared/contracts/MODEL.md`,
  `README.md`, root `CONTEXT.md`, `_shared/research/BLOOD.md`, workstream
  contracts/checks; `shots/displays.png` deleted.

Evidence:
- `_tools/check.sh` → `ok: check`
- `_tools/test.sh` → 46 picked, 46 passed, 0 failed, 0 refused (model 3,
  core 22, shell 12, cards 9)
- `_tools/build.sh` → ok; `python3 -I _tools/links.py` → 0 broken
- New screenshots inspected: `shots/target-dp4.png` (DP-4 target: three columns
  of tall portrait cards, 1519×2709 etc., inspector `Set for DP-4` / `Clear`
  logic), `shots/browse.png` (All displays: landscape 16:9 cards in short
  masonry columns, rail has only Wallpapers + Favorites), `shots/target-hdmi.png`
  (HDMI-A-2 target: landscape cards, `Set for HDMI-A-2`).
- Reinstalled `~/.local/bin/haven` via `_tools/install.sh` and relaunched the
  live window (replacing the old process).

---

## Follow-up round 2 (2026-12-27, format-true thumbnails)

Reported after the masonry fix: with DP-4 = 1440×2560 in Exact mode the cards
showed zoomed/cropped artwork even though each wallpaper's resolution equals
the monitor — "choosing a resolution should be same as monitor or higher, but
keep format (9:16)".

Cause: Wallhaven's `thumbs.large` is always 432×243 (16:9 **centre crop**), so
portrait/other-format wallpapers (and even exact 16:9→card fitting) were
stretched/cropped inside the tall format-true card boxes. Verified with
`w5wp8q` (1440×2560): `lg` 432×243 = cropped torso, `orig` 168×300 = whole
figure; `small` is 300×200 (3:2 crop).

Fix:
- `src/core/apply.blood`: added `uses_wide_thumb(w)` (exact 16:9 landscape
  only: `w*9 == h*16`, dims > 0) and `thumb_url(w)` — `thumbs.large` for exact
  16:9 landscape (uncropped, 432×243), otherwise `thumbs.original`
  (format-preserving whole image, max side 300; fallbacks as needed).
  `fetch_thumb` downloads `thumb_url(w)`; `thumb_path(id)` is now
  `~/.cache/haven/thumbs/<id>.aspect.jpg` so old 16:9-crop cache entries are
  never reused. Stale `~/.cache/haven/thumbs` removed on this machine.
- `src/ui/state.blood`: synthetic assigned-id fallback `thumb_url(id)` now
  builds the `orig` URL (`/orig/<2>/<id>.jpg`).
- `src/ui/runtime.blood`: new screenshot dev hook `HAVEN_RES=atleast|exact|any`.
- Tests: `tests/core_tests.blood` — new "thumbnail selection keeps the
  wallpaper format" test (portrait → original, exact 16:9 → large, 16:10 /
  near-16:9 → original, missing-original / missing-both fallbacks, thumb_path
  `.aspect.jpg`); `tests/ui_shell_tests.blood` synthetic candidate URL updated.
- Docs updated: `_shared/research/WALLHAVEN.md`, `_shared/design/DESIGN.md`,
  `_shared/contracts/MODEL.md`, `README.md`.

Evidence:
- `_tools/check.sh` → ok; `_tools/test.sh` → 47 picked, 47 passed, 0 failed,
  0 refused; `_tools/build.sh` → ok; `links.py` → 0 broken.
- New screenshots inspected: `shots/target-dp4-exact.png` (DP-4 = 1440×2560,
  Exact; 314 on Wallhaven; w5wp8q / lyg17tq / 3q7vgd now show their full
  portrait artwork — w5wp8q is the full blue figure, not the torso crop),
  `shots/target-dp4.png` (DP-4 AtLeast: d8mgjj full knight artwork, xe3lwl,
  ogv93m), `shots/browse.png` and `shots/target-hdmi.png` (16:9 landscape still
  uses the sharper 432×243 `large` thumbnail, uncropped).
- Reinstalled `~/.local/bin/haven` and relaunched the live window.

---

## Follow-up round 3 (2026-12-27, one tile scale for both orientations)

Reported after round 2: portrait tiles still looked pixelated / huge — "the
tiles for 2160p [landscape] are smaller than 1440p [portrait]; they can be the
same size since they are the same format just flipped."

Cause: cards were sized by a fixed column width (≈307px image inner width).
Landscape cards became 307×173 images, but portrait cards became 307×546 —
3.16× the height, blowing the 168×300 `orig` thumbnail up ~1.8× in width and
~1.8× in height (pixelated) and dwarfing the landscape tiles.

Fix — one shared long side (`img_long`):
- `src/core/cards` geometry (`src/ui/cards.blood`): `card_image_size(card,
  img_long)` returns landscape `(L, L·h/w)` and portrait `(L·w/h, L)` (short/
  long clamped 0.54–1.0; unknown dims → 16:9). A 16:9 card and its 9:16
  counterpart are the same tile rotated 90° (e.g. 308×173.25 vs 173.25×308).
  `card_width = image_w + 16`. `grid(v, key, cards, cols, col_w, img_long)`
  lays out columns of `col_w`, landscape cards filling them and narrow portrait
  cards centred; `skeleton(..., col_w, img_long, portrait_cols, count)` uses
  the same geometry.
- `src/ui/state.blood`: new `GridGeometry { cols, col_w, img_long, portrait }`,
  `cards_all_portrait`, `grid_layout_hint` and `grid_layout`:
  - landscape / mixed sets (All displays): wide columns from S/M/L min card
    widths (4/3/2 at 998px → img_long 223 / 307 / 476);
  - all-portrait sets (DP-4): narrow columns `min_long·0.5625 + 16` → 6/5/4
    columns with the same long-side scale (M: 306.5 vs 307.3 — ~0.3% off;
    S/L round to slightly smaller, never larger);
  - mixed sets keep landscape columns; portrait cards stay narrow inside them;
  - portrait sets fatter than 9:16 widen the factor so no card overflows.
- `src/ui/widgets.blood`: `results_view` builds `grid_layout` from the visible
  cards and passes `geom` to `cards.grid`; loading skeleton uses
  `grid_layout_hint` (portrait hint when the target monitor is portrait and
  resolution mode is not Any; 10 placeholders for portrait, 6 otherwise).
- Tests: `tests/ui_cards_tests.blood` rewritten grid tests — mixed masonry
  asserts image boxes 308×173.25 (landscape) vs 173.25×308 (portrait), narrow
  centred portrait card 189.25 wide, column stacking, clicks; portrait masonry
  test (3 × 188.4px columns, 172.4×306.5 images, tall-but-narrow cards);
  skeleton geometry for both orientations. `tests/ui_shell_tests.blood` — new
  "grid geometry" test for S/M/L landscape vs portrait columns & long sides,
  mixed sets, 10:16 overflow safety, hint scales.
- Docs updated: DESIGN.md, MODEL.md, README.md; shots re-taken.

Evidence:
- `_tools/check.sh` → ok; `_tools/test.sh` → 48 picked, 48 passed, 0 failed,
  0 refused; `_tools/build.sh` → ok; `links.py` → 0 broken.
- Screenshots inspected: `shots/target-dp4.png` (DP-4 AtLeast: 5 narrow
  columns, 10 portrait tiles visible in the viewport, 9:16 tiles ~173×307 image
  boxes like the landscape tile flipped), `shots/target-dp4-exact.png`
  (1440×2560 Exact: full artwork, 5 columns), `shots/browse.png` and
  `shots/target-hdmi.png` (3 wide landscape columns, unchanged scale).
- Reinstalled `~/.local/bin/haven` and relaunched the live window; the user's
  live state (`~/.config/haven/backgrounds.json` with `xed683` on DP-4, local
  library/favorites, caches) was preserved.

---

## Follow-up round 4 (2026-12-28, Aether theme palette + Omarchy theme)

Requested: include Aether's color-palette extractor and allow changing the
Omarchy theme, choosing colors from either display's wallpaper or a mixed
palette blended from all displays.

Changes:
- `src/core/extract.blood` (new): Aether normal-mode extraction — sample
  images via `magick` (≤400 px, Catrom, ≤~50k samples, skip alpha <128);
  equal-weight blend (truncate each sample stream to the shortest, concatenate
  in order); OKLab median-cut 48 colors with graded chroma boost; weighted
  mono/chromatic classifier; chromatic + monochrome palette generators;
  accent normalization, finalize and WCAG contrast; dark/light.
- `src/core/theme.blood` (new): `source_paths` for `PaletteSource.Mixed` (one
  path per monitor: assigned wallpaper or global Omarchy background) and
  `Display(i)`; `colors_toml` (Omarchy v4 keys + Aether `BuildVariables`
  derivations); `write_theme` writes `~/.config/omarchy/themes/haven/colors.toml`
  atomically and copies the resolved current background into the theme's
  `backgrounds/` so the active background link stays valid; `apply_theme` runs
  `env OMARCHY_THEME_SKIP_BACKGROUND=1 omarchy theme set haven`.
- `src/model.blood`: `PaletteSource { Mixed, Display(u64) }`.
- `src/ui/msg.blood` / `vm.blood`: `ThemeSource`, `ApplyTheme`,
  `RunThemeExtract`, `RunThemeApply`; `InspectorVm` theme palette/source/
  loading/busy/error fields.
- `src/ui/state.blood`/`runtime.blood`: theme state + cache keyed by source
  paths, scheduled extraction/apply, refresh after assignments change,
  `HAVEN_THEME_SOURCE` dev hook.
- `src/ui/inspector.blood`: `THEME PALETTE` block — 8×2 swatch grid,
  `COLORS FROM` chips (`Mixed` index 0, displays at `d.index`), `Apply theme`
  button, loading/error/busy states; hidden with no monitors.
- `src/core/cli.blood`: `haven theme [--display NAME|all] [--light] [--preview]`.
- Docs/contracts: `_shared/research/COLOR.md` (new), `DESIGN.md`, `MODEL.md`,
  `OMARCHY.md`, workstream contracts/checks, `README.md`, `CHANGELOG.md`,
  `CONTEXT.md`, `AGENTS.md`.
- Tests: core 33 (+11), shell 16 (+4), cards 11, model 3 = 63 total.

Evidence:
- `_tools/check.sh` → `ok: check`
- `_tools/test.sh` → 63 picked, 63 passed, 0 failed, 0 refused
  (model 3, core 33, shell 16, cards 11)
- `_tools/build.sh` → `ok: built haven.main -> bin/haven`
- `python3 -I _tools/links.py` → 22 files, 36 links and inputs, 0 broken
- `node shell-plugin/assignment_logic_test.mjs` → `ok assignment logic: 14 assertions`
- CLI:
  - `_tools/run.sh monitors` → `HDMI-A-2 3840×2160 landscape -`,
    `DP-4 1440×2560 portrait d8mgjj`
  - `_tools/run.sh theme --display DP-4 --preview` → 16 lines
    `0: #0c0a0a … 15: #fff1f1` (matches
    `/usr/sbin/aether --extract-palette …/d8mgjj.jpg` within 1 channel unit)
  - `_tools/run.sh theme --display HDMI-A-2 --preview` → 16 lines from the
    global background (Liftoff webp): `0: #0a0114 … 15: #ffeb82`
  - `_tools/run.sh theme --display all --preview` → mixed palette from both
    displays: `0: #090408 … 15: #ffea84` (warm reds/oranges + purples/yellows)
  - `_tools/run.sh theme --display nope --preview` →
    `haven: display not found: nope`, exit 1; `--light` → light background
    `#c6e0df` with dark accents.
- Screenshots inspected: `shots/browse.png` (Mixed selected, mixed 16-color
  palette in inspector), `shots/theme-dp4.png` (`HAVEN_THEME_SOURCE=2`, DP-4
  chip active, warm palette from d8mgjj), retaken `shots/target-dp4.png`,
  `shots/target-dp4-exact.png`, `shots/target-hdmi.png` — all show the
  `THEME PALETTE` block with swatches, source chips and `Apply theme`.
- Live apply verified + restored:
  - `_tools/run.sh theme --display DP-4` wrote
    `~/.config/omarchy/themes/haven/{colors.toml,backgrounds/0-liftoff.webp}`
    and `theme.name` became `haven`; `omarchy-theme-color` resolved
    background `#0c0a0a`, accent `#9f7085`, mode `dark`; current
    `colors.toml` matched; the background symlink still resolved to the
    copied Liftoff file; `backgrounds.json` was unchanged (DP-4 still
    d8mgjj). Omarchy's opencode reload restarted the agent server once
    (expected; desktop unaffected).
  - Restored with `OMARCHY_THEME_SKIP_BACKGROUND=1 omarchy theme set
    tokyo-night` → `theme.name=tokyo-night`, background `#1a1b26`, accent
    `#7aa2f7`, background link valid, assignments unchanged; removed the
    generated test theme directory afterwards (`~/.config/omarchy/themes/haven`
    is recreated by `Apply theme`).
- Reinstalled `~/.local/bin/haven` via `_tools/install.sh` (new theme command +
  binary).

---

## Release 0.0.2 (2026-12-28)

- `package.blood` version `0.0.1` → `0.0.2`; README header/changelog and
  GitHub release updated.
- Includes round 4 (Aether theme palette extraction + Omarchy theme apply) and
  the Wave-H brand refresh (`assets/BRAND.md`, `assets/haven.svg`,
  `assets/haven-512.png`, marks and wordmarks; desktop icon reinstalled via
  `_tools/install.sh`).
- Gate after version/docs edits: `_tools/check.sh`, `_tools/test.sh` 63/63,
  `_tools/build.sh`, `links.py` 0 broken, plugin assignment test 14 assertions.
- Tag `v0.0.2` and GitHub release `Haven 0.0.2`.

---

## Round 6 (2026-12-28): theme mixer pending picks + new user theme

- `src/ui/state.blood` — `App.choices` (per-display pending wallpaper map keyed
  by serial key + connector), `choice_for` / `choice_id` / `set_choice` /
  `clear_choice` / `choose_for_target` / `prefer_choice_selection`;
  `theme_source_paths` prefers each display's pending choice (Local full download
  or format-true thumbnail cache) then applied assignment then global
  background; fresh search results reselect the target display's choice; card
  `assigned` flag covers pending choices.
- `src/ui/runtime.blood` — `.Select` records the picked card for the targeted
  display and refreshes the palette; `.Target` restores that display's choice;
  `.RunApply` records the applied wallpaper as the choice (all displays for a
  global set); `.RunClearDisplay` drops the choice; `.RunThemeExtract` fetches
  format-true thumbnails for non-local chosen wallpapers before extraction;
  apply success status is `Saved new theme — haven`.
- `src/ui/widgets.blood` — display chip shows the pending choice id in accent
  until it matches the applied assignment (then success green).
- `src/core/theme.blood` — comments/guardrails make clear `write_theme` only
  creates the new user theme `~/.config/omarchy/themes/haven`; stock themes
  under `/usr/share/omarchy/themes` are never written. CLI success copy matches.
- Tests: `tests/ui_shell_tests.blood` +1 (64 total) covering pending choices,
  Mixed/Display source paths (local full file vs thumbnail cache), target
  reselection, search reselection, `All displays` no-choice, clearing/fallback;
  `tests/core_tests.blood` asserts stock theme paths stay absent after
  `write_theme`.
- Docs: `DESIGN.md`, `MODEL.md`, `COLOR.md`, `README.md`, `CHANGELOG.md`.
- Evidence:
  - `_tools/check.sh` → `ok: check`
  - `_tools/test.sh` → 64 picked, 64 passed, 0 failed, 0 skipped, 0 refused
  - `_tools/build.sh` → `ok: built haven.main -> bin/haven`
  - `_tools/look.sh /tmp/opencode/haven-check.png 4` inspected: app renders
    with `THEME PALETTE` swatches, `COLORS FROM` chips (`Mixed`, `HDMI-A-2`,
    `DP-4`) and `Apply theme` button.

---

## Round 7 (2026-12-28): Load more memory + GPU thumbnail working set

Lead handoff from `t2b` to `t2c` (recorded in `_swarm/lead.md`; lead address
now `t2c`). User bug report: choosing a wallpaper loaded via **Load more**,
switching to the other monitor (and vice versa) forgot it when returning to
that target; pressing Load more too many times eventually greyed cards out.

Root causes found and fixed:
1. **Target switch discarded loaded pages / late-page choices.** `.Target`
   always ran a fresh page-1 search, so results from page >1 (and the pending
   choice stored for that display) vanished; `prefer_choice_selection` could
   not find the id in `visible`. `state.blood` now keeps
   `TargetSearch { signature, results, meta, seed }` per target in
   `App.target_searches` (keyed `"0"`, `"1"`, …), signature = query controls
   without page/seed. `apply_search_result` stores the snapshot (deduping
   appended ids by wallpaper id); `.RunDetail` refreshes an existing snapshot;
   `.Target` restores the cached pages when the signature matches (and
   reselects the target's pending choice) instead of searching again; a query/
   filter change or `Refresh` clears/misses the memory and searches fresh.
   `begin_query` now cancels `pending_append`/`loading_more`, so a queued
   Load more can't append into a fresh target search.
2. **UI host caps uploaded images at 256 (`MAX_IMAGES` in
   `wgpu_linux.c`); Haven never released them.** Every card ever seen kept a
   GPU texture forever, so after ~11 pages (24/page) `upload_image` returned
   none and new cards stayed grey (`images` even stored the none id and never
   retried). `state.blood` now computes the visible masonry working set
   (`image_window_ids`: cards intersecting the results scroll viewport ±900 px,
   plus selected and assigned wallpapers, capped at 180), with
   `card_image_h`/`visible_geometry` matching the render layout.
   `thumb_candidates` only asks for that set; `reconcile_images` removes/
   releases out-of-window `images` and clears their `decode_mark`/`thumb_failed`
   so scrolling back retries cleanly. `widgets.blood` exports
   `results_scroll_id()`; `runtime.blood` reads `Scene.vp()` and
   `Scene.scroll_of(results_scroll_id())` between turns via
   `Runner.take_slot`/`restore_slot`, releases stale textures with
   `Window.release_image`, resumes the tick chain on scroll (`Runner.send(...,
   .Tick, on_tick)`), skips stale queued decodes, clears `decode_mark` after
   decode/upload, and records decode/upload failures in `thumb_failed`.
3. Also updated stale `/tmp/opencode` input paths in
   `workstreams/{01_core,02_ui_shell}/CONTEXT.md` to existing repo/stock
   references so `_tools/links.py` resolves cleanly.

Files changed: `src/ui/state.blood`, `src/ui/runtime.blood`,
`src/ui/widgets.blood`, `tests/ui_shell_tests.blood` (+3 tests: pagination/
target memory + dedupe + append cancel; image windowing/geometry/candidates/
pinning/reconcile; headless Scene wheel scroll reports `results_scroll_id()`
offset), `_shared/design/DESIGN.md`, `_shared/contracts/MODEL.md`,
`README.md`, `CHANGELOG.md`, `workstreams/*/check.md`,
`_swarm/lead.md`. No OS/theme changes; stock `omarchy.background` untouched;
Haven plugin not re-enabled.

Evidence:
- `_tools/check.sh` → `ok: check`
- `_tools/test.sh` → 67 picked, 67 passed, 0 failed, 0 skipped, 0 refused
  (model 3, core 33, shell 20, cards 11)
- `_tools/build.sh` → `ok: built haven.main -> bin/haven`
- `python3 -I _tools/links.py` → 22 files, 36 links and inputs, 0 broken
- `node shell-plugin/assignment_logic_test.mjs` → `ok assignment logic: 14 assertions`
- `_tools/install.sh` → installed `~/.local/bin/haven`, icon and desktop entry
- Screenshots inspected (retaken with the new binary): `shots/browse.png`
  (All displays, 3-column landscape masonry with real thumbnails, Mixed theme
  palette), `shots/target-dp4.png` (DP-4, 5-column portrait masonry, chosen
  portrait card, `Set for DP-4`), `shots/target-dp4-exact.png` (DP-4 Exact
  full-artwork portrait cards), `shots/theme-dp4.png` (DP-4 theme source
  palette). `shots/target-hdmi.png` retaken as well.
- `_tools/run.sh monitors` → `HDMI-A-2 3840×2160 landscape 21wypm`,
  `DP-4 1440×2560 portrait  yqwexx` (live user state preserved).

---

## Round 8 (2026-12-28): Apply theme applies picks + per-display Set non-overwrite + live plugin

Follow-up from the user testing Round 7 (`9370a71`): `Apply theme` only changed
colors and ignored pending display choices; `Set for DP-4` overwrote HDMI-A-2
because `haven.wallpaper` was not installed and `apply_display` fell back to
global `omarchy theme bg set`.

Changes:
1. **Apply theme applies pending wallpapers first.**
   - `src/ui/state.blood`: `PendingPick { display_index, name, monitor,
     wallpaper }`, `App.pending_picks()` (current monitors with a pending
     choice, in order; unchosen displays omitted), and
     `App.finish_apply_theme_picks(theme_ok, theme_text, applied, failures)`
     (clears `theme_busy`; success copy `Saved new theme — haven` without
     picks or `Saved new theme — haven · wallpapers set on <labels>` with
     picks; partial/theme/both failures are `Bad` and list applied labels,
     theme error and failed `"<display>: <error>"` entries).
   - `src/ui/runtime.blood` `.RunThemeApply`: loops picks and calls
     `haven.core.apply.apply_display` (collecting failures; successes update
     `assignments`, choice, library/thumb state), then calls
     `haven.core.theme.apply_theme(..., false)` with
     `OMARCHY_THEME_SKIP_BACKGROUND=1` so the wallpapers stay, then
     `fix_theme_source()` + `ensure_theme_palette(mut cmds)` after busy clears
     so picks that became downloaded Local files re-key the palette. Busy stays
     `Applying theme…` until the whole sequence finishes.
2. **Single-display Set never overwrites the other monitor.**
   - `src/core/apply.blood`: new `single_display_unavailable(display_label)`
     and pure `DisplayApplyPlan`/`display_apply_plan(service_ok, label)`.
     `apply_display` now requires `service_available()` and fails before any
     fetch/save/global call with `Per-display service isn't installed — can't
     set <display> without changing the other display.`; no fallback to global
     `omarchy theme bg set`. `apply_all` still clears assignments + sets global
     and now also refreshes the per-display service after the global set.
   - `src/ui/inspector.blood` + `src/core/cli.blood` warning copy updated to
     `! per-display service not installed — single-display Set unavailable`.
3. **Plugin reinstalled/enabled live + black-screen root cause hardened.**
   - `shell-plugin/background/Background.qml` gained
     `reloadDisplayedBackground()` (clears seen signature + bumps
     `reloadVersion`, the BackgroundMedia `?v=` cache-buster) called from
     `applyPendingTheme()` when no transition is active, the `refresh` IPC, and
     `setSuspended(false)` (which also reloads assignments). This fixes the
     in-place `current/theme` swap under `OMARCHY_THEME_SKIP_BACKGROUND=1`
     where the displayed path is unchanged: `BackgroundMedia` could keep a
     stale/failed pixmap and `recoverBackground` refuses the same path.
   - Reinstalled plugin, enabled `haven.wallpaper` (stock `omarchy.background`
     disabled), restarted the shell once with `omarchy-restart-shell` to clear
     Quickshell's per-URL QML cache and load fresh code; shell returned ready
     with assignments and both screens rendering.

Tests/docs:
- `tests/core_tests.blood` +1: `display_apply_plan` true/false + error copy;
  `store.set_assignment` for DP-4 leaves HDMI-A-2's assignment untouched and
  persists both.
- `tests/ui_shell_tests.blood` +1: `pending_picks` order and omission of
  unchosen displays; `finish_apply_theme_picks` success (no picks/exact copy
  and both labels), partial wallpaper failure, theme failure after wallpaper
  success, both fail, and busy lifecycle (second apply blocked).
- Docs/contracts: `_shared/design/DESIGN.md` (§1, §5.3, §7, §8, §9),
  `_shared/contracts/MODEL.md` (core apply API, plugin notes, 02_ui_shell,
  round 8), `_shared/research/OMARCHY.md` (capability/no-fallback + reload
  diagnosis), `README.md`, `CHANGELOG.md`.

Live verification (this machine):
- `omarchy plugin list` → `omarchy.background disabled`, `haven.wallpaper
  enabled`; `omarchy-shell background assignments` → both assignments JSON
  (`DP-4`/serial k82j5m, `HDMI-A-2`/serial ogv5q9); `_tools/install-plugin.sh`
  validated manifest + qmllint clean; `node shell-plugin/assignment_logic_test.mjs`
  → `ok assignment logic: 14 assertions`.
- Single-display non-overwrite: `_tools/run.sh set 21wypm --display DP-4`
  updated only DP-4 keys in `~/.config/haven/backgrounds.json` (HDMI-A-2/serial
  stayed `ogv5q9`); `grim` screenshot inspected showed DP-4 on 21wypm while
  HDMI-A-2 stayed ogv5q9; original `backgrounds.json` restored and refreshed.
- Unavailable-service error: with a fake `omarchy-shell` on PATH returning 1
  for `background assignments`, `_tools/run.sh set 21wypm --display HDMI-A-2`
  printed `haven: Per-display service isn't installed — can't set HDMI-A-2
  without changing the other display.`, exit 1, and `backgrounds.json` was
  byte-identical afterwards.
- Apply theme with plugin active: `_tools/run.sh theme --display DP-4` updated
  `~/.config/omarchy/themes/haven/colors.toml`; `grim` inspected afterwards
  showed both displays still rendering their assigned wallpapers (no black
  screen), assignments JSON unchanged. (`omarchy theme set` restarted the
  opencode server as expected; desktop unaffected.)
- Reload/global-fallback live check with the new plugin code: temporarily
  emptied assignments + refresh → both screens showed the global yqwexx.png;
  swapped the file at the same theme-background path to ogv5q9.jpg + refresh →
  both screens updated to ogv5q9 (cache-buster works); restored original
  theme-background bytes (`cmp` ok) and original assignments + refresh.
- Clear fallback live check: removed DP-4 keys + refresh → DP-4 fell back to
  the global yqwexx.png while HDMI-A-2 kept its `ogv5q9` assignment; original
  `backgrounds.json` restored + refresh.
- Desktop state: user's `~/.config/omarchy/themes/haven` and both display
  assignments (`k82j5m` DP-4, `ogv5q9` HDMI-A-2) preserved; theme `haven`
  remains active. Note: DP-4 physically hotplug-disconnected at 04:40
  (`/sys/class/drm/card2-DP-4/status` disconnected; Hyprland hotplug event) —
  not caused by Haven; its assignment remains saved and the plugin will render
  it on reconnect. HDMI-A-2 remains working with its assigned wallpaper.

Gate:
- `_tools/check.sh` → `ok: check`
- `_tools/test.sh` → 69 picked, 69 passed, 0 failed, 0 skipped, 0 refused
  (model 3, core 34, shell 21, cards 11)
- `_tools/build.sh` → `ok: built haven.main -> bin/haven`
- `_tools/install.sh` → installed `~/.local/bin/haven`, icon and desktop entry
- `python3 -I _tools/links.py` → 22 files, 36 links and inputs, 0 broken
- `_tools/install-plugin.sh` → manifest validate + qmllint clean, installed
- `node shell-plugin/assignment_logic_test.mjs` → `ok assignment logic: 14 assertions`
- `_tools/look.sh /tmp/opencode/haven-round8.png 5` inspected: service line now
  `✓ per-display service active`; display chip `HDMI-A-2 3840×2160 · ogv5q9`;
  populated masonry/inspector/theme block render normally (only HDMI present
  at that moment because DP-4 was disconnected).

---

## Release 0.0.3 (2026-12-28)

- `package.blood` version `0.0.2` → `0.0.3`; README header/changelog and
  GitHub release updated.
- Includes round 6 (theme mixer pending picks + new user theme), round 7
  (per-target Load more memory + bounded GPU thumbnails), and round 8 (Apply
  theme applies pending wallpapers; single-display Set requires/uses the
  per-display service and never overwrites the other display).
- Gate after version/docs edits: `_tools/check.sh`, `_tools/test.sh` 69/69,
  `_tools/build.sh`, `links.py` 0 broken, plugin assignment test 14 assertions.
- Tag `v0.0.3` and GitHub release `Haven 0.0.3`.

---

## Round 9 (2026-12-28): Haven-owned palette overlay, no Omarchy theme pollution

Follow-up from the user testing Release 0.0.3: `Apply theme` had added a
`haven` user theme to Omarchy's theme picker and switched the active Omarchy
theme/background away from their Tokyo Night + Liftoff setup.

- Restored the live desktop: set Omarchy theme `tokyo-night` with
  `0-liftoff.webp` remembered/active, removed `~/.config/omarchy/themes/haven`
  and `~/.local/state/omarchy/theme-backgrounds/haven`, removed the stale
  picker preview/cache so the picker shows no Haven entry. Per-display plugin
  assignments (`7jmm19` DP-4, `qrvrmd` HDMI-A-2) and `haven.wallpaper` stayed
  intact.
- `src/core/theme.blood`: `theme_dir_in` → `~/.config/haven/theme`;
  `write_theme` writes only Haven-owned `~/.config/haven/theme/colors.toml`
  (no background copy, no Omarchy theme directory); new `helper_path_in`;
  `apply_theme` runs Haven's helper with the palette file and reports readable
  missing-helper/apply errors. Added `assets/haven-theme-apply.sh` (installed
  to `~/.local/lib/haven/haven-theme-apply` by `_tools/install.sh`;
  `_tools/run.sh`/`_tools/look.sh` set `HAVEN_THEME_HELPER` for dev runs).
  Helper stages active Omarchy theme from its own sources, overlays Haven
  colors, renders templates, swaps only runtime `current/theme`, preserves the
  active background file if the symlink points inside it, bumps generation,
  sends shell applyTheme, releases the Omarchy theme lock, and runs Omarchy's
  visible/other retint helpers.
- UI/CLI status copy `Haven palette applied`; tests updated (MemFs asserts
  only Haven-owned colors.toml + no Omarchy theme dir). Docs updated:
  DESIGN, MODEL, README, CONTEXT, COLOR, OMARCHY, `workstreams/01_core/CONTEXT.md`.

Live verification (this machine):
- Applied `~/.local/bin/haven theme --display DP-4`: printed
  `Haven palette applied`; `~/.config/haven/theme/colors.toml` matched runtime
  `current/theme/colors.toml`; `theme.name` stayed `tokyo-night`; background
  stayed `current/theme/backgrounds/0-liftoff.webp`; `omarchy theme list`
  showed no `haven`; no `~/.config/omarchy/themes/*` created; stock Tokyo Night
  `colors.toml` hash unchanged.
- Restored with `OMARCHY_THEME_SKIP_BACKGROUND=1 omarchy theme set
  tokyo-night`; runtime `colors.toml` again matches stock Tokyo Night hash,
  theme Tokyo Night, background Liftoff, plugin assignments unchanged.
- Fixed helper deadlock found during live test: release Omarchy theme-set lock
  before retint helpers (they acquire it themselves); re-tested apply + restore
  cleanly with no leftover processes.

Gate after edits: `_tools/check.sh`, `_tools/test.sh` 69/69,
`_tools/build.sh` (installed via `_tools/install.sh`), `links.py`, plugin
assignment test 14 assertions.

---

## Round 10 (2026-12-28): saved themes in Favorites, Haven downloads folder, no Local in Wallpapers, deduped Resolution control

Follow-up from the user testing Round 9:

- **Saved Haven themes** — `haven.core.theme` now stores one folder per theme
  under `~/.config/haven/themes/<id>/` (`theme.json` with id/name/light/16
  colors + `colors.toml`). `save_theme` validates/normalizes colors, reuses an
  identical palette/mode, otherwise allocates `theme-NNN` (`Theme N`).
  `apply_theme` returns the saved `SavedTheme`; new `apply_saved_theme(id)`
  loads metadata, regenerates colors.toml if missing, and runs the same
  `~/.local/lib/haven/haven-theme-apply` overlay helper — still no Omarchy
  theme folders/entries, no `theme.name`/background changes.
- **Favorites UI** — Favorites starts with `SAVED THEMES` (count, 8×2 swatch
  grid, `Theme N` + `16 colors · Dark`, clickable row emitting
  `Msg.ApplySavedTheme`, `Apply`/`Active` badge, inline error); saved themes
  included in Favorites count/subtitle. `SourceTab` loses `Local`; local
  library downloads are no longer merged into All/Wallpapers or labeled Local.
  New default download folder is `~/Pictures/Haven`.
- **Display strip** — removed the redundant `Resolution At least Exact Any`
  segmented control; the filter bar `Resolution` chip remains the mode
  selector.
- **Tests** — 72 Blood tests (core +3: saved theme folder save/dedupe/load/
  active detection; apply_theme + apply_saved_theme invoke helper via TempDir
  with `/bin/true`; default path updates; shell +2: saved-theme state lifecycle,
  Favorites scene renders saved themes and no Local tab/Resolution segment;
  existing tests updated for All counts/source labels).
- **Docs** — DESIGN, MODEL, README, CONTEXT, COLOR, OMARCHY, CHANGELOG,
  workstreams/01_core/CONTEXT kept in sync.

Live state + verification (this machine):
- Migrated `~/Pictures/Wallhaven` → `~/Pictures/Haven` and updated
  `~/.config/haven/backgrounds.json` and plugin assignments paths
  (`d8vjpo` DP-4, `lyv8xl` HDMI-A-2); refreshed `haven.wallpaper`.
- Migrated the active Round-9 palette from `~/.config/haven/theme/colors.toml`
  into `~/.config/haven/themes/theme-001/{theme.json,colors.toml}` (Theme 1)
  and removed the old theme dir; `active_saved_theme_id` detects it.
- Screenshots inspected: Wallpapers view shows no Local tab/labels and no
  display-strip Resolution control; Favorites shows `SAVED THEMES` Theme 1
  with swatches + `Active`, plus favorite wallpaper.
- Live CLI apply `~/.local/bin/haven theme --display DP-4` printed
  `Theme applied — Theme 2`, created `theme-002/` and applied matching runtime
  colors while `omarchy theme current` stayed Tokyo Night, background stayed
  Liftoff, and `~/.config/omarchy/themes` stayed empty. Restored Theme 1 via
  the helper, removed test `theme-002/`, verified runtime colors match
  `theme-001/colors.toml`.

Gate: `_tools/check.sh`, `_tools/test.sh` 72/72, `_tools/build.sh`,
`_tools/install.sh`, `_tools/links.py` 0 broken, plugin assignment test 14
assertions; screenshots refreshed (`shots/browse.png`, `shots/favorites.png`,
target/theme shots).


---

## Round 11 (2026-12-28): Themes rail tab, naming, delete, target-switch scroll preservation

Delegated to 01_core, 02_ui_shell and 03_ui_cards workers; lead owned frozen
contracts (`src/model.blood`, `src/ui/{msg,vm}.blood`), docs, integration,
screenshots and live checks.

- **Frozen contracts (lead)**: `Nav` gained `Themes`; `Msg` gained
  `ThemeNameEdited` and `DeleteSavedTheme(u64)`; `InspectorVm` gained
  `theme_name` and `theme_name_box`.
- **Core (01_core)**: `save_theme(palette, light, name)` trims the optional
  name, auto-names `Theme N` when blank, dedupes palette+mode, renames/rewrites
  `theme.json` when an existing theme gets a new name; `apply_theme(palette,
  light, name)` passes the name; new `delete_saved_theme(id)` removes the
  folder and returns its name with readable missing/invalid errors; CLI
  `haven theme --name NAME` (`--name=NAME` too) and usage updated.
- **UI shell (02_ui_shell)**: rail adds `nav_themes` (◈ Themes) and
  `themes_open` state; `Nav.Themes` opens the separate full-width Themes view
  (top bar `Themes` + `<n> saved theme(s)`, no display strip/filter/inspector,
  rail active), preserving wallpaper tab/results/selection; `themes_view`
  renders saved theme rows (8×2 swatches, name, `16 colors · Dark/Light`,
  `Apply`/`Active`, `Delete`, status/error lines, empty state), with Favorites
  reverted to favorite wallpapers only (`Favorites · N saved`). Theme name
  hot box initialized/dropped; `ThemeNameEdited` reads state; `RunThemeApply`
  passes `theme_name`, clears state+box on success; `DeleteSavedTheme` calls
  core delete, removes state, clears active id, reports `Deleted theme —
  <name>`. (Round 11 briefly made `.Target` not re-query; reversed in round 12
  so target chips auto-query/restore for the new monitor again, while card
  selection/applying preserves the page and exact scroll offset.)
- **UI cards (03_ui_cards)**: inspector theme block adds caps `THEME NAME`
  label + styled input (`name_row`/`name`, placeholder `Theme name (optional)`,
  h 30) between `COLORS FROM` and `Apply theme`, updating the state hot box
  and emitting `ThemeNameEdited`; inspector tests cover layout/non-overflow and
  field edit.
- **Tests**: 77 Blood tests (core +5 covering naming/rename/delete/CLI;
  shell +5 covering Themes nav/rails/scenes, apply/delete clicks/state, naming
  hot-box/VM, target-switch requery/restore + select-keeps-scroll; cards +1
  for name field/edit);
  full `_tools/test.sh` 77/77, `_tools/check.sh`, `_tools/build.sh`,
  `_tools/install.sh`, `links.py` 0 broken, plugin assignment test 14.
- **Screenshots refreshed & inspected**: `shots/browse.png` (rail
  Wallpapers/Favorites/Themes), `shots/favorites.png` (favorites only),
  `shots/themes.png` (user's Theme 1 + Theme 2 with Active badge,
  Apply/Delete), `shots/theme-dp4.png` (`THEME NAME` input + `Apply theme`),
  `shots/target-*.png`.
- **Live checks**: `~/.local/bin/haven theme --display DP-4 --name "Dawn Test"`
  printed `Theme applied — Dawn Test`, created `theme-003/theme.json` with
  name `Dawn Test` and applied matching runtime colors; restored the user's
  active `theme-002` overlay via helper and removed `theme-003`.
  User's live `theme-001`/`theme-002`, active theme `Theme 2`, assignments
  (`yqk29x` DP-4, `zp38gj` HDMI-A-2) and Omarchy Tokyo Night + Liftoff left
  intact.


---

## Round 12 (2026-12-28): Restore automatic target-switch querying

User feedback: switching monitors in Wallpapers no longer changed wallpapers
to that monitor; they had to click the Resolution chip to trigger a search
(Round 11's no-reload target rule).

- `src/ui/runtime.blood` `.Target(t)` restored to original behavior: on
  Wallhaven/All tabs, `restore_target_search()` restores that target's cached
  loaded pages when the query signature matches, otherwise `begin_query()` +
  scheduled `.RunSearch` queries with the new monitor's constraint; non-active
  tabs call `prefer_choice_selection()`. Selecting a card / choosing a pending
  pick / applying a wallpaper still never clears the grid or resets scroll.
- `tests/ui_shell_tests.blood`: target-scene test updated to verify clicking
  `DP-4` sets target 2, sets loading (fresh search scheduled), query target 2
  and constraint `DP-4 ≥ 1440×2560`; switching back to a cached All target
  restores its 6 loaded results without loading (`All displays ≥ 1440×2160`);
  plus explicit headless check that selecting a wallpaper + ensure library +
  `rebuild_preserve` keeps results/visible count and exact `scroll_of` offset.
- Docs updated (README, DESIGN, MODEL, CONTEXT, CHANGELOG).
- Gate: `_tools/check.sh`, `_tools/test.sh` 77/77, `_tools/build.sh`,
  `_tools/install.sh`, `links.py` 0 broken, plugin assignment test 14.


---

## Round 13 (2026-12-28): Black desktop after built-in Omarchy theme/wallpaper; uninstall/update notes

User report: with Haven active, double-clicking desktop (Omarchy built-in
wallpaper/theme picker) applied a stock wallpaper/theme and left a black
desktop with bar/menu/windows; re-applying a saved Haven theme stayed black,
creating a new theme recovered. Question: disable Omarchy's own manager, and
handle removal/updates.

Root cause (confirmed by static audit + live reproduction):
- Haven's cloned `shell-plugin/background/Background.qml` `pruneNativeSizes()`
  kept only `[displayedBackground, incomingBackground, oldBackground,
  preparedBackground]`. After any ordinary stock background/theme transition,
  `maybeFinishTransition()` pruned assigned wallpaper paths from `nativeSizes`;
  `panel.decodeSize(assignedPath)` then returned `0×0`, `BackgroundMedia`
  bound `source: ""`, and the transparent background layer showed black.
- `background refresh` recovered by reloading assignments/re-probing sizes;
  inspector Apply with pending picks also called `apply_display()` →
  `background refresh`, explaining why creating/applying a new theme recovered
  while saved-theme apply stayed black.

Fix (no `/usr/share/omarchy` edits; built-in manager stays enabled):
- `shell-plugin/background/Background.qml`: added `assignedPaths()`,
  `refreshAssignedSizes(force)`; `pruneNativeSizes()` retains every assigned
  path in addition to global transition paths; `requestNativeSize(path, force)`
  supports forced re-probe; `reloadDisplayedBackground()` clears path
  signatures, bumps `reloadVersion`, resets broken assignment flags and
  re-probes assigned paths; root `onConfigStateChanged` refreshes assigned
  sizes; refresh/setSuspended/applyPendingTheme paths use it.
- `assets/haven-theme-apply.sh`: calls `shell_ipc background refresh || true`
  after `shell applyTheme` (and lock release), so saved/CLI theme applies
  self-heal assigned panels even after stock transitions.
- `shell-plugin/assignment_logic_test.mjs`: mirrored `assignedPaths()` and
  `pruneNativeSizes()`; new assertions keep assigned paths + global path and
  drop stale unassigned path; now `ok assignment logic: 19 assertions`.
- `_tools/uninstall.sh`: clean rollback (`omarchy plugin disable
  haven.wallpaper` → restores stock `omarchy.background`, removes clone/helper/
  app files, runs `omarchy theme refresh` if the active theme colors are
  Haven-generated; `--purge` cleans Haven config/state/cache/downloads with
  background-link safety). Docs: README coexistence/uninstall/update checklist,
  `_shared/research/OMARCHY.md` root cause + update notes, CHANGELOG.
- Note: `omarchy-shell` caches compiled QML per file URL; after editing
  installed plugin code run `omarchy restart shell` (plain `reloadPlugins` may
  keep old code). Verified live after restart.

Live verification (this machine; user state restored after):
- Installed plugin/helper (`_tools/install-plugin.sh --enable`,
  `_tools/install.sh`), restarted shell; `omarchy plugin list` shows
  `haven.wallpaper enabled`, `omarchy.background disabled`.
- Applied built-in wallpaper with intro
  (`omarchy theme bg set .../01-mountain-horses.webp`): during intro OWE shows
  the stock video; after intro/reveal (+6s) assigned wallpapers returned on
  both displays (gap pixels matched assigned images); restored original
  `omarchy.webp`, assigned wallpapers stayed visible.
- Applied saved Haven theme via helper (`theme-005/colors.toml`): assigned
  wallpapers stayed visible.
- Applied built-in theme `omarchy theme set jade-horse` (background cycle +
  intro + themeTransition): after settle (+7s) both displays still showed
  assigned wallpapers (no black); re-applied saved `theme-005` overlay and
  restored original `current/background`; verified
  `current/theme/colors.toml` hash == `theme-005/colors.toml`, `theme.name
  jade-horse`, background `.../backgrounds/omarchy.webp`, themes `theme-004`/
  `theme-005`, assignments unchanged.
- Gates: `_tools/check.sh`, `_tools/test.sh` 77/77, `_tools/build.sh`,
  `_tools/install.sh`, `python3 -I _tools/links.py` 0 broken, plugin validate +
  qmllint clean, `node shell-plugin/assignment_logic_test.mjs` 19 assertions;
  `_tools/uninstall.sh --help`/`sh -n` clean.

## Round 14 — Return to default Omarchy (2026-12-30, lead)

Feature: Themes tab `OMARCHY` card (`omarchy_label`, `omarchy_card`) with a
`Return to default Omarchy` button while `service_ok`; clicking emits
`Msg.ReturnToDefaultOmarchy` → `haven.core.mode.return_to_default()` (disable
the `haven.wallpaper` clone, enable `omarchy.background`, `omarchy theme
refresh` only when the runtime colors carry `Generated by Haven`, verify the
plugin list, rescan). Inactive card: `Omarchy defaults are active` + re-enable
hint, no button. Core `src/core/mode.blood`; state `mode_busy` +
`begin_return_default`/`finish_return_default`; runtime
`.RunReturnToDefaultOmarchy` refreshes `service_ok`/`saved_themes`/
`active_theme_id`; saved-theme Apply/Delete and `Apply theme` block while
returning.

Gates: `_tools/check.sh` ok; `_tools/test.sh` 81/81; `_tools/build.sh` ok
(`bin/haven`); `_tools/install.sh` installed (binary md5 matches
`bin/haven`); `python3 -I _tools/links.py` 0 broken; plugin validate + qmllint
clean; `node shell-plugin/assignment_logic_test.mjs` 19 assertions.

Screenshots: `shots/themes.png` (active card + saved rows),
`shots/themes-omarchy-active.png` (XWayland test instance before click),
`shots/themes-default.png` (after return: status `✓ Returned to default
Omarchy.`, `Omarchy defaults are active`, no Return button, saved rows without
`Active` badge).

Live verification (this machine; user state restored after):
- Snapshot: `~/.hermes/cache/scratch/haven-default-verify-FGm5T0/`
  (shell.json, colors.toml, theme-backgrounds, plugins.json, backgrounds.json,
  before/after/restored screenshots).
- Started an XWayland test instance (`env -u WAYLAND_DISPLAY DISPLAY=:0
  HAVEN_TAB=themes bin/haven`), floated/centered (1440×900), clicked `Return to
  default Omarchy` at window pixel (196,172) via xclick.
- Result: `omarchy plugin list` → `omarchy.background enabled`,
  `haven.wallpaper disabled`; `shell.json` → `{"plugins":[],...}` (no
  `disabledPlugins`/`cloneSourceRestores`); runtime colors rebuilt to stock
  `matte-black` (`diff -q /usr/share/omarchy/themes/matte-black/colors.toml`
  equal); `omarchy theme current` Matte Black, `omarchy theme bg current` Ship
  At Sea, background link unchanged (`.../0-ship-at-sea.jpg`);
  `omarchy-shell background assignments` → `Function not found.` (stock);
  `hyprctl layers` only omarchy-* namespaces; desktop screenshot showed the
  stock background on both displays (no black); app showed `✓ Returned to
  default Omarchy.` + `Omarchy defaults are active`, no button, saved themes
  still listed, no `Active` badge; `backgrounds.json` and saved themes
  untouched.
- Restored the user's state: `_tools/install-plugin.sh --enable` (haven
  enabled, stock disabled, `background assignments` JSON back),
  `~/.local/lib/haven/haven-theme-apply ~/.config/haven/themes/theme-002/colors.toml`
  → runtime colors byte-identical to the snapshot, background link unchanged,
  shell.json key fields equal, restored desktop screenshot shows both
  per-display wallpapers again. Test instance killed.
- Installed the new build (`_tools/install.sh`, md5 matches `bin/haven`),
  restarted the user's running app from `~/.local/bin/haven` (pid 36521,
  window on workspace 1); live service and palette overlay active again.

## Round 15 — Saved themes include their wallpapers (2026-12-30, lead)

Feature: `SavedTheme.wallpapers: Option<AssignmentFile>` snapshots the current
per-display assignments at save time (`save_theme` → `capture_assignments`,
new and matched-existing themes). Applying a saved theme restores palette +
snapshot (`apply_saved_theme`: `store.save_assignments` +
`refresh_wallpaper_service` = `omarchy-shell -q background refresh`; legacy
`.None` leaves assignments alone). Runtime status: `Theme applied — <name> ·
wallpapers restored` (service active), `· wallpapers saved (per-display service
is off)` (service off), else plain; app state replaces assignments, clears
pending choices and thumbnail failures, re-keys the palette. Themes rows show
`16 colors · Dark · <n> wallpapers` when a snapshot has wallpapers.

Gates: `_tools/check.sh` ok; `_tools/test.sh` 84/84; `_tools/build.sh` ok
(`bin/haven`); `_tools/install.sh` installed (md5 matches); `python3 -I
_tools/links.py` 0 broken; plugin validate + qmllint clean; `node
shell-plugin/assignment_logic_test.mjs` 19 assertions.

Screenshots: `shots/themes-wallpapers.png` (`look.sh` on the real profile after
the snapshot migration: Theme 1 + Theme 2 rows show `16 colors · Dark · 2
wallpapers`, Theme 1 Active, OMARCHY card `Omarchy defaults are active`),
`shots/themes-wallpapers-restored.png`
(XWayland test window: `✓ Theme applied — Theme 3 · wallpapers restored`),
`shots/themes-wallpapers-service-off.png` (service off: `✓ Theme applied —
Theme 3 · wallpapers saved (per-display service is off)`).

Live verification (this machine; user state restored after):
- Snapshot: `~/.hermes/cache/scratch/haven-theme-walls-nXbOxZ/` (haven-config
  incl. themes, shell.json, colors.toml, theme.name, theme-backgrounds,
  backgrounds.json, before/restored desktop screenshots).
- Started from the user's state: stock `omarchy.background` enabled,
  `haven.wallpaper` disabled, Matte Black + Ship At Sea, runtime colors =
  saved theme-001 overlay, backgrounds.json 7jojxy (HDMI-A-2) + lyvq92 (DP-4),
  legacy theme-001/theme-002 (theme.json without `wallpapers`).
- Enabled the per-display service (`_tools/install-plugin.sh --enable`) and
  created a saved theme via CLI `bin/haven theme --display all` → `theme-003`
  ("Theme 3"): `theme.json` contains `wallpapers` with all 4 display entries
  (7jojxy/lyvq92). Themes view (look.sh) showed `16 colors · Dark · 2
  wallpapers` on Theme 3, no suffix on legacy Theme 1/2.
- XWayland test instance (`env -u WAYLAND_DISPLAY DISPLAY=:0 HAVEN_TAB=themes
  bin/haven`, floated/centered 1440×900):
  - Clicked Theme 1 Apply (legacy, no snapshot): colors.toml == theme-001,
    status `✓ Theme applied — Theme 1`; `backgrounds.json` unchanged (still
    lyvq92 on both) — legacy palette-only apply leaves wallpapers untouched.
  - Changed assignments (`bin/haven set lyvq92 --display HDMI-A-2` → both
    displays lyvq92; backgrounds.json updated; desktop screenshot recorded).
  - Clicked Theme 3 Apply (has snapshot): status `✓ Theme applied — Theme 3 ·
    wallpapers restored`; `backgrounds.json` back to 7jojxy (HDMI-A-2) +
    lyvq92 (DP-4); colors.toml == theme-003; service IPC returned the restored
    assignments; Theme 3 row showed `16 colors · Dark · 2 wallpapers` + Active.
  - Clicked `Return to default Omarchy`: stock service + stock colors.
  - Edited backgrounds.json to lyvq92-both, clicked Theme 3 Apply with the
    service off: status `✓ Theme applied — Theme 3 · wallpapers saved
    (per-display service is off)`; backgrounds.json restored to the snapshot
    on disk, palette overlay applied, service stayed stock.
- Restored the user's state: themes dir/backgrounds.json copied back from the
  snapshot (legacy theme-001/002, no theme-003); plugin state already equal to
  snapshot (`omarchy.background` enabled, `haven.wallpaper` disabled,
  shell.json full JSON equal); runtime colors re-applied via
  `haven-theme-apply` from theme-001/colors.toml → byte-identical to snapshot;
  theme name Matte Black / bg Ship At Sea / background link unchanged;
  restored desktop screenshot shows the stock background on both displays.
  Killed the test instance; installed the new build (`_tools/install.sh`, md5
  matches) and restarted the user's app from `~/.local/bin/haven` (pid 56578).
- After the restore, the two existing saved themes (`theme-001`, `theme-002`,
  legacy palette-only) were given the current wallpaper snapshot from
  `backgrounds.json` (7jojxy on HDMI-A-2, lyvq92 on DP-4) in their `theme.json`
  `wallpapers` field — the assignments file was written at the moment
  `theme-002` was saved, so those are their associated wallpapers.
  `shots/themes-wallpapers.png` shows both rows with `16 colors · Dark · 2
  wallpapers`. Scratch backup of the pre-migration legacy `theme.json` files is
  in the round snapshot; deleting `wallpapers` from a `theme.json` reverts that
  theme to palette-only.

## Round 16 — Apply theme / Apply saved theme re-enable the per-display service (2026-12-30, lead)

Symptom reported: with Omarchy defaults active (after `Return to default
Omarchy`), the user picked wallpapers for HDMI-A-2 and DP-4 and clicked
`Apply theme`; the app saved `theme-003` and applied its palette, but the status
showed `✕ Theme applied — Theme 3: wallpaper set failed: HDMI-A-2: Per-display
service isn't installed ...` for both displays and no wallpaper changed
(`theme-003` was saved with the old `wallpapers` snapshot). Root cause:
`apply_display` needs the per-display service, and the service was off; the
saved-theme `Apply` path likewise only wrote `backgrounds.json` without
showing the wallpapers.

Fix: `haven.core.mode.enable_haven_wallpapers()` (details in 01_core/02_ui_shell
check.md); `.RunThemeApply` auto-enables before pending picks and
`.RunApplySavedTheme` auto-enables before restoring a theme with wallpapers;
the Themes OMARCHY card inactive state gets an `Enable Haven per-display
wallpapers` button.

Gates: `_tools/check.sh` ok; `_tools/test.sh` 86/86; `_tools/build.sh` ok;
`_tools/install.sh` installed (md5 `f6fddfb72fab0b982a70316adc891c39` matches);
`python3 -I _tools/links.py` 0 broken.

Live verification (XWayland test instances of the new `bin/haven`; user state
snapshotted in `~/.hermes/cache/scratch/haven-theme-walls-nXbOxZ/state2`):
- Service-off card: launched `HAVEN_TAB=themes` bin/haven with the service
  disabled and stock colors → OMARCHY card `Omarchy defaults are active` + hint
  + button `Enable Haven per-display wallpapers`
  (`shots/themes-omarchy-enable.png`, also `shots/themes-default.png`). Clicked
  it → service enabled (`haven.wallpaper enabled`, `omarchy.background
  disabled`, assignments IPC answers), status `✓ Haven per-display wallpapers
  enabled.`, card switched to the active state with the Return button.
- Saved-theme Apply with service off: clicked `Return to default Omarchy`
  (stock, service off), then Apply on Theme 3 → auto-enabled the service,
  restored `backgrounds.json` (7jojxy HDMI-A-2 / lyvq92 DP-4), colors ==
  theme-003, status `✓ Theme applied — Theme 3 · wallpapers restored`
  (`shots/themes-apply-autoenabled.png`).
- Inspector `Apply theme` with a pending pick and service off (the reported
  flow): clicked `Return to default Omarchy` again; launched `HAVEN_TARGET=1`
  bin/haven (HDMI-A-2), clicked card `zp3p1v` (pending pick for HDMI-A-2, chip
  showed `· zp3p1v`), clicked `Apply theme` → auto-enabled the service,
  downloaded `zp3p1v.png`, HDMI-A-2 → `zp3p1v` (DP-4 stayed `lyvq92`), saved
  `theme-004` with a `wallpapers` snapshot (`HDMI-A-2: zp3p1v`, `DP-4:
  lyvq92`), palette overlay == theme-004, inspector line `✓ per-display
  service active` (`shots/walls-apply-theme-autoenabled.png`).
- Cleanup: killed test instances; restored the `state2` snapshot (themes
  001–003, backgrounds 7jojxy/lyvq92, library/favorites), removed the test
  download `zp3p1v.png`, re-applied the theme-003 palette overlay
  (`colors.toml == theme-003/colors.toml`), service state equal to
  state2/shell.json; installed the new build and restarted the user's app
  (`~/.local/bin/haven`, pid 79507) on workspace 1 at the previous geometry
  `[17,598] 2526×1390`.

## Round 17 — Themed logo: icon + in-app brand tile follow the active theme (2026-12-30, lead)

Feature: the app icon is drawn in the active Omarchy theme's colors through
Omarchy's icon set (papercraft/arcade templates + original fallback as user
overlays in `~/.config/omarchy/icons/`, linked into hicolor by
`omarchy-theme-set-icons`, redrawn by `haven-theme-apply` on every palette
apply), and the in-app rail brand tile gradients from the active saved theme
palette (`brand_gradient` ANSI 12 → 13, fallback accent → violet).

Gates: `_tools/check.sh` ok; `_tools/test.sh` 88/88; `_tools/build.sh` ok;
`_tools/install.sh` installed (md5 `5660c1da4747d21057824cfdcdc13037` matches);
`python3 -I _tools/links.py` 0 broken.

Live verification:
- `_tools/install.sh` created `~/.config/omarchy/icons/papercraft/haven.svg.tpl`,
  `arcade/haven.svg.tpl`, `original/haven.svg`, removed the plain hicolor copy
  and `omarchy-theme-set-icons` drew
  `~/.local/state/omarchy/current/icons/haven.svg` (gradient stops `#a26594` →
  `#bb8fb1` for the active Theme 5/7 palette, H `#f5f1f3`, shadow `#020102`);
  `~/.local/share/icons/hicolor/scalable/apps/haven.svg` is now a symlink to
  that drawn icon.
- Applying Theme 1 via `haven-theme-apply` redrew the icon in its teal palette
  (`#6ac0bd` → `#97c6b6`); restoring the active colors redrew it back
  (`#a26594` → `#bb8fb1`, `colors.toml` byte-identical to the saved active
  copy).
- `omarchy-icons-set original` showed the static blue-violet fallback
  (`#7aa2f7` → `#a78bfa`, link resolves); `omarchy-icons-set papercraft`
  restored the themed icon (`#a26594` → `#bb8fb1`). Icon set back to
  Papercraft.
- Dock screenshot on an empty workspace (`hl.dsp.focus` workspace 2 on
  HDMI-A-2, then back to workspace 1): the Haven H tile is now pink/plum like
  the other themed dock icons (`shots/dock-themed.png`).
- In-app: `look.sh` with the active palette shows the rail H tile in the
  Theme 5/7 pink gradient (`shots/brand-follows-theme.png`).
- Installed the new build and restarted the user's app (`~/.local/bin/haven`,
  pid 104891) on workspace 1 at `[12,598] 2536×1390`; service enabled, active
  palette and saved themes 001–007 untouched.

## Round 18 — Responsive startup: non-blocking network + boot-frame gating (2026-12-30, lead)

Bug (from the user's recording `~/Videos/screenrecording-2026-12-30_02-32-45.mp4`):
on launch the window painted the UI laid out for the 1440×900 initial size in
the top-left of the tiled 2536×1390 window (3 huge skeleton columns, the rest
unpainted) at ~4.3 s and only snapped to the full-width 7-column grid at
~5.8 s — the startup Wallhaven search (and detail/thumbnail curls) ran
synchronously inside the Runner loop, so no redraw happened until curl
returned.

Fix:
- `haven.core.net.start_get` / `poll_get`: detached `sh` subshell + curl
  (`dest.part` → `dest`, `ok`/`fail` marker in `done`, stderr in `err`).
- Runtime: `.RunSearch` / `.RunDetail` start net jobs; `handle_tick` polls
  `poll_net_jobs` and pumps thumbnail downloads (`pump_thumb_jobs`, ≤4
  concurrent); `tick_has_work` covers in-flight jobs; detail-job guard in
  `has_detail_work`.
- Boot gate: `App.viewport_synced` (false in `main`, default true for
  headless); `shell.draw` paints only a flat `boot` row in
  `theme.boot_bg()` (`#161618`) until the first real `scene.vp()` change
  (or 1.2 s grace from `App.boot_ns`); between-turns invalidates on
  `changed || window_changed`.

Gates: `_tools/check.sh` ok; `_tools/test.sh` 91/91; `_tools/build.sh` ok;
`python3 -I _tools/links.py` 0 broken; `_tools/install.sh` installed
(md5 `a77e367c34ad50c02c77d7300054ed58` matches `bin/haven`).

Live verification:
- First-frame capture on the tiled 1.5-scale HDMI-A-2 window (ws 4): mapped
  2536×1390 at 158 ms; first content at ~0.8 s is a single flat tone across
  the whole window (`#161618`, pixel-sampled uniform); wide skeleton at
  ~1.9 s; results + thumbnails at ~2.3 s; full grid at ~2.8 s. No
  wrong-scale frame ever appears.
- Recording analysis: the old build's 1440×900 layout (0 shown, 3-col
  skeleton, 56 % width) at 4.3 s vs the 7-column grid at 5.8 s.
- User confirmed: "Exactly! No need to optimize that further."

## Round 19 — Favorites removed: single Wallpapers feed (2026-12-30, lead)

Feature: favorites deleted (saved themes with wallpapers cover it; it only
cluttered the Wallpapers view). Rail: Wallpapers + Themes. Top bar: title +
subtitle + search (no All/Wallhaven/Favorites tabs). Cards/inspector: no heart
buttons. Storage: no favorites.json load/save; existing files ignored.
Wallpapers view = Wallhaven results with live text filtering; Enter runs a
fresh search; subtitle `<n> shown · <total> on Wallhaven`.

Gates: `_tools/check.sh` ok; `_tools/test.sh` 90/90; `_tools/build.sh` ok;
`python3 -I _tools/links.py` 0 broken; `sh -n` install/uninstall ok;
`omarchy plugin validate shell-plugin/background` ok;
`node shell-plugin/assignment_logic_test.mjs` ok.

Install + live check: `_tools/install.sh` installed (`~/.local/bin/haven` md5
`449bd389e7d68773c0e1e5051b386ecb` matches `bin/haven`); `_tools/look.sh`
reshot `shots/browse.png`, `target-dp4.png`, `target-dp4-exact.png`,
`target-hdmi.png`, `theme-dp4.png`, `themes.png` — vision check confirms rail
shows only Wallpapers + Themes, top bar has title/subtitle + search with no
tabs, no heart overlays on cards or in the inspector, 7 saved themes intact
(`16 colors · Dark · 2 wallpapers`). `shots/favorites.png` kept only because
older check logs reference it. Commit `f8a2f98` pushed to GitHub.

## Round 20 — Per-display wallpapers survive reboot / animated Omarchy themes (2026-12-31, lead)

User report: after reboot Haven's wallpapers flash briefly, then the desktop
returns to Omarchy's default. Diagnosis (evidence from this boot): theme
`vantablack`, `current/background` -> `.../current/theme/backgrounds/0-dot-hands.webp`,
which ships `intros/0-dot-hands.mp4` and `loops/0-dot-hands.mp4`. OWE
(`owed` 0.2.20) watched the link, played the intro (`23:59:52 intro playing`),
then `theme loop: loops/0-dot-hands.mp4`, called
`omarchy-shell background setSuspended true` (`shell background disabled`) and
rendered the loop on `owe-background` layers over both outputs. Round 13's
checks only used intro-only themes (jade-horse), where OWE hands the desktop
back after the clip; a `loops/` video keeps it forever.

Fix (no `/usr/share/omarchy` edits): `shell-plugin/background/shadow-policy.sh`
keeps the global background link on a still copy of the animated theme still
under `~/.local/state/haven/background/` while per-display assignments exist
(directory without sibling intros/loops -> boot intro resolves nothing, OWE
stays `engine: shell`), restoring the original link and removing the copy when
the last assignment clears / via `Return to default Omarchy`
(`mode.blood restore_background_shadow`) / `_tools/uninstall.sh`. Plugin
re-runs the policy on load, assignment changes, `setSuspended(true)`,
`transitionBackground` and on `background` link changes (debounced
`inotifywait` watcher). Docs: DESIGN §7 + acceptance 6, README per-display +
files + dev, CHANGELOG Unreleased, `_shared/research/OMARCHY.md` round-20
notes, 01_core check.

Gates: `_tools/check.sh` ok; `_tools/test.sh` 90/90; `_tools/build.sh` ok;
`bin/haven` md5 `618cd413d9e2bc307a5bea27d8aeaa7c` == `~/.local/bin/haven`;
`python3 -I _tools/links.py` 0 broken; `omarchy plugin validate
shell-plugin/background` ok; `qmllint` ok; `bash
shell-plugin/shadow_policy_test.sh` 34 assertions; `node
shell-plugin/assignment_logic_test.mjs` 19 assertions; `sh -n` uninstall ok.

Live verification (user state kept; before-state snapshot under
`~/.hermes/cache/scratch/haven-shadow-snap-001309/` and
`/tmp/haven-diag/backgrounds.now.json`):
- Manual shadow link (`~/.local/state/haven/background/0-dot-hands.webp`)
  + state file: OWE logged `background symlink now points at ...`,
  `engine: shell`, `renderer parked, the shell draws the still`; granted
  panels returned; `grim -o` + vision on both outputs showed the assigned
  wallpapers (HDMI-A-2 purple sunset `e8p8jw`, DP-4 dark city `o5eldl`);
  `omarchy-theme-bg-boot-intro --resolve-only`/`--resolve-startup` printed
  nothing; `omarchy theme bg current` still `Dot Hands`.
- Installed plugin (`_tools/install-plugin.sh --enable`) + app
  (`_tools/install.sh`); `omarchy restart shell`; plugin log clean; watcher
  `inotifywait -m ... /home/emil/.local/state/omarchy/current` running.
- `omarchy theme bg set .../0-dot-hands.webp` (animated, intro+loop) with the
  shell plugin live: link was shadowed ~200 ms later, OWE logged `intro ended:
  background changed`, stopped the intro, `engine: shell`; `hyprctl layers`
  only `omarchy-background`; screenshots showed the Haven wallpapers still on
  both displays.
- Emptied `backgrounds.json` -> plugin restored link to the theme still,
  deleted copy + state; OWE played the loop (`source_kind: video`,
  `engine: renderer`; `owe status` confirmed) — stock animation back. Restored
  `backgrounds.json` -> shadowed again, OWE `still shell`.
- External `ln -nsf <theme still> <link>` (mimics `omarchy theme set`'s own
  final link write): watcher re-shadowed in ~300 ms; OWE back to
  `still shell`.
- `systemctl --user restart owed` (boot proxy: runs
  `omarchy-theme-bg-boot-intro --resolve-startup`): started in `engine: shell`
  immediately, no intro, no loop; only `omarchy-background` layers.
- `omarchy plugin disable haven.wallpaper` + `shadow-policy.sh ... 0` +
  `omarchy-shell -q background refresh`: printed `restored`, link back at
  `.../theme/backgrounds/0-dot-hands.webp`, state/copy removed,
  `omarchy.background enabled`, OWE `video renderer` (stock loop).
  Then `_tools/install-plugin.sh --enable` restored `haven.wallpaper`:
  link re-shadowed, OWE `still shell`, `background assignments` intact.
- Uninstall shadow restore tested in a sandbox HOME (state dir + fake
  `omarchy`/`omarchy-shell` stubs): `_tools/uninstall.sh` exited 0, restored
  the link from the shadow copy to the theme still and removed the copy/state.
- Running app refreshed: the user's open Haven window (pid 5927) was still the
  old binary (`449bd389…`, `/proc/5927/exe` deleted); killed and relaunched
  `~/.local/bin/haven` (pid 43031, new md5 `618cd413…`, window on ws 1).
- Docs complete: MODEL.md plugin section documents `shadow-policy.sh` + its
  check; DESIGN §7 + acceptance 6; README; CHANGELOG; OMARCHY.md; 01_core
  check. No new `shots/` image because the app UI is unchanged (desktop pixel
  evidence is in `/tmp/haven-diag/`).
- Reboot confirmed by the user on 2026-12-31 (uptime 1 min): link still
  `~/.local/state/haven/background/0-dot-hands.webp`, origin in
  `background-shadow`, `omarchy theme bg current` = `Dot Hands`, `owe status`
  `still shell intro false`, this boot's owed journal only `Started owe
  wallpaper engine daemon` + `engine: shell` (no intro/loop),
  `haven.wallpaper enabled` / `omarchy.background disabled`. Desktop shows the
  Haven wallpapers.

---

## Release 0.0.4 (2026-12-31)

- `package.blood` version `0.0.3` → `0.0.4`; README header/changelog updated.
- Includes Unreleased work since 0.0.3: favorites removed (single Wallpapers
  feed), responsive startup (non-blocking network + boot frame), themed logo
  (Omarchy icon-set templates + in-app brand tile), Return to default Omarchy
  (OMARCHY card, re-enable on apply), saved themes snapshots of per-display
  wallpapers, and round 20 (per-display wallpapers survive reboot with
  animated Omarchy theme backgrounds via `shadow-policy.sh`).
- Gate after version/docs edits: `_tools/check.sh` ok, `_tools/test.sh` 90/90,
  `_tools/build.sh` ok, `links.py` 0 broken, plugin validate + qmllint clean,
  `bash shell-plugin/shadow_policy_test.sh` 34 assertions,
  `node shell-plugin/assignment_logic_test.mjs` 19 assertions, `sh -n`
  install/uninstall ok; installed `~/.local/bin/haven` md5 matches `bin/haven`.
- Screenshots refreshed after the release for the themed-logo build
  (`shots/browse.png`, `target-dp4.png`, `target-dp4-exact.png`,
  `target-hdmi.png`, `theme-dp4.png`, `themes.png` via `_tools/look.sh`):
  current profile has theme-012 active, so the rail brand tile samples
  `(157,130,181)…(220,164,229)` = ANSI 12 `#b091ca` → 13 `#d29cda` gradient
  (pixel-sampled, identical on all six); status lines now `✓ per-display
  service active`, display chips show `e8p8jw`/`o5eldl`, Themes shows
  `12 saved themes` and the active OMARCHY card.
- Added `shots/app-grid-themed.png` (app grid opened from the bar/dock button,
  cropped to the frosted panel with its search field and border, no desktop
  bleed) on the teal palette of active saved theme-001: Haven icon tile pixels
  `(115,193,188)→(143,193,178)` match the rendered
  `~/.local/state/omarchy/current/icons/haven.svg` gradient
  `#6ac0bd → #97c6b6` (`icon_main`/`icon_main_end`), and all 28 icons follow
  the theme palette; README references it in the Themed logo bullet. Grid
  closed afterwards; background link still the shadow copy (`owe` still/shell).
- Post-publish: the screenshot-refresh commits and `shots/app-grid-themed.png`
  were pushed after the first release publish; the `v0.0.4` tag was updated to
  include them and the release notes embed the app-grid shot (main raw URL).
- Release notes also embed `shots/themes.png` (OMARCHY card with `Return to
  default Omarchy`, saved themes list); README themes caption names the OMARCHY
  card/button.
- README intro + release notes add the "Try it, return whenever you like"
  paragraph and the `Return to default Omarchy — no lock-in` bullet wording:
  Haven never edits `/usr/share/omarchy`; one click returns stock backgrounds,
  animated themes and colors while kept themes/wallpapers remain, one click
  re-enables Haven; uninstall.sh / --purge for a clean exit.
- README split: `README.md` is now the short GitHub front page (hero, try-it/
  return-anytime promise, why-you'll-like-it bullets, screenshot table incl.
  Themes/OMARCHY card + app grid, install, link); the detailed docs moved to
  `README.extended.md` ("for nerds": architecture, CLI, plugin internals,
  theme pipeline, checks, rollback, update notes) with a pointer back.
  CONTEXT.md line 6 + MODEL.md ownership tables name both files; links.py 45
  inputs 0 broken.

## Round 21 — Truthful NSFW purity + real search facts (2026-12-31, lead)

User report: "one thing that isn't true NSFW support" — selecting NSFW showed
SFW cards; also asked whether there is a real Wallhaven API integration and
whether real search is possible.

Facts verified live against the Wallhaven API v1 (2026-12-31):
- Integration is real: `src/core/wallhaven.blood` builds `search_url` /
  `detail_url` (`https://wallhaven.cc/api/v1/search` + `/w/<id>`, curl via
  `haven.core.net`); `search_url` carries categories, purity,
  sorting/order/topRange, `q`, colors, atleast/ratios/resolutions, page, seed
  and `apikey`; real server-side search is the API's `q` parameter (tags,
  `@user`, `id:…`, `type:png`, `like:<id>`), wired to Enter in the search box
  (typing filters loaded results live). Verified: `q=cyberpunk` purity=100 →
  total 1,862; CLI `_tools/run.sh search cyberpunk --display all --limit 3`
  returned `6lgl8q`, `vpvg7m`, `ogv93m`.
- NSFW needs a key: purity=100 no key → total 50,812 (all `sfw`);
  purity=110 no key → total 60,914 (`sfw`+`sketchy`, works keyless);
  purity=111 no key → total 60,914 (identical to 110 — silent downgrade, no
  error from the API). No API key configured here (no `WALLHAVEN_API_KEY`,
  no `~/.config/haven/config.json`).

Fix:
- `haven.ui.state.App.nsfw_needs_key()` + `classify_error` copy (see
  02_ui_shell check Round 21); `runtime.blood` `.RunSearch` skips the request
  and shows `Wallhaven needs an API key for NSFW.` / `Set WALLHAVEN_API_KEY or
  api_key in ~/.config/haven/config.json, or pick Sketchy.` with `Retry`.
- Docs: DESIGN copy deck row + §7 note (real `q` search on Enter; NSFW
  key rule); `README.extended.md` purity/search/API-key wording + 91 tests;
  front `README.md` "Built for picking" mentions Enter runs a real Wallhaven
  search and NSFW needs a free API key; `CHANGELOG.md` new `## Unreleased`
  entry. `_shared/research/WALLHAVEN.md` already documented the silent
  downgrade.

Gates: `_tools/check.sh` ok; `_tools/test.sh` 91/91; `_tools/build.sh` ok;
installed `~/.local/bin/haven` md5 `2a840d08fdee865fd7abd996b9275fa5` ==
`bin/haven`; `python3 -I _tools/links.py` 0 broken.

Live UI check (XWayland test instance, user's window untouched):
- `env -u WAYLAND_DISPLAY DISPLAY=:0 HAVEN_TARGET=1 bin/haven`, floated and
  centred; clicked the Purity chip via `/tmp/xclick` at X root (1884, 785).
- Click 1: chip `Purity Sketchy`, subtitle `24 shown · 56,382 on Wallhaven`
  (real Sketchy-keyless results); screenshot `/tmp/haven-diag/nsfw2.png`.
- Click 2: chip `Purity NSFW`, subtitle `0 shown · 0 on Wallhaven`, results
  area shows `!` error state: `Wallhaven needs an API key for NSFW.` + hint
  `Set WALLHAVEN_API_KEY or api_key in ~/.config/haven/config.json, or pick
  Sketchy.` + `Retry`, inspector `Select a wallpaper to preview it here.`;
  screenshot `/tmp/haven-diag/nsfw3.png`. Test instance killed; user's native
  app restarted onto the new binary (pid 50481, md5 `2a840d0…`, window ws 11).
- Note: real NSFW results need the user to set `WALLHAVEN_API_KEY` or
  `api_key` in `~/.config/haven/config.json`; not set on this machine.

## Round 22 — Purity popover + API key field live check (2026-12-31, lead)

- Built/installed: `_tools/build.sh` ok, `_tools/install.sh` ok, `bin/haven` md5
  `e8356127b40e3adec51b91852000aca1` == `~/.local/bin/haven`.
- Live UI check in a sandboxed XWayland instance so the user's real config was
  never touched: `env -u WAYLAND_DISPLAY DISPLAY=:0 HOME=/tmp/haven-pop-home
  XDG_CONFIG_HOME=/tmp/haven-pop-home/.config XDG_CACHE_HOME=... HAVEN_TARGET=1
  bin/haven` (real `~/.config/haven/` has no config.json before/after).
  Window floated/centred (`xwin-geom` origin 3840,843 · 1440×900); clicked via
  `/tmp/xclick`, moved `/tmp/xmove`, typed `/tmp/xkey`.
- Click on the `Purity SFW` chip at image (711,131) → popover opens directly
  under the chip, left edge aligned to the chip, covering the grid cards (no
  layout shift): options `SFW` (selected, accent), `Sketchy`, `NSFW` greyed
  (text pixel max `(69,78,95)`), divider, `API KEY`, field placeholder
  `wallhaven API key…`, note `Saved to ~/.config/haven/config.json`
  (`/tmp/haven-diag/pop2.png`, crop `pop2_crop.png`).
- Hover over the greyed NSFW option → amber hint `NSFW requires an API key`
  appears between options and divider; leaves on exit (`/tmp/haven-diag/pop3b.png`).
- Click the field at image (795,276), type `wktest123` → field shows
  `wktest123`, NSFW text brightens to `(148,160,184)` (enabled), and sandbox
  `config.json` = `{"api_key":"wktest123","wallpaper_dir":""}`
  (`/tmp/haven-diag/pop4.png`).
- Click NSFW at image (813,189) → popover closes, chip reads `Purity NSFW`,
  search runs with `apikey=wktest123`; Wallhaven answers 401 Unauthorized →
  error state `Wallhaven didn't answer.` (`/tmp/haven-diag/pop5.png`) — the
  expected failure for a fake key.
- Test instance killed; user's native instance restarted on the new binary
  (pid 91300, md5 `e8356127…`); no `WALLHAVEN_API_KEY` set on the machine.
- Gates after docs: `_tools/check.sh` ok, `_tools/test.sh` 93/93,
  `python3 -I _tools/links.py` 0 broken.

## Round 23 — Wallhaven search live check (2026-12-31, lead)

- Reproduced the bug before the fix: in a sandboxed XWayland instance
  (`HOME=/tmp/haven-pop-home2 ...`) typed `cyberpunk` in the search field and
  pressed Enter (`/tmp/xkey`, `/tmp/xpress Return`); subtitle showed
  `0 shown · 1,296 on Wallhaven` with `No wallpapers match these filters.` —
  the API had answered 1,296 hits but the local filter hid all 24 loaded
  cards (items arrive without tags).
- Root cause + fix in 02_ui_shell check Round 23 (`query_submitted` gates the
  local filter; `detail_url` `?apikey=` fix). Aether's `WallpapersScreen.svelte`
  submits on Enter and renders the server results without local filtering —
  adopted that model.
- After rebuild/install (`bin/haven` md5 `cc1449b21a4e58c6047ec5d43c151cce`):
  same sandbox flow → subtitle `24 shown · 1,296 on Wallhaven`, 4×6 grid of
  cyberpunk results (`6lgl8q` selected, tags include `Cyberpunk 2077`,
  `cyberpunk`, `neon`), `Load more` visible, field `cyberpunk` with caret;
  screenshot `/tmp/haven-diag/s21.png`.
- CLI sanity: `_tools/run.sh search cyberpunk --display HDMI-A-2 --limit 3`
  → `6lgl8q`, `vpvg7m`, `6l7887`.
- Test instance killed; user's native instance restarted on the new binary
  (pid 99579, md5 `cc1449b2…`); user confirmed "it works :)".
- Gates: `_tools/check.sh` ok; `_tools/test.sh` 95/95; `_tools/links.py`
  0 broken; docs updated (DESIGN §7, CHANGELOG Unreleased, README/extended).

## Round 24 — Easy requirements + packaging paths (2026-12-31, lead)

- README front page Install now opens with a linked **Requirements** table
  (Omarchy → omarchy.org; Blood 0.0.25 → github.com/anomalyco/blood + installer
  / mise; wgpu-native v29 → gfx-rs/wgpu-native releases, fetched by
  `_tools/setup-wgpu.sh`; `git clang curl imagemagick unzip` pacman line) and a
  3-step copy-paste Quick start; extended README links the same resources.
  Every external link checked with curl (all 200).
- Packaging exploration committed (`c6c1beb`): `_tools/package-release.sh`
  builds `dist/haven-0.0.4-linux-x86_64.tar.gz` (5,000,908 bytes, sha256
  `98e13e57b8e3292d94ac02b2ba6b0e6c73a23a77664257511e30e322370c67bd`) +
  `SHA256SUMS`, rewrites pkgver/sha256sums in both PKGBUILDs; drafts in
  `packaging/omarchy-pkgs/` (recommended: Omarchy's own repo → `sudo pacman -S
  haven`) and `packaging/aur/PKGBUILD` (optional `haven-bin`), mise path
  `mise use -g github:GitmanIII/haven`, full notes in `packaging/README.md`.
- Verified this round: `sh -n` on install/plugin/uninstall/setup-wgpu/
  package-release, `bash -n` on both PKGBUILDs, `_tools/package-release.sh` ran
  and produced the tarball above (contents: bin/haven, bundled
  libwgpu_native.so, assets, shell-plugin, _tools, docs), `_tools/check.sh` ok,
  `_tools/test.sh` 95/95, `_tools/links.py` 24 files / 48 inputs 0 broken,
  `git status` clean, `origin/main` = c6c1beb + this commit.
- Open items before submitting a package: add a `LICENSE` (drafts assume MIT),
  upload the tarball + SHA256SUMS to a release, then PR to omacom/omarchy-pkgs
  (and AUR if wanted).

## Round 25 — MIT LICENSE + release assets (2026-12-31, lead)

- Added `LICENSE` (MIT, Copyright (c) 2026 GitmanIII) at the repo root;
  packaging/README step 1 + checklist updated (LICENSE ticked, tarball upload
  ticked), README/extended note MIT, CHANGELOG Unreleased entry.
- Rebuilt with `_tools/package-release.sh` → `dist/haven-0.0.4-linux-x86_64.tar.gz`
  (5,002,936 bytes, sha256
  `9bcb2675632ee3ce49021262a1264f89875acde58226e78bf830067f59b92d03`; tar now
  contains `LICENSE`, READMEs, CHANGELOG, bin/haven, bundled libwgpu_native.so,
  assets, shell-plugin, _tools, wgpu licenses) + `SHA256SUMS`; script rewrote
  `pkgver=0.0.4` / `sha256sums=('9bcb2675…')` in both PKGBUILDs.
- Uploaded both assets to GitHub release `v0.0.4`:
  `haven-0.0.4-linux-x86_64.tar.gz` (5,002,936 bytes) and `SHA256SUMS`; remote
  download sha256 re-checked = `9bcb2675…` matching `SHA256SUMS`.
- `v0.0.4` tag moved to this commit so tagged files include LICENSE + packaging;
  release notes get a Release assets section (mise/direct download).
- Gates: `_tools/check.sh` ok; `_tools/test.sh` 95/95; `_tools/links.py` 0
  broken; `git status` clean.

## Round 26 — Requirements wording: Omarchy recommended, wgpu-native is build-time only (2026-12-31, lead)

- Verified on this machine: Omarchy ships Hyprland + Quickshell + `jq`, but
  **not** wgpu-native (`pacman -Ql omarchy | grep wgpu` empty; the only copy is
  `~/.local/wgpu-native` from `_tools/setup-wgpu.sh`).
- README front Requirements table now says: built for/recommends
  [Omarchy](https://omarchy.org) (includes Hyprland, Quickshell, `jq`);
  *build-time* rows (Blood 0.0.25, wgpu-native v29 fetched by
  `_tools/setup-wgpu.sh`, git/clang/curl/imagemagick/unzip) are only needed to
  build from source — release tarball / mise bundle them, so only Omarchy is
  needed there. Extended README Run it carries the same facts.
- Rebuilt/uploaded `v0.0.4` assets after the README change: tarball sha256
  `34ddf4eb904e0ba31c044028a0712bc690114bde8c4b4f2ee262ba6a9ba2d434`
  (PKGBUILDs refreshed by the script); `_tools/links.py` 0 broken, check ok.

## Round 27 — README Install restructured into two clear options (2026-12-31, lead)

- Front README Install now reads: "There are two ways to install it."
  **Option 1 — use a release (easiest, nothing to compile)**: only Omarchy is
  needed; `mise use -g github:GitmanIII/haven` or the release tarball +
  `_tools/install.sh --plugin --enable`. **Option 2 — build from source**:
  requirements table (Omarchy; Blood 0.0.25; wgpu-native v29 fetched by
  `_tools/setup-wgpu.sh`, "Omarchy doesn't include it"; git/clang/curl/
  imagemagick/unzip) followed by the copy-paste commands. Removed the
  "rows marked build-time" phrasing. Extended README Run it lead-in reworded
  the same way.
- Rebuilt/uploaded `v0.0.4` tarball after the doc change: sha256
  `8ee78f01aaf16ce16124e96f7e1a0309f47cfc129747145fbc2eda7bb9fddeae`
  (PKGBUILDs refreshed); gates `_tools/check.sh` ok, 95/95 tests, links 50
  inputs 0 broken; tag `v0.0.4` moved to this commit.

## Round 28 — Front README keeps only the release path; build-from-source + mise uninstall (2026-12-31, lead)

- Front `README.md` Install: only the release path — Omarchy needed, `mise use -g
  github:GitmanIII/haven` or release tarball + `_tools/install.sh --plugin
  --enable`; one line points to `README.extended.md#run-it` for building from
  source. Build-from-source requirements table + copy-paste steps + build
  troubleshooting (wgpu-native missing / blood not on PATH / unshare) all live
  in `README.extended.md` Run it now.
- Updating/Uninstalling include mise: `mise upgrade github:GitmanIII/haven`,
  `mise uninstall github:GitmanIII/haven` alongside `_tools/uninstall.sh
  [--purge]`; extended rollback section + packaging/README mise block note the
  same. Front troubleshooting keeps only release-relevant items (plugin,
  palette helper, NSFW key — now mentions the Purity popover field).
- Rebuilt/uploaded tarball sha256
  `96cff95afe42542a19a5bb10bce885d7de583d79fc9152121ce17679d7ee93d2` (remote
  verified; PKGBUILDs refreshed); `_tools/check.sh` ok, 95/95 tests,
  `links.py` 24 files / 51 inputs 0 broken; tag `v0.0.4` moved.
