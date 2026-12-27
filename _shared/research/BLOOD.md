# Blood 0.0.25 — toolchain, UI kit and traps (verified on this machine)

Blood 0.0.25 is installed at `~/.blood/bin/blood` (Clang 23, LLVM 23). Read the
Blood skill first: `/home/emil/.blood/toolchains/v0.0.25/share/skill/SKILL.md`
(plus `references/language.md`, `references/traps.md`). Offline docs and
examples from the `v0.0.25` tag are sparse-checked out at
`/tmp/opencode/blood-ref` (`pkg/ui/examples/smoke.blood`, `checklist.blood`,
`docs/guide/*.md`, `skills/blood/`, `pkg/image`, `pkg/http`). Package sources
live under `~/.cache/blood/v1/pkgs/<hash>/` (the `ui` package is
`76cd50b4…`, `ui.app` another hash; find with `grep -l 'name: "ui"' */package.blood`).

## Always use `_tools/blood`

`pkg/ui`'s C build expects wgpu-native v29 in `/usr/local/{include,lib}`.
We cannot write `/usr/local` (no sudo), so `_tools/blood` runs the real
`blood` inside `unshare -r -m` with `~/.local/wgpu-native/{include,lib}`
bind-mounted over `/usr/local/{include,lib}`. wgpu-native v29.0.1.1 is already
installed there (`_tools/setup-wgpu.sh` reinstalls it). **Never edit the ui
package cache** — Blood verifies package hashes.

```sh
_tools/blood <args>      # wrapper; use for every blood command
_tools/check.sh [paths]  # blood check
_tools/test.sh [-k X]    # blood test
_tools/build.sh          # blood build haven.main -o bin/haven
_tools/run.sh [args]     # run bin/haven with LD_LIBRARY_PATH for wgpu
_tools/look.sh OUT.png [after_seconds]   # screenshot the app offscreen-style
```

`_tools/blood` also sets `BLOOD_CC` to `_tools/wgpu-cc`, a Clang wrapper that
adds `-Wl,-rpath,$HOME/.local/wgpu-native/lib` on link steps, so built binaries
(CLI, GUI, tests) find `libwgpu_native.so` without `LD_LIBRARY_PATH`; the
scripts still set `LD_LIBRARY_PATH` harmlessly.

`_tools/look.sh` uses `omarchy agent look app` (floating window on the user's
desktop for a few seconds, screenshot resized to ≤1280 wide, then closed). The
window is forced to `--size 1440x900` (override `HAVEN_LOOK_SIZE`); extra app
env goes through `LOOK_ENV` (e.g. `LOOK_ENV='HAVEN_TARGET=2'`), and
concurrent runs serialize on a lock.
A native window opens in ~0.3 s; `_tools/look.sh shots/x.png 3` waits 3 s
before the shot — network data must be fetched before that (initial search is
fast, ~0.3 s).

## Project manifest

`package.blood` (lead-owned) already has the deps:

```blood
Package {
    name: "haven"
    entry: "haven.main"
    deps: [
        Dep { name: "ui", source: .Blood, allow_ffi: true, allow_callbacks: ["blood_ui_live_relayout_cb"] }
        Dep { name: "ui.app", source: .Blood, allow_ffi: true }
        Dep { name: "image", source: .Blood }
    ]
}
```

Use `_tools/blood pkg add …` only if the lead asks; `package.lock` is committed.
`image.decode(bytes, image.Caps.default())` → `image.Image` (PNG/JPEG/WebP/GIF/
BMP/QOI/PPM; RGBA8 straight), `image.resample(img, w, h, .Lanczos)` → resized.

## Blood syntax/laws that bite (see SKILL.md for the rest)

- `let` is mutable; no `let mut`. Call sites mark exclusive borrow `f(mut x)`,
  ownership `f(move x)`. Methods auto-borrow.
- Strings are `str`; `@derive(Copy)` is **rejected** on structs holding `str`/
  `Vec`. Enums with only scalar payloads can be `@derive(Copy, Eq)`.
- `dbg(x)` returns its argument and moves it: write `let _ = dbg(x)` (or
  `dbg(x.clone())`) and never leave it as the last expression of a `()` fn.
- `fails { std.sys.IoError }` + `?`, `?? fallback`, `try { … } catch { E { .. } => … }`.
  `needs { S }` precedes `fails`. `provide { std.sys.Host } { … }` gives Fs,
  Process, Env, Stdio, Clock…; `provide { ui.WindowHost } { … }` gives the UI
  window host. Combine nested provides in `main`.
- Files can live in subfolders; declare a namespace at the top, e.g.
  `namespace haven.core.monitors`. From `namespace haven.ui.shell`, call
  `core.monitors.load()` if `haven.core` exists (relative to `haven`), or use
  the full `haven.core.monitors.load()`. Cross-file structs must be `pub`.
- `Vec<T>`: `v.len()`, `v.push(x)`, `v.get_view(i)` / `v.get_cloned(i)` /
  `v.get(i)?`; `Map<K, V>`: `m.insert(k, v)`, `m.lookup(k)`, `m.get(k)?`,
  `m.contains(k)`, `m.remove(k)`. `for i in 0..n`, `for x in xs`.
