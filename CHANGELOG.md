# Changelog

## Unreleased

- **MIT LICENSE + release assets** — added `LICENSE` (MIT, copyright
  GitmanIII). Release `v0.0.4` now carries
  `haven-0.0.4-linux-x86_64.tar.gz` and `SHA256SUMS`; `mise use -g
  github:GitmanIII/haven` installs from it, and the draft Omarchy-repo/AUR
  recipes have the checksum filled in.
- **Requirements clarified** — README says Haven is built for and recommends
  Omarchy (which includes Hyprland, Quickshell and `jq`); Blood 0.0.25,
  wgpu-native v29 (`_tools/setup-wgpu.sh`; not shipped by Omarchy) and the
  build tools are marked *build-time* — release tarball/mise bundle them, so
  they only need Omarchy.
- **Install docs restructured** — the front README now covers only the release
  path (only Omarchy needed; `mise use -g github:GitmanIII/haven` or the tarball)
  and points build-from-source (requirements + copy-paste steps + build
  troubleshooting) to `README.extended.md#run-it`. Updating/Uninstalling include
  mise commands (`mise upgrade github:GitmanIII/haven`, `mise uninstall
  github:GitmanIII/haven`) alongside the checkout/tarball `_tools/uninstall.sh`.
- **Easy requirements + packaging paths** — README now opens Install with a
  linked Requirements table (Omarchy, Blood 0.0.25, wgpu-native v29, build
  tools) and a copy-paste Quick start; extended notes link the same resources.
  `_tools/package-release.sh` builds a self-contained release tarball (bundled
  wgpu-native, `$ORIGIN` rpath) plus `SHA256SUMS` and refreshes the draft
  PKGBUILDs; `packaging/README.md` lays out the install channels: Omarchy's
  package repo (`sudo pacman -S haven`; recommended), mise
  (`github:GitmanIII/haven`), direct download, and an optional AUR `haven-bin`
  (drafts in `packaging/aur/` and `packaging/omarchy-pkgs/`).
- **Wallhaven search (`q`) now shows its results** — the live text filter was
  re-applying the typed query to the server's results, but search items arrive
  without tags and Wallhaven matches more than literal text, so every result
  was hidden (`0 shown · 1,296 on Wallhaven`). `App.query_submitted` records
  the query Wallhaven just answered: while the field matches it, results are
  shown as returned; editing the field resumes the local filter until Enter.
  Same model as Aether's Wallhaven source (server search on submit, no local
  filter of those results). Also fixed `detail_url` to use `?apikey=` instead
  of `&apikey=`.
- **NSFW purity asks for a Wallhaven API key instead of lying** — Wallhaven's
  API silently downgrades `purity=111` to SFW+Sketchy without a key (same
  60,914 results as `110`), so selecting `NSFW` with no key showed SFW cards
  under an NSFW chip. Haven now skips the request and shows `Wallhaven needs an
  API key for NSFW.` / `Set WALLHAVEN_API_KEY or api_key in
  ~/.config/haven/config.json, or pick Sketchy.` (`App.nsfw_needs_key` +
  runtime `RunSearch` guard); Sketchy stays keyless. Docs also spell out that
  Enter in the search box runs a real Wallhaven `q` search (tags, `@user`,
  `id:…`, `type:png`, `like:<id>`), while typing filters loaded results live.
- **Purity popover with a built-in API key field** — clicking the Purity chip
  opens a panel with SFW / Sketchy / NSFW and an `API KEY` input (saved live to
  `~/.config/haven/config.json`, no env var needed). NSFW is greyed until a
  key is stored and shows `NSFW requires an API key` on hover; picking an
  option closes the panel and re-runs the search; clicking outside or Escape
  closes it. The window root is now a stack hosting this overlay; ids under
  `root` gained a `layout` segment.

## 0.0.4 — 2026-12-31

