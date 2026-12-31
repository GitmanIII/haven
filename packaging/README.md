# Packaging Haven

How to ship Haven through package managers. Researched and tested on Omarchy
4.6.3 / Arch x86_64, 2026-12-31.

## TL;DR — recommended order

1. **Add a LICENSE file.** The repo has none today. AUR and Omarchy's package
   repo both declare a license, and the draft recipes here assume **MIT**.
   Nothing below should be submitted until `LICENSE` exists at the repo root.
2. **Cut a release with binary assets.** `_tools/package-release.sh` builds
   `dist/haven-<ver>-linux-x86_64.tar.gz` (self-contained binary, bundled
   wgpu-native, assets, shell plugin, installer) + `dist/SHA256SUMS`, and
   refreshes the `pkgver`/`sha256sums` in both draft PKGBUILDs. Upload both to
   the GitHub release:
   ```sh
   _tools/package-release.sh
   gh release upload v0.0.4 dist/haven-0.0.4-linux-x86_64.tar.gz dist/SHA256SUMS
   ```
3. **Open a PR to [`omacom/omarchy-pkgs`](https://github.com/omacom/omarchy-pkgs)**
   with `packaging/omarchy-pkgs/` copied to `pkgbuilds/haven/`. This is the
   natural home for an Omarchy-only app — Aether, Flowtunes, Fantasi and
   Monologue are all packaged there, and Omarchy machines already have the repo
   configured (`/etc/pacman.conf`: `[omarchy] Server =
   https://pkgs.omarchy.org/stable/$arch`). Users get `sudo pacman -S haven`.
4. **mise works as soon as the asset exists:**
   `mise use -g github:GitmanIII/haven`. No registry entry is needed.
5. **AUR (`haven-bin`) is optional** — for Omarchy users who prefer AUR. Draft
   PKGBUILD in `packaging/aur/`.

## What the release tarball is

`_tools/package-release.sh [VERSION]` builds from the current checkout with
Blood 0.0.25 and `~/.local/wgpu-native` and produces:

```
dist/
  haven-<ver>-linux-x86_64.tar.gz
  SHA256SUMS
```

The tarball has one top-level `haven-<ver>-linux-x86_64/` directory:

| Path | Contents |
|---|---|
| `bin/haven` | release binary, RUNPATH `$ORIGIN` + `$ORIGIN/../lib/haven` |
| `lib/haven/libwgpu_native.so` | wgpu-native v29.0.1.1 (MIT/Apache) |
| `share/licenses/wgpu-native/` | LICENSE.MIT + LICENSE.APACHE for the bundle |
| `assets/` | icon, icon-set templates, desktop entry, `haven-theme-apply.sh` |
| `shell-plugin/background/` | Quickshell service `haven.wallpaper` |
| `_tools/` | `install.sh`, `install-plugin.sh`, `uninstall.sh` |
| `README.md`, `README.extended.md`, `CHANGELOG.md`, `LICENSE` (once added) | docs |

The `$ORIGIN`-relative rpath is what makes one build work everywhere:
`bin/haven` + `lib/haven/` (tarball, mise), `~/.local/bin/haven` +
`~/.local/lib/haven/` (`_tools/install.sh`), and `/usr/lib/haven/haven` +
`/usr/lib/haven/libwgpu_native.so` (system package). No `LD_LIBRARY_PATH`
wrapper is needed, and the tarball does not depend on the builder's `$HOME`.

Tarballs are reproducible for a fixed `SOURCE_DATE_EPOCH` (defaults to the
last commit time in a real clone; override the env var to pin). Rebuilding the
same commit with the same Blood 0.0.25 and wgpu-native produces the same
sha256 — verified by two consecutive runs.

## Channel details

### 1. Omarchy package repo — recommended

Facts from `omacom/omarchy-pkgs`:

- Recipes live in `pkgbuilds/<pkg>/PKGBUILD` plus `.omarchy/package.json`;
  Omarchy builds, signs and serves them at `pkgs.omarchy.org/<channel>/<arch>`
  (channels `edge → rc → stable`; architectures `x86_64` and `aarch64`).
- One package per PR; CI builds it and auto-merges once green when the recipe
  sets `"auto_merge": true`. `upstream.watch` opens update PRs on new GitHub
  releases and refreshes `pkgver` + checksums already used by the recipe.
- This is where Omarchy's own apps live. The in-tree `omarchy-make-app` skill
  is explicit: *the package lives in `omacom/omarchy-pkgs`, never in the app's
  repository* — so `packaging/omarchy-pkgs/` here is only a staging copy.
- Aether's recipe in that repo is the closest precedent: prebuilt GitHub
  release binary installed to `/usr/bin`, plus docs/desktop/icon files from the
  source tarball.

Steps:

```sh
git clone https://github.com/omacom/omarchy-pkgs && cd omarchy-pkgs
git checkout -b add-haven
mkdir -p pkgbuilds/haven
cp -R /path/to/haven/packaging/omarchy-pkgs/. pkgbuilds/haven/
# fill checksums (replaces the SKIP placeholder, or already filled by
# _tools/package-release.sh):
( cd pkgbuilds/haven && updpkgsums )
bin/release-owners haven                      # on Arch: updates release/owners.json
python helpers/upstream-watch.py check pkgbuilds/haven
bin/build --package haven                     # Docker/Podman; output in build-output/edge/x86_64/
```

Then open one PR against `master` saying what Haven is and how it was tested.

The draft recipe:

- installs `haven` at `/usr/lib/haven/haven` and `libwgpu_native.so` beside it
  (the binary finds it via `$ORIGIN`);
- installs a `/usr/bin/haven` wrapper that sets
  `HAVEN_THEME_HELPER=/usr/lib/haven/haven-theme-apply` (the binary normally
  looks under `~/.local/lib/haven`, which a system install cannot populate);
- installs the plugin source under `/usr/share/haven/` and symlinks
  `/usr/bin/haven-install-plugin` → `install-plugin.sh`; the service stays
  opt-in per user (`haven-install-plugin --enable`), matching the app's
  "return to default Omarchy" design;
- declares `depends=('omarchy' 'hyprland' 'curl' 'imagemagick' 'wayland'
  'libxkbcommon' 'libxcb' 'harfbuzz' 'fontconfig' 'freetype2')`;
- declares `arch=('x86_64')` only. Adding `aarch64` needs an arm64 tarball
  (Blood linux-arm64 + wgpu-native arm64) — see "Open items";
- `.omarchy/package.json` uses `source: "local"`, `auto_merge: true` and an
  `upstream.watch` on `GitmanIII/haven` with the pattern
  `v(?P<version>[0-9]+(?:\.[0-9]+)*)`. Haven tags releases `v<version>`, so new
  release assets are picked up automatically.

### 2. AUR — `haven-bin` (optional)

Why `-bin` and not a source build: Blood is pre-alpha with no backward
compatibility, Haven's `package.lock` pins packages at `v0.0.25`, and Blood's
`ui` package hardcodes `/usr/local/{include,lib}` for wgpu-native. The AUR has
`blood-lang` (currently 0.0.26, builds Blood from source) and `wgpu-native`
(29.0.1.1, builds with cargo), but a source recipe would need to pin Blood to
exactly 0.0.25 and stage wgpu-native at `/usr/local` inside the build. A binary
repack of the release tarball avoids all of that. `bloodshot-bin` on AUR is
the same pattern for another Blood app.

The draft `packaging/aur/PKGBUILD` (same payload as the Omarchy recipe;
`pkgname=haven-bin`, `provides`/`conflicts` with `haven`, `haven-git`):

- bundles `libwgpu_native.so` (licenses shipped) so it does not need the
  `wgpu-native` AUR package;
- depends on `omarchy` for the same reason — **this makes the AUR package
  Omarchy-only**, since `omarchy` lives in Omarchy's repo, not Arch's. That is
  intentional (the app is Omarchy-only) but means plain Arch users cannot
  satisfy its dependencies.

Publishing:

```sh
# once: register at aur.archlinux.org and add your SSH public key
git clone ssh://aur@aur.archlinux.org/haven-bin.git
cd haven-bin
cp /path/to/haven/packaging/aur/PKGBUILD .
makepkg --printsrcinfo > .SRCINFO
git add PKGBUILD .SRCINFO && git commit -m "haven-bin 0.0.4-1" && git push
```

On each new release: run `_tools/package-release.sh` (it rewrites `pkgver`,
`pkgrel` and `sha256sums`), upload the asset, copy the PKGBUILD over,
regenerate `.SRCINFO`, commit, push.

### 3. mise — zero approval, once the asset exists

```sh
mise use -g github:GitmanIII/haven          # installs the release tarball
mise exec -- haven monitors                 # check
```

mise's `github` backend picks a release asset for OS/arch (the name
`haven-<ver>-linux-x86_64.tar.gz` matches linux/x86_64/repo-name), verifies
GitHub's recorded digest or the release's checksum file, strips the single
top-level directory, and puts `bin/` on `PATH` — the tarball layout matches
those rules exactly. This cannot be end-to-end tested until the asset is
uploaded; everything it relies on is documented mise behaviour.

