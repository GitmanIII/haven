# Haven — product & design spec

> Owner: lead designer. Factory reference for every workstream. If code and this
> file disagree, this file wins until the lead edits it.

## 1. What Haven is

**Haven** is a Wallhaven wallpaper manager for Omarchy (Hyprland + Quickshell):
browse Wallhaven, see what actually fits each attached display in its real
orientation, and set a different wallpaper per monitor.

Tagline: *Wallhaven, on every display.*

In scope for v1:
- Wallhaven search with filters (query, color, resolution constraint, sort,
  purity, categories) and pagination ("Load more").
- Monitor detection from Hyprland; display chips mirror every attached display
  (effective resolution + orientation, including rotated/portrait outputs).
- Format-true masonry grid of wallpaper cards: thumbnails follow each
  wallpaper's real orientation (portrait wallpapers are tall cards, landscape
  ones short), with palette strips and metadata; right
  inspector with large preview, metadata, palette, per-display assignment rows
  (Set + Clear), command hint, tags and actions.
- Wallpapers view: the rail has Wallpapers (the single Wallhaven results feed)
  and Themes (a separate saved-themes view); there is no Displays view — the
  display strip and inspector rows carry all monitor targeting. Local
  downloads stay in the library/`~/Pictures/Haven` and are never mixed into
  Wallpapers or labeled `Local`. There is no favorites feature: now that saved
  themes snapshot their wallpapers, stars only cluttered the feed (no heart
  buttons, no favorites.json, no All/Wallhaven/Favorites tab strip).
