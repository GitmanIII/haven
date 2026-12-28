# Color extraction + Omarchy theme — verified notes (2026-12-28)

Reference implementation: the user's Aether fork at
`/tmp/opencode/aether-fork` (read-only reference; Haven reimplements, it does
not call `/usr/sbin/aether`). Installed Aether 5.2.0 is useful only to compare
palette output (`aether --extract-palette <image> --json`).

## What Haven adds

- Choose a pending wallpaper per display (clicking a card while a display is
  targeted; no download/apply), then extract a 16-color ANSI palette from one
  display's chosen/current wallpaper, or an equal-weight blended palette from
  all displays' chosen/current wallpapers.
- Preview it in the inspector (`THEME PALETTE`, 8×2 swatches, `COLORS FROM`
  chips `Mixed` / each display, `Apply theme`).
- Save it as a new user Omarchy theme `haven`
  (`~/.config/omarchy/themes/haven/colors.toml`) without changing wallpapers or
  per-display assignments; stock themes in `/usr/share/omarchy/themes` are
  never modified.

In scope: Aether's `normal` extraction mode (auto mono/chromatic), dark mode
by default, `--light` in the core/CLI, equal-weight multi-image blend.
Out of scope for now: Aether's other ~20 extraction modes, adjustments,
blueprints, persisted theme history, light UI toggle.

## Aether extraction algorithm (`internal/extraction/`, `internal/color/`)

Read these Go files directly (they are the source of truth):

- `internal/color/{oklab,convert,accessibility,darken_lighten}.go`
- `internal/extraction/{pixel_sampler,median_cut,analysis,extractor,extractor_multi,normalize,palette_chromatic,palette_monochrome,palette_modes,palette_schemes,palette_practical,palette_moods,constants}.go`
- `internal/theme/{state,writer,omarchy_install}.go`, `internal/template/variables.go`, `templates/colors.v4.toml`

Key facts (Aether constants, `normal` mode):

1. **Sampling** (`pixel_sampler.go`): decode image, scale to fit within
   400×400 preserving aspect (CatmullRom kernel), step through pixels so at
   most ~50,000 samples, skip alpha < 128, keep RGB. `MinPixelsToSample = 1000`
   in Aether; extraction requires at least `MinPixelsToSample/10 = 100`
   sampled pixels. On this machine `magick` (ImageMagick 7.1.2) exists;
   `std.sys.run_bytes(cmd, limit)` in Blood captures raw bytes
   (`magick <path> -auto-orient -filter Catrom -resize 400x400 -depth 8
   rgba:-`, plus a dimensions lookup or PPM header parse). Missing/unreadable
   images are skipped for blends; no readable image → readable `CoreError`.
2. **Multi-image blend** (`extractor_multi.go`): every image contributes
   equally regardless of resolution: sample each image, truncate every sample
   list to the smallest sample count, concatenate in input order. (Same path
   twice yields the same palette as once.)
3. **Dominant colors** (`median_cut.go`): RGB → OKLab; graded chroma boost
   (`ChromaBoostThreshold = 0.04`, `ChromaBoostMaxExtra = 3`,
   `ChromaBoostRampChroma = 0.16`: pixels above threshold get 1 extra copy at
   threshold ramping to 3 extra copies); OKLab median-cut to
   `DominantColorsToExtract = 48` buckets (split largest perceptual volume
   `ΔL·ΔA·ΔB·n`, lightness range × 1.2 for longest axis, median split,
   average in OKLab, convert to hex); sort buckets by pixel count descending;
   normalize counts to coverage weights.
4. **Normal mode auto-detect** (`analysis.go` `isMonochromeWeighted`):
   monochrome when chromatic coverage (`C >= 0.04`) is below 6% or the
   coverage-weighted hue cluster magnitude is > 0.85. Otherwise chromatic.
5. **Chromatic palette** (`palette_chromatic.go`):
   - bg = darkest (light mode: lightest) among top 12 dominant colors with
     score `extremity + 0.6 * coverage_weight`; if too mid in dark mode
     (`L > 0.20`) synthesize OKLCH `L=0.12, C=min(lch.C,0.05)` preserving hue
     (light: `L < 0.85` → `L=0.94, C=min(C,0.04)`).
   - fg = opposite lightness with coverage bias, min contrast 7.0 (synthesize
     `L=0.97`/`0.05` fallback); exclude fg/bg from ANSI picks.
   - ANSI 1–6: globally greedy assignment of pool colors to canonical OKLCH
     hues `{29.2, 139.1, 111.3, 266.7, 326.4, 194.8}` using
     `CalculateColorScore` (hue distance ×2, chroma penalty, lightness
     penalty).
   - `normalizeChromaticAccents`: constrain each accent to coverage-supported
     hue clusters (30° bins, support ≥ 0.025, chroma ≥ 0.04; gray picks fold
     to nearest cluster or stay neutral when none), lift chroma to
     `clamp(0.85 * salientChroma, 0.05, 0.16)`, separate colliding accents by
     OKLab distance 0.05 via lightness.
   - `finalizePalette`: color 8 = comment color (bg lightness ±0.30, chroma
     0.01, contrast ≥ 3.0); colors 9–14 = `GenerateBrightVersion` of 1–6;
     color 15 = bright version of 7; enforce contrast ≥ 4.5 for ANSI 1–6
     against bg (boost OKLCH L in 0.03 steps), regenerate brights.
