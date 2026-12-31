pass

# 02_ui_shell check — app state, shell layout, Runner loop

## Theme palette follow-up (2026-12-28)

Implemented per `MODEL.md` § "Follow-up: theme palette — 02_ui_shell":

- `src/ui/state.blood` — `App` theme fields + exact helpers: `fix_theme_source`,
  `theme_source_paths`, `theme_source_key`, `set_theme_source`,
  `ensure_theme_palette` (busy guard, empty-key error, cache hit, loading/request
  pivot, scheduled `.RunThemeExtract`), `finish_theme_extract`, `fail_theme_extract`,
  `begin_apply_theme` (blocked on busy/loading/<16 colors), `finish_apply_theme`
  (status Good/Bad), and `inspector_vm` copies the five theme fields.
- `src/ui/runtime.blood` — `HAVEN_THEME_SOURCE=mixed|<index>` dev hook; startup
  `fix_theme_source` + `ensure_theme_palette` alongside initial search; `.ThemeSource`,
  `.ApplyTheme`, `.RunThemeExtract` (calls `haven.core.extract.extract_palette`),
  `.RunThemeApply` (calls `haven.core.theme.apply_theme`); palette refresh after
  successful `.RunApply` / `.RunClearDisplay` and `.Refresh`.
- `tests/ui_shell_tests.blood` — theme source validation/paths, cache hit/miss and
  extract scheduling/loading transitions, apply blocking/status/inspector VM fields
  (all under `provide { std.sys.Env.Test }`; no real `omarchy` or theme writes).

| Command | Result |
|---|---|
| `_tools/check.sh` | `ok: check` |
| `_tools/test.sh -k "haven.tests.shell"` | 16 picked, 16 passed, 0 failed, 0 refused |
| `_tools/build.sh` | `ok: built haven.main -> bin/haven` |
| `_tools/test.sh` | 53 picked, 53 passed, 0 failed, 0 refused |
| `python3 -I _tools/links.py` | 22 files, 35 links/inputs, 0 broken |

Visual check (`_tools/look.sh shots/browse.png 5` showing `THEME PALETTE` swatches,
`COLORS FROM` chips and `Apply theme`) is left for lead integration verification.

---

## Original milestone (2026-12-27)

Checked 2026-12-27 through `_tools/*` (never bare `blood`).

## Gate

| Command | Result |
|---|---|
| `_tools/check.sh` | `ok: check` |
| `_tools/test.sh -k "haven.tests.shell"` | 10 picked, 10 passed, 0 failed, 0 refused |
| `_tools/test.sh` | 47 picked, 47 passed, 0 failed, 0 refused |
| `_tools/build.sh` | `ok: built haven.main -> bin/haven` |
| `python3 -I _tools/links.py` | 14 files, 24 links/inputs, 0 broken |

## Files

- `src/ui/state.blood` — `App` state, pure transitions, list/selection logic, palette
  cache, view-model builders (`card_vms`, `display_vms`, `inspector_vm`), thumbnail
  candidate scheduling, `count_label`, grid math. Calls core APIs from `MODEL.md`.
- `src/ui/widgets.blood` — rail (brand gradient, nav), top bar (title/subtitle, tabs,
  canvas magnifier + search field), display strip, filter bar, scrollable results grid
  with loading/empty/error states + Load more, inspector scroll slot, Displays wrapper.
- `src/ui/shell.blood` — 1440×900 layout composition: rail / top bar / main split with
  336px inspector or Displays view.
- `src/ui/runtime.blood` — `ui.app.Runner` loop inside nested
  `provide { std.sys.Host } { provide { ui.WindowHost } { … } }`; shell.at boot `.Tick`;
  full `Msg` update (startup, scheduled search/detail/apply/download/clear, favorites,
  filters, targets, tabs, env hooks `HAVEN_VIEW`/`HAVEN_TAB`/`HAVEN_TARGET`); between-turn
  decode + upload pump (image.decode → `sh.upload_image`, ≤3 thumbs per turn).
