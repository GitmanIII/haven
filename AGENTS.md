# Haven workspace

Haven is a Wallhaven wallpaper manager for Omarchy (Hyprland + Quickshell) written
in Blood 0.0.25. It browses Wallhaven, mirrors every attached display's resolution
and orientation, and sets a wallpaper per display. The workspace is the build
system: numbered workstreams with contracts, a shared factory, and checks on disk.

## Where things live

| Folder | Holds |
|---|---|
| `_shared/design/DESIGN.md` | the look, layout, copy and behavior (single source of truth) |
| `_shared/research/` | verified facts: Wallhaven API, Aether palette extraction, Omarchy/Hyprland/plugin, Blood 0.0.25 + UI kit |
| `_shared/contracts/MODEL.md` | module ownership and the interfaces between workstreams |
| `src/` | Blood sources (`model.blood`, `core/*`, `ui/*`); `main.blood` is the entry |
| `shell-plugin/` | Quickshell per-display background service (`haven.wallpaper`) |
| `workstreams/01_core` … `04_integration` | one contract per owner; `check.md` holds its verdict |
| `tests/` | Blood tests and fixtures |
| `_tools/` | `blood` wrapper, build/test/check/look scripts, `links.py`, installers |
| `_swarm/` | coordination: [lead address](_swarm/lead.md) and [swarm rules](_swarm/CONTEXT.md) |
| `_templates/` | blank worker brief |
| `shots/` | screenshots taken while verifying the UI |

## Route by what you are doing

| If | Go to | Then stop at |
|---|---|---|
| joining as a worker or reporting to the lead | [_swarm/CONTEXT.md](_swarm/CONTEXT.md), then [lead.md](_swarm/lead.md) for the current address | your workstream check |
| writing or changing code | your `workstreams/NN_*/CONTEXT.md`, then `_shared/contracts/MODEL.md` | your check command passes |
| need the design, colors, copy, monitor rules | `_shared/design/DESIGN.md` | — |
| need an API/toolchain fact | `_shared/research/` | — |
| integrating, building, shipping | `workstreams/04_integration/CONTEXT.md` | the integration check |
| asking "where are we?" | `workstreams/*/check.md`, `shots/`, `bin/haven` | report what exists |

## The rules

- Run Blood only through `_tools/blood`, `_tools/check.sh`, `_tools/test.sh`,
  `_tools/build.sh`, `_tools/run.sh`, `_tools/look.sh` (the `ui` C build needs the
  wgpu-native mount in `_tools/blood`; see `_shared/research/BLOOD.md`).
- Own your files per `MODEL.md`. Never edit another workstream's files or the
  frozen contracts (`src/model.blood`, `src/ui/theme.blood`, `src/ui/msg.blood`,
  `src/ui/vm.blood`); ask the lead through the address in `_swarm/lead.md`.
- Every workstream ends at a check: a command that runs and, for UI, a screenshot
  in `shots/` that a person/agent looked at. Its verdict is the first line of
  `workstreams/NN_*/check.md` (`pass` or `fail: <why>`).
- Keep links relative and resolving: `python3 -I _tools/links.py`.
- Never spawn more agents from a worker. Report to the lead with `hc send <address from _swarm/lead.md> "…"`.
