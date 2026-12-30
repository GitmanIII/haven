pass

# 01_core check — monitors, Wallhaven, store, apply, CLI, plugin

Checked 2026-12-27. All commands ran from the workspace root through the
`_tools` wrappers (never bare `blood`).

## Core gate

| Command | Result |
|---|---|
| `_tools/check.sh` | `ok: check` (exit 0) |
| `_tools/test.sh -k "haven.tests.core"` | 22 picked, 22 passed, 0 failed, 0 refused |
| `_tools/blood run haven.core.cli.main -- monitors` | two lines: `HDMI-A-2  3840×2160  landscape  -`, `DP-4  1440×2560  portrait  -` (exit 0) |
| `_tools/blood run haven.core.cli.main -- search mountains --display 1` | live Wallhaven results printed (`pov9v3 ...`, `mlv3r8 ...`, `8g63wk ...`; exit 0) |
| `_tools/blood run haven.core.cli.main -- tags 6lglqw` | 8 tag names (`Red Dead Redemption 2`, `canoes`, …; exit 0) |

Coverage in `tests/core_tests.blood` (namespace `haven.tests.core`):

- monitor parse on real `tests/fixtures/monitors.json` (HDMI-A-2 3840×2160
  landscape, DP-4 transform 3 → 1440×2560 portrait, keys, ratios, logical sizes),
  plus disabled/mirror filtering and transforms 1/2/5/7
- `build_query` for single/all/any × AtLeast/Exact, portrait, unsupported and
  mixed ratios, empty monitors, colors, categories, purity, sorting/topRange,
  query encoding, random seed, page; `constraint_label` cases
- `parse_search` / `parse_wallpaper` on `tests/fixtures/search.json` (24 items,
  meta 1/3067/24/73604) and `tests/fixtures/detail.json` (id `6lglqw`, 8 tags);
  error JSON and malformed JSON → readable `CoreError`
- palette: 8 swatches, normalization, dedupe, derived tones, placeholder ramp
- apply helpers: `download_path` extensions, `thumb_path` with XDG override,
  `paths` pure/`HAVEN_DIR`/config wallpaper_dir resolution
- store roundtrips in `std.sys.MemFs` + `Env.Test`: config (missing/partial/
  invalid/extra field), api_key env precedence, favorites/library, assignments
  set both keys / serial priority / connector fallback / clear one / clear all,
  raw `backgrounds.json` shape has `version`/`displays` and no `type`
- CLI parsing (`search` flags, `set` args, invalid args), display resolution
  (name/key case-insensitive, `all`, numeric index), output formatting

## Plugin gate

| Command | Result |
|---|---|
| `omarchy plugin validate shell-plugin/background` | exit 0 |
| qmllint (see note) on `shell-plugin/background/Background.qml` | exit 0, no warnings |
| `node shell-plugin/assignment_logic_test.mjs` | `ok assignment logic: 14 assertions` |
| `HOME=/tmp/opencode/fakehome _tools/install-plugin.sh` | validated, linted, copied to fake home `~/.config/omarchy/plugins/haven.wallpaper` (no shell touch) |

Note on qmllint: this Omarchy shell imports `qs.Commons`/`qs.Ui` while the
qmldir files live in `/usr/share/omarchy/shell/{Commons,Ui}`, so a bare
`qmllint -I /usr/share/omarchy/shell` does not resolve them (stock
`omarchy.background` fails the same way), and `qmllint` is at
`/usr/lib/qt6/bin/qmllint` (not on PATH). `_tools/install-plugin.sh` resolves
this by staging a temp import root with `qs -> /usr/share/omarchy/shell`.
`shell-plugin/.qmllint.ini` is copied from Omarchy's own shell lint settings
so the stock-code warnings (block-scope var, unqualified nested ids) stay
disabled; our added code produces no new findings. The tested command was:

```sh
ln -sfn /usr/share/omarchy/shell /tmp/opencode/qmlimport/qs
/usr/lib/qt6/bin/qmllint -I /tmp/opencode/qmlimport shell-plugin/background/Background.qml
```

Plugin notes:

