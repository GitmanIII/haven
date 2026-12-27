pass

# 03_ui_cards check — cards/grid, inspector, display map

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