- Tuples, `Option.Some/None` (`.Some(x)`), `if x is .Some(v)`,
  `let .Some(v) = x else { return }`, `match`.
- Closures: `{ x => … }`, `{ mut x => … }`; `|A| -> B` types; `from { … }`
  tracks captures for callbacks. Inline closures can capture locals (verified
  with `Runner.with_window`).
- `test "name" { … }` blocks live in the package (e.g. `tests/*_tests.blood`
  or beside sources); tests omit `fails`; use `provide { std.sys.Host }` or
  `provide { std.sys.MemFs }` to isolate IO. `blood test -k SUBSTR` is the
  fast loop. Tests have `std.sys.Host` only if provided.
- `std.os.args()` needs `std.sys.Env`. `std.sys.Stdio.write_out(str)?` writes
  stdout, `eprintln` stderr. `pub fn main() -> u8` returns exit code.
- Running `curl`: construct `let cmd = std.sys.command("curl"); cmd.args = [...];
  cmd.timeout_ns = 20_000_000_000u64; let out = std.sys.Process.run(cmd)?;`
  (`out.stdout`, `out.stderr`). `std.sys.Process.run_status(cmd)` returns the
  `Output` without failing on nonzero exit (`out.status` is `Exit`). Verified.

## UI kit (`pkg/ui` + `pkg/ui/app`) — validated architecture

Use **`ui.app.Runner`** (package `ui.app`) for the real app, not `ui.run`:
images must be uploaded to the GPU between turns via
`Runner.with_window(ui.app.MAIN, |mut sh| sh.upload_image(rgba, w, h))`.
A complete working probe is at `/tmp/opencode/blood-probe/runner.blood`
(built + screenshotted; shows an uploaded checker image). Pattern:

```blood
namespace haven.ui.app

fn shell(_s: App, mut sh: ui.app.Shell<ui.app.Main, Msg>) {
    sh.window_with(ui.app.MAIN, "Haven", ui.app.WindowSpec {
        kind: .Standard {
            initial_size: ui.app.Size.new(1440.0, 900.0)
            min: .Some(ui.app.Size.new(1100.0, 700.0))
        }
    })
}

fn draw(_w: ui.app.Main, s: App, mut v: ui.View<Msg>) { … }

fn update(mut s: App, move msg: Msg, mut cmds: ui.Cmds<Msg>) {
    match move msg {
        .Tick => { /* do work; */ cmds.after(std.time.millis(40), .Tick) }
        .Quit => cmds.quit()
        …
    }
}

pub fn main() -> u8 {
    provide { ui.WindowHost } {
        let r = ui.app.Runner.open<ui.app.Main, Msg>()
        defer r.close()
        let st = App {}
        while r.next(mut st, shell, draw, update) {
            // between turns: decode pending thumbnails, then upload:
            r.with_window(ui.app.MAIN, { mut sh => { st.images.insert(id, sh.upload_image(rgba.view_of(), w, h)) } })
            r.invalidate(ui.app.MAIN)
        }
        0u8
    }
}
```

- `update` returns `()`; push effects with `cmds.send(msg)`,
  `cmds.after(std.time.millis(40), msg)`, `cmds.quit()`, `cmds.fullscreen()`.
- State passed to `r.next(mut st, …)` may be non-Copy (struct with Strings/Vecs).
- `r.invalidate(ui.app.MAIN)` marks dirty; `r.request_quit()`; `r.with_window(MAIN, { mut sh => … })`
  runs a closure with `mut ui.Window` (upload/release images, `sh.font(...)`,
  `sh.screenshot(path)`).
- `ui.Window.open` inline alternative (no Runner) exists in `smoke.blood` but
  its `poll_inputs_with` needs a Copy app value — don't use it for App state.
- Images: `ui.ImageId.none()` when missing; `v.image(key, ui.Size { w, h }, id)`
  stretches the image to `w × h` — compute fitted size from the wallpaper's
  aspect ratio yourself and centre it. Grid thumbnails are uploaded once per
  wallpaper id and kept in a `Map<str, ui.ImageId>`. Release with
  `sh.release_image(id)` only when discarding.
- Decoding thumbnails (verified, ~4 ms for a 432×243 JPEG):
  `let bytes = std.sys.Fs.read(path)?; let img = image.decode(bytes, image.Caps.default())?;`
  → `img.w: u32`, `img.h: u32`, `img.pixels: Vec<u8>` (straight RGBA8; the
  fields have no `priv`, so they are readable), then
  `sh.upload_image(img.pixels.view_of(), img.w.to_u64(), img.h.to_u64())`.
  `std.perf.now_ns()` gives monotonic ns without a service.
- `ImageId` is Copy; `ui.Size` is `{ w: f32, h: f32 }`.

### View API (in `pkg/ui/view.blood`; inspect with `blood show`)

- Containers (trailing block gets `mut v`):
  `v.col(key, ui.Box { … }) { mut v => … }`, `v.row`, `v.stack`, `v.scroll`,
  `v.grid(key, box, cols: [ui.GridTrack])`, `v.vstack(gap)`, `v.hstack(gap)`,
  `v.zstack()`, `v.row_ix(i, box)`, `v.col_ix(i, box)`.