- `shell-plugin/background/Background.qml` is the current stock Omarchy
  background service plus Haven assignments read from
  `~/.config/haven/backgrounds.json` (or `XDG_CONFIG_HOME`): serial-first keys
  from Hyprland's monitor record (`make:model:serial`) with connector fallback;
  assigned screen image if path is non-empty and loads, otherwise global
  background; global transitions hidden on assigned screens; reload on
  `refresh` and file change; stock IPC preserved plus `assignments()`,
  `setForScreen(key, path)`, `clearForScreen(key)`.
- `shell-plugin/assignment_logic_test.mjs` mirrors the QML matching functions
  and checks serial precedence, connector fallback, non-empty path filtering,
  and missing/malformed/version-mismatched files degrading to stock behavior.
- Per the lead's correction, `service_available()` runs
  `omarchy-shell background assignments` **without** `-q` and requires exit 0
  (quiet mode exits 0 even on stock where the method is missing).
- Plugin was not enabled live and no live wallpaper/plugin state was changed.
  `--enable` was not run.

---

Lead note (integration, 2026-12-27): the plugin id was finalized to
`haven.wallpaper` and `keepLoaded` was removed from its manifest (see
`_shared/research/OMARCHY.md`). It is now installed and enabled live on this
machine, and per-display apply was verified end-to-end, then the desktop was
restored — details and evidence in `workstreams/04_integration/check.md`. The
"not enabled live" note above describes the state when core handed off.

## Follow-up (2026-12-28): Aether palette extraction + Omarchy theme

Status: pass (core worker). Owned files only: added `src/core/extract.blood`,
`src/core/theme.blood`, `tests/fixtures/palette_warm.png`,
`tests/fixtures/palette_cool.png`; edited `src/core/cli.blood`,
`tests/core_tests.blood`. Frozen/UI/docs files untouched.

### Evidence

| Command | Result |
|---|---|
| `_tools/check.sh src/core/extract.blood src/core/theme.blood src/core/cli.blood tests/core_tests.blood` | `ok: check` (exit 0) |
| `_tools/check.sh` (whole package) | `ok: check` (exit 0) |
| `_tools/test.sh -k "haven.tests.core"` | 33 picked, 33 passed, 0 failed, 0 refused |
| `_tools/blood run haven.core.cli.main -- theme --display DP-4 --preview` | 16 lines `0: #0c0a0a` … `15: #fff1f1` (exit 0, no theme files written) |
| `_tools/blood run haven.core.cli.main -- theme --preview` | 16 lines blended from HDMI-A-2 fallback + DP-4 assignment (exit 0) |
| `_tools/blood run haven.core.cli.main -- theme --display DP-4 --preview --light` | 16 lines, light palette (`0: #c6e0df`, dark accents) (exit 0) |
| `_tools/blood run haven.core.cli.main -- theme --display nope --preview` | `haven: display not found: nope` (exit 1) |
| `python3 -I _tools/links.py` | 22 files, 36 links/inputs, 0 broken |

Manual palette comparison vs installed Aether
(`/usr/sbin/aether --extract-palette /home/emil/Pictures/Wallhaven/d8mgjj.jpg --json`):
every one of the 16 hexes matches within 1 channel unit (e.g. ours `#0c0a0a
#b88885 #eab699 #ffe0c4 #9f7085 #d897a4 #ffce99 #c6e0df ...` vs Aether
`#0C0A0A #b88886 #eab699 #ffe0c4 #9f7086 #d897a5 #ffce99 #C6E1DF ...`); same
dark tinted bg / muted warm accents / bright row shape. Normalization to
lowercase `#rrggbb` is intentional per MODEL contract.

Coverage added in `tests/core_tests.blood` (namespace `haven.tests.core`):

- pure color math: hex/RGB/OKLab roundtrip (including standard OKLab matrix so
  roundtrip is exact within 1 channel), contrast (black/white = 21), darken /
  lighten Aether semantics
- synthetic pixel palettes: chromatic dark (dark bg, light fg, contrast >= 7
  fg/bg, >= 4.5 ANSI, multiple hue families) and light, grayscale mono (neutral
  accents), tinted mono (accents folded into one hue family); readable
  CoreErrors for too few pixels, bad RGB length, flat single-color input
- equal-weight blend: truncation to shortest sample, concatenation order,
  empty/no usable → `[]`, same stream twice → same palette as once
