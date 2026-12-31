# Haven

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/haven-wordmark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/haven-wordmark-light.svg">
    <img src="assets/haven-wordmark.svg" width="360" alt="Haven">
  </picture>
</p>

**Wallhaven wallpapers for every Omarchy display** — a native app and small CLI that browse Wallhaven, mirror every Hyprland display's resolution and orientation, and set a different wallpaper per monitor, with your theme palette and app icon following your picks.

![Haven — Wallpapers view](shots/browse.png)

**Version 0.0.4** — [changelog](CHANGELOG.md)

**Try it, return whenever you like.** Haven never edits `/usr/share/omarchy` or your theme folders. **Return to default Omarchy** (Themes → OMARCHY) hands the desktop back to stock backgrounds, animated themes and theme colors — your Haven themes and wallpapers stay saved, and **Enable Haven per-display wallpapers** brings your setup straight back. `_tools/uninstall.sh` removes it cleanly (`--purge` also drops Haven's data).

## Install

Haven is built for [Omarchy](https://omarchy.org) (Arch Linux, Hyprland + Quickshell, x86_64) — the recommended setup; it already brings Hyprland, Quickshell and `jq`. The release tarball bundles the app, CLI, installer and GPU renderer, so only Omarchy is needed and there is nothing to compile.

Just run this in your terminal:

```sh
mise use -g github:GitmanIII/haven
"$(mise where github:GitmanIII/haven)/_tools/install.sh" --plugin --enable
```

The second line installs the app icon, menu entry, palette helper and per-display background plugin (mise itself installs only the app and CLI). Then launch **Haven** from the app grid, or run `haven`.

No mise? Download `haven-<version>-linux-x86_64.tar.gz` from [Releases](https://github.com/GitmanIII/haven/releases), unpack it and run `_tools/install.sh --plugin --enable`.

`--plugin --enable` makes Haven's Quickshell service (`haven.wallpaper`) the live background service, which is what lets each display keep its own wallpaper. Without it the app still browses and sets a global wallpaper; enable per-display wallpapers later from **Themes → OMARCHY** or with `_tools/install-plugin.sh --enable`.

Building from source? See [README.extended.md](README.extended.md#run-it).

## Why you'll love it

- **One wallpaper per display.** Searches follow each monitor's resolution and orientation (e.g. landscape `HDMI-A-2`, rotated portrait `DP-4`); setting one display never touches another.
- **The desktop follows your picks.** `Apply theme` extracts a 16-color palette from your wallpapers, applies it as an overlay on the active Omarchy theme, saves theme and per-display wallpapers together, and re-renders Haven's icon in the theme's colors.
- **Built for picking.** Format-true masonry cards, live filtering, full Wallhaven search on Enter (tags, `@user`, `id:…`), remembered pages per display, palette previews and a CLI sharing the same core. SFW and Sketchy work out of the box; NSFW needs a free Wallhaven API key.
- **Survives real life.** Per-display wallpapers survive reboot, theme switches and animated Omarchy backgrounds; Omarchy's own theme and background pickers keep working.

## Screenshots

| Themes — OMARCHY card, saved themes | Wallpapers — target display |
|---|---|
| ![Themes — OMARCHY card with Return to default Omarchy](shots/themes.png) | ![Portrait target DP-4](shots/target-dp4.png) |

![App grid (bar/dock menu) — Haven icon drawn in the active theme's colors](shots/app-grid-themed.png)

## Update

```sh
mise upgrade github:GitmanIII/haven
"$(mise where github:GitmanIII/haven)/_tools/install.sh" --plugin --enable
```

Using a checkout? `git pull`, then `_tools/build.sh` and `_tools/install.sh --plugin --enable`.

## Uninstall

```sh
"$(mise where github:GitmanIII/haven)/_tools/uninstall.sh"   # app + plugin; Omarchy returns to stock
mise uninstall github:GitmanIII/haven                         # remove the mise copy
```

From a checkout or unpacked tarball, run `_tools/uninstall.sh` (add `--purge` to also delete Haven's config, themes and downloads).

## If something goes wrong

- `Per-display service isn't installed…` — re-run the installer line above (or `_tools/install-plugin.sh --enable` from a checkout).
- `Haven palette helper isn't installed…` — re-run `_tools/install.sh` (or the installer line above).
- NSFW asks for a key — paste Wallhaven's free API key into the Purity popover's `API KEY` field (saved to `~/.config/haven/config.json`) or set `WALLHAVEN_API_KEY`. SFW and Sketchy never need one.

## Credits

Built with [Blood](https://github.com/anomalyco/blood). Wallpaper data from [Wallhaven](https://wallhaven.cc). Layout inspired by the Wallpapers view in [Aether](https://github.com/GitmanIII/aether/releases/tag/v0.4.2) (the brief's reference screenshot); per-display service approach follows its Quickshell plugin, cloned from Omarchy's own `omarchy.background`, and the palette extractor is ported from the Aether fork's OKLab median-cut implementation.

- [Extended README (for nerds)](README.extended.md) — architecture, CLI, plugin internals, theme pipeline, build/test/screenshot workflow, rollback and Omarchy-update notes.
- [Packaging notes](packaging/README.md) — shipping Haven via the Omarchy repo, AUR and mise.

**Haven is [MIT](LICENSE)-licensed.**
