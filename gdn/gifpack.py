"""Community GIF submissions: the checker CI runs, and the clean package Studio submits.

A submitted GIF is one folder in the catalog repo, ``gifs/<slug>/``:

    gif.json                 name, category, optional author, targets, delay, cycles, frames
    frames/<width>/NNNN.png  every frame, exactly <width> x 32, colors already RGB565-safe
    preview/<slug>_<w>.gif   animated previews so reviewers can see it on GitHub

Widths: a Scroll GIF has both 384 (PRO) and 192; an LED GIF has 64. The frames are the
source of truth: the device file (merged.gz) is built from them on approval, byte for
byte the way the GIF servers build it, so what the checker measures is what ships.
"""
from __future__ import annotations

import io
import json
import re
import shutil
import struct
import zlib
from pathlib import Path

HEIGHT = 32
TARGETS = {"scroll": (384, 192), "led": (64,)}
MAX_FRAMES = 50
MAX_GZ = 150_000              # firmware rejects a bigger merged.gz (Scroll 6.00 / PRO 5.00, LED V2)
LED_DELAY_MS = 100
DELAY_MIN, DELAY_MAX = 10, 1000
CYCLES_MIN, CYCLES_MAX = 1, 20
SLUG_MAX = 26                 # device name is c_<slug>_<n>, and the firmware caps names at 31 chars
MAX_PNG_BYTES = 256 * 1024
SLUG_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
# The GIF picker's sections in the Glance app. The id is what gif.json and the community index
# store; the label is what people see.
CATEGORIES = {"sports": "Sports", "holidays": "Holidays", "messages": "Messages",
              "games": "Games & Cartoons", "space": "Space", "patterns": "Patterns",
              "scenes": "Scenes", "other": "Other"}
_TOP_LEVEL = {"gif.json", "frames", "preview"}


def widths_for(targets):
    out = []
    for t in ("scroll", "led"):
        if t in targets:
            out += list(TARGETS[t])
    return out


def label(w):
    return {384: "Scroll PRO 384x32", 192: "Scroll 192x32", 64: "LED 64x32"}.get(w, f"{w}x32")


def rgb565_le(im) -> bytes:
    from PIL import Image, ImageChops
    r, g, b = im.convert("RGB").split()
    hi = ImageChops.add(r.point(lambda v: v & 0xF8), g.point(lambda v: v >> 5))
    lo = ImageChops.add(g.point(lambda v: (v & 0x1C) << 3), b.point(lambda v: v >> 3))
    return Image.merge("LA", (lo, hi)).tobytes()


def merged_gz(images, width) -> bytes:
    """The device file, exactly as Scrolling/createGIF.php writes it:
    pack('VVV', total_pixels, frame_count, width) + "ZLIB" + gzcompress(LE uint16 RGB565)."""
    data = b"".join(rgb565_le(im) for im in images)
    header = struct.pack("<III", width * HEIGHT * len(images), len(images), width) + b"ZLIB"
    return header + zlib.compress(data)


def _panelize(im):
    from PIL import Image
    lut_r = [(v & 0xF8) | ((v & 0xF8) >> 5) for v in range(256)]
    lut_g = [(v & 0xFC) | ((v & 0xFC) >> 6) for v in range(256)]
    im = im.convert("RGBA")
    flat = Image.new("RGBA", im.size, (0, 0, 0, 255))
    flat.alpha_composite(im)
    return flat.convert("RGB").point(lut_r + lut_g + lut_r)


def _read_json(d: Path):
    try:
        cfg = json.loads((d / "gif.json").read_text(encoding="utf-8"))
    except FileNotFoundError:
        return None, "gif.json is missing."
    except Exception as e:  # noqa: BLE001
        return None, f"gif.json isn't valid JSON ({e})."
    if not isinstance(cfg, dict):
        return None, "gif.json must be an object."
    return cfg, None