- `tests/ui_shell_tests.blood` — namespace `haven.tests.shell`: tab visibility and merged
  dedupe, live text filter in Favorites/Local/All, query construction + filter cycles +
  target labels + empty monitors, selection fallback + favorite toggle, inspector VM
  command/rows/tags, display VMs + assignments, thumbnail/decode/detail scheduling,
  error classification + grid math, count labels, and a headless `ui.Scene` test for
  multi-edit typing + Enter submit in the search box.

## Visual evidence

- `shots/shell-check.png` — Wallpapers view after lead polish: rail, top bar with
  comma-grouped counts, canvas-drawn search magnifier, display strip with both attached
  monitors, filter bar, 3-column grid with real thumbnails/palette strips/hearts,
  inspector with preview/palette/command/service line/buttons/display rows/tags.
- `shots/shell-check-displays.png` — Displays view (`HAVEN_VIEW=displays`): to-scale map
  (HDMI-A-2 landscape + DP-4 portrait), manage rows, hint line.
- `shots/shell-check-target.png` — `HAVEN_TARGET=2`: DP-4 chip/constraint selected,
  `DP-4 ≥ 1440×2560` chip, `Set for DP-4`, `haven set … --display DP-4`.
- `shots/browse.png`, `shots/displays.png` — lead-owned final integration screenshots
  showing the same views.

## Notes / limits

- Apply/download/clear run real core operations and touch real state; only their pure
  state foundations are unit-tested here (core tests cover core apply/store).
- Launching without DISPLAY/network still renders the error/empty states; no monitors
  renders Displays empty state and hides display chips/rows, target 0, Resolution `Any`.

---

Lead follow-up (2026-12-27, after live use): removed the Displays view
(`show_displays`, `displays_view`, `HAVEN_VIEW` hook, `DisplayVm`,
`display_map.blood`), changed rail nav to `Nav.Wallpapers` (always All tab) /
`Nav.Favorites` via `App.nav`, and switched the card grid to a format-true
masonry (portrait wallpapers are tall cards). `shots/shell-check-displays.png`
is kept as history of the removed view; `shots/displays.png` was deleted.
Re-verified in `workstreams/04_integration/check.md`.

---

## Load more memory + GPU thumbnail working set (2026-12-28, lead round 7)

- `src/ui/state.blood`: per-target `TargetSearch` memory (`query_signature`,
  `store_search_snapshot`/`sync_search_snapshot`, `restore_target_search`,
  `clear_search_memory`); deduped appends; `begin_query` cancels pending
  append; `image_window_ids`/`reconcile_images`/`visible_geometry`/
  `card_image_h` bounded GPU thumbnail working set (~viewport ±900 px, pinned
  selected/assigned, cap 180).
- `src/ui/runtime.blood`: `.Target` restores cached pages/choices, `.Refresh`
  clears memory; between turns reads `Scene.vp()` / `Scene.scroll_of` via
  `Runner.take_slot`/`restore_slot`, releases stale images, resumes tick on
  scroll, skips stale decodes, records failures.
- `src/ui/widgets.blood`: `results_scroll_id()`.
- `tests/ui_shell_tests.blood`: +3 shell tests (pagination/target memory,
  image working set, headless scroll offset), 20/20 shell tests; whole suite
  67/67 green; screenshots retaken and inspected; details in
  `workstreams/04_integration/check.md`.

## Theme mixer follow-up (2026-12-28)

- Pending per-display picks implemented in `state.blood`/`runtime.blood`:
  `.Select` remembers the card for the targeted display without applying,
  `.Target`/search reselects that display's choice, `Mixed`/`Display(i)` palette
  sources blend chosen wallpapers (Local full file, else format-true thumbnail
  fetched in `.RunThemeExtract`), and apply/clear keep choices in sync. Display
  chips show pending ids in accent; card `assigned` covers pending picks.
- Verification: `_tools/check.sh` clean, `_tools/test.sh` 64/64 (including new
  pending-choice test), `_tools/build.sh` ok, app screenshot inspected.

## Round 8 follow-up (2026-12-28, lead)

- `src/ui/state.blood`: `PendingPick`, `App.pending_picks()`,
  `App.finish_apply_theme_picks(...)` (status composition for theme success +
  applied labels, partial wallpaper failure, theme failure, both failure;
  clears `theme_busy`; `finish_apply_theme` delegates with empty lists).
