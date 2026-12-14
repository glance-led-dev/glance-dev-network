"""GIF Studio, a local web GUI for drawing and assembling animated GIFs for Glance panels.

Sister tool to Glance Dev Studio (gdn/studio.py). A GIF targets the Scroll, the LED, or
both. A Scroll GIF is drawn twice, once at 384x32 (Scroll PRO) and once at 192x32 (Scroll),
because a 384 picture squashed to 192 looks wrong. An LED GIF is drawn at 64x32. Nothing is
auto-converted; "Copy from another size" is only a starting point you then touch up.

Draw frames pixel by pixel, or import PNG/GIF/JPEG/WebP files (an animated GIF is split
into frames). Every color is snapped to what the RGB565 panel can show, and a live budget
shows each version's frame count and compressed device size against the firmware limits.
Export writes one .gif per version plus a small manifest into the GIF's export/ folder.

Everything saves to a `gifs/` folder in your project, one folder per GIF.

    gdn gifstudio            open GIF Studio (http://127.0.0.1:8767)
"""
from __future__ import annotations

# Allow `python gdn/studio_gif.py` (no package) by re-entering through the CLI.
if __name__ == "__main__" and not __package__:
    import os as _os, sys as _sys
    _sys.path.insert(0, _os.path.dirname(_os.path.dirname(_os.path.abspath(__file__))))
    from gdn.cli import main as _main
    raise SystemExit(_main(["gifstudio", *_sys.argv[1:]]))

import base64
import io
import json
import re
import struct
import webbrowser
import zlib
from pathlib import Path

from flask import Flask, Response, jsonify, request

from .studio import _CSS
from .gifpack import CATEGORIES

WIDTHS = (384, 192, 64)
HEIGHT = 32
PORT = 8767

# Device rules, from the shipping firmware (Scroll STUDIO 6.00 / PRO 5.00, LED V2).
# A profile GIF downloads as merged.gz and is REJECTED (skipped, not truncated) when the
# compressed file is over 150,000 bytes. Frames up to 85 decode; 50 is our product limit.
MAX_FRAMES = 50
MAX_GZ = 150_000
WARN_GZ = 140_000
TARGETS = {"scroll": (384, 192), "led": (64,)}
LED_DELAY_MS = 100            # LED V2 ignores the GIF's timing and always waits 100 ms
DELAY_MIN, DELAY_MAX = 10, 1000
CYCLES_MIN, CYCLES_MAX = 1, 20
MAX_UPLOAD = 8 * 1024 * 1024

# RGB565 lookup: round each 8-bit channel to what the 5-6-5 panel can show, so the preview
# and the exported GIF display the same colors the hardware would (mirrors colors.quantize565).
_LUT_R = [(v & 0xF8) | ((v & 0xF8) >> 5) for v in range(256)]
_LUT_G = [(v & 0xFC) | ((v & 0xFC) >> 6) for v in range(256)]
_LUT_565 = _LUT_R + _LUT_G + _LUT_R          # R, G, B bands for Image.point


def _panelize(im):
    return im.convert("RGB").point(_LUT_565)


def _clamp(v, lo, hi):
    return max(lo, min(hi, v))


def _int(v, default):
    try:
        return int(v)
    except (TypeError, ValueError):
        return default


def _hex_rgb(s, default=(0, 0, 0)):
    s = (s or "").lstrip("#")
    try:
        return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))
    except (ValueError, IndexError):
        return default


def _slug(name):
    s = re.sub(r"[^a-z0-9]+", "-", (name or "").lower()).strip("-")
    return s or "my-gif"


def _find_gifs_root(start: Path) -> Path:
    """Find (or create) the project's gifs/ folder: reuse an existing gifs/, else put one
    next to the apps/ folder, else make one under the launch dir."""
    start = start.resolve()
    for d in [start, *start.parents]:
        if (d / "gifs").is_dir():
            return d / "gifs"
        if (d / "apps").is_dir():
            g = d / "gifs"; g.mkdir(exist_ok=True); return g
    (start / "gifs").mkdir(parents=True, exist_ok=True)
    return start / "gifs"


# ---------------------------------------------------------------------------
# Device size: the exact merged.gz the servers build (Scrolling/createGIF.php):
# pack('VVV', total_pixels, frame_count, width) + "ZLIB" + gzcompress(LE uint16 RGB565).
# ---------------------------------------------------------------------------
def _rgb565_le(im) -> bytes:
    from PIL import Image, ImageChops
    r, g, b = im.convert("RGB").split()
    hi = ImageChops.add(r.point(lambda v: v & 0xF8), g.point(lambda v: v >> 5))
    lo = ImageChops.add(g.point(lambda v: (v & 0x1C) << 3), b.point(lambda v: v >> 3))
    return Image.merge("LA", (lo, hi)).tobytes()      # lo, hi per pixel = little-endian


def _merged_gz_size(images, width) -> int:
    if not images:
        return 0
    data = b"".join(_rgb565_le(im) for im in images)
    header = struct.pack("<III", width * HEIGHT * len(images), len(images), width) + b"ZLIB"
    return len(header) + len(zlib.compress(data))   # gzcompress() default level == zlib's


# ---------------------------------------------------------------------------
# Project config (gif.json). v2 keeps one frame list per width:
#   {"version": 2, "name", "targets": ["scroll","led"], "background", "delay", "cycles",
#    "versions": {"384": {"frames": [{"file": "frames/384/f-0001.png"}]}, "192": ..., "64": ...}}
# A v1 project (one width, frames/ folder, fps + per-frame durations) is migrated on load.
# ---------------------------------------------------------------------------
def _widths_for(targets):
    out = []
    for t in ("scroll", "led"):
        if t in targets:
            out += list(TARGETS[t])
    return out


def _author(v) -> str:
    """Optional display name shown in the Glance app (blank = the submitter's GitHub name)."""
    return re.sub(r"[\x00-\x1f\x7f]", "", str(v or "")).strip()[:40]


def _category(v) -> str:
    """One of gifpack.CATEGORIES, or '' when not picked yet."""
    return v if v in CATEGORIES else ""


def _default_config(name, targets, author="", category=""):
    return {"version": 2, "name": name, "author": _author(author), "category": _category(category),
            "targets": list(targets), "background": "#000000",
            "delay": 100, "cycles": 3,
            "versions": {str(w): {"frames": []} for w in _widths_for(targets)}}


def _load_config(proj: Path):
    try:
        cfg = json.loads((proj / "gif.json").read_text(encoding="utf-8"))
    except Exception:  # noqa: BLE001
        cfg = {}
    if "versions" not in cfg:                      # v1 project
        w = _int(cfg.get("width"), 192)
        w = w if w in WIDTHS else 192
        fps = max(1, _int(cfg.get("fps"), 8))
        cfg = {"version": 2, "name": cfg.get("name") or proj.name,
               "targets": ["led"] if w == 64 else ["scroll"],
               "background": cfg.get("background") or "#000000",
               "delay": _clamp(round(1000 / fps), DELAY_MIN, DELAY_MAX), "cycles": 3,
               "versions": {str(w): {"frames": [{"file": "frames/" + f["file"]}
                                                for f in cfg.get("frames", []) if f.get("file")]}}}
    cfg.setdefault("name", proj.name)
    cfg["author"] = _author(cfg.get("author"))
    cfg["category"] = _category(cfg.get("category"))
    targets = [t for t in cfg.get("targets") or [] if t in TARGETS]
    cfg["targets"] = targets or ["scroll"]
    if not re.match(r"^#[0-9a-fA-F]{6}$", str(cfg.get("background") or "")):
        cfg["background"] = "#000000"
    cfg["delay"] = _clamp(_int(cfg.get("delay"), 100), DELAY_MIN, DELAY_MAX)
    cfg["cycles"] = _clamp(_int(cfg.get("cycles"), 3), CYCLES_MIN, CYCLES_MAX)
    cfg.setdefault("versions", {})
    for w in _widths_for(cfg["targets"]):
        cfg["versions"].setdefault(str(w), {"frames": []})
    return cfg


def _save_config(proj: Path, cfg):
    (proj / "gif.json").write_text(json.dumps(cfg, indent=2), encoding="utf-8", newline="\n")


def _frame_path(proj: Path, rel: str) -> Path:
    p = (proj / rel).resolve()
    if proj.resolve() not in p.parents:
        raise FileNotFoundError(rel)
    return p


def _new_frame_rel(proj: Path, width: int, stem="f") -> str:
    d = proj / "frames" / str(width)
    d.mkdir(parents=True, exist_ok=True)
    stem = re.sub(r"[^a-z0-9]+", "-", (stem or "f").lower()).strip("-")[:24] or "f"
    n = 1
    while (d / f"{stem}-{n:04d}.png").exists():
        n += 1
    return f"frames/{width}/{stem}-{n:04d}.png"


