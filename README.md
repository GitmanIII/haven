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

Haven runs on **Omarchy** (Arch Linux, Hyprland + Quickshell, x86_64). You need
a terminal and an internet connection; nothing below uses `sudo` except
installing the build tools.

### 1. Install the tools

Omarchy already brings in Hyprland, Quickshell and `jq`. Add the build tools:

```sh
sudo pacman -S --needed git clang curl imagemagick unzip
```

(`clang` 19 or newer is needed for Blood's UI package; `imagemagick` provides
`magick`, used for theme palette extraction.)

### 2. Install Blood 0.0.25

Haven is written in [Blood](https://github.com/anomalyco/blood). Blood is early
pre-alpha and changes between releases, so install the version Haven is built
and tested with:

```sh
curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version 0.0.25
export PATH="$HOME/.blood/bin:$PATH"
```

To keep Blood on your `PATH` in new terminals, add that `export` line to
`~/.bashrc` (or your shell's startup file), then check:

```sh
blood --version        # blood 0.0.25 (...)
```

Already use [mise](https://mise.jdx.dev)? `mise use -g blood@0.0.25` installs
the same compiler. To upgrade Blood later, run `blood update`; if a newer
version ever refuses to build Haven, install 0.0.25 again with the command
above (or `blood toolchain default 0.0.25` if it is still installed). Haven's
`package.blood` pins `toolchain: "0.0.25"`, so Blood switches to (or offers to
download) 0.0.25 even when your default is newer.

### 3. Get Haven and install it

```sh
git clone https://github.com/GitmanIII/haven.git
cd haven
_tools/setup-wgpu.sh                  # once per machine: wgpu-native v29 -> ~/.local/wgpu-native
_tools/install.sh --plugin --enable   # builds bin/haven, installs the app + per-display service
```

That's it. `_tools/setup-wgpu.sh` downloads the GPU renderer Blood's UI package
links against into your home directory (no `sudo` needed). `_tools/install.sh`
builds `bin/haven` if it is missing, then installs the binary, icon, application
menu entry and theme helper into `~/.local`.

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
cd haven
git pull
_tools/build.sh
_tools/install.sh --plugin --enable
```

### Uninstalling

```sh
_tools/uninstall.sh            # removes the app + plugin and returns Omarchy to stock
_tools/uninstall.sh --purge    # ...and also deletes Haven's config, themes and downloads
```

### If something goes wrong

- **`_tools/blood: wgpu-native v29 missing ...`** — run `_tools/setup-wgpu.sh`
  once in the checkout.
- **`blood: command not found` or a Blood version error** — install Blood 0.0.25
  (step 2) and make sure `~/.blood/bin` is on `PATH` (`blood --version` prints
  `0.0.25`).
- **`unshare: unshare failed: Operation not permitted`** — your kernel blocks
  unprivileged user namespaces (Omarchy/Arch allows them by default; check
  `sysctl user.max_user_namespaces` is non-zero). `_tools/blood` uses one to
  show Blood where `wgpu-native` lives without `sudo`.
- **`Per-display service isn't installed — can't set <display> ...`** — enable
  the plugin: `_tools/install-plugin.sh --enable` (or toggle it from **Themes →
  OMARCHY**).
- **`Haven palette helper isn't installed — run _tools/install.sh.`** — re-run
  `_tools/install.sh` from the checkout.
- **NSFW asks for an API key** — Wallhaven's free API key goes in
  `~/.config/haven/config.json` as `{ "api_key": "..." }` or in
  `WALLHAVEN_API_KEY`. SFW and Sketchy never need one.

## More

Everything for the nerds — architecture, CLI, plugin internals, theme palette
pipeline, build/test/screenshot workflow, rollback and Omarchy-update notes —
is in [README.extended.md](README.extended.md). Packaging notes (Omarchy repo,
AUR, mise) are in [packaging/README.md](packaging/README.md).
