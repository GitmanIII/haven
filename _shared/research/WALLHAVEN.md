# Wallhaven API — verified notes

Checked live on 2026-12-27 against `https://wallhaven.cc/api/v1`. No API key is
needed for SFW and Sketchy; NSFW needs a key, and without one `purity=111`
silently returns SFW+Sketchy (same total as 110). Rate limit: 45 requests/min.

## Endpoints

- Search: `GET https://wallhaven.cc/api/v1/search?<params>`
- Wallpaper detail (adds `tags`, `uploader`): `GET https://wallhaven.cc/api/v1/w/<id>`
- Full image: the `path` field of a wallpaper (`https://w.wallhaven.cc/full/..`).
- Thumbnails (not API calls; curved by `curl`):
  - `thumbs.large` (`https://th.wallhaven.cc/lg/<2>/<id>.jpg`) is **always
    432×243 (16:9)** — a **centre crop** for anything that is not 16:9
    landscape (a portrait 1440×2560 wallpaper becomes a zoomed 16:9 slice!).
  - `thumbs.small` is 300×200 (3:2 centre crop).
  - `thumbs.original` (`https://th.wallhaven.cc/orig/<2>/<id>.jpg`) keeps the
    wallpaper's **real aspect ratio and whole image**, max side 300 px
    (landscape 16:9 → 300×169; portrait 9:16 → 168×300). Only ~10–20 KB.
  - Haven rule: use `thumbs.large` only for exact 16:9 landscape wallpapers
    (`width * 9 == height * 16`, where it is uncropped and sharper); use
    `thumbs.original` for everything else. Never stretch `large` into portrait
    cards.

## Search parameters

| Param | Values | Notes |
|---|---|---|
| `q` | text, `-tag`, `+tag1 +tag2`, `@user`, `id:123`, `type:png`, `like:<id>` | free text; empty = omit |
| `categories` | bitmask `100` general, `010` anime, `001` people, `111` all | always send |
| `purity` | `100` sfw, `110` sfw+sketchy, `111` all (needs key for nsfw) | always send |
| `sorting` | `date_added` (default), `relevance`, `random`, `views`, `favorites`, `toplist` | `relevance` needs `q` to be meaningful → fall back to `date_added` when `q` is empty |
| `order` | `desc` (default), `asc` | omit |
| `topRange` | `1d 3d 1w 1M 3M 6M 1y` | only with `sorting=toplist`; use `1M` |
| `atleast` | `WxH` (e.g. `2560x1440`) | minimum resolution (both dims ≥) |
| `resolutions` | comma list `3840x2160,2560x1440` | exact resolutions only |
| `ratios` | comma list `16x9,9x16` | supported: `16x9 16x10 21x9 32x9 4x3 5x4 3x2 1x1 9x16 10x16 9x21 9x32 3x4 4x5 2x3` |
| `colors` | **single** hex without `#` (e.g. `cc3333`) | comma list is not a thing; pick from the allowed palette below |
| `page` | 1..last_page | 24 results per page |
| `seed` | 6 alnum chars | for `sorting=random`; copy `meta.seed` into later pages |
| `apikey` | key | from `WALLHAVEN_API_KEY` env or `~/.config/haven/config.json` `api_key` |

Allowed `colors` values (from the API help page): `660000 990000 cc0000
cc3333 ea4c88 993399 663399 333399 0066cc 0099cc 66cccc 77cc33 669900 336600
666600 999900 cccc33 ffff00 ffcc33 ff9900 ff6600 cc6633 996633 663300 000000
999999 cccccc ffffff 424153`.

UI swatch set (12): `cc3333 ff9900 ffff00 77cc33 0099cc 0066cc 663399 ea4c88
996633 000000 999999 ffffff`.

## Response shape (search)

```json
{
  "data": [{
    "id": "49vjwx", "url": "https://wallhaven.cc/w/49vjwx", "short_url": "https://whvn.cc/49vjwx",
    "views": 8125, "favorites": 19, "source": "", "purity": "sfw", "category": "general",
    "dimension_x": 3840, "dimension_y": 2160, "resolution": "3840x2160", "ratio": "1.78",
    "file_size": 4561502, "file_type": "image/png", "created_at": "2015-09-18 18:42:52",
    "colors": ["#424153", "#999999", "#663399", "#abbcda", "#cccccc"],
    "path": "https://w.wallhaven.cc/full/49/wallhaven-49vjwx.png",
    "thumbs": {"large": "https://th.wallhaven.cc/lg/49/49vjwx.jpg", "original": "...", "small": "..."}
  }],
  "meta": {"current_page": 1, "last_page": 118, "per_page": 24, "total": 2819, "query": "mountains", "seed": null}
}
```

Search results have **no `tags`** and no `uploader`. Detail `/w/<id>` returns
the same fields plus `tags: [{id, name, alias, category_id, category, purity,
created_at}]`, `uploader: {username, group, avatar}`, and `colors` (typically
5 hex strings, sometimes more). Errors are `{"error": "..."}` (e.g. 429/401);
capture HTTP status too (`curl -w '\n%{http_code}'`).

## Monitor → query mapping (Haven)

Given effective display pixels `W×H`: ratio string = reduced `W:H` (e.g.
3840×2160 → `16x9`, 1440×2560 → `9x16`).

- Single display, AtLeast: `atleast=WxH&ratios=<ratio>`
- Single display, Exact: `resolutions=WxH`
- All displays, AtLeast: `ratios=<union of ratios>&atleast=<min W>x<min H>`
  (dimension-wise minimum across displays)
- All displays, Exact: `resolutions=<WxH per display, deduped in monitor order>`
- Any mode: no `atleast`/`resolutions`/`ratios`.

Live counts on this machine (HDMI-A-2 3840×2160 landscape, DP-4 raw 2560×1440
rotated 270° = **1440×2560 portrait**), purity=100:

| Query | Total |
|---|---|
| `atleast=3840x2160&ratios=16x9` | 45,669 |
| `resolutions=3840x2160` | ~? (large) |
| `atleast=1440x2560&ratios=9x16` | 2,435 |
| `resolutions=1440x2560` | 296 |
| `atleast=1440x2160&ratios=16x9,9x16` (All, AtLeast) | 48,147 |
| `resolutions=3840x2160,1440x2560` (All, Exact) | 33,066 |
| latest SFW, no filters | 507,027 |

## Thumbnail / image facts

- Thumbnails are JPEG (~15 KB); decode with `image.decode` and upload to the
  GPU as RGBA (`sh.upload_image`). `large` = 432×243 16:9 centre crop;
  `original` = format-preserving (max side 300). Verified 2026-12-27 with
  `w5wp8q` 1440×2560: lg 432×243 (cropped torso), orig 168×300 (full figure).
- `path` is the full-resolution file (JPEG or PNG, often 3–20 MB); download
  with `curl -fL --max-time 120 -o <dest> <path>`.
- A wallpaper's page to open in the browser is `url` (`https://wallhaven.cc/w/<id>`).