def load_frames(d: Path, cfg, width):
    """The version's frames as RGB images (already panel colors). Raises ValueError."""
    from PIL import Image
    out = []
    root = d.resolve()
    for i, f in enumerate(((cfg.get("versions") or {}).get(str(width)) or {}).get("frames") or []):
        rel = f.get("file") if isinstance(f, dict) else None
        if not isinstance(rel, str):
            raise ValueError(f"{label(width)} frame {i + 1} has no file.")
        p = (d / rel).resolve()
        if root not in p.parents:
            raise ValueError(f"{label(width)} frame {i + 1} points outside the GIF folder.")
        if not p.is_file():
            raise ValueError(f"{label(width)} frame {i + 1} is missing ({rel}).")
        if p.stat().st_size > MAX_PNG_BYTES:
            raise ValueError(f"{rel} is too big for one frame.")
        try:
            with Image.open(p) as im:
                if im.format != "PNG":
                    raise ValueError(f"{rel} isn't a PNG.")
                if im.size != (width, HEIGHT):
                    raise ValueError(f"{rel} is {im.width}x{im.height}; {label(width)} frames must be {width}x{HEIGHT}.")
                out.append(_panelize(im))
        except ValueError:
            raise
        except Exception as e:  # noqa: BLE001
            raise ValueError(f"{rel} can't be read as an image ({e}).")
    return out


def check_gif(d, require_category=True) -> tuple[list, dict]:
    """Validate a submitted GIF folder. Returns (errors, info). Empty errors == pass.
    info = {name, slug, category, targets, delay, cycles, versions: {w: {frames, bytes}}}.
    require_category=False skips the category check, for when a reviewer picks it (validate-pr)."""
    d = Path(d)
    errors, info = [], {"slug": d.name, "versions": {}}
    slug = d.name
    if not SLUG_RE.match(slug) or len(slug) > SLUG_MAX:
        errors.append(f"Folder name '{slug}' must be lowercase letters, numbers and dashes, "
                      f"at most {SLUG_MAX} characters.")
    if "rgb" in slug:
        errors.append(f"Folder name '{slug}' can't contain \"rgb\" (the Scroll profile drops those GIFs).")
    cfg, err = _read_json(d)
    if err:
        return errors + [err], info
    name = str(cfg.get("name") or "").strip()
    if not name:
        errors.append("gif.json needs a name.")
    elif len(name) > 60:
        errors.append("The name is longer than 60 characters.")
    author = cfg.get("author", "")
    if not isinstance(author, str) or len(author) > 40 or re.search(r"[\x00-\x1f\x7f]", author):
        errors.append("author must be plain text, at most 40 characters.")
        author = ""
    info["author"] = author.strip()
    category = cfg.get("category", "")
    if require_category:
        if category in ("", None):
            errors.append("category is missing. Pick one: " + ", ".join(CATEGORIES.values()) + ".")
        elif category not in CATEGORIES:
            errors.append(f"category {category!r} isn't one of: " + ", ".join(CATEGORIES) + ".")
    info["category"] = category if category in CATEGORIES else ""
    targets = cfg.get("targets")
    if not isinstance(targets, list) or not targets or any(t not in TARGETS for t in targets):
        errors.append("targets must list 'scroll', 'led', or both.")
        targets = [t for t in targets or [] if t in TARGETS] if isinstance(targets, list) else []
    delay, cycles = cfg.get("delay"), cfg.get("cycles")
    if not isinstance(delay, int) or not DELAY_MIN <= delay <= DELAY_MAX:
        errors.append(f"delay must be a whole number of ms from {DELAY_MIN} to {DELAY_MAX}.")
    if not isinstance(cycles, int) or not CYCLES_MIN <= cycles <= CYCLES_MAX:
        errors.append(f"cycles must be a whole number from {CYCLES_MIN} to {CYCLES_MAX}.")
    info.update(name=name, targets=targets, delay=delay, cycles=cycles)

    wanted = widths_for(targets)
    extra_versions = set((cfg.get("versions") or {}).keys()) - {str(w) for w in wanted}
    if extra_versions:
        errors.append("gif.json has versions its targets don't use: " + ", ".join(sorted(extra_versions)))
    used = {"gif.json"}
    for w in wanted:
        try:
            imgs = load_frames(d, cfg, w)
        except ValueError as e:
            errors.append(str(e))
            continue
        n = len(imgs)
        size = len(merged_gz(imgs, w)) if imgs else 0
        info["versions"][str(w)] = {"frames": n, "bytes": size}
        if n == 0:
            errors.append(f"{label(w)} has no frames.")
        if n > MAX_FRAMES:
            errors.append(f"{label(w)} has {n} frames. The limit is {MAX_FRAMES}.")
        if size > MAX_GZ:
            errors.append(f"{label(w)} is {size / 1000:.1f} KB on the device. The limit is "
                          f"{MAX_GZ / 1000:.0f} KB.")
        for f in cfg["versions"][str(w)]["frames"]:
            used.add(Path(f["file"]).as_posix())

    # Nothing but the GIF itself: no scripts, no stray files.
    for p in sorted(d.rglob("*")):
        if p.is_dir():
            continue
        rel = p.relative_to(d).as_posix()
        top = rel.split("/", 1)[0]
        if top not in _TOP_LEVEL:
            errors.append(f"Unexpected file {rel}. A GIF folder holds gif.json, frames/ and preview/ only.")
        elif top == "frames" and rel not in used:
            errors.append(f"{rel} isn't used by gif.json; remove it.")
        elif top == "preview" and not (p.suffix == ".gif" and p.stat().st_size <= 2 * 1024 * 1024):
            errors.append(f"{rel}: preview/ holds small .gif files only.")
    return errors, info


