# 04_integration — assemble, verify, package, document

One job: the lead wires `main.blood`, verifies every workstream's check, runs
the app against the live Wallhaven API and real Hyprland displays, decides on
plugin installation with the user, and ships the README, desktop entry and icon.

Owner: lead. Status: see `check.md` here.

## Inputs

- `../../_shared/design/DESIGN.md` (§9 acceptance walkthrough)
- `../../_shared/contracts/MODEL.md` (§ "Entry wiring" and "Integration checklist")
- `../01_core/CONTEXT.md`, `../02_ui_shell/CONTEXT.md`, `../03_ui_cards/CONTEXT.md`
- Outputs: `src/**`, `shell-plugin/**`, `bin/haven`, `shots/**`

## Process

1. Wire `main.blood`: no args + `std.sys.Env`? dispatch to `haven.core.cli.main`
   when `std.os.args().len() > 0`, else `haven.ui.runtime.main`. Verify both.
2. Run the full gate: `_tools/check.sh`, `_tools/test.sh`, `_tools/build.sh`,
   `_tools/look.sh shots/browse.png 5`, `LOOK_ENV='HAVEN_TARGET=2' _tools/look.sh
   shots/target-dp4.png 5`, and `python3 -I _tools/links.py`. Inspect screenshots
   visually and fix/follow up with the owning worker until they match DESIGN.md.
3. CLI smoke against live Wallhaven: `_tools/run.sh monitors`,
   `_tools/run.sh search mountains --display 1`,
   `_tools/run.sh search --target all --exact` (or the agreed flags), `tags`.
   Record real query URLs and counts.
4. Plugin: validate + qmllint. Do not enable on the live desktop until the user
   agrees; if testing live, save the current background path first and restore
   it afterwards. Document `_tools/install-plugin.sh --enable`.
5. Package: `assets/haven.svg`, `assets/haven.desktop`, optional
   `_tools/install.sh` (copies binary/icon/desktop entry to `~/.local`), README.
6. Write `workstreams/04_integration/check.md` with the final verdict and
   evidence (paths to shots, test totals, CLI output).

## Outputs

- `main.blood` wired, `bin/haven`, `shots/*.png`, `README.md`, `assets/*`,
  `_tools/install*.sh` as needed, `workstreams/04_integration/check.md`

## Follow-up (2026-12-28): theme palette + Omarchy theme

Wire and verify the Aether-style palette extraction and Omarchy theme apply
(see `_shared/contracts/MODEL.md` follow-ups and `_shared/research/COLOR.md`):
run all gates/screenshots, verify `haven theme --preview` vs Aether and the
mixed blend, test live apply with restore, refresh README/CHANGELOG/check.md,
and integrate worker output.

## Check

All commands in step 2 pass; screenshots inspected; CLI outputs recorded; no
workstream check says `fail`. The user gets a short summary of what works, how
to run it, and what was not enabled live.