- `src/ui/runtime.blood`: `.RunThemeApply` applies every pending pick through
  `core.apply.apply_display` first (collecting readable failures, updating
  assignments/choice/library/thumb state), then `core.theme.apply_theme` with
  `OMARCHY_THEME_SKIP_BACKGROUND=1`, finishes via
  `finish_apply_theme_picks`, then fixes theme source and refreshes the palette
  after busy clears.
- `tests/ui_shell_tests.blood` +1: pending picks ordering/omission, success/
  partial/theme-failure/both-failure statuses, busy lifecycle; 69/69 total
  (shell 21). Live verification and plugin/theme tests in
  `workstreams/04_integration/check.md` round 8.

## Round 14 follow-up (2026-12-30, lead)

- `src/ui/msg.blood`: `ReturnToDefaultOmarchy` / `RunReturnToDefaultOmarchy`.
- `src/ui/state.blood`: `App.mode_busy`; `begin_return_default()` (blocked by
  `mode_busy || theme_busy`; clears status + `theme_lib_error`);
  `finish_return_default(ok, text)` (clears busy; ok clears `active_theme_id` +
  `theme_lib_error` and sets Good status with `Returned to default Omarchy.`
  fallback; failure sets `theme_lib_error` + Bad status with `Couldn't return
  to default Omarchy.` fallback). `begin_apply_theme` and
  `begin_apply_saved_theme` are blocked while `mode_busy`.
- `src/ui/runtime.blood`: `.ReturnToDefaultOmarchy` schedules
  `.RunReturnToDefaultOmarchy`; the run calls
  `haven.core.mode.return_to_default()`, refreshes
  `service_ok`/`saved_themes`/`active_theme_id`, finishes status, then
  refreshes the theme palette source and schedules the tick. `.DeleteSavedTheme`
  is blocked while `mode_busy`.
- `src/ui/widgets.blood` `themes_view`: `OMARCHY` caps label + `omarchy_card`
  above the saved list (also shown with no saved themes): active title
  `Haven per-display wallpapers are active` + hint + raised 34px
  `return_default` button (`Return to default Omarchy` / busy `Returning to
  default Omarchy…`, disabled while `mode_busy || theme_busy`) emitting
  `Msg.ReturnToDefaultOmarchy`; inactive title `Omarchy defaults are active` +
  re-enable hint and no button. Saved-row Apply/Delete are disabled while
  `mode_busy`.
- Tests `haven.tests.shell` +3: busy lifecycle/blocking/status; headless Scene
  card/click emit/busy-disabled delete/inactive card hides button; empty state
  still renders the card. 81/81 total.
- `_tools/build.sh` ok (`bin/haven` installed); screenshots `shots/themes.png`,
  `shots/themes-omarchy-active.png`, `shots/themes-default.png`; live
  click-through verification in `workstreams/04_integration/check.md` round 14.

## Round 15 follow-up (2026-12-30, lead)

- `src/ui/state.blood`: `App.restore_saved_theme_wallpapers(wallpapers)` —
  `.Some(file)` replaces `s.assignments`, clears pending `s.choices`, removes
  restored monitor ids from `s.thumb_failed`; `.None` no-op. Free helpers
  `theme_wallpaper_count(t)` (distinct ids across duplicate display entries) and
  `theme_meta_line(t)` (`16 colors · Dark/Light` + ` · <n> wallpaper(s)`).
- `src/ui/runtime.blood` `.RunApplySavedTheme`: captures `th.wallpapers` +
  `has_wallpaper_snapshot` + `theme_wallpaper_count`; success status
  `Theme applied — <name> · wallpapers restored` (service active) /
  `Theme applied — <name> · wallpapers saved (per-display service is off)` /
  `Theme applied — <name>`; with a snapshot calls
  `restore_saved_theme_wallpapers`, `fix_theme_source()`, and after
  `finish_apply_saved_theme` runs `ensure_theme_palette(cmds)` +
  `schedule_tick(cmds)`.
- `src/ui/widgets.blood` `themes_view`: saved theme rows render
  `haven.ui.state.theme_meta_line(th)` as their `meta` text.
