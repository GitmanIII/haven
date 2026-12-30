# Omarchy / Hyprland / Quickshell — verified notes (this machine, 2026-12-27)

Omarchy 4.6.3, Hyprland (Lua-configured: `~/.config/hypr/hyprland.lua`), shell =
Quickshell (`/usr/share/omarchy/shell`, ICC via `omarchy-shell`). Session env
has `HYPRLAND_INSTANCE_SIGNATURE`, `WAYLAND_DISPLAY=wayland-1`.

## Monitors

`hyprctl monitors all -j` → array of objects with: `id, name, description,
make, model, serial, width, height, refreshRate, x, y, scale, transform,
focused, disabled, mirrorOf, ...`.

Live values on this machine:

| name | raw W×H | scale | x,y | transform | effective | orientation |
|---|---|---|---|---|---|---|
| HDMI-A-2 | 3840×2160 | 1.5 | 0,560 | 0 | 3840×2160 | landscape (logical 2560×1440) |
| DP-4 | 2560×1440 | 1 | 2560,0 | **3** | **1440×2560** | **portrait** (logical 1440×2560) |

- `transform` in `{1,3,5,7}` = rotated 90/270° → swap width/height for the
  on-screen (effective) pixel size. `{2,4,6}` = 180° (no swap).
- Keep monitors with `disabled == false` and `mirrorOf` empty or `"none"`.
- Logical layout position/size for drawing the map: `x, y` are logical
  coordinates; logical size = effective pixels / `scale` (scale is uniform in
  Hyprland). Our machine: HDMI-A-2 logical 2560×1440 at (0,560); DP-4 logical
  1440×2560 at (2560,0).
- Assignment keys: serial-first `make:model:serial` (e.g.
  `LG Electronics:LG ULTRAGEAR:010NTQDHH228`), fallback connector `DP-4`.
  Write assignments under both keys.
- If `hyprctl` is missing or fails → empty monitor list, no crash.

## Background service (stock)

- `omarchy theme bg current` → current background name; current file is the
  symlink `~/.local/state/omarchy/current/background`.
- `omarchy theme bg set <abs-path>` (script `omarchy-theme-bg-set`) calls
  `omarchy-shell shell switchBackground <path> <intro>` (falls back to
  `omarchy-shell -q background set <path>`), repoints the current link. This
  sets the **global** background on every screen.
- Stock background service: `/usr/share/omarchy/shell/plugins/background/`
  (`manifest.json` id `omarchy.background`, kind `service`, entry
  `Background.qml`). Its `ShellIpc { target: "background" }` exposes only
  `refresh()`, `set(path)`, `setInstant(path)`, `setSuspended(value)`,
  `transition(from,path)`, `themeTransition(...)`, `prepare(path)` — **no
  per-screen API**.
- IPC: `omarchy-shell [-q] <target> <method> [args...]`; e.g.
  `omarchy-shell -q background refresh`, `omarchy-shell shell ping`,
  `omarchy-shell shell listPlugins`, `omarchy-shell shell rescanPlugins`.
- `omarchy theme bg set` also works when a cloned service is enabled (our
  plugin keeps the stock IPC target + behavior).

## Per-display plugin (`haven.wallpaper`)

The fork reference (in `/tmp/opencode/aether-fork`):
`contrib/quickshell/background/Background.qml`, `docs/displays.md`,
`contrib/quickshell/install.sh`, `internal/omarchy/displays.go`,
`internal/platform/monitors.go`, `internal/wallhaven/`.

Plugin rules:
- Plugins live in `~/.config/omarchy/plugins/<id>/` with `manifest.json`.
  `kinds: ["service"]`, `entryPoints: {"service": "Background.qml"}`; manifest
  `id` must equal the installed folder id (`haven.wallpaper`). Do **not** set
  `keepLoaded: true` (that is for lock/idle/polkit: services marked keepLoaded
  survive plugin reloads and keep stale code alive). Use `clonedFrom` under
  `"omarchy": {"clonedFrom": "omarchy.background"}` in the manifest.
- Live-shell gotcha (verified 2026-12-27): omarchy-shell keeps compiled QML per
  file URL for the life of the process. Editing an already-loaded plugin's QML
  may not replace the running service's code even after `shell reloadPlugins`
  for the same id; a fresh plugin id loads fresh code. Enabling a third-party
  background service disables the first-party `omarchy.background` but not
  other third-party clones (e.g. `aether.background`) — `install-plugin.sh`
  disables other enabled services whose `clonedFrom` is `omarchy.background`
  before enabling `haven.wallpaper`, and turns stock off if it stayed on.
- `omarchy plugin validate <folder>` validates the manifest/schema.
- Install flow (see fork `install.sh`): copy folder to
  `~/.config/omarchy/plugins/haven.wallpaper`, then when the shell is running:
  `omarchy-shell shell rescanPlugins`, `omarchy plugin enable haven.wallpaper`
  (enabling a service replaces the enabled service of the same kind —
  `omarchy.background`). `omarchy plugin list` shows states; `omarchy plugin
  disable <id>` disables. Do **not** run enable/disable on the user's live
  session during development — the lead decides when to install it.