6. **Monochrome palette** (`palette_monochrome.go`): detect tint
   (`detectMonochromeTint`: chroma-weighted circular mean, avg chroma < 0.008
   → true grayscale); gray path = neutral lightness ramp anchored to readable
   lightness; tinted path = fold canonical hues into `±46°` (auto) around base
   hue, chroma scaled by salient chroma floor 0.4, even lightness ramp with
   min step 0.072; bg/fg from lightest/darkest with muddy-bg synthesis
   (`dark L > 0.35 → 0.14`, `light L < 0.75 → 0.94`), ensure headroom, fg/bg
   contrast fallback 7.0; brights = ramp + 0.07 (light -0.07); color 15
   near-extreme.

Blood has `std.f64` (`sqrt`, `pow`, `cbrt`, `atan2`, `sin`, `cos`, `round`,
`floor`, etc.), `Vec`, `Map`, `std.bytes`, `std.sys.run_bytes`, and
`std.json`. Performance: keep pixel sampling bounded (≤ 50k samples; sampling
fewer still coherent) and median-cut splices cheap; extraction runs after a
painted busy state so ~0.1–1 s is acceptable, and unit tests should use small
synthetic pixel sets (≥ 100 pixels).

Reference palettes from installed Aether (`--extract-palette <path> --json`,
dark/normal) on this machine's wallpapers:

- `/home/emil/Pictures/Wallhaven/d8mgjj.jpg`:
  `#0C0A0A #b88886 #eab699 #ffe0c4 #9f7086 #d897a5 #ffce99 #C6E1DF
   #686060 #d69a97 #ffc8a3 #ffdbb9 #bb819c #faa7b9 #ffe1a0 #fff1f1`
- `/home/emil/Pictures/Wallhaven/xed683.jpg`:
  `#1D0804 #c8876b #f3ba73 #ffe295 #b76973 #f29085 #ffd666 #F1C9AA
   #6e6764 #e99775 #ffcc6c #ffd975 #d77784 #ff9d8f #ffe854 #fef2ed`

Exact hexes can differ by a few units if sampling/resize differs, but the
same palette shape (dark tinted bg, muted warm accents, bright row) is the
target.

## Omarchy theme application (verified)

- Current runtime theme dir: `~/.local/state/omarchy/current/theme` (the
  active `theme.name` is `tokyo-night` at the time of writing). Current
  global background symlink: `~/.local/state/omarchy/current/background`
  → `.../current/theme/backgrounds/0-liftoff.webp`.
- User themes: `~/.config/omarchy/themes/<name>/`; `omarchy theme set <name>`
  stages user theme files over official ones, generates app configs via
  `omarchy-theme-set-templates` from `colors.toml`, swaps
  `current/theme`, then retints the shell/apps.
- `OMARCHY_THEME_SKIP_BACKGROUND=1 omarchy theme set haven` skips the
  background switch (`shell applyTheme` only) — use `env
  OMARCHY_THEME_SKIP_BACKGROUND=1 omarchy theme set haven` from Blood.
- Caveat: the swap replaces `current/theme`; the current background symlink
  points inside it. Before applying, copy the resolved current background
  file into `~/.config/omarchy/themes/haven/backgrounds/<basename>` so the
  link stays valid after the swap and `omarchy-theme-set` finds a background
  (no generated background needed).
- `colors.toml` format for Omarchy v4 = Aether `templates/colors.v4.toml`
  with `template.BuildVariables` derivations:
  `mode`, `accent` (= blue / palette 4), `selection` (lighten bg 10% in dark;
  darken 85% in light when using default selection), `selection_foreground`
  (= bg), `muted` (= bright_black / palette 8), `background` (= palette 0),
  `dark_background` = darken(bg, 75%), `darker_background` = darken(bg, 50%),
  `lighter_background` = lighten(bg, 10%), `foreground` (= palette 7),
  `dark_foreground` = darken(fg, 75%), `light_foreground` = lighten(fg, 15%),
  `bright_foreground` = lighten(fg, 25%), `red/yellow/green/cyan/blue/
  magenta` = palette 1,3,2,6,4,5, `orange` = lighten(red, 15%), `brown` =
  darken(orange, 60%), `bright_red/yellow/green/cyan/blue/magenta` = palette
  9,11,10,14,12,13. `darken` multiplies channels by percent/100 rounded;
  `lighten` blends toward white by percent/100 rounded.
- Rollback: `omarchy theme set <previous-theme>` (e.g. `tokyo-night`); the
  theme is a user theme, no stock files are modified.
- Do not run live `omarchy theme set` from tests or worker development; the
  lead verifies live apply and restores the previous theme/background.
