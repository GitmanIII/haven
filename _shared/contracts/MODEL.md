# Haven build contracts — modules, owners, interfaces

Lead-owned integration contract. Every worker owns its files exclusively; do not
edit files owned by another workstream. If an interface must change, message the
lead (address in `_swarm/lead.md`: `hc send <address> "…"`) and keep compiling
against the current one meanwhile.

## Ownership map

| Path | Owner | Purpose |
|---|---|---|
| `AGENTS.md`, `CONTEXT.md`, `_shared/**`, `_tools/**`, `workstreams/**`, `main.blood`, `package.blood`, `package.lock`, `assets/**`, `README.md`, `README.extended.md` | Lead | routing, design, contracts, tools, entry wiring |
| `src/model.blood`, `src/ui/theme.blood`, `src/ui/msg.blood`, `src/ui/vm.blood` | Lead (frozen) | shared types, tokens, messages, view models |
| `src/core/*`, `tests/core_tests.blood`, `tests/fixtures/**`, `shell-plugin/**`, `_tools/install-plugin.sh` | 01_core (`core`) | monitors, Wallhaven, store, palette, apply, CLI, Quickshell plugin |
| `src/ui/state.blood`, `src/ui/widgets.blood`, `src/ui/shell.blood`, `src/ui/runtime.blood`, `tests/ui_shell_tests.blood` | 02_ui_shell (`ui-shell`) | app state, shell layout, update logic, Runner loop, image pump |
| `src/ui/cards.blood`, `src/ui/inspector.blood`, `tests/ui_cards_tests.blood` | 03_ui_cards (`ui-cards`) | format-true masonry cards + grid states, inspector with per-display Set/Clear rows |
| `workstreams/04_integration/**`, `README.md`, `README.extended.md`, final wiring & install | 04_integration (lead) | assemble, verify, package, docs |

Rules:
- All Blood commands go through `_tools/blood`, `_tools/check.sh`,
  `_tools/test.sh`, `_tools/build.sh`, `_tools/look.sh` (wgpu wrapper — see
  `_shared/research/BLOOD.md`). Never run bare `blood` for ui builds.
- Read `_shared/design/DESIGN.md` (the look + behavior), your workstream
  `CONTEXT.md`, and the relevant `_shared/research/*.md` before coding.
- Never spawn sub-agents. Report to the lead with `hc send <address from _swarm/lead.md> "<short report>"`
  when done, blocked, or if a contract is wrong. Keep the report under ~15 lines
  and name files/tests/screenshots.
- `src/ui/msg.blood`, `src/ui/vm.blood`, `src/model.blood`, `src/ui/theme.blood`
  are frozen. Missing helper? Put it in your own module.

## Shared model (`haven.model`, `src/model.blood`)

- Enums: `Orientation {Landscape, Portrait, Square}`, `Purity {Sfw, Sketchy,
  Nsfw}`, `SortKey {Latest, Relevance, Top, Views, Favorites, Random}`,
  `ResMode {AtLeast, Exact, Any}`, `PaletteSource {Mixed, Display(u64)}`
  (1-based monitor index; `Mixed` blends all displays), `StatusKind {None, Info,
  Good, Bad}`, `CoreError.Message { text }` (+ `err(text)` helper).
- `Monitor { name, description, make, model, serial, x, y, raw_w, raw_h,
  width, height, scale, transform, focused, portrait, key, ratio }`
  (`width`/`height` are effective pixels after rotation; `key` = serial-first
  `make:model:serial` else `name`; `ratio` = "16x9"/"9x16"). Helpers:
  `m.orientation()`, `m.res_label()`, `m.logical_w()`, `m.logical_h()`,
  `m.orientation_word()`.
- `Wallpaper { id, url, short_url, path, thumb_large, thumb_small,
  thumb_original, resolution, width, height, ratio, category, purity,
  file_size, file_type, created_at, views, favorites, colors, tags, source }`
  (`@derive(Eq, std.Json)`).
- `SearchQuery { text, color, cats, purity, sorting, page, seed, target,
  res_mode }` — `color` is a Wallhaven hex without `#` or `""`; `cats` bitmask
  (1 general, 2 anime, 4 people); `seed` empty unless random paging; `target` 0
  = all displays, i+1 = monitor i.
- `SearchMeta { page, last_page, per_page, total, seed }`,
  `SearchResult { items, meta }`.
- `Assignment { id, path }`, `AssignmentFile { version, displays: Map<str,
  Assignment> }`, `LibraryFile { version, items }`, `Config { api_key,
  wallpaper_dir }`.
- Helpers: `ratio_of(w,h)`, `ratio_supported(r)`, `color_swatches()` (12),
  `pixels_label`, `bytes_label`, `file_ext_label`, `category_label`,
  `*_label/next/code` for filters, `cats_code/label/next`.

## 01_core API (worker `core`, namespace prefix `haven.core.`)

All functions are synchronous. Network ones shell out to `curl` via
`std.sys.Process` (`_shared/research/BLOOD.md` has the verified snippet).
`fails { haven.model.CoreError }` for fallible ones (`catch { haven.model.CoreError.Message { text } => … }`
or `e => e.text`? — catch variant or `ee => ee.text`; check language guide).

### `src/core/monitors.blood` — `haven.core.monitors`
- `pub fn parse(json: str) -> Vec<haven.model.Monitor>` — pure; `hyprctl
  monitors all -j` array → enabled, non-mirrored monitors; transforms
  1/3/5/7 swap raw w/h; portrait = effective h > w; key/ratio as above.
- `pub fn load() -> Vec<haven.model.Monitor>` — runs `hyprctl monitors all -j`;
  empty Vec on any failure (no crash without Hyprland).

### `src/core/wallhaven.blood` — `haven.core.wallhaven`
- `pub fn build_query(q: haven.model.SearchQuery, monitors: [haven.model.Monitor]) -> str`
  — pure URL query string (no leading `?`, no `apikey`): always includes
  `categories`, `purity`, `sorting`; `sorting=relevance` with empty trimmed
  `q` becomes `date_added`; adds `order=desc`, `topRange=1M` only for toplist;
  `q` when non-empty; `colors` when non-empty; constraint per DESIGN §6
  (`atleast`/`resolutions`/`ratios`); `page`; `seed` when sort is random and
  seed non-empty. URL-encode `q` (spaces `+` or `%20`, `&`/`#`/`%` escaped).
- `pub fn constraint_label(q: haven.model.SearchQuery, monitors: [haven.model.Monitor]) -> str`
  — pure: `"DP-4 ≥ 2560×1440"`, `"DP-4 = 1440×2560"`, `"All displays ≥ 1440×2160"`,
  `"All displays = 2 sizes"` (n distinct resolutions when >1, else `= 1440×2560`),
  `"Any"`; empty monitors → `"Any"`.
- `pub fn parse_search(body: str) -> haven.model.SearchResult fails { haven.model.CoreError }`
  — pure JSON parse of a Wallhaven search body (all data/meta fields; missing
  optional fields default; error JSON `{"error": …}` → CoreError with readable
  message; malformed JSON → CoreError).
- `pub fn search(q: haven.model.SearchQuery, monitors: [haven.model.Monitor], api_key: str) -> haven.model.SearchResult fails { haven.model.CoreError }`
  — GET `https://wallhaven.cc/api/v1/search?<build_query>` + `&apikey=` when
  non-empty; on HTTP/network failure → CoreError "Wallhaven didn't answer. …".
- `pub fn parse_wallpaper(body: str) -> haven.model.Wallpaper fails { haven.model.CoreError}`
  — parse a `/w/<id>` detail body (same fields plus `tags` names).
- `pub fn detail(id: str, api_key: str) -> haven.model.Wallpaper fails { haven.model.CoreError }`
  — GET `/api/v1/w/<id>`.

### `src/core/net.blood` — `haven.core.net`
- `pub fn get(url: str, timeout_s: u64) -> str fails { haven.model.CoreError }`
- `pub fn download(url: str, dest: str, timeout_s: u64) -> bool` — creates
  parent dirs, `curl -fsSL --max-time N -o dest url`, true if file exists and
  curl exited 0.
- `pub fn download_many(urls: [str], dests: [str], timeout_s: u64) -> u64` —
  count of successes (loop or curl `--parallel`).

### `src/core/paths.blood` — `haven.core.paths`
- `home()`, `config_dir()`, `state_dir()`, `cache_dir()`, `thumbs_dir()`,
  `wallpaper_dir(cfg: haven.model.Config) -> str`, `backgrounds_file()`,
  `favorites_file()`, `library_file()`, `config_file()` (respect
  `XDG_CONFIG_HOME`/`XDG_STATE_HOME`/`XDG_CACHE_HOME`, `HOME`, and `HAVEN_DIR`
  for wallpaper_dir; all `needs { std.sys.Env }`; pure `*_in(base, …)` variants
  welcome for tests).

### `src/core/store.blood` — `haven.core.store`
- `pub fn load_config() -> haven.model.Config` (env `WALLHAVEN_API_KEY` is
  resolved separately by `api_key(cfg)`; missing/invalid JSON → defaults).
- `pub fn api_key(cfg: haven.model.Config) -> str` — `WALLHAVEN_API_KEY` env if
  non-empty, else `cfg.api_key`.
- `pub fn load_favorites() -> Vec<haven.model.Wallpaper>` /
  `pub fn save_favorites(items: [haven.model.Wallpaper]) -> bool`
- `pub fn load_library() -> Vec<haven.model.Wallpaper>` /
  `pub fn save_library(items: [haven.model.Wallpaper]) -> bool`
