# Haven

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/haven-wordmark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/haven-wordmark-light.svg">
    <img src="assets/haven-wordmark.svg" width="360" alt="Haven">
  </picture>
</p>

**Version 0.0.4** — [changelog](CHANGELOG.md)

**Wallhaven wallpapers for every Omarchy display.** A native desktop app (and
small CLI) for Omarchy: browse Wallhaven, mirror every Hyprland display's
resolution and orientation, and set a different wallpaper per monitor — with
your theme palette and app icon following your picks.

![Haven — Wallpapers view](shots/browse.png)

**Try it, return whenever you like.** Haven is a guest on your Omarchy: it
never edits `/usr/share/omarchy` or your theme folders. One click on
**Return to default Omarchy** (Themes → OMARCHY) hands the desktop back to
stock Omarchy backgrounds, animated themes and theme colors, while Haven stays
installed with your saved themes and wallpapers; **Enable Haven per-display
wallpapers** brings your setup straight back. `_tools/uninstall.sh` removes it
cleanly (`--purge` also drops Haven's data).

## Why you'll like it

- **One wallpaper per display.** Set different Wallhaven wallpapers for each
  monitor (e.g. landscape `HDMI-A-2` and rotated portrait `DP-4`); searches
  follow each display's resolution and orientation, and setting one display
  never touches the other.
- **The desktop follows your wallpapers.** `Apply theme` extracts a 16-color
  palette from your chosen wallpapers, applies it as an overlay on the active
  Omarchy theme, saves the theme together with its per-display wallpapers, and
  re-renders Haven's icon in the theme's colors — app grid, dock and rail tile.
- **Built for picking.** Format-true masonry cards, live filter as you type and
  Enter for a real Wallhaven search (tags, `@user`, `id:…`; results shown as
  returned), per-display
  remembered pages, tags, palette previews, and a CLI sharing the same core.
  SFW and Sketchy work out of the box; NSFW needs a free Wallhaven API key —
  paste it straight into the Purity menu (saved to
  `~/.config/haven/config.json`).
- **Survives real life.** Per-display wallpapers survive reboot, theme
  switches, and animated Omarchy theme backgrounds; Omarchy's own theme and
  background pickers keep working. Return to default in one click whenever
  you want.

## Screenshots

| Themes — OMARCHY card, saved themes | Wallpapers — target display |
|---|---|
| ![Themes — OMARCHY card with Return to default Omarchy](shots/themes.png) | ![Portrait target DP-4](shots/target-dp4.png) |

![App grid (bar/dock menu) — Haven icon drawn in the active theme's colors](shots/app-grid-themed.png)

## Install

Haven is built for [Omarchy](https://omarchy.org) (Arch Linux, Hyprland +
Quickshell, x86_64) — **we recommend Omarchy**; it already includes Hyprland,
Quickshell and `jq`.

Only Omarchy is needed — the release tarball includes the app, CLI, installer
and GPU renderer, so there is nothing to compile.

```sh
mise use -g github:GitmanIII/haven
```

Or download `haven-<version>-linux-x86_64.tar.gz` from
[Releases](https://github.com/GitmanIII/haven/releases), unpack it and run
`_tools/install.sh --plugin --enable`.

Building from source? See [README.extended.md](README.extended.md#run-it) —
it lists the three build requirements ([Blood](https://github.com/anomalyco/blood)
0.0.25, [wgpu-native](https://github.com/gfx-rs/wgpu-native/releases) v29 and
build tools) and copy-paste steps.

`--plugin` installs Haven's Quickshell background service (`haven.wallpaper`)
and `--enable` makes it the live background service — that is what lets you set
a separate wallpaper per display. Leave both off for a first look: the app still
browses and sets a global wallpaper, and you can enable per-display wallpapers
later from **Themes → OMARCHY** or by re-running `_tools/install.sh --plugin
--enable`.

Launch **Haven** from the app grid, or run:

```sh
haven              # desktop app
haven monitors     # CLI: displays + current assignments
```

If `haven` isn't found in your shell, `~/.local/bin` isn't on your `PATH`; the
app grid entry works regardless.

### Updating

```sh
mise upgrade github:GitmanIII/haven   # if you installed with mise
```

Using a checkout? `git pull`, then `_tools/build.sh` and
`_tools/install.sh --plugin --enable`.

### Uninstalling

```sh
mise uninstall github:GitmanIII/haven   # if you installed with mise
_tools/uninstall.sh                     # removes the app + per-display plugin, returns Omarchy to stock
_tools/uninstall.sh --purge             # ...and also deletes Haven's config, themes and downloads
```

`_tools/uninstall.sh` lives in the checkout or the unpacked tarball.

### If something goes wrong

- **`Per-display service isn't installed — can't set <display> ...`** — enable
  the plugin: `_tools/install-plugin.sh --enable` (or toggle it from **Themes →
  OMARCHY**).
- **`Haven palette helper isn't installed — run _tools/install.sh.`** — re-run
  `_tools/install.sh` from the checkout.
- **NSFW asks for an API key** — Wallhaven's free API key goes in the Purity
  popover's `API KEY` field (saved to `~/.config/haven/config.json`) or in
  `WALLHAVEN_API_KEY`. SFW and Sketchy never need one.

Building from source and hit a build error? See
[README.extended.md](README.extended.md#run-it) (wgpu-native, Blood on `PATH`,
unprivileged user namespaces).

## More

Everything for the nerds — architecture, CLI, plugin internals, theme palette
pipeline, build/test/screenshot workflow, rollback and Omarchy-update notes —
is in [README.extended.md](README.extended.md). Packaging notes (Omarchy repo,
AUR, mise) are in [packaging/README.md](packaging/README.md). Haven is
[MIT](LICENSE)-licensed.