- Patch plan: clone the **current stock** `/usr/share/omarchy/shell/plugins/background/Background.qml`
  (do not copy the older fork verbatim) and make each `PanelWindow` (in the
  `Variants { model: Quickshell.screens }`) display the per-screen assignment
  when present: read `~/.config/haven/backgrounds.json`:

  ```json
  { "version": 1, "displays": {
      "LG Electronics:LG ULTRAGEAR:010NTQDHH228": { "id": "6lqlqw", "path": "/abs/file.jpg" },
      "DP-4": { "id": "6lqlqw", "path": "/abs/file.jpg" }
  } }
  ```

  Match screen keys serial-first (`manufacturer:model:serialNumber`) then
  connector (`name`), exactly like the fork's `screenKeys`/`assignmentForScreen`.
  Missing file → fall back to global. Keep stock reveal/transition behavior for
  global changes; an assigned screen keeps showing its assignment across global
  background changes. `refresh` (IPC) / file change should re-read the file.
  Expose extra IPC methods `assignments()`, `setForScreen(key,path)`,
  `clearForScreen(key)` for compatibility if cheap; the app writes the file
  directly and calls `omarchy-shell -q background refresh`.
- App-side capability check: per-display active iff `omarchy-shell background
  assignments` (WITHOUT `-q` — quiet mode returns success even for a missing
  method! stock returns exit 1 "Function not found.") exits 0. Without it, a
  single-display Set fails with a readable error and never falls back to the
  global `omarchy theme bg set` (which would overwrite the other monitor); the
  UI service line says `single-display Set unavailable`.
- Desktop reliability (round 8 + round 13): `omarchy theme set` with
  `OMARCHY_THEME_SKIP_BACKGROUND=1` replaces `~/.local/state/omarchy/current/theme`
  in place without a background transition/repoint. If the displayed global
  background path lives under that theme directory, the file is replaced at the
  same path; `BackgroundMedia` (cached image) and `recoverBackground` (refuses
  the same path as failed) can leave a stale/black wallpaper. The plugin's
  `reloadDisplayedBackground()` clears the path signature, bumps
  `reloadVersion` (cache-buster URL), resets broken assignment flags and
  re-probes assigned native sizes; it is called from `applyPendingTheme()`,
  the `refresh` IPC and `setSuspended(false)`; `refresh` also reloads
  assignments. **Black-screen root cause (round 13, audited):** ordinary stock
  background/theme transitions run `maybeFinishTransition()` →
  `pruneNativeSizes()`, which kept only global transition paths and deleted
  assigned wallpaper entries from `nativeSizes`; `decodeSize()` then returned
  0×0 for assigned panels, `BackgroundMedia` bound `source: ""`, and the
  transparent background layer showed black with bar/menu/windows still
  visible. Fixed by keeping `assignedPaths()` in `pruneNativeSizes()` and
  re-probing on config/refresh/theme apply; `assets/haven-theme-apply.sh` also
  calls `omarchy-shell -q background refresh` after `shell applyTheme` (stock
  background service tolerates it too). Verified live with built-in theme
  `omarchy theme set jade-horse` (intro + normal transition), built-in
  `omarchy theme bg set` with/without intro, and saved Haven theme apply:
  assigned wallpapers stayed visible. Regression check:
  `node shell-plugin/assignment_logic_test.mjs` (19 assertions including
  prune retention).
- **Uninstall / Omarchy updates:** `_tools/uninstall.sh` disables
  `haven.wallpaper` (Omarchy `cloneSourceRestores` re-enables stock
  `omarchy.background`), runs the installed `shadow-policy.sh` with "no
  assignments" to put Omarchy's original background link back (an animated
  theme background plays again), removes the clone/helper/app files, and runs
  `omarchy theme refresh` if the active `current/theme/colors.toml` is
  Haven-generated (`--purge` also removes Haven config/state/cache and
  `~/Pictures/Haven` with background-link safety). `/usr/share/omarchy` is
  never edited. The installed clone at
  `~/.config/omarchy/plugins/haven.wallpaper/Background.qml` persists across
  Omarchy updates but is a snapshot of stock `Background.qml` plus Haven
  additions: after updating Omarchy, diff it against
  `/usr/share/omarchy/shell/plugins/background/Background.qml`, re-run
  `_tools/install-plugin.sh --enable`, and use `omarchy restart shell` to load
  changed QML (Quickshell caches compiled QML per file URL across
  `reloadPlugins`). `omarchy theme refresh` or an Omarchy update can clear the
  palette overlay; saved Haven themes/assignments remain in
  `~/.config/haven/`.

## Animated theme backgrounds (OWE) vs per-display wallpapers (round 20)