- `pub fn load_assignments() -> haven.model.AssignmentFile` /
  `pub fn save_assignments(a: haven.model.AssignmentFile) -> bool`
- `pub fn assigned_for(a: haven.model.AssignmentFile, m: haven.model.Monitor) -> Option<haven.model.Assignment>`
  — serial key first, then connector name.
- `pub fn set_assignment(a: haven.model.AssignmentFile, m: haven.model.Monitor, key_id: str, path: str) -> haven.model.AssignmentFile`
  — pure-ish (returns updated file; does not write): sets both `m.key` and
  `m.name` to `{id, path}`.
- `pub fn clear_assignment(a: haven.model.AssignmentFile, m: haven.model.Monitor) -> haven.model.AssignmentFile`
  — removes both keys.
- `pub fn clear_all_assignments(a: haven.model.AssignmentFile) -> haven.model.AssignmentFile`.
- Files: `~/.local/state/haven/favorites.json` and `library.json` as
  `LibraryFile`; `~/.config/haven/backgrounds.json` as `AssignmentFile`
  (`{ "version": 1, "displays": { "<key>": { "id": "...", "path": "/abs" } } }`
  — no `type` field; the plugin reads `id`/`path`).

### `src/core/palette.blood` — `haven.core.palette`
- `pub fn swatches(w: haven.model.Wallpaper) -> Vec<str>` — always 8 strings
  `#rrggbb`: start from `w.colors` (normalize with leading `#`, lowercase),
  then pad with derived tones (mix toward white/black, distinct) to 8; empty
  colors → neutral 8-step placeholder ramp.

### `src/core/apply.blood` — `haven.core.apply`
- `pub fn download_path(w: haven.model.Wallpaper, dir: str) -> str` — pure:
  `<dir>/<id>.<ext>` (`jpg`/`png`/`webp` from `file_type`/`path`, default `jpg`).
- `pub fn uses_wide_thumb(w: haven.model.Wallpaper) -> bool` — true only for
  exact 16:9 landscape wallpapers (`width * 9 == height * 16`, dims > 0), the
  only ones Wallhaven's `thumbs.large` (432×243) shows uncropped.
- `pub fn thumb_url(w: haven.model.Wallpaper) -> str` — `thumb_large` for
  `uses_wide_thumb`, else `thumb_original` (format-preserving, whole image,
  max side 300), falling back to the other; empty when neither exists.
- `pub fn thumb_path(id: str) -> str` — `~/.cache/haven/thumbs/<id>.aspect.jpg`
  (format-true cache generation; old `.jpg` crops are never reused).
- `pub fn fetch_thumb(w: haven.model.Wallpaper) -> bool` — download
  `thumb_url(w)` to thumb_path if missing; true if present afterwards.
- `pub fn fetch_image(w: haven.model.Wallpaper, cfg: haven.model.Config) -> str fails { haven.model.CoreError }`
  — download full image to download_path unless already present; returns abs path.
- `pub fn service_available() -> bool` — `omarchy-shell background assignments`
  (WITHOUT `-q`!) exits 0 (per-display plugin active). Verified: quiet `-q`
  returns success even when the method is missing; stock returns exit 1 with
  "Function not found." So call it without `-q` and check status/exit code.
- `@derive(Eq) pub struct ApplyOutcome { pub path: str, pub display_label: str,
  pub per_screen: bool, pub used_fallback: bool, pub assignments:
  haven.model.AssignmentFile }`
- `pub fn single_display_unavailable(display_label: str) -> str` — readable
  single-display error:
  `Per-display service isn't installed — can't set <display> without changing
  the other display.`
- `DisplayApplyPlan { error, per_screen }` +
  `pub fn display_apply_plan(service_ok: bool, display_label: str) -> DisplayApplyPlan`
  — pure decision (`service_ok` → empty error + `per_screen=true`; else the
  readable error + `per_screen=false`).
- `pub fn apply_display(m: haven.model.Monitor, w: haven.model.Wallpaper, cfg: haven.model.Config) -> ApplyOutcome fails { haven.model.CoreError }`
  — **requires** `service_available()`: when unavailable fail with
  `single_display_unavailable(m.name)` before fetching/saving/writing anything
  (never call global `omarchy theme bg set`, which would overwrite the other
  display); otherwise fetch image, load assignments, set both keys, save
  backgrounds.json, `omarchy-shell -q background refresh` (per_screen=true,
  used_fallback=false); display_label = `m.name`; returns outcome. Other
  displays' assignment entries are untouched.
- `pub fn apply_all(w: haven.model.Wallpaper, cfg: haven.model.Config) -> ApplyOutcome fails { haven.model.CoreError }`
  — fetch image; clear all assignments + save; `omarchy theme bg set <path>`
  (fallback `omarchy-shell -q background set <path>`); then
  `omarchy-shell -q background refresh` so a file watcher lag doesn't keep old
  assignments; display_label = "all displays"; per_screen =
  service_available(); used_fallback=false.
- `pub fn clear_display(m: haven.model.Monitor) -> haven.model.AssignmentFile fails { haven.model.CoreError }`
  — clear keys for m, save, `omarchy-shell -q background refresh`; returns file.
- `pub fn download_only(w: haven.model.Wallpaper, cfg: haven.model.Config) -> str fails { haven.model.CoreError }`
  — fetch image, return path.