- **No registry shorthand.** mise's registry is curated for widely used tools
  (roughly 5,000+ GitHub stars; proposals go through a Discussion, not a PR).
  Use the `github:GitmanIII/haven` identifier directly; it works without the
  registry.
- **mise installs the app/CLI, not the desktop integration.** The Quickshell
  service and palette helper are per-user files; run the bundled installer once
  if you want them:
  ```sh
  "$(mise where github:GitmanIII/haven)/_tools/install.sh --plugin --enable"
  ```
  (That also copies `haven` to `~/.local/bin`, which is what `_tools/install.sh`
  always does; skip it if you only need the CLI/app from mise.)
- **Blood itself is in mise's registry.** `mise use -g blood@0.0.25` was tested
  in an isolated `MISE_DATA_DIR`: it downloads `blood-0.0.25-linux-x86_64.tar.gz`,
  extracts `blood`, `blood-dev`, `std-store` and `share/`, and
  `mise exec -- blood --version` prints `blood 0.0.25 (store vintage
  #e480e909)`. That is the mise alternative in the README.

### 4. Direct download

From the release page: unpack `haven-<ver>-linux-x86_64.tar.gz`, then run
`_tools/install.sh --plugin --enable` (or run `bin/haven` straight from the
unpacked directory).

## Prerequisites checklist