- Applying per display through Haven's Quickshell background plugin
  (`haven.wallpaper`, cloned from Omarchy's stock background service) and
  applying to all displays through `omarchy theme bg set`.
- **Themed logo.** The app icon follows the active theme through Omarchy's
  icon set: `assets/haven.svg.tpl` (papercraft template on the 128-unit master
  scaled ×3: gradient tile `icon_main → icon_main_end`, hard `icon_shadow`,
  pale `icon_paper` Wave-H cut out) and `assets/haven-arcade.svg.tpl` (arcade
  pixel template) are installed into the user's icon-set overlays
  `~/.config/omarchy/icons/{papercraft,arcade}/haven.svg.tpl`, the plain
  `haven.svg` into `~/.config/omarchy/icons/original/haven.svg`;
  `_tools/install.sh` drops any plain hicolor copy, runs
  `omarchy-theme-set-icons` (which draws the template into
  `~/.local/state/omarchy/current/icons/haven.svg` and links
  `~/.local/share/icons/hicolor/scalable/apps/haven.svg` to it), and
  `haven-theme-apply`'s retint redraws it on every palette apply. The in-app
  rail brand tile gradients from the active saved theme palette (ANSI 12 → 13,
  bright blue → bright magenta; white H), falling back to the fixed accent →
  violet when no saved theme is active.
- **Return to default Omarchy** in the Themes view: disables the
  `haven.wallpaper` clone (Omarchy restores the stock `omarchy.background` it
  replaced), makes sure `omarchy.background` is enabled, and clears Haven's
  palette overlay by refreshing the active runtime theme from its own source.
  It uses only Omarchy's own `omarchy plugin ...` / `omarchy theme refresh`
  commands — never edits `shell.json`, the menu, or stock files, never hides
  Omarchy's theme/background pickers — and keeps Haven's app, saved themes,
  downloads and assignments. When the per-display service is off the card
  reports Omarchy defaults are active and offers `Enable Haven per-display
  wallpapers` (Omarchy's own `rescanPlugins` / `plugin enable haven.wallpaper`
  / `reloadPlugins`); applying a theme with pending display picks or saved
  wallpapers also re-enables the service when it is off.
- Theme palette (from Aether): choose a pending wallpaper per display,
  extract a 16-color ANSI palette from one display's chosen/current wallpaper or
  a blended palette from all displays (equal-weight OKLab median-cut
  extractor), preview it in the inspector, optionally name it, and apply it as
  a Haven-owned palette overlay on the active Omarchy theme. Each applied
  palette is saved as a Haven theme folder `~/.config/haven/themes/<id>/`
  (`theme.json` + `colors.toml`; custom name or auto `Theme N`), selectable,
  re-applicable and deletable in the separate Themes view. `theme.json` also
  snapshots the current per-display wallpaper assignments from
  `~/.config/haven/backgrounds.json`; applying a saved theme restores both its
  palette and its saved wallpapers (legacy palette-only themes leave wallpapers
  untouched). `Apply theme` also
  applies each display's pending chosen wallpaper first. Haven never registers
  a user theme in Omarchy's theme picker or touches stock themes.
- A small CLI sharing the same core (`haven set <id> --display DP-4`,
  `haven theme --display DP-4 --preview`).

Out of scope: color-adjustment sliders, blueprints/theme renaming/history,
light-mode UI toggle (dark only in the inspector; CLI `--light` is available),
image editing/cropping/blur, accounts, sources other than Wallhaven, video
wallpapers.

## 2. Principles

1. **Dense, quiet, pro tool.** Dark slate shell, hairline borders, one periwinkle
   accent. Wallpapers and palettes carry the color, not the chrome.
2. **Monitors are first-class.** The display target is visible everywhere it
   matters: display strip, inspector buttons and per-display rows; the
   overview's card format follows the wallpaper's real orientation.
3. **No dead controls.** Hide or omit anything that does not work on this
   machine (e.g. per-display rows when no monitors).
4. **Never freeze silently.** Network work runs as non-blocking background
   jobs; errors are readable sentences in the UI, not stderr.
5. **Follow the reference.** The layout mirrors the supplied Aether Wallpapers
   screenshot: left rail, header with counts + search, filter row, card grid
   with palette strips, right inspector with palette + command box +
   primary/secondary buttons + tags. Adapt, don't reinvent.

## 3. Design tokens

Use these exact colors (`ui.Color.from_rgb(0xRRGGBB, 1.0)` / `srgb`):

| Token | Hex | Use |
|---|---|---|
| canvas | `#0e1117` | window + results background |
| rail | `#11151d` | left rail |
| panel | `#121722` | top bar, inspector |
| strip | `#101520` | display strip background |
| surface | `#161c28` | cards, list rows |
| raised | `#1c2333` | chips, inputs, hover fill |
| input | `#0f141f` | search field, segmented track, command box |
| selected | `#1b2740` | selected card / active nav / active tab |
| border | `#252d3d` | hairlines |
| border-strong | `#34405a` | hover borders, secondary buttons |
| accent | `#7aa2f7` | primary button, selection, active markers |
| accent-hover | `#8fb2ff` | primary hover |
| accent-ink | `#0b1020` | text on accent |
| text | `#e6ebf5` | primary text |
| text-muted | `#94a0b8` | secondary text |
| text-dim | `#626d83` | labels, counts, placeholders |
| success | `#7bd88f` | assigned / done |
| warning | `#e0af68` | degraded (no per-display service) |
| danger | `#f7768e` | errors |
| scrim | `#0b0f18` at 82% | pills over images |
| placeholder-a | `#1a2233` | image placeholder gradient start |
| placeholder-b | `#232d44` | image placeholder gradient end |

Brand mark gradient: accent `#7aa2f7` → violet `#a78bfa` (135°-ish).

Typography (points, logical px at 100%):
- Page title 20 semibold; section caps label 10, letter-spaced feel, dim.
- Card id 13 semibold; body 13; small 11.5; meta 11 muted; tiny 10 dim.
- Command hint 11.5 (monospace feel — tabular digits is fine).

Rhythm: spacing scale 4/8/12/16/20/24. Radii: card 10, image 8, chip/button 7–8,
segmented pill 6, swatches 3–5, palette strip 2. Borders: 1px hairline; selected
card 1.5–2px accent.

## 4. Window & layout

Default window **1440 × 900**, minimum usable **1100 × 700**, title "Haven".

```
┌──────┬──────────────────────────────────────────────────────────────────────┐
│      │ TOP BAR  (60px, spans main + inspector)                              │
│ rail │ Wallpapers   96 shown · 281,900 on Wallhaven            [Search Wallhaven]│
│ 72px ├──────────────────────────────────────────────────┬───────────────────┤
│      │ DISPLAY STRIP (48px)                             │ INSPECTOR         │
│  ▦   │ DISPLAYS [All][▭ HDMI-A-2 3840×2160][▯ DP-4 …]  │ 336px, bg panel   │
│ Wall │                                                  │ preview           │
│      ├──────────────────────────────────────────────────┤ id / meta         │
│  ♥   │ FILTER BAR (52px)                                │ id / meta         │
│ Favs │ Color ●●●●●●●●●●●●  Resolution: DP-4 ≥ 2560×1440  │ PALETTE PREVIEW   │
│      │ Sort: Latest  Purity: SFW  Categories: All  S M L│ swatches          │
│      │                                                  │ command box       │
│      │ RESULTS MASONRY (scroll, format-true cards)      │ [Set for DP-4]    │
│      │ ┌──────┐ ┌──────┐ ┌──────┐                       │ [Download only]   │
│      │ │ tall │ │ short│ │ tall │                       │ SET FOR A DISPLAY │
│      │ │ ♥    │ │ ♥    │ │ ♥    │                       │ rows [Clear][Set] │
│      │ │ pal. │ ├──────┤ │ pal. │                       │ TAGS              │
│      │ │ id   │ │ ┌────┤ │ id   │                       │ status line       │
│      │ └──────┘ │ │shrt│ └──────┘                       │                   │
│      │          └─┴────┘                                │                   │
│      │              [ Load more ]                       │                   │
└──────┴──────────────────────────────────────────────────┴───────────────────┘
```

- **Left rail (72px, `rail`, right hairline):** brand mark 36×36 (radius 10,
  gradient = active saved theme palette ANSI 12 → 13 bright blue → bright
  magenta via `haven.ui.theme.brand_gradient(s.brand_palette())`, fixed accent
  → violet when no saved theme is active; white "H") at top (14px margin). Two nav
  buttons 56×56 stacked: **Wallpapers** (grid glyph ▦) and **Themes**
  (glyph ◈). Pressing **Wallpapers** closes Themes and shows the results feed;
  pressing **Themes** opens the separate Themes view. There is no Displays
  rail item or view. Active: `selected` fill, accent text, 2px accent bar at
  the left edge; Wallpapers is active on the results view, Themes on the
  Themes view. Inactive: text-muted, hover `raised`. The brand tile also emits
  `Nav.Wallpapers`.
- **Top bar (60px, `panel`, bottom hairline):** on the Wallpapers view:
  left title "Wallpapers" + subtitle; right search (no tab strip). Search field
  250×34, `input` bg, hairline, radius 8, leading canvas-drawn magnifier,
  placeholder `Search Wallhaven`. On the Themes view: title `Themes` + subtitle
  `<n> saved theme(s)`; the search box is hidden.
- **Main + inspector split:** on the Wallpapers view, below the top bar
  `row` with main column `flex 1` and inspector `336px`. Inspector: `panel` bg,
  left hairline, 18px padding, vertically scrollable. The Themes view uses the
  full main width below the top bar (no display strip, filter bar or
  inspector).
- **Display strip (48px, `strip`):** tiny caps label
  `DISPLAYS`; chips: `[All displays]` then one per monitor (orientation glyph,
  name, `W×H`, and `· <id>`: the display's pending choice in accent while it
  differs from what is applied, else its applied assignment in success).
  Selected target = `selected` bg + accent border. The resolution constraint
  lives only in the filter bar's `Resolution` chip (clicking cycles AtLeast →
  Exact → Any); there is no duplicate Resolution control in the strip.