- `pub fn open_url(url: str) -> bool` — `xdg-open <url>` best effort (short timeout, don't block app: `sh -c "xdg-open '<url>' >/dev/null 2>&1 &"` via run_status).

### `src/core/extract.blood` — `haven.core.extract` (Aether palette extraction)

Reference: `_shared/research/COLOR.md` and `/tmp/opencode/aether-fork/internal/{extraction,color}`.
Normal mode only (auto mono/chromatic), dark when `light=false`, light when
`true`. Never call `/usr/sbin/aether`; reimplement in Blood. All math helpers
below are pure and exported for tests/theme.

- Color helpers: `hex_to_rgb(hex) -> (f64, f64, f64)` (0..255; invalid → 0),
  `rgb_to_hex(r, g, b) -> str` (`#rrggbb` lowercase, rounded/clamped),
  `rgb_to_oklab(r, g, b) -> (f64, f64, f64)`, `oklab_to_rgb(l, a, b) -> (f64,
  f64, f64)` (clamped sRGB 0..255), `hex_to_oklab(hex)`, `oklab_to_hex(l, a, b)`,
  `contrast_ratio(hex1, hex2) -> f64`, `darken_rgb(hex, percent) -> str`,
  `lighten_rgb(hex, percent) -> str` (Aether semantics: multiply channels by
  percent/100 rounded; lighten blends toward white by percent/100 rounded).
- `pub fn palette_from_pixels(rgb: [u8], light: bool) -> Vec<str> fails { haven.model.CoreError }`
  — pure; flat RGB bytes (len multiple of 3, ≥ 100 pixels); OKLab median-cut
  (48 colors), graded chroma boost, monochrome-weighted classifier,
  chromatic/monochrome palette generation + normalize/finalize (Aether normal
  mode); returns 16 lowercase `#rrggbb` in ANSI order 0..15 (0 bg, 7 fg,
  8 comment, 9–15 brights). Readable CoreError on too few pixels/no colors.
- `pub fn blend_rgb_samples(samples: Vec<Vec<u8>>) -> Vec<u8>` — pure; equal
  weight blend: truncate each image's flat RGB stream to the shortest pixel
  count (min len/3) and concatenate in order. Empty/no usable → `[]`.
- `pub fn sample_image(path: str) -> Vec<u8> needs { std.sys.Process } fails { haven.model.CoreError }`
  — sample one image with `magick` (fit ≤ 400×400 CatmullRom-ish, raw RGBA or
  RGB via `std.sys.run_bytes`, skip alpha < 128, ≤ ~50k samples) → flat RGB
  bytes. Readable CoreError on failure/unreadable/too few pixels.
- `pub fn extract_palette(paths: [str], light: bool) -> Vec<str> needs { std.sys.Fs, std.sys.Env, std.sys.Process } fails { haven.model.CoreError }`
  — sample each non-empty readable image (skip failed/unreadable paths), blend
  equally with `blend_rgb_samples`, run `palette_from_pixels`. If no image
  could be sampled fail `CoreError` with a readable sentence (e.g. `"No
  readable wallpaper to extract colors from."`).

### `src/core/theme.blood` — `haven.core.theme` (palette sources + Omarchy theme)

Reference: `_shared/research/COLOR.md`; do not touch live theme from tests.

- `pub fn themes_dir_in(home: str) -> str` — `<home>/.config/haven/themes`.
- `pub fn theme_folder_in(home: str, id: str) -> str`,
  `theme_colors_path(home: str, id: str) -> str` (`colors.toml`),
  `theme_meta_path(home: str, id: str) -> str` (`theme.json`) — pure path
  helpers.
- `pub fn helper_path_in(home: str, env_override: str) -> str` — pure;
  `env_override` when non-empty (used by dev runners/install), else
  `<home>/.local/lib/haven/haven-theme-apply`.
- `pub fn paths_key(paths: [str]) -> str` — pure; join with `"|"` for palette
  cache keys (empty paths → `""`).
- `pub fn display_wallpaper_path_in(home: str, m: Monitor, a: AssignmentFile) -> str`
  — pure; assigned path when `store.assigned_for(a, m)` has a non-empty path,
  else `<home>/.local/state/omarchy/current/background`.
- `pub fn source_paths(monitors: [Monitor], a: AssignmentFile, source: PaletteSource) -> Vec<str> needs { std.sys.Env }`
  — `Mixed`: one path per monitor in order (each display's actual wallpaper,
  global-background fallback); `Display(i)`: that monitor's path if valid
  (1-based) else `[]`. No existence/dedup filtering (extract skips bad paths).
- `pub fn colors_toml(palette: [str], light: bool) -> str` — pure; Omarchy v4
  `colors.toml` text from 16 ANSI colors using Aether
  `templates/colors.v4.toml` + `BuildVariables` derivations (see COLOR.md).
  Empty string if palette has < 16 entries.
- `pub fn load_saved_themes_in(home: str) -> Vec<haven.model.SavedTheme> needs { std.sys.Fs }`
  / `pub fn load_saved_themes() -> Vec<haven.model.SavedTheme>` — scan
  `~/.config/haven/themes/*/theme.json`, skip unreadable/invalid entries.
- `pub fn save_theme(palette: [str], light: bool, name: str) -> haven.model.SavedTheme needs { std.sys.Fs, std.sys.Env } fails { haven.model.CoreError }`
  — validate and normalize 16 hex colors; trim `name`; reuse existing saved
  theme when palette + mode match (a non-empty new name renames that theme and
  rewrites `theme.json`); otherwise allocate `theme-NNN`, name from the trimmed
  input or `Theme N`, make its folder, write `theme.json`
  (`SavedTheme { id, name, light, colors }`) and `colors.toml` atomically.
  Never creates `~/.config/omarchy/themes/*` or touches stock themes; does not
  call omarchy.
- `pub fn delete_saved_theme(id: str) -> str needs { std.sys.Fs, std.sys.Env } fails { haven.model.CoreError }`
  — validate id (non-empty, no `/`, no leading `.`); missing folder fails
  `"Saved theme not found."`; read metadata best-effort for the name; remove
  the folder (`remove_tree`), failing `"Couldn't delete the saved theme."` on
  IoError; returns the deleted theme's name (or id if metadata unreadable).
- `pub fn active_saved_theme_id(themes: [SavedTheme]) -> str needs { std.sys.Fs, std.sys.Env }`
  — id of the saved theme whose generated `colors.toml` matches the runtime
  `~/.local/state/omarchy/current/theme/colors.toml`, else `""`.
- `pub fn apply_theme(palette: [str], light: bool, name: str) -> haven.model.SavedTheme needs { std.sys.Fs, std.sys.Env, std.sys.Process } fails { haven.model.CoreError }`
  — `save_theme(palette, light, name)`, then run
  `helper_path_in(home, HAVEN_THEME_HELPER)` with the saved theme's
  `colors.toml` (timeout ~60 s); returns the saved theme.
- `pub fn apply_saved_theme(id: str) -> str needs { std.sys.Fs, std.sys.Env, std.sys.Process } fails { haven.model.CoreError }`
  — validate/read `<id>/theme.json`, ensure `<id>/colors.toml` exists
  (regenerate from stored colors if missing), run the helper, return theme
  name. The helper stages the active Omarchy theme from its own source,
  overlays Haven's colors, renders Omarchy's templates, swaps only
  `~/.local/state/omarchy/current/theme`, and retints apps; it never changes
  `theme.name`, the background link, or the Omarchy theme list. Missing
  helper/Io/nonzero failure → readable CoreError
  (`"Haven palette helper isn't installed — run _tools/install.sh."` /
  `"Couldn't apply the Haven palette."`).

### `src/core/cli.blood` — `haven.core.cli`
- `pub fn main() -> u8` — own entry so `_tools/blood run haven.core.cli.main --
  monitors` works while `haven.main` is still a stub. Provides `std.sys.Host`
  internally. Reads `std.os.args()`.
  - no args / `--help`: usage.
  - `monitors` (alias `displays`): one line per monitor:
    `<name>  <W>×<H>  <orientation>  <assigned id or ->`.
  - `search [query] [--display NAME|all] [--exact|--any] [--page N] [--limit N]`:
    prints `<id>  <W>×<H>  <category>  <purity>  <url>` lines (limit default 8);
    `--display NAME` sets target to that monitor (match name or serial key,
    case-insensitive), `all` = 0.
  - `set <id> [--display NAME|all]`: detail(id) → apply_display(m) /
    apply_all; prints `Set on <label> — <path>` (and a note line when
    used_fallback); exit 1 with message on error.
  - `tags <id>`: print tag names.
  - `theme [--display NAME|all] [--light] [--preview] [--name NAME]`: resolve source
    (`all`/default = `PaletteSource.Mixed`, else monitor index/name/serial),
    `source_paths` → `extract_palette(paths, light)`; `--preview` prints 16
    lines `<index>: <#rrggbb>` and exits 0 without touching theme files;
    otherwise calls `apply_theme(palette, light, name)` (saving a Haven theme
    folder) and prints `Theme applied — <theme.name>`.
    Update `usage_text()` with the command.
- Final `haven.main` will call `cli.main()` when `std.os.args().len() > 0`
  (lead wires it).

### Quickshell plugin (`shell-plugin/background/`, owned by `core`)
- `manifest.json`: schemaVersion 1, id `haven.wallpaper`, name "Haven
  wallpapers", kinds ["service"], no `keepLoaded`, entryPoints.service
  `Background.qml`, `omarchy.clonedFrom: "omarchy.background"`.
- `Background.qml`: clone the **current stock**
  `/usr/share/omarchy/shell/plugins/background/Background.qml` and add
  per-display assignments read from `~/.config/haven/backgrounds.json` (match
  serial key `manufacturer:model:serialNumber` first, then connector `name`;
  each screen's panel shows its assigned image if the entry has a non-empty
  `path` and the file exists, else the global background; global changes,
  transitions and stock IPC (`set`, `setInstant`, `refresh`, `prepare`,
  `transition`, `themeTransition`, `setSuspended`) still work; assignments
  should be re-read on `refresh` and when the file changes). Add IPC methods
  `assignments()` (returns JSON string), `setForScreen(key, path)`,
  `clearForScreen(key)` if cheap. Missing/unreadable assignments file behaves
  like stock.
- `_tools/install-plugin.sh`: validate (`omarchy plugin validate
  shell-plugin/background`, `qmllint -I /usr/share/omarchy/shell …`), copy to
  `~/.config/omarchy/plugins/haven.wallpaper`; only with `--enable` run
  `omarchy-shell shell rescanPlugins` + `omarchy plugin enable
  haven.wallpaper`. **Do not run `--enable` during development** — the lead
  decides when to switch the live desktop service.
- `shadow-policy.sh` (plugins passes it the link, `~/.local/state/haven/background`,
  `~/.local/state/haven/background-shadow` and `1|0` for assignments present):
  while any per-display assignment exists the global background link must
  point at a still copy of the theme background without sibling `intros/` or
  `loops/` videos, otherwise Omarchy's OWE plays the animated theme background
  and suspends this service over every screen (`setSuspended(true)`).
  `Background.qml` runs it on startup, assignment changes, transitions,
  `setSuspended(true)` and `background` link changes (debounced
  `inotifywait -m` on the `current` dir); it restores the original link when
  assignments are empty. `mode.return_to_default` and `_tools/uninstall.sh`
  call it with `0` before handing the desktop back to `omarchy.background`.
- Check: plugin validates + qmllint clean + unit test evidence for the
  assignment-matching logic (JS snippet mirrors or documented) and
  `bash shell-plugin/shadow_policy_test.sh` (shadow policy cases).

## 03_ui_cards API (worker `ui-cards`, namespace prefix `haven.ui.`)

Files: `src/ui/cards.blood` (`haven.ui.cards`), `src/ui/inspector.blood`
(`haven.ui.inspector`). (The Displays view and `display_map.blood` were removed
in the 2026-12-27 follow-up; the display strip and the inspector's per-display
rows carry all monitor targeting.) Import lead tokens as `theme.*`, messages as
`msg.Msg`, view models as `vm.*` (relative names resolve inside `haven.ui.*`),
model as `haven.model.*`.

```blood
// cards.blood
pub fn card_image_size(card: vm.CardVm, img_long: f32) -> (f32, f32)
pub fn card_width(card: vm.CardVm, img_long: f32) -> f32
pub fn grid(mut v: ui.View<msg.Msg>, key: str, cards: [vm.CardVm], cols: u64, col_w: f32, img_long: f32)
pub fn skeleton(mut v: ui.View<msg.Msg>, key: str, cols: u64, col_w: f32, img_long: f32, portrait_cols: bool, count: u64)
pub fn empty_state(mut v: ui.View<msg.Msg>, key: str, glyph: str, title: str, hint: str, action_label: str, action: Option<msg.Msg>)

// inspector.blood
pub fn draw(mut v: ui.View<msg.Msg>, key: str, m: vm.InspectorVm)
pub fn empty(mut v: ui.View<msg.Msg>, key: str)
```
- **One tile scale, flipped:** `card_image_size(card, img_long)` returns the
  image box for the shared long side `L = img_long`: landscape `(L, L·h/w)`,
  portrait `(L·w/h, L)`, short/long clamped 0.54–1.0, unknown dims →
  `(L, 0.5625L)`. So 16:9 landscape (L×0.5625L) and 9:16 portrait
  (0.5625L×L) are the same tile rotated 90° and stay at the thumbnail's pixel
  scale. `card_width = image_w + 16` (card box, capped at `col_w`).
- `cards.grid` renders a masonry of `cols` top-aligned columns (`col_w` each,
  14px gaps, cross-axis centred), dealing cards round-robin (`col = i % cols`,
  slot = `i / cols`); no scroll container. Landscape cards fill their column;
  narrow portrait cards are centred in it. Click on a card →
  `Msg.Select(card.index)`; heart → `Msg.Favorite(card.index)` (not also select;
  headless test).
- `cards.skeleton` lays placeholders out in the same column geometry: image
  height = `img_long` for portrait columns, `img_long * 0.5625` otherwise.
- `cards.empty_state`: centered muted glyph (use simple unicode glyphs that
  render in the default font, e.g. "◌", "♡", "▦" — verify in screenshot),
  title 15 semibold, hint 12 muted, optional accent/raised button when
  `action_label != ""` / `action is .Some`.
- `inspector.draw`: per DESIGN §5.3; all interactions emit the messages listed
  there; busy flags make primary/secondary buttons non-interactive and show
  busy labels; `displays` rows rendered only when non-empty; a row whose
  `shows_this` is true gets a success dot by the name and (when not
  `busy_apply`) a `Clear` button emitting `Msg.ClearDisplay(d.index)`; status
  line only when `status_kind != .None`. The whole inspector is a `v.col` sized
  to fill height; the shell wraps it in a scroll container — C keeps content
  hugging height (no `.Fill` on the root except width).
- Tests: `tests/ui_cards_tests.blood` (namespace `haven.tests.cards`) with
  headless `ui.Scene.open` + `ui.FakeShell` + `ui.OutlineText`:
  - masonry: mixed grid (3 columns, col_w 324, img_long 308): landscape image
    box 308×173.25, portrait image box 173.25×308 (identical tile flipped,
    centred, card box 189.25 wide); tops align; 4th card stacks under column 0
    with 14px gap; portrait-only grid uses narrow 188.4px columns with image
    172.4×306.5; skeleton respects portrait/landscape image heights.
  - card click sends `Msg.Select(i)`; heart click sends `Msg.Favorite(i)` and
    not `Msg.Select` (landscape and portrait cards).
  - inspector primary button sends `Msg.Apply(index)`; display row Set sends
    `Msg.ApplyTo(index, d.index)`; Clear (only when `shows_this`) sends
    `Msg.ClearDisplay(d.index)`; busy state hides/disables clicks.
  - Rendering works with empty images (`ui.ImageId.none()`) and empty
    palettes.
- Check: `_tools/test.sh -k "haven.tests.cards"` + `_tools/check.sh` +
  screenshot evidence (ask lead/self via a small scratch harness or once the
  shell compiles: `_tools/look.sh shots/ui-cards.png 3`).

### Follow-up: inspector theme palette block — 03_ui_cards

- `src/ui/vm.blood` `InspectorVm` gains (with defaults, existing fixtures
  compile unchanged unless testing the block): `theme_palette: Vec<str>`,
  `theme_source: haven.model.PaletteSource`, `theme_loading: bool`,
  `theme_busy: bool`, `theme_error: str`.
- `src/ui/inspector.blood` draws the block per DESIGN §5.3 after the existing
  `palette` block and before `command`, only when `m.displays.len() > 0`.
  Root key `"theme"`:
  - header row: caps label `THEME PALETTE`, right `Auto · dark`.
  - if `m.theme_palette.len() >= 16`: 8 columns × 2 rows swatches under
    `theme.child("swatches")` (`swatches.index(r).index(c)`), row 0 = colors
    0–7, row 1 = 8–15; swatch height 20, radius 4, gap 4.
  - else if `m.theme_error != ""`: readable error text (native TextBox wrap,
    danger 11.5) keyed `"error"`; else muted `Extracting colors…` keyed
    `"loading"`.
  - caps label `COLORS FROM`, row `theme.child("sources")`: chip index 0 =
    `Mixed` → `Msg.ThemeSource(haven.model.PaletteSource.Mixed)`, chip index
    `d.index` (1-based) = `d.name` → `Msg.ThemeSource(PaletteSource.Display(d.index))`.
    Active when `m.theme_source` equals that source (`selected` + accent
    border); idle `raised` + border; 7px radius, 9×5 padding.
  - caps label `THEME NAME` + single-line field (`name_row` / `name`, h 30,
    input bg/border/radius 7, placeholder `Theme name (optional)`, value
    `m.theme_name`); edits update hot box `m.theme_name_box` and emit
    `Msg.ThemeNameEdited`.
  - button `theme.child("apply")` full width h 34 radius 8 accent bg /
    accent-ink 12.5 semibold: `Apply theme` → `Msg.ApplyTheme`. Disabled when
    `theme_palette.len() < 16 || theme_loading || theme_busy` (no click route,
    visual dim; busy label `Applying theme…`). Still occupies its box.
- `tests/ui_cards_tests.blood`: extend `Rec`/`rec_on` for `ThemeSource` and
  `ApplyTheme` and add headless tests: click Mixed/display chips emit
  `Msg.ThemeSource` with the right `PaletteSource`; Apply emits `Msg.ApplyTheme`;
  loading state shows `loading` and blocks apply; error shows `error` and
  blocks apply; busy shows `Applying theme…` and blocks apply; no displays
  hides `theme`; swatch grid present with 16-color palette (8×2 rects).
- Check: `_tools/check.sh && _tools/test.sh -k "haven.tests.cards"`; lead
  re-runs and integrates screenshots.

## 02_ui_shell (worker `ui-shell`, namespace prefix `haven.ui.`)

Files: `src/ui/state.blood` (`haven.ui.state`), `src/ui/widgets.blood`
(`haven.ui.widgets`), `src/ui/shell.blood` (`haven.ui.shell`),
`src/ui/runtime.blood` (`haven.ui.runtime`, entry `pub fn main() -> u8`),
`tests/ui_shell_tests.blood`.

- `runtime.blood`: `ui.app.Runner` loop (see BLOOD.md pattern). Shell callback
  declares window via `sh.window_with(ui.app.MAIN, "Haven",
  ui.app.WindowSpec { kind: .Standard { initial_size: ui.app.Size.new(1440.0,
  900.0), min: .Some(ui.app.Size.new(1100.0, 700.0)) } })`. `draw` =
  `shell.draw`. `update` = state transition fn + scheduling via
  `cmds.after`/`cmds.send`/`cmds.quit`. Between `r.next` turns: decode queued
  thumbnails from disk with `image.decode` and upload via
  `r.with_window(ui.app.MAIN, { mut sh => … sh.upload_image(rgba.view_of(), w,
  h) })`, store `ImageId` in state, `r.invalidate(ui.app.MAIN)`.
- `update` implements every `Msg` per DESIGN §5–§7:
  - startup (first `.Tick` from `cmds.after`): load config/favorites/library/
    assignments/monitors, service_available, initial search, select first
    result, schedule detail + thumbnails.
  - `.RunSearch` / `.RunSearchMore`: call `core.wallhaven.search`; handle
    errors with the copy deck; update `results`, `meta`, `all_items`, visible
    list, selection, thumb queue.
  - `.RunDetail`: `core.wallhaven.detail(id)` → store tags in the all_items
    entry and in favorites/library copies if present; mark fetched so failures
    don't loop.
  - `.RunApply` / `.RunDownload` / `.RunClearDisplay`: call `core.apply.*`,
    update assignments/library/local ids, status text/kind, refresh assigned
    thumbs.
  - `.Favorite`: toggle in `fav_ids`/favorites, save via `core.store`.
  - `.Nav` (via `App.nav`): `Nav.Wallpapers` → close Themes view +
    `set_tab(All)` always (so Favorites/Themes → rail Wallpapers returns
    straight to the All overview); `Nav.Favorites` → close Themes view +
    `set_tab(Favorites)`; `Nav.Themes` → open the separate Themes view
    (`themes_open = true`, preserving wallpaper tab/results/selection). No
    Displays view or `BrowseDisplay`.
  - `.Tab`, `.CardSize`, `.Target`, `.ResMode`, `.Color`, `.Cycle*`,
    `.QueryEdited`, `.QuerySubmit`, `.SearchMore`, `.Refresh`, `.Select`,
    `.Apply`, `.ApplyTo`, `.Download`, `.OpenPage`, `.ClearDisplay`,
    `.ThemeNameEdited`, `.DeleteSavedTheme`.
  - **Target/scroll rule:** `.Target(t)` updates the display target and, on
    active-filter tabs (Wallhaven/All), calls `restore_target_search()` for a
    matching cached page or `begin_query()` + schedules `.RunSearch` so
    wallpapers automatically change to the new monitor's constraint; non-active
    tabs reselect that display's pending choice. Selecting a card or applying a
    wallpaper never clears the results grid or resets the scroll offset (the
    page/scroll stays exactly where the user left it).
  - Grid geometry lives in `state.blood`: `cards_all_portrait(cards)`,
    `grid_layout_hint(avail, size, portrait)` (landscape: S/M/L min card
    210/286/390 → 4/3/2 columns; portrait: `min_col = min_long*0.5625+16` →
    6/5/4 narrow columns, same long side ± rounding), and
    `grid_layout(avail, size, cards)` returning `GridGeometry { cols, col_w,
    img_long, portrait }` (widens the factor for portrait sets fatter than
    9:16 so no card overflows; mixed sets use landscape columns). `results_view`
    passes `geom` to `cards.grid`/`cards.skeleton`; skeleton portrait hint =
    target monitor is portrait and res_mode is not Any.
  - `.Tick`: bounded background work: download missing thumb files (max 4 per
    tick via `core.apply.fetch_thumb`), ensure selected detail is requested,
    re-arm `cmds.after(std.time.millis(40), .Tick)` while work remains (guard
    with `tick_armed` so only one tick chain exists). The decode/upload pump in
    `runtime.blood` handles GPU upload between turns (max 3 decodes per turn).
- Workspace notes:
  - `v.on_click` on containers + nested button (heart) must not double-fire —
    verify in a headless test; if nested clicks bubble, place heart as an
    overlay sibling with `blocks_input` handled properly or use `v.stack`.
  - Text field: `v.field("search", "", s.query, ui.FieldSpec { w: .Fixed { pt:
    250.0 }, h: .Fixed { pt: 34.0 }, font: .Some(theme.small_font()), style:
    v.style(ui.Style { … }) }, |move text| { … })` — field state is internal
    (simple field), `send` is called with the new value; return a Msg that
    carries no text (store to state? send runs before update; cannot mutate
    state in draw!). Solution: use `v.text_field` with a `ui.TextField` held
    in state, or `send` can only return a Msg — since Msg payloads are Copy
    scalars, keep the query in a state-owned `ui.TextField` (`v.text_field(key,
    "", f: ui.TextField, spec, send: |move ui.FieldChange| -> Msg)`) and apply
    the change in `update` via `state.search_field.apply_change(change)`? Check
    `ui.TextField` API (`blood show --docs ui.TextField`, `FieldChange`) or use
    `v.field` with a static shared holder. Probe first; simplest working path
    wins, as long as typing in the search box updates state and Enter (via
    `.QuerySubmit` or key binding) runs the search.
  - Dev env hooks (read once at startup): `HAVEN_TAB=favorites|all|wallhaven`
    starts on that tab; `HAVEN_TARGET=<1-based display index>` starts targeting
    that monitor (0 = all displays); `HAVEN_RES=atleast|exact|any` starts in
    that resolution mode. No `HAVEN_VIEW` hook anymore.
- Tests `tests/ui_shell_tests.blood` (`haven.tests.shell`): state logic tests
  (visible lists per tab, counts, target cycling/query scheduling, favorite
  toggling with `std.sys.MemFs` or a temp state dir, apply message state
  transitions with a fake? core apply touches real files — avoid real applies in
  tests; test pure state helpers instead). At least: tab visibility, query
  text filter in Favorites/All, cats/sort/purity next helpers used, target
  label, selection fallback. Real UI check: `_tools/build.sh` + `_tools/look.sh
  shots/browse.png 3`; must show populated cards with real thumbnails and the
  inspector (needs network for the initial search; 3 s is enough).
- The shell must work when `monitors` is empty (no display strip chips; target
  0; inspector display rows hidden; resolution label "Any").
- Keep an eye on compile time and `blood check` errors across owners; run
  `_tools/check.sh` on your files (`_tools/check.sh src/ui/state.blood …`).

### Follow-up: theme palette (Aether extraction → Omarchy theme) — 02_ui_shell

- Frozen contract additions: `model.PaletteSource { Mixed, Display(u64) }`;
  `Msg.ThemeSource(PaletteSource)`, `Msg.ApplyTheme`, scheduled
  `Msg.RunThemeExtract`, `Msg.RunThemeApply`; `InspectorVm` gains
  `theme_palette: Vec<str> = []`, `theme_source: PaletteSource = .Mixed`,
  `theme_loading: bool = false`, `theme_busy: bool = false`,
  `theme_error: str = ""`.
- `src/ui/state.blood` `App` fields (all with defaults):
  `theme_source: haven.model.PaletteSource = .Mixed`, `theme_palette: Vec<str> =
  []` (16 colors shown), `theme_key: str = ""` (key of displayed palette),
  `theme_request_key: str = ""`, `theme_loading: bool = false`,
  `theme_busy: bool = false`, `theme_error: str = ""`,
  `theme_cache: Map<str, Vec<str>> = Map.new()`, plus saved-theme state
  `saved_themes: Vec<haven.model.SavedTheme> = []`, `active_theme_id: str = ""`,
  `pending_saved_theme: u64 = 0`, `theme_lib_error: str = ""`.
- `SourceTab` is `{ All, Wallhaven, Favorites }` (no `Local`); local library
  entries never appear in Wallpapers/All unless favorited. `All` merges
  results + favorites only. `Nav` is `{ Wallpapers, Favorites, Themes }`;
  `App.themes_open: bool = false` distinguishes the separate Themes view
  (full-width `widgets.themes_view`; top bar title `Themes`, subtitle
  `<n> saved theme(s)`; rail has `nav_themes`, glyph ◈). Favorites tab shows
  favorite wallpapers only (`tab_count(Favorites)`/subtitle = favorites only).
- Saved-theme state helpers: `App.upsert_saved_theme(theme)`;
  `App.remove_saved_theme_at(ix) -> bool`;
  `App.begin_apply_saved_theme(ix) -> bool` (blocked while `theme_busy` or out
  of range; sets busy/pending/clears error+status);
  `App.finish_apply_saved_theme(ok, text, active_id)` (clears busy, sets/keeps
  active id, status Good/Bad and `theme_lib_error` on failure).
  `Msg.ApplySavedTheme(u64)` schedules `Msg.RunApplySavedTheme`, which calls
  `haven.core.theme.apply_saved_theme(id)`. `Msg.DeleteSavedTheme(u64)` calls
  `haven.core.theme.delete_saved_theme(id)`, removes it from state, clears
  `active_theme_id` if it was active, and reports `Deleted theme — <name>` /
  readable error. Startup loads `saved_themes` and derives `active_theme_id`.
  Theme-name state: `App.theme_name: str = ""`, `App.theme_name_box: u64 = 0`;
  runtime creates/drops the hot box, `.ThemeNameEdited` reads it into
  `theme_name`; `.RunThemeApply` passes `s.theme_name` to
  `apply_theme(palette, false, name)`, upserts the returned saved theme, sets
  its active id, clears the name field/box after success; success copy is
  `Theme applied — <theme.name>`. `InspectorVm` carries `theme_name` and
  `theme_name_box`. The display strip no longer has a Resolution segmented
  control (only the filter-bar Resolution chip cycles mode).
- Themes view row controls: name/meta/swatches + `Apply` (or accent `Active`)
  button emitting `Msg.ApplySavedTheme(i)` and `Delete` button emitting
  `Msg.DeleteSavedTheme(i)`; empty state `No saved themes yet.` / `Apply a
  theme from the inspector to save it here.`; status/error lines shown in the
  view.
- State helpers (names exact):
  - `App.fix_theme_source(mut s)` — if `Display(i)` is out of range
    (`i < 1 || i > monitors.len()`) reset to `Mixed`.
  - `App.theme_source_paths(s) -> Vec<str> needs { std.sys.Env }` — pending
    per-display choices first (`App.choices`, keyed by monitor key + connector,
    local full file or format-true thumbnail cache), then assigned wallpaper
    paths, then global Omarchy background; `Mixed` = one path per monitor in
    order, `Display(i)` = that monitor's path.
  - `App.theme_source_key(s) -> str needs { std.sys.Env }` —
    `haven.core.theme.paths_key(s.theme_source_paths())`.
  - `App.set_theme_source(mut s, source: PaletteSource)` — validate display
    index against monitors (invalid → `Mixed`), update `theme_source`, clear
    `theme_error`.
  - `App.ensure_theme_palette(mut s, mut cmds: ui.Cmds<Msg>) needs { std.sys.Env }`
    — if `theme_busy` return; `fix_theme_source`; `key =
    theme_source_key()`; if key empty → clear palette/key, loading/request_key
    false/empty, `theme_error = "No display wallpaper to extract colors from."`;
    if `theme_cache.lookup(key)` → set palette/key, loading/request_key
    false/empty, clear error; else if `theme_loading` → if `theme_request_key !=
    key` update request key and clear palette/key/error (the pending scheduled
    extract reads current state); else set loading true, request key, clear
    palette/key/error and `cmds.after(std.time.millis(16), .RunThemeExtract)`.
  - `App.finish_theme_extract(mut s, key: str, move palette: Vec<str>)` — cache
    palette under key, set displayed palette/key, loading false, request key
    empty, error empty.
  - `App.fail_theme_extract(mut s, text: str)` — loading false, request key
    empty, palette/key empty, `theme_error = text`.
  - `App.begin_apply_theme(mut s) -> bool` — false when `theme_busy` or
    `theme_loading` or `theme_palette.len() < 16`; else busy true, clear status,
    true.
  - `App.finish_apply_theme(mut s, ok: bool, text: str)` — busy false, status
    Good/Bad with text (compatibility wrapper around
    `finish_apply_theme_picks(ok, text, [], [])`; see round 8 below).
  - `App.inspector_vm` copies the five new `InspectorVm` fields from state.
- `src/ui/runtime.blood`:
  - Startup (first `.Tick`, after monitors/assignments load): honour dev hook
    `HAVEN_THEME_SOURCE=mixed|<1-based display index>` (optional parsing; invalid
    → Mixed), call `fix_theme_source`, `ensure_theme_palette(mut cmds)` alongside
    the initial search scheduling.
  - `.ThemeSource(src)` → `set_theme_source(src); ensure_theme_palette(mut cmds)`.
  - `.ApplyTheme` → if `begin_apply_theme()` then
    `cmds.after(16ms, .RunThemeApply)`.
  - `.RunThemeExtract` → `let key = s.theme_request_key.clone()` (fallback
    current `theme_source_key`); `paths = s.theme_source_paths()`; call
    `haven.core.extract.extract_palette(paths, false)`; Ok palette →
    `finish_theme_extract(key, palette)`, Err text → `fail_theme_extract(text)`.
    (Extraction is synchronous in `.RunThemeExtract`, always scheduled after a
    painted loading state.)
  - `.RunThemeApply` → apply every pending display pick first via
    `haven.core.apply.apply_display` (failures collected; unchosen displays
    untouched), then `haven.core.theme.apply_theme(s.theme_palette.clone(),
    false, s.theme_name.clone())`; finish through `finish_apply_theme_picks`
    and refresh palette/source (see round 8 below for exact status rules).
  - Pending choices: `.Select(ix)` with a display target records `ix`'s
    wallpaper as that display's choice (without applying/downloading) and
    refreshes the palette; `.Target` reselects the target display's choice;
    `apply_search_result` reselects it when present; `.RunApply` records the
    applied wallpaper as the choice for that display (all displays for a global
    set); `.RunClearDisplay` clears the choice; `.RunThemeExtract` fetches
    format-true thumbnails for non-local chosen wallpapers before extracting.
    Display chip shows the pending choice id in accent until applied (success
    green); card `assigned` covers pending choices.
  - Apply theme applies picks: `PendingPick { display_index, name, monitor,
    wallpaper }` + `App.pending_picks()` returns every monitor with a pending
    choice in monitor order (unchosen displays omitted). `.RunThemeApply`
    loops the picks: `apply_display` each (failures collected readably as
    `"<display>: <error>"`; successes update `assignments`, choice, library and
    thumb state), then `theme.apply_theme(palette, false, s.theme_name)` (Haven
    palette overlay; no Omarchy theme entry), then `fix_theme_source()` +
    `ensure_theme_palette(cmds)` after busy clears (picks that became Local
    re-key the palette). `App.finish_apply_theme_picks(theme_ok, theme_text,
    applied, failures)` clears `theme_busy` and composes the status: no picks
    keeps `Theme applied — <name>`; picks add
    `· wallpapers set on <labels>`; partial/full failures are `Bad` and include
    both the theme result and failed `"<display>: <error>"` entries.
    `finish_apply_theme(ok, text)` delegates to it with empty lists.
  - After `.RunApply` / `.RunClearDisplay` success and `.Refresh`, call
    `fix_theme_source` + `ensure_theme_palette(mut cmds)` so changed display
    wallpapers refresh the palette (cache hit is instant; changed path triggers
    a new scheduled extraction).
  - `Delete`/image pumps unchanged.
- Tests (`tests/ui_shell_tests.blood`): state helpers with a temp/Env test setup
  (cache hit/miss, source validation, display/mixed source paths, loading
  transitions, apply blocking when palette missing/loading/busy, inspector VM
  fields); headless/state tests must not run real `omarchy`.
- Check: `_tools/check.sh && _tools/test.sh -k "haven.tests.shell"` pass;
  after core lands `_tools/build.sh` succeeds and `_tools/look.sh shots/browse.png 5`
  shows the theme palette swatches/chips in the inspector (lead re-runs).

### Follow-up: pagination memory + GPU thumbnail working set (2026-12-28, lead round 7)

Integrated in `src/ui/state.blood`, `src/ui/runtime.blood`, `src/ui/widgets.blood`
and `tests/ui_shell_tests.blood` (lead as integrator after worker handoff):

- `state.blood` adds `TargetSearch { signature, results, meta, seed }` and
  `App.target_searches: Map<str, TargetSearch>` keyed by target (`"0"`, `"1"`, …).
  `App.query_signature()` = target + trimmed query text + color + cats + purity
  code + sort code + res mode; `App.store_search_snapshot()` saves
  `results`/`meta`/`seed` after every successful search/page append;
  `App.sync_search_snapshot()` refreshes an existing snapshot after
  `.RunDetail` merges tags/colors; `App.restore_target_search()` restores the
  cached pages when the signature matches, rebuilds lists and calls
  `prefer_choice_selection()`; `App.clear_search_memory()` resets it on
  `.Refresh`. `apply_search_result(..., append=true)` dedupes appended ids by
  wallpaper id; `begin_query()` clears `pending_append`/`loading_more`.
  Runtime `.Target`: active-filter targets call `restore_target_search()` and
  skip the network on a hit (schedule detail/tick), otherwise `begin_query()` +
  `.RunSearch`; selecting a card/applying leaves the grid and scroll untouched
  (round 12 clarification).
- Thumbnail GPU working set: `state.blood` adds `App.scroll_y`,
  `App.viewport_w`, `App.viewport_h` (defaults 0 / 1440 / 900),
  `card_image_h(w, h, img_long)`, `App.visible_geometry(avail)` (mirrors
  `grid_layout`), `App.image_window_ids()` (cards intersecting the scroll
  viewport ± 900 px margin, plus selected wallpaper and assigned display
  wallpapers, capped at `IMAGE_WINDOW_MAX = 180`), and
  `App.reconcile_images()` (removes/releases out-of-window `images`, clears
  their `decode_mark`/`thumb_failed`, returns the `ImageId`s to release).
  `thumb_candidates()` only returns candidates in that working set.
  `widgets.blood` exports `results_scroll_id()` (the `results_scroll` node id).
  Runtime between turns reads `Scene.vp()` and `Scene.scroll_of(results_scroll_id())`
  via `Runner.take_slot`/`restore_slot`, releases stale images with
  `Window.release_image`, resumes the tick chain (`Runner.send(..., Tick,
  on_tick)`) when scrolling reveals work, and in the decode pump skips ids no
  longer marked, records decode/upload failures in `thumb_failed`, and clears
  `decode_mark` so retries/scrolling work.
- Tests: shell tests +3 (pagination/target memory + dedupe + append cancel;
  image windowing/geometry/candidate/pinning/reconcile; headless Scene wheel
  scroll reports `results_scroll_id()` offset).

### Follow-up: Apply theme applies picks + single-display non-overwrite (2026-12-28, lead round 8)

- `src/core/apply.blood`: added `single_display_unavailable`,
  `DisplayApplyPlan`/`display_apply_plan`; `apply_display` now fails when the
  per-display service is unavailable instead of falling back to global
  `omarchy theme bg set`; `apply_all` refreshes the background service after the
  global set. `src/core/cli.blood` fallback warning copy updated (branch remains
  for the `set_output` helper/tests).
- `src/ui/state.blood` + `src/ui/runtime.blood`: `PendingPick`/`pending_picks`
  and `finish_apply_theme_picks`; `.RunThemeApply` applies all pending display
  picks first, then applies the theme, reports partial failures and refreshes
  theme palette/source. `src/ui/inspector.blood` service warning copy updated to
  `! per-display service not installed — single-display Set unavailable`.
- `shell-plugin/background/Background.qml`: `reloadDisplayedBackground()`
  cache-buster reload for in-place theme file swaps, invoked from
  `applyPendingTheme`, `refresh` IPC and unsuspend; `refresh` reloads
  assignments too. Plugin remains `haven.wallpaper` with stock IPC behavior.
- Tests: core +1 (single-display plan/no fallback + set_assignment preserving
  the other display), shell +1 (pending picks order/omission + finish statuses
  for success/partial/theme failure/both failure + busy lifecycle); 69 total.

## Entry wiring (lead, at integration)

`main.blood` (`namespace haven`, `pub fn main() -> u8`) will dispatch:
- args present (`std.os.args().len() > 0`) → `haven.core.cli.main()` (CLI).
- else → `haven.ui.runtime.main()` (GUI, provides `ui.WindowHost`).
The lead wires and tests both; until then `main.blood` is a stub returning 0.
Do not edit `main.blood` yourself.

## Integration checklist (lead)

1. `_tools/check.sh` clean for the whole package.
2. `_tools/test.sh` all green (core + shell + cards + model).
3. `_tools/build.sh` → `bin/haven`; `_tools/look.sh shots/browse.png 4` shows
   the designed layout with real data; inspect the PNG.
4. CLI: `_tools/run.sh monitors`, `_tools/run.sh search mountains --display
   1`, tags; verify query URLs/counts.
5. Plugin: `omarchy plugin validate shell-plugin/background`; decide (with the
   user) whether to install/enable it live; E2E apply check only if enabled /
   restore prior wallpaper afterwards.
6. README + desktop entry + icon (`assets/haven.svg`, `assets/haven.desktop`,
   `_tools/install.sh` optional), README documents theme palette/apply/rollback.
7. Theme palette: `haven theme --display DP-4 --preview` matches Aether's
   palette shape; mixed palette differs coherently from each single display;
   `haven theme --display DP-4` saves `~/.config/haven/themes/theme-NNN/` and
   applies the palette overlay live while leaving `theme.name`, the
   background, and the Omarchy theme list untouched (restore the previous
   colors with `omarchy theme refresh`); saved themes are selectable/deletable
   from the separate Themes rail tab; target clicks re-query/restore for that
   monitor while card selection/apply preserves the page and exact scroll
   offset; `_tools/look.sh shots/browse.png 5` shows the inspector's
   `THEME PALETTE` swatches/source chips/`THEME NAME` input/`Apply theme`;
   tests green.

### Follow-up: Return to default Omarchy (2026-12-30, lead round 14)

- `src/core/mode.blood` (`haven.core.mode`):
  - `pub fn plugin_dir_in(home: str) -> str` — `<home>/.config/omarchy/plugins/haven.wallpaper`;
    `pub fn current_colors_path_in(home: str) -> str` — `<home>/.local/state/omarchy/current/theme/colors.toml`;
    `pub fn overlay_is_haven(colors_text: str) -> bool` — true when the runtime colors carry
    `Generated by Haven`; `pub fn plugin_enabled(list_text: str, id: str) -> bool` — pure parse of
    `omarchy plugin list` text rows (enabled only; id must be a whole token).
  - `pub fn return_to_default() -> bool needs { std.sys.Fs, std.sys.Env, std.sys.Process } fails { haven.model.CoreError }`
    — runs `omarchy plugin disable haven.wallpaper` (best effort), then
    `omarchy plugin enable omarchy.background` (readable CoreError with stderr on failure),
    then `omarchy theme refresh` only when the current runtime colors.toml has Haven's overlay
    (readable CoreError on failure), verifies `omarchy plugin list` shows haven.wallpaper
    disabled and omarchy.background enabled, then best-effort `omarchy-shell shell rescanPlugins`.
    Never edits shell.json/the menu/stock files; never hides Omarchy's pickers; keeps Haven's
    app, saved themes, downloads and backgrounds.json.
- `src/ui/msg.blood`: `Msg.ReturnToDefaultOmarchy` (Themes view button) and scheduled
  `Msg.RunReturnToDefaultOmarchy`.
- `src/ui/state.blood`: `App.mode_busy: bool = false`; `App.begin_return_default() -> bool`
  (false while `mode_busy || theme_busy`; sets `mode_busy`, clears `theme_lib_error` and status);
  `App.finish_return_default(ok: bool, text: str)` (clears `mode_busy`; ok clears
  `active_theme_id` + `theme_lib_error` and sets Good status — empty text falls back to
  `Returned to default Omarchy.`; failure sets `theme_lib_error` and Bad status — empty text
  falls back to `Couldn't return to default Omarchy.`). `begin_apply_theme`,
  `begin_apply_saved_theme` and the `.DeleteSavedTheme` handler are blocked while `mode_busy`.
- `src/ui/runtime.blood`: `.ReturnToDefaultOmarchy` → `begin_return_default()` →
  `cmds.after(16ms, .RunReturnToDefaultOmarchy)`; `.RunReturnToDefaultOmarchy` calls
  `haven.core.mode.return_to_default()`, refreshes `s.service_ok`
  (`haven.core.apply.service_available()`) and `s.saved_themes`/`s.active_theme_id`
  (`load_saved_themes`/`active_saved_theme_id`), finishes with
  `finish_return_default(true, "Returned to default Omarchy.")` or the CoreError text, then
  `fix_theme_source()` + `ensure_theme_palette(cmds)` + `schedule_tick(cmds)`.
- `src/ui/widgets.blood` `themes_view`: `OMARCHY` caps label (`omarchy_label`) + `omarchy_card`
  above the saved-theme list (renders even with no saved themes). With `service_ok` true:
  title `Haven per-display wallpapers are active`, hint
  `Return to Omarchy's stock background and theme colors. Haven stays installed with your saved themes.`,
  and a raised 34px `return_default` button (`Return to default Omarchy`; busy label
  `Returning to default Omarchy…`; disabled while `mode_busy || theme_busy`) emitting
  `Msg.ReturnToDefaultOmarchy`. With `service_ok` false: title `Omarchy defaults are active`,
  hint `Haven's per-display wallpaper service is off. Re-enable it from the repo with _tools/install-plugin.sh --enable.`,
  no button. Saved-theme row Apply/Delete are also disabled while `mode_busy`.
- Tests: `haven.tests.core` +1 (mode paths, overlay detection, plugin list parsing);
  `haven.tests.shell` +3 (busy lifecycle/blocking/status; headless Scene card, click emit,
  busy disable, inactive card hides the button; empty state still shows the card); 81 total.
- Live verified on this machine (user state restored afterwards): clicking the button in an
  XWayland test instance disabled `haven.wallpaper`, enabled `omarchy.background`, rebuilt the
  runtime colors to stock `matte-black`, left theme name/background link unchanged and
  `shell.json` at `plugins: []` with no clone/disabled lists; app showed
  `✓ Returned to default Omarchy.` and the `Omarchy defaults are active` card with no button.
  Restored with `_tools/install-plugin.sh --enable` + `haven-theme-apply` on the active saved
  theme's `colors.toml`; screenshots `shots/themes.png`, `shots/themes-omarchy-active.png`,
  `shots/themes-default.png`.

### Follow-up: Saved themes include their wallpapers (2026-12-30, lead round 15)

- `src/model.blood` `SavedTheme` gains
  `pub wallpapers: Option<haven.model.AssignmentFile> = .None` — a snapshot of
  `~/.config/haven/backgrounds.json` at save time; legacy `theme.json` files
  without the field decode as `.None` (palette-only).
- `src/core/theme.blood`:
  - `pub fn has_wallpaper_snapshot(theme: SavedTheme) -> bool`.
  - `priv fn capture_assignments() -> AssignmentFile` — `store.load_assignments()`
    copy (`version: 1`, cloned `displays`).
  - `save_theme(palette, light, name)` snapshots the current assignments into
    `wallpapers: .Some(snapshot)` for new themes and for an existing
    palette/mode match alike (reuses the folder, keeps/renames the name as
    before, rewrites `theme.json` + `colors.toml` atomically).
  - `apply_saved_theme(id)` after `run_palette_helper`: when `theme.wallpapers`
    is `.Some(saved)`, writes
    `store.save_assignments(AssignmentFile { version: 1, displays: saved.displays.clone() })`
    (readable CoreError `Couldn't restore the saved wallpaper assignments.` on
    failure) and calls `priv fn refresh_wallpaper_service()`
    (`$HAVEN_SHELL_BIN` or `omarchy-shell`, args `-q background refresh`, 5 s,
    best effort). `.None` leaves assignments untouched.
- `src/ui/state.blood`:
  - `App.restore_saved_theme_wallpapers(mut s, wallpapers: Option<AssignmentFile>)`
    — `.Some(file)` replaces `s.assignments`, clears `s.choices`, and drops
    each restored monitor's assigned id from `s.thumb_failed`; `.None` no-op.
  - `pub fn theme_wallpaper_count(t: SavedTheme) -> u64` — distinct non-empty
    ids (path fallback) across snapshot display entries (each display is stored
    twice: serial key + connector name); 0 for `.None`/empty.
  - `pub fn theme_meta_line(t: SavedTheme) -> str` — `16 colors · Dark/Light`
    plus ` · <n> wallpaper(s)` when the count > 0.
- `src/ui/runtime.blood` `.RunApplySavedTheme`: reads `th.wallpapers`,
  `has_wallpaper_snapshot`, `theme_wallpaper_count` before applying; on
  success status is `Theme applied — <name> · wallpapers restored` (non-empty
  snapshot, `s.service_ok` true), `Theme applied — <name> · wallpapers saved
  (per-display service is off)` (non-empty snapshot, service off), else
  `Theme applied — <name>`; when a snapshot exists calls
  `restore_saved_theme_wallpapers`, `fix_theme_source()`, then after
  `finish_apply_saved_theme` runs `ensure_theme_palette(cmds)` +
  `schedule_tick(cmds)`.
- `src/ui/widgets.blood` `themes_view`: saved-row `meta` text uses
  `haven.ui.state.theme_meta_line(th)`.
- Tests: `haven.tests.core` +1 (`saved themes snapshot and restore per-display
  wallpapers`: theme.json contents, restore on apply, snapshot refreshed on
  re-save, legacy JSON palette-only and assignments untouched, empty snapshot
  clears); `haven.tests.shell` +2 (restore helper state/choices/palette
  paths/thumb failures; meta line + count incl. duplicate display entries);
  84 total.
- Live verified (state restored afterwards; details + restore steps in
  `workstreams/04_integration/check.md` round 15); screenshots
  `shots/themes-wallpapers.png`, `shots/themes-wallpapers-restored.png`,
  `shots/themes-wallpapers-service-off.png`.

### Round 16: Apply theme / Apply saved theme re-enable the per-display service (2026-12-30, lead)

- Symptom: with Omarchy defaults active (per-display service off), inspector
  `Apply theme` with pending display picks applied the palette but reported
  `wallpaper set failed: <display>: Per-display service isn't installed ...`
  and saved a theme snapshot of the old wallpapers; Themes `Apply` on a saved
  theme only wrote wallpapers to disk without showing them.
- `src/core/mode.blood`:
  - `priv fn file_exists(path) -> bool needs Fs`.
  - `pub fn plugin_installed_in(home) -> bool needs Fs` — `Background.qml` and
    `manifest.json` both exist in `plugin_dir_in(home)`.
  - `pub fn enable_haven_wallpapers() -> bool needs { std.sys.Host } fails { CoreError }`
    — plugin check (`Haven wallpaper plugin isn't installed — run
    _tools/install-plugin.sh.`), `omarchy-shell shell rescanPlugins`,
    `omarchy plugin enable haven.wallpaper` (`Couldn't enable Haven's wallpaper
    service. <stderr>`), disables `omarchy.background` if still enabled,
    `omarchy-shell shell reloadPlugins`, polls
    `haven.core.apply.service_available()` every 100 ms up to 4 s
    (`std.sys.Clock.sleep`), error `Haven's wallpaper service didn't start.`.
- `src/ui/msg.blood`: `EnableHavenWallpapers` / `RunEnableHavenWallpapers`.
- `src/ui/state.blood`: `App.begin_enable_haven()` (blocked by
  `mode_busy || theme_busy`, sets `mode_busy`, clears `theme_lib_error`/status),
  `App.finish_enable_haven(ok, text)` (ok → Good `Haven per-display wallpapers
  enabled.`; fail → Bad + `theme_lib_error`, default `Couldn't enable Haven's
  wallpaper service.`).
- `src/ui/runtime.blood`:
  - `.EnableHavenWallpapers` → `begin_enable_haven` then
    `.RunEnableHavenWallpapers` (calls `enable_haven_wallpapers`, refreshes
    `s.service_ok`, finishes, schedules tick).
  - `.RunThemeApply`: refreshes `s.service_ok` from live
    `service_available()`; if pending picks exist and the service is off, calls
    `enable_haven_wallpapers()` first (success → service on; failure text is
    pushed per pick as `<display>: <enable error>` instead of calling
    `apply_display`); then applies picks + theme as before (the saved snapshot
    now matches the picks).
  - `.RunApplySavedTheme`: refreshes `s.service_ok` from live state; if the
    theme has wallpapers and the service is off, enables it first →
    `Theme applied — <name> · wallpapers restored`; enable failure →
    `Theme applied — <name> · wallpapers saved (<enable error>)`.
- `src/ui/widgets.blood`: `themes_view` OMARCHY card inactive state hints
  `Haven's per-display wallpaper service is off. Enable it to use saved
  wallpapers and per-display Set.` and shows button `Enable Haven per-display
  wallpapers` (key `enable_haven`, busy `Enabling Haven wallpapers…`) via new
  `priv fn mode_action_button(...)` shared with `return_default`.
- Tests: core +1 `mode plugin_installed_in requires both plugin files`; shell
  +1 `enable haven wallpapers busy lifecycle and status`; headless Scene
  omarchy card test asserts `enable_haven` (service off) and clicks it
  (`EnableHavenWallpapers` → `mode_busy`); 86 total.
- Live verified (details in 04_integration round 16); screenshots
  `shots/themes-default.png`, `shots/themes-omarchy-enable.png`,
  `shots/themes-apply-autoenabled.png`, `shots/walls-apply-theme-autoenabled.png`.

- `src/core/net.blood` — `pub fn start_get(url, dest, err, done, timeout_s) -> bool`:
  spawns a short-lived `sh -c` that forks a background subshell
  `( curl -fsSL --max-time N -o dest.part url 2>err && mv dest.part dest &&
  printf ok > done || printf fail > done ) </dev/null >/dev/null 2>&1 &`; the
  outer `sh` exits at once (nothing to reap, UI thread never blocks on the
  network). `pub fn poll_get(done) -> Option<bool>`: `.None` while running,
  `.Some(true/false)` when the marker appears (removes the marker).
  `haven.core.wallhaven` exposes `pub fn search_url(...)` and
  `pub fn detail_url(id, api_key)`; `haven.core.apply.thumb_cached(id) -> bool`.

### Round 19: Favorites removed — single Wallpapers feed (2026-12-30, lead)

Contract changes:
- `src/ui/msg.blood`: `Nav { Wallpapers, Themes }`; `SourceTab` removed;
  `Msg.Tab(SourceTab)` and `Msg.Favorite(u64)` removed.
- `src/ui/vm.blood`: `CardVm.favorite` and `InspectorVm.favorite` removed;
  `CardVm.source` is always `"Wallhaven"`.
- `src/ui/state.blood`: `App.tab` and `App.favorites` removed; `subtitle()` is
  `<n> shown · <total> on Wallhaven` (Themes view unchanged); removed
  `is_favorite`, `source_label`, `merged_items`/`merge_wall`,
  `toggle_favorite_at`, `tab_count`, `set_tab`; `rebuild_lists()` sets
  `all_items = results` and always applies the live text filter
  (`std.text.lower(query.trim())`); `set_query` always rebuilds;
  `active_filter` is always true; `merge_detail` writes results/library/
  all_items only; `nav(Wallpapers)` closes Themes and rebuilds keeping
  selection by id, `nav(Themes)` opens the Themes view.
- `src/ui/runtime.blood`: boot no longer loads favorites; `HAVEN_TAB` only
  handles `themes`; `.Tab`/`.Favorite` arms removed; `.QueryEdited` always
  rebuilds + schedules detail/tick; `.QuerySubmit` always runs a fresh search.
- `src/ui/widgets.blood`: rail has `nav_wallpapers` + `nav_themes` only; the
  top-bar tab strip and `tab_button` are gone (title/subtitle + search only);
  `results_view` drops all `tab is .Favorites` branches (single empty state
  `empty_results`, loading caption, error, `Load more` whenever
  `meta.page < meta.last_page`).
- `src/ui/cards.blood`: heart overlay + `heart_ink()` removed (whole card →
  `Msg.Select`). `src/ui/inspector.blood`: heart button removed from
  `title_row`. `src/ui/theme.blood`: `heart()` color removed.
- `src/core/store.blood`: `load_favorites`/`save_favorites` removed;
  `src/core/paths.blood`: `favorites_file` removed. `src/model.blood` comments
  updated. Existing `~/.local/state/haven/favorites.json` files are simply
  ignored.
- Tests: card `make_card` loses the favorite param; heart/Favorite tests
  removed; shell tests rewritten for the single feed (no tabs/Favorites,
  rail Wallpapers/Themes, live filter, inspector VM without favorite);
  core store tests cover library roundtrip + malformed library only; 90 total.

### Round 18: Responsive startup — non-blocking network and boot-frame gating (2026-12-30, lead)

Contract changes:
- `src/ui/state.blood` new `App` fields: `search_job: str`,
  `search_job_append: bool`, `detail_job: str`, `detail_job_id: str`,
  `thumb_jobs: Map<str, bool>`, `job_seq: u64`, `boot_ns: u64`,
  `viewport_synced: bool = true` (headless default; the Runner clears it for
  the real window). `tick_has_work` is true while a search/detail job or any
  thumbnail download is in flight; `has_detail_work` also skips the wallpaper
  whose `detail_job_id` currently matches.
- `src/ui/runtime.blood`: `.RunSearch` now builds the URL and calls
  `start_net_job(mut s, "search", url, 20)` (job token `search-<pid>-<seq>`,
  files in `${cache}/net/<token>.{body,err,done}`), superseding an older
  search job; `.RunDetail` does the same (`detail-<pid>-<seq>`, guards on an
  active job, records `detail_done` if spawning fails). `handle_tick`'s else
  branch calls `poll_net_jobs` (parses bodies with `parse_search` /
  `parse_wallpaper` via `try`, applies results/errors, merges details, saves
  the library, cleans up the job files) and `pump_thumb_jobs` (first 4
  candidates: cached thumb → decode; otherwise start up to 4 concurrent
  `start_get` downloads to the thumb path with `thumb-<id>.{err,done}`
  markers; finished ok → `enqueue_decode`, fail → `thumb_failed`).
- `src/ui/shell.blood` `draw`: while `!s.viewport_synced`, paint only a
  `.Fill/.Fill` row (`boot`) with `haven.ui.theme.boot_bg()` and return. The
  between-turns block sets `viewport_synced = true` and `window_changed = true`
  on the first real `scene.vp()` change (or after 1.2 s from `boot_ns` for a
  never-resized window) and calls `r.invalidate(MAIN)` on `changed ||
  window_changed`, so the wrong-size 1440×900 layout guess never appears and
  the resized frame is drawn promptly.
- `src/ui/theme.blood`: `pub fn boot_bg() -> ui.Color` = `#161618` (the
  `ui.tokens.Theme.Dark` window clear color, so the pre-layout window is one
  flat tone).
- Tests: core +1 `net start_get and poll_get round trip` (Host + `file://` URL
  ok/fail); shell +2 `async job fields keep tick work alive`, `boot frame
  draws only the flat boot row until the viewport syncs`; 91 total.

### Round 17: Themed logo — icon follows the active theme, in-app brand tile follows the active palette (2026-12-30, lead)

- Assets: `assets/haven.svg.tpl` (papercraft template on the 128-unit master
  scaled ×3 in a 512 viewBox: rounded tile `icon_main` → `icon_main_end`, hard
  `icon_shadow` offset 2.8, Wave-H in `icon_paper`; the main tile is the
  even-odd rounded-tile-with-H-cutout path over the pale H);
  `assets/haven-arcade.svg.tpl` (16×16 grid of 28px cells at offset 32,
  `crispEdges`: shadow tile shifted one row, tile minus H cells, H paper pixels
  at uprights cols 3–4 / 11–12 rows 3–12 and crossbar cols 5–10 rows 7–8).
- `_tools/install.sh`: when `omarchy-theme-set-icons` exists, installs the
  templates into `~/.config/omarchy/icons/{papercraft,arcade}/haven.svg.tpl`
  and static `haven.svg` into `~/.config/omarchy/icons/original/`, removes a
  plain `$ICON_DIR/haven.svg`, runs `omarchy-theme-set-icons` (draws
  `~/.local/state/omarchy/current/icons/haven.svg`, links hicolor to it);
  otherwise installs the plain hicolor icon. `_tools/uninstall.sh` deletes
  `haven.svg`/`haven.svg.tpl` from `~/.config/omarchy/icons/*` (rmdir if empty)
  and reruns `omarchy-theme-set-icons`.
- `src/ui/theme.blood`: `pub fn brand_gradient(palette: Vec<str>) -> ui.Gradient`
  — `hex(palette[12])` → `hex(palette[13])` when ≥16 entries, else `accent()`
  → `violet()`; non-vertical.
- `src/ui/state.blood`: `pub fn App.brand_palette(s: App) -> Vec<str>` — active
  saved theme colors when `active_theme_id` matches, else `[]`.
- `src/ui/widgets.blood` `rail`: brand tile style uses
  `brand_gradient(s.brand_palette())` (`bg: from`, `gradient: Some(...)`).
- Tests: model_tests +1 `brand gradient follows the palette`; ui_shell_tests
  +1 `brand palette follows the active saved theme`; 88 total.
- Live verified (details in 04_integration round 17); screenshots
  `shots/dock-themed.png`, `shots/brand-follows-theme.png`.