- **Per-display wallpapers survive reboot and animated Omarchy themes** —
  Omarchy plays a theme's animated background (a still with sibling
  `intros/`/`loops/` videos) through OWE, and OWE suspends the shell
  background service while the video plays. Right after login with an animated
  theme (`vantablack` / `0-dot-hands`) the desktop flashed the Haven wallpapers
  and then fell back to the theme loop video for good. While any per-display
  assignment exists, the plugin now runs
  `shell-plugin/background/shadow-policy.sh` to keep
  `~/.local/state/omarchy/current/background` pointing at a still copy of the
  same image under `~/.local/state/haven/background/` (a directory without
  sibling videos): OWE treats it as a plain still, the boot intro resolves no
  clip, and `haven.wallpaper` keeps drawing the per-display wallpapers. The
  original target is recorded in `~/.local/state/haven/background-shadow` and
  restored when the last assignment is cleared, when `Return to default
  Omarchy` disables the plugin (`haven.core.mode.return_to_default`), and by
  `_tools/uninstall.sh`, so stock animated backgrounds play again. The plugin
  re-runs the policy on startup, on assignment changes, on `setSuspended(true)`
  and on `background` link changes (debounced `inotifywait` watcher, so
  `omarchy theme set`'s own link write is caught); the previous copy is removed
  when the background switches and non-animated backgrounds need no copy
  (`omarchy theme bg current` keeps reporting the same name). Tests: new
  `shell-plugin/shadow_policy_test.sh` (34 assertions); 90 Blood tests
  unchanged.
- **Favorites removed** — favorites are gone now that saved themes snapshot
  their per-display wallpapers; the feature only cluttered the Wallpapers view.
  Removed: the rail Favorites button (`Nav.Favorites`), the heart buttons on
  cards and in the inspector title row (`Msg.Favorite`), the
  `All`/`Wallhaven`/`Favorites` tab strip (`SourceTab`, `Msg.Tab`), the
  `favorites.json` load/save (`haven.core.store.load_favorites`/
  `save_favorites`, `paths.favorites_file`), `App.favorites`/`tab`/
  `toggle_favorite_at`/`is_favorite`/`source_label`/`merged_items`/`tab_count`
  and the `favorite` fields of `CardVm`/`InspectorVm`. The Wallpapers view is
  now a single Wallhaven results feed: typing filters the visible results live,
  Enter runs a fresh Wallhaven search, the subtitle is
  `<n> shown · <total> on Wallhaven`, and rail `Wallpapers`/`Themes` switch
  views keeping results and selection. Local downloads still stay in
  `~/Pictures/Haven` and never appear in the grid. Tests: 90 total (favorites
  tests removed, remaining ones updated for the single feed).
- **Startup shows the right scale from the first frame** — launching on a
  tiled/scaled monitor used to flash the UI laid out for the 1440×900 initial
  window (three huge skeleton columns in the top-left, the rest unpainted) for
  about a second while the startup search blocked the loop. Network work is
  now non-blocking: `haven.core.net.start_get`/`poll_get` run curl in a
  detached `sh` subshell writing body / `.err` / `done` markers under
  `~/.cache/haven/net/`; the UI starts and polls search, detail and up to four
  thumbnail downloads from the 40 ms tick (`poll_net_jobs`,
  `pump_thumb_jobs`, `App.search_job` / `detail_job` / `thumb_jobs`). Until
  the compositor's real window size is seen (`App.viewport_synced`, set by
  the between-turns viewport check, 1.2 s grace for floating windows)
  `shell.draw` paints only the host clear tone (`theme.boot_bg()`), and the
  loop invalidates on viewport changes, so the first real frame already has
  the final width. Search/detail/thumbnail loads and resizes no longer freeze
  the UI. Tests +3 (91 total).
- **The Haven logo follows the active theme** — the app icon is now drawn in
  the active theme's colors through Omarchy's icon sets: `assets/haven.svg.tpl`
  (papercraft: gradient tile, hard shadow, pale Wave-H cut-out) and
  `assets/haven-arcade.svg.tpl` (arcade pixel template) are installed as user
  overlays in `~/.config/omarchy/icons/{papercraft,arcade}/`, the plain
  `haven.svg` becomes the `original` set fallback, and `_tools/install.sh`
  replaces the static hicolor copy with Omarchy's link into
  `~/.local/state/omarchy/current/icons/haven.svg` (redrawn on every palette
  apply via `omarchy-theme-set-icons`). The in-app rail brand tile now
  gradients from the active saved theme palette (`App.brand_palette`,
  `haven.ui.theme.brand_gradient`, ANSI 12 → 13) instead of the fixed
  accent → violet, which remains the fallback when no theme is active.
  `_tools/uninstall.sh` removes the overlays and redraws icons. Tests +2
  (88 total).
