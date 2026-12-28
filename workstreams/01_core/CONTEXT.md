# 01_core — monitors, Wallhaven, store, apply, CLI, plugin

One job: give the UI and CLI a trustworthy core: Hyprland monitors with correct
orientation, Wallhaven queries/fetching, local persistence, palette swatches,
per-display apply through Haven's Quickshell background service, and the CLI.

Owner: worker `core`. Status: see `check.md` here.

## Inputs

- Reference (every run): `../../_shared/design/DESIGN.md` (§6 display/resolution
  logic, §7 data flow, §8 copy, §9 acceptance)
- Reference (every run): `../../_shared/research/WALLHAVEN.md`
- Reference (every run): `../../_shared/research/OMARCHY.md`
- Reference (every run): `../../_shared/research/BLOOD.md`
- Contract (every run): `../../_shared/contracts/MODEL.md` (§ "01_core API" and
  "Quickshell plugin")
- Frozen types: `../../src/model.blood`
- Live reference (read-only): `/usr/share/omarchy/shell/plugins/background/Background.qml`
  (stock, current) and `../../_shared/research/OMARCHY.md`; the temporary
  Aether fork notes are summarized in `../../_shared/research/`.

Do NOT load: other workstreams' files, Aether's Go business logic beyond the
display/plugin notes, the whole Blood repo. Do not edit `src/ui/**` or
`main.blood`.

## Process

1. Read the inputs above and the Blood skill
   (`~/.blood/toolchains/v0.0.25/share/skill/SKILL.md`). Skim
   `/tmp/opencode/blood-ref/pkg/image/README.md` if you touch images.
2. Write your modules under `src/core/` with the exact namespaces/signatures in
   `MODEL.md` § "01_core API": `monitors.blood`, `net.blood`, `paths.blood`,
   `wallhaven.blood`, `store.blood`, `palette.blood`, `apply.blood`, `cli.blood`.
3. Add `tests/core_tests.blood` (`namespace haven.tests.core`) with pure tests:
   monitor parse fixture (this machine's real `hyprctl monitors all -j` JSON,
   including HDMI-A-2 landscape + DP-4 transform 3 → 1440×2560 portrait),
   query builder for all target × mode cases (single, all, portrait, unsupported
   ratio, empty monitors, color, categories, purity, sorting, q encoding, random
   seed, page), `parse_search`/`parse_wallpaper` on saved fixtures in
   `tests/fixtures/` (capture them with curl once), palette 8 swatches, apply
   path helpers, assignment set/clear/for, store roundtrips (use `HAVEN_DIR`/
   `XDG_*` overrides or pure `*_in` variants so tests never touch real state),
   CLI arg parsing. Network is not required for tests; live curl checks are
   manual/optional.
4. Build the plugin: copy the current stock
   `/usr/share/omarchy/shell/plugins/background/{Background.qml,manifest.json}`
   into `shell-plugin/background/`, change manifest id/name/description to
   Haven, and patch per-display assignments per `MODEL.md`. Validate with
   `omarchy plugin validate shell-plugin/background` and
   `qmllint -I /usr/share/omarchy/shell shell-plugin/background/Background.qml`.
   Write `_tools/install-plugin.sh` (validate, copy to
   `~/.config/omarchy/plugins/haven.wallpaper`; `--enable` also rescans and
   runs `omarchy plugin enable haven.wallpaper`; without `--enable` do not
   touch the running shell). **Never run `--enable` or change the user's live
   wallpaper/plugins yourself.**
5. Verify: `_tools/check.sh`, `_tools/test.sh -k "haven.tests.core"`, plugin
   validation. CLI smoke: `_tools/blood run haven.core.cli.main -- monitors`,
   `… -- search mountains --display 1`, `… -- tags 6lglqw`.
6. Report to lead (address in `_swarm/lead.md`): `hc send <address> "core done: <what passes>; files; open issues"`.

## Outputs

- `src/core/{monitors,net,paths,wallhaven,store,palette,apply,cli}.blood`
- `tests/core_tests.blood`, `tests/fixtures/*` (small JSON fixtures)
- `shell-plugin/background/{manifest.json,Background.qml}`, `_tools/install-plugin.sh`

## Follow-up (2026-12-28): Aether palette extraction + Omarchy theme

One job: add `haven.core.extract` (Aether normal-mode palette extraction,
single image or equal-weight multi-image blend, dark/light) and
`haven.core.theme` (display wallpaper paths, `colors.toml` generation, saved
theme folders under `~/.config/haven/themes/<id>/`, applying with the Haven
palette overlay helper `~/.local/lib/haven/haven-theme-apply` without creating
an Omarchy theme) plus the `haven theme` CLI command.

- Read: `../../_shared/research/COLOR.md`, the frozen contracts
  (`src/model.blood`, `src/ui/msg.blood`, `src/ui/vm.blood`), and the live Go
  reference in `/tmp/opencode/aether-fork/internal/{color,extraction}/`,
  `/tmp/opencode/aether-fork/internal/theme/{writer,omarchy_install}.go`,
  `/tmp/opencode/aether-fork/internal/template/variables.go`,
  `/tmp/opencode/aether-fork/templates/colors.v4.toml`.
- Own: `src/core/extract.blood`, `src/core/theme.blood`, `src/core/cli.blood`,
  `tests/core_tests.blood`, new fixtures under `tests/fixtures/`. Do NOT call
  `/usr/sbin/aether` from app code, do NOT run live `omarchy theme set` during
  development, do not edit frozen/UI files.
- Exact API: `_shared/contracts/MODEL.md` § "src/core/extract.blood" and
  "src/core/theme.blood" and the `theme` CLI bullet.
- Tests: pure color math (OKLab roundtrip, contrast, darken/lighten), synthetic
  pixel palettes (dark/light; mono vs chromatic), equal-weight blend, fixture
  image extraction through `magick`, `colors.toml` derivations vs Aether's
  `BuildVariables`/`colors.v4.toml`, `source_paths`/fallback/`save_theme`/saved-theme folders
  (MemFs/Env.Test, never live), CLI arg parsing.
- Manual smoke (no live apply): `_tools/blood run haven.core.cli.main -- theme
  --display DP-4 --preview` and compare with `/usr/sbin/aether --extract-palette
  ~/Pictures/Haven/d8mgjj.jpg --json` (same palette shape; hexes may differ
  by a few units).
- Check: `_tools/check.sh && _tools/test.sh -k "haven.tests.core"`; write
  `workstreams/01_core/check.md` first line `pass`/`fail: <why>`, message lead.

## Check

`_tools/check.sh && _tools/test.sh -k "haven.tests.core"` passes, and
`omarchy plugin validate shell-plugin/background` plus `qmllint` are clean.
Write the first line of `workstreams/01_core/check.md` yourself only after all
three pass (`pass`, or `fail: <why>`); the lead re-runs the check.
