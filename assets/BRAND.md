# Haven brand

**The Wave-H.** Haven's mark is an **H** built from two rounded uprights and a
single S-wave crossbar — H for Haven, waves for the harbor, the wave/horizon in
every wallpaper, and the H that marks "every display" in the app rail.

Tagline: *Wallhaven, on every display.*

## Files

| File | Use |
|---|---|
| `haven.svg` | App icon. Gradient tile + ink glyph. 128 master; `_tools/install.sh` installs it as the plain `original` icon-set fallback (`~/.config/omarchy/icons/original/haven.svg`) or straight to `~/.local/share/icons/hicolor/scalable/apps/haven.svg` on non-Omarchy systems. |
| `haven.svg.tpl` | Omarchy **papercraft** icon-set template (512 grid): rounded tile in `{{ icon_main }}` → `{{ icon_main_end }}`, hard `{{ icon_shadow }}`, Wave-H cut out in `{{ icon_paper }}`. Installed to `~/.config/omarchy/icons/papercraft/haven.svg.tpl`. |
| `haven-arcade.svg.tpl` | Omarchy **arcade** (pixel) icon-set template: 16×16 grid of 28px cells, tile in `{{ icon_main }}`, H in `{{ icon_paper }}`, shadow in `{{ icon_shadow }}`. Installed to `~/.config/omarchy/icons/arcade/haven.svg.tpl`. |
| `haven-512.png` | Raster icon (512×512) for READMEs, listings, social cards. |
| `haven-mark.svg` | Monochrome glyph in ink (`#0b1020`), transparent — for light surfaces and tinting. |
| `haven-mark-on-dark.svg` | Monochrome glyph in text white (`#e6ebf5`), transparent — for dark surfaces. |
| `haven-wordmark.svg` | Horizontal lockup for **dark** backgrounds: icon + `Haven` in `#e6ebf5`. |
| `haven-wordmark-light.svg` | Horizontal lockup for **light** backgrounds: icon + `Haven` in `#0e1117`. |

The wordmark is set in **Sora SemiBold (600)** at −1.5% tracking, title case,
and converted to outlines — the SVGs carry no font dependency. Sora is
licensed under the SIL Open Font License 1.1.

## Following the theme

- **Dock / window icon.** Omarchy draws app icons in the active theme's
  colors: an icon set (papercraft default, arcade, original) holds
  `<Icon name>.svg.tpl` templates and `omarchy-theme-set-icons` renders them
  from roles derived from the palette (`icon_main`, `icon_main_end`,
  `icon_shadow`, `icon_paper`, …) into
  `~/.local/state/omarchy/current/icons/haven.svg`, linked at
  `~/.local/share/icons/hicolor/scalable/apps/haven.svg`. `_tools/install.sh`
  lays Haven's templates over the user icon-set directories
  (`~/.config/omarchy/icons/{papercraft,arcade}/haven.svg.tpl`, static
  `original/haven.svg`), removes any plain hicolor copy and runs
  `omarchy-theme-set-icons`; `haven-theme-apply` runs it again on every palette
  apply, so the H tile matches the rest of the themed icons. The tile is the
  brand gradient remapped to `icon_main → icon_main_end`, the Wave-H is the
  pale `icon_paper` cut-out and the hard shadow is `icon_shadow`.
- **In-app rail tile.** The 36×36 H tile gradients from the active saved
  theme palette (`src/ui/theme.blood` `brand_gradient`): ANSI 12 → 13 (bright
  blue → bright magenta) via `App.brand_palette()`, or the fixed brand
  gradient `#7aa2f7` → `#a78bfa` when no saved theme is active.

## Construction

On the 128-unit master grid:

- **Tile** — 128 × 128, corner radius **30**, brand gradient **`#7aa2f7` →
  `#a78bfa`** from top-left to bottom-right (the `accent → violet` pair in
  `src/ui/theme.blood` and `_shared/design/DESIGN.md`).
- **Uprights** — two rounded rectangles, 20 wide, 68 tall, corner radius 6,
  x 30–50 and 78–98, y 30–98. (68-unit glyph in a 128 tile = 30 units of safe
  margin on every side.)
- **Wave crossbar** — 16 thick S-curve, 4-unit straight stubs before the wave
  starts and after it ends, centreline amplitude 5.5, closed with 2.5-unit
  fillets where band and uprights meet. The glyph is one filled outline; the
  ink is `#0b1020` (accent-ink).
- The H is 180°-rotationally symmetric: a crest on the left, a trough on the
  right, level at the pillars.

## Type & lockup

- Wordmark: `Haven`, Sora SemiBold 600, tracking −0.015 em, cap height centred
  on the tile. Icon 128 + gap 38 + wordmark.
- Clear space: at least **25% of the mark height** on all sides (≈ 32 units on
  the 128 master). Keep other elements outside it.
- Minimum sizes: icon **16 px** (the H still resolves; the wave is a hint
  below ~32 px), horizontal lockup **120 px** wide.

## Colour

| Role | Hex |
|---|---|
| Gradient start (accent) | `#7aa2f7` |
| Gradient end (violet) | `#a78bfa` |
| Glyph ink | `#0b1020` |
| Text white (dark bg) | `#e6ebf5` |
| Canvas (dark bg) | `#0e1117` |
| Text dark (light bg) | `#0e1117` |
| Favourite heart | `#ff7a93` |

Use the gradient exactly as shipped; the glyph is always `#0b1020` on the
tile (or `#e6ebf5` / `#0b1020` in the monochrome marks). Don't introduce new
palette colours for the logo.

## Don't

- Don't recolour the glyph, tile or gradient, or apply shadows, bevels, outlines
  or glow.
- Don't stretch, rotate, or re-typeset the wordmark in another face.
- Don't place the ink tile on a mid-tone or dark surface without clear space and
  the light lockup/monochrome mark instead.
- Don't redraw the crossbar as a straight bar — the wave is the mark.

## In the app

The rail draws a 36 × 36 brand tile (`src/ui/widgets.blood`) with an **H**
glyph in white on the same `accent → violet` gradient; the launcher icon is the
full Wave-H tile. The shared H and gradient keep the two consistent.