- [ ] `LICENSE` at the repo root; both draft PKGBUILDs declare `MIT` — confirm
      or change them together.
- [ ] `_tools/package-release.sh` run on the release commit; tarball and
      `SHA256SUMS` uploaded to the GitHub release.
- [ ] Omarchy PR: `pkgbuilds/haven/{PKGBUILD,.omarchy/package.json}` +
      `release/owners.json` via `bin/release-owners haven`.
- [ ] AUR (only if wanted): aur.archlinux.org account + SSH key; push
      `PKGBUILD` + `.SRCINFO` to `haven-bin.git`.
- [ ] Decide on `aarch64`: Omarchy's CI builds both arches for packages that
      declare them, but that needs an arm64 release tarball (Blood linux-arm64
      and wgpu-native arm64 assets exist upstream; the build is untested here).

## What the system package installs

| Path | Contents |
|---|---|
| `/usr/bin/haven` | wrapper: sets `HAVEN_THEME_HELPER`, execs `haven` |
| `/usr/bin/haven-install-plugin` | symlink → `/usr/share/haven/_tools/install-plugin.sh` |
| `/usr/lib/haven/haven` | the app + CLI binary |
| `/usr/lib/haven/libwgpu_native.so` | bundled renderer (`$ORIGIN` rpath) |
| `/usr/lib/haven/haven-theme-apply` | Omarchy palette-overlay helper |
| `/usr/share/haven/shell-plugin/background/` | Quickshell service source |
| `/usr/share/haven/_tools/install-plugin.sh` | per-user plugin installer |
| `/usr/share/applications/haven.desktop` | menu entry (`Exec=haven`) |
| `/usr/share/icons/hicolor/scalable/apps/haven.svg` | app icon |
| `/usr/share/licenses/haven/` | wgpu-native MIT/Apache texts (+ Haven's once added) |

Not covered by the system package: Omarchy's per-user recolored icon-set
templates (`~/.config/omarchy/icons/{papercraft,arcade,original}/…`, installed
by `_tools/install.sh`) — the package installs the plain hicolor icon only.
That can be a follow-up: ship the templates under `/usr/share/haven/` and have
`haven-install-plugin` or a small helper lay them down.

## Verified locally (2026-12-31)

- `_tools/package-release.sh` built a tarball from clean `HEAD` in ~10 s;
  two fixed-`SOURCE_DATE_EPOCH` runs produced the same sha256.
- Unpacked tarball: `readelf -d bin/haven` shows
  `RUNPATH: [$ORIGIN:$ORIGIN/../lib/haven:/usr/local/lib]`; `ldd` resolves
  `libwgpu_native.so` from `../lib/haven`; under `env -i` with a sandboxed
  `HOME`/XDG, `bin/haven monitors` lists both displays and exits 0 (no
  `LD_LIBRARY_PATH`).
- `_tools/install.sh` from the unpacked tarball into a sandbox `HOME` installed
  the binary, helper, bundled `libwgpu_native.so`, icon/desktop entry and icon
  templates; the installed `~/.local/bin/haven` resolved
  `~/.local/lib/haven/libwgpu_native.so` and ran; `_tools/install-plugin.sh`
  installed the plugin (qmllint + `omarchy plugin validate` passed).
- Both draft PKGBUILDs built with `makepkg -df` against the local tarball
  (`haven-bin-0.0.4-1-x86_64.pkg.tar.zst`, `haven-0.0.4-1-x86_64.pkg.tar.zst`,
  ~4.8 MB, 12.8 MB installed, all files root-owned). Extracting the package,
  `usr/lib/haven/haven` ran and found the bundled renderer via `$ORIGIN`;
  `usr/share/haven/_tools/install-plugin.sh` installed the plugin through its
  `haven-install-plugin` symlink.
- `mise use -g blood@0.0.25` in an isolated `MISE_DATA_DIR` installed and ran
  Blood 0.0.25; `mise ls-remote github:anomalyco/blood` lists 0.0.25/0.0.26.
- `sh -n` clean on all touched scripts; `python3 -I _tools/links.py` 0 broken.
