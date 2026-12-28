# 02_ui_shell — app state, shell layout, Runner loop

> Follow-up 2026-12-27: the Displays view (`show_displays`, `displays_view`,
> `HAVEN_VIEW`) and `display_map.blood` / `DisplayVm` were removed; rail nav is
> now `Nav.Wallpapers` (always All tab) / `Nav.Favorites`; `App.nav` owns it.
> The sections below are the original contract and remain the map for the rest
> of the module (see `../../workstreams/04_integration/check.md` follow-up).

One job: turn Haven's design and core APIs into the running desktop app: state,
update logic, the shell (rail, top bar, display strip, filter bar), background
work scheduling, GPU thumbnail uploads, and startup wiring.

Owner: worker `ui-shell`. Status: see `check.md` here.

## Inputs

- Reference (every run): `../../_shared/design/DESIGN.md` (all sections; §4–§8
  are your spec, copy deck §8 is exact)
- Reference (every run): `../../_shared/research/BLOOD.md` (Runner pattern,
  view API, images, tests, traps)
- Reference (every run): `../../_shared/contracts/MODEL.md` (§ "02_ui_shell",
  § "01_core API" for the calls you make, § "03_ui_cards API" for what you call)
- Frozen: `../../src/model.blood`, `../../src/ui/theme.blood`,
  `../../src/ui/msg.blood`, `../../src/ui/vm.blood`
- Example UI code: `/tmp/opencode/blood-probe/runner.blood` (working Runner +
  `with_window` image upload), `/tmp/opencode/blood-ref/pkg/ui/examples/*.blood`,
  `~/.cache/blood/v1/pkgs/76cd50b4…/README.md` (ui package README)

Do NOT load: other workstreams' source files beyond reading their signatures
(core API in `src/core/` as it appears; cards API from MODEL.md). Do not edit
`src/core/**`, `src/ui/cards.blood`, `src/ui/inspector.blood`,
`src/ui/display_map.blood`, `main.blood`, or the frozen files.

## Process

1. Read the inputs. Probe the uncertain UI bits first (in a scratch file or
   test): text input (`v.text_field` + `ui.TextField`/`FieldChange` held in
   state, vs `v.field`), nested click (card + heart overlay), `v.scroll` +
   `v.grid`, `ui.Font` sizes, text truncation/wrapping helpers, `ui.Insets`,
   hover/pressed styles, gradients. Use `_tools/test.sh` / headless `Scene`
   tests and `_tools/look.sh` screenshots to confirm early.
2. Build in this order so others can integrate early:
   a. `src/ui/state.blood` — `App` state struct and pure helpers (visible lists,
      counts, query construction, target/display lookups, palette cache,
      VM builders for cards/inspector, grid geometry for the masonry).
   b. `src/ui/widgets.blood` + `src/ui/shell.blood` — rail, top bar (title,
      subtitle, tabs, search), display strip, filter bar, scroll + grid area,
      inspector slot, loading/empty/error wiring.
   c. `src/ui/runtime.blood` — `pub fn main() -> u8` with the Runner loop, shell,
      draw, update (all `Msg` handling), between-turn thumbnail decode/upload.
3. Call core APIs exactly as in `MODEL.md` § "01_core API":
   `core.monitors.load()`, `core.wallhaven.search/build_query/constraint_label/detail/parse_*`,
   `core.store.*`, `core.palette.swatches`, `core.apply.*`, `core.paths.*`.
   Until `core` lands a function, you may temporarily stub that call behind a
   small helper in your own file, but the final code must call core (no duplicate
   logic). Coordinate through the lead if a core signature must change.
4. Implement scheduling per DESIGN §7: set busy state + `cmds.after(16ms,
   .RunSearch/.RunApply/…)` before any blocking call; `.Tick` does bounded
   background work (≤4 thumb downloads, detail request, re-arm while needed);
   the runtime pump decodes/uploads ≤3 thumbs per turn. Never freeze without a
   painted busy state.
5. Dev hooks for screenshots: `HAVEN_TAB=favorites|local|all|wallhaven`,
   `HAVEN_TARGET=<1-based display index>` read once at startup.
6. Tests: `tests/ui_shell_tests.blood` (`namespace haven.tests.shell`) for state
   logic and scheduling; a headless `Scene` test for typing/submit if practical.
   Screenshots: `_tools/build.sh && _tools/look.sh shots/browse.png 4`, plus
   `LOOK_ENV='HAVEN_TARGET=2' _tools/look.sh shots/target-dp4.png 4`; inspect the PNGs
   yourself (read tool) and iterate until they match DESIGN.md.
7. Report to lead (address in `_swarm/lead.md`): `hc send <address> "ui-shell done: build/look status, shots, open issues"`.

## Outputs

- `src/ui/state.blood`, `src/ui/widgets.blood`, `src/ui/shell.blood`,
  `src/ui/runtime.blood`
- `tests/ui_shell_tests.blood`
- `shots/browse.png`, `shots/target-dp4.png` (and any extra states you verify)

## Follow-up (2026-12-28): theme palette state + extraction/apply loop

One job: wire the new inspector theme palette to core: state fields/helpers,
message handling, scheduling behind painted busy states, and the screenshot dev
hook.

- Read: `../../_shared/design/DESIGN.md` §5.3/§8/§9, `../../_shared/research/COLOR.md`,
  `../../_shared/contracts/MODEL.md` § "Follow-up: theme palette — 02_ui_shell"
  and the core extract/theme API, frozen `src/model.blood`, `src/ui/msg.blood`,
  `src/ui/vm.blood`.
- Own: `src/ui/state.blood`, `src/ui/widgets.blood`, `src/ui/shell.blood`,
  `src/ui/runtime.blood`, `tests/ui_shell_tests.blood` (same as before). Do not
  edit `src/core/**`, `src/ui/inspector.blood`, frozen files.
- Implement exactly the state fields/helpers/message handling in MODEL.md;
  call `haven.core.extract.extract_palette` and `haven.core.theme.apply_theme`
  as specified. Never call `omarchy` directly from UI code.
- Tests (`haven.tests.shell`): state helper transitions (cache hit/miss, source
  validation, `ensure_theme_palette` scheduling, `begin_apply_theme`
  blocking, inspector VM fields) with Env test/isolated paths; no live
  `omarchy`/theme writes in tests.
- Check: `_tools/check.sh && _tools/test.sh -k "haven.tests.shell"` and
  `_tools/build.sh` (after core lands); coordinate with lead for screenshot
  `shots/browse.png` showing `THEME PALETTE`; write `check.md`, message lead.

## Check

`_tools/check.sh && _tools/test.sh -k "haven.tests.shell" && _tools/build.sh`
pass, `_tools/look.sh shots/browse.png 4` shows the populated Wallpapers view
(rail, top bar, display strip with both monitors, filter bar, grid with real
thumbnails + palette strips + hearts, inspector with preview/palette/command/
display rows/tags) and `shots/target-dp4.png` shows DP-4 with portrait cards. Write
`workstreams/02_ui_shell/check.md` first line only after those pass; the lead
re-runs the check.