- **Filter bar (52px, canvas, bottom hairline, 16px side padding):**
  - 12 color swatches 18×18 (radius 4, gap 4): `cc3333 ff9900 ffff00 77cc33
    0099cc 0066cc 663399 ea4c88 996633 000000 999999 ffffff`. Single-select;
    selected shows accent ring + brighter border. Click same = clear.
  - `Resolution  DP-4 ≥ 2560×1440` chip (reflects target + mode; clicking
    cycles AtLeast → Exact → Any). Accent border when constrained, neutral when
    Any.
  - `Sort  Latest` chip (cycles Latest → Relevance → Top → Views → Favorites →
    Random). Default Latest; non-default value gets accent border.
  - `Purity SFW` chip opens a popover anchored under the chip (overlay above the
  window, scrim + click-outside/Escape dismiss): `SFW` / `Sketchy` / `NSFW`
  options plus `API KEY` label, input (`wallhaven API key…`) and note
  `Saved to ~/.config/haven/config.json`. NSFW is dimmed (opacity 0.45) and
  unselectable until an API key is stored; hovering the dimmed option shows an
  amber hint `NSFW requires an API key` under the options. The field edits
  `App.api_key` live and persists config.json on every change
  (`store.save_config`); `WALLHAVEN_API_KEY` still wins over config at startup.
  Picking an option closes the popover and re-runs the search; the chip keeps
  an accent border while non-SFW or while the popover is open.
  - `Categories  All` chip (cycles All → General → Anime → People; non-All
    accent border).
  - Right aligned: `Palette preview` (11 dim) + segmented `S M L` (default M).
- **Results masonry — one tile scale, flipped by orientation:** `scroll`
  container, padding 16, gap 14. Every card's image box shares one long side
  `L` (`img_long`): a landscape 16:9 card is `L × 0.5625L` (e.g. 307×173), its
  portrait 9:16 counterpart is `0.5625L × L` (173×307) — the same tile rotated
  90°, so both keep the thumbnail's pixel scale (no blown-up portrait tiles).
  Short/long is clamped to 0.54–1.0; unknown dims fall back to 16:9 landscape.
  Layout (`state.grid_layout`): landscape/mixed sets use wide columns
  (`col_w = L + 16`, `cols` from S/M/L min card widths 210/286/390) and centre
  the narrower portrait cards inside them; an all-portrait set (e.g. targeting
  the rotated DP-4) uses narrow columns (`col_w = 0.5625L + 16`, more columns:
  M → 5 instead of 3) with the same long side. Cards are dealt round-robin
  into top-aligned columns (`col = i % cols`, slot = `i / cols`). Portrait
  long side stays within the landscape scale (at M it matches within ~1px; S/L
  round to slightly smaller, never larger). "Load more" button centered at the
  bottom when `meta.current_page < meta.last_page` / more pages exist.

## 5. Components

### 5.1 Wallpaper card (C)
- Container `col`, `surface` bg, 1px `border`, radius 10, padding 8, gap 8;
  hover `raised` bg + `border-strong`; selected `selected` bg + 2px `accent`
  border. Whole card click → `Msg.Select(index)`.
- Image box: `card_image_size(card, img_long)` — landscape `(L, L·h/w)`,
  portrait `(L·w/h, L)` with short/long clamped 0.54–1.0 (unknown dims →
  `(L, 0.5625L)`), `#0e131d` bg, radius 8, clipped. The card box is
  `image_w + 16` wide (cap `col_w`): landscape cards fill their column, narrow
  portrait cards are centred in it. Image fitted inside preserving aspect
  (fit = min(box_w / wp_w, box_h / wp_h), centered).
  Thumbnail source must itself keep the format: Wallhaven `thumbs.large` is a
  16:9 centre crop (fine only for exact 16:9 landscape wallpapers); every
  other wallpaper uses `thumbs.original` (whole image, real aspect, max side
  300). Cache file `<id>.aspect.jpg`. No image yet → placeholder gradient +
  nothing else (no spinner spam).
- Palette strip: 8 segments, flex fill, height 6, gap 2, radius 2, from the
  wallpaper's 8 palette hexes.
- Footer: line 1 = id (13 semibold); line 2 = `3840 × 2160 · Wallhaven` (11
  muted); optional success dot before the meta when assigned to the current
  target display.

### 5.2 Grid states (C)
- Skeleton: 6 placeholder cards (same geometry, gradient image block, muted
  bars) while the first search runs; caption "Searching Wallhaven…" above.
- Empty: centered glyph + title + one-line hint (copy in §8).
- Error: centered title + message + `Retry` button (`Msg.Refresh`).

### 5.3 Inspector (C) — `panel` bg
- No selection: centered muted "Select a wallpaper to preview it here."
- Preview: image box fill width × height = width × (wp_h / wp_w) clamped
  140–240, radius 10, hairline border, `#0e131d` bg, fitted image.
- Title row: id 18 semibold (no heart button).
- Meta line 11 muted: `3840 × 2160 · SFW · General · 11.9 MB · PNG` (category
  title-case, file type from after `/`, human size 1 decimal).