def _fit(im, width, bg, mode="fit"):
    """Return an RGB width x 32 image from `im`.

    fit:  shrink (never enlarge) to fit inside, centered on the background.
    crop: scale to cover, then crop the center (384 -> 192 keeps pixels 1:1).
    """
    from PIL import Image
    im = im.convert("RGBA")
    if im.size == (width, HEIGHT):
        out = Image.new("RGBA", im.size, _hex_rgb(bg) + (255,))
        out.alpha_composite(im)
        return _panelize(out)
    if mode == "crop":
        k = max(width / im.width, HEIGHT / im.height)
        nw, nh = max(1, round(im.width * k)), max(1, round(im.height * k))
        if (nw, nh) != im.size:
            im = im.resize((nw, nh), Image.LANCZOS if k < 1 else Image.NEAREST)
        left, top = (nw - width) // 2, (nh - HEIGHT) // 2
        im = im.crop((left, top, left + width, top + HEIGHT))
    else:
        k = min(width / im.width, HEIGHT / im.height)
        if k < 1:
            im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
    out = Image.new("RGBA", (width, HEIGHT), _hex_rgb(bg) + (255,))
    out.alpha_composite(im, ((width - im.width) // 2, (HEIGHT - im.height) // 2))
    return _panelize(out)


def _png_bytes(im) -> bytes:
    buf = io.BytesIO(); im.save(buf, "PNG")
    return buf.getvalue()


def _datauri(path: Path) -> str:
    from PIL import Image
    try:
        im = _panelize(Image.open(path))
    except Exception:  # noqa: BLE001
        return ""
    return "data:image/png;base64," + base64.b64encode(_png_bytes(im)).decode("ascii")


def _version_images(proj: Path, cfg, width):
    from PIL import Image
    out = []
    for f in cfg["versions"].get(str(width), {}).get("frames", []):
        try:
            p = _frame_path(proj, f["file"])
            im = _panelize(Image.open(p))
        except Exception:  # noqa: BLE001
            continue
        if im.size != (width, HEIGHT):
            im = _fit(im, width, cfg["background"])
        out.append(im)
    return out


def _report(proj: Path, cfg):
    """Per-version frames + device size, and the list of problems that block export."""
    versions, problems = {}, []
    if not str(cfg.get("name") or "").strip():
        problems.append("Give the GIF a name.")
    for w in _widths_for(cfg["targets"]):
        imgs = _version_images(proj, cfg, w)
        gz = _merged_gz_size(imgs, w)
        n = len(imgs)
        state = "empty" if n == 0 else ("over" if gz > MAX_GZ or n > MAX_FRAMES
                                        else ("warn" if gz > WARN_GZ else "ok"))
        versions[str(w)] = {"frames": n, "bytes": gz, "state": state}
        label = _label(w)
        if n == 0:
            problems.append(f"{label} has no frames yet.")
        if n > MAX_FRAMES:
            problems.append(f"{label} has {n} frames. The limit is {MAX_FRAMES}.")
        if gz > MAX_GZ:
            problems.append(f"{label} is {gz / 1000:.1f} KB on the device. The limit is "
                            f"{MAX_GZ / 1000:.0f} KB, so the device would skip it. Use fewer "
                            "frames, fewer colors, or bigger flat areas.")
    return versions, problems


# ---------------------------------------------------------------------------
# Import pipeline (ezgif-style): decode every file into frames once, then apply
# frame selection, crop, color adjustments, resize and fit for each target size.
# ---------------------------------------------------------------------------
MAX_STAGE_BYTES = 64 * 1024 * 1024
MAX_STAGE_FRAMES = 300
MAX_STAGE_PIXELS = 120_000_000          # all decoded frames together (RGBA)
_STAGED: dict = {}

_RESAMPLE = {"nearest": "NEAREST", "box": "BOX", "bilinear": "BILINEAR", "bicubic": "BICUBIC", "lanczos": "LANCZOS"}
_FIT_MODES = ("crop", "stretch", "fit", "original")


def _natural_key(name):
    return [int(t) if t.isdigit() else t.lower() for t in re.split(r"(\d+)", name)]


def _stage_decode(raws):
    """[(filename, bytes)] -> {"frames": [(RGBA image, duration_ms)], "info": {...}}.

    Files are taken in natural filename order (frame2 before frame10), so a folder of
    numbered frames lands in sequence. Animated GIF, WebP and APNG split into frames."""
    from PIL import Image
    frames, types, sizes, nbytes, pixels = [], [], [], 0, 0
    for name, raw in sorted(raws, key=lambda r: _natural_key(r[0])):
        try:
            src = Image.open(io.BytesIO(raw))
        except Exception:  # noqa: BLE001
            if len(raws) == 1:
                raise ValueError(f"{name} isn't an image GIF Studio can read.")
            continue                                   # a stray non-image in a folder
        n = getattr(src, "n_frames", 1)
        types.append((src.format or "image").upper()); sizes.append(src.size); nbytes += len(raw)
        for i in range(n):
            src.seek(i); src.load()
            dur = _int(src.info.get("duration"), 0) or 100
            fr = src.convert("RGBA").copy()
            pixels += fr.width * fr.height
            if len(frames) >= MAX_STAGE_FRAMES or pixels > MAX_STAGE_PIXELS:
                raise ValueError("That's too many frames to import at once. Trim the file first, "
                                 f"or import fewer images (up to {MAX_STAGE_FRAMES} frames).")
            frames.append((fr, dur))
    if not frames:
        raise ValueError("None of those files are images GIF Studio can read.")
    w, h = sizes[0]
    kinds = sorted(set(types))
    info = {"files": len(sizes), "frames": len(frames), "bytes": nbytes, "width": w, "height": h,
            "mixedSizes": len(set(sizes)) > 1, "type": ", ".join(kinds).lower(),
            "length": sum(d for _, d in frames) / 1000, "durations": [d for _, d in frames]}
    return {"frames": frames, "info": info}


def _import_opts(o):
    """Look settings that change every processed frame (crop, resize, adjust)."""
    def num(k, d, lo, hi):
        try:
            return _clamp(float(o.get(k, d)), lo, hi)
        except (TypeError, ValueError):
            return d
    return {"steps": _steps(o.get("steps")), "steady": _clamp(_int(o.get("steady"), 0), 0, 64), "fit": o.get("fit") if o.get("fit") in _FIT_MODES else "crop",
            "method": o.get("method") if o.get("method") in _RESAMPLE else "lanczos",
            "brightness": num("brightness", 100, 0, 300), "contrast": num("contrast", 100, 0, 300),
            "saturation": num("saturation", 100, 0, 300), "colors": _clamp(_int(o.get("colors"), 0), 0, 256)}


MAX_STEP_SIDE = 2000


def _steps(raw):
    """Crops and resizes in the order the person applied them, like ezgif:
    [{"t": "crop", "x", "y", "w", "h"} | {"t": "resize", "w", "h", "method"?}]"""
    out = []
    for st in (raw or [])[:20]:
        if not isinstance(st, dict):
            continue
        if st.get("t") == "crop":
            c = {k: max(0, _int(st.get(k), 0)) for k in ("x", "y", "w", "h")}
            if c["w"] >= 1 and c["h"] >= 1:
                out.append(dict(c, t="crop"))
        elif st.get("t") == "resize":
            w, h = _int(st.get("w"), 0), _int(st.get("h"), 0)
            if w >= 1 and h >= 1:
                out.append({"t": "resize", "w": min(w, MAX_STEP_SIDE), "h": min(h, MAX_STEP_SIDE),
                            "method": st.get("method") if st.get("method") in _RESAMPLE else "lanczos"})
    return out


def _apply_steps(im, steps):
    from PIL import Image
    for st in steps:
        if st["t"] == "crop":
            x0, y0 = min(st["x"], im.width - 1), min(st["y"], im.height - 1)
            im = im.crop((x0, y0, min(im.width, x0 + st["w"]), min(im.height, y0 + st["h"])))
        else:
            im = im.resize((st["w"], st["h"]), getattr(Image.Resampling, _RESAMPLE[st["method"]]))
    return im


def _seq(raw, n):
    """The frame order to import: a list of source frame indexes (skips, copies, reverse
    and ping-pong already applied by the page)."""
    out = [i for i in (_int(x, -1) for x in (raw or [])) if 0 <= i < n]
    return out


def _rendered(st, opts, width, bg):
    """Every source frame processed for `width`, cached until the look settings change.
    "steady" works across the frame order, so it's applied later by _steady()."""
    opts = {k: v for k, v in opts.items() if k != "steady"}
    key = json.dumps([width, bg, opts], sort_keys=True)
    if st.get("cache_key") != key:
        st["cache"] = [_process(fr, opts, width, bg) for fr, _ in st["frames"]]
        st["cache_key"] = key
    return st["cache"]


def _process(im, opts, width, bg):
    """One staged RGBA frame -> a panel-ready RGB width x 32 frame."""
    from PIL import Image, ImageEnhance
    rs = getattr(Image.Resampling, _RESAMPLE[opts["method"]])
    im = _apply_steps(im, opts["steps"])
    if opts["brightness"] != 100 or opts["contrast"] != 100 or opts["saturation"] != 100:
        alpha = im.getchannel("A")
        rgb = im.convert("RGB")
        if opts["brightness"] != 100:
            rgb = ImageEnhance.Brightness(rgb).enhance(opts["brightness"] / 100)
        if opts["contrast"] != 100:
            rgb = ImageEnhance.Contrast(rgb).enhance(opts["contrast"] / 100)
        if opts["saturation"] != 100:
            rgb = ImageEnhance.Color(rgb).enhance(opts["saturation"] / 100)
        im = rgb.convert("RGBA"); im.putalpha(alpha)
    W, H = width, HEIGHT
    mode = opts["fit"]
    if mode == "stretch":
        im = im.resize((W, H), rs)
    elif mode == "crop":
        k = max(W / im.width, H / im.height)
        nw, nh = max(W, round(im.width * k)), max(H, round(im.height * k))
        im = im.resize((nw, nh), rs)
        l, t = (nw - W) // 2, (nh - H) // 2
        im = im.crop((l, t, l + W, t + H))
    elif mode == "fit":
        k = min(W / im.width, H / im.height)
        im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), rs)
    out = Image.new("RGBA", (W, H), _hex_rgb(bg) + (255,))
    if im.width > W or im.height > H:                  # "original": center, crop overflow
        l, t = max(0, (im.width - W) // 2), max(0, (im.height - H) // 2)
        im = im.crop((l, t, l + min(W, im.width), t + min(H, im.height)))
    out.alpha_composite(im, ((W - im.width) // 2, (H - im.height) // 2))
    rgb = out.convert("RGB")
    if opts["colors"]:
        rgb = rgb.quantize(colors=opts["colors"], method=Image.Quantize.MEDIANCUT,
                           dither=Image.Dither.NONE).convert("RGB")
    return _panelize(rgb)


def _steady(images, thr):
    """Lossy shrink for photos and video: a pixel that changed less than `thr` (0-255 per
    channel) since the previous frame keeps its old value. Repeated bytes compress far better."""
    if thr <= 0 or len(images) < 2:
        return images
    from PIL import Image, ImageChops
    lut = [255 if v <= thr else 0 for v in range(256)]
    out = [images[0]]
    for im in images[1:]:
        r, g, b = ImageChops.difference(out[-1], im).split()
        mask = ImageChops.lighter(ImageChops.lighter(r, g), b).point(lut)
        out.append(Image.composite(out[-1], im, mask))
    return out


# Shrink to fit: tried in order, gentlest first -> (max colors, steady, keep every k-th frame).
_SHRINK_PLAN = [(0, 0, 1), (128, 0, 1), (64, 0, 1), (64, 6, 1), (48, 10, 1), (64, 6, 2), (48, 10, 2),
                (32, 10, 2), (32, 16, 2), (32, 12, 3), (24, 16, 3), (24, 20, 4), (16, 24, 5), (16, 28, 6)]


def _label(w):
    return {384: "Scroll PRO (384x32)", 192: "Scroll (192x32)", 64: "LED (64x32)"}.get(w, f"{w}x32")


def create_server(gifs_root: Path, mounted: bool = False):
    """The GIF Studio app. mounted=True when it runs inside Glance Dev Studio at /gif
    (the "Apps | GIFs" switch); standalone `gdn gifstudio` serves it at /."""
    server = Flask(__name__)
    base = gifs_root
    base.mkdir(parents=True, exist_ok=True)

    @server.after_request
    def _no_cache(resp):
        resp.headers["Cache-Control"] = "no-store, must-revalidate"
        return resp

    def _projects():
        out = []
        for p in sorted(base.iterdir()):
            if (p / "gif.json").exists():
                cfg = _load_config(p)
                out.append({"slug": p.name, "name": cfg["name"], "targets": cfg["targets"]})
        return out

    def _resolve():
        name = request.args.get("gif", "")
        p = (base / name).resolve()
        if not name or p.parent != base.resolve() or not (p / "gif.json").exists():
            raise FileNotFoundError(name)
        return p

    def _width_arg(cfg, raw):
        w = _int(raw, 0)
        if w not in _widths_for(cfg["targets"]):
            raise ValueError("That size isn't part of this GIF.")
        return w

    @server.get("/")
    def home():
        html = (_GIF_HTML.replace("__CSS__", _CSS + _GIF_CSS).replace("__JS__", _GIF_JS)
                .replace("__RULES__", json.dumps({
                    "maxFrames": MAX_FRAMES, "maxGz": MAX_GZ, "warnGz": WARN_GZ,
                    "ledDelay": LED_DELAY_MS, "delayMin": DELAY_MIN, "delayMax": DELAY_MAX,
                    "cyclesMin": CYCLES_MIN, "cyclesMax": CYCLES_MAX,
                    "categories": [[k, v] for k, v in CATEGORIES.items()]}))
                .replace("__BASE__", json.dumps(request.script_root or ""))
                .replace("__MOUNTED__", "true" if mounted else "false"))
        return Response(html, mimetype="text/html")

    @server.get("/gifs.json")
    def gifs_list():
        return jsonify({"ok": True, "gifs": _projects()})

    @server.post("/new")
    def new_gif():
        data = request.get_json(force=True, silent=True) or {}
        name = str(data.get("name", "")).strip()[:60]
        if not name:
            return jsonify({"ok": False, "error": "Give your GIF a name first."})
        targets = [t for t in data.get("targets") or [] if t in TARGETS]
        if not targets:
            return jsonify({"ok": False, "error": "Pick Scroll, LED, or both."})
        category = _category(data.get("category"))
        if not category:
            return jsonify({"ok": False, "error": "Pick a category, so people can find it in the Glance app."})
        slug = _slug(name)
        proj = base / slug
        if proj.exists():
            return jsonify({"ok": False, "error": f"A GIF named {slug!r} already exists."})
        proj.mkdir(parents=True)
        _save_config(proj, _default_config(name, targets, data.get("author"), category))
        return jsonify({"ok": True, "gif": slug})

    @server.get("/project.json")
    def project_json():
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "error": "That GIF isn't here anymore."})
        cfg = _load_config(proj)
        versions = {}
        for w in _widths_for(cfg["targets"]):
            frames = []
            for f in cfg["versions"][str(w)]["frames"]:
                try:
                    uri = _datauri(_frame_path(proj, f["file"]))
                except FileNotFoundError:
                    uri = ""
                if uri:
                    frames.append({"file": f["file"], "dataUri": uri})
            versions[str(w)] = frames
        return jsonify({"ok": True, "gif": {
            "slug": proj.name, "name": cfg["name"], "author": cfg["author"], "category": cfg["category"],
            "targets": cfg["targets"],
            "background": cfg["background"], "delay": cfg["delay"], "cycles": cfg["cycles"]},
            "versions": versions})

    @server.post("/frame-save")
    def frame_save():
        """Overwrite one drawn frame (PNG data URL from the editor)."""
        from PIL import Image
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "error": "Open a GIF first."})
        cfg = _load_config(proj)
        data = request.get_json(force=True, silent=True) or {}
        try:
            w = _width_arg(cfg, data.get("w"))
        except ValueError as e:
            return jsonify({"ok": False, "error": str(e)})
        frames = cfg["versions"][str(w)]["frames"]
        if not any(f["file"] == data.get("file") for f in frames):
            return jsonify({"ok": False, "error": "That frame isn't in this GIF anymore."})
        png = str(data.get("png") or "")
        try:
            raw = base64.b64decode(png.split(",", 1)[1])
            im = Image.open(io.BytesIO(raw)); im.load()
        except Exception:  # noqa: BLE001
            return jsonify({"ok": False, "error": "The frame didn't arrive in one piece."})
        _frame_path(proj, data["file"]).write_bytes(_png_bytes(_fit(im, w, cfg["background"])))
        return jsonify({"ok": True})

    # ---- Import: stage the files once, preview with settings, then commit ----------
    @server.post("/stage")
    def stage():
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "error": "Open or create a GIF first."})
        files = request.files.getlist("file")
        if not files:
            return jsonify({"ok": False, "error": "No file arrived."})
        raws = []
        total = 0
        for f in files:
            raw = f.read(MAX_UPLOAD + 1)
            if len(raw) > MAX_UPLOAD:
                return jsonify({"ok": False, "error": f"{f.filename} is over 8 MB. Use a smaller file."})
            total += len(raw)
            if total > MAX_STAGE_BYTES:
                return jsonify({"ok": False, "error": "That's more than 64 MB of images at once. Import fewer."})
            raws.append((Path(f.filename or "image").name, raw))
        try:
            st = _stage_decode(raws)
        except ValueError as e:
            return jsonify({"ok": False, "error": str(e)})
        token = base64.urlsafe_b64encode(struct.pack("<d", __import__("time").time())).decode().rstrip("=")
        _STAGED.clear()                      # one import at a time; frees the last one's memory
        _STAGED[token] = st
        return jsonify({"ok": True, "token": token, "info": st["info"], "gif": proj.name})

    def _staged():
        st = _STAGED.get(str((request.get_json(force=True, silent=True) or {}).get("token", "")))
        if not st:
            raise KeyError("That import expired. Choose the files again.")
        return st

    @server.post("/stage-source")
    def stage_source():
        """One frame with the applied crop/resize steps (the "Before" picture), optionally
        plus one more step (the Resize tab's "After")."""
        try:
            st = _staged()
        except KeyError as e:
            return jsonify({"ok": False, "error": e.args[0]})
        data = request.get_json(force=True, silent=True) or {}
        i = _clamp(_int(data.get("frame"), 0), 0, len(st["frames"]) - 1)
        im = _apply_steps(st["frames"][i][0], _steps(data.get("steps")))
        return jsonify({"ok": True, "w": im.width, "h": im.height,
                        "dataUri": "data:image/png;base64," + base64.b64encode(_png_bytes(im)).decode("ascii")})

    @server.post("/stage-anim")
    def stage_anim():
        """Every frame with the applied crop/resize steps, so the Crop and Resize tabs can
        play the picture like the GIF. Big animations come back scaled down (factor "scale");
        the picture's real size is w×h."""
        try:
            st = _staged()
        except KeyError as e:
            return jsonify({"ok": False, "error": e.args[0]})
        from PIL import Image
        data = request.get_json(force=True, silent=True) or {}
        steps = _steps(data.get("steps"))
        frames = [_apply_steps(im, steps) for im, _ in st["frames"]]
        w, h = frames[0].size
        budget = 30_000_000                       # pixels across all frames sent to the page
        k = min(1.0, (budget / max(1, w * h * len(frames))) ** 0.5, 900 / max(w, h))
        out = []
        for im in frames:
            if k < 1:
                im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.BILINEAR)
            buf = io.BytesIO(); im.save(buf, "WEBP", quality=90, method=0)
            out.append("data:image/webp;base64," + base64.b64encode(buf.getvalue()).decode("ascii"))
        return jsonify({"ok": True, "w": w, "h": h, "scale": k, "frames": out,
                        "durations": [d for _, d in st["frames"]]})

    @server.post("/stage-render")
    def stage_render():
        """Processed frames for one size (when the look changed) + the device size of the order."""
        try:
            proj = _resolve(); st = _staged()
        except (FileNotFoundError, KeyError) as e:
            return jsonify({"ok": False, "error": e.args[0] if isinstance(e, KeyError) else "Open a GIF first."})
        cfg = _load_config(proj)
        data = request.get_json(force=True, silent=True) or {}
        try:
            w = _width_arg(cfg, data.get("w"))
        except ValueError as e:
            return jsonify({"ok": False, "error": str(e)})
        imgs = _rendered(st, _import_opts(data.get("opts") or {}), w, cfg["background"])
        seq = _seq(data.get("seq"), len(imgs))
        existing = [] if data.get("replace") else _version_images(proj, cfg, w)
        room = max(0, MAX_FRAMES - len(existing))
        opts = _import_opts(data.get("opts") or {})
        take = _steady([imgs[i] for i in seq[:room]], opts["steady"])
        uri = lambda im: "data:image/png;base64," + base64.b64encode(_png_bytes(im)).decode("ascii")
        out = {"ok": True, "bytes": _merged_gz_size(existing + take, w), "existing": len(existing),
               "fits": len(take), "over": max(0, len(seq) - room)}
        if data.get("frames"):
            out["frames"] = [uri(im) for im in imgs]
        if opts["steady"]:                    # what actually plays depends on the order
            out["seqFrames"] = [uri(im) for im in take]
        return jsonify(out)

    @server.post("/stage-shrink")
    def stage_shrink():
        """Find the gentlest settings that fit the device. `seqs[k-1]` is the frame order
        when only every k-th kept frame stays (the page builds them)."""
        try:
            proj = _resolve(); st = _staged()
        except (FileNotFoundError, KeyError) as e:
            return jsonify({"ok": False, "error": e.args[0] if isinstance(e, KeyError) else "Open a GIF first."})
        cfg = _load_config(proj)
        data = request.get_json(force=True, silent=True) or {}
        try:
            w = _width_arg(cfg, data.get("w"))
        except ValueError as e:
            return jsonify({"ok": False, "error": str(e)})
        base_opts = _import_opts(data.get("opts") or {})
        n = len(st["frames"])
        seqs = [_seq(x, n) for x in (data.get("seqs") or [])][:6]
        existing = [] if data.get("replace") else _version_images(proj, cfg, w)
        room = MAX_FRAMES - len(existing)
        cur = base_opts["colors"] or 256
        tried = set()
        for colors, steady, k in _SHRINK_PLAN:
            colors = min(colors or 256, cur)
            steady = max(steady, base_opts["steady"])
            if k > len(seqs) or not seqs[k - 1] or (colors, steady, k) in tried:
                continue
            tried.add((colors, steady, k))
            seq = seqs[k - 1]
            if len(seq) > room:
                continue
            o = dict(base_opts, colors=0 if colors >= 256 else colors, steady=steady)
            imgs = _rendered(st, o, w, cfg["background"])
            size = _merged_gz_size(existing + _steady([imgs[i] for i in seq], steady), w)
            if size <= WARN_GZ:
                return jsonify({"ok": True, "colors": o["colors"], "steady": steady, "k": k, "bytes": size})
        return jsonify({"ok": False, "error": "Even the strongest shrink is too big. Crop a smaller area, or skip more frames."})

    @server.post("/stage-commit")
    def stage_commit():
        try:
            proj = _resolve(); st = _staged()
        except (FileNotFoundError, KeyError) as e:
            return jsonify({"ok": False, "error": e.args[0] if isinstance(e, KeyError) else "Open a GIF first."})
        cfg = _load_config(proj)
        data = request.get_json(force=True, silent=True) or {}
        try:
            w = _width_arg(cfg, data.get("w"))
        except ValueError as e:
            return jsonify({"ok": False, "error": str(e)})
        imgs = _rendered(st, _import_opts(data.get("opts") or {}), w, cfg["background"])
        seq = _seq(data.get("seq"), len(imgs))
        if not seq:
            return jsonify({"ok": False, "error": "Every frame is skipped. Turn some back on in the Frames tab."})
        frames = cfg["versions"][str(w)]["frames"]
        if data.get("replace"):
            frames.clear()
        opts = _import_opts(data.get("opts") or {})
        take = _steady([imgs[i] for i in seq[:max(0, MAX_FRAMES - len(frames))]], opts["steady"])
        n = 0
        for im in take:
            rel = _new_frame_rel(proj, w, "import")
            _frame_path(proj, rel).write_bytes(_png_bytes(im))
            frames.append({"file": rel}); n += 1
        if data.get("delay"):
            cfg["delay"] = _clamp(_int(data["delay"], cfg["delay"]), DELAY_MIN, DELAY_MAX)
        _save_config(proj, cfg)
        left = len(seq) - n
        msg = f"Added {n} frame{'s' if n != 1 else ''} to {_label(w)}."
        if left:
            msg += f" {left} didn't fit: a version holds at most {MAX_FRAMES} frames."
        return jsonify({"ok": True, "added": n, "dropped": left, "message": msg})

    @server.post("/stage-cancel")
    def stage_cancel():
        _STAGED.clear()
        return jsonify({"ok": True})

    @server.post("/frame-op")
    def frame_op():
        from PIL import Image
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "error": "Open a GIF first."})
        cfg = _load_config(proj)
        data = request.get_json(force=True, silent=True) or {}
        try:
            w = _width_arg(cfg, data.get("w"))
        except ValueError as e:
            return jsonify({"ok": False, "error": str(e)})
        fr = cfg["versions"][str(w)]["frames"]
        op = data.get("op"); i = _int(data.get("index"), -1)
        if op in ("blank", "duplicate") and len(fr) >= MAX_FRAMES:
            return jsonify({"ok": False, "error": f"A version holds at most {MAX_FRAMES} frames."})
        at = len(fr) if not (0 <= i < len(fr)) else i + 1
        if op == "blank":
            rel = _new_frame_rel(proj, w)
            im = Image.new("RGB", (w, HEIGHT), _hex_rgb(cfg["background"]))
            _frame_path(proj, rel).write_bytes(_png_bytes(_panelize(im)))
            fr.insert(at, {"file": rel})
        elif 0 <= i < len(fr):
            if op == "delete":
                fr.pop(i)
            elif op == "duplicate":
                rel = _new_frame_rel(proj, w)
                _frame_path(proj, rel).write_bytes(_frame_path(proj, fr[i]["file"]).read_bytes())
                fr.insert(i + 1, {"file": rel}); at = i + 1
            elif op == "move":
                to = _clamp(_int(data.get("to"), i), 0, len(fr) - 1)
                fr.insert(to, fr.pop(i)); at = to
            else:
                return jsonify({"ok": False, "error": "Nothing to do."})
        else:
            return jsonify({"ok": False, "error": "Nothing to do."})
        _save_config(proj, cfg)
        return jsonify({"ok": True, "index": min(at, len(fr) - 1)})

    @server.post("/copy-version")
    def copy_version():
        """Replace one size's frames with another size's, cropped or fitted. A starting point."""
        from PIL import Image
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "error": "Open a GIF first."})
        cfg = _load_config(proj)
        data = request.get_json(force=True, silent=True) or {}
        try:
            src_w = _width_arg(cfg, data.get("from")); dst_w = _width_arg(cfg, data.get("to"))
        except ValueError as e:
            return jsonify({"ok": False, "error": str(e)})
        if src_w == dst_w:
            return jsonify({"ok": False, "error": "Pick a different size to copy from."})
        mode = "crop" if data.get("mode") == "crop" else "fit"
        src = cfg["versions"][str(src_w)]["frames"]
        if not src:
            return jsonify({"ok": False, "error": f"{_label(src_w)} has no frames to copy."})
        new = []
        for f in src:
            im = Image.open(_frame_path(proj, f["file"]))
            rel = _new_frame_rel(proj, dst_w)
            _frame_path(proj, rel).write_bytes(_png_bytes(_fit(im, dst_w, cfg["background"], mode)))
            new.append({"file": rel})
        cfg["versions"][str(dst_w)]["frames"] = new
        _save_config(proj, cfg)
        return jsonify({"ok": True, "frames": len(new)})

    @server.post("/save")
    def save_meta():
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "error": "Open a GIF first."})
        cfg = _load_config(proj)
        data = request.get_json(force=True, silent=True) or {}
        if "name" in data and str(data["name"] or "").strip():
            cfg["name"] = str(data["name"]).strip()[:60]
        if "author" in data:
            cfg["author"] = _author(data["author"])
        if "category" in data:
            if data["category"] not in CATEGORIES:
                return jsonify({"ok": False, "error": "Pick one of the categories."})
            cfg["category"] = data["category"]
        if "delay" in data:
            cfg["delay"] = _clamp(_int(data["delay"], 100), DELAY_MIN, DELAY_MAX)
        if "cycles" in data:
            cfg["cycles"] = _clamp(_int(data["cycles"], 3), CYCLES_MIN, CYCLES_MAX)
        if "background" in data and re.match(r"^#[0-9a-fA-F]{6}$", str(data["background"] or "")):
            cfg["background"] = data["background"]
        if "targets" in data:
            t = [x for x in data["targets"] or [] if x in TARGETS]
            if not t:
                return jsonify({"ok": False, "error": "Keep at least one of Scroll or LED."})
            cfg["targets"] = t          # frames of an unticked size are kept, just hidden
        _save_config(proj, _load_config_from(cfg, proj))
        return jsonify({"ok": True})

    def _load_config_from(cfg, proj):
        for w in _widths_for(cfg["targets"]):
            cfg["versions"].setdefault(str(w), {"frames": []})
        return cfg

    @server.get("/budget")
    def budget():
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "error": "Open a GIF first."})
        versions, problems = _report(proj, _load_config(proj))
        return jsonify({"ok": True, "versions": versions, "problems": problems})

    @server.post("/export")
    def export_gif():
        from PIL import Image
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "error": "Open a GIF first."})
        cfg = _load_config(proj)
        versions, problems = _report(proj, cfg)
        if problems:
            return jsonify({"ok": False, "problems": problems, "versions": versions})
        out_dir = proj / "export"
        out_dir.mkdir(exist_ok=True)
        for old in out_dir.glob("*"):
            if old.is_file():
                old.unlink()
        files, manifest = [], {"name": cfg["name"], "slug": proj.name, "targets": cfg["targets"],
                               "delay_ms": cfg["delay"], "cycles": cfg["cycles"], "versions": {}}
        for w in _widths_for(cfg["targets"]):
            imgs = _version_images(proj, cfg, w)
            ms = LED_DELAY_MS if w == 64 else cfg["delay"]
            pal = [im.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
                   for im in imgs]
            name = f"{proj.name}_{w}.gif"
            pal[0].save(out_dir / name, save_all=True, append_images=pal[1:],
                        duration=[ms] * len(pal), loop=0, disposal=2, optimize=False)
            manifest["versions"][str(w)] = {"file": name, "frames": len(imgs),
                                            "device_bytes": versions[str(w)]["bytes"]}
            files.append({"name": name, "label": _label(w), "frames": len(imgs),
                          "bytes": versions[str(w)]["bytes"]})
        (out_dir / "gif.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8", newline="\n")
        return jsonify({"ok": True, "folder": str(out_dir), "files": files})

    @server.get("/file")
    def export_file():
        try:
            proj = _resolve()
        except FileNotFoundError:
            return ("not found", 404)
        name = request.args.get("name", "")
        f = (proj / "export" / name)
        if "/" in name or "\\" in name or not name.endswith(".gif") or not f.is_file():
            return ("not found", 404)
        return Response(f.read_bytes(), mimetype="image/gif",
                        headers={"Content-Disposition": f'attachment; filename="{name}"'})

    def _package(proj, cfg, dest_root):
        """Build the clean submission folder and run the exact check CI runs on it."""
        from . import gifpack
        slug = re.sub(r"-+$", "", proj.name[:gifpack.SLUG_MAX]) or "my-gif"
        frames = {w: _version_images(proj, cfg, w) for w in _widths_for(cfg["targets"])}
        pkg = dest_root / slug
        gifpack.write_package(cfg, frames, slug, pkg)
        errors, info = gifpack.check_gif(pkg)
        return slug, pkg, errors

    @server.post("/check")
    def check_gif():
        import tempfile, shutil
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "problems": ["Open a GIF first."]})
        cfg = _load_config(proj)
        _versions, problems = _report(proj, cfg)
        if problems:
            return jsonify({"ok": False, "problems": problems})
        tmp = Path(tempfile.mkdtemp(prefix="gdn-gifcheck-"))
        try:
            slug, _pkg, errors = _package(proj, cfg, tmp)
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
        return jsonify({"ok": not errors, "problems": errors, "slug": slug})

    @server.post("/submit")
    def submit_gif():
        # Same flow as an app's Validate & Submit (gdn/submit.py): fork if needed, push
        # gifs/<slug>/ on its own branch, open the pull request. The modal got their OK.
        import tempfile, shutil
        from .submit import submit_gif_via_fork, SubmitError, _repo_root
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "message": "Open a GIF first."})
        cfg = _load_config(proj)
        _versions, problems = _report(proj, cfg)
        if problems:
            return jsonify({"ok": False, "message": "Fix this first", "problems": problems})
        tmp = Path(tempfile.mkdtemp(prefix="gdn-gifsubmit-"))
        try:
            slug, pkg, errors = _package(proj, cfg, tmp)
            if errors:
                return jsonify({"ok": False, "message": "Fix this first", "problems": errors})
            info = submit_gif_via_fork(pkg, _repo_root(proj), slug)
        except SubmitError as e:
            msg = str(e)
            return jsonify({"ok": False, "message": msg.split("\n", 1)[0], "problems": [msg]})
        except Exception as e:  # noqa: BLE001
            return jsonify({"ok": False, "message": f"Couldn't publish: {e}"})
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
        try:
            webbrowser.open(info["pr_url"])
        except Exception:  # noqa: BLE001
            pass
        return jsonify({"ok": True, "pr_url": info["pr_url"], "fork": info["fork"],
                        "message": "Your pull request is open."})

    return server


def serve(start_dir=".", host="127.0.0.1", port: int = PORT, open_browser: bool = True):
    import socket
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as probe:
        probe.settimeout(0.3)
        if probe.connect_ex((host, port)) == 0:
            raise SystemExit(
                f"GIF Studio already appears to be running at http://{host}:{port}/\n"
                "Open that in your browser, or stop the other one (Ctrl+C in its terminal).")
    gifs_root = _find_gifs_root(Path(start_dir))
    server = create_server(gifs_root)
    url = f"http://{host}:{port}/"
    print(f"GIF Studio: {url}   (saving to {gifs_root})   (Ctrl+C to stop)")
    if open_browser:
        try:
            webbrowser.open(url)
        except Exception:  # noqa: BLE001
            pass
    server.run(host=host, port=port, debug=False, use_reloader=False, threaded=True)


