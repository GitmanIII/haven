# Haven — workspace contract

One job: build Haven, a Wallhaven wallpaper manager for Omarchy that mirrors every
attached display (size + orientation) and sets wallpapers per display.

## What leaves the workspace

- `bin/haven` — the desktop app (`haven.main`, Blood + `ui.app.Runner`) and the
  CLI (`haven monitors | search | set | tags`).
- `shell-plugin/background/` — Omarchy Quickshell service `haven.wallpaper`
  (per-display background rendering, stock-compatible) + `_tools/install-plugin.sh`.
- `shots/` — screenshots proving the UI; `workstreams/*/check.md` — verdicts.

## How work flows

```
_shared/design + research + contracts       (factory: the lead's design and verified facts)
        │
        ├── workstreams/01_core        core services + Quickshell plugin + CLI   output: src/core/*, shell-plugin/*
        ├── workstreams/02_ui_shell    app state, shell layout, Runner loop       output: src/ui/{state,widgets,shell,runtime}.blood
        └── workstreams/03_ui_cards    masonry cards/grid, inspector              output: src/ui/{cards,inspector}.blood
        │
        └── workstreams/04_integration  wire main.blood, verify, package, document  output: bin/haven, shots/, README.md
```

The three build workstreams run in parallel against the frozen contracts
(`src/model.blood`, `src/ui/theme.blood`, `src/ui/msg.blood`, `src/ui/vm.blood`).
The lead integrates and owns the final check. Each workstream's contract names its
exact inputs, owned files, check command and expected outputs; status is on disk:
`workstreams/NN_*/check.md` first line, plus `bin/haven` and `shots/`.

## Definition of done

1. `_tools/check.sh` clean and `_tools/test.sh` green for the whole package.
2. `_tools/build.sh` produces `bin/haven`; `_tools/look.sh` screenshots show the
   Wallpapers view (rail with Wallpapers/Favorites, top bar, displays strip with
   both attached monitors — HDMI-A-2 3840×2160 landscape and DP-4 1440×2560
   portrait — filters, a populated format-true masonry of cards with
   thumbnails/palettes/hearts, inspector with preview, palette, command hint,
   display Set/Clear rows and tags); targeting DP-4 renders narrow portrait
   tiles (the same tile scale as landscape, flipped 90°, in 5 columns at M).
3. CLI works: `_tools/run.sh monitors`, `search mountains`, `set <id> --display …`
   (set only verified live with the user's go-ahead; otherwise unit-tested).
4. Plugin validates (`omarchy plugin validate shell-plugin/background`),
   installs via `_tools/install-plugin.sh` and (with the user's go-ahead) is
   enabled live as `haven.wallpaper`; rollback documented.
5. `README.md` explains architecture, CLI, build/run, install-plugin, files Haven
   owns, checks, dev hooks and limits; follow-up rounds are logged in
   `workstreams/04_integration/check.md`.

## Immediate next step

Open your `workstreams/NN_*/CONTEXT.md`, read the listed references, then build.