- Palette: header row `PALETTE PREVIEW` (caps 10 dim) … `Auto · dark` (10 dim);
  grid 4 columns × 2 rows of swatches, height 26, radius 5, gap 6.
- Theme palette block (`theme`, rendered only when at least one monitor is
  attached): header row `THEME PALETTE` (caps 10 dim) … `Auto · dark` (10 dim).
  Below it an 8-column × 2-row ANSI swatch grid (`swatches`: row 0 = colors
  0–7, row 1 = colors 8–15; each swatch height 20, radius 4, gap 4) from the
  extracted 16-color palette. While extracting with no palette show
  `Extracting colors…` (11.5 muted); on error show the readable message
  (11.5 danger) instead of swatches. Then caps label `COLORS FROM` and a row
  of source chips (`sources`): `Mixed` (index 0; blends every display's
  chosen/current wallpaper equally) then one chip per display in monitor order
  (index = 1-based monitor index, label = monitor name). Active chip =
  `selected` bg + accent border; idle = `raised` + border. Clicking emits
  `Msg.ThemeSource(PaletteSource.Mixed | PaletteSource.Display(index))`.
  Default source is `Mixed`. Clicking a card while a display is the target
  records that wallpaper as the display's pending choice without downloading or
  applying it; switching target reselects that display's pending choice, and a
  fresh search re-selects it when present. Switching back to a display target
  (or `All displays`) restores the pages previously loaded there with
  `Load more` for the same query; a new target automatically searches with
  that monitor's constraint (selecting/choosing a card or applying a wallpaper
  keeps the loaded page and exact scroll offset). The palette source for a
  display is
  its pending choice (downloaded full file when Local, else its format-true
  thumbnails, fetched before extraction), then its assigned wallpaper path, or
  the global Omarchy background when unassigned. `Mixed` blends each display's
  choice/assignment equally, so choosing one wallpaper per display updates the
  mixed palette before either is applied. Below the `COLORS FROM` chips is a
  caps `THEME NAME` label and single-line input (`name_row`/`name`, input bg,
  hairline, radius 7, h 30, placeholder `Theme name (optional)`, value =
  `theme_name`; editing updates the state hot box and emits
  `Msg.ThemeNameEdited`). Below it a full-width accent button (`apply`, h 34,
  radius 8, accent-ink text 12.5 semibold): `Apply theme`; while busy
  `Applying theme…` (dim, no click); disabled/no-op while loading, busy, or
  palette missing. Clicking emits `Msg.ApplyTheme`, which first applies every
  display's pending chosen wallpaper to that display (download if needed,
  write both assignment keys, refresh the per-display service), leaving
  displays without a pending choice untouched, and then writes the palette to
  a new Haven theme folder `~/.config/haven/themes/theme-NNN/` (`theme.json`
  metadata + `colors.toml`) — deduping identical palettes/modes into the
  existing theme (a newly typed name renames it) — and applies it as an overlay
  on the active Omarchy runtime theme via Haven's palette helper. The typed
  name is used when non-empty (trimmed), else the auto name `Theme N`; the
  name field clears after a successful apply. The active Omarchy theme name,
  background link, and theme picker entries are left untouched; selecting any
  Omarchy theme (or `omarchy theme refresh`) rebuilds the runtime theme from
  its source and clears the overlay. The busy state stays until both the chosen
  wallpapers and the theme finish (or report readable errors), and the
  palette/source refreshes if a chosen pick moved to a downloaded Local file.
  Status line: `✓ Theme applied — <theme name>` when there were no pending
  choices; `✓ Theme applied — <theme name> · wallpapers set on <display, …>`
  when choices were also applied; partial/complete failures report the theme
  result and each failed display readably (`✕ … wallpaper set failed: DP-4:
  …`), while keeping the updates that did succeed.
- **Themes view (separate rail tab):** scrollable full-width list of saved
  themes under the top bar. Empty: glyph `◈`, title `No saved themes yet.`,
  hint `Apply a theme from the inspector to save it here.` Each saved theme is
  a full-width card row (surface bg, border radius 10, padding 10; active =
  selected bg + accent border): 8×2 grid of 16 swatches (176px wide, 16px tall,
  3px gaps), name + meta `16 colors · Dark`/`Light` (plus ` · <n> wallpaper(s)`
  when the theme carries a non-empty wallpaper snapshot), an `Apply` button
  (accent `Active` badge when it matches the active runtime palette), and a
  `Delete` button (danger hover) that emits `Msg.DeleteSavedTheme(index)` and
  removes its folder from `~/.config/haven/themes/`. Clicking Apply emits
  `Msg.ApplySavedTheme(index)`; both buttons dim/disable while theme busy.
  Apply restores the saved palette overlay and, when the theme carries a
  wallpaper snapshot, writes those per-display assignments to
  `~/.config/haven/backgrounds.json` and refreshes the background service
  (legacy palette-only themes leave wallpapers untouched; with the per-display
  service off the assignments are still saved and the status says so).
  Readable theme errors and success status lines (`Deleted theme — <name>`,
  `Theme applied — <name>`) show at the top of the view.
  Above the saved-theme list (below the status/error lines) is the **OMARCHY**
  section (caps label `OMARCHY`, key `omarchy_label`) with an `omarchy_card`
  (surface bg, border, radius 10, padding 12, gap 8): title
  `Haven per-display wallpapers are active` (13 semibold) and hint
  `Return to Omarchy's stock background and theme colors. Haven stays installed with your saved themes.`
  (11.5 muted) while `service_ok` is true, plus a raised 34px button
  `Return to default Omarchy` (key `return_default`; `Returning to default Omarchy…`
  while `mode_busy`; disabled when `mode_busy || theme_busy`) emitting
  `Msg.ReturnToDefaultOmarchy`. When `service_ok` is false the card shows title
  `Omarchy defaults are active`, hint
  `Haven's per-display wallpaper service is off. Enable it to use saved wallpapers and per-display Set.`
  and a raised 34px `enable_haven` button `Enable Haven per-display
  wallpapers` (`Enabling Haven wallpapers…` while `mode_busy`; disabled when
  `mode_busy || theme_busy`) emitting `Msg.EnableHavenWallpapers`. It renders
  even with no saved themes.
