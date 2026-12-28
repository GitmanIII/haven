# 03_ui_cards — cards/grid, inspector

> Follow-up 2026-12-27: `display_map.blood` / `DisplayVm` were removed (the
> Displays view is gone). `cards.grid` is now a format-true masonry (image box
> height = inner width × wallpaper h/w clamped 0.45–1.85); the inspector's
> per-display rows show a success dot and a `Clear` button (`Msg.ClearDisplay`)
> when the wallpaper is current on that display. See
> `../../workstreams/04_integration/check.md`. The sections below are the
> original contract for cards + inspector and remain accurate otherwise.

One job: build the three presentation modules that make Haven look like Haven:
the wallpaper card grid (including skeleton and empty states), the right-hand
inspector, and the Displays map + manage list.

Owner: worker `ui-cards`. Status: see `check.md` here.

## Inputs

- Reference (every run): `../../_shared/design/DESIGN.md` (§3 tokens, §5.1–§5.4
  components, §8 copy)
- Reference (every run): `../../_shared/research/BLOOD.md` (view API, images,
  styles, headless tests)
- Contract (every run): `../../_shared/contracts/MODEL.md` (§ "03_ui_cards API"
  and frozen view models)
- Frozen: `../../src/model.blood`, `../../src/ui/theme.blood`,
  `../../src/ui/msg.blood`, `../../src/ui/vm.blood`
- Reference: `/tmp/opencode/blood-ref/pkg/ui/examples/*.blood` and the ui
  package README for layout/style syntax

Do NOT load: `src/core/**`, `src/ui/state.blood`, `src/ui/shell.blood`,
`src/ui/runtime.blood` (other owner). Do not edit frozen files, `main.blood`,
or `_tools/`.

## Process

1. Read the inputs. Probe the layout primitives you need with tiny headless
   tests or scratch code: fixed-size cards in `v.grid` vs manual rows, overlay
   heart button on an image (stack + click propagation), image fitted size math,
   palette strip rows, wrapped tag chips (measure_text + manual rows or wrapping
   container), colors from hex (`theme.hex`), hover/pressed styles, buttons.
2. Implement `src/ui/cards.blood` (`namespace haven.ui.cards`):
   `grid`, `skeleton`, `empty_state` with the exact signatures in MODEL.md.
   Use only `vm.CardVm` + `msg.Msg` + `theme.*` + `haven.model.*` helpers.
   Every card emits `Msg.Select(index)`; heart emits `Msg.Favorite(index)` and
   must not select (verify in test). Fitted images: compute displayed w/h from
   `CardVm.resolution`? — no, CardVm carries no pixel dims; use the image's
   natural aspect via the fixed image box: centre a `card_w - 16` wide ×
   `card_h` tall fitted image is not possible without aspect; instead use the
   provided `resolution` string ("W × H") parsed in cards.blood, or ask the lead
   to add `image_w`/`image_h` to CardVm first (message the lead at the address in `_swarm/lead.md`). Lead will
   add `width`/`height` to `CardVm` and `InspectorVm` if needed — check
   `src/ui/vm.blood` before coding.
3. Implement `src/ui/inspector.blood` (`namespace haven.ui.inspector`): `draw`,
   `empty` per DESIGN §5.3. Use `m.wallpaper.width/height` for preview height.
   Buttons disabled/non-clickable when `m.busy_apply`/`m.busy_download`. Command
   box shows `❯ <m.command>` and the service line from `m.service_ok`. Status
   line only when `m.status_kind != .None`. Tags wrapped; show `Loading tags…`
   / `No tags` per `m.tags_loaded` and emptiness.
4. Implement `src/ui/display_map.blood` (`namespace haven.ui.display_map`):
   `map_card`, `manage_list` per DESIGN §5.4 (scale monitors from logical x/y/
   w/h into the card, draw assigned image fitted/centred inside each rect with
   bottom scrim label, accent border for target, click → `Msg.Target(index)`;
   manage rows with thumb + buttons → `Msg.BrowseDisplay` / `Msg.ClearDisplay`).
5. Tests: `tests/ui_cards_tests.blood` (`namespace haven.tests.cards`) using
   headless `ui.Scene.open` + `ui.FakeShell` + `ui.OutlineText` per MODEL.md:
   grid columns/rows via `rect_of`, card click → `Msg.Select`, heart click →
   `Msg.Favorite` only, inspector buttons → `Apply` / `ApplyTo` / `Download` /
   `OpenPage` / `Favorite`, busy state not clickable, map click → `Target`,
   manage list buttons → `BrowseDisplay` / `ClearDisplay`, empty states render.
6. Visual proof: once `ui-shell` compiles, run `_tools/build.sh` and
   `_tools/look.sh shots/ui-cards.png 4` (or coordinate with the lead), inspect
   the PNG, and iterate on spacing/colors until it matches DESIGN.md.
7. Report to lead (address in `_swarm/lead.md`): `hc send <address> "ui-cards done: tests, shots, open issues"`.

## Outputs

- `src/ui/cards.blood`, `src/ui/inspector.blood`
- `tests/ui_cards_tests.blood`
- verification screenshot(s) in `shots/` when the app is runnable

## Follow-up (2026-12-28): inspector theme palette block

One job: add the `THEME PALETTE` block to the inspector (16-color swatch grid,
`COLORS FROM` source chips, `Apply theme` button, loading/error/busy states)
and its headless tests.

- Read: `../../_shared/design/DESIGN.md` §5.3/§8, `../../_shared/research/COLOR.md`,
  `../../_shared/contracts/MODEL.md` § "Follow-up: inspector theme palette
  block — 03_ui_cards", frozen `src/model.blood`, `src/ui/msg.blood`,
  `src/ui/vm.blood`.
- Own: `src/ui/inspector.blood`, `tests/ui_cards_tests.blood` (same as before).
  Do not edit frozen/UI shell/core files.
- Implement root key structure/IDs exactly as MODEL.md specifies (`theme`,
  `swatches`, `sources` index 0 = Mixed / index d.index = display, `apply`,
  `loading`/`error`); only show the block when `m.displays.len() > 0`.
- Tests: headless `Scene` tests for source chip messages (Mixed and each
  display), `ApplyTheme`, disabled/loading/error/busy behavior, swatches
  present, no-displays hides it.
- Check: `_tools/check.sh && _tools/test.sh -k "haven.tests.cards"`; report
  lead with evidence and any screenshot observations.

## Check

`_tools/check.sh && _tools/test.sh -k "haven.tests.cards"` pass; your modules
render every state (with/without image, long tags, busy apply, empty displays)
in headless tests; the integrated `shots/browse.png` and `shots/target-dp4.png`
match DESIGN.md §5. Write `workstreams/03_ui_cards/check.md` first line only
after those pass; the lead re-runs the check.