- **Applying themes re-enables Haven's per-display service when it is off** —
  after `Return to default Omarchy`, `Apply theme` with pending display picks
  used to fail every display (`Per-display service isn't installed`) and save a
  theme whose `wallpapers` snapshot was stale; `Apply` on a saved theme only
  wrote wallpapers to disk. Both flows now bring the service back first
  (`haven.core.mode.enable_haven_wallpapers`: Omarchy's own `rescanPlugins`,
  `plugin enable haven.wallpaper`, stock switched off, `reloadPlugins`, wait
  for the assignments IPC), then apply. The Themes `OMARCHY` card's inactive
  state replaces the CLI hint with an `Enable Haven per-display wallpapers`
  button (`Msg.EnableHavenWallpapers`); saved-theme apply reports `·
  wallpapers restored` or `· wallpapers saved (<enable error>)`. Adds
  `plugin_installed_in`, `enable_haven_wallpapers` (core),
  `App.begin_enable_haven`/`finish_enable_haven`, the `enable_haven` card
  button via shared `mode_action_button`; tests +2 (86 total), headless Themes
  card test covers the Enable button click.
- **Saved themes now include their wallpapers** — saving a Haven theme (from
  the inspector's `Apply theme`, the CLI `haven theme`, or re-saving an
  existing palette) snapshots the current per-display assignments from
  `~/.config/haven/backgrounds.json` into `theme.json` under `wallpapers`
  (`version` + `displays`). Applying a saved theme restores both its palette
  overlay and those wallpapers: writes `backgrounds.json`, refreshes the
  background service (`omarchy-shell -q background refresh`), replaces the
  app's assignments, clears stale pending picks and re-keys the palette
  source; status is `✓ Theme applied — <name> · wallpapers restored` (or
  `✓ Theme applied — <name> · wallpapers saved (per-display service is off)`
  when the service is off). Legacy palette-only themes (no `wallpapers` field)
  still apply the palette only and leave wallpapers untouched. Theme rows show
  `16 colors · Dark · <n> wallpapers` when a snapshot is present. Adds
  `SavedTheme.wallpapers`, `haven.core.theme.has_wallpaper_snapshot`, snapshot
  save/restore in `save_theme`/`apply_saved_theme`,
  `App.restore_saved_theme_wallpapers`, `theme_wallpaper_count` and
  `theme_meta_line`; tests +1 core, +2 shell (84 total).
- **Return to default Omarchy from the Themes tab** — the new `OMARCHY` card in
  the Themes view has a `Return to default Omarchy` button that disables the
  `haven.wallpaper` clone (restoring stock `omarchy.background`), ensures
  `omarchy.background` is enabled, and clears Haven's palette overlay with
  `omarchy theme refresh` — using only Omarchy's plugin/theme commands (no
  `shell.json`, menu or picker edits). Haven stays installed with its saved
  themes and downloads; status shows `✓ Returned to default Omarchy.`, the card
  switches to `Omarchy defaults are active` with the
  `_tools/install-plugin.sh --enable` re-enable hint and no button, saved
  themes lose their `Active` badge, and single-display Set reports the
  readable service message while the service is off. Adds
  `src/core/mode.blood` (`return_to_default`, path/overlay/plugin-list
  helpers), `Msg.ReturnToDefaultOmarchy`/`RunReturnToDefaultOmarchy`,
  `App.mode_busy` + `begin_return_default`/`finish_return_default`; theme and
  return actions block each other while busy. Tests: +1 core, +3 shell
  (81 total).
- **Black desktop after built-in Omarchy wallpaper/theme fixed** — root cause
  was Haven's cloned background plugin `pruneNativeSizes()` dropping the
  assigned wallpaper paths' native sizes after any ordinary stock transition,
  making `decodeSize()` zero (`BackgroundMedia.source=""`, transparent/black
  layer); saved Haven theme apply didn't re-probe sizes, while creating a new
  theme with pending picks called `background refresh` and recovered.
  `shell-plugin/background/Background.qml` now retains assigned paths in
  `pruneNativeSizes()`, has `assignedPaths()`/`refreshAssignedSizes()` to
  re-probe assigned sizes and clear broken flags on refresh/theme apply/
  config changes, and `assets/haven-theme-apply.sh` calls
  `omarchy-shell -q background refresh` after `shell applyTheme`. Stock
  Omarchy theme/wallpaper picker remains enabled and functional (no
  `/usr/share` edits); per-display assignments survive built-in theme and
  wallpaper changes, and saved Haven themes reapply without black.