- Command box: `#0b0f17` bg, hairline, radius 8, padding 10; line 1:
  `❯ ` accent + `haven set 6lqlqw --display DP-4` (text, 11.5); line 2:
  success `✓ per-display service active` or warning `! per-display service
  not installed — single-display Set unavailable` (11). A single-display
  `Set for <display>` requires the per-display service: when it is unavailable
  the UI reports the clear error and never calls global `omarchy theme bg set`
  (which would overwrite the other monitor).
- Primary button (full width, h 36, radius 8, accent bg, accent-ink text 13
  semibold): `Set for DP-4` (target display) / `Set for all displays` (target
  All) / busy `Setting DP-4…`. Click → `Msg.Apply(index)`.
- Secondary button (h 34, `raised` bg, `border-strong`, text 12.5):
  `Download only`; when locally present: `Downloaded ✓` (dim, no-op). Click →
  `Msg.Download(index)`.
- Tertiary quiet text button under the secondary button: `Open page ↗` (11.5
  muted, hover text; emits `Msg.OpenPage(index)`).
- `SET FOR A DISPLAY` caps label; one row per monitor: `input` bg, hairline,
  radius 8, padding 8, gap 8; orientation glyph; col(name row with a 6px
  success dot when this wallpaper is current on that display, then the name
  12.5; `2560 × 1440 · landscape` 10.5 muted); right side: when current (and
  not busy) a 46×26 ghost `Clear` button (hover danger, emits
  `Msg.ClearDisplay(display_index_1based)`), then the 46×26 `Set` button
  (raised, border-strong; hover accent; emits `Msg.ApplyTo(index,
  display_index_1based)`). `busy_apply` disables Set and hides Clear.
- `TAGS` caps label + wrapped chips (raised bg, radius 5, 11 muted, padding
  6×3); not loaded → `Loading tags…`; none → `No tags`.
- Status line at bottom if non-empty (`Msg`-driven): success `✓ …` or danger
  `✕ …` 11.5.

## 6. Display & resolution logic

- Monitor source: `hyprctl monitors all -j`, keep `disabled == false` and
  `mirrorOf == "none"` (or empty). `rotated = transform in {1,3,5,7}`;
  effective pixel `W×H = rotated ? (height, width) : (width, height)`.
  Portrait = effective height > effective width. Ratio = reduced `W:H` string
  in Wallhaven form (`16x9`, `9x16`).
- `key` = `make:model:serial` when serial non-empty, else connector name;
  assignments are written under BOTH the serial key and the connector name.
- Target: `0` = all displays, `i+1` = monitor i. Search constraint:

  | Target | Mode | Wallhaven params |
  |---|---|---|
  | display | AtLeast (default) | `atleast=WxH` + `ratios=<ratio>` (if ratio supported by Wallhaven) |
  | display | Exact | `resolutions=WxH` |
  | display | Any | none |
  | all | AtLeast | `ratios=<union of display ratios>` + `atleast=<min W>x<min H>` (dimension-wise min over displays) |
  | all | Exact | `resolutions=<each display WxH, comma separated, deduped>` |
  | any | Any | none |

  Supported Wallhaven ratios: 16x9, 16x10, 21x9, 32x9, 4x3, 5x4, 3x2, 1x1 and
  their portrait inverses (9x16, 10x16, 9x21, 9x32, 3x4, 4x5, 2x3). If a
  display's computed ratio is not in that set, omit `ratios` and rely on
  `atleast`; if the union mixes unsupported ratios, omit `ratios` only when
  nothing supported remains.
- Chip label: `DP-4 ≥ 2560×1440`, `DP-4 = 3840×2160`, `All displays ≥ 2560×1440`,
  `All displays = 2 sizes`, `Any`. (Use "×" U+00D7, not "x".)

## 7. Data flow & timing rules

- Network calls are non-blocking: search, detail and thumbnail downloads run
  through `haven.core.net.start_get`/`poll_get` (detached `sh` + curl writing
  body / `.err` / `done` markers in `~/.cache/haven/net/`) and are polled from
  the 40 ms tick, so the UI loop never blocks on curl. Other slow core calls
  (apply/download, palette extraction) stay synchronous; UI must show busy
  state before running them: set state, schedule the work with
  `cmds.after(16, .RunPending)` (B), so one frame paints first.
- Startup: the window opens at the 1440×900 spec size and the compositor
  resizes it a moment later. Until the real `scene.vp()` width/height has
  been observed (`App.viewport_synced`; 1.2 s grace for a never-resized
  floating window) `shell.draw` paints only the host clear tone
  (`theme.boot_bg()`), so the first presented content is already laid out at
  the final width; the between-turns viewport check invalidates on change.
