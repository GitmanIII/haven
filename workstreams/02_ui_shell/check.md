pass

# 02_ui_shell check — app state, shell layout, Runner loop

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