- Tests `haven.tests.shell` +2: restore helper (assignments/choices/palette
  paths/thumb failures, `.None` no-op, empty snapshot clears) and meta
  line/count (legacy, empty snapshot, duplicate display entries, one-vs-two
  wallpapers). 84/84 total; `_tools/build.sh` ok; screenshots
  `shots/themes-wallpapers.png`, `shots/themes-wallpapers-restored.png`,
  `shots/themes-wallpapers-service-off.png`; live click-through in
  `workstreams/04_integration/check.md` round 15.

## Round 16 (2026-12-30, lead)

- `src/ui/msg.blood`: `EnableHavenWallpapers` / `RunEnableHavenWallpapers`.
- `src/ui/state.blood`: `App.begin_enable_haven()` / `App.finish_enable_haven(ok,
  text)` (mode_busy blocking; Good `Haven per-display wallpapers enabled.` /
  Bad + `theme_lib_error`, default `Couldn't enable Haven's wallpaper
  service.`).
- `src/ui/widgets.blood`: new `priv fn mode_action_button(...)` (raised 34px
  button with busy/disabled states) shared by `return_default` and the new
  `enable_haven` button; OMARCHY card inactive state hint is now `Haven's
  per-display wallpaper service is off. Enable it to use saved wallpapers and
  per-display Set.` with `Enable Haven per-display wallpapers` /
  `Enabling Haven wallpapers…` emitting `Msg.EnableHavenWallpapers`.
- `src/ui/runtime.blood`: `.EnableHavenWallpapers` → `.RunEnableHavenWallpapers`
  (enable, refresh `service_ok`, finish status, tick); `.RunThemeApply`
  refreshes `service_ok` live and auto-enables when picks exist and service is
  off (per-pick failure `<display>: <enable error>` if enable fails);
  `.RunApplySavedTheme` auto-enables when the theme has wallpapers → status
  `· wallpapers restored` or `· wallpapers saved (<enable error>)`.
- Tests: shell +1 `enable haven wallpapers busy lifecycle and status`;
  headless Scene omarchy card test asserts `enable_haven` when service off,
  clicks it (`EnableHavenWallpapers` handler → `mode_busy`); 86/86 total;
  `_tools/build.sh` ok; screenshots `shots/themes-default.png`,
  `shots/themes-omarchy-enable.png`, `shots/themes-apply-autoenabled.png`,
  `shots/walls-apply-theme-autoenabled.png`; live click-throughs in
  `workstreams/04_integration/check.md` round 16.

## Round 19 (2026-12-30, lead)

Favorites removed, single Wallpapers feed:

- `msg.blood`: `Nav { Wallpapers, Themes }`, `SourceTab` + `Msg.Tab` +
  `Msg.Favorite` removed. `vm.blood`: `favorite` dropped from `CardVm` /
  `InspectorVm`, `CardVm.source` always `"Wallhaven"`.
- `state.blood`: `tab`/`favorites` fields, `is_favorite`, `source_label`,
  `merged_items`, `toggle_favorite_at`, `tab_count`, `set_tab` removed;
  `rebuild_lists` = results + live text filter; `set_query` always rebuilds;
  `nav` toggles `themes_open`; `subtitle` = `<n> shown · <total> on Wallhaven`;
  `active_filter` returns true; `merge_detail` drops favorites copy.
- `runtime.blood`: no favorites load; `HAVEN_TAB=themes` only; `.Tab` and
  `.Favorite` arms gone; `QueryEdited` always rebuilds, `QuerySubmit` always
  searches.
- `widgets.blood` + `shell.blood`: rail Wallpapers/Themes only; top-bar tabs
  and `tab_button` removed; results view single-state.
- Tests: shell suite updated (90/90; list rebuild/source labels, live filter,
  selection fallback, rail navigation Themes/Wallpapers, chrome clicks,
  Wallpapers view without tab strip).

## Round 18 (2026-12-30, lead)

Startup no longer flashes a wrong-scale layout and network work no longer
blocks the UI loop:

- `src/core/net.blood`: `start_get` (detached `sh` subshell + curl, atomic
  `.part` rename, `done` marker `ok`/`fail`) and `poll_get` (`.None` /
  `.Some(bool)`, removes the marker).