- Search runs on: startup `.Tick`, `.QuerySubmit` (Enter), `.Target` (queries
  or restores the new monitor), `.ResMode` / color / sort / purity /
  categories changes, `.Refresh`. Client-side text filtering is live on
  `QueryEdited` while the field text differs from `App.query_submitted`;
  once Enter has sent `q`, `query_submitted` equals the field and
  `rebuild_lists` shows Wallhaven's results as returned (no local re-filter —
  search items arrive without tags, so a literal match would hide every
  match; same model as Aether's Wallhaven source). Editing the field again
  resumes the local filter until the next submit.
  Enter sends the text to Wallhaven as `q` (the API's full search syntax:
  tags, `@user`, `id:…`, `type:png`, `like:<id>`). `NSFW` purity needs a
  Wallhaven API key (`WALLHAVEN_API_KEY` or `api_key` in
  `~/.config/haven/config.json`); without one the API silently downgrades
  `purity=111` to SFW+Sketchy (identical total to `110`), so with NSFW
  selected and no key the app skips the request and shows
  `Wallhaven needs an API key for NSFW.` / `Set WALLHAVEN_API_KEY or api_key in
  ~/.config/haven/config.json, or pick Sketchy.` (Sketchy works keyless).
- Each target (`All displays`, monitor 1, monitor 2, …) remembers its loaded
  search results and `meta` for the current query signature (query text, color,
  categories, purity, sort, resolution mode, target). Switching target restores
  that memory when the signature matches (including pages appended with
  `Load more`, and reselecting the target's pending choice); otherwise it runs
  a fresh page-1 search for that monitor. `Load more` appends the next page
  deduped by id and updates the memory; a fresh query cancels a pending append;
  `Refresh` clears the memory.
- `Select`ing a card, applying/setting a wallpaper or choosing a pending pick
  never clears the results grid or resets the scroll offset; the exact scroll
  spot is preserved when selecting a wallpaper for a monitor.
- `Load more` results extend the masonry without exhausting GPU images:
  thumbnails are fetched, decoded and kept on the GPU only for cards in and
  around the current results scroll viewport (plus the selected wallpaper and
  assigned display wallpapers). Images that scroll outside that working set
  are released via `Window.release_image` and re-decoded when they return,
  staying below the UI host's 256-image limit (the working set is capped at
  180), so old pages never accumulate into grey placeholders.
- Rail navigation: `Nav.Wallpapers` closes Themes (`themes_open = false`) and
  rebuilds the visible list keeping selection by id when still visible, else
  first visible; `Nav.Themes` opens the Themes view. Neither re-runs the
  search.
- Selection defaults to the first card of the first successful search. A list
  rebuild keeps selection if the wallpaper is still visible, else selects the
  first visible card.
- Thumbnails download in background jobs started from `.Tick` (up to 4
  concurrent, finished jobs enqueue a decode) for visible cards and the
  selected wallpaper, and for assigned wallpapers of displays. Decode + upload
  happens on the UI thread (`sh.upload_image`, max 3 per between-turn pass);
  keep per-tick work bounded so the window stays fluid.
- Detail tags: fetched once per wallpaper when selected (`/w/<id>`), stored in
  the wallpaper's `tags` and library copies when present.
- Assignment state: `assignments` map display-key → {id, path}. After an apply,
  refresh the inspector VMs and assigned thumbnails. Single-display applies
  require Haven's per-display service (`omarchy-shell background assignments`);
  without it they fail with a readable error and leave the other display
  untouched (no global fallback). `Set for all displays` clears every
  per-display key and sets the global background through `omarchy theme bg
  set`. `ClearDisplay` clears the display's keys, saves, refreshes the service
  and reports `✓ Cleared <name>`. While any assignment exists the plugin keeps
  Omarchy's global background link on a still copy of the current theme
  background under `~/.local/state/haven/background/` (no sibling `loops/` or
  `intros/` videos) via `shell-plugin/background/shadow-policy.sh`: OWE then
  treats the background as a plain still instead of playing the animated theme
  background (which would suspend `haven.wallpaper` and cover the per-display
  wallpapers), including after reboot and `omarchy theme set`; the boot intro
  resolves no clip for the copy. The original link target is kept in
  `~/.local/state/haven/background-shadow` and restored when the last
  assignment is cleared, when `Return to default Omarchy` disables the plugin,
  and by `_tools/uninstall.sh`, so stock animated themes play again.
- `Apply theme` applies each display's pending choice first (so the
  per-display service shows both chosen wallpapers before the color palette),
  then saves a Haven theme folder under `~/.config/haven/themes/<id>/`
  (`theme.json` + `colors.toml`) and applies its palette as an overlay on the
  active Omarchy theme (no Omarchy theme entry, no background change), so
  those wallpapers stay in place. If only some displays have
  pending choices, only those are set; if an apply fails, the remaining steps
  still run and the status line reports the readable partial failure. Saving
  snapshots the current per-display assignments (`version` + `displays`
  ids/paths/keys from `backgrounds.json`) into `theme.json` under
  `wallpapers`; re-saving the same palette/mode (including a typed new name)
  refreshes that snapshot in the same theme folder. Applying a theme with
  pending display picks needs the per-display service: when it is off, the app
  re-enables it first (`haven.core.mode.enable_haven_wallpapers`: rescan,
  enable `haven.wallpaper`, switch stock off, reload plugins, wait for the
  assignments IPC) and only reports a failure if that enable fails.