def write_package(src_cfg, frames_by_width, slug, dest: Path):
    """Write a clean submission folder at dest (replacing it): gif.json, renumbered
    frames, and preview GIFs. frames_by_width = {w: [RGB images]}."""
    from PIL import Image
    if dest.exists():
        shutil.rmtree(dest)
    (dest / "preview").mkdir(parents=True)
    targets = [t for t in src_cfg["targets"] if t in TARGETS]
    cfg = {"version": 2, "name": str(src_cfg["name"]).strip(),
           "author": str(src_cfg.get("author") or "").strip()[:40],
           "category": str(src_cfg.get("category") or ""), "targets": targets,
           "background": src_cfg.get("background", "#000000"),
           "delay": int(src_cfg["delay"]), "cycles": int(src_cfg["cycles"]), "versions": {}}
    for w in widths_for(targets):
        imgs = frames_by_width.get(w) or []
        fd = dest / "frames" / str(w)
        fd.mkdir(parents=True)
        files = []
        for i, im in enumerate(imgs, 1):
            rel = f"frames/{w}/{i:04d}.png"
            im.save(dest / rel, "PNG", optimize=True)
            files.append({"file": rel})
        cfg["versions"][str(w)] = {"frames": files}
        if imgs:
            ms = LED_DELAY_MS if w == 64 else cfg["delay"]
            pal = [im.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
                   for im in imgs]
            pal[0].save(dest / "preview" / f"{slug}_{w}.gif", save_all=True, append_images=pal[1:],
                        duration=[ms] * len(pal), loop=0, disposal=2, optimize=False)
    (dest / "gif.json").write_text(json.dumps(cfg, indent=2) + "\n", encoding="utf-8", newline="\n")
    return cfg


def device_files(d) -> dict:
    """{width: merged.gz bytes} for a checked GIF folder (used when a submission is approved)."""
    d = Path(d)
    cfg, err = _read_json(d)
    if err:
        raise ValueError(err)
    return {w: merged_gz(load_frames(d, cfg, w), w) for w in widths_for(cfg.get("targets") or [])}


def preview_gif(images, width, delay) -> bytes:
    """An animated .gif of one version, at the speed the device plays it."""
    from PIL import Image
    ms = LED_DELAY_MS if width == 64 else delay
    pal = [im.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
           for im in images]
    buf = io.BytesIO()
    pal[0].save(buf, "GIF", save_all=True, append_images=pal[1:], duration=[ms] * len(pal),
                loop=0, disposal=2, optimize=False)
    return buf.getvalue()


def build_release(d, require_category=True) -> dict:
    """Everything an approval publishes, rebuilt from the frames (never trusting the
    submitted previews): {name, slug, delay, cycles, targets,
    versions: {w: {frames, bytes, device: merged.gz bytes, preview: gif bytes}}}."""
    d = Path(d)
    errors, info = check_gif(d, require_category)
    if errors:
        raise ValueError("; ".join(errors))
    cfg, _ = _read_json(d)
    out = {k: info[k] for k in ("name", "author", "category", "slug", "delay", "cycles", "targets")}
    out["versions"] = {}
    for w in widths_for(info["targets"]):
        imgs = load_frames(d, cfg, w)
        dev = merged_gz(imgs, w)
        out["versions"][w] = {"frames": len(imgs), "bytes": len(dev), "device": dev,
                              "preview": preview_gif(imgs, w, info["delay"])}
    return out