- `src/ui/runtime.blood`: `.RunSearch` / `.RunDetail` spawn background jobs
  (`start_net_job`, tokens `search-<pid>-<seq>` / `detail-<pid>-<seq>`);
  `handle_tick` polls them (`poll_net_jobs`) and pumps thumbnail downloads
  (`pump_thumb_jobs`, up to 4 concurrent via `start_get`, markers
  `thumb-<id>.{err,done}`); `tick_has_work` covers in-flight jobs.
- Boot gating: `App.viewport_synced` (default true; cleared in `main`), set on
  the first real `scene.vp()` change or after 1.2 s from `App.boot_ns`;
  `shell.draw` paints only a flat `boot` row in `theme.boot_bg()` (`#161618`)
  until then; between-turns invalidates on `changed || window_changed`.
- Tests +3 (core `net start_get and poll_get round trip`; shell
  `async job fields keep tick work alive`, `boot frame draws only the flat
  boot row until the viewport syncs`) → 91/91.
- Live verified (recording + frame capture): first content frame is a single
  flat tone across the whole tiled window (~0.8 s), wide skeleton at ~1.9 s,
  results with thumbnails at ~2.3 s, full grid ~2.8 s; no wrong-scale flash.

## Round 17 (2026-12-30, lead)

- `src/ui/theme.blood` `brand_gradient(palette)`: ANSI 12 → 13 when the
  palette has 16+ entries, else fixed `accent()` → `violet()`.
- `src/ui/state.blood` `App.brand_palette()`: active saved theme colors when
  `active_theme_id` matches one, else `[]`.
- `src/ui/widgets.blood` `rail`: brand tile `bg`/`gradient` now
  `brand_gradient(s.brand_palette())`.
- Tests: model_tests +1 `brand gradient follows the palette`; ui_shell_tests
  +1 `brand palette follows the active saved theme`; 86 → 88/88. `look.sh`
  screenshot `shots/brand-follows-theme.png` shows the H tile in the active
  Theme 5/7 pink gradient.

## Round 21 (2026-12-31, lead) — NSFW purity asks for a Wallhaven API key

Bug: selecting Purity `NSFW` with no API key showed SFW/Sketchy cards under an
NSFW chip. Wallhaven's API silently downgrades `purity=111` to SFW+Sketchy
without a key (live totals 2026-12-31: purity=100 → 50,812, purity=110 →
60,914, purity=111 no key → 60,914, identical to 110).

- `src/ui/state.blood`: `App.nsfw_needs_key()` (`purity is .Nsfw &&
  api_key.len() == 0`) and `classify_error` copy updated to
  `Wallhaven needs an API key for NSFW.` / `Set WALLHAVEN_API_KEY or api_key in
  ~/.config/haven/config.json, or pick Sketchy.` (Sketchy works keyless).
- `src/ui/runtime.blood` `.RunSearch`: when `s.nsfw_needs_key()` skips the
  request and calls `apply_search_error("Wallhaven needs an API key for
  NSFW.", append)` (then `schedule_tick`/`schedule_detail`), so the results
  view shows the error empty state with `Retry` instead of a mislabeled feed.
  Enter in the search box already sends `q` to the real Wallhaven API.
- Tests: `tests/ui_shell_tests.blood` +1 "NSFW purity without a Wallhaven API
  key asks for the key" (empty/Sketchy/SFW → false, NSFW+empty → true,
  NSFW+key → false); classify_error assertions updated; 91/91.
- Gate: `_tools/check.sh` ok, `_tools/test.sh` 91/91, `_tools/build.sh` ok,
  `bin/haven` md5 `2a840d08fdee865fd7abd996b9275fa5` == `~/.local/bin/haven`;
  live UI check in `workstreams/04_integration/check.md` Round 21.

## Round 22 (2026-12-31, lead) — Purity popover with API key field (Aether-style)

User wanted Aether's Purity dropdown: NSFW greyed out with a hover hint, plus an
in-panel API key field instead of env/config instructions.

- `src/ui/msg.blood`: `PurityMenuToggle`, `PurityClose`,
  `PickPurity(haven.model.Purity)`, `ApiKeyEdited`.
