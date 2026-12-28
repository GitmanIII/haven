# _shared — the Haven factory

Stable reference used by every workstream. Nothing here changes per run; the
product lives in `src/`, `shell-plugin/`, `tests/`, `shots/`.

## Inputs by task

| Task | Read |
|---|---|
| UI look, layout, copy, behavior, monitor rules | `design/DESIGN.md` |
| Wallhaven API params, response shape, query mapping | `research/WALLHAVEN.md` |
| Hyprland monitors, Omarchy background service, plugin install | `research/OMARCHY.md` |
| Blood 0.0.25 toolchain, UI kit (`ui.app.Runner`, images), traps | `research/BLOOD.md` |
| Aether palette extraction + Omarchy theme application | `research/COLOR.md` |
| Who owns which file, interfaces between workstreams | `contracts/MODEL.md` |
| Frozen Blood contracts | `../src/model.blood`, `../src/ui/theme.blood`, `../src/ui/msg.blood`, `../src/ui/vm.blood` |

Do NOT load the whole `_shared/` folder; load only the row you need.

## Check

`python3 -I _tools/links.py` from the workspace root: every relative link and
contract input resolves.