- **Clean uninstall/rollback (`_tools/uninstall.sh`)** — disables
  `haven.wallpaper`, restores stock `omarchy.background`, refreshes the active
  stock theme if Haven's palette overlay is active, removes Haven app/helper/
  plugin files; `--purge` also removes Haven config/state/cache/downloads (with
  background-link safety). Docs include Omarchy-update sync notes
  (`diff` stock vs cloned `Background.qml`, restart shell after QML edits).
- **Separate Themes rail tab + naming + delete** — saved Haven themes moved out
  of Favorites into their own **Themes** rail destination (glyph ◈, top bar
  title `Themes` + `<n> saved theme(s)`, full-width scrollable list; no display
  strip/filter/inspector). Each theme row shows its 16 swatches, custom name,
  meta (`16 colors · Dark/Light`), an `Apply` button (or accent `Active`
  badge), and a `Delete` button that removes the theme folder from
  `~/.config/haven/themes/` and clears the active id. The inspector's
  `THEME PALETTE` block now has a `THEME NAME` input (optional, placeholder
  `Theme name (optional)`); applying saves that trimmed name (or auto `Theme
  N`), renames an existing identical palette/mode when a new name is typed,
  and clears the field after success. CLI adds `--name NAME` to `haven theme`.
  Favorites returns to favorite wallpapers only (`Favorites · N saved`).
- **Saved Haven themes** — applying a palette saves it as a Haven-owned theme
  folder `~/.config/haven/themes/theme-NNN/` (`theme.json` with
  id/name/light/16 colors + generated `colors.toml`); identical palettes/modes
  reuse the folder, otherwise themes are auto-named `Theme 1`, `Theme 2`, ….
  Themes live in their own rail tab where they can be re-applied with the
  Haven overlay helper or deleted directly (`Delete`); status/CLI copy is
  `Theme applied — <theme name>`.
- **Target switch updates wallpapers for that monitor; selecting keeps page/scroll**
  — clicking/switching a display target automatically restores its cached
  pages if present, otherwise runs a fresh search with that monitor's
  resolution/orientation constraint (no need to click the Resolution chip).
  Selecting a wallpaper card, choosing a pending pick, or applying/setting a
  wallpaper never clears the loaded page or resets the exact scroll offset.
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
- **Haven overlay instead of an Omarchy theme** — `Apply theme` / `haven theme`
  writes/updates a Haven theme folder and applies it as a palette overlay on
  the active Omarchy runtime theme through the installed helper
  `~/.local/lib/haven/haven-theme-apply`; no `~/.config/omarchy/themes/haven`
  entry, no Omarchy picker clutter, and `theme.name`/background/stock files are
  untouched. Selecting any Omarchy theme or `omarchy theme refresh` clears the
  overlay. Tokyo Night + Liftoff restored on this machine.
- **Tests/docs** — 77 Blood tests (core naming/rename/delete/CLI `--name` +
  saved-theme folders/load/dedupe/active detection + apply helper; shell
  Themes tab/rail clicks/apply/delete/empty/error scenes, naming hot-box,
  target-switch requery/restore + select-preserves-scroll, local tab/count
  removals; cards
  inspector `THEME NAME` field/edit emits `ThemeNameEdited`), DESIGN/MODEL/
  README/CONTEXT/COLOR/OMARCHY updated; live screenshots refreshed including
  `shots/themes.png` (wallpapers, favorites-only, themes, target and theme
  shots).
- **Check** — `_tools/check.sh`, `_tools/test.sh` 77/77, `_tools/build.sh`,
  `_tools/install.sh`, `links.py` clean, plugin assignment test 19 assertions
  (prune-native-size regression covered); live CLI `haven theme --display
  DP-4 --name "Dawn Test"` saved/applied `theme-003` with that name, restored
  the user's active `theme-002` overlay, and removed the test theme; live
  built-in wallpaper/theme transitions verified assigned displays stay
  visible, saved Haven theme apply stays visible; user themes/assignments
  preserved.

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
