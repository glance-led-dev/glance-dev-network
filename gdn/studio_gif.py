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


def _default_config(name, targets):
    return {"version": 2, "name": name, "targets": list(targets), "background": "#000000",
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


def _label(w):
    return {384: "Scroll PRO (384x32)", 192: "Scroll (192x32)", 64: "LED (64x32)"}.get(w, f"{w}x32")


def create_server(gifs_root: Path):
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
                    "cyclesMin": CYCLES_MIN, "cyclesMax": CYCLES_MAX})))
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
        slug = _slug(name)
        proj = base / slug
        if proj.exists():
            return jsonify({"ok": False, "error": f"A GIF named {slug!r} already exists."})
        proj.mkdir(parents=True)
        _save_config(proj, _default_config(name, targets))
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
            "slug": proj.name, "name": cfg["name"], "targets": cfg["targets"],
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

    @server.post("/upload")
    def upload():
        """Import PNG/GIF/JPEG/WebP files as frames. Animated files become several frames."""
        from PIL import Image, ImageSequence
        try:
            proj = _resolve()
        except FileNotFoundError:
            return jsonify({"ok": False, "error": "Open or create a GIF first."})
        cfg = _load_config(proj)
        try:
            w = _width_arg(cfg, request.args.get("w"))
        except ValueError as e:
            return jsonify({"ok": False, "error": str(e)})
        mode = "crop" if request.args.get("mode") == "crop" else "fit"
        frames = cfg["versions"][str(w)]["frames"]
        files = request.files.getlist("file")
        if not files:
            return jsonify({"ok": False, "error": "No file arrived."})
        added, dropped, delay = 0, 0, None
        for f in files:
            raw = f.read(MAX_UPLOAD + 1)
            if len(raw) > MAX_UPLOAD:
                return jsonify({"ok": False, "error": "One file is over 8 MB. Use smaller files."})
            try:
                src = Image.open(io.BytesIO(raw)); src.load()
            except Exception:  # noqa: BLE001
                return jsonify({"ok": False, "error": "That file isn't an image GIF Studio can read."})
            stem = Path(f.filename or "frame").stem
            if getattr(src, "is_animated", False) and delay is None:
                delay = _int(src.info.get("duration"), 0) or None
            for fr in ImageSequence.Iterator(src):
                if len(frames) >= MAX_FRAMES:
                    dropped += 1
                    continue
                rel = _new_frame_rel(proj, w, stem)
                _frame_path(proj, rel).write_bytes(_png_bytes(_fit(fr.copy(), w, cfg["background"], mode)))
                frames.append({"file": rel}); added += 1
        # An imported animation brings its timing along when this is the first content.
        if delay and added == len(frames):
            cfg["delay"] = _clamp(delay, DELAY_MIN, DELAY_MAX)
        _save_config(proj, cfg)
        msg = f"Added {added} frame{'s' if added != 1 else ''}."
        if dropped:
            msg += f" Skipped {dropped}: a version holds at most {MAX_FRAMES} frames."
        return jsonify({"ok": True, "added": added, "dropped": dropped, "message": msg})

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
#gsed { image-rendering: pixelated; cursor: crosshair; box-shadow: 0 0 0 1px var(--border2), 0 20px 50px rgba(0,0,0,.5);
  touch-action: none; flex: 0 0 auto; }
.gs-empty { text-align: center; color: var(--muted); }
.gs-empty b { display: block; color: var(--text); font-size: 15px; margin-bottom: 6px; }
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
  <span class="brand"><span class="dot"></span> GIF Studio</span>
  <select id="gifpick" title="Open a GIF"><option value="">Open a GIF&hellip;</option></select>
  <button class="ghost" id="newbtn">+ New GIF</button>
  <span class="spacer"></span>
  <span class="status" id="status">Ready</span>
  <button class="accent" id="exportbtn" disabled>Check &amp; export</button>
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
      <div class="tool-sep"></div>
      <button class="tool" id="undo" title="Undo (Ctrl+Z)"><svg viewBox="0 0 24 24"><path d="M9 14L4 9l5-5M4 9h10a6 6 0 010 12h-3" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
      <button class="tool" id="redo" title="Redo (Ctrl+Shift+Z)"><svg viewBox="0 0 24 24"><path d="M15 14l5-5-5-5M20 9H10a6 6 0 000 12h3" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
    </nav>

    <div class="gs-canvasarea">
      <div class="gs-cbar">
        <span id="frameinfo" class="mono">&ndash;</span>
        <span class="spacer" style="flex:1"></span>
        <label class="toggle"><input type="checkbox" id="opt-grid" checked> Grid</label>
        <label class="toggle" title="Show the previous frame faintly while you draw"><input type="checkbox" id="opt-onion"> Onion skin</label>
        <button class="ghost small" id="zoomout" title="Zoom out">&minus;</button>
        <span id="zoomlbl" class="mono">100%</span>
        <button class="ghost small" id="zoomin" title="Zoom in">+</button>
        <button class="ghost small" id="zoomfit">Fit</button>
        <span id="coords" class="mono dim" style="min-width:52px;text-align:right">&nbsp;</span>
      </div>
      <div class="gs-cwrap" id="cwrap">
        <canvas id="gsed" width="10" height="10"></canvas>
        <div class="gs-empty gs-hidden" id="vempty">
          <b id="vempty-title">This version has no frames yet</b>
          <span>Start drawing on a blank frame, import images, or copy another size as a starting point.</span>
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
          <kbd>I</kbd> pick color <kbd>M</kbd> move<br>
          <kbd>&larr;</kbd><kbd>&rarr;</kbd> frames <kbd>N</kbd> new frame <kbd>D</kbd> duplicate
          <kbd>Del</kbd> delete frame <kbd>Space</kbd> play/pause<br>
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