# ============================================================================
# The page (CSS / HTML / JS).
# ============================================================================
_GIF_CSS = r"""
body { overflow: hidden; }
.gs-main { flex: 1; min-height: 0; display: flex; flex-direction: column; }
.gs-hidden { display: none !important; }
.dim { color: var(--dim); }
.mono { font-family: 'JetBrains Mono', ui-monospace, monospace; }

/* header */
#gifpick { min-width: 200px; }
.pubsteps { margin: 0 0 10px; padding-left: 20px; color: var(--muted); font-size: 13px; line-height: 1.7; }
.pubsteps b { color: var(--text); }
.pubagree { display: flex; gap: 8px; align-items: flex-start; font-size: 12.5px; color: var(--muted); margin: 12px 0 4px; cursor: pointer; }
.pubagree input { accent-color: var(--green); margin-top: 2px; }
.gs-modal button:disabled { opacity: .4; cursor: not-allowed; }
.pubok { color: var(--green); }
.pubok a { color: var(--green); }
.gs-name { font-weight: 700; font-size: 14px; }

/* welcome */
.gs-welcome { flex: 1; overflow: auto; display: flex; justify-content: center; padding: 40px 20px; }
.gs-wcol { width: 640px; max-width: 100%; }
.gs-wcol h1 { font-size: 26px; margin: 0 0 6px; letter-spacing: -.4px; }
.gs-wcol .lead { color: var(--muted); margin: 0 0 22px; font-size: 14px; }
.gs-card { background: var(--surface); border: 1px solid var(--border); border-radius: 12px; padding: 18px; }
.gs-card + .gs-card { margin-top: 14px; }
.gs-card h3 { margin: 0 0 10px; font-size: 13px; text-transform: uppercase; letter-spacing: .8px; color: var(--muted); }
.gs-field { display: block; margin-bottom: 14px; }
.gs-field > span { display: block; font-size: 12px; color: var(--muted); margin-bottom: 5px; }
.gs-input { width: 100%; padding: 9px 11px; border-radius: 8px; background: var(--surface2);
  border: 1px solid var(--border2); color: var(--text); font: inherit; }
.gs-input:focus { outline: none; border-color: rgba(43,255,110,.6); }
.gs-targets { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
.gs-target { display: flex; gap: 10px; align-items: flex-start; padding: 12px; border-radius: 10px;
  border: 1px solid var(--border2); background: var(--surface2); cursor: pointer; }
.gs-target input { accent-color: var(--green); margin-top: 3px; }
.gs-target b { display: block; }
.gs-target small { color: var(--dim); font-size: 11.5px; line-height: 1.4; }
.gs-target.on { border-color: rgba(43,255,110,.55); background: rgba(0,255,0,.05); }
.gs-err { color: var(--red); font-size: 12px; min-height: 16px; margin: 8px 0 0; }
.gs-rules { margin: 0; padding-left: 18px; color: var(--muted); font-size: 12.5px; line-height: 1.8; }
.gs-rules b { color: var(--text); }
.gs-open { display: flex; flex-wrap: wrap; gap: 8px; }

/* workspace */
.gs-work { flex: 1; min-height: 0; display: grid; grid-template-columns: 52px minmax(0, 1fr) 300px;
  grid-template-rows: auto minmax(0, 1fr) auto; }
.gs-tabs { grid-column: 1 / 4; display: flex; align-items: center; gap: 6px; padding: 8px 14px;
  border-bottom: 1px solid var(--border); background: #0b0e0d; flex-wrap: wrap; }
.gs-tab { display: flex; align-items: center; gap: 8px; padding: 6px 12px; border-radius: 8px;
  border: 1px solid transparent; color: var(--muted); cursor: pointer; background: none; font-weight: 600; }
.gs-tab:hover { color: var(--text); background: rgba(255,255,255,.03); }
.gs-tab.active { background: var(--surface); border-color: var(--border2); color: var(--text); }
.gs-tab .sz { font: 600 11px 'JetBrains Mono', monospace; color: var(--dim); }
.pip { width: 8px; height: 8px; border-radius: 50%; background: var(--dim); flex: 0 0 auto; }
.pip.ok { background: var(--green-soft); } .pip.warn { background: #ffc857; }
.pip.over { background: #ff6b6b; } .pip.empty { background: #3a4540; }

.gs-tools { grid-row: 2 / 4; grid-column: 1; border-right: 1px solid var(--border); background: #0b0e0d;
  display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 10px 0; overflow-y: auto; }
.tool { width: 36px; height: 36px; padding: 0; display: grid; place-items: center; border-radius: 8px;
  background: transparent; border: 1px solid transparent; color: var(--muted); }
.tool svg { width: 18px; height: 18px; }
.tool:hover { color: var(--text); background: rgba(255,255,255,.04); }
.tool.on { color: var(--green-dark); background: var(--green); }
.tool-sep { width: 26px; height: 1px; background: var(--border2); margin: 6px 0; }
.swatch-main { width: 34px; height: 34px; border-radius: 8px; border: 2px solid var(--border2); cursor: pointer; padding: 0; }
.bsize { width: 36px; padding: 3px 0; font: 700 11px 'JetBrains Mono', monospace; background: transparent;
  color: var(--muted); border: 1px solid transparent; border-radius: 6px; }
.bsize.on { border-color: rgba(43,255,110,.55); color: var(--green-soft); }

.gs-canvasarea { grid-row: 2; grid-column: 2; min-width: 0; min-height: 0; display: flex; flex-direction: column; }
.gs-cbar { display: flex; align-items: center; gap: 12px; padding: 8px 14px; border-bottom: 1px solid var(--border);
  font-size: 12px; color: var(--muted); flex-wrap: wrap; }
.gs-cbar .toggle { font-size: 12px; }
.gs-cbar input[type=checkbox] { accent-color: var(--green); }
.gs-cwrap { flex: 1; min-height: 0; min-width: 0; overflow: auto; display: flex; align-items: center; justify-content: safe center;
  padding: 20px; background:
  radial-gradient(circle at 50% 40%, rgba(0,255,0,.035), transparent 60%), var(--surface2); }
#edbox { position: relative; flex: 0 0 auto; margin: auto; }
#hov { position: absolute; pointer-events: none; display: none; box-shadow: 0 0 0 1px #000, inset 0 0 0 1px #fff; }
#gsed.pan, .gs-cwrap.pan { cursor: grab; } #gsed.panning, .gs-cwrap.panning { cursor: grabbing; }
#gsed { display: block; image-rendering: pixelated; cursor: crosshair; box-shadow: 0 0 0 1px var(--border2), 0 20px 50px rgba(0,0,0,.5);
  touch-action: none; flex: 0 0 auto; }
.gs-empty { text-align: center; color: var(--muted); }
.gs-empty b { display: block; color: var(--text); font-size: 15px; margin-bottom: 6px; }
.gs-empty span { display: block; max-width: 560px; margin: 0 auto; line-height: 1.5; }
.gs-empty a { color: var(--green-soft); }
.gs-empty .row { display: flex; gap: 8px; justify-content: center; margin-top: 14px; flex-wrap: wrap; }

.gs-side { grid-row: 2 / 4; grid-column: 3; border-left: 1px solid var(--border); overflow-y: auto;
  background: #0b0e0d; }
.gs-sec { padding: 14px 16px; border-bottom: 1px solid var(--border); }
.gs-sec h4 { margin: 0 0 10px; font-size: 11px; text-transform: uppercase; letter-spacing: .9px; color: var(--muted);
  display: flex; align-items: center; gap: 8px; }
.gs-sec h4 .spacer { flex: 1; }
.palette { display: grid; grid-template-columns: repeat(8, 1fr); gap: 5px; }
.palette button { aspect-ratio: 1; padding: 0; border-radius: 5px; border: 1px solid rgba(255,255,255,.12); }
.palette button.on { outline: 2px solid var(--green-soft); outline-offset: 1px; }
.colrow { display: flex; align-items: center; gap: 8px; margin-top: 10px; }
.colrow input[type=color] { width: 36px; height: 28px; border: 1px solid var(--border2); border-radius: 6px;
  background: none; padding: 0; cursor: pointer; }
.colrow .hex { font: 600 12px 'JetBrains Mono', monospace; color: var(--muted); }
#pv { display: block; margin: 0 auto; background: #000; border-radius: 6px; max-width: 100%; }
.pvbar { display: flex; align-items: center; gap: 8px; margin-top: 10px; font-size: 12px; color: var(--muted); }
.kv { display: grid; grid-template-columns: 1fr auto; gap: 6px 10px; align-items: center; font-size: 12.5px; }
.kv input[type=number] { width: 84px; padding: 5px 8px; border-radius: 7px; background: var(--surface2);
  border: 1px solid var(--border2); color: var(--text); font: inherit; }
.kv select { width: 140px; padding: 5px 8px; border-radius: 7px; background: var(--surface2); border: 1px solid var(--border2); color: var(--text); font: inherit; }
.kv select.need, .gs-input.need { border-color: var(--amber, #f5a524); }
.kv input[type=text] { width: 140px; padding: 5px 8px; border-radius: 7px; background: var(--surface2); border: 1px solid var(--border2); color: var(--text); font: inherit; }
.kv input[type=color] { width: 44px; height: 28px; border: 1px solid var(--border2); border-radius: 6px; background: none; padding: 0; }
.note { font-size: 11.5px; color: var(--dim); margin: 8px 0 0; line-height: 1.45; }
.bud { margin-bottom: 12px; }
.bud:last-child { margin-bottom: 0; }
.bud-top { display: flex; justify-content: space-between; font-size: 12px; margin-bottom: 4px; }
.bud-top b { font-weight: 600; }
.bud-top span { font: 600 11px 'JetBrains Mono', monospace; color: var(--muted); }
.bar { height: 6px; border-radius: 99px; background: #1a2320; overflow: hidden; }
.bar i { display: block; height: 100%; border-radius: 99px; background: var(--green-soft); transition: width .25s; }
.bar i.warn { background: #ffc857; } .bar i.over { background: #ff6b6b; }
.bud-sub { font-size: 11px; color: var(--dim); margin-top: 3px; }

.gs-strip { grid-row: 3; grid-column: 2; border-top: 1px solid var(--border); background: #0b0e0d; min-width: 0; }
.gs-stripbar { display: flex; align-items: center; gap: 8px; padding: 8px 14px 0; flex-wrap: wrap; }
.gs-stripbar b { font-size: 12px; }
.frames { display: flex; gap: 8px; overflow-x: auto; padding: 10px 14px 12px; align-items: flex-end; min-height: 74px; }
.fthumb { position: relative; flex: 0 0 auto; padding: 0; border: 2px solid transparent; border-radius: 6px;
  background: #000; cursor: pointer; overflow: hidden; }
.fthumb canvas { display: block; image-rendering: pixelated; }
.fthumb .fn { position: absolute; left: 3px; bottom: 1px; font: 700 10px 'JetBrains Mono', monospace;
  color: #fff; text-shadow: 0 1px 2px #000, 0 0 2px #000; }
.fthumb.sel { border-color: var(--green); }
.fthumb.dragover { border-color: #ffc857; }
.addframe { flex: 0 0 auto; align-self: stretch; min-width: 54px; border: 1px dashed var(--border2);
  background: transparent; color: var(--muted); border-radius: 6px; font-size: 18px; }
.addframe:hover { color: var(--green-soft); border-color: rgba(43,255,110,.5); }

/* modal + drop overlay */
.gs-mbg { position: fixed; inset: 0; background: rgba(0,0,0,.6); display: grid; place-items: center; z-index: 100; }
.gs-modal { width: 460px; max-width: 92vw; max-height: 88vh; overflow: auto; background: var(--surface);
  border: 1px solid var(--border2); border-radius: 14px; padding: 20px; box-shadow: 0 30px 80px rgba(0,0,0,.6); }
.gs-modal h2 { margin: 0 0 6px; font-size: 17px; }
.gs-modal p { color: var(--muted); font-size: 12.5px; margin: 0 0 14px; }
.gs-modal ul { margin: 0 0 14px; padding-left: 18px; font-size: 13px; line-height: 1.7; }
.gs-modal .btns { display: flex; justify-content: flex-end; gap: 8px; margin-top: 16px; }
.gs-modal select { width: 100%; max-width: none; }
.dlrow { display: flex; align-items: center; justify-content: space-between; gap: 10px; padding: 8px 0;
  border-bottom: 1px solid var(--border); font-size: 12.5px; }
.dlrow a { color: var(--green-soft); }
.gs-drop { position: fixed; inset: 0; z-index: 90; display: grid; place-items: center; pointer-events: none;
  background: rgba(0,20,6,.75); border: 3px dashed var(--green-soft); font-size: 20px; font-weight: 800; color: var(--green-soft); }
/* import */
.seg.step { display: inline-flex; align-items: center; gap: 7px; padding: 6px 12px; }
.seg.step small { font-size: 10.5px; color: var(--dim); font-weight: 500; }
.seg.step.need small { color: #ff8f7a; } .seg.step.has small { color: var(--green-soft); }
.stepn { display: inline-grid; place-items: center; width: 18px; height: 18px; border-radius: 50%; font: 700 10.5px 'JetBrains Mono', monospace;
  background: #2a352e; color: var(--text); }
.seg.step.has .stepn { background: var(--green); color: var(--green-dark); }
.steparrow { color: var(--dim); font-size: 16px; }
.imp-warn { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; margin-top: 10px; padding: 10px 12px; border-radius: 8px;
  background: rgba(255,200,87,.08); border: 1px solid rgba(255,200,87,.45); font-size: 12.5px; color: var(--muted); }
.imp-warn b { color: #ffc857; } .imp-warn .spacer { flex: 1; }
.imp-next .needs { color: var(--text); }
.gs-modal.imp { width: 1180px; max-width: 97vw; height: 92vh; max-height: 92vh; display: flex; flex-direction: column; padding: 16px 18px; overflow: hidden; }
.imp-head { display: flex; align-items: baseline; gap: 14px; flex-wrap: wrap; }
.imp-head h2 { margin: 0; } .imp-head .spacer { flex: 1; }
.imp-target { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; font-size: 12.5px; color: var(--muted); margin: 10px 0 0; }
.seg { padding: 5px 11px; border-radius: 7px; background: var(--surface2); border: 1px solid var(--border2); color: var(--muted); font-size: 12px; }
.seg.on { background: var(--green-dark); border-color: rgba(43,255,110,.6); color: var(--green-soft); }
.segs { display: inline-flex; gap: 4px; }
.imp-tabs { display: flex; gap: 2px; margin-top: 12px; border-bottom: 1px solid var(--border2); }
.imp-tabs button { background: none; border: 0; border-bottom: 2px solid transparent; border-radius: 0; color: var(--muted); padding: 8px 16px; font-size: 13px; }
.imp-tabs button.on { color: var(--text); border-bottom-color: var(--green); }
.imp-tabs .mono { font-size: 11px; color: var(--dim); margin-left: 4px; }
.imp-pane { flex: 1; min-height: 0; overflow: auto; padding: 14px 2px; display: flex; flex-direction: column; }
.imp-foot { display: flex; align-items: center; gap: 16px; border-top: 1px solid var(--border2); padding-top: 12px; flex-wrap: wrap; }
.imp-out { flex: 1; min-width: 260px; display: flex; align-items: center; gap: 14px; flex-wrap: wrap; }
#i-out { background: #000; border-radius: 4px; image-rendering: pixelated; max-width: 100%; box-shadow: 0 0 0 1px var(--border2); }
#i-stats { font-size: 11.5px; line-height: 1.6; }
#i-stats .ok { color: var(--green-soft); } #i-stats .warn { color: #ffc857; } #i-stats .over { color: #ff6b6b; }
.imp-actions { display: flex; align-items: center; gap: 14px; flex-wrap: wrap; }
.imp-actions .toggle input, .imp-pane .toggle input { accent-color: var(--green); }
.crop-tools { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; font-size: 12px; }
.crop-tools .spacer { flex: 1; } .crop-tools input[type=range] { vertical-align: middle; accent-color: var(--green); }
.crop-stage { flex: 1; min-height: 220px; margin: 10px 0; display: grid; place-items: center; border-radius: 8px; border: 1px solid var(--border2);
  background: repeating-conic-gradient(#151b18 0 25%, #0f1412 0 50%) 0 0 / 16px 16px; overflow: hidden; }
#c-in { touch-action: none; cursor: crosshair; }
.ba-stage canvas { position: absolute; }
.crop-num { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; font-size: 12px; color: var(--muted); }
.crop-num input, .fr-row input[type=number] { width: 70px; padding: 4px 7px; border-radius: 6px; background: var(--surface2);
  border: 1px solid var(--border2); color: var(--text); font: inherit; font-size: 12px; }
.warnc { color: #ffc857; font-weight: 600; }
.okc { color: var(--green-soft); font-weight: 600; }
.crop-fit { font-size: 12.5px; color: var(--text); margin-top: 8px; display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.crop-fit select { width: auto; padding: 4px 8px; border-radius: 6px; background: var(--surface2); border: 1px solid rgba(43,255,110,.5); color: var(--text); font: inherit; }
.hist { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; font-size: 12.5px; margin-bottom: 10px; min-height: 28px; }
.hist .spacer { flex: 1; } .hist b { color: var(--green-soft); font-weight: 600; }
.imp-pane > * { flex-shrink: 0; }
.ba-h { font-size: 12px; margin: 4px 0 6px; display: flex; gap: 8px; align-items: center; }
.ba-stage { position: relative; margin-bottom: 10px; display: grid; place-items: center; border-radius: 8px; border: 1px solid var(--border2);
  background: repeating-conic-gradient(#151b18 0 25%, #0f1412 0 50%) 0 0 / 16px 16px; overflow: hidden; }
.ba-empty { color: var(--dim); font-size: 12.5px; }
.gs-modal.imp.fin { height: auto; }
.gs-modal.imp.fin .imp-foot, .gs-modal.imp.fin #i-tabs { display: none; }
.fin-pv { display: flex; flex-direction: column; gap: 12px; margin: 16px 0 6px; }
.fin-pv span { display: block; font-size: 12px; color: var(--muted); margin-bottom: 5px; }
.fin-pv canvas { background: #000; border-radius: 4px; image-rendering: pixelated; max-width: 100%; box-shadow: 0 0 0 1px var(--border2); display: block; }
.imp-pane button:disabled { opacity: .4; cursor: not-allowed; }
.out-wait { margin: 14px 0 4px; padding: 12px; border: 1px dashed var(--border2); border-radius: 8px; text-align: center; }
.crop-num button.accent, .rs-ctl button.accent { padding: 6px 18px; }
.rs-ctl { display: flex; align-items: center; gap: 16px; flex-wrap: wrap; font-size: 12.5px; }
.rs-ctl select { padding: 4px 8px; border-radius: 6px; background: var(--surface2); border: 1px solid var(--border2); color: var(--text); font: inherit; width: auto; }
.rs-final { margin-top: 8px; border-top: 1px dashed var(--border2); padding-top: 8px; }
.note.final { color: var(--muted); } .note.final b { color: var(--text); }
.radios.row { display: grid; grid-template-columns: repeat(4, 1fr); gap: 8px; }
@media (max-width: 860px) { .radios.row { grid-template-columns: 1fr; } }
.chain { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; font-size: 12px; margin-bottom: 12px; padding-bottom: 12px; border-bottom: 1px dashed var(--border2); }
.chain .arrow { color: var(--dim); } .chain .spacer { flex: 1; }
.chain-step { padding: 4px 10px; border-radius: 6px; background: var(--surface2); border: 1px solid var(--border2); color: var(--text); font: 600 12px 'JetBrains Mono', monospace; }
.chain-step.on { border-color: rgba(43,255,110,.6); color: var(--green-soft); }
.chain-step.plain { color: var(--muted); } .chain-step.end { background: var(--green-dark); color: var(--green-soft); border-color: rgba(43,255,110,.4); }
button.chain-step { cursor: pointer; }
.order-bar { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; font-size: 12px; margin-bottom: 12px; padding-bottom: 12px; border-bottom: 1px dashed var(--border2); }
.tabn { display: inline-grid; place-items: center; width: 16px; height: 16px; margin-right: 6px; border-radius: 50%; background: var(--surface2); font: 700 10px 'JetBrains Mono', monospace; }
.imp-tabs button.on .tabn { background: var(--green); color: var(--green-dark); }
.imp-outhead { width: 100%; font-size: 11.5px; color: var(--muted); }
.pre-row { display: flex; align-items: center; gap: 6px; font-size: 12px; color: var(--muted); margin: 6px 0; }
.pre-row input { width: 74px; padding: 4px 7px; border-radius: 6px; background: var(--surface2); border: 1px solid var(--border2); color: var(--text); font: inherit; font-size: 12px; }
.pre-btns { display: flex; gap: 6px; flex-wrap: wrap; margin: 8px 0; }
.linkb { background: none; border: 0; padding: 0; color: var(--green-soft); text-decoration: underline; font-size: 11.5px; cursor: pointer; }
.rs-grid { display: grid; grid-template-columns: 230px 1fr 1fr; gap: 22px; }
.rs-grid h5, .adj h5 { margin: 0 0 8px; font-size: 11px; text-transform: uppercase; letter-spacing: .8px; color: var(--muted); }
.rs-grid .big { font-size: 22px; margin: 0 0 6px; color: var(--green-soft); }
.radios { display: flex; flex-direction: column; gap: 6px; } .radios.dimmed { opacity: .45; }
.radio { display: grid; grid-template-columns: 18px 1fr; column-gap: 8px; padding: 8px 10px; border-radius: 8px; border: 1px solid var(--border2);
  background: var(--surface2); cursor: pointer; font-size: 12.5px; }
.radio input { grid-row: 1 / 3; accent-color: var(--green); margin-top: 3px; }
.radio span { color: var(--dim); font-size: 11.5px; } .radio.on { border-color: rgba(43,255,110,.55); }
.note.hl { color: #ffc857; }
.fr-tools { display: flex; flex-direction: column; gap: 8px; margin-bottom: 12px; }
.fr-row { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; font-size: 12.5px; }
.fr-row .sep { width: 1px; height: 20px; background: var(--border2); margin: 0 6px; }
.skipb, .enb { padding: 4px 10px; font-size: 12px; border-radius: 6px; color: #fff; }
.skipb { background: #b5523f; } .skipb:hover { background: #cc604b; }
.enb { background: #3d5591; } .enb:hover { background: #4a65a8; }
.fr-grid { display: grid; gap: 8px; }
.fr-card { background: var(--surface2); border: 1px solid var(--border); border-radius: 8px; padding: 6px; display: flex; flex-direction: column; align-items: center; gap: 6px; }
.fr-card img, .fr-ph { image-rendering: pixelated; background: #000; aspect-ratio: auto; border-radius: 3px; }
.fr-ph { height: 16px; }
.fr-card.off img { opacity: .25; filter: grayscale(1); } .fr-card.off .fr-num { color: #ff6b6b; }
.fr-num { align-self: flex-start; font: 700 11px 'JetBrains Mono', monospace; color: var(--muted); }
.fr-num em { color: var(--green-soft); font-style: normal; }
.fr-btns { display: flex; gap: 5px; }
.adj { max-width: 520px; display: flex; flex-direction: column; gap: 10px; }
.imp-sl { display: grid; grid-template-columns: 96px 1fr 48px; align-items: center; gap: 10px; font-size: 12.5px; }
.imp-sl input { accent-color: var(--green); } .imp-sl em { font: normal 600 11px 'JetBrains Mono', monospace; color: var(--muted); text-align: right; }
.imp-sl select { max-width: none; }
.imp-next { padding: 30px; text-align: left; max-width: 620px; } .imp-next b { font-size: 15px; } .imp-next p { color: var(--muted); }
.imp-pick { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
.imp-big { display: flex; flex-direction: column; align-items: flex-start; gap: 4px; padding: 16px; text-align: left; white-space: normal;
  background: var(--surface2); border: 1px solid var(--border2); color: var(--text); border-radius: 10px; }
.imp-big:hover { border-color: rgba(43,255,110,.55); }
.imp-big span { font-weight: 500; font-size: 11.5px; color: var(--dim); }
@media (max-width: 860px) { .rs-grid { grid-template-columns: 1fr; } }
.kbdhelp { font-size: 11.5px; color: var(--dim); line-height: 1.9; }
.kbdhelp kbd { margin: 0 2px 0 0; }
"""