- `src/ui/state.blood`: `App.purity_enabled(p)` (NSFW needs `api_key`),
  `clean_api_key(raw)` trim, `purity_open` + `api_key_box` fields.
- `src/core/store.blood`: `save_config(cfg)` → `~/.config/haven/config.json`.
- `src/ui/runtime.blood`: allocates `api_key_box`; `.PurityMenuToggle` toggles
  `purity_open`; `.PurityClose` closes; `.PickPurity(p)` accepts only enabled
  picks, sets purity, closes, re-runs search; `.ApiKeyEdited` trims the field
  text, updates `s.api_key`/`s.config.api_key`, persists config on every
  change, and falls back to Sketchy + re-search if the key is cleared while
  NSFW is active; `.Nav` closes the popover. `.CyclePurity` kept for tests.
- `src/ui/shell.blood`: root is now `v.stack("root")` with the UI in
  `v.row("layout")` and `widgets.purity_overlay` as a sibling overlay (ids under
  root gained a `layout` segment; `results_scroll_id` and test key paths
  updated).
- `src/ui/widgets.blood`: filter_bar Purity chip sends `.PurityMenuToggle` and
  gets an accent border while non-SFW or open; `purity_overlay` renders an
  overlay layer + dim backdrop (click to close, Escape closes) with a 300px
  panel anchored under the Purity chip (computed from filter-bar metrics,
  clamped inside the window): SFW/Sketchy/NSFW option buttons, hover hint row
  (`NSFW requires an API key` in warning amber when the disabled NSFW is
  hovered via `v.is_hovered`), divider, `API KEY` label, `v.field` bound to
  `api_key_box` with placeholder `wallhaven API key…` and Enter closes, note
  `Saved to ~/.config/haven/config.json`.
- Tests: +2 (`purity options: NSFW is selectable only with an API key`, and
  headless Scene `Purity popover: chip opens it, NSFW greyed without key, hover
  hint, pick with key`) — assert panel nodes, disabled NSFW click is a no-op,
  hover shows the hint, keyed NSFW pick closes, backdrop closes. 93/93.
- Gate: `_tools/check.sh` ok; `_tools/test.sh` 93/93; `_tools/build.sh` ok;
  installed `~/.local/bin/haven` md5 `e8356127b40e3adec51b91852000aca1` ==
  `bin/haven`; docs updated (DESIGN §4 + copy deck, README/extended,
  CHANGELOG Unreleased); live check in 04_integration Round 22.

## Round 23 (2026-12-31, lead) — Search (`q`) results were hidden by the local filter

Bug report: "Search doesen't work." Reproduced live: typing `cyberpunk` +
Enter returned `0 shown · 1,296 on Wallhaven` — the API answered (1,296 hits)
but `App.rebuild_lists` re-filtered those results with `matches_text`, and
search items arrive without tags (and Wallhaven's `q` matches more than
literal id/resolution/category/purity/tags), so every hit was hidden.
Aether's Wallhaven source (frontend `WallpapersScreen.svelte`) submits the
query on Enter and renders the server's results without any client filter.

- `src/ui/state.blood`: new `App.query_submitted` (default `""`);
  `rebuild_lists` applies the local text needle only while
  `s.query.trim() != s.query_submitted`; `restore_target_search` sets
  `query_submitted` to the restored query.
- `src/ui/runtime.blood` `.RunSearch`: sets `s.query_submitted =
  s.query.trim()` when the job starts, so submitted results show as returned;
  editing the field (`QueryEdited` -> `set_query`) leaves `query_submitted`
  unchanged, so local filtering resumes live until the next Enter.
- `src/core/wallhaven.blood`: `detail_url` now appends `?apikey=` (was
  `&apikey=`, malformed once a key is set).
- Tests: +2 — core `wallhaven URLs attach the API key with a query separator`
  and shell `submitted server search is not re-filtered locally` (typing
  filters; matching `query_submitted` shows all; further typing filters
  again); 95/95.
- Gate: `_tools/check.sh` ok; `_tools/test.sh` 95/95; `_tools/build.sh` ok;
  `bin/haven` md5 `cc1449b21a4e58c6047ec5d43c151cce` == `~/.local/bin/haven`;
  live check in 04_integration Round 23.