<input type="file" id="filein" accept="image/png,image/gif,image/jpeg,image/webp" multiple hidden>
<div class="gs-drop gs-hidden" id="drop">Drop images to add frames</div>
<div class="gs-mbg gs-hidden" id="mbg"><div class="gs-modal" id="modal"></div></div>
<script>const RULES = __RULES__;</script>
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
  const url = path + (path.includes('?') ? '&' : '?') + 'gif=' + encodeURIComponent(S.slug || '');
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
function closeModal() { $('mbg').classList.add('gs-hidden'); }
$('mbg').addEventListener('click', (e) => { if (e.target === $('mbg')) closeModal(); });

// ---------- project list / welcome ------------------------------------------
async function refreshList() {
  const r = await (await fetch('/gifs.json')).json();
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

async function createGif(name, targets, errEl) {
  errEl.textContent = '';
  const r = await (await fetch('/new', {method: 'POST', headers: {'Content-Type': 'application/json'},
    body: JSON.stringify({name, targets})})).json();
  if (!r.ok) { errEl.textContent = r.error; return false; }
  await refreshList(); await openGif(r.gif); return true;
}
$('w-create').addEventListener('click', () => {
  const t = [...document.querySelectorAll('.gs-target input:checked')].map(i => i.value);
  createGif($('w-name').value.trim(), t, $('w-err'));
});
$('w-name').addEventListener('keydown', (e) => { if (e.key === 'Enter') $('w-create').click(); });
$('newbtn').addEventListener('click', () => {
  modal(`<h2>New GIF</h2><p>Scroll GIFs are drawn twice, at 384 and at 192 wide. LED GIFs are 64 wide. Pick one or both.</p>
    <label class="gs-field"><span>Name</span><input class="gs-input" id="m-name" maxlength="60" placeholder="e.g. Rocket Launch"></label>
    <label class="toggle"><input type="checkbox" id="m-scroll" checked> Scroll (384 + 192)</label>&nbsp;&nbsp;
    <label class="toggle"><input type="checkbox" id="m-led"> LED (64)</label>
    <p class="gs-err" id="m-err"></p>
    <div class="btns"><button class="ghost" onclick="closeModal()">Cancel</button><button class="accent" id="m-go">Create</button></div>`);
  $('m-name').focus();
  const go = async () => { const t = []; if ($('m-scroll').checked) t.push('scroll'); if ($('m-led').checked) t.push('led');
    if (await createGif($('m-name').value.trim(), t, $('m-err'))) closeModal(); };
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
  $('exportbtn').disabled = false; $('gifpick').value = slug;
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
  ed.classList.toggle('gs-hidden', !has); $('vempty').classList.toggle('gs-hidden', has);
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
let drag = null;
function cell(e) { const r = ed.getBoundingClientRect(), z = r.width / S.w;
  return [Math.floor((e.clientX - r.left) / z), Math.floor((e.clientY - r.top) / z)]; }
function colorRgb() { return snapRgb(hexToRgb(S.color)); }
function bgRgb() { return snapRgb(hexToRgb(S.meta.background)); }
ed.addEventListener('pointerdown', (e) => {
  const f = curFrame(); if (!f) return;
  ed.setPointerCapture(e.pointerId);
  const [x, y] = cell(e), rgb = (S.tool === 'eraser' || e.button === 2) ? bgRgb() : colorRgb();
  if (S.tool === 'picker') { setColor(rgbToHex(getPx(f.img, x, y))); return; }
  pushUndo(f);
  if (S.tool === 'fill') { flood(f.img, x, y, rgb); changed(f); return; }
  drag = {x0: x, y0: y, x, y, rgb, base: cloneId(f.img)};
  if (S.tool === 'pencil' || S.tool === 'eraser') { stamp(f.img, x, y, rgb); renderEditor(); }
});
ed.addEventListener('pointermove', (e) => {
  const [x, y] = cell(e);
  $('coords').textContent = (x >= 0 && y >= 0 && x < S.w && y < 32) ? `${x}, ${y}` : '';
  if (!drag) return; const f = curFrame();
  if (S.tool === 'pencil' || S.tool === 'eraser') { line(f.img, drag.x, drag.y, x, y, drag.rgb); drag.x = x; drag.y = y; renderEditor(); return; }
  drag.x = x; drag.y = y;
  if (S.tool === 'line') { preview = cloneId(drag.base); line(preview, drag.x0, drag.y0, x, y, drag.rgb); }
  else if (S.tool === 'rect') { preview = cloneId(drag.base); box(preview, drag.x0, drag.y0, x, y, drag.rgb); }
  else if (S.tool === 'move') { preview = shifted(drag.base, x - drag.x0, y - drag.y0); }
  renderEditor();
});
function endDrag() {
  if (!drag) return; const f = curFrame();
  if (preview) { f.img = preview; preview = null; }
  drag = null; changed(f);
}
ed.addEventListener('pointerup', endDrag); ed.addEventListener('pointercancel', endDrag);
ed.addEventListener('pointerleave', () => { $('coords').textContent = ''; });
ed.addEventListener('contextmenu', (e) => e.preventDefault());

// tools + colors
function setTool(t) { S.tool = t; document.querySelectorAll('.tool[data-tool]').forEach(b => b.classList.toggle('on', b.dataset.tool === t)); }
document.querySelectorAll('.tool[data-tool]').forEach(b => b.onclick = () => setTool(b.dataset.tool));
document.querySelectorAll('.bsize').forEach(b => b.onclick = () => { S.size = Number(b.dataset.size);
  document.querySelectorAll('.bsize').forEach(x => x.classList.toggle('on', x === b)); });
function setColor(h) {
  S.color = snapHex(h); $('colpick').value = S.color.toLowerCase(); $('colhex').textContent = S.color;
  document.querySelectorAll('#palette button').forEach(b => b.classList.toggle('on', snapHex(b.dataset.c) === S.color));
  if (S.tool === 'picker' || S.tool === 'eraser') setTool('pencil');
}
$('palette').innerHTML = PALETTE.map(c => `<button data-c="${c}" title="${c}" style="background:${snapHex(c)}"></button>`).join('');
$('palette').addEventListener('click', (e) => { const b = e.target.closest('[data-c]'); if (b) setColor(b.dataset.c); });
$('colpick').addEventListener('input', (e) => setColor(e.target.value));

// zoom / view toggles
$('zoomin').onclick = () => { S.zoom = Math.min(40, zoom() + 1); renderEditor(); };
$('zoomout').onclick = () => { S.zoom = Math.max(1, zoom() - 1); renderEditor(); };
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
$('frames').addEventListener('click', (e) => { const b = e.target.closest('.fthumb'); if (!b) return; S.cur = Number(b.dataset.i); renderEditor(); renderStrip(); });
let dragFrom = null;
$('frames').addEventListener('dragstart', (e) => { const b = e.target.closest('.fthumb'); if (b) { dragFrom = Number(b.dataset.i); e.dataTransfer.effectAllowed = 'move'; } });
$('frames').addEventListener('dragover', (e) => { if (dragFrom === null) return; e.preventDefault();
  document.querySelectorAll('.fthumb').forEach(x => x.classList.toggle('dragover', x === e.target.closest('.fthumb'))); });
$('frames').addEventListener('drop', async (e) => { if (dragFrom === null) return; e.preventDefault(); e.stopPropagation();
  const b = e.target.closest('.fthumb'); const to = b ? Number(b.dataset.i) : frames().length - 1; const from = dragFrom; dragFrom = null;
  if (to !== from) await frameOp('move', from, to); else renderStrip(); });
$('frames').addEventListener('dragend', () => { dragFrom = null; document.querySelectorAll('.fthumb').forEach(x => x.classList.remove('dragover')); });

async function frameOp(op, index, to) {
  await flushSaves();
  const i = index === undefined ? S.cur : index;
  const r = await api('/frame-op', {w: S.w, op, index: frames().length ? i : -1, to});
  if (!r.ok) { status(r.error, 'bad'); return; }
  await reloadKeep(op === 'delete' ? Math.min(i, frames().length - 2) : r.index);
  status({blank: 'Added a blank frame', duplicate: 'Duplicated the frame', delete: 'Deleted the frame', move: 'Moved the frame'}[op], 'ok');
}
$('f-dup').onclick = () => frameOp('duplicate');
$('f-del').onclick = () => frameOp('delete');
$('e-blank').onclick = () => frameOp('blank');

// ---------- import -----------------------------------------------------------
let importMode = 'fit';
function askImport() {
  modal(`<h2>Import images</h2><p>PNG, GIF, JPEG or WebP. An animated GIF is split into its frames. Images are added after the last frame of <b>${LABEL[S.w]} (${S.w}×32)</b>.</p>
    <label class="gs-field"><span>If an image isn't ${S.w}×32</span>
    <select id="m-mode"><option value="fit">Shrink to fit, keep the whole picture</option><option value="crop">Fill the frame, crop the edges</option></select></label>
    <div class="btns"><button class="ghost" onclick="closeModal()">Cancel</button><button class="accent" id="m-pick">Choose files</button></div>`);
  $('m-mode').value = importMode;
  $('m-pick').onclick = () => { importMode = $('m-mode').value; closeModal(); $('filein').click(); };
}
$('e-import').onclick = askImport; $('f-import').onclick = askImport;
$('filein').addEventListener('change', (e) => { if (e.target.files.length) importFiles(e.target.files); e.target.value = ''; });
async function importFiles(list) {
  await flushSaves();
  const fd = new FormData(); for (const f of list) fd.append('file', f);
  status('Importing…');
  const r = await api(`/upload?w=${S.w}&mode=${importMode}`, fd);
  if (!r.ok) { status(r.error, 'bad'); return; }
  const before = frames().length;
  await reloadKeep(before); fillSettings();
  status(r.message, r.dropped ? 'bad' : 'ok');
}
let dragDepth = 0;
const isFileDrag = (e) => e.dataTransfer && [...e.dataTransfer.types].includes('Files');
window.addEventListener('dragenter', (e) => { if (!S.slug || !isFileDrag(e)) return; dragDepth++; $('drop').classList.remove('gs-hidden'); });
window.addEventListener('dragleave', (e) => { if (!isFileDrag(e)) return; if (--dragDepth <= 0) { dragDepth = 0; $('drop').classList.add('gs-hidden'); } });
window.addEventListener('dragover', (e) => { if (isFileDrag(e)) e.preventDefault(); });
window.addEventListener('drop', (e) => { if (!isFileDrag(e)) return; e.preventDefault(); dragDepth = 0; $('drop').classList.add('gs-hidden');
  if (S.slug && e.dataTransfer.files.length) importFiles(e.dataTransfer.files); });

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
      <a href="/file?gif=${encodeURIComponent(S.slug)}&name=${encodeURIComponent(f.name)}">Download</a></div>`).join('')}
    <div class="btns"><button class="accent" onclick="closeModal()">Done</button></div>`);
};

// ---------- keyboard ---------------------------------------------------------
document.addEventListener('keydown', (e) => {
  if (!S.slug || !$('mbg').classList.contains('gs-hidden')) { if (e.key === 'Escape') closeModal(); return; }
  if (/^(INPUT|SELECT|TEXTAREA)$/.test(document.activeElement.tagName)) return;
  const k = e.key.toLowerCase(), mod = e.ctrlKey || e.metaKey;
  if (mod && k === 'z') { e.preventDefault(); undo(e.shiftKey); return; }
  if (mod && k === 'y') { e.preventDefault(); undo(true); return; }
  if (mod) return;
  const tools = {b: 'pencil', e: 'eraser', g: 'fill', l: 'line', r: 'rect', i: 'picker', m: 'move'};
  if (tools[k]) { setTool(tools[k]); return; }
  if (k === 'arrowright' || k === 'arrowleft') { e.preventDefault(); const n = frames().length; if (!n) return;
    S.cur = (S.cur + (k === 'arrowright' ? 1 : n - 1)) % n; renderEditor(); renderStrip(); return; }
  if (k === 'n') frameOp('blank');
  else if (k === 'd') frameOp('duplicate');
  else if (k === 'delete' || k === 'backspace') { if (frames().length) frameOp('delete'); }
  else if (k === ' ') { e.preventDefault(); togglePlay(); }
});
window.addEventListener('beforeunload', () => { if (S.dirty.size) flushSaves(); });

// ---------- boot -------------------------------------------------------------
function renderAll() { renderTabs(); renderEditor(); renderStrip(); pvI = 0; tick(); }
setTool('pencil'); setColor('#00FF00');
refreshList().then(() => { const last = new URLSearchParams(location.search).get('gif'); if (last) openGif(last); });
"""