_ICONS = {
    "pencil": '<path d="M4 20l4-1 11-11-3-3L5 16l-1 4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/>',
    "eraser": '<path d="M8 20h12M4 15l9-9 6 6-7 7H8l-4-4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/>',
    "fill": '<path d="M5 12l7-7 7 7-7 7-7-7zM19 15s2 2.5 2 4a2 2 0 01-4 0c0-1.5 2-4 2-4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/>',
    "line": '<path d="M5 19L19 5" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"/>',
    "rect": '<rect x="4" y="6" width="16" height="12" fill="none" stroke="currentColor" stroke-width="2"/>',
    "picker": '<path d="M14 4l6 6-2 2-1-1-8 8H6v-3l8-8-1-1 1-3zM6 18l-2 2" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/>',
    "move": '<path d="M12 3v18M3 12h18M12 3l-3 3M12 3l3 3M12 21l-3-3M12 21l3-3M3 12l3-3M3 12l3 3M21 12l-3-3M21 12l-3 3" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>',
}


def _tool_btn(key, title):
    return (f'<button class="tool" data-tool="{key}" title="{title}">'
            f'<svg viewBox="0 0 24 24">{_ICONS[key]}</svg></button>')


_GIF_HTML = """<!doctype html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>GIF Studio</title><style>__CSS__</style></head><body>
<header>
  <span class="brand"><span class="dot"></span> <span id="brandtxt">GIF Studio</span></span>
  <span class="modesw" id="modesw" hidden><a href="../">Apps</a><a class="on">GIFs</a></span>
  <select id="gifpick" title="Open a GIF"><option value="">Open a GIF&hellip;</option></select>
  <button class="ghost" id="newbtn">+ New GIF</button>
  <span class="spacer"></span>
  <span class="status" id="status">Ready</span>
  <button class="ghost" id="exportbtn" disabled title="Check the GIF, then save .gif files to your computer">Check &amp; export</button>
  <button class="accent" id="submitbtn" disabled title="Check the GIF, then open a pull request to add it to the Glance GIF catalog">Validate &amp; Submit</button>
</header>

<div class="gs-main">
  <!-- Welcome: shown until a GIF is open -->
  <section class="gs-welcome" id="welcome">
    <div class="gs-wcol">
      <h1>Make a GIF for your Glance</h1>
      <p class="lead">Draw it pixel by pixel or import your own frames, preview it the way the panel shows it, then export.</p>
      <div class="gs-card">
        <h3>New GIF</h3>
        <label class="gs-field"><span>Name</span>
          <input class="gs-input" id="w-name" placeholder="e.g. Rocket Launch" maxlength="60"></label>
        <label class="gs-field"><span>Category <span class="dim">(where it shows up in the Glance app)</span></span>
          <select class="gs-input" id="w-cat"></select></label>
        <label class="gs-field"><span>Author <span class="dim">(optional, shown in the Glance app; blank uses your GitHub name)</span></span>
          <input class="gs-input" id="w-author" placeholder="e.g. your name" maxlength="40"></label>
        <div class="gs-field"><span>Made for</span>
          <div class="gs-targets">
            <label class="gs-target on" data-t="scroll"><input type="checkbox" value="scroll" checked>
              <div><b>Scroll</b><small>Two versions: 384&times;32 for Scroll PRO and 192&times;32 for Scroll.</small></div></label>
            <label class="gs-target" data-t="led"><input type="checkbox" value="led">
              <div><b>LED</b><small>One version at 64&times;32.</small></div></label>
          </div>
        </div>
        <button class="accent" id="w-create">Create GIF</button>
        <p class="gs-err" id="w-err"></p>
      </div>
      <div class="gs-card" id="w-opencard" hidden>
        <h3>Your GIFs</h3>
        <div class="gs-open" id="w-open"></div>
      </div>
      <div class="gs-card">
        <h3>Device limits</h3>
        <ul class="gs-rules">
          <li>Up to <b>50 frames</b> per version.</li>
          <li>Each version must be <b>150 KB or less</b> once converted for the device, or the device skips it. The budget meter tracks this live.</li>
          <li>Scroll plays every frame for the same time, 10 to 1000 ms. <b>LED always plays at 10 frames per second.</b></li>
          <li>Colors are shown the way the panel shows them. Flat colors and fewer frames keep the size down.</li>
        </ul>
      </div>
    </div>
  </section>

  <!-- Workspace -->
  <section class="gs-work gs-hidden" id="work">
    <div class="gs-tabs" id="tabs"></div>

    <nav class="gs-tools" id="tools">
      __TOOLS__
      <div class="tool-sep"></div>
      <button class="bsize on" data-size="1" title="Brush 1 px">1px</button>
      <button class="bsize" data-size="2" title="Brush 2 px">2px</button>
      <button class="bsize" data-size="3" title="Brush 3 px">3px</button>
      <button class="bsize" data-size="4" title="Brush 4 px">4px</button>
      <button class="bsize" data-size="6" title="Brush 6 px">6px</button>
      <div class="tool-sep"></div>
      <button class="tool" id="undo" title="Undo (Ctrl+Z)"><svg viewBox="0 0 24 24"><path d="M9 14L4 9l5-5M4 9h10a6 6 0 010 12h-3" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
      <button class="tool" id="redo" title="Redo (Ctrl+Shift+Z)"><svg viewBox="0 0 24 24"><path d="M15 14l5-5-5-5M20 9H10a6 6 0 000 12h3" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
    </nav>

    <div class="gs-canvasarea">
      <div class="gs-cbar">
        <button class="ghost small" id="edplay" title="Step through the frames, like holding the right arrow (P)">&#9654; Play</button>
        <span id="frameinfo" class="mono">&ndash;</span>
        <span class="spacer" style="flex:1"></span>
        <label class="toggle"><input type="checkbox" id="opt-grid" checked> Grid</label>
        <label class="toggle" title="Show the previous frame faintly while you draw"><input type="checkbox" id="opt-onion"> Onion skin</label>
        <button class="ghost small" id="zoomout" title="Zoom out">&minus;</button>
        <span id="zoomlbl" class="mono">100%</span>
        <button class="ghost small" id="zoomin" title="Zoom in">+</button>
        <button class="ghost small" id="zoomfit" title="Fit (Ctrl/Cmd 0)">Fit</button>
        <span id="coords" class="mono dim" style="min-width:52px;text-align:right">&nbsp;</span>
      </div>
      <div class="gs-cwrap" id="cwrap">
        <div id="edbox"><canvas id="gsed" width="10" height="10"></canvas><div id="hov"></div></div>
        <div class="gs-empty gs-hidden" id="vempty">
          <b id="vempty-title">This version has no frames yet</b>
          <span>Start drawing on a blank frame, import images, or copy another size as a starting point. Making an animation from scratch? We recommend building it in an animation app like Adobe After Effects, Aseprite, or the free <a href="https://www.piskelapp.com" target="_blank" rel="noopener">Piskel</a>, then importing the finished GIF here.</span>
          <div class="row">
            <button class="accent" id="e-blank">+ Blank frame</button>
            <button class="ghost" id="e-import">Import images</button>
            <button class="ghost" id="e-copy" hidden>Copy from another size</button>
          </div>
        </div>
      </div>
    </div>

    <aside class="gs-side">
      <div class="gs-sec">
        <h4>Device preview <span class="spacer"></span><button class="ghost small" id="pvplay">Pause</button></h4>
        <canvas id="pv" width="10" height="10"></canvas>
        <div class="pvbar"><span id="pvinfo" class="mono">&ndash;</span></div>
      </div>
      <div class="gs-sec">
        <h4>Color</h4>
        <div class="palette" id="palette"></div>
        <div class="colrow"><input type="color" id="colpick" value="#00ff00"><span class="hex" id="colhex">#00FF00</span>
          <span class="dim" style="font-size:11px">snapped to panel colors</span></div>
      </div>
      <div class="gs-sec">
        <h4>Budget</h4>
        <div id="budget"><span class="dim">&ndash;</span></div>
      </div>
      <div class="gs-sec">
        <h4>Settings</h4>
        <div class="kv">
          <label for="s-cat">Category</label><select id="s-cat"></select>
          <label for="s-author">Author</label><input type="text" id="s-author" maxlength="40" placeholder="Your GitHub name">
          <label for="s-delay">Scroll frame time (ms)</label><input type="number" id="s-delay" min="10" max="1000" step="10">
          <label for="s-cycles">Plays per turn</label><input type="number" id="s-cycles" min="1" max="20">
          <label for="s-bg">Background</label><input type="color" id="s-bg" value="#000000">
        </div>
        <p class="note" id="s-note"></p>
        <div class="gs-field" style="margin:12px 0 0"><span style="font-size:12px;color:var(--muted)">Made for</span>
          <label class="toggle"><input type="checkbox" id="s-scroll"> Scroll (384 + 192)</label>&nbsp;&nbsp;
          <label class="toggle"><input type="checkbox" id="s-led"> LED (64)</label>
        </div>
      </div>
      <div class="gs-sec">
        <h4>Shortcuts</h4>
        <div class="kbdhelp">
          <kbd>B</kbd> pencil <kbd>E</kbd> eraser <kbd>G</kbd> fill <kbd>L</kbd> line <kbd>R</kbd> box
          <kbd>I</kbd> pick color <kbd>M</kbd> move <kbd>[</kbd><kbd>]</kbd> brush size<br>
          <kbd>Alt</kbd>-click pick color <kbd>Shift</kbd>-click straight line <kbd>Right</kbd>-click paints background<br>
          <kbd>Ctrl/Cmd</kbd> + scroll or pinch to zoom <kbd>Space</kbd>-drag to move around<br>
          <kbd>&larr;</kbd><kbd>&rarr;</kbd> frames <kbd>P</kbd> play frames <kbd>N</kbd> new frame <kbd>D</kbd> duplicate
          <kbd>Del</kbd> delete frame <kbd>Space</kbd> pause preview<br>
          <kbd>Ctrl Z</kbd> undo <kbd>Ctrl Shift Z</kbd> redo
        </div>
      </div>
    </aside>

    <div class="gs-strip">
      <div class="gs-stripbar">
        <b>Frames</b><span class="dim" id="fcount"></span>
        <span class="spacer" style="flex:1"></span>
        <button class="ghost small" id="f-dup">Duplicate</button>
        <button class="ghost small" id="f-del">Delete</button>
        <button class="ghost small" id="f-import">Import images</button>
        <button class="ghost small" id="f-copy">Copy from another size</button>
      </div>
      <div class="frames" id="frames"></div>
    </div>
  </section>
</div>

<input type="file" id="filein" accept="image/png,image/apng,image/gif,image/jpeg,image/webp,image/bmp,.apng" multiple hidden>
<input type="file" id="dirin" webkitdirectory multiple hidden>
<div class="gs-drop gs-hidden" id="drop">Drop images to add frames</div>
<div class="gs-mbg gs-hidden" id="mbg"><div class="gs-modal" id="modal"></div></div>
<script>const RULES = __RULES__; const BASE = __BASE__; const MOUNTED = __MOUNTED__;</script>
<script>__JS__</script>
</body></html>""".replace("__TOOLS__", "\n      ".join([
    _tool_btn("pencil", "Pencil (B)"), _tool_btn("eraser", "Eraser (E)"),
    _tool_btn("fill", "Fill (G)"), _tool_btn("line", "Line (L)"),
    _tool_btn("rect", "Box (R)"), _tool_btn("picker", "Pick a color (I)"),
    _tool_btn("move", "Move the whole frame (M)"),
]))