- `ui.Box` fields: `w`, `h` (`ui.Sizing.Fill | .Hug | .Fixed { pt: 72.0 }`),
  `gap: f32`, `align`, `justify`, `pad: ui.Insets` (`ui.Insets.all(16.0)`,
  `ui.Insets.xy(x, y)`), `min_w/max_w/min_h/max_h`(check names), `style: ui.StyleId`.
  Defaults: `w: .Fill, h: .Hug`.
- Leaves: `v.text(key, text, style_id)`, `v.label(text)`, `v.label_styled`,
  `v.text_box(key, text, w, h, style)`, `v.rect(key, ui.Box { … })`,
  `v.image(key, ui.Size, id)`, `v.image_styled(key, size, id, style)`,
  `v.button(key, label, msg)`, `v.button_styled(key, label, style, msg)`,
  `v.button_box(key, label, w, h, style, msg)`, `v.field(key, label, value, ui.FieldSpec { … }, send)`
  (send: `|move str| -> Msg`), `v.toggle`, `v.canvas(key, ui.Size) { mut c, _ => … }`,
  `v.spacer(key, w, h)`, `v.space()`.
- Modifiers: `v.style(ui.Style { … }) -> ui.StyleId` (per frame),
  `v.on_click(msg)` (first inside a container to make the whole container
  clickable, or right after a leaf/container), `v.key(ui.KeyIn.Escape, ui.Mods {}, msg)`,
  `v.on_key`, `v.on_input`, `v.hovered(id)`, `v.vp() -> ui.Size` (current
  viewport, no rebuild), `v.width()/v.height()` (rebuilds on resize), `v.id_at(name, ix)`.
- `ui.Style` fields (Copy): `bg: Option<ui.Color>`, `hover_bg`, `pressed_bg`,
  `hover_border`, `pressed_border`, `border: Option<ui.Color>`, `border_w: f32`,
  `radius: f32`, `radii`, `pad`, `color: Option<ui.Color>`, `hover_color`,
  `font: ui.Font`, `text_align`, `shadow_blur`, `shadow_dy`, `shadow_alpha`,
  `opacity`, `hover_opacity`, `pressed_opacity`, `gradient: Option<ui.Gradient>`,
  `clip_children: bool`, `overlay: bool`, `blocks_input: bool`, `squircle`,
  `corners: ui.CornerShape` (`.Rounded`, `.Capsule`, `.Circle`, `.Sharp`),
  `scale`, `rotation`, `animate`, `transition`, `fade_enter`, `fade_exit`.
  Variant helpers: `style.with_bg(c)`, `.with_border(w, c)`, `.with_radius(r)`,
  `.with_pad(insets)`, `.with_color(c)`, `.with_font(font)`, `.with_opacity(o)`.
- `ui.Font` fields: `scale: f32 = 1.0` (multiplies the 13pt body), `face: u8`,
  `size_pt: f32` (0 = host default/scale), `align`, `tabular_digits`,
  `line_height`, `letter_spacing`. Use `ui.Font { scale: 1.5 }` for a ~20pt
  title, `ui.Font { scale: 0.85 }` for 11pt meta; probe `size_pt` if needed.
- Colors: `ui.Color.srgb(r: u8, g: u8, b: u8, a: f32)`,
  `ui.Color.from_rgb(0xRRGGBB, 1.0)`, `ui.Color.over_srgb(base, top, t)`,
  `ui.Color.mix_srgb(a, b, t)`, `.with_alpha(a)`. `ui.Theme.dark()` has
  bg/surface/border/text/muted/subtle/accent, but Haven defines its own palette
  (`src/ui/theme.blood`).
- Overlap: `v.stack(key, ui.Box { … }) { … }` with children in paint order;
  `ui.Style { overlay: true }` draws above non-overlay siblings; overlay
  containers block input underneath unless `blocks_input: false`.
- Text measurement for wrapping: `v.measure_text(text, font) -> f32`,
  `v.measure_bytes(bytes, font) -> f32`; `v.wrap`? (check `blood show ui.View`).
- Headless tests: `let w = ui.Scene.open<Msg>(64, 1440.0, 900.0); let sh = ui.FakeShell {}; let _ = w.step_with(st, mut sh, ui.OutlineText {}, draw); w.input_with(mut st, .Activate { id: ui.key("root").child("x") }, draw, on);`
  (from `pkg/ui/README.md`). Use these for click/keyboard/state tests.
- `herdr-app check` is irrelevant here — that's a different app.

## Screenshot workflow

```sh
_tools/build.sh
_tools/look.sh shots/browse.png 3        # 1440x900 window, 3s after launch
```

Inspect the PNG with the read tool. `_tools/look.sh` accepts extra args after
`out after` via `HAVEN_LOOK_EXTRA`? (edit the script if you need `--keys`).
A `HAVEN_LOOK_KEYS` env is not set up; run `omarchy agent look app --keys "…"`
directly if needed. Screenshots from `look app` are resized to ≤1280 wide.