- fixture image extraction through `magick`: `sample_image` bounds, warm/cool
  fixtures, light mode, blend differs from each single fixture, same path
  twice equals once, mocks/unreadable/missing paths skipped, none readable →
  `"No readable wallpaper…"` CoreError
- `colors_toml`: all Omarchy v4 template keys/order + `BuildVariables`
  derivations (`mode`, `accent`, `selection` dark/light, `selection_foreground`,
  `muted`, bg/fg shades, `orange`/`brown`, bright mappings), `<16` → `""`
- `theme_dir_in`, `paths_key`, `display_wallpaper_path_in` fallback,
  `source_paths` Mixed/Display/out-of-range/empty monitors
- `write_theme` in `MemFs` + `Env.Test`: creates theme dir/backgrounds, atomic
  `colors.toml` equals `colors_toml`, preserves regular global background
  file, missing background still succeeds, invalid/short palette CoreErrors
- CLI `parse_theme_args` (defaults, flags, `--target`, invalid args) and
  `usage_text` includes `haven theme`

Notes: median-cut uses deterministic OKLab axis tie-breaking and snaps a
median split to a color boundary so scaling all counts (same wallpaper twice)
produces the identical palette; palette vs Aether stays within 1 unit. No
`/usr/sbin/aether` call from app code. No live `omarchy theme set` or user
theme/config change was made during development; `apply_theme` command path is
untested live (covered by `write_theme` tests + code inspection), lead runs
live apply/restore during integration.

## Round 8 follow-up (2026-12-28, lead)

- `src/core/apply.blood`: added `single_display_unavailable` and pure
  `DisplayApplyPlan`/`display_apply_plan`; `apply_display` now refuses when
  `service_available()` is false (readable error, no fetch/save/global call),
  so a single-display Set cannot overwrite the other monitor; `apply_all`
  refreshes the background service after the global set. `src/core/cli.blood`
  fallback warning copy updated.
- `tests/core_tests.blood` +1: plan true/false + error copy; `set_assignment`
  for DP-4 preserves HDMI-A-2 entries and persists both.
- `_tools/check.sh` clean; `_tools/test.sh` 69/69 (core 34); plugin validate +
  qmllint clean; `node shell-plugin/assignment_logic_test.mjs` 14 assertions.

## Round 14 follow-up (2026-12-30, lead)

- `src/core/mode.blood` (`haven.core.mode`): pure helpers `plugin_dir_in`,
  `current_colors_path_in`, `overlay_is_haven` (`Generated by Haven`), and
  `plugin_enabled` (`omarchy plugin list` rows, whole-id match);
  `return_to_default()` runs `omarchy plugin disable haven.wallpaper` (best
  effort), `omarchy plugin enable omarchy.background`, `omarchy theme refresh`
  only when the runtime colors carry Haven's overlay, verifies
  `omarchy plugin list` (haven disabled, stock enabled), and rescans plugins.
  Only Omarchy's own commands; no shell.json/menu/picker edits. Readable
  CoreErrors include stderr detail.
- `tests/core_tests.blood` +1: path helpers, overlay detection, plugin-list
  parsing (incl. non-prefix ids like `haven.wallpaper.extra`).
- `_tools/check.sh` clean; `_tools/test.sh` 81/81; live path exercised in
  `workstreams/04_integration/check.md` round 14.

## Round 15 follow-up (2026-12-30, lead)

- `src/model.blood` `SavedTheme.wallpapers: Option<AssignmentFile> = .None`
  (legacy theme.json decodes as `.None`).
- `src/core/theme.blood`: `has_wallpaper_snapshot`, `capture_assignments`
  (`store.load_assignments` snapshot); `save_theme(palette, light, name)`
  stores `wallpapers: .Some(snapshot)` for new and matched existing themes
  (rewrites theme.json + colors.toml, keeps rename behavior); `apply_saved_theme`
  writes the snapshot back to `backgrounds.json` (readable error on failure)
  and runs `refresh_wallpaper_service()` (`HAVEN_SHELL_BIN` or `omarchy-shell
  -q background refresh`, 5 s, best effort) when `wallpapers` is `.Some`;
  legacy `.None` leaves assignments untouched.