- Applying a saved theme (`Msg.ApplySavedTheme`) restores its palette overlay
  and, when `theme.json` has a `wallpapers` snapshot, its per-display
  assignments: when the per-display service is off it is re-enabled first
  (same helper), then writes `~/.config/haven/backgrounds.json`, refreshes the
  background service (`omarchy-shell -q background refresh`), replaces the
  app's assignments, clears stale pending choices, clears thumbnail failures
  for restored ids, and re-keys the theme palette extraction so it follows the
  restored wallpapers. Legacy saved themes without `wallpapers` apply the
  palette only and leave assignments/choices untouched. Status is
  `✓ Theme applied — <name> · wallpapers restored` for a non-empty snapshot,
  `✓ Theme applied — <name> · wallpapers saved (<enable error>)` when the
  service could not be enabled, else `✓ Theme applied — <name>` (empty or
  legacy snapshot).
- In-app brand tile: `App.brand_palette()` returns the active saved theme's
  colors when `active_theme_id` matches one (`[]` otherwise) and
  `haven.ui.theme.brand_gradient(palette)` builds the tile gradient from ANSI
  slots 12 → 13 (`hex(palette[12])` → `hex(palette[13])`), falling back to
  `accent()` → `violet()` when the palette has fewer than 16 colors. Because
  palette applies and saved-theme restores set `active_theme_id`, the rail
  logo follows the theme Apply just switched to.

## 8. Copy deck

| Where | Copy |
|---|---|
| Window | `Haven` |
| Subtitle (Wallpapers view) | `<n> shown · <total> on Wallhaven` |
| Subtitle (Themes view) | `<n> saved theme(s)` |
| Search placeholder | `Search Wallhaven` |
| Display strip | `DISPLAYS`, `All displays` (no Resolution segmented control) |
| Filter chips | `Resolution`, `Sort`, `Purity`, `Categories` + values |
| Size control | `Palette preview`, `S`, `M`, `L` |
| Theme palette | `THEME PALETTE`, `Auto · dark`, `COLORS FROM`, `Mixed`, `Extracting colors…`, `THEME NAME`, `Theme name (optional)`, `Apply theme`, `Applying theme…` |
| Theme apply success | `✓ Theme applied — <theme name>` / `✓ Theme applied — <theme name> · wallpapers set on <display, …>` |
| Theme apply partial failure | `✕ Theme applied — <theme name>; wallpaper set failed: <display>: <error>` / `✕ Wallpapers set on <display, …>, but <theme error>` |
| Themes view | `Themes`, `<n> saved theme(s)`, `No saved themes yet.`, `Apply a theme from the inspector to save it here.`, `16 colors · Dark`, `16 colors · Dark · <n> wallpaper(s)`, `Apply`, `Active`, `Delete`, `Deleted theme — <name>` |
| Saved theme apply success | `✓ Theme applied — <name>` / `✓ Theme applied — <name> · wallpapers restored` / `✓ Theme applied — <name> · wallpapers saved (<enable error>)` |
| Themes view — Omarchy card | `OMARCHY`, `Haven per-display wallpapers are active`, `Return to Omarchy's stock background and theme colors. Haven stays installed with your saved themes.`, `Return to default Omarchy`, `Returning to default Omarchy…`, `Omarchy defaults are active`, `Haven's per-display wallpaper service is off. Enable it to use saved wallpapers and per-display Set.`, `Enable Haven per-display wallpapers`, `Enabling Haven wallpapers…`, `Returned to default Omarchy.`, `Haven per-display wallpapers enabled.`, `Haven wallpaper plugin isn't installed — run _tools/install-plugin.sh.`, `Haven's wallpaper service didn't start.` |
| Loading | `Searching Wallhaven…` |
| Load more | `Load more` |
| Empty results | `No wallpapers match these filters.` / `Try Any resolution or another target display.` |
| Search error | `Wallhaven didn't answer.` / `Check your connection and try again.` + `Retry` |
| Purity error | `Wallhaven needs an API key for NSFW.` / `Set WALLHAVEN_API_KEY or api_key in ~/.config/haven/config.json, or pick Sketchy.` |
| Purity hover hint | `NSFW requires an API key` |
| Purity key field | label `API KEY`, placeholder `wallhaven API key…`, note `Saved to ~/.config/haven/config.json` |
| Inspector empty | `Select a wallpaper to preview it here.` |
| Action button | `Set for <display>` / `Set for all displays` / `Setting <display>…` |
| Secondary | `Download only` / `Downloading…` / `Downloaded ✓` |
| Display row | `Set` / `Clear` |
| Command hint | `❯ haven set <id> --display <display|all>` |
| Service line | `✓ per-display service active` / `! per-display service not installed — single-display Set unavailable` |
| Per-display Set without service | `✕ Per-display service isn't installed — can't set <display> without changing the other display.` |
| Success apply | `✓ Set on <display> — <path>` / `✓ Set on all displays — <path>` |
| Success download | `✓ Downloaded <path>` |
| Clear display | `✓ Cleared <display>` |

## 9. Acceptance walkthrough

1. `_tools/build.sh` succeeds; `_tools/test.sh` passes; `_tools/check.sh` clean.
2. `_tools/look.sh shots/browse.png` shows: rail with Wallpapers and Themes,
   top bar with title/subtitle + search (no tabs), both attached displays in
   the display strip (HDMI-A-2 3840×2160 landscape, DP-4 1440×2560 portrait),
   filter bar, a populated masonry of format-true cards with images and
   palette strips, and the inspector for the selected card.
3. Pressing Search/Refresh with DP-4 target sends
   `atleast=1440x2560&ratios=9x16`; Exact sends `resolutions=1440x2560`; All +
   Exact sends `resolutions=3840x2160,1440x2560`; portrait results render as
   narrow portrait tiles of the same size as the landscape tiles (flipped), in
   5 columns at M instead of 3. Clicking a display target chip keeps the
   current results and scroll offset (no reload/re-query).
