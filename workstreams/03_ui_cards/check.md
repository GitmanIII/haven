pass

# 03_ui_cards check — cards/grid, inspector, display map

## Round 19 (2026-12-30, lead) — favorites removed

- `src/ui/cards.blood`: heart overlay block + `heart_ink()` removed from the
  card image box (whole card → `Msg.Select(index)` only); grid doc comment
  updated.
- `src/ui/inspector.blood`: heart button removed from `title_row` (id text box
  only; no `heart` style/key).
- `src/ui/vm.blood`: `favorite` removed from `CardVm`/`InspectorVm`;
  `CardVm.source` comment now `"Wallhaven"` only. `src/ui/theme.blood`:
  `heart()` removed.
- `tests/ui_cards_tests.blood`: `make_card` no longer takes `favorite`;
  "grid heart click emits Favorite only" test removed; inspector button test
  covers Apply, Download, OpenPage, ApplyTo (and Clear) without the heart;
  busy test asserts apply/download/set inactive (no heart exemption).

## Follow-up 2026-12-28 — inspector theme palette block

- `src/ui/inspector.blood`: added `theme` block after `palette`, before `command`, only when `m.displays.len() > 0`: `THEME PALETTE` / `Auto · dark` header; 8×2 `swatches` (h 20, radius 4, gap 4) from `theme_palette` when ≥16 colors; `error` (native wrapped TextBox, danger 11.5) or muted `loading` (`Extracting colors…`); `COLORS FROM` label + `sources` chips (`index(0)` = `Mixed`, `index(d.index)` = monitor name; active = `selected` + accent border, idle = `raised` + border; 7 radius, 9×5 padding; emits `Msg.ThemeSource(PaletteSource.Mixed | Display(d.index))`); `apply` full-width h 34 radius 8 accent button (`Apply theme` / busy `Applying theme…`) emitting `Msg.ApplyTheme`, disabled/dim/no-route when palette < 16, loading or busy; still occupies its box.
- `tests/ui_cards_tests.blood`: `Rec`/`rec_on` extended for `ThemeSource` (kind 11, a = display index, b = 1 for Display) and `ApplyTheme` (kind 12); fixtures for ready/loading/busy/error/DP-4 source; tests cover 8×2 swatch rect/geometry, chip messages for Mixed + displays 1/2, ApplyTheme + full-width 34px box, loading/error/busy block apply with loading/error/swatch keys, busy chips still emit, no displays hides `theme`.
- Workspace verification after 01_core `src/core/{extract,theme}.blood` landed:
  - `_tools/check.sh` -> `ok: check`
  - `_tools/check.sh src/ui/inspector.blood tests/ui_cards_tests.blood` -> `ok: check`
  - `_tools/test.sh -k "haven.tests.cards"` -> `picked=11 executed=11 passed=11 failed=0 skipped=0 refused=0`
  - `_tools/test.sh` (whole package) -> `picked=53 executed=53 passed=53 failed=0 skipped=0 refused=0`
  - `python3 -I _tools/links.py` -> `22 files, 35 links and inputs checked, 0 broken`
- Isolated package copy (frozen `model.blood`, `ui/{theme,msg,vm}.blood` + cards/inspector/tests in `/tmp/opencode/haven-cards-probe`): `blood check` -> `ok: check`; `blood test -k "haven.tests.cards"` -> 11/11 passed (same tests before 01_core landed).
- Screenshots: not re-shot from this worker; existing `shots/browse.png` predates the theme block; lead to integrate/capture.

## Commands
- `_tools/check.sh` (whole package) -> `ok: check`
- `_tools/check.sh src/ui/cards.blood src/ui/inspector.blood src/ui/display_map.blood tests/ui_cards_tests.blood` -> `ok: check`
- `_tools/test.sh -k "haven.tests.cards"` -> `12 passed, 0 failed`
- `python3 -I _tools/links.py` -> `0 broken`

## Headless coverage (`tests/ui_cards_tests.blood`, namespace `haven.tests.cards`)
- Grid: 3 cards in one row, 4th wraps after a 14px gap, fixed `card_w`, short last row; card click (footer and image area) → `Msg.Select(index)`; heart click → `Msg.Favorite(index)` only; empty image and empty palette render.
- Skeleton: caption + 6 placeholder cards with the same geometry; `empty_state`: glyph/title/hint and optional action → `Msg.Refresh`, no action row when `action_label == ""`.
- Inspector: `Apply`, `ApplyTo(index, 1-based display)`, `Download`, `OpenPage`, `Favorite`; `busy_apply` / `busy_download` non-interactive; local wallpaper download no-op; no displays hides the rows; tags loading / none / wrapped long tags; empty palette/image; status `Good` / `Bad` / `None`; empty inspector copy.
- Display map: rects scaled from logical x/y/w/h with 40px inset and centred, portrait narrower than landscape, accent target, click → `Msg.Target(d.index)`, two-line scrim labels (name semibold 11.5 / meta muted 10) inside each rect; empty displays state.
- Manage list: 96×54 thumb, `BrowseDisplay(d.index)`, `ClearDisplay(d.index)` only when assigned, pointer and Activate clicks; empty list.

## Screenshots (inspected)
- `shots/browse.png` — integrated app: populated grid with fitted thumbnails, hearts, palette strips, selected accent border; inspector with preview, meta, 4×2 palette, command box, primary/secondary/Open page, display rows, wrapped tags.
- `shots/ui-cards-wallpapers.png`, `shots/ui-cards-displays.png`, `shots/ui-cards-states.png` — component preview harness rendered by the real host renderer (cards + inspector, map + manage list, skeleton + empty state).
- `shots/displays.png` — integrated Displays view verified (rail, top bar, map, manage rows, hint); lead is re-shooting it once with the rebuilt `bin/haven` so the map shows the new two-line scrim labels (the 22:43 shot predates that polish). Component preview with the final labels: `shots/ui-cards-displays.png`.

## Notes
- Lead-approved: inspector root owns its 18px padding; `Open page ↗` quiet ghost button emits `Msg.OpenPage(m.index)` below secondary; Displays hint line belongs to ui-shell.
- Display map assigned thumbnail fills the monitor rect, clipped to the rect (DisplayVm has no wallpaper pixel dims, so the monitor rect itself is the fitted box).
- Host text paint only wraps a 2-line node when its line box exceeds 2.2× font size; wrapping text (scrim labels, hints, status/service lines, long tag chips, manage meta) sets explicit `line_height` so two-line wraps render instead of clipping.
- Whole-package `_tools/check.sh` is clean after ui-shell's final edits; `bin/haven` rebuilt with the final modules.

---

Lead follow-up (2026-12-27, after live use): the Displays view and
`display_map.blood` were removed (its tests/fixtures are gone; the original
`shots/displays.png` was deleted, `shots/ui-cards-displays.png` kept as
history). `cards.grid` became a format-true masonry with new layout/format
tests; the inspector gained the per-display Clear button + success dot with a
headless test. Re-verified in `workstreams/04_integration/check.md`.

---

Lead follow-up (2026-12-28, round 8): inspector service warning copy changed to
`! per-display service not installed — single-display Set unavailable` (a
single-display Set now errors instead of calling global `omarchy theme bg set`).
No layout/key changes; `tests/ui_cards_tests.blood` unchanged (11/11 green).