- `tests/core_tests.blood` +1 "saved themes snapshot and restore per-display
  wallpapers" (theme.json contents incl. display keys/paths, restore on apply,
  snapshot refreshed on same-palette re-save, legacy palette-only JSON applies
  palette and leaves assignments, empty snapshot clears them). 84/84 total.

## Round 16 (2026-12-30, lead)

- `src/core/mode.blood`: `priv fn file_exists`, `pub fn plugin_installed_in(home)`
  (Background.qml + manifest.json), `pub fn enable_haven_wallpapers() -> bool
  needs { std.sys.Host } fails { CoreError }` — plugin-installed check,
  `omarchy-shell shell rescanPlugins`, `omarchy plugin enable
  haven.wallpaper`, disable `omarchy.background` if still enabled,
  `omarchy-shell shell reloadPlugins`, poll `apply.service_available()` every
  100 ms up to 4 s (`std.sys.Clock.sleep`).
- `tests/core_tests.blood` +1 "mode plugin_installed_in requires both plugin
  files"; 86/86 total.

## Round 20 (2026-12-31, lead) — per-display wallpapers survive reboot / animated theme backgrounds

Bug report: after reboot the Haven wallpapers flash briefly and the desktop
falls back to Omarchy's default. Root cause: Omarchy's OWE plays the active
theme's animated background (vantablack `0-dot-hands.webp` with sibling
`intros/0-dot-hands.mp4` + `loops/0-dot-hands.mp4`), suspends the background
service (`setSuspended true`) and draws the loop full-screen over both
outputs. Earlier verification only used intro-only themes (no loop), after
which OWE returns to the shell.

- `shell-plugin/background/shadow-policy.sh` (new): while any per-display
  assignment exists, copies the animated theme still to
  `~/.local/state/haven/background/<name>` (no sibling videos), records the
  origin in `~/.local/state/haven/background-shadow` and points
  `~/.local/state/omarchy/current/background` at the copy; restores the origin
  and cleans up when assignments are empty (`have=0`) or the origin stops
  being animated; drops stale copies when the background switches; keeps the
  copy when the origin vanished. Prints `shadow|keep|cleared|still|restored|orphan|none`.
- `shell-plugin/background/Background.qml`: `shadowDir`/`shadowStatePath`/
  `shadowPolicyScript` properties, `assignmentsLoaded` gate,
  `hasAssignments()`, `syncBackgroundLink()` (single-flight policy Process),
  triggers in `transitionBackground()`, `onConfigStateChanged`,
  `setSuspended(true)`, and a debounced `inotifywait -m` watcher on
  `~/.local/state/omarchy/current` (`background` entry) that catches
  `omarchy theme set`'s own `ln -nsf`. `assignmentsFile` sets
  `assignmentsLoaded`; `restored`/`cleared` trigger `refreshBackground()`.
- `src/core/mode.blood`: `priv fn restore_background_shadow()` runs the
  installed `shadow-policy.sh ... 0`; `return_to_default()` calls it after
  disabling `haven.wallpaper`/enabling `omarchy.background` plus
  `omarchy-shell -q background refresh`.
- `_tools/uninstall.sh`: same `shadow-policy.sh ... 0` call after restoring
  `omarchy.background` and before removing files, plus background refresh.
- `shell-plugin/shadow_policy_test.sh` (new): 34 assertions across 9 cases
  (shadow + idempotence, restore, plain still, origin stops animating, switch
  to a different animated background, missing origin, no assignments, origin
  content refresh, intro-only background).

Gates: `_tools/check.sh` ok; `_tools/test.sh` 90/90; `_tools/build.sh` ok
(`bin/haven` md5 `618cd413d9e2bc307a5bea27d8aeaa7c` ==
`~/.local/bin/haven`); `python3 -I _tools/links.py` 0 broken;
`omarchy plugin validate shell-plugin/background` ok; `qmllint` via
`_tools/install-plugin.sh` ok; `bash shell-plugin/shadow_policy_test.sh` 34
assertions; `node shell-plugin/assignment_logic_test.mjs` 19 assertions;
`sh -n _tools/uninstall.sh` ok.

Live verification (this machine, user state kept): details in
`workstreams/04_integration/check.md` Round 20.