4. Search "mountains" + Enter updates counts; Load more appends page 2
   (deduped) and further Load more presses keep loading pages without card
   thumbnails turning grey; scrolling back/forth keeps thumbnails populated.
5. Local downloads stay out of Wallpapers (no `Local` card labels, no
   Favorites feature: no rail Favorites button, no tab strip, no heart
   buttons, no favorites.json). Typing filters the visible results live; Enter
   runs a fresh Wallhaven search. Themes is a separate rail item showing saved
   themes; pressing rail Wallpapers closes Themes and returns to the results
   view with selection intact; there is no Displays item.
6. Selecting a card fetches tags; inspector shows preview, palette, command,
   display rows; `Set for DP-4` requires the per-display service, applies only
   to DP-4 without changing the other display, and persists across restarts
   and reboots — including with an animated Omarchy theme background (its OWE
   intro/loop video cannot take over the screens while assignments exist;
   clearing every assignment puts the original link back so stock animations
   play again) (without the service it reports `Per-display service isn't
   installed — can't set DP-4 without changing the other display.` and never
   overwrites the other monitor); `Clear` on a display already showing this
   wallpaper removes its assignment. `Set for all displays` clears per-display
   assignments and sets the global background.
7. Network failure, zero results, no monitors and missing plugin all render
   sensible states without crashing.
8. Inspector shows `THEME PALETTE` with a 16-color swatch grid, `COLORS FROM`
   chips (`Mixed`, `HDMI-A-2`, `DP-4`), a `THEME NAME` input and `Apply theme`.
   Choosing a card for
   HDMI-A-2 and then a card for DP-4 remembers both pending choices (display
   chips show the pending id in accent, cards show a dot), reselects each
   display's choice when switching targets, and makes `Mixed` blend the two
   chosen wallpapers without applying either. Choices picked from pages
   loaded with `Load more` survive switching targets (switching back restores
   that target's loaded pages and selects the chosen card; selecting a card or
   applying keeps the current page and exact scroll position).
   Selecting a display extracts that display's chosen/current wallpaper
   palette. `Apply theme` applies both
   chosen wallpapers to their displays (so HDMI-A-2 and DP-4 end up with their
   chosen wallpapers) and saves/applies Haven's palette overlay as a new saved
   theme folder `~/.config/haven/themes/theme-NNN/` (`theme.json` +
   `colors.toml`; custom `THEME NAME` or auto `Theme N`) without changing the
   Omarchy theme selection, background, or theme list, reporting
   `✓ Theme applied — <theme name> · wallpapers set on HDMI-A-2, DP-4` (or
   `✓ Theme applied — <theme name>` when there were no pending choices);
   displays without a pending choice are unchanged. The new theme is
   immediately listed under the separate Themes rail tab and can be re-applied
   or deleted there (`Delete` removes its folder). The CLI `haven theme
   --display DP-4 --preview` prints the same 16 colors and `haven theme
   --display DP-4 [--name NAME]` saves/applies the palette (CLI has no pending
   picks). Selecting an Omarchy theme or running `omarchy theme refresh` clears
   the overlay back to that theme.
9. Themes tab shows the OMARCHY card. With the per-display service active it
   reads `Haven per-display wallpapers are active` and a `Return to default
   Omarchy` button; clicking it returns the desktop to Omarchy defaults —
   `haven.wallpaper` disabled, `omarchy.background` enabled, the Haven palette
   overlay cleared via `omarchy theme refresh` (stock `colors.toml`), background
   link and theme name unchanged, `shell.json` left with `plugins: []` (no
   clone/disabled lists) — with status `✓ Returned to default Omarchy.`; the
   card then shows `Omarchy defaults are active` with an `Enable Haven
   per-display wallpapers` button, saved themes stay listed and no theme row is
   `Active`. Clicking that button enables `haven.wallpaper` (stock switched
   off), applies the per-display wallpapers, and reports `✓ Haven per-display
   wallpapers enabled.`; the card returns to the active state.
10. `Apply theme` saves the current per-display wallpaper assignments with the
   palette in `theme.json` (`wallpapers`); the Themes row meta shows
   `16 colors · Dark · 2 wallpapers`. Re-applying that saved theme after
   changing assignments restores both the palette and the saved wallpapers:
   `backgrounds.json` equals the snapshot, the background service refreshes,
   status is `✓ Theme applied — <name> · wallpapers restored`, and the app's
   display/dot state follows the restored wallpapers. A legacy saved theme
   (`theme.json` without a `wallpapers` field) still applies its palette only
   and leaves current wallpapers untouched. With the per-display service off,
   both `Apply theme` with pending display picks and `Apply` on a saved theme
   with wallpapers re-enable the service first (status ends `· wallpapers
   restored`); only a failed enable reports `· wallpapers saved (<enable
   error>)` and leaves the assignments written for later.
11. The Haven logo follows the active theme: after a Haven palette apply,
   `~/.local/state/omarchy/current/icons/haven.svg` is the papercraft template
   drawn in that palette (`icon_main → icon_main_end` tile gradient,
   `icon_shadow` hard shadow, `icon_paper` H) and
   `~/.local/share/icons/hicolor/scalable/apps/haven.svg` is a symlink to it,
   so the dock/window icon matches the other themed icons; the `original` icon
   set shows the static blue-violet `haven.svg` from
   `~/.config/omarchy/icons/original/`, and `arcade` draws the pixel template.
   The in-app rail brand tile uses the same palette's ANSI 12 → 13 gradient
   (white H), falling back to accent → violet when no saved theme is active.
