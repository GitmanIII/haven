# Haven

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/haven-wordmark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/haven-wordmark-light.svg">
    <img src="assets/haven-wordmark.svg" width="360" alt="Haven">
  </picture>
</p>

**Version 0.0.4** — [changelog](CHANGELOG.md)

> **Extended README (for nerds)** — architecture, CLI reference, per-display
> plugin internals, theme palette pipeline, build/test/screenshot workflows,
> rollback and Omarchy-update notes. The short front page is
> [README.md](README.md).

**Wallhaven wallpapers for every Omarchy display.** Haven is a native desktop app
(and small CLI) written in [Blood](https://github.com/anomalyco/blood) that
browses Wallhaven, mirrors every attached Hyprland display's resolution and
orientation, and sets a different wallpaper per monitor.

**Try it, return whenever you like.** Haven is a guest on your Omarchy: it
never edits `/usr/share/omarchy` or your theme folders. **Return to default
Omarchy** (Themes → OMARCHY) hands the desktop back to stock backgrounds,
animated themes and theme colors while Haven stays installed with its saved
themes and wallpapers; **Enable Haven per-display wallpapers** brings the setup
straight back. `_tools/uninstall.sh` removes Haven cleanly (`--purge` also
drops its data).

![Haven — Wallpapers view](shots/browse.png)

## What it does

- **Browse Wallhaven.** Query, 12 color swatches, sort (Latest, Relevance, Top,
  Views, Favorites, Random), purity, categories (All / General / Anime / People)
  and "Load more" pagination. The Purity chip opens a popover with SFW / Sketchy
  / NSFW and an API key field: NSFW stays greyed ("NSFW requires an API key" on
  hover) until a Wallhaven API key is pasted, saved to
  `~/.config/haven/config.json`; SFW and Sketchy work keyless
  (`WALLHAVEN_API_KEY` wins over config at startup). Typing filters loaded
  results live; Enter sends the text to Wallhaven as `q` (full search syntax:
  tags, `@user`, `id:…`, `type:png`, `like:<id>`). Once Wallhaven answers, its
  results are shown as returned (no local re-filter) until the field changes.
  Clicking a display target re-queries for that monitor's effective
  resolution/orientation (or restores its remembered loaded pages); selecting
  or setting a wallpaper keeps the loaded page and exact scroll position.
  Thumbnails use a bounded GPU working set around the visible masonry, so long
  sessions never exhaust image slots or grey cards out.
- **Mirror your displays.** The display strip lists every enabled Hyprland
  monitor with its effective resolution and orientation (e.g. `HDMI-A-2
  3840×2160 landscape`, `DP-4 1440×2560 portrait`). The search constraint
  follows the target: `At least` (`atleast=WxH&ratios=<orientation ratio>`),
  `Exact` (`resolutions=WxH`) or `Any`; `All displays` searches the union of
  ratios plus the dimension-wise minimum size, or the union of exact
  resolutions. Rotated outputs (`transform` 1/3/5/7) swap width/height.
- **Format-true masonry + inspector.** Cards follow each wallpaper's real
  orientation at one shared tile scale — a 16:9 landscape card and its 9:16
  portrait counterpart are the same tile rotated 90°; portrait results for
  rotated DP-4 become narrow 5-column portrait tiles at size M, matching the
  3-column landscape tiles, never a blown-up portrait card — with 8-step
  palette strips. The inspector has a large preview, metadata, palette preview,
  terminal command, primary/secondary actions, per-display **Set**/**Clear**
  rows, tags and a status line.
- **Per-display wallpapers** through Haven's Quickshell service
  `haven.wallpaper`, a clone of `omarchy.background` adding per-screen
  assignments keyed serial-first (`make:model:serial`, connector fallback);
  without it a single-display Set fails instead of overwriting the other
  monitor. Assignments survive reboot, even with animated theme backgrounds.
  Details below under [Per-display wallpapers](#per-display-wallpapers).
- **Theme palette from your displays.** Aether's OKLab median-cut extractor in
  the inspector's `THEME PALETTE` block; saved Haven themes live in a separate
  **Themes** tab where they are applied or deleted. Full pipeline under
  [Theme palette](#theme-palette).
- **Wallpapers and Themes tabs.** The rail has **Wallpapers** (the Wallhaven
  feed) and **Themes** (saved Haven themes, full width, apply/delete); there is
  no separate Displays view — the display strip and inspector rows handle
  targeting and clearing. Downloads go to `~/Pictures/Haven` and never mix into
  Wallpapers or get labeled `Local`; there is no favorites feature (saved
  themes snapshot their wallpapers).
- **Return to default Omarchy — no lock-in.** The `OMARCHY` card in Themes has
  `Return to default Omarchy`: it disables `haven.wallpaper`, restores stock
  `omarchy.background` and clears Haven's palette overlay with `omarchy theme
  refresh` — only Omarchy's own commands, no `shell.json`, menu or stock-file
  edits. App, saved themes, downloads and assignments stay put, and `Enable
  Haven per-display wallpapers` brings the setup back.
- **Themed logo.** `assets/haven.svg.tpl` (papercraft) and
  `assets/haven-arcade.svg.tpl` (arcade pixels) install into
  `~/.config/omarchy/icons/<set>/` overlays, `haven.svg` into
  `~/.config/omarchy/icons/original/`; `omarchy-theme-set-icons` draws them in
  the palette's `icon_main → icon_main_end` colors and links
  `~/.local/share/icons/hicolor/scalable/apps/haven.svg` into
  `~/.local/state/omarchy/current/icons/` (the palette helper redraws on every
  apply). The in-app rail H tile gradients from the active saved theme palette
  (ANSI 12 → 13 bright blue → bright magenta), falling back to accent → violet.
  Without Omarchy the plain blue-violet hicolor icon is installed; the bar/dock
  app grid picks up the recolored icon (`shots/app-grid-themed.png`).
- **CLI** sharing the core: `haven monitors`, `haven search`, `haven set`,
  `haven tags`, `haven theme`.

| Wallpapers overview (All displays) | Portrait target (DP-4, flipped portrait tiles) |
|---|---|
| ![Wallpapers overview](shots/browse.png) | ![DP-4 portrait target](shots/target-dp4.png) |

![Themes — OMARCHY card with Return to default Omarchy, plus saved Haven themes with swatches, Apply/Active and Delete](shots/themes.png)

![App grid (bar/dock menu) — Haven icon drawn in the active theme's colors](shots/app-grid-themed.png)

## How it works

- **One Blood package** (`package.blood`, entry `haven.main`, deps `ui`,
  `ui.app`, `image`). `main.blood` sends arguments to
  `haven.core.cli.main`, no arguments to `haven.ui.runtime.main`.
- **`src/core/*`** — the non-UI half: Hyprland monitors (`monitors.blood`),
  Wallhaven query builder/parsers/search/detail (`wallhaven.blood`), `curl`
  transport (`net.blood`), XDG paths (`paths.blood`), JSON state for library,
  config and assignments (`store.blood`), palette swatches
  (`palette.blood`), downloads + apply/clear + format-true thumbnail selection
  (`apply.blood`), and the CLI (`cli.blood`).
- **`src/core/palette.blood`** — 8-swatch card/inspector palette from Wallhaven
  metadata. **`src/core/extract.blood`** — pure-reaching Aether normal-mode
  extraction (OKLab median-cut, chroma boost, mono/chromatic auto-detect, accent
  normalization; single image or equal-weight multi-image pixel blend).
  **`src/core/theme.blood`** — display source paths, Omarchy v4 `colors.toml`
  generation, saved Haven theme folders (`~/.config/haven/themes/`) and palette
  overlay apply.
- **`src/ui/runtime.blood`** — a `ui.app.Runner` loop. `update` handles every
  `Msg` (search, target/resolution changes, filters, apply/download, clear,
  theme source/extract/apply) and schedules slow work one frame later so a busy
  state paints first; `draw` (`haven.ui.shell`) is pure. Search, detail and
  thumbnail downloads are non-blocking jobs
  (`haven.core.net.start_get`/`poll_get`, polled from the 40 ms tick), so the
  loop never blocks on curl; the first frame paints only once the window's real
  size is known (`App.viewport_synced`). Between turns the loop decodes queued
  thumbnails with `image.decode` and uploads them via `Runner.with_window` +
  `sh.upload_image`.
- **`src/ui/state.blood`** — `App` state, pure transitions, list/selection
  logic, view-model builders (`CardVm`, `InspectorVm`, `InspectorDisplayVm`),
  grid geometry (`grid_layout`: shared long side for 16:9/9:16 tiles, narrow
  portrait columns, landscape columns for mixed sets), thumbnail scheduling.
- **`src/ui/{cards,inspector,widgets,shell}.blood`** — presentation:
  format-true masonry + skeleton/empty states, inspector with per-display
  Set/Clear rows and the `THEME PALETTE` block, rail/top bar/display strip/filter
  bar.
- **`src/model.blood`, `src/ui/{theme,msg,vm}.blood`** — frozen contract types,
  design tokens, messages and view models shared by all modules.
- **`shell-plugin/background/`** — Quickshell service `haven.wallpaper`
  (stock `omarchy.background` + assignments from
  `~/.config/haven/backgrounds.json`) and `shadow-policy.sh` (keeps Omarchy's
  animated theme background from playing while per-display assignments exist).
- **Wiring:** UI/CLI → `core` → files/processes (`hyprctl`, `curl`,
  `omarchy theme bg set`, `omarchy-shell background …`). There is no background
  daemon of Haven's own; the Quickshell plugin is the only long-running piece
  and lives in Omarchy's shell.

The shell (`src/ui/state.blood`, `runtime.blood`, `widgets.blood`) keeps target
search snapshots (loaded pages + meta + seed) restored when switching back to a
target, plus a bounded GPU thumbnail working set: only cards near the results
scroll viewport (plus the selected and assigned wallpapers) hold uploaded
`ui.ImageId`s; scrolled-away textures are released with `sh.release_image` and
re-decoded on return, staying under the UI host's 256-image limit.

Design tokens, layout, copy, monitor rules and acceptance are in
`_shared/design/DESIGN.md`; module ownership and interfaces in
`_shared/contracts/MODEL.md`; verified API/toolchain facts in
`_shared/research/`.

## Run it

Building from source needs this [Omarchy](https://omarchy.org) machine (Hyprland
+ Quickshell, x86_64 — the recommended target; Omarchy brings Hyprland,
Quickshell and `jq`, but not wgpu-native), Clang 19+ (23 here), `curl`,
`imagemagick` (`magick`), `unzip`,
[wgpu-native](https://github.com/gfx-rs/wgpu-native/releases) v29 (fetched by
`_tools/setup-wgpu.sh` below) and [Blood](https://github.com/anomalyco/blood)
0.0.25 in `~/.blood/bin`. Installing a release tarball or
`mise use -g github:GitmanIII/haven` skips all of this — it bundles the app, CLI
and wgpu-native. Blood is early pre-alpha and changes between releases, so
install the exact version:

```sh
sudo pacman -S --needed git clang curl imagemagick unzip
curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version 0.0.25
export PATH="$HOME/.blood/bin:$PATH"     # add to ~/.bashrc to keep it
blood --version                          # blood 0.0.25
```

With mise, `mise use -g blood@0.0.25` installs the same compiler from mise's
registry `blood` shorthand. `blood update` upgrades the default toolchain;
`blood toolchain default 0.0.25` switches back.

[wgpu-native](https://github.com/gfx-rs/wgpu-native/releases) v29 (the renderer
`ui` links against) is a one-time per-user install: `ui`'s Linux build looks in
`/usr/local/{include,lib}`, and `_tools/blood` runs Blood in a private mount
namespace mapping `~/.local/wgpu-native` there, so no sudo is needed:

```sh
_tools/setup-wgpu.sh      # once: downloads wgpu-native v29.0.1.1 to ~/.local/wgpu-native
_tools/build.sh           # Blood build -> bin/haven
_tools/run.sh             # desktop app (no arguments)
_tools/run.sh monitors    # CLI: displays + current assignments
_tools/run.sh search "mountains" --display 2
_tools/run.sh set 6lglqw --display HDMI-A-2
_tools/run.sh set 6lglqw --display all
_tools/run.sh tags 6lglqw
_tools/run.sh theme --display DP-4 --preview
_tools/run.sh theme --display all
```

`_tools/wgpu-cc` (used automatically by `_tools/blood`) embeds an rpath to
`~/.local/wgpu-native/lib` in the binary, so `bin/haven` and `~/.local/bin/haven`
run directly and from the app launcher without `LD_LIBRARY_PATH`.

On this machine `~/.local/bin/haven`, the icon and the menu entry are installed
(launch **Haven** from the app launcher, or run `haven`); `~/.local/bin` may or
may not be on `PATH` in a given shell.

Build troubleshooting:

- **`_tools/blood: wgpu-native v29 missing ...`** — run `_tools/setup-wgpu.sh`
  once in the checkout.
- **`blood: command not found` or a Blood version error** — install Blood 0.0.25
  and put `~/.blood/bin` on `PATH` (`blood --version` prints `0.0.25`).
- **`unshare: unshare failed: Operation not permitted`** — your kernel blocks
  unprivileged user namespaces (Omarchy/Arch allows them by default; check
  `sysctl user.max_user_namespaces` is non-zero). `_tools/blood` uses one to show
  Blood where `wgpu-native` lives without `sudo`.

### CLI

```text
Haven — Wallhaven, on every display.

Usage:
  haven monitors
  haven search [query] [--display NAME|all] [--exact|--any] [--page N] [--limit N]
  haven set <id> [--display NAME|all]
  haven tags <id>
  haven theme [--display NAME|all] [--light] [--preview] [--name NAME]

Set and theme read WALLHAVEN_API_KEY / ~/.config/haven/config.json as needed.
```

- `--display` accepts a connector name (`DP-4`), a serial key or a 1-based
  monitor index; `all` (default) targets every display.
- `search` defaults to the `At least` constraint for the target and prints
  `id  W×H  category  purity  url` lines (`--limit` defaults to 8).
- `set` downloads the full image to `~/Pictures/Haven/`, writes
  `backgrounds.json` and refreshes the per-display service. A single-display
  `set` requires that service: without it `haven set <id> --display DP-4`
  reports `Per-display service isn't installed — can't set DP-4 without
  changing the other display.` and exits non-zero instead of overwriting the
  other monitor; `--display all` sets the global background.
- `tags` prints a wallpaper's Wallhaven tags; `monitors` prints each display
  with effective resolution, orientation and current wallpaper id.
- `theme` extracts a 16-color palette from the chosen display's current
  wallpaper (or every display blended equally with `--display all`), prints it
  with `--preview`, or saves it as a new Haven theme folder (colors only;
  wallpapers untouched) and applies it as a Haven palette overlay. `--name`
  sets the theme name (default `Theme N`); `--light` generates a light variant.

Examples:

```sh
haven monitors
haven search "mountains" --display 1 --limit 3
haven search --display all --exact --limit 3
haven search --display DP-4 --any
haven set 6lglqw --display HDMI-A-2
haven set 6lglqw --display all
haven tags 6lglqw
haven theme --display DP-4 --preview
haven theme --display all
```

Install for the user (binary, icon, application menu entry; optional plugin):

```sh
_tools/install.sh                 # ~/.local/bin/haven + icon + haven.desktop
_tools/install.sh --plugin        # also install the Quickshell plugin (shell untouched)
_tools/install.sh --plugin --enable   # ...and make it the live background service
```

## Per-display wallpapers

Haven ships a Quickshell background service in `shell-plugin/background/`
(installed as `~/.config/omarchy/plugins/haven.wallpaper`, manifest id
`haven.wallpaper`): the current stock `omarchy.background` service plus
per-display assignments read from `~/.config/haven/backgrounds.json`:

```json
{ "version": 1, "displays": {
    "LG Electronics:LG ULTRAGEAR:010NTQDHH228": { "id": "d8mgjj", "path": "/home/emil/Pictures/Haven/d8mgjj.jpg" },
    "DP-4": { "id": "d8mgjj", "path": "/home/emil/Pictures/Haven/d8mgjj.jpg" }
} }
```

- A screen uses its assignment (serial key first, then connector name) when the
  file exists; otherwise it shows the global background. Global changes and
  theme switches keep working for unassigned screens. Stock IPC (`set`,
  `setInstant`, `setSuspended`, `transition`, `themeTransition`, `prepare`,
  `refresh`) is preserved, plus `assignments()`, `setForScreen(key, path)` and
  `clearForScreen(key)`.
- Haven checks `omarchy-shell background assignments` (without `-q`, whose quiet
  mode succeeds even when the method is missing). When present, `Set for
  <display>` saves the image under `~/Pictures/Haven/`, writes both keys to
  `backgrounds.json` and calls `omarchy-shell -q background refresh`; other
  displays' assignments stay untouched. When absent, a single-display Set fails
  with `Per-display service isn't installed — can't set <display> without
  changing the other display.` and never calls global `omarchy theme bg set` (so
  it cannot overwrite the other monitor); the inspector service line says `!
  per-display service not installed — single-display Set unavailable`.
- `Set for all displays` clears the per-display map, calls
  `omarchy theme bg set <path>` and refreshes the background service.
- **Built-in Omarchy actions keep working.** Omarchy's theme picker and
  background picker remain enabled (Haven never edits `/usr/share/omarchy`).
  Using them changes the active stock theme or global background; Haven's
  per-display assignments stay on their screens and are not blacked out. The
  plugin keeps assigned paths in `pruneNativeSizes()` across stock background
  transitions, re-probes assigned sizes on refresh/unsuspend/theme apply, and
  the palette helper calls `omarchy-shell -q background refresh` after applying
  colors, so saved Haven themes recover immediately even after a stock action.
  Selecting a stock theme clears Haven's palette overlay (saved Haven themes
  remain in `~/.config/haven/themes/`).
- **Animated theme backgrounds and reboot.** Omarchy plays a theme's animated
  background (a still with sibling `intros/`/`loops/` videos) through OWE;
  while a video plays OWE suspends the shell background service, which hides
  Haven's per-display wallpapers under the theme video (seen right after login
  with `vantablack`/`0-dot-hands`). While any per-display assignment exists,
  `shell-plugin/background/shadow-policy.sh` therefore points
  `~/.local/state/omarchy/current/background` at a still copy of the same image
  under `~/.local/state/haven/background/` (no sibling videos): OWE treats it
  as a plain still, `omarchy-theme-bg-boot-intro` resolves no clip, and the
  shell keeps drawing the per-display wallpapers. The original target is
  recorded in `~/.local/state/haven/background-shadow` and put back when the
  last assignment clears, when `Return to default Omarchy` disables the plugin,
  or by `_tools/uninstall.sh`, so stock animated backgrounds play again.
  `omarchy theme bg current` still reports the same background name. The policy
  re-runs on startup, assignment changes, `setSuspended(true)` and `background`
  link changes (a debounced `inotifywait` watcher catches `omarchy theme set`'s
  own link write); the old copy is dropped when the background switches.
- **Status on this machine:** `haven.wallpaper` is installed and enabled; stock
  `omarchy.background` is disabled. It behaves like stock for any screen without
  an assignment. Per-display rendering was verified live; current assignments
  live in `~/.config/haven/backgrounds.json`. The plugin reloads the displayed
  global still after an in-place theme swap (cache-buster bump in
  `applyPendingTheme`/`refresh`/unsuspend) so `Apply theme` cannot leave an
  unassigned screen stale or black.
- **Rollback / uninstall to stock Omarchy:** `_tools/uninstall.sh` disables the
  Haven background plugin (restoring stock `omarchy.background`), removes
  plugin/helper/app files, and runs `omarchy theme refresh` if the Haven palette
  overlay is active so theme colors return to stock `theme.name`. Without
  uninstalling, **Themes → OMARCHY → `Return to default Omarchy`** disables
  `haven.wallpaper`, re-enables `omarchy.background` and clears the overlay,
  leaving app, saved themes and downloads in place (status `✓ Returned to
  default Omarchy.`; the card then shows `Omarchy defaults are active` with an
  `Enable Haven per-display wallpapers` button that uses Omarchy's own
  rescan/enable/reload commands). Re-enable per-display wallpapers from that
  button or `_tools/install-plugin.sh --enable` (and
  `omarchy restart shell` if the clone does not claim the background target
  immediately); applying a theme with picks or saved wallpapers re-enables the
  service by itself. Re-apply a saved theme to restore the overlay.
  `_tools/uninstall.sh --purge` also removes Haven config/state/cache and
  `~/Pictures/Haven` (unless the current background points there). Installed
  with mise? Also remove that copy with
  `mise uninstall github:GitmanIII/haven`. Manual rollback:

  ```sh
  omarchy plugin disable haven.wallpaper && omarchy plugin enable omarchy.background
  # or remove the plugin: omarchy plugin remove haven.wallpaper --yes
  omarchy theme refresh   # clear Haven's palette overlay, keep stock theme
  ```

  `/usr/share/omarchy` is package-owned and never modified, so removing Haven
  returns Omarchy's default theme/background behavior without touching package
  files. After an Omarchy update, the cloned
  `~/.config/omarchy/plugins/haven.wallpaper/Background.qml` can drift from the
  updated stock `Background.qml`: diff it against
  `/usr/share/omarchy/shell/plugins/background/Background.qml`, re-run
  `_tools/install-plugin.sh --enable`, and restart the shell if edited QML did
  not reload. Haven updates: `_tools/build.sh && _tools/install.sh --plugin
  --enable`.

Plugin development note: `keepLoaded` must stay out of the manifest (it makes
services survive reloads with stale code), and `omarchy-shell` caches compiled
QML by file URL for the life of the process — use a fresh plugin id or run
`omarchy restart shell` to load edited service code (a plain `reloadPlugins`
may keep the old QML).

## Theme palette

Haven includes Aether's color-palette extraction so the desktop theme can follow
your wallpapers:

![Theme palette in the inspector — DP-4 source](shots/theme-dp4.png)

- **Sources.** In the inspector's `THEME PALETTE` block, `COLORS FROM` offers
  `Mixed` plus each attached display (`HDMI-A-2`, `DP-4`, …). Choosing a card
  while a display is the target records a pending choice for that display;
  switching displays reselects each display's chosen card, and the display chip
  shows the pending id in accent until applied. A display source reads its
  pending choice (downloaded full file when Local, else its format-true
  thumbnail fetched before extraction), then its assigned wallpaper, or the
  current global Omarchy background when unassigned.
- **Extraction.** Aether's normal mode: sample each image at ≤ 400 px,
  median-cut in OKLab (48 dominant colors, vivid pixels boosted), auto-detect
  monochrome vs chromatic, and build the 16-color ANSI palette (dark background,
  readable accents, bright variants). `Mixed` blends every display's chosen or
  assigned wallpaper equally (1/N per display, regardless of resolution) before
  quantizing, so two differently colored wallpapers produce one coherent
  palette without applying either. `--light` and a light mode in core/CLI are
  supported; the inspector previews dark.
- **Save and apply.** `Apply theme` first applies every display's pending
  chosen wallpaper (download if needed, write both keys in `backgrounds.json`,
  refresh the per-display service), leaving displays without a pending choice
  untouched. It then saves the palette as a Haven-owned theme folder
  `~/.config/haven/themes/theme-NNN/` under the trimmed `THEME NAME` (default
  `Theme N`): `theme.json` (id/name/light/16 colors + `wallpapers` snapshot of
  current per-display assignments) and generated `colors.toml`; the existing
  folder is reused when the same palette/mode was already saved (a new typed
  name renames it). It runs the installed helper
  `~/.local/lib/haven/haven-theme-apply` on that
  `colors.toml`, which stages the active Omarchy theme from its source, overlays
  Haven's colors, renders Omarchy's app templates, swaps only the runtime
  `~/.local/state/omarchy/current/theme`, and retints apps. It never creates or
  writes `~/.config/omarchy/themes/*`, never changes `theme.name` or the
  background link, and adds nothing to Omarchy's theme picker. The busy state
  stays until both wallpapers and palette finish. Status: `✓ Theme applied —
  <theme name>` (no pending choices), `✓ Theme applied — <theme name> ·
  wallpapers set on HDMI-A-2, DP-4`, or readable partial failures (e.g. `✕
  Theme applied — <theme name>; wallpaper set failed: DP-4: …`).
- **Themes tab.** The saved theme appears immediately under **Themes** with
  `Apply` (or an accent `Active` badge) and `Delete` (removes its folder); row
  meta shows `16 colors · Dark · 2 wallpapers` when it carries wallpapers.
  Applying one restores its palette and, when `theme.json` carries a `wallpapers`
  snapshot, its per-display assignments (`backgrounds.json` + service refresh):
  status `✓ Theme applied — <name> · wallpapers restored`, or `✓ Theme
  applied — <name> · wallpapers saved (<enable error>)` if enabling fails;
  legacy palette-only themes apply the palette only. When the service is off,
  both `Apply theme` with pending
  picks and `Apply` on a saved theme with wallpapers re-enable it first (status
  ends `· wallpapers restored`). The palette source refreshes once picks become
  downloaded Local files.
- **CLI.** `haven theme --display DP-4 --preview` prints 16 `N: #rrggbb` lines
  without touching the theme; `haven theme --display DP-4 [--name NAME]` (or
  `--display all` for the mixed palette) saves a Haven theme folder, applies it,
  and prints `Theme applied — <theme name>`.
- **Rollback / switching.** Selecting any Omarchy theme (or running `omarchy
  theme refresh`) rebuilds the runtime theme from its source and clears the
  Haven palette overlay; your Omarchy theme selection and background are never
  replaced by Haven. Saved themes live under `~/.config/haven/themes/` and are
  easy to inspect or delete.

Not included yet: Aether's extra extraction modes, adjustment sliders, theme
renaming/history, or per-app template editing (Omarchy generates its own app
configs from `colors.toml`).

## Files Haven owns

| Path | Contents |
|---|---|
| `~/.config/haven/backgrounds.json` | per-display assignments (shared with the plugin) |
| `~/.config/haven/config.json` | optional `{ "api_key": "", "wallpaper_dir": "" }` |
| `~/.local/state/haven/library.json` | downloaded wallpapers |
| `~/.cache/haven/thumbs/<id>.aspect.jpg` | format-true thumbnail cache |
| `~/Pictures/Haven/<id>.<ext>` | full-resolution wallpaper downloads (`HAVEN_DIR` overrides) |
| `~/.config/haven/themes/<id>/` | saved Haven themes (`theme.json` incl. optional `wallpapers` snapshot + `colors.toml`); listed/applicable/deletable in Themes |
| `~/.local/state/haven/background/` + `background-shadow` | still copy of the current animated Omarchy theme background and its original path, kept by the per-display plugin while assignments exist (removed when the last assignment clears / on return to stock) |
| `~/.local/lib/haven/haven-theme-apply` | helper overlaying a saved/current Haven palette on the active Omarchy runtime theme (no Omarchy theme entry) |

Wallhaven: SFW and Sketchy work without a key; NSFW needs one — enter it in the
Purity popover's `API KEY` field (saved to `api_key` in
`~/.config/haven/config.json`) or set `WALLHAVEN_API_KEY` (wins at startup).
Without a key Wallhaven silently downgrades `purity=111` to SFW+Sketchy (same
total as `110`), so the popover greys NSFW out and Haven skips the request
(checking again in `RunSearch`) instead of showing mislabeled results. API limit
is 45 requests per minute; thumbnails/downloads come from `th.wallhaven.cc` /
`w.wallhaven.cc`; net access uses `curl`.

## Packaging

`_tools/package-release.sh` builds `dist/haven-<ver>-linux-x86_64.tar.gz`
(self-contained: `bin/haven` + bundled `lib/haven/libwgpu_native.so`, assets,
shell plugin, install/uninstall scripts) plus `dist/SHA256SUMS`. Attach both to
a GitHub release (`gh release upload v<ver> dist/*`); the same tarball feeds
every channel:

- **Omarchy package repo** (`omacom/omarchy-pkgs`, `pkgs.omarchy.org`,
  `sudo pacman -S haven`) — the best fit for an Omarchy-only app: CI builds
  x86_64 and aarch64, updates follow `upstream.watch`, recipe lives upstream.
  Draft: `packaging/omarchy-pkgs/`.
- **AUR** (`haven-bin`) — optional for Arch users; depends on Omarchy's repo
  for `omarchy`. Draft PKGBUILD: `packaging/aur/`.
- **mise** — `mise use -g github:GitmanIII/haven` installs from the release
  assets with no registry entry (a `github:` identifier works today).

Exact steps, prerequisites and trade-offs are in
[packaging/README.md](packaging/README.md). Haven is [MIT](LICENSE)-licensed.

## Development

This workspace is an ICM (Interpretable Context Methodology) workspace: the
folder structure carries the orchestration.

| Where | What |
|---|---|
| `AGENTS.md`, `CONTEXT.md` | entry routing + workspace contract |
| `assets/` | Wave-H brand: icon (`haven.svg`, `haven-512.png`), Omarchy icon-set templates (`haven.svg.tpl`, `haven-arcade.svg.tpl`), marks, wordmarks (`BRAND.md`), desktop entry |
| `_shared/design/DESIGN.md` | tokens, layout, components, copy, monitor rules, acceptance |
| `_shared/research/` | verified Wallhaven, Omarchy/Hyprland/plugin, Aether color extraction (`COLOR.md`) and Blood facts |
| `_shared/contracts/MODEL.md` | ownership + interfaces between workstreams |
| `workstreams/01_core`, `02_ui_shell`, `03_ui_cards`, `04_integration` | contracts + `check.md` verdicts |
| `src/model.blood`, `src/ui/{theme,msg,vm}.blood` | frozen shared types, tokens, messages, view models |
| `src/core/*` | monitors, net, paths, wallhaven, store, palette, extract, theme, apply, CLI |
| `src/ui/{state,widgets,shell,runtime}.blood` | app state, shell layout, Runner loop, image pump |
| `src/ui/{cards,inspector}.blood` | format-true masonry cards/states, inspector with display rows + theme palette |
| `shell-plugin/background/` | Quickshell per-display service (`haven.wallpaper`) + `shadow-policy.sh` (animated-theme background link policy) |
| `tests/` | 93 Blood tests + fixtures; `shell-plugin/assignment_logic_test.mjs`; `shell-plugin/shadow_policy_test.sh` |
| `workstreams/04_integration/check.md` | verification log: initial build + three live-bug rounds + theme palette round |
| `_tools/` | `blood` wgpu wrapper, build/check/test/run/look, install/uninstall scripts, `package-release.sh`, `links.py` |
| `packaging/` | release/package notes and draft recipes: `packaging/README.md`, `packaging/omarchy-pkgs/`, `packaging/aur/` |
| `shots/` | screenshots taken while verifying |

Checks (all run from the workspace root):

```sh
_tools/check.sh                                   # typecheck + ownership
_tools/test.sh                                    # 93 tests: model, core, shell, cards
_tools/build.sh                                   # bin/haven
_tools/look.sh shots/browse.png 5                 # screenshot (floating 1440x900 window)
LOOK_ENV='HAVEN_TARGET=2' _tools/look.sh shots/target-dp4.png 5   # portrait target
LOOK_ENV='HAVEN_TARGET=2 HAVEN_RES=exact' _tools/look.sh shots/target-dp4-exact.png 5
LOOK_ENV='HAVEN_TARGET=1' _tools/look.sh shots/target-hdmi.png 5  # landscape target
LOOK_ENV='HAVEN_THEME_SOURCE=2' _tools/look.sh shots/theme-dp4.png 5  # single-display theme palette
LOOK_ENV='HAVEN_TAB=themes' _tools/look.sh shots/themes.png 5    # saved Themes tab
_tools/run.sh theme --display DP-4 --preview      # 16-color extracted palette
_tools/install-plugin.sh                          # validate + lint + copy plugin (no shell touch)
_tools/package-release.sh                         # release tarball + SHA256SUMS in dist/ (see packaging/README.md)
python3 -I _tools/links.py                        # every docs link/input resolves
node shell-plugin/assignment_logic_test.mjs       # plugin key-matching + native-size prune logic
bash shell-plugin/shadow_policy_test.sh           # animated-background link shadow policy (34 assertions)
```

The `HAVEN_TAB` (`themes` opens the saved-themes view), `HAVEN_TARGET` (1-based
display index), `HAVEN_RES` (atleast|exact|any) and `HAVEN_THEME_SOURCE` (mixed
or a 1-based display index) environment variables are development hooks for
screenshots (`LOOK_ENV` passes them through `omarchy agent look app`).

## Limits & notes

- Blood is early pre-alpha (0.0.25); the UI uses `ui` / `ui.app` with uploaded
  thumbnails (`Runner.with_window` + `sh.upload_image`). The UI host's GPU image
  table holds at most 256 textures, so Haven releases offscreen thumbnails as
  you scroll and re-decodes them when they come back into range (a brief
  placeholder can appear while a newly scrolled-in card loads its thumbnail).
- Downloads and applies run synchronously in the UI turn after painting a busy
  state; a full wallpaper download can pause the window for a second or two
  depending on the connection.
- Thumbnails keep each wallpaper's real format: Wallhaven's `thumbs.large`
  (432×243) is a 16:9 centre crop, so Haven uses it only for exact 16:9
  landscape wallpapers and `thumbs.original` (whole image, real aspect, max
  side 300 px) for portrait/other formats. Cards and the inspector preview use
  this same image, so a 1440×2560 wallpaper shows the full portrait artwork —
  never a zoomed crop.
- Palette swatches on cards and the `PALETTE PREVIEW` block come from
  Wallhaven's `colors` (padded to 8 tones). The separate `THEME PALETTE` /
  `haven theme` extractor uses Aether's normal mode only (no adjustment
  sliders, blueprint history or alternate extraction modes); `Apply theme`
  changes app/shell colors through Omarchy's runtime theme pipeline, not
  Haven's own UI colors.
- Pending choices are session state in the app; after a restart preferences
  fall back to applied assignments until cards are clicked again. Palette
  extraction runs in the background after a painted busy state — a fraction of
  a second with ImageMagick `magick`, which is required for extraction.
- Target chips select the display and re-query for its constraint (or restore
  remembered pages).
- Only Linux/Omarchy is targeted; monitor detection needs Hyprland
  (`hyprctl monitors all -j`). Without monitors the app still browses with the
  `Any` constraint.
- Grid/etc. are rebuilt from state on each redraw; client-side text filtering
  is substring-based on id, resolution, category and loaded tags. Local
  downloads stay in `~/Pictures/Haven` and the library and are never mixed into
  the Wallpapers view.

Built with [Blood](https://github.com/anomalyco/blood). Wallpaper data from
[Wallhaven](https://wallhaven.cc). Layout inspired by the Wallpapers view in
[Aether](https://github.com/GitmanIII/aether/releases/tag/v0.4.2) (the brief's
reference screenshot); per-display service approach follows its Quickshell
plugin, cloned from Omarchy's own `omarchy.background`, and the palette
extractor is ported from the Aether fork's OKLab median-cut implementation.