_GIF_JS = r"""
'use strict';
const $ = (id) => document.getElementById(id);
const LABEL = {384: 'Scroll PRO', 192: 'Scroll', 64: 'LED'};
const PALETTE = ['#FFFFFF','#FF0000','#FF6A00','#FFC800','#FFFF00','#7DFF00','#00FF00','#00FF9C',
                 '#00FFFF','#0096FF','#0028FF','#7C00FF','#D200FF','#FF00B4','#FF6F9C','#C8A078',
                 '#804000','#7D0000','#006400','#00507D','#30004D','#808080','#404040','#000000'];

const S = {
  slug: null, meta: null, versions: {}, widths: [], w: null, cur: 0,
  tool: 'pencil', color: '#00FF00', size: 1, zoom: 0, grid: true, onion: false,
  undo: {}, redo: {}, budget: null, playing: true, dirty: new Set(),
};

// ---------- helpers ----------------------------------------------------------
function status(msg, kind) { const el = $('status'); el.textContent = msg; el.className = 'status' + (kind ? ' ' + kind : ''); }
async function api(path, body, method) {
  const url = BASE + path + (path.includes('?') ? '&' : '?') + 'gif=' + encodeURIComponent(S.slug || '');
  const opt = body instanceof FormData ? {method: 'POST', body}
            : body !== undefined ? {method: method || 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify(body)}
            : {};
  try { const r = await fetch(url, opt); return await r.json(); }
  catch (e) { return {ok: false, error: 'GIF Studio stopped responding. Is it still running?'}; }
}
const ch5 = (v) => (v & 0xF8) | ((v & 0xF8) >> 5);
const ch6 = (v) => (v & 0xFC) | ((v & 0xFC) >> 6);
function hexToRgb(h) { h = h.replace('#', ''); return [parseInt(h.slice(0,2),16), parseInt(h.slice(2,4),16), parseInt(h.slice(4,6),16)]; }
function snapRgb(rgb) { return [ch5(rgb[0]), ch6(rgb[1]), ch5(rgb[2])]; }
function rgbToHex(rgb) { return '#' + rgb.map(v => v.toString(16).padStart(2, '0')).join('').toUpperCase(); }
function snapHex(h) { return rgbToHex(snapRgb(hexToRgb(h))); }
function kb(n) { return (n / 1000).toFixed(1) + ' KB'; }
function esc(s) { return String(s).replace(/[&<>"]/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c])); }
function frameMs(w) { return w === 64 ? RULES.ledDelay : S.meta.delay; }
function frames() { return S.versions[S.w] || []; }
function curFrame() { return frames()[S.cur]; }

function loadImageData(uri, w) {
  return new Promise((res) => {
    const img = new Image();
    img.onload = () => { const c = document.createElement('canvas'); c.width = w; c.height = 32;
      const x = c.getContext('2d'); x.drawImage(img, 0, 0, w, 32); res(x.getImageData(0, 0, w, 32)); };
    img.onerror = () => res(new ImageData(w, 32));
    img.src = uri;
  });
}
function toCanvas(id) { const c = document.createElement('canvas'); c.width = id.width; c.height = id.height;
  c.getContext('2d').putImageData(id, 0, 0); return c; }

// ---------- modal ------------------------------------------------------------
function modal(html) { $('modal').innerHTML = html; $('mbg').classList.remove('gs-hidden'); }
function closeModal() { $('mbg').classList.add('gs-hidden'); $('modal').classList.remove('imp', 'fin', 'pic');
  clearTimeout(IMP.playT); clearTimeout(IMP.renderT);
  if (IMP.token) { api('/stage-cancel', {token: IMP.token}); IMP.token = null; } }
// A click outside closes small dialogs, but never the import screen (too easy to lose its settings).
$('mbg').addEventListener('click', (e) => { if (e.target === $('mbg') && !$('modal').classList.contains('imp')) closeModal(); });

// ---------- project list / welcome ------------------------------------------
async function refreshList() {
  const r = await (await fetch(BASE + '/gifs.json')).json();
  const sel = $('gifpick');
  sel.innerHTML = '<option value="">Open a GIF&hellip;</option>' + r.gifs.map(g =>
    `<option value="${esc(g.slug)}">${esc(g.name)}</option>`).join('');
  sel.value = S.slug || '';
  $('w-opencard').hidden = !r.gifs.length;
  $('w-open').innerHTML = r.gifs.map(g => `<button class="ghost" data-open="${esc(g.slug)}">${esc(g.name)}
    <span class="dim" style="font-weight:500">&middot; ${g.targets.map(t => t === 'led' ? 'LED' : 'Scroll').join(' + ')}</span></button>`).join('');
}
$('w-open').addEventListener('click', (e) => { const b = e.target.closest('[data-open]'); if (b) openGif(b.dataset.open); });
$('gifpick').addEventListener('change', (e) => { if (e.target.value) openGif(e.target.value); });
document.querySelectorAll('.gs-target').forEach(l => l.addEventListener('change', () =>
  l.classList.toggle('on', l.querySelector('input').checked)));

function catOptions(sel) {
  return '<option value="">Pick a category…</option>' + RULES.categories.map(([k, v]) =>
    `<option value="${k}"${k === sel ? ' selected' : ''}>${esc(v)}</option>`).join('');
}
function lastAuthor() { try { return localStorage.getItem('gs-author') || ''; } catch (e) { return ''; } }
function rememberAuthor(a) { try { localStorage.setItem('gs-author', a); } catch (e) {} }
async function createGif(name, targets, errEl, author, category) {
  errEl.textContent = '';
  author = (author || '').trim(); rememberAuthor(author);
  const r = await (await fetch(BASE + '/new', {method: 'POST', headers: {'Content-Type': 'application/json'},
    body: JSON.stringify({name, targets, author, category})})).json();
  if (!r.ok) { errEl.textContent = r.error; return false; }
  await refreshList(); await openGif(r.gif); return true;
}
$('w-create').addEventListener('click', () => {
  const t = [...document.querySelectorAll('.gs-target input:checked')].map(i => i.value);
  createGif($('w-name').value.trim(), t, $('w-err'), $('w-author').value, $('w-cat').value);
});
$('w-name').addEventListener('keydown', (e) => { if (e.key === 'Enter') $('w-create').click(); });
$('newbtn').addEventListener('click', () => {
  modal(`<h2>New GIF</h2><p>Scroll GIFs are drawn twice, at 384 and at 192 wide. LED GIFs are 64 wide. Pick one or both.</p>
    <label class="gs-field"><span>Name</span><input class="gs-input" id="m-name" maxlength="60" placeholder="e.g. Rocket Launch"></label>
    <label class="gs-field"><span>Category</span><select class="gs-input" id="m-cat">${catOptions('')}</select></label>
    <label class="gs-field"><span>Author <span class="dim">(optional; blank uses your GitHub name)</span></span><input class="gs-input" id="m-author" maxlength="40" placeholder="e.g. your name"></label>
    <label class="toggle"><input type="checkbox" id="m-scroll" checked> Scroll (384 + 192)</label>&nbsp;&nbsp;
    <label class="toggle"><input type="checkbox" id="m-led"> LED (64)</label>
    <p class="gs-err" id="m-err"></p>
    <div class="btns"><button class="ghost" onclick="closeModal()">Cancel</button><button class="accent" id="m-go">Create</button></div>`);
  $('m-author').value = lastAuthor(); $('m-name').focus();
  const go = async () => { const t = []; if ($('m-scroll').checked) t.push('scroll'); if ($('m-led').checked) t.push('led');
    if (await createGif($('m-name').value.trim(), t, $('m-err'), $('m-author').value, $('m-cat').value)) closeModal(); };
  $('m-go').onclick = go; $('m-name').onkeydown = (e) => { if (e.key === 'Enter') go(); };
});

// ---------- open / load ------------------------------------------------------
async function openGif(slug, keep) {
  await flushSaves();
  S.slug = slug;
  const r = await api('/project.json');
  if (!r.ok) { status(r.error, 'bad'); S.slug = null; return; }
  S.meta = r.gif;
  const keepW = keep && S.w, keepCur = S.cur;
  S.widths = Object.keys(r.versions).map(Number).sort((a, b) => b - a);
  const out = {};
  for (const w of S.widths) {
    out[w] = await Promise.all(r.versions[w].map(async f => ({file: f.file, img: await loadImageData(f.dataUri, w)})));
  }
  S.versions = out;
  S.w = keepW && S.widths.includes(keepW) ? keepW : S.widths[0];
  S.cur = keep ? Math.min(keepCur, Math.max(0, frames().length - 1)) : 0;
  if (!keep) S.zoom = 0;
  $('welcome').classList.add('gs-hidden'); $('work').classList.remove('gs-hidden');
  $('exportbtn').disabled = false; $('submitbtn').disabled = false; $('gifpick').value = slug;
  document.title = S.meta.name + ' · GIF Studio';
  fillSettings(); renderAll(); refreshBudget();
  if (!keep) status('Opened ' + S.meta.name, 'ok');
}
async function reloadKeep(cur) { await openGif(S.slug, true); if (cur !== undefined) { S.cur = Math.max(0, Math.min(cur, frames().length - 1)); renderAll(); } }

// ---------- tabs -------------------------------------------------------------
function renderTabs() {
  const b = S.budget && S.budget.versions || {};
  $('tabs').innerHTML = S.widths.map(w => {
    const v = b[w], st = v ? v.state : 'empty';
    const n = (S.versions[w] || []).length;
    return `<button class="gs-tab ${w === S.w ? 'active' : ''}" data-w="${w}"><span class="pip ${st}"></span>
      ${LABEL[w]} <span class="sz">${w}&times;32</span><span class="sz">${n}f</span></button>`;
  }).join('') + `<span class="spacer" style="flex:1"></span><span class="gs-name">${esc(S.meta.name)}</span>`;
}
$('tabs').addEventListener('click', (e) => {
  const t = e.target.closest('[data-w]'); if (!t) return;
  S.w = Number(t.dataset.w); S.cur = 0; S.zoom = 0; renderAll();
});

// ---------- editor canvas ----------------------------------------------------
const ed = $('gsed'), ectx = ed.getContext('2d');
let preview = null;                     // pixels shown while dragging a line/box/move
function fitZoom() {
  const wrap = $('cwrap'); const w = S.w;
  const z = Math.floor((wrap.clientWidth - 48) / w);
  const zh = Math.floor((wrap.clientHeight - 48) / 32);
  return Math.max(2, Math.min(28, z, zh));
}
function zoom() { return S.zoom || fitZoom(); }
function renderEditor() {
  const f = curFrame();
  const has = !!f;
  $('edbox').classList.toggle('gs-hidden', !has); $('vempty').classList.toggle('gs-hidden', has);
  const others = S.widths.filter(w => w !== S.w && (S.versions[w] || []).length);
  $('e-copy').hidden = !others.length; $('f-copy').hidden = !others.length;
  $('vempty-title').textContent = `${LABEL[S.w]} (${S.w}×32) has no frames yet`;
  const z = zoom(); $('zoomlbl').textContent = (S.zoom ? z : 'Fit ' + z) + '×';
  if (!has) { $('frameinfo').textContent = `${LABEL[S.w]} · ${S.w}×32 · no frames`; return; }
  const w = S.w;
  ed.width = w * z; ed.height = 32 * z;
  ectx.imageSmoothingEnabled = false;
  let img = f.img;
  if (preview) img = preview;
  ectx.drawImage(toCanvas(img), 0, 0, w * z, 32 * z);
  if (S.onion && S.cur > 0) {
    ectx.globalAlpha = 0.28; ectx.drawImage(toCanvas(frames()[S.cur - 1].img), 0, 0, w * z, 32 * z); ectx.globalAlpha = 1;
  }
  if (S.grid && z >= 5) {
    ectx.strokeStyle = 'rgba(255,255,255,0.07)'; ectx.lineWidth = 1; ectx.beginPath();
    for (let x = 1; x < w; x++) { ectx.moveTo(x * z + .5, 0); ectx.lineTo(x * z + .5, 32 * z); }
    for (let y = 1; y < 32; y++) { ectx.moveTo(0, y * z + .5); ectx.lineTo(w * z, y * z + .5); }
    ectx.stroke();
    ectx.strokeStyle = 'rgba(255,255,255,0.13)'; ectx.beginPath();     // every 8 px
    for (let x = 8; x < w; x += 8) { ectx.moveTo(x * z + .5, 0); ectx.lineTo(x * z + .5, 32 * z); }
    for (let y = 8; y < 32; y += 8) { ectx.moveTo(0, y * z + .5); ectx.lineTo(w * z, y * z + .5); }
    ectx.stroke();
  }
  $('frameinfo').textContent = `${LABEL[w]} · ${w}×32 · frame ${S.cur + 1} of ${frames().length}`;
}

// pixel ops on ImageData
function getPx(id, x, y) { const i = (y * id.width + x) * 4; return [id.data[i], id.data[i+1], id.data[i+2]]; }
function setPx(id, x, y, rgb) { if (x < 0 || y < 0 || x >= id.width || y >= id.height) return;
  const i = (y * id.width + x) * 4; id.data[i] = rgb[0]; id.data[i+1] = rgb[1]; id.data[i+2] = rgb[2]; id.data[i+3] = 255; }
function stamp(id, x, y, rgb) { const s = S.size, o = Math.floor((s - 1) / 2);
  for (let dy = 0; dy < s; dy++) for (let dx = 0; dx < s; dx++) setPx(id, x - o + dx, y - o + dy, rgb); }
function line(id, x0, y0, x1, y1, rgb) {
  let dx = Math.abs(x1 - x0), sx = x0 < x1 ? 1 : -1, dy = -Math.abs(y1 - y0), sy = y0 < y1 ? 1 : -1, err = dx + dy;
  for (;;) { stamp(id, x0, y0, rgb); if (x0 === x1 && y0 === y1) break; const e2 = 2 * err;
    if (e2 >= dy) { err += dy; x0 += sx; } if (e2 <= dx) { err += dx; y0 += sy; } }
}
function box(id, x0, y0, x1, y1, rgb) { line(id, x0, y0, x1, y0, rgb); line(id, x1, y0, x1, y1, rgb);
  line(id, x1, y1, x0, y1, rgb); line(id, x0, y1, x0, y0, rgb); }
function flood(id, x, y, rgb) {
  const t = getPx(id, x, y); if (t[0] === rgb[0] && t[1] === rgb[1] && t[2] === rgb[2]) return;
  const W = id.width, H = id.height, st = [[x, y]], same = (px, py) => { const c = getPx(id, px, py); return c[0] === t[0] && c[1] === t[1] && c[2] === t[2]; };
  while (st.length) { const [px, py] = st.pop(); if (px < 0 || py < 0 || px >= W || py >= H || !same(px, py)) continue;
    setPx(id, px, py, rgb); st.push([px+1, py], [px-1, py], [px, py+1], [px, py-1]); }
}
function shifted(id, dx, dy) {
  const out = new ImageData(id.width, id.height), bg = snapRgb(hexToRgb(S.meta.background));
  for (let y = 0; y < id.height; y++) for (let x = 0; x < id.width; x++) {
    const sx = x - dx, sy = y - dy;
    setPx(out, x, y, (sx >= 0 && sy >= 0 && sx < id.width && sy < id.height) ? getPx(id, sx, sy) : bg); }
  return out;
}
function cloneId(id) { return new ImageData(new Uint8ClampedArray(id.data), id.width, id.height); }

// undo/redo, keyed by frame file
function pushUndo(f) { (S.undo[f.file] = S.undo[f.file] || []).push(cloneId(f.img)); if (S.undo[f.file].length > 60) S.undo[f.file].shift(); S.redo[f.file] = []; }
function undo(redo) {
  const f = curFrame(); if (!f) return;
  const from = redo ? S.redo : S.undo, to = redo ? S.undo : S.redo;
  const st = from[f.file]; if (!st || !st.length) { status(redo ? 'Nothing to redo' : 'Nothing to undo'); return; }
  (to[f.file] = to[f.file] || []).push(cloneId(f.img)); f.img = st.pop(); changed(f);
}
$('undo').onclick = () => undo(false); $('redo').onclick = () => undo(true);

function changed(f) { renderEditor(); renderStrip(); S.dirty.add(f.file); scheduleSave(); }

// saving
let saveT = null;
function scheduleSave() { clearTimeout(saveT); status('Saving…'); saveT = setTimeout(flushSaves, 350); }
async function flushSaves() {
  clearTimeout(saveT);
  if (!S.dirty.size) return;
  const files = [...S.dirty]; S.dirty.clear();
  for (const w of S.widths) for (const f of S.versions[w]) if (files.includes(f.file)) {
    const r = await api('/frame-save', {w, file: f.file, png: toCanvas(f.img).toDataURL('image/png')});
    if (!r.ok) { status(r.error, 'bad'); return; }
  }
  status('Saved', 'ok'); refreshBudget();
}

// pointer drawing
let drag = null, lastPt = null, spaceHeld = false, pan = null;
function cell(e) { const r = ed.getBoundingClientRect(), z = r.width / S.w;
  return [Math.floor((e.clientX - r.left) / z), Math.floor((e.clientY - r.top) / z)]; }
function colorRgb() { return snapRgb(hexToRgb(S.color)); }
function bgRgb() { return snapRgb(hexToRgb(S.meta.background)); }
function pickAt(f, x, y) { if (x >= 0 && y >= 0 && x < S.w && y < 32) setColor(rgbToHex(getPx(f.img, x, y)), true); }
// Outline of the pixels the tool will touch, under the cursor.
function showHover(x, y) {
  const h = $('hov'), z = ed.getBoundingClientRect().width / S.w;
  if (x === null || x < 0 || y < 0 || x >= S.w || y >= 32 || pan || spaceHeld || S.tool === 'move') { h.style.display = 'none'; return; }
  const sz = (S.tool === 'pencil' || S.tool === 'eraser' || S.tool === 'line' || S.tool === 'rect') ? S.size : 1, o = Math.floor((sz - 1) / 2);
  Object.assign(h.style, {display: 'block', left: (x - o) * z + 'px', top: (y - o) * z + 'px', width: sz * z + 'px', height: sz * z + 'px',
    background: S.tool === 'pencil' ? S.color + '99' : 'transparent'});
}
function startPan(e) { S.spaceMoved = true; const w = $('cwrap'); pan = {x: e.clientX, y: e.clientY, l: w.scrollLeft, t: w.scrollTop}; ed.classList.add('panning'); w.classList.add('panning'); }
ed.addEventListener('pointerdown', (e) => {
  const f = curFrame(); if (!f) return;
  stopEdPlay();
  ed.setPointerCapture(e.pointerId);
  if (spaceHeld || e.button === 1) { e.preventDefault(); startPan(e); return; }
  const [x, y] = cell(e), rgb = (S.tool === 'eraser' || e.button === 2) ? bgRgb() : colorRgb();
  if (S.tool === 'picker' || (e.altKey && S.tool !== 'move')) { pickAt(f, x, y); return; }
  pushUndo(f);
  if (S.tool === 'fill') { flood(f.img, x, y, rgb); changed(f); return; }
  drag = {x0: x, y0: y, x, y, rgb, base: cloneId(f.img)};
  if (S.tool === 'pencil' || S.tool === 'eraser') {
    if (e.shiftKey && lastPt) line(f.img, lastPt[0], lastPt[1], x, y, rgb); else stamp(f.img, x, y, rgb);
    renderEditor(); }
});
ed.addEventListener('pointermove', (e) => {
  if (pan) { const w = $('cwrap'); w.scrollLeft = pan.l - (e.clientX - pan.x); w.scrollTop = pan.t - (e.clientY - pan.y); return; }
  const [x, y] = cell(e);
  $('coords').textContent = (x >= 0 && y >= 0 && x < S.w && y < 32) ? `${x}, ${y}` : '';
  showHover(x, y);
  if (!drag) return; const f = curFrame();
  if (S.tool === 'pencil' || S.tool === 'eraser') { line(f.img, drag.x, drag.y, x, y, drag.rgb); drag.x = x; drag.y = y; renderEditor(); return; }
  let ex = x, ey = y;
  if (e.shiftKey && S.tool === 'line') {          // Shift: straight across, down, or at 45°
    const dx = x - drag.x0, dy = y - drag.y0, adx = Math.abs(dx), ady = Math.abs(dy);
    if (adx > 2 * ady) ey = drag.y0; else if (ady > 2 * adx) ex = drag.x0;
    else { const m = Math.max(adx, ady); ex = drag.x0 + Math.sign(dx) * m; ey = drag.y0 + Math.sign(dy) * m; } }
  if (e.shiftKey && S.tool === 'rect') { const m = Math.max(Math.abs(x - drag.x0), Math.abs(y - drag.y0));   // Shift: a square
    ex = drag.x0 + Math.sign(x - drag.x0 || 1) * m; ey = drag.y0 + Math.sign(y - drag.y0 || 1) * m; }
  drag.x = ex; drag.y = ey;
  if (S.tool === 'line') { preview = cloneId(drag.base); line(preview, drag.x0, drag.y0, ex, ey, drag.rgb); }
  else if (S.tool === 'rect') { preview = cloneId(drag.base); box(preview, drag.x0, drag.y0, ex, ey, drag.rgb); }
  else if (S.tool === 'move') { preview = shifted(drag.base, x - drag.x0, y - drag.y0); }
  renderEditor();
});
function endDrag() {
  if (pan) { pan = null; ed.classList.remove('panning'); $('cwrap').classList.remove('panning'); return; }
  if (!drag) return; const f = curFrame();
  if (preview) { f.img = preview; preview = null; }
  lastPt = [drag.x, drag.y];
  drag = null; changed(f);
}
ed.addEventListener('pointerup', endDrag); ed.addEventListener('pointercancel', endDrag);
ed.addEventListener('pointerleave', () => { $('coords').textContent = ''; showHover(null); });
ed.addEventListener('contextmenu', (e) => e.preventDefault());
// Space-drag (or the middle button) moves around when zoomed in, outside the picture too
$('cwrap').addEventListener('pointerdown', (e) => { if (e.target === ed || !(spaceHeld || e.button === 1)) return;
  e.preventDefault(); $('cwrap').setPointerCapture(e.pointerId); startPan(e); });
$('cwrap').addEventListener('pointermove', (e) => { if (pan && e.target !== ed) { const w = $('cwrap'); w.scrollLeft = pan.l - (e.clientX - pan.x); w.scrollTop = pan.t - (e.clientY - pan.y); } });
$('cwrap').addEventListener('pointerup', endDrag);

// zoom around a point (the cursor), keeping that pixel under it
const ZOOMS = [1, 2, 3, 4, 5, 6, 8, 10, 12, 14, 16, 20, 24, 28, 32, 40];
function zoomTo(z, cx, cy) {
  const w = $('cwrap'), r = ed.getBoundingClientRect(), wr = w.getBoundingClientRect();
  if (cx === undefined) { cx = wr.left + wr.width / 2; cy = wr.top + wr.height / 2; }
  const px = (cx - r.left) / (r.width / S.w), py = (cy - r.top) / (r.height / 32);
  S.zoom = Math.max(1, Math.min(Math.floor(16000 / S.w), z)); renderEditor();
  const r2 = ed.getBoundingClientRect();
  w.scrollLeft += (r2.left + px * S.zoom) - cx; w.scrollTop += (r2.top + py * S.zoom) - cy;
}
function zoomStep(dir, cx, cy) { const z = zoom(); const n = dir > 0 ? ZOOMS.find(v => v > z) || z : [...ZOOMS].reverse().find(v => v < z) || 1; zoomTo(n, cx, cy); }
let wheelAcc = 0;
$('cwrap').addEventListener('wheel', (e) => {          // Ctrl/Cmd + scroll, or a trackpad pinch
  if (!(e.ctrlKey || e.metaKey) || !curFrame()) return;
  e.preventDefault(); wheelAcc += e.deltaY;
  if (Math.abs(wheelAcc) < 18) return;
  zoomStep(wheelAcc < 0 ? 1 : -1, e.clientX, e.clientY); wheelAcc = 0;
}, {passive: false});

// play: step through the frames in the editor, like holding the right arrow
let edPlayT = null;
function stopEdPlay() { if (!edPlayT) return; clearTimeout(edPlayT); edPlayT = null; $('edplay').innerHTML = '&#9654; Play'; renderStrip(); }
function toggleEdPlay() {
  if (edPlayT) { stopEdPlay(); return; }
  if (frames().length < 2) { status('Needs at least 2 frames to play'); return; }
  $('edplay').innerHTML = '&#9632; Stop';
  const step = () => { const n = frames().length; if (!n) { stopEdPlay(); return; }
    S.cur = (S.cur + 1) % n; renderEditor();
    document.querySelectorAll('#frames .fthumb').forEach(b => b.classList.toggle('sel', Number(b.dataset.i) === S.cur));
    edPlayT = setTimeout(step, frameMs(S.w)); };
  edPlayT = setTimeout(step, frameMs(S.w));
}
$('edplay').onclick = toggleEdPlay;

// tools + colors
function setTool(t) { if (t === 'picker' && S.tool !== 'picker') S.prevTool = S.tool; S.tool = t; showHover(null); document.querySelectorAll('.tool[data-tool]').forEach(b => b.classList.toggle('on', b.dataset.tool === t)); }
document.querySelectorAll('.tool[data-tool]').forEach(b => b.onclick = () => setTool(b.dataset.tool));
function setSize(n) { S.size = n; document.querySelectorAll('.bsize').forEach(x => x.classList.toggle('on', Number(x.dataset.size) === n)); }
document.querySelectorAll('.bsize').forEach(b => b.onclick = () => setSize(Number(b.dataset.size)));
function setColor(h, picked) {
  S.color = snapHex(h); $('colpick').value = S.color.toLowerCase(); $('colhex').textContent = S.color;
  document.querySelectorAll('#palette button').forEach(b => b.classList.toggle('on', snapHex(b.dataset.c) === S.color));
  if (S.tool === 'picker') setTool(S.prevTool && S.prevTool !== 'eraser' ? S.prevTool : 'pencil');   // back to what you were using
  else if (S.tool === 'eraser' && !picked) setTool('pencil');
  if (picked) status(`Picked ${S.color}`, 'ok');
}
$('palette').innerHTML = PALETTE.map(c => `<button data-c="${c}" title="${c}" style="background:${snapHex(c)}"></button>`).join('');
$('palette').addEventListener('click', (e) => { const b = e.target.closest('[data-c]'); if (b) setColor(b.dataset.c); });
$('colpick').addEventListener('input', (e) => setColor(e.target.value));

// zoom / view toggles
$('zoomin').onclick = () => zoomStep(1);
$('zoomout').onclick = () => zoomStep(-1);
$('zoomfit').onclick = () => { S.zoom = 0; renderEditor(); };
$('opt-grid').onchange = (e) => { S.grid = e.target.checked; renderEditor(); };
$('opt-onion').onchange = (e) => { S.onion = e.target.checked; renderEditor(); };
window.addEventListener('resize', () => { if (S.slug) renderEditor(); });

// ---------- frame strip ------------------------------------------------------
function renderStrip() {
  const fr = frames(), w = S.w, k = Math.min(2, 288 / w);
  $('fcount').textContent = ` ${fr.length} / ${RULES.maxFrames}`;
  $('frames').innerHTML = '';
  fr.forEach((f, i) => {
    const b = document.createElement('button'); b.className = 'fthumb' + (i === S.cur ? ' sel' : '');
    b.draggable = true; b.dataset.i = i; b.title = `Frame ${i + 1}`;
    const c = toCanvas(f.img); c.style.width = (w * k) + 'px'; c.style.height = (32 * k) + 'px';
    b.appendChild(c); const n = document.createElement('span'); n.className = 'fn'; n.textContent = i + 1; b.appendChild(n);
    $('frames').appendChild(b);
  });
  const add = document.createElement('button'); add.className = 'addframe'; add.title = 'New blank frame (N)'; add.textContent = '+';
  add.onclick = () => frameOp('blank'); $('frames').appendChild(add);
  const sel = $('frames').querySelector('.sel'); if (sel) sel.scrollIntoView({block: 'nearest', inline: 'nearest'});
  $('f-dup').disabled = $('f-del').disabled = !fr.length;
}
$('frames').addEventListener('click', (e) => { const b = e.target.closest('.fthumb'); if (!b) return; stopEdPlay(); S.cur = Number(b.dataset.i); renderEditor(); renderStrip(); });
let dragFrom = null;
$('frames').addEventListener('dragstart', (e) => { const b = e.target.closest('.fthumb'); if (b) { dragFrom = Number(b.dataset.i); e.dataTransfer.effectAllowed = 'move'; } });
$('frames').addEventListener('dragover', (e) => { if (dragFrom === null) return; e.preventDefault();
  document.querySelectorAll('.fthumb').forEach(x => x.classList.toggle('dragover', x === e.target.closest('.fthumb'))); });
$('frames').addEventListener('drop', async (e) => { if (dragFrom === null) return; e.preventDefault(); e.stopPropagation();
  const b = e.target.closest('.fthumb'); const to = b ? Number(b.dataset.i) : frames().length - 1; const from = dragFrom; dragFrom = null;
  if (to !== from) await frameOp('move', from, to); else renderStrip(); });
$('frames').addEventListener('dragend', () => { dragFrom = null; document.querySelectorAll('.fthumb').forEach(x => x.classList.remove('dragover')); });

async function frameOp(op, index, to) {
  stopEdPlay(); await flushSaves();
  const i = index === undefined ? S.cur : index;
  const r = await api('/frame-op', {w: S.w, op, index: frames().length ? i : -1, to});
  if (!r.ok) { status(r.error, 'bad'); return; }
  await reloadKeep(op === 'delete' ? Math.min(i, frames().length - 2) : r.index);
  status({blank: 'Added a blank frame', duplicate: 'Duplicated the frame', delete: 'Deleted the frame', move: 'Moved the frame'}[op], 'ok');
}
$('f-dup').onclick = () => frameOp('duplicate');
$('f-del').onclick = () => frameOp('delete');
$('e-blank').onclick = () => frameOp('blank');

// ---------- import (ezgif-style: Crop, Resize, Frames, Adjust) -----------------
const IMG_EXT = /\.(png|apng|gif|webp|jpe?g|bmp)$/i;
const IMP = {token: null};
function askImport() {
  modal(`<h2>Import</h2><p>Animated GIF, WebP and APNG files are split into frames automatically. A folder of frames is added in file-name order.</p>
    <div class="imp-pick">
      <button class="imp-big" id="m-files"><b>Choose files</b><span>One animation, or several images at once</span></button>
      <button class="imp-big" id="m-folder"><b>Choose a folder</b><span>Every image inside, in name order</span></button>
    </div>
    <p class="note" style="margin-top:12px">You can also drop files or a folder anywhere on the window.</p>
    <div class="btns"><button class="ghost" onclick="closeModal()">Cancel</button></div>`);
  $('m-files').onclick = () => { closeModal(); $('filein').click(); };
  $('m-folder').onclick = () => { closeModal(); $('dirin').click(); };
}
$('e-import').onclick = askImport; $('f-import').onclick = askImport;
$('filein').addEventListener('change', (e) => { const picked = [...e.target.files]; e.target.value = ''; if (picked.length) stageFiles(picked); });
$('dirin').addEventListener('change', (e) => { const picked = [...e.target.files].filter(f => IMG_EXT.test(f.name)); e.target.value = '';
  if (picked.length) stageFiles(picked); else status('No images in that folder', 'bad'); });

async function stageFiles(list) {
  await flushSaves();
  const fd = new FormData(); for (const f of list) fd.append('file', f, f.name);
  status(`Reading ${list.length} file${list.length === 1 ? '' : 's'}…`);
  const r = await api('/stage', fd);
  if (!r.ok) { status(r.error, 'bad'); return; }
  status('Ready to import', 'ok');
  const n = r.info.frames, every = Math.max(1, Math.ceil(n / RULES.maxFrames));
  Object.assign(IMP, {
    token: r.token, info: r.info, w: S.w, tab: 'crop', src: null, srcFrame: 0,
    crop: null, lock: false, fit: 'crop', method: 'lanczos', bri: 100, con: 100, sat: 100, colors: 0, steady: 0,
    steps: [], stepsBy: {}, rs: null, preLock: true, anims: {}, animI: 0, paused: false, autoEvery: every, framesTouched: false, shrunk: '', shrinkUndo: null, seqImgs: null,
    frames: r.info.durations.map((d, i) => ({on: i % every === 0, copies: 1})),
    reverse: false, pingpong: false, keepSpeed: n > 1, delay: S.meta.delay,
    replace: false, thumbs: [], look: '', playI: 0, playT: null, renderT: null, done: [], drag: null, snapNote: '',
  });
  openImport();
}

// ---- derived values
const aspect = () => IMP.w / 32;
function impSeq() {
  let idx = [];
  IMP.frames.forEach((f, i) => { if (f.on) for (let k = 0; k < f.copies; k++) idx.push(i); });
  if (IMP.reverse) idx.reverse();
  if (IMP.pingpong && idx.length > 2) idx = idx.concat(idx.slice(1, -1).reverse());
  return idx;
}
function baseCount() { return IMP.frames.reduce((a, f) => a + (f.on ? f.copies : 0), 0); }
function speedDelay() {          // same overall speed as the original, spread over the kept frames
  const on = IMP.frames.map((f, i) => f.on ? i : -1).filter(i => i >= 0);
  if (!on.length) return S.meta.delay;
  let span = 0; for (let i = on[0]; i <= on[on.length - 1]; i++) span += IMP.info.durations[i];
  return Math.max(RULES.delayMin, Math.min(RULES.delayMax, Math.round(span / baseCount())));
}
function impDelay() { return IMP.w === 64 ? RULES.ledDelay : (IMP.keepSpeed ? speedDelay() : IMP.delay); }
function lookOpts() { return {steps: IMP.steps, fit: IMP.fit, method: IMP.method,
  brightness: IMP.bri, contrast: IMP.con, saturation: IMP.sat, colors: IMP.colors, steady: IMP.steady}; }
function existingCount() { return (S.versions[IMP.w] || []).length; }

// ---- shell
function openImport() {
  const I = IMP.info, mb = I.bytes / 1048576;
  IMP.head = `${I.files > 1 ? I.files + ' files, ' : ''}${mb >= 1 ? mb.toFixed(2) + ' MB' : Math.max(1, Math.round(I.bytes / 1024)) + ' KB'}, ` +
    `${I.width}×${I.height}${I.mixedSizes ? ' (sizes vary)' : ''}, ${I.frames} frame${I.frames === 1 ? '' : 's'}, ${esc(I.type)}` +
    (I.frames > 1 ? `, ${I.length.toFixed(2)} s` : '');
  $('modal').classList.add('imp');
  modal(`<div class="imp-head"><h2>Import</h2><span class="mono dim">${IMP.head}</span><span class="spacer"></span><button class="ghost small" id="i-x">Close</button></div>
    <div class="imp-target"><span id="i-targets"></span><span class="dim" id="i-tnote"></span></div>
    <div class="imp-tabs" id="i-tabs"></div>
    <div class="imp-pane" id="i-pane"></div>
    <div class="imp-foot">
      <div class="imp-outhead"><span id="i-outhead"></span><span id="i-shrunk"></span></div>
      <div class="imp-out"><canvas id="i-out" width="10" height="10"></canvas><span class="mono" id="i-stats"></span></div>
      <div class="imp-actions"><button class="ghost" id="i-shrink" title="Find the gentlest settings that fit the device">Shrink to fit</button>
        <label class="toggle" id="i-replwrap"><input type="checkbox" id="i-repl"> <span id="i-repltxt"></span></label>
        <button class="accent" id="i-go">Add frames</button></div>
    </div>`);
  $('i-x').onclick = () => {
    const miss = missingSizes();
    if (!miss.length || $('i-warn')) { closeModal(); return; }
    const bar = document.createElement('div'); bar.className = 'imp-warn'; bar.id = 'i-warn';
    bar.innerHTML = `<b>${miss.map(w => LABEL[w] + ' ' + w + '×32').join(' and ')} ${miss.length > 1 ? "don't" : "doesn't"} have frames yet.</b> The GIF can't be exported until every size does.
      <span class="spacer"></span><button class="accent small" id="w-keep">Keep going</button><button class="ghost small" id="w-close">Close anyway</button>`;
    $('i-pane').before(bar);
    $('w-keep').onclick = () => { bar.remove(); if (miss[0] !== IMP.w) switchTarget(miss[0]); };
    $('w-close').onclick = closeModal;
  };
  $('i-tabs').onclick = (e) => { const b = e.target.closest('[data-tab]'); if (b) { IMP.tab = b.dataset.tab; renderPane(); } };
  $('i-repl').onchange = (e) => { IMP.replace = e.target.checked; refresh(false); };
  $('i-go').onclick = commitImport;
  $('i-shrink').onclick = shrinkToFit;
  renderImpTabs(); renderTargets(); renderPane(); refresh(true);
}
function missingSizes() { return S.widths.filter(w => !(S.versions[w] || []).length); }
function renderTargets() {
  const miss = missingSizes();
  $('i-targets').innerHTML = S.widths.map((w, i) => {
    const has = !miss.includes(w);
    return `<button class="seg step ${w === IMP.w ? 'on' : ''} ${has ? 'has' : 'need'}" data-w="${w}"><span class="stepn">${has ? '✓' : i + 1}</span>${LABEL[w]} ${w}×32<small>${has ? 'has frames' : 'needs frames'}</small></button>`;
  }).join('<span class="steparrow">›</span>');
  $('i-targets').onclick = (e) => { const b = e.target.closest('[data-w]'); if (!b || Number(b.dataset.w) === IMP.w) return; switchTarget(Number(b.dataset.w)); };
  $('i-tnote').textContent = (S.widths.length > 1 ? `Every size needs its own frames before the GIF can be exported.` : '') + (IMP.w === 64 ? ' LED plays at 10 fps.' : '');
  const n = existingCount();
  $('i-replwrap').style.display = n ? '' : 'none';
  $('i-repltxt').textContent = `Replace the ${n} frame${n === 1 ? '' : 's'} already in ${LABEL[IMP.w]}`;
  $('i-repl').checked = IMP.replace;
}
function renderImpTabs() {
  const keep = $('i-fcount') ? $('i-fcount').textContent : '';
  $('i-tabs').innerHTML = `<button data-tab="crop">Crop</button><button data-tab="resize">Resize</button><button data-tab="frames">Frames <span id="i-fcount" class="mono">${keep}</span></button><button data-tab="adjust">Adjust</button>`;
}
function playFinished() {          // loop every finished size on the end screen at its own speed
  $('i-pane').querySelectorAll('canvas[data-fw]').forEach(cv => {
    const w = Number(cv.dataset.fw), fr = S.versions[w] || [], k = Math.max(1, Math.min(3, Math.floor(($('i-pane').clientWidth - 40) / w)));
    cv.width = w * k; cv.height = 32 * k; const x = cv.getContext('2d'); x.imageSmoothingEnabled = false;
    let i = 0;
    const step = () => { if (!cv.isConnected || !fr.length) return;
      x.drawImage(toCanvas(fr[i % fr.length].img), 0, 0, cv.width, cv.height); i++; setTimeout(step, frameMs(w)); };
    step();
  });
}
function switchTarget(w) {       // each size keeps its own crops and resizes
  IMP.stepsBy[IMP.w] = IMP.steps;
  $('modal').classList.remove('fin');
  IMP.w = w; IMP.replace = false; IMP.steps = (IMP.stepsBy[w] || []).slice();
  renderTargets(); stepsChanged();
}

// ---- tabs
function renderPane() {
  document.querySelectorAll('#i-tabs [data-tab]').forEach(b => b.classList.toggle('on', b.dataset.tab === IMP.tab));
  const p = $('i-pane');
  if (IMP.tab === 'crop') paneCrop(p); else if (IMP.tab === 'resize') paneResize(p);
  else if (IMP.tab === 'frames') paneFrames(p); else paneAdjust(p);
}

// Crop and Resize ----------------------------------------------------------------
// Works like ezgif. Each tab shows the picture going in at the top and, once you press
// Crop or Resize, the result underneath. Pressing again redoes it from the same picture.
// The other tab then starts from that result, so crops and resizes stack in any order.
const MIN_H = 32, MIN_W = 8;
const TABKIND = {crop: 'crop', resize: 'resize'};
function workSize(steps = IMP.steps) {
  let w = IMP.info.width, h = IMP.info.height;
  for (const s of steps) {
    if (s.t === 'crop') { const x = Math.min(s.x, w - 1), y = Math.min(s.y, h - 1); w = Math.min(s.w, w - x); h = Math.min(s.h, h - y); }
    else { w = s.w; h = s.h; }
  }
  return [w, h];
}
function hasOut() { const l = IMP.steps[IMP.steps.length - 1]; return !!l && l.t === TABKIND[IMP.tab]; }   // this tab made the last change
function inSteps() { return hasOut() ? IMP.steps.slice(0, -1) : IMP.steps; }                            // the picture going in
function dims(steps) { const a = IMP.anims[JSON.stringify(steps)]; return a && a.w ? [a.w, a.h] : workSize(steps); }
function srcW() { return dims(inSteps())[0]; }
function srcH() { return dims(inSteps())[1]; }
const stepText = (s) => `${s.t === 'crop' ? 'cropped' : 'resized'} to ${s.w}×${s.h}`;
function historyBar() {
  if (!IMP.steps.length) return `<div class="hist"><span class="dim">Working on the original picture, ${IMP.info.width}×${IMP.info.height}.</span></div>`;
  return `<div class="hist"><span class="dim">So far:</span> <b>${IMP.steps.map(stepText).join(', then ')}</b><span class="spacer"></span>
    <button class="ghost small" id="h-undo">Undo last</button><button class="ghost small" id="h-reset">Back to the original</button></div>`;
}
function wireHist() {
  if ($('h-undo')) $('h-undo').onclick = () => { IMP.steps.pop(); stepsChanged(); };
  if ($('h-reset')) $('h-reset').onclick = () => { IMP.steps = []; stepsChanged(); };
}
function stepsChanged() { IMP.crop = null; IMP.rs = null; IMP.snapNote = ''; renderPane(); refresh(true); }
function applyStep(st) {          // a second press in the same tab redoes it from the same picture
  if (hasOut()) IMP.steps[IMP.steps.length - 1] = st; else IMP.steps.push(st);
  renderPane(); refresh(true);
  const o = $('out-h'); if (o) o.scrollIntoView({behavior: 'smooth', block: 'start'});
}
function finalNote() {          // what the finished picture becomes on the panel
  const [w, h] = dims(IMP.steps);
  return `Your picture is now <b>${w}×${h}</b>. On the ${IMP.w}×32 panel it's ${scaleNote(w, h)}.`;
}
function scaleNote(cw, ch) {
  const W = IMP.w;
  if (cw === W && ch === 32) return `<b class="okc">used exactly as is, pixel for pixel</b>`;
  if (Math.abs(cw / ch / aspect() - 1) < 0.03) {
    const k = W / cw;
    return k > 1 ? `enlarged ${k.toFixed(2)}×${k > 1.05 ? ' <b class="warnc">(may look blocky)</b>' : ''}` : `shrunk ${(1 / k).toFixed(2)}×`;
  }
  const how = {crop: 'scaled to fill it, with the edges trimmed', stretch: 'stretched to fill it', fit: 'shrunk to fit inside, with bars', original: 'not resized, only its middle is used'}[IMP.fit];
  return `${how}, since it isn't the panel's shape` + (IMP.tab === 'crop' ? ` <button class="linkb" onclick="IMP.tab='resize';renderPane()">change this</button>` : '');
}

// Pictures play like the GIF: every frame after the given crops/resizes, at the GIF's timing.
// A still of the first frame shows while the frames load. Cached per list of steps.
function getAnim(steps) {
  const key = JSON.stringify(steps);
  let a = IMP.anims[key]; if (a) return a;
  a = IMP.anims[key] = {key};
  const ks = Object.keys(IMP.anims); if (ks.length > 8) delete IMP.anims[ks[0]];
  const tok = IMP.token, load = (u) => new Promise(res => { const im = new Image(); im.onload = () => res(im); im.onerror = () => res(null); im.src = u; });
  api('/stage-source', {token: tok, frame: 0, steps}).then(async r => {
    if (!r.ok || IMP.token !== tok) return; const im = await load(r.dataUri);
    if (im && !a.imgs) { a.still = im; a.w = r.w; a.h = r.h; redrawPic(); } });
  api('/stage-anim', {token: tok, steps}).then(async r => {
    if (!r.ok || IMP.token !== tok) return;
    const imgs = await Promise.all(r.frames.map(load)); if (imgs.some(i => !i)) return;
    Object.assign(a, {imgs, w: r.w, h: r.h}); redrawPic(); animTick(); });
  return a;
}
function picOf(steps) { const a = getAnim(steps); return a.imgs ? a.imgs[IMP.animI % a.imgs.length] : a.still || null; }
function redrawPic() { if (IMP.tab === 'crop') drawCrop(); else if (IMP.tab === 'resize') drawResize(); }
function animTick() {
  clearTimeout(IMP.animT);
  const d = IMP.info.durations;
  if (IMP.paused || d.length < 2 || !$('i-pane') || !TABKIND[IMP.tab]) return;
  IMP.animT = setTimeout(() => { IMP.animI = (IMP.animI + 1) % d.length; redrawPic(); animTick(); }, Math.max(20, d[IMP.animI % d.length] || 100));
}
// Draw the picture (lw×lh real pixels) as large as fits, sharp on Retina screens. The image
// may be a scaled-down copy (frames of big GIFs). The stage grows to the picture's height.
function paintPic(cv, img, lw, lh, maxW, maxH, maxK = 12) {
  const dpr = window.devicePixelRatio || 1, k = Math.max(0.01, Math.min(maxW / lw, maxH / lh, maxK));
  const W = Math.max(1, Math.round(lw * k)), H = Math.max(1, Math.round(lh * k));
  if (cv.width !== Math.round(W * dpr) || cv.height !== Math.round(H * dpr)) {
    cv.width = Math.round(W * dpr); cv.height = Math.round(H * dpr); cv.style.width = W + 'px'; cv.style.height = H + 'px'; }
  const x = cv.getContext('2d'); x.setTransform(dpr, 0, 0, dpr, 0, 0);
  x.imageSmoothingEnabled = W * dpr < img.width; x.imageSmoothingQuality = 'high';
  x.clearRect(0, 0, W, H); x.drawImage(img, 0, 0, img.width, img.height, 0, 0, W, H);
  return {x, k, W, H};
}
function paintStage(id, steps) {
  const st = $(id + '-st'), cv = $(id); if (!st || !cv) return null;
  const [lw, lh] = dims(steps), img = picOf(steps);
  const maxW = st.clientWidth - 20, maxH = Math.max(140, Math.round(window.innerHeight * .42)) - 20;
  const sz = $(id + '-sz'); if (sz) sz.textContent = `${lw}×${lh}`;
  if (!img) { st.style.height = Math.round(Math.min(maxH, maxW * lh / lw) + 20) + 'px'; return null; }
  const r = paintPic(cv, img, lw, lh, maxW, maxH);
  st.style.height = (r.H + 20) + 'px'; cv.style.left = Math.round((maxW + 20 - r.W) / 2) + 'px'; cv.style.top = '10px';
  return r;
}
function stage(id, title) {
  return `<div class="ba-h" id="${id}-h"><b>${title}</b> <span class="mono dim" id="${id}-sz"></span><span style="flex:1"></span>
      ${id.endsWith('in') && IMP.info.frames > 1 ? `<button class="ghost small" id="pic-play">${IMP.paused ? 'Play' : 'Pause'}</button>` : ''}</div>
    <div class="ba-stage" id="${id}-st"><canvas id="${id}"></canvas></div>`;
}
function outBlock(id, title, verb) {
  return hasOut() ? `<div id="out-h"></div>${stage(id, title)}<p class="note final" id="${id}-final"></p>`
    : `<p class="note out-wait">Press <b>${verb}</b> and the result shows here.</p><p class="note final" id="${id}-final"></p>`;
}
function wireStage() {
  if ($('pic-play')) $('pic-play').onclick = (e) => { IMP.paused = !IMP.paused; e.target.textContent = IMP.paused ? 'Play' : 'Pause'; animTick(); };
  if (IMP.stageRO) IMP.stageRO.disconnect();
  let lastW = 0;
  IMP.stageRO = new ResizeObserver(() => { const w = $('i-pane') ? $('i-pane').clientWidth : 0; if (w !== lastW) { lastW = w; redrawPic(); } });
  IMP.stageRO.observe($('i-pane'));
  animTick();
}

function clampCrop(c, lock = IMP.lock) {   // keep inside the picture, at least 32 tall, and the panel shape when locked
  const W = srcW(), H = srcH();
  let w = Math.round(c.w), h = Math.round(c.h);
  const minH = Math.min(MIN_H, H), minW = Math.min(MIN_W, W);
  if (lock) {
    const a = aspect();
    h = Math.max(minH, h); w = Math.round(h * a);
    if (w > W) { w = W; h = Math.round(W / a); }
    if (h > H) { h = H; w = Math.round(H * a); }
    if (h < minH) { h = Math.min(H, minH); }
  } else { w = Math.max(minW, Math.min(W, w)); h = Math.max(minH, Math.min(H, h)); }
  const x = Math.max(0, Math.min(W - w, Math.round(c.x))), y = Math.max(0, Math.min(H - h, Math.round(c.y)));
  return {x, y, w, h};
}
function fitShape(c) {         // largest panel-shaped box centred on an existing box
  const W = srcW(), H = srcH(), a = aspect();
  let w = W, h = Math.round(W / a); if (h > H) { h = H; w = Math.round(H * a); }
  const cx = c ? c.x + c.w / 2 : W / 2, cy = c ? c.y + c.h / 2 : H / 2;
  return clampCrop({x: cx - w / 2, y: cy - h / 2, w, h}, true);
}
function exactBox() {          // exactly panel-sized, centred on the current box
  const c = IMP.crop, w = Math.min(IMP.w, srcW()), h = Math.min(32, srcH());
  const cx = c ? c.x + c.w / 2 : srcW() / 2, cy = c ? c.y + c.h / 2 : srcH() / 2;
  return {x: Math.round(Math.max(0, Math.min(srcW() - w, cx - w / 2))), y: Math.round(Math.max(0, Math.min(srcH() - h, cy - h / 2))), w, h};
}

function paneCrop(p) {
  const base = 'c' + JSON.stringify(inSteps());          // a box only makes sense on the picture it was drawn on
  if (IMP.cropBase !== base) { IMP.crop = null; IMP.cropBase = base; }
  if (!IMP.crop && hasOut()) { const l = IMP.steps[IMP.steps.length - 1]; IMP.crop = {x: l.x, y: l.y, w: l.w, h: l.h}; }
  p.innerHTML = historyBar() + `<div class="crop-tools">
      <span class="segs"><button class="seg ${!IMP.lock ? 'on' : ''}" id="c-free">Any shape</button><button class="seg ${IMP.lock ? 'on' : ''}" id="c-lock" title="Or hold Shift while dragging">Panel shape ${IMP.w}:32</button></span>
      <button class="ghost small" id="c-exact" title="A box exactly the panel's size">Box exactly ${IMP.w}×32</button>
      <button class="ghost small" id="c-max">Biggest panel-shaped box</button>
    </div>
    ${stage('c-in', inSteps().length ? 'Picture so far' : 'Original picture')}
    <div class="crop-num">X <input type="number" id="c-x"> Y <input type="number" id="c-y"> W <input type="number" id="c-w"> H <input type="number" id="c-h">
      <button class="accent" id="c-apply">Crop</button><button class="ghost small" id="c-clear">Clear box</button><span id="c-note" class="dim"></span></div>
    <p class="note">Drag a box like the rectangle tool in Photoshop. Hold <b>Shift</b> for the panel's shape. Drag inside it to move it, or drag an edge or corner to resize it. Or type an exact size in W and H, like 192 × 32. It can't be shorter than 32 pixels.</p>
    ${outBlock('c-out', 'Cropped picture', 'Crop')}`;
  const relock = (v) => { IMP.lock = v; $('c-free').classList.toggle('on', !v); $('c-lock').classList.toggle('on', v); };
  $('c-lock').onclick = () => { relock(true); if (IMP.crop) IMP.crop = fitShape(IMP.crop); drawCrop(); };
  $('c-free').onclick = () => relock(false);
  $('c-max').onclick = () => { relock(true); IMP.crop = fitShape(IMP.crop); drawCrop(); };
  $('c-exact').onclick = () => { relock(true); IMP.crop = exactBox(); drawCrop(); };
  $('c-clear').onclick = () => { IMP.crop = null; IMP.snapNote = ''; drawCrop(); };
  $('c-apply').onclick = () => { const c = IMP.crop; if (c) applyStep({t: 'crop', x: c.x, y: c.y, w: c.w, h: c.h}); };
  ['c-x', 'c-y', 'c-w', 'c-h'].forEach(id => $(id).onchange = () => {
    const c = {x: +$('c-x').value || 0, y: +$('c-y').value || 0, w: +$('c-w').value || srcW(), h: +$('c-h').value || srcH()};
    if (IMP.lock && (id === 'c-w' || id === 'c-h')) relock(false);   // typing a size means that size
    IMP.crop = clampCrop(c); drawCrop(); });
  wireHist(); wireCrop(); wireStage(); drawCrop();
}
function drawCrop() {
  if (!$('c-in')) return;
  const fin = $('c-out-final'); if (fin) fin.innerHTML = finalNote();
  if (hasOut()) paintStage('c-out', IMP.steps);
  const s = (id, v) => { const el = $(id); if (el && document.activeElement !== el) el.value = v; };
  const cc = IMP.crop;
  s('c-x', cc ? cc.x : ''); s('c-y', cc ? cc.y : ''); s('c-w', cc ? cc.w : ''); s('c-h', cc ? cc.h : '');
  const l = IMP.steps[IMP.steps.length - 1], same = hasOut() && cc && l.x === cc.x && l.y === cc.y && l.w === cc.w && l.h === cc.h;
  $('c-apply').disabled = !cc || (cc.w === srcW() && cc.h === srcH()) || same;
  $('c-note').innerHTML = IMP.snapNote ? `<b class="warnc">${IMP.snapNote}</b>` : '';
  const r = paintStage('c-in', inSteps()); if (!r) return;
  const {x, k, W, H} = r;
  const d = IMP.drag, c = d && d.box ? d.box : IMP.crop;
  if (c && c.w > 0 && c.h > 0) {
    const X = c.x * k, Y = c.y * k, Wd = c.w * k, Hd = c.h * k;
    x.fillStyle = 'rgba(0,0,0,.6)';
    x.fillRect(0, 0, W, Y); x.fillRect(0, Y + Hd, W, H - Y - Hd);
    x.fillRect(0, Y, X, Hd); x.fillRect(X + Wd, Y, W - X - Wd, Hd);
    const short = c.h < Math.min(MIN_H, srcH());
    x.lineWidth = 1;
    x.setLineDash([5, 4]); x.strokeStyle = '#000'; x.strokeRect(X + .5, Y + .5, Wd - 1, Hd - 1);
    x.lineDashOffset = 4.5; x.strokeStyle = short ? '#ffc857' : '#fff'; x.strokeRect(X + .5, Y + .5, Wd - 1, Hd - 1);
    x.setLineDash([]); x.lineDashOffset = 0;
    if (!d) { x.fillStyle = '#fff'; x.strokeStyle = '#000';
      for (const [hx, hy] of [[X, Y], [X + Wd, Y], [X, Y + Hd], [X + Wd, Y + Hd], [X + Wd / 2, Y], [X + Wd / 2, Y + Hd], [X, Y + Hd / 2], [X + Wd, Y + Hd / 2]]) {
        x.fillRect(hx - 4, hy - 4, 8, 8); x.strokeRect(hx - 4.5, hy - 4.5, 9, 9); } }
    if (d) {                                         // live size readout, like Photoshop's
      const t = `${c.w} × ${c.h}${short ? '  (needs 32 tall)' : ''}`;
      x.font = '600 11px JetBrains Mono, monospace'; const tw = x.measureText(t).width + 10;
      const lx = Math.max(2, Math.min(W - tw - 2, X + Wd + 6)), ly = Math.max(2, Math.min(H - 20, Y + Hd + 6));
      x.fillStyle = 'rgba(0,0,0,.8)'; x.fillRect(lx, ly, tw, 18); x.fillStyle = short ? '#ffc857' : '#fff'; x.fillText(t, lx + 5, ly + 13);
    }
  }
}

// Photoshop-style rectangle marquee, in the current picture's pixels.
//   drag outside the box -> a new box from the press point to the cursor (Shift: panel shape)
//   drag inside the box  -> move it        drag a corner -> resize it from the opposite corner
function wireCrop() {
  const cv = $('c-in');
  const toSrc = (e) => { const r = cv.getBoundingClientRect(), k = r.width / srcW();
    return {x: Math.max(0, Math.min(srcW(), (e.clientX - r.left) / k)), y: Math.max(0, Math.min(srcH(), (e.clientY - r.top) / k)), tol: 7 / k}; };
  const hit = (p) => {
    const c = IMP.crop; if (!c) return null;
    const cs = {nw: [c.x, c.y], ne: [c.x + c.w, c.y], sw: [c.x, c.y + c.h], se: [c.x + c.w, c.y + c.h]};
    for (const [n, [hx, hy]] of Object.entries(cs)) if (Math.abs(p.x - hx) <= p.tol && Math.abs(p.y - hy) <= p.tol) return n;
    const inX = p.x > c.x && p.x < c.x + c.w, inY = p.y > c.y && p.y < c.y + c.h;     // the four sides
    if (inX && Math.abs(p.y - c.y) <= p.tol) return 'n';
    if (inX && Math.abs(p.y - (c.y + c.h)) <= p.tol) return 's';
    if (inY && Math.abs(p.x - c.x) <= p.tol) return 'w';
    if (inY && Math.abs(p.x - (c.x + c.w)) <= p.tol) return 'e';
    return (p.x > c.x && p.x < c.x + c.w && p.y > c.y && p.y < c.y + c.h) ? 'move' : null;
  };
  const boxFrom = (ax, ay, px, py, lock) => {
    const W = srcW(), H = srcH(), dx = px - ax, dy = py - ay;
    let w = Math.abs(dx), h = Math.abs(dy);
    const maxW = dx >= 0 ? W - ax : ax, maxH = dy >= 0 ? H - ay : ay;
    if (lock) {
      const a = aspect();
      h = w / a;                                  // width follows the cursor; height comes from it
      if (w > maxW) { w = maxW; h = w / a; }
      if (h > maxH) { h = maxH; w = h * a; }
    } else { w = Math.min(w, maxW); h = Math.min(h, maxH); }
    w = Math.round(w); h = Math.round(h);
    return {x: Math.round(dx >= 0 ? ax : ax - w), y: Math.round(dy >= 0 ? ay : ay - h), w, h};
  };
  const finish = () => {
    const d = IMP.drag; if (!d) return; IMP.drag = null; IMP.snapNote = '';
    let b = d.box;
    if (d.mode === 'new' && (!b || (b.w < 3 && b.h < 3))) { IMP.crop = null; drawCrop(); return; }   // a click clears it
    if (b) {
      const minH = Math.min(MIN_H, srcH());
      if (b.h < minH) {                              // too short: grow from the anchor to 32 tall
        const a = d.lock ? aspect() : null;
        let h = minH, w = a ? Math.round(h * a) : Math.max(b.w, MIN_W);
        if (w > srcW()) { w = srcW(); if (a) h = Math.max(minH, Math.round(w / a)); }
        b = {x: d.ax !== undefined && b.x < d.ax ? b.x + b.w - w : b.x, y: d.ay !== undefined && b.y < d.ay ? b.y + b.h - h : b.y, w, h};
        IMP.snapNote = 'grown to 32 px tall, the minimum';
      }
      IMP.crop = clampCrop(b, !!d.lock);
    }
    drawCrop();
  };
  cv.onpointerdown = (e) => {
    if (e.button !== 0 || !picOf(inSteps())) return;
    e.preventDefault(); cv.setPointerCapture(e.pointerId);
    const p = toSrc(e), h = hit(p), c = IMP.crop;
    if (h === 'move') IMP.drag = {mode: 'move', ox: p.x - c.x, oy: p.y - c.y, box: {...c}};
    else if (h && h.length === 1) IMP.drag = {mode: 'edge', side: h, box: {...c}, start: {...c}};
    else if (h) IMP.drag = {mode: 'size', ax: h.includes('w') ? c.x + c.w : c.x, ay: h.includes('n') ? c.y + c.h : c.y, box: {...c}};
    else IMP.drag = {mode: 'new', ax: p.x, ay: p.y, box: null};
    drawCrop();
  };
  cv.onpointermove = (e) => {
    const p = toSrc(e), d = IMP.drag;
    if (d && !(e.buttons & 1)) { finish(); return; }
    if (!d) { const h = hit(p);
      cv.style.cursor = h === 'move' ? 'move' : h === 'n' || h === 's' ? 'ns-resize' : h === 'e' || h === 'w' ? 'ew-resize'
        : h ? (h === 'nw' || h === 'se' ? 'nwse-resize' : 'nesw-resize') : 'crosshair'; return; }
    if (d.mode === 'edge') {                       // move one side; the opposite side stays put
      const c = d.start, W = srcW(), H = srcH(), lock = IMP.lock || e.shiftKey, a = aspect();
      let x0 = c.x, y0 = c.y, x1 = c.x + c.w, y1 = c.y + c.h;
      if (d.side === 'n') y0 = Math.max(0, Math.min(y1 - 1, p.y)); if (d.side === 's') y1 = Math.min(H, Math.max(y0 + 1, p.y));
      if (d.side === 'w') x0 = Math.max(0, Math.min(x1 - 1, p.x)); if (d.side === 'e') x1 = Math.min(W, Math.max(x0 + 1, p.x));
      let b = {x: x0, y: y0, w: x1 - x0, h: y1 - y0};
      if (lock) {                                  // keep the panel shape, centred on the other axis
        if (d.side === 'n' || d.side === 's') { const nw = b.h * a; b = {...b, x: c.x + c.w / 2 - nw / 2, w: nw}; }
        else { const nh = b.w / a; b = {...b, y: c.y + c.h / 2 - nh / 2, h: nh}; }
      }
      d.lock = lock;
      d.box = {x: Math.round(b.x), y: Math.round(b.y), w: Math.round(b.w), h: Math.round(b.h)};
      if (d.side === 'n') d.ay = c.y + c.h; if (d.side === 'w') d.ax = c.x + c.w;
      drawCrop(); return;
    }
    if (d.mode === 'move') {
      const c = d.box;
      d.box = {...c, x: Math.round(Math.max(0, Math.min(srcW() - c.w, p.x - d.ox))), y: Math.round(Math.max(0, Math.min(srcH() - c.h, p.y - d.oy)))};
    } else { d.lock = IMP.lock || e.shiftKey; d.box = boxFrom(d.ax, d.ay, p.x, p.y, d.lock); }
    drawCrop();
  };
  cv.onpointerup = finish; cv.onpointercancel = finish; cv.onlostpointercapture = finish;
}

function paneResize(p) {
  const W0 = srcW(), H0 = srcH(), base = 'r' + JSON.stringify(inSteps());
  if (IMP.rsBase !== base) { IMP.rs = null; IMP.rsBase = base; }
  if (!IMP.rs) { const l = IMP.steps[IMP.steps.length - 1]; IMP.rs = hasOut() ? {w: l.w, h: l.h} : {w: W0, h: H0}; if (hasOut()) IMP.method = l.method || IMP.method; }
  const z = IMP.rs, [fw, fh] = dims(IMP.steps);
  const opt = (name, v, title, desc) => `<label class="radio ${IMP[name] === v ? 'on' : ''}"><input type="radio" name="${name}" value="${v}" ${IMP[name] === v ? 'checked' : ''}><b>${title}</b><span>${desc}</span></label>`;
  const shaped = Math.abs(fw / fh / aspect() - 1) < 0.03;
  p.innerHTML = historyBar() + stage('r-in', inSteps().length ? 'Picture so far' : 'Original picture') + `
    <div class="rs-ctl">
      <span class="pre-row">New size W <input type="number" id="p-w" min="1" max="2000" value="${z.w}"> × H <input type="number" id="p-h" min="1" max="2000" value="${z.h}">
        <span class="dim" id="p-pct"></span></span>
      <label class="toggle"><input type="checkbox" id="p-lock" ${IMP.preLock ? 'checked' : ''}> Keep proportions</label>
      <label class="dim">Method <select id="p-method">
        ${[['lanczos', 'Smooth (photos)'], ['nearest', 'Sharp pixels (pixel art, text)'], ['box', 'Averaging'], ['bilinear', 'Bilinear'], ['bicubic', 'Bicubic']]
          .map(([v, t]) => `<option value="${v}" ${IMP.method === v ? 'selected' : ''}>${t}</option>`).join('')}</select></label>
      <button class="accent" id="r-apply">Resize</button>
    </div>
    ${outBlock('r-out', 'Resized picture', 'Resize')}
    ${shaped ? '' : `<div class="rs-final"><p class="note">It still isn't the panel's shape, so on the panel it's:</p><div class="radios row">
        ${opt('fit', 'crop', 'Fill, trim the edges', 'Center it and cut off what sticks out')}
        ${opt('fit', 'stretch', 'Stretch', 'Squash it to fill the panel')}
        ${opt('fit', 'fit', 'Fit, with bars', 'Show all of it, bars on the sides')}
        ${opt('fit', 'original', 'Original size', 'No resizing, the middle of it')}</div><p class="note">The preview at the bottom shows the result.</p></div>`}`;
  p.querySelectorAll('input[type=radio]').forEach(r => r.onchange = () => {     // no rebuild, so the page doesn't jump
    IMP[r.name] = r.value;
    p.querySelectorAll(`input[name=${r.name}]`).forEach(o => o.closest('.radio').classList.toggle('on', o.checked));
    const fin = $('r-out-final'); if (fin) fin.innerHTML = finalNote();
    refresh(true); });
  const ratio = H0 / W0, clampZ = (w, h) => ({w: Math.max(1, Math.min(2000, Math.round(w))), h: Math.max(1, Math.min(2000, Math.round(h)))});
  const set = (zz) => { IMP.rs = zz; $('p-w').value = zz.w; $('p-h').value = zz.h; drawResize(); };
  $('p-w').oninput = (e) => { const w = +e.target.value; if (w > 0) set(clampZ(w, IMP.preLock ? w * ratio : IMP.rs.h)); };
  $('p-h').oninput = (e) => { const h = +e.target.value; if (h > 0) set(clampZ(IMP.preLock ? h / ratio : IMP.rs.w, h)); };
  $('p-lock').onchange = (e) => { IMP.preLock = e.target.checked; };
  $('p-method').onchange = (e) => { IMP.method = e.target.value; drawResize(); };
  $('r-apply').onclick = () => { const r = IMP.rs; applyStep({t: 'resize', w: r.w, h: r.h, method: IMP.method}); };
  wireHist(); wireStage(); drawResize();
}
function drawResize() {
  if (!$('r-in')) return;
  const fin = $('r-out-final'); if (fin) fin.innerHTML = finalNote();
  const z = IMP.rs, same = z.w === srcW() && z.h === srcH();
  const l = IMP.steps[IMP.steps.length - 1], done = hasOut() && l.w === z.w && l.h === z.h && (l.method || 'lanczos') === IMP.method;
  $('p-pct').textContent = same ? '(same size)' : `(${Math.round(z.w / srcW() * 100)}% × ${Math.round(z.h / srcH() * 100)}%)`;
  $('r-apply').disabled = same || done;
  paintStage('r-in', inSteps());
  if (hasOut()) paintStage('r-out', IMP.steps);
}

// Frames -----------------------------------------------------------------------
function paneFrames(p) {
  const n = IMP.frames.length, d = impDelay();
  p.innerHTML = `<div class="fr-tools">
      <div class="fr-row"><b>Range</b> From <input type="number" id="r-from" min="1" max="${n}" value="1"> To <input type="number" id="r-to" min="1" max="${n}" value="${n}">
        <button class="skipb" id="r-skip">Skip range</button><button class="enb" id="r-en">Enable range</button>
        <span class="sep"></span><b>Every</b> <input type="number" id="r-n" min="2" max="50" value="2">
        <button class="skipb" id="r-skipn">Skip every N-th</button><button class="enb" id="r-enn">Enable every N-th</button>
        <button class="ghost small" id="r-all">Enable all</button></div>
      <div class="fr-row"><label class="toggle"><input type="checkbox" id="r-rev" ${IMP.reverse ? 'checked' : ''}> Reverse</label>
        <label class="toggle"><input type="checkbox" id="r-pp" ${IMP.pingpong ? 'checked' : ''}> Ping-pong (forward, then back)</label>
        <span class="sep"></span>
        ${IMP.w === 64 ? '<span class="dim">LED always plays at 100 ms per frame (10 fps).</span>' :
        `<b>Frame time</b> <input type="number" id="r-delay" min="${RULES.delayMin}" max="${RULES.delayMax}" value="${d}"> ms <span class="dim" id="r-fps">(${(1000 / d).toFixed(1)} fps)</span>
        <label class="toggle"><input type="checkbox" id="r-keep" ${IMP.keepSpeed ? 'checked' : ''} ${n > 1 ? '' : 'disabled'}> Keep the original speed</label>`}</div>
      <p class="note">The panel shows every frame for the same time. To hold a frame longer, give it copies.</p>
      ${autoNote() ? `<p class="note hl">${autoNote()}</p>` : ''}
    </div>
    <div class="fr-grid" id="r-grid"></div>`;
  const rng = () => [Math.max(1, +$('r-from').value || 1) - 1, Math.min(n, +$('r-to').value || n) - 1];
  const set = (fn) => { IMP.frames.forEach(fn); IMP.framesTouched = true; afterFrames(); };
  $('r-skip').onclick = () => { const [a, b] = rng(); set((f, i) => { if (i >= a && i <= b) f.on = false; }); };
  $('r-en').onclick = () => { const [a, b] = rng(); set((f, i) => { if (i >= a && i <= b) f.on = true; }); };
  $('r-skipn').onclick = () => { const k = Math.max(2, +$('r-n').value || 2); set((f, i) => { if (i % k === k - 1) f.on = false; }); };
  $('r-enn').onclick = () => { const k = Math.max(2, +$('r-n').value || 2); set((f, i) => { if (i % k === 0) f.on = true; }); };
  $('r-all').onclick = () => set(f => { f.on = true; });
  $('r-rev').onchange = (e) => { IMP.reverse = e.target.checked; afterFrames(); };
  $('r-pp').onchange = (e) => { IMP.pingpong = e.target.checked; afterFrames(); };
  if ($('r-delay')) {
    $('r-delay').onchange = (e) => { IMP.keepSpeed = false; IMP.delay = Math.max(RULES.delayMin, Math.min(RULES.delayMax, +e.target.value || 100)); afterFrames(); };
    $('r-keep').onchange = (e) => { IMP.keepSpeed = e.target.checked; if (!IMP.keepSpeed) IMP.delay = speedDelay(); afterFrames(); };
  }
  $('r-grid').onclick = (e) => {
    const b = e.target.closest('[data-act]'); if (!b) return; const f = IMP.frames[+b.dataset.i];
    if (b.dataset.act === 'skip') f.on = !f.on;
    else if (b.dataset.act === 'copy') { f.copies = Math.min(10, f.copies + 1); f.on = true; }
    else if (b.dataset.act === 'uncopy') f.copies = Math.max(1, f.copies - 1);
    IMP.framesTouched = true; afterFrames();
  };
  renderGrid();
}
function renderGrid() {
  const g = $('r-grid'); if (!g) return;
  const tw = Math.min(IMP.w * (IMP.w === 64 ? 2 : 1), 192);
  g.style.gridTemplateColumns = `repeat(auto-fill, minmax(${tw + 18}px, 1fr))`;
  g.innerHTML = IMP.frames.map((f, i) => `<div class="fr-card ${f.on ? '' : 'off'}">
      <div class="fr-num">${i + 1}${f.copies > 1 ? ` <em>×${f.copies}</em>` : ''}</div>
      ${IMP.thumbs[i] ? `<img src="${IMP.thumbs[i]}" style="width:${tw}px">` : `<div class="fr-ph" style="width:${tw}px"></div>`}
      <div class="fr-btns"><button class="${f.on ? 'skipb' : 'enb'}" data-act="skip" data-i="${i}">${f.on ? 'skip' : 'enable'}</button>
        <button class="enb" data-act="copy" data-i="${i}" title="Show this frame one more time">copy</button>
        ${f.copies > 1 ? `<button class="ghost small" data-act="uncopy" data-i="${i}" title="Remove a copy">−</button>` : ''}</div></div>`).join('');
}
function autoNote() {
  if (IMP.autoEvery < 2 || IMP.framesTouched) return '';
  const nth = IMP.autoEvery === 2 ? '2nd' : IMP.autoEvery === 3 ? '3rd' : IMP.autoEvery + 'th';
  return `This file has ${IMP.frames.length} frames and a GIF can hold ${RULES.maxFrames}, so only every ${nth} frame is used. The speed is kept. Change it on the Frames tab.`;
}
function afterFrames() {
  if (IMP.tab === 'frames') { renderGrid(); const d = impDelay();
    if ($('r-delay')) { $('r-delay').value = d; $('r-fps').textContent = `(${(1000 / d).toFixed(1)} fps)`; } }
  refresh(false);
}

// Adjust -----------------------------------------------------------------------
function paneAdjust(p) {
  const sl = (k, l) => `<label class="imp-sl"><span>${l}</span><input type="range" data-k="${k}" min="0" max="200" value="${IMP[k]}"><em>${IMP[k]}%</em></label>`;
  p.innerHTML = `<div class="adj">
    ${sl('bri', 'Brightness')}${sl('con', 'Contrast')}${sl('sat', 'Saturation')}
    <label class="imp-sl"><span>Steady pixels</span><input type="range" id="a-st" min="0" max="40" value="${IMP.steady}"><em>${IMP.steady || 'off'}</em></label>
    <label class="imp-sl"><span>Max colors</span><select id="a-col">${[0, 128, 64, 48, 32, 24, 16, 8, 4].map(v => `<option value="${v}" ${IMP.colors === v ? 'selected' : ''}>${v || 'All'}</option>`).join('')}</select><em></em></label>
    <p class="note">LEDs look washed out with dull colors, so a little extra saturation often helps.<br>
      <b>Smaller file:</b> fewer colors, or Steady pixels, which stops pixels that barely change between frames from flickering. That shrinks video and photo GIFs a lot.</p>
    <button class="ghost small" id="a-reset">Reset</button></div>`;
  p.querySelectorAll('input[type=range]').forEach(r => r.oninput = () => { IMP[r.dataset.k] = +r.value; r.nextElementSibling.textContent = r.value + '%'; refresh(true); });
  $('a-col').onchange = (e) => { IMP.colors = +e.target.value; refresh(true); };
  $('a-st').oninput = (e) => { IMP.steady = +e.target.value; e.target.nextElementSibling.textContent = IMP.steady || 'off'; refresh(false); };
  $('a-reset').onclick = () => { Object.assign(IMP, {bri: 100, con: 100, sat: 100, colors: 0, steady: 0}); paneAdjust(p); refresh(true); };
}

// ---- result: render (debounced), animate, stats
function refresh(look) {
  clearTimeout(IMP.renderT);
  IMP.renderT = setTimeout(() => runRender(look), look ? 250 : 120);
  const on = baseCount(); $('i-fcount').textContent = `${impSeq().length}/${IMP.frames.length}`;
}
async function runRender(look) {
  if (!IMP.token) return;
  const lk = Object.assign({}, lookOpts()); delete lk.steady;
  const key = JSON.stringify([IMP.w, lk]);
  const wantFrames = key !== IMP.look;
  const seq = impSeq();
  const r = await api('/stage-render', {token: IMP.token, w: IMP.w, opts: lookOpts(), seq, replace: IMP.replace, frames: wantFrames});
  if (!r.ok) { $('i-stats').textContent = r.error; return; }
  if (r.frames) {
    IMP.look = key;
    IMP.thumbs = r.frames;
    IMP.imgs = await Promise.all(r.frames.map(u => new Promise(res => { const im = new Image(); im.onload = () => res(im); im.onerror = () => res(null); im.src = u; })));
    if (IMP.tab === 'frames') renderGrid();
  }
  IMP.seqImgs = r.seqFrames ? await Promise.all(r.seqFrames.map(u => new Promise(res => { const im = new Image(); im.onload = () => res(im); im.onerror = () => res(null); im.src = u; }))) : null;
  const total = r.existing + r.fits, bytes = r.bytes;
  const st = bytes > RULES.maxGz || r.over ? 'over' : bytes > RULES.warnGz ? 'warn' : 'ok';
  $('i-outhead').innerHTML = `<b>What the ${LABEL[IMP.w]} ${IMP.w}×32 panel will show</b> · with everything you've set, at device speed`;
  $('i-shrunk').innerHTML = IMP.shrunk ? ` · <span class="okc">Shrunk: ${IMP.shrunk}</span> <button class="linkb" id="i-unshrink">Undo</button>` : '';
  if ($('i-unshrink')) $('i-unshrink').onclick = undoShrink;
  const used = IMP.frames.length > 1 ? `${seq.length} of ${IMP.frames.length} frames` : `${seq.length} frame${seq.length === 1 ? '' : 's'}`;
  $('i-stats').innerHTML = `<span class="${st}">${used}${r.existing ? ` + ${r.existing} already there` : ''} · file ${kb(bytes)} (limit ${RULES.maxGz / 1000} KB)</span>` +
    (r.over ? `<br><span class="over">${r.over} won't fit, the limit is ${RULES.maxFrames}. Skip some on the Frames tab.</span>` :
     bytes > RULES.maxGz ? `<br><span class="over">Too big for the device. Press Shrink to fit, or crop smaller / skip frames.</span>` :
     `<br><span class="dim">${impDelay()} ms per frame · ${(seq.length * impDelay() / 1000).toFixed(1)} s</span>`) +
    (autoNote() ? `<br><span class="dim">Every ${IMP.autoEvery === 2 ? '2nd' : IMP.autoEvery + 'th'} frame used automatically (${IMP.frames.length} is over ${RULES.maxFrames}). See Frames.</span>` : '');
  $('i-shrink').style.display = (bytes > RULES.warnGz || r.over) ? '' : 'none';
  $('i-go').textContent = seq.length ? `Add ${Math.min(seq.length, r.fits)} frame${seq.length === 1 ? '' : 's'} to ${LABEL[IMP.w]}` : 'Add frames';
  $('i-go').disabled = !seq.length || !r.fits;
  startPlay();
}
function startPlay() {
  clearTimeout(IMP.playT);
  const cv = $('i-out'); if (!cv || !IMP.imgs) return;
  const seq = impSeq(), x = cv.getContext('2d');
  const k = Math.max(1, Math.min(Math.floor(((cv.parentElement.clientWidth || 600) - 20) / IMP.w), IMP.w === 64 ? 5 : 3));
  cv.width = IMP.w * k; cv.height = 32 * k; x.imageSmoothingEnabled = false;
  const step = () => {
    if (!$('i-out')) return;
    x.fillStyle = '#000'; x.fillRect(0, 0, cv.width, cv.height);
    if (seq.length) {
      const im = IMP.seqImgs && IMP.seqImgs.length ? IMP.seqImgs[IMP.playI % IMP.seqImgs.length] : IMP.imgs[seq[IMP.playI % seq.length]];
      if (im) x.drawImage(im, 0, 0, cv.width, cv.height); IMP.playI++; }
    IMP.playT = setTimeout(step, impDelay());
  };
  step();
}
function thinSeqs() {           // frame order when only every k-th kept frame stays, k = 1..6
  const save = IMP.frames.map(f => f.on), out = [];
  for (let k = 1; k <= 6; k++) {
    let pos = 0; IMP.frames.forEach((f, i) => { if (save[i]) { f.on = pos % k === 0; pos++; } });
    out.push(impSeq()); IMP.frames.forEach((f, i) => { f.on = save[i]; });
  }
  return out;
}
async function shrinkToFit() {
  const b = $('i-shrink'); b.disabled = true; b.textContent = 'Shrinking…';
  const r = await api('/stage-shrink', {token: IMP.token, w: IMP.w, opts: lookOpts(), seqs: thinSeqs(), replace: IMP.replace});
  b.disabled = false; b.textContent = 'Shrink to fit';
  if (!r.ok) { status(r.error, 'bad'); $('i-stats').insertAdjacentHTML('beforeend', `<br><span class="over">${esc(r.error)}</span>`); return; }
  IMP.shrinkUndo = {colors: IMP.colors, steady: IMP.steady, on: IMP.frames.map(f => f.on), delay: IMP.delay, shrunk: IMP.shrunk, touched: IMP.framesTouched};
  const parts = [];
  if (r.colors !== IMP.colors) parts.push(`${r.colors} colors`);
  if (r.steady !== IMP.steady) parts.push(`steady pixels ${r.steady}`);
  if (r.k > 1) {
    let pos = 0; IMP.frames.forEach(f => { if (f.on) { f.on = pos % r.k === 0; pos++; } });
    IMP.framesTouched = true;
    if (!IMP.keepSpeed) IMP.delay = Math.min(RULES.delayMax, IMP.delay * r.k);
    parts.push(`every ${r.k === 2 ? '2nd' : r.k === 3 ? '3rd' : r.k + 'th'} frame`);
  }
  IMP.colors = r.colors; IMP.steady = r.steady;
  IMP.shrunk = parts.join(', ') || 'already fits';
  renderPane(); refresh(true);
}
function undoShrink() {
  const u = IMP.shrinkUndo; if (!u) return;
  IMP.colors = u.colors; IMP.steady = u.steady; IMP.delay = u.delay; IMP.frames.forEach((f, i) => { f.on = u.on[i]; });
  IMP.shrunk = u.shrunk; IMP.framesTouched = u.touched; IMP.shrinkUndo = null; renderPane(); refresh(true);
}
async function commitImport() {
  const seq = impSeq(); if (!seq.length) return;
  $('i-go').disabled = true; $('i-go').textContent = 'Adding…';
  const w = IMP.w;
  const r = await api('/stage-commit', {token: IMP.token, w, opts: lookOpts(), seq, replace: IMP.replace,
    delay: w === 64 ? null : impDelay()});
  if (!r.ok) { $('i-stats').textContent = r.error; $('i-go').disabled = false; return; }
  IMP.done.push(w);
  S.w = w; await reloadKeep(0); fillSettings();
  status(r.message, r.dropped ? 'bad' : 'ok');
  const miss = missingSizes();
  // Every size of the GIF needs frames, so offer the next empty one from the same file.
  // Frame choices carry over; the crop is re-shaped for that panel.
  $('modal').classList.add('fin'); $('i-go').textContent = 'Added';
  const made = S.widths.filter(x => (S.versions[x] || []).length);
  const pvs = `<div class="fin-pv">${made.map(x => `<div><span>${LABEL[x]} ${x}×32${x === w ? ' · just added' : ''}</span><canvas data-fw="${x}"></canvas></div>`).join('')}</div>`;
  if (!miss.length) {
    $('i-pane').innerHTML = `<div class="imp-next"><b>${esc(r.message)}</b>
      <p>Every size of this GIF has frames now. Here's how each one plays:</p>${pvs}
      <div class="btns" style="justify-content:flex-start"><button class="accent" id="n-done">Done</button></div></div>`;
    $('n-done').onclick = closeModal;
  } else {
    const next = miss[0];
    $('i-pane').innerHTML = `<div class="imp-next"><b>${esc(r.message)}</b>
      <p class="needs">Next: the <b>${LABEL[next]} ${next}×32</b> version. ${miss.length > 1 ? `${miss.length} sizes still need frames.` : 'It still needs frames.'}
      The GIF can't be exported until every size has its own.</p>
      <p>Your frame choices carry over. Crop and resize start from the original again, since this panel is a different shape.</p>${pvs}
      <div class="btns" style="justify-content:flex-start"><button class="accent" id="n-go">Make ${LABEL[next]} ${next}×32</button></div></div>`;
    $('n-go').onclick = () => { IMP.tab = 'crop'; switchTarget(next); };
  }
  playFinished();
  renderTargets(); $('i-go').disabled = true;
}

// ---- drag and drop (files or a whole folder)
let dragDepth = 0;
const isFileDrag = (e) => e.dataTransfer && [...e.dataTransfer.types].includes('Files');
window.addEventListener('dragenter', (e) => { if (!S.slug || !isFileDrag(e)) return; dragDepth++; $('drop').classList.remove('gs-hidden'); });
window.addEventListener('dragleave', (e) => { if (!isFileDrag(e)) return; if (--dragDepth <= 0) { dragDepth = 0; $('drop').classList.add('gs-hidden'); } });
window.addEventListener('dragover', (e) => { if (isFileDrag(e)) e.preventDefault(); });
window.addEventListener('drop', async (e) => { if (!isFileDrag(e)) return; e.preventDefault(); dragDepth = 0; $('drop').classList.add('gs-hidden');
  if (!S.slug) return;
  const files = await droppedFiles(e.dataTransfer);
  if (files.length) stageFiles(files); else status('No images in what you dropped', 'bad'); });
async function droppedFiles(dt) {
  const entries = [...dt.items].map(i => i.webkitGetAsEntry && i.webkitGetAsEntry()).filter(Boolean);
  if (!entries.length) return [...dt.files].filter(f => IMG_EXT.test(f.name));
  const out = [];
  const walk = async (en) => {
    if (en.isFile) { const f = await new Promise(r => en.file(r, () => r(null))); if (f && IMG_EXT.test(f.name)) out.push(f); return; }
    const rd = en.createReader(); let batch;
    do { batch = await new Promise(r => rd.readEntries(r, () => r([]))); for (const c of batch) await walk(c); } while (batch.length);
  };
  for (const en of entries) await walk(en);
  return out;
}

// ---------- copy from another size -------------------------------------------
function askCopy() {
  const others = S.widths.filter(w => w !== S.w && (S.versions[w] || []).length);
  if (!others.length) return;
  const n = frames().length;
  modal(`<h2>Copy from another size</h2>
    <p>Fills <b>${LABEL[S.w]} (${S.w}×32)</b> with the frames of another size, as a starting point. Shrinking pixel art rarely looks right, so plan to touch it up.${n ? ` <b>This replaces its ${n} current frame${n === 1 ? '' : 's'}.</b>` : ''}</p>
    <label class="gs-field"><span>Copy from</span><select id="m-from">${others.map(w => `<option value="${w}">${LABEL[w]} (${w}×32)</option>`).join('')}</select></label>
    <label class="gs-field"><span>How</span><select id="m-how">
      <option value="crop">Crop the center (pixels stay sharp)</option><option value="fit">Shrink to fit (whole picture, softer)</option></select></label>
    <div class="btns"><button class="ghost" onclick="closeModal()">Cancel</button><button class="accent" id="m-copy">Copy frames</button></div>`);
  $('m-copy').onclick = async () => {
    await flushSaves();
    const r = await api('/copy-version', {from: Number($('m-from').value), to: S.w, mode: $('m-how').value});
    closeModal(); if (!r.ok) { status(r.error, 'bad'); return; }
    await reloadKeep(0); status(`Copied ${r.frames} frames`, 'ok');
  };
}
$('e-copy').onclick = askCopy; $('f-copy').onclick = askCopy;

// ---------- settings ---------------------------------------------------------
function fillSettings() {
  const m = S.meta;
  $('s-cat').innerHTML = catOptions(m.category || ''); $('s-cat').classList.toggle('need', !m.category);
  $('s-author').value = m.author || '';
  $('s-delay').value = m.delay; $('s-cycles').value = m.cycles; $('s-bg').value = m.background.toLowerCase();
  $('s-scroll').checked = m.targets.includes('scroll'); $('s-led').checked = m.targets.includes('led');
  const fps = (1000 / m.delay).toFixed(m.delay >= 100 ? 0 : 1);
  $('s-delay').disabled = !m.targets.includes('scroll');
  $('s-note').textContent = (m.targets.includes('scroll') ? `Scroll plays ${fps} frames per second. ` : '') +
    (m.targets.includes('led') ? 'LED always plays at 10 frames per second, whatever this is set to. ' : '') +
    'Background is used by the eraser, new frames, and imports.';
}
async function saveMeta(patch) {
  const r = await api('/save', patch);
  if (!r.ok) { status(r.error, 'bad'); fillSettings(); return false; }
  Object.assign(S.meta, patch);
  if (patch.delay !== undefined) S.meta.delay = Math.max(RULES.delayMin, Math.min(RULES.delayMax, Number(patch.delay) || 100));
  if (patch.cycles !== undefined) S.meta.cycles = Math.max(RULES.cyclesMin, Math.min(RULES.cyclesMax, Number(patch.cycles) || 3));
  fillSettings(); status('Saved', 'ok'); return true;
}
$('s-cat').onchange = (e) => { if (e.target.value) saveMeta({category: e.target.value}); else fillSettings(); };
$('s-author').onchange = (e) => { rememberAuthor(e.target.value.trim()); saveMeta({author: e.target.value.trim()}); };
$('s-delay').onchange = (e) => saveMeta({delay: Number(e.target.value)});
$('s-cycles').onchange = (e) => saveMeta({cycles: Number(e.target.value)});
$('s-bg').onchange = (e) => saveMeta({background: e.target.value.toUpperCase()});
async function setTargets() {
  const t = []; if ($('s-scroll').checked) t.push('scroll'); if ($('s-led').checked) t.push('led');
  if (await saveMeta({targets: t})) { await reloadKeep(); refreshList(); }
}
$('s-scroll').onchange = setTargets; $('s-led').onchange = setTargets;

// ---------- device preview ---------------------------------------------------
const pv = $('pv'), pctx = pv.getContext('2d');
let pvI = 0, pvT = null;
function drawPreview() {
  const fr = frames(); if (!fr.length) { pv.width = 268; pv.height = 40; pctx.fillStyle = '#000'; pctx.fillRect(0, 0, 268, 40);
    $('pvinfo').textContent = 'No frames yet'; return; }
  const w = S.w, avail = 268, p = Math.max(1, Math.min(6, Math.floor(avail / w * 2) / 2));
  pv.width = Math.round(w * p); pv.height = Math.round(32 * p);
  const f = fr[pvI % fr.length].img;
  pctx.fillStyle = '#000'; pctx.fillRect(0, 0, pv.width, pv.height);
  const dot = p >= 3 ? p - 1 : p;
  for (let y = 0; y < 32; y++) for (let x = 0; x < w; x++) {
    const i = (y * w + x) * 4, r = f.data[i], g = f.data[i+1], b = f.data[i+2];
    if (!(r | g | b)) continue;
    pctx.fillStyle = `rgb(${r},${g},${b})`; pctx.fillRect(x * p, y * p, dot, dot);
  }
  const ms = frameMs(w), total = fr.length * ms / 1000;
  $('pvinfo').textContent = `${pvI % fr.length + 1}/${fr.length} · ${ms} ms · ${total.toFixed(1)} s × ${S.meta.cycles} per turn`;
}
function tick() {
  clearTimeout(pvT); if (!S.slug) return;
  drawPreview();
  if (S.playing && frames().length) { pvI = (pvI + 1) % frames().length; pvT = setTimeout(tick, frameMs(S.w)); }
}
function togglePlay() { S.playing = !S.playing; $('pvplay').textContent = S.playing ? 'Pause' : 'Play'; if (!S.playing) pvI = S.cur; tick(); }
$('pvplay').onclick = togglePlay;

// ---------- budget -----------------------------------------------------------
let budT = null;
function refreshBudget() { clearTimeout(budT); budT = setTimeout(async () => {
  const r = await api('/budget'); if (!r.ok) return; S.budget = r; renderBudget(); renderTabs(); }, 250); }
function renderBudget() {
  const v = S.budget.versions;
  $('budget').innerHTML = S.widths.map(w => {
    const b = v[w] || {frames: 0, bytes: 0, state: 'empty'};
    const pct = Math.min(100, b.bytes / RULES.maxGz * 100);
    const cls = b.state === 'over' ? 'over' : b.state === 'warn' ? 'warn' : '';
    const sub = b.state === 'over' ? 'Over the limit. The device will skip this version.'
      : b.state === 'warn' ? 'Close to the limit.' : b.state === 'empty' ? 'No frames yet.' : 'Fits.';
    return `<div class="bud"><div class="bud-top"><b>${LABEL[w]} ${w}</b><span>${kb(b.bytes)} / ${RULES.maxGz / 1000} KB</span></div>
      <div class="bar"><i class="${cls}" style="width:${pct}%"></i></div>
      <div class="bud-sub">${b.frames} / ${RULES.maxFrames} frames · ${sub}</div></div>`;
  }).join('');
}

// ---------- export -----------------------------------------------------------
$('exportbtn').onclick = async () => {
  if (!S.slug) return;
  await flushSaves(); status('Checking…');
  const r = await api('/export', {});
  if (!r.ok && r.problems) {
    status('Fix a few things first', 'bad');
    modal(`<h2>Almost there</h2><p>Fix these, then export again.</p><ul>${r.problems.map(p => `<li>${esc(p)}</li>`).join('')}</ul>
      <div class="btns"><button class="accent" onclick="closeModal()">OK</button></div>`);
    return;
  }
  if (!r.ok) { status(r.error, 'bad'); return; }
  status('Exported', 'ok');
  modal(`<h2>Exported</h2><p>Saved to <span class="mono">${esc(r.folder)}</span></p>
    ${r.files.map(f => `<div class="dlrow"><span><b>${esc(f.label)}</b> <span class="dim">· ${f.frames} frames · ${kb(f.bytes)} on device</span></span>
      <a href="${BASE}/file?gif=${encodeURIComponent(S.slug)}&name=${encodeURIComponent(f.name)}">Download</a></div>`).join('')}
    <div class="btns"><button class="accent" onclick="closeModal()">Done</button></div>`);
};

// ---------- validate & submit -----------------------------------------------
$('submitbtn').onclick = async () => {
  if (!S.slug) return;
  await flushSaves(); status('Checking…');
  const c = await api('/check', {});
  if (!c.ok) {
    status('Fix a few things first', 'bad');
    modal(`<h2>Almost there</h2><p>Fix these, then submit again.</p><ul>${(c.problems || [c.error || 'Check failed.']).map(p => `<li>${esc(p)}</li>`).join('')}</ul>
      <div class="btns"><button class="accent" onclick="closeModal()">OK</button></div>`);
    return;
  }
  status('Ready to submit', 'ok');
  modal(`<h2>Submit your GIF</h2>
    <p>It passed every check. You don't need to know git, Studio does it with the GitHub sign-in you already use:</p>
    <ol class="pubsteps">
      <li>Make sure you have your own <b>fork</b> of the catalog on GitHub, and create one if you don't.</li>
      <li>Push <b>${esc(c.slug)}</b> (its frames and a preview of each size) to your fork on its own branch.</li>
      <li>Open a <b>pull request</b> to add it to the Glance GIF catalog.</li>
    </ol>
    <p class="dim" style="font-size:12.5px">Nothing goes live automatically. The Glance team reviews every GIF, and once it's approved it shows up in the Glance app's GIF list.</p>
    <label class="pubagree"><input type="checkbox" id="subagree"><span>I made this GIF or have the right to share it, and Studio can run these git and GitHub steps for me.</span></label>
    <div id="subprog" class="dim" style="font-size:13px;min-height:18px"></div>
    <div class="btns"><button class="ghost" id="subcancel" onclick="closeModal()">Cancel</button>
      <button class="accent" id="subgo" disabled>Publish</button></div>`);
  $('subagree').onchange = (e) => { $('subgo').disabled = !e.target.checked; };
  $('subgo').onclick = async () => {
    $('subgo').disabled = true; $('subcancel').disabled = true; $('subagree').disabled = true;
    $('subprog').className = 'dim'; $('subprog').textContent = 'Publishing… creating your fork the first time can take a few seconds.';
    status('Publishing…');
    const r = await api('/submit', {});
    if (r.ok) {
      status(r.message, 'ok');
      $('subprog').className = 'pubok';
      $('subprog').innerHTML = 'Your pull request is open. ' + (r.pr_url ? `<a href="${esc(r.pr_url)}" target="_blank" rel="noopener">View it on GitHub &#8599;</a>` : '');
      $('subcancel').hidden = true; $('subgo').textContent = 'Done'; $('subgo').disabled = false; $('subgo').onclick = closeModal;
    } else {
      status(r.message || 'Publishing didn’t finish.', 'bad');
      $('subprog').className = 'gs-err';
      $('subprog').innerHTML = esc(r.message || 'Publishing didn’t finish.') + ((r.problems || []).length ? '<ul>' + r.problems.map(p => `<li style="white-space:pre-wrap">${esc(p)}</li>`).join('') + '</ul>' : '');
      $('subcancel').disabled = false; $('subagree').disabled = false; $('subgo').disabled = !$('subagree').checked;
    }
  };
};

// ---------- keyboard ---------------------------------------------------------
document.addEventListener('keydown', (e) => {
  if (!S.slug || !$('mbg').classList.contains('gs-hidden')) { if (e.key === 'Escape') closeModal(); return; }
  if (/^(INPUT|SELECT|TEXTAREA)$/.test(document.activeElement.tagName)) return;
  const k = e.key.toLowerCase(), mod = e.ctrlKey || e.metaKey;
  if (mod && k === 'z') { e.preventDefault(); undo(e.shiftKey); return; }
  if (mod && k === 'y') { e.preventDefault(); undo(true); return; }
  if (mod && (k === '=' || k === '+')) { e.preventDefault(); zoomStep(1); return; }
  if (mod && k === '-') { e.preventDefault(); zoomStep(-1); return; }
  if (mod && k === '0') { e.preventDefault(); S.zoom = 0; renderEditor(); return; }
  if (mod) return;
  if (k === ' ') { e.preventDefault(); if (!e.repeat) { spaceHeld = true; S.spaceMoved = false; ed.classList.add('pan'); $('cwrap').classList.add('pan'); showHover(null); } return; }
  if (k === '[' || k === ']') { const L = [1, 2, 3, 4, 6], i = L.indexOf(S.size); setSize(L[Math.max(0, Math.min(L.length - 1, (i < 0 ? 0 : i) + (k === ']' ? 1 : -1)))]); return; }
  if (k === 'p') { toggleEdPlay(); return; }
  const tools = {b: 'pencil', e: 'eraser', g: 'fill', l: 'line', r: 'rect', i: 'picker', m: 'move'};
  if (tools[k]) { setTool(tools[k]); return; }
  if (k === 'arrowright' || k === 'arrowleft') { e.preventDefault(); const n = frames().length; if (!n) return;
    stopEdPlay(); S.cur = (S.cur + (k === 'arrowright' ? 1 : n - 1)) % n; renderEditor(); renderStrip(); return; }
  if (k === 'n') frameOp('blank');
  else if (k === 'd') frameOp('duplicate');
  else if (k === 'delete' || k === 'backspace') { if (frames().length) frameOp('delete'); }
});
document.addEventListener('keyup', (e) => {          // Space: a tap pauses the preview, holding it lets you drag around
  if (e.key !== ' ' || !spaceHeld) return;
  spaceHeld = false; ed.classList.remove('pan'); $('cwrap').classList.remove('pan');
  if (!S.spaceMoved && S.slug && $('mbg').classList.contains('gs-hidden')) togglePlay();
});
window.addEventListener('beforeunload', () => { if (S.dirty.size) flushSaves(); });

// ---------- boot -------------------------------------------------------------
function renderAll() { renderTabs(); renderEditor(); renderStrip(); pvI = 0; tick(); }
if (MOUNTED) { $('modesw').hidden = false; $('brandtxt').textContent = 'Glance Dev Studio'; document.title = 'GIFs, Glance Dev Studio'; }
$('w-author').value = lastAuthor();
$('w-cat').innerHTML = catOptions('');
setTool('pencil'); setColor('#00FF00');
refreshList().then(() => { const last = new URLSearchParams(location.search).get('gif'); if (last) openGif(last); });
"""