Verified 2026-12-31 on this machine (vantablack theme, `current/background` ->
`~/.local/state/omarchy/current/theme/backgrounds/0-dot-hands.webp`, which has
`intros/0-dot-hands.mp4` and `loops/0-dot-hands.mp4`):

- OWE (`owed.service`, `/usr/bin/owed`, `/usr/bin/owe-render`, config
  `/usr/share/doc/owe/config.toml.example`, 0.2.20) watches
  `~/.local/state/omarchy/current` and reacts to `background` symlink changes.
  For a still whose directory has a sibling `loops/<stem>.mp4` (and an
  `intros/<stem>.<ext>` for the login intro), it plays the clip on its own
  `owe-background` layer-shell surface (layer background, both outputs), calls
  `omarchy-shell background setSuspended true` (the background service hides
  its panels) and stays in `engine: renderer`. It only parks its renderer and
  hands the desktop back (`setSuspended false`, `engine: shell`, `source_kind:
  still`) when the link resolves to a still with no sibling intro/loop videos
  ("renderer parked, the shell draws the still").
- `omarchy-theme-bg-boot-intro` resolves an intro from the link target at boot
  (`resolve_intro`: `<dir>/intros/<stem>.<ext>`), and `owed.service` runs it
  with `--resolve-startup` before the shell starts; the shell's
  `BackgroundIntro.qml` runs it again at startup. With the link on a plain
  still (no sibling intros/loops) both resolve nothing: no intro, no loop, no
  suspension.
- This is why an animated theme (`vantablack`) broke reboot while intro-only
  themes (`jade-horse`, `matte-black`) had passed earlier: after an intro-only
  clip OWE returns to the shell; with a loop it keeps the screen.
- Fix in Haven's plugin (no `/usr/share/omarchy` edits): while any per-display
  assignment exists, `shell-plugin/background/shadow-policy.sh` copies the
  linked animated still to `~/.local/state/haven/background/<basename>` (a
  directory with no `intros/` or `loops/`), records the original target in
  `~/.local/state/haven/background-shadow`, and points the link at the copy.
  It restores the original link and removes the copy/state when the last
  assignment is cleared or with `shadow-policy.sh ... 0` (used by
  `haven.core.mode.return_to_default` and `_tools/uninstall.sh`). If the origin
  stops being animated the link is handed back; if the origin disappears the
  copy stays linked and only the state file is dropped. The plugin re-runs the
  policy on startup/assignment changes/`setSuspended(true)`/`refresh` and on
  `background` link changes via a debounced `inotifywait -m` on
  `~/.local/state/omarchy/current` (catches `omarchy theme set`'s trailing
  `ln -nsf`). `omarchy-theme-set`'s remembered per-theme background
  (`theme-backgrounds/<theme>`) can record the copy path if a theme switch
  happens while shadowed; it falls back to the theme's first background if the
  copy is gone.
- Verified live: `omarchy theme bg set <animated still>` with assignments ->
  link shadowed within ~200 ms, OWE cancelled the intro and returned to shell;
  emptying `backgrounds.json` -> link restored to the theme still, OWE played
  the loop (stock); restoring assignments -> shadowed again, OWE parked;
  external `ln -nsf` -> re-shadowed in ~300 ms; `systemctl --user restart
  owed` -> `engine: shell` immediately, no intro/loop; `omarchy plugin disable
  haven.wallpaper` + `shadow-policy.sh ... 0` + `omarchy-shell -q background
  refresh` -> stock `omarchy.background` with its animated loop.

## Files Haven owns

- `~/.config/haven/config.json` — optional `{ "api_key": "", "wallpaper_dir": "" }`.
- `~/.config/haven/backgrounds.json` — per-display assignments (shared with the plugin).
- `~/.local/state/haven/background/<name>` + `~/.local/state/haven/background-shadow` —
  still copy of the animated theme background and its original path while
  per-display assignments exist (`shadow-policy.sh`; removed when assignments clear).
- `~/.local/state/haven/library.json` — downloaded wallpapers, same shape.
- `~/.cache/haven/thumbs/<id>.jpg` — thumbnail cache.
- `~/Pictures/Haven/<id>.<ext>` — downloaded full images (`HAVEN_DIR` env overrides).
- `~/.config/haven/themes/<id>/` — saved Haven themes (`theme.json` with id,
  name, light, 16 colors; generated `colors.toml`), one folder per theme,
  listed in the separate Themes rail tab (apply/delete). Written by
  `haven.core.theme.save_theme`; applied by
  `~/.local/lib/haven/haven-theme-apply` as an overlay on the active Omarchy
  runtime theme without creating an Omarchy theme entry or changing
  `theme.name` / the background (see COLOR.md).

## Tools present

`hyprctl`, `omarchy`, `omarchy-shell`, `curl`, `xdg-open`, `magick`, `qmllint`
(check: `qmllint -I /usr/share/omarchy/shell <file.qml>`). `hyprpaper`,
`swaybg`, `swww` are not installed. Aether 5.2.0 is installed
(`/usr/sbin/aether`) — reference only; Haven does not call it.
