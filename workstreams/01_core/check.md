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
