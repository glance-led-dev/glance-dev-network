"""GDN Studio, a local web GUI: code editor + live LED preview, side by side.

The Studio edits the *same files on disk* (`app.star` / `app.py`, `manifest.yaml`)
that you'd open in VS Code, it's a convenience layer, never a walled garden. Save
in the Studio and the file changes on disk; edit in VS Code and hit Reload here.
Files are always the source of truth.

Routes (all bound to localhost):
    GET  /            the Studio page
    GET  /apps        list the apps in the apps/ folder (for the app picker)
    GET  /files       read an app's editable files (+ which ones are missing)
    POST /files       save edited files (writes restricted to the editable names)
    POST /new         scaffold a brand-new app folder (Create New App button)
    POST /starter     write a starter file into an app that's missing one
    GET  /frames.json render every page of the app (the live preview)
    GET  /validate    render-check + lint the app, with plain-language results
    POST /submit      validate, create a fork if needed, push the app, open a pull request
"""
from __future__ import annotations

# Let this file be launched directly, a double-click, `python studio.py`, or
# `python -m studio`, even though it lives inside the gdn package and imports its
# siblings. Run that way __package__ is empty and the relative imports below would
# fail, so re-enter through the real CLI (which resolves the package) and exit. This
# means every way a person might try to start it just works, instead of erroring.
if __name__ == "__main__" and not __package__:
    import os
    import sys
    _root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    if _root not in sys.path:
        sys.path.insert(0, _root)
    try:
        from gdn.cli import main
    except ImportError:
        raise SystemExit(
            "Couldn't find the gdn package. Open Studio with:  gdn studio\n"
            "(run it from the project folder, the one that contains apps/).")
    raise SystemExit(main(["studio", *sys.argv[1:]]))

import html
import json
import re
import shutil
import webbrowser
from pathlib import Path

from .preview import render_frames

# The only files the Studio will ever read or write inside an app folder.
EDITABLE = ("app.star", "app.py", "manifest.yaml")

# Files a valid app must have; offered as one-click starters when missing.
REQUIRED = ("app.star", "manifest.yaml")

# The 128x32 panel shown on the welcome screen, beside the app.star that draws it.
# It is a genuine render from this renderer, not an illustration, so the screen can
# never advertise a result the product doesn't actually produce. Regenerate with:
#     def main(c, ctx):
#         c.clear()
#         c.text("HELLO WORLD!", 10, 10, font="8x12", color="green")
# rendered through gdn.preview._render_frames_star and copied from pages[0]["dataUri"].
# Font choice is forced, not styling: the type is uppercase because the bitmap fonts
# have no lowercase glyphs, and 8x12 is the largest font that both fits 128px AND has
# an "!" glyph (10x16 is 131px wide; 10x14 fits but silently drops the "!").
_HELLO_PANEL = (
    "data:image/png;base64,"
    "iVBORw0KGgoAAAANSUhEUgAAAIAAAAAgCAIAAABVQOdyAAABFElEQVR4nO2XYQ6DIAxG2bKjcBYP"
    "vbNwmGVxWapABaqC23s/jLHyWSltwTkAAAAAAACAf+K2YQ/T++qfiSfzTYw0yYFyeNI0I2Vz70jC"
    "9HlNuvp9mBOMnY9NivOKh/GMqdzdUITlH+ZifIRg27fMHj6M48tDXa0ZpsMFV6te5s2m2k4ejpQB"
    "YZm89jCUC1qWkS0MIwVgnMJ1YvaXlaDy0nlERTqB02K2fw+4NKHbvFcGIN6GJk1d8KkNcZtXPf7l"
    "J3qAE8uialHLGW+Y/Vw/r5EaKQB+uUupPNE0Ctr3lLa8MfcAPf2VelVuKkTZZeqC3yK2OgfkPNTV"
    "rn0S9pnlWT5QV8gJNveM7i0QAAAAAAAAwF2KF5GQc964wEETAAAAAElFTkSuQmCC"
)


# The setting types the Create New App wizard offers, and how each maps onto a
# manifest input. Anything not in here falls back to a plain text box.
_NEW_SETTING_TYPES = {"free-text", "number", "dropdown", "selection",
                      "checkbox", "date", "date-past", "color", "api-key"}


def _new_setting_yaml(i, spec):
    """One manifest input block for a starter setting the user picked in the wizard,
    with a sensible starter default for its type."""
    w = str(spec.get("type") or spec.get("app_input_type") or "free-text").strip().lower()
    if w not in _NEW_SETTING_TYPES:
        w = "free-text"
    label = str(spec.get("label") or "").strip() or f"Setting {i}"
    dtype = "choice" if w in ("dropdown", "selection") else ("number" if w == "number" else "string")
    rows = [f"  - key: setting{i}",
            f"    type: {dtype}",
            f"    app_input_type: {w}",
            f"    label: {json.dumps(label)}"]   # json.dumps -> an always-valid YAML scalar
    if w in ("dropdown", "selection"):
        # Use the options the user typed in the wizard; fall back to placeholders if empty.
        choices = [str(c).strip() for c in (spec.get("choices") or []) if str(c).strip()]
        if not choices:
            choices = ["Option 1", "Option 2", "Option 3"]
        rows.append("    choices: [" + ", ".join(json.dumps(c) for c in choices) + "]")
        rows.append("    default: " + json.dumps(choices[0]))
    elif w == "checkbox":
        rows.append("    default: false")
    elif w == "number":
        rows.append("    default: 0")
    elif w == "color":
        rows.append('    default: "#00ff00"')
    else:  # free-text, date, date-past, api-key
        rows.append('    default: ""')
    return rows


# ============================================================================
# Toolbox: a font browser + a drawing-helper inventory. Each helper's preview is
# rendered from the EXACT snippet it inserts, so the picture can never drift from
# the code. (group, name, description, snippet, placeholder, preview_override)
# ============================================================================
_TOOLBOX_HELPERS = [
    ("Text", "c.text", "A line of text",
     'c.text("TEXT", 2, 12, font="6x8", color="white")', "TEXT", None),
    ("Text", "c.text_center", "Text centered left to right",
     'c.text_center("TITLE", 2, font="6x8", color="green")', "TITLE", None),
    ("Text", "c.text_right", "Text pinned to the right edge",
     'c.text_right("99", 2, font="6x8", color="white")', "99", None),
    ("Text", "c.text_stroke", "Text with an outline",
     'c.text_stroke("BOLD", 2, 12, font="6x8", color="white", stroke="black")', "BOLD", None),
    ("Text", "c.text_wrapped", "Text that wraps to a width",
     'c.text_wrapped("A LONGER MESSAGE", 2, 2, 60, font="5x7", color="white")', None, None),
    ("Text", "c.text_fit", "The biggest font that fits",
     'c.text_fit("BIG", 2, 6, ["16x20", "10x16", "8x12", "6x8"], color="white")', "BIG", None),

    ("Shapes & lines", "c.rect", "A rectangle, filled or outlined",
     'c.rect(2, 2, 40, 20, fill="green")', None, None),
    ("Shapes & lines", "c.round_rect", "A rounded rectangle",
     'c.round_rect(2, 2, 40, 22, 3, outline="green")', None, None),
    ("Shapes & lines", "c.line", "A straight line",
     'c.line(2, 2, 60, 28, "green")', None, None),
    ("Shapes & lines", "c.circle", "A circle outline",
     'c.circle(16, 16, 12, "green")', None, None),
    ("Shapes & lines", "c.fill_circle", "A filled circle",
     'c.fill_circle(16, 16, 12, "green")', None, None),
    ("Shapes & lines", "c.fill_triangle", "A filled triangle",
     'c.fill_triangle(2, 28, 32, 2, 60, 28, "green")', None, None),
    ("Shapes & lines", "c.gradient_rect", "A color gradient box",
     'c.gradient_rect(2, 2, 60, 28, "blue", "green")', None, None),
    ("Shapes & lines", "c.fill", "Fill the whole panel a color",
     'c.fill("black")', None, 'c.fill("green")'),

    ("Charts & data", "c.progress_bar", "A progress bar, 0 to 100",
     'c.progress_bar(2, 24, 60, 6, 65, color="green", border="gray")', "65", None),
    ("Charts & data", "c.bars", "A mini bar chart of a list",
     'c.bars([3, 7, 4, 9, 6, 8], 2, 8, 40, 20, color="green")', None, None),
    ("Charts & data", "c.sparkline", "A mini line chart of a list",
     'c.sparkline([3, 5, 2, 8, 6, 9, 7], 2, 8, 56, 18, color="green")', None, None),
    ("Charts & data", "c.gauge", "A semicircle dial, 0 to 100",
     'c.gauge(30, 26, 16, 72, color="green", label="72%")', "72", None),
    ("Charts & data", "c.trend_arrow", "An up, down, or flat arrow",
     'c.trend_arrow(4, 4, "up")', None, 'c.trend_arrow(28, 12, "up", color="green")'),
    ("Charts & data", "c.stat", "A big number with a label",
     'c.stat("128", "SCORE", 2, 2)', "128", None),
    ("Charts & data", "c.kv", "A label and value row",
     'c.kv(2, 4, "WIND", "8 MPH", w=60, dots="darkgray")', None, None),
    ("Charts & data", "c.table", "Rows and columns of text",
     'c.table([["TEAM", "PTS"], ["NYK", "112"], ["BOS", "104"]], 2, 2, w=60)', None, None),

    ("Widgets", "c.badge", "A filled pill label",
     'c.badge("LIVE", 2, 2, bg="red", color="white")', "LIVE", None),
    ("Widgets", "c.header", "A title bar across the top",
     'c.header("MY APP", bg="green", icon="star")', "MY APP", None),
    ("Widgets", "c.status_dot", "A colored status dot",
     'c.status_dot(6, 6, "ok", label="ONLINE")', "ONLINE", None),
    ("Widgets", "c.scoreboard", "A two-team score layout",
     'c.scoreboard("NYK", "BOS", 112, 104, status="FINAL")', None, None),

    ("Images & art", "c.image", "Draw a PNG from your app",
     'c.image("logo.png", 2, 2)', "logo.png",
     'c.round_rect(2, 2, 44, 28, 2, outline="gray")\nc.icon("sun", 18, 10, color="amber", scale=2)'),
    ("Images & art", "c.icon", "A built-in icon",
     'c.icon("heart", 2, 2, color="red", scale=2)', "heart",
     'c.icon("heart", 24, 8, color="red", scale=2)'),
    ("Images & art", "c.sprite", "Tiny pixel art from text",
     'c.sprite(".X.\\nXXX\\n.X.", 2, 2, color="green", scale=3)', None,
     'c.sprite(".X.\\nXXX\\n.X.", 24, 8, color="green", scale=4)'),
    ("Images & art", "c.bitmap", "Pixel art from a grid of 0s and 1s",
     'c.bitmap([[0,1,0],[1,1,1],[0,1,0]], 2, 2, "green")', None,
     'c.bitmap([[0,1,0],[1,1,1],[0,1,0]], 26, 12, "green")'),

    ("Layout", "c.grid", "Split the panel into even cells",
     'cells = c.grid(2, 1, pad=1)', None,
     'for g in c.grid(3, 2, pad=2):\n    c.rect(g["x0"], g["y0"], g["x1"], g["y1"], outline="green")'),
]

# Plain-language name for each argument, shown on hover and dropped in as a comment so
# people can see what every number and value means.
_TOOLBOX_ARGS = {
    "c.text": "text, x, y, font, color",
    "c.text_center": "text, y (top), font, color",
    "c.text_right": "text, y (top), font, color",
    "c.text_stroke": "text, x, y, font, color, outline color",
    "c.text_wrapped": "text, x, y, width, font, color",
    "c.text_fit": "text, x, y, fonts to try (biggest first), color",
    "c.rect": "left, top, right, bottom, fill color",
    "c.round_rect": "left, top, right, bottom, corner radius, outline color",
    "c.line": "x1, y1, x2, y2, color",
    "c.circle": "center x, center y, radius, color",
    "c.fill_circle": "center x, center y, radius, color",
    "c.fill_triangle": "x1, y1, x2, y2, x3, y3, color",
    "c.gradient_rect": "left, top, right, bottom, start color, end color",
    "c.fill": "color",
    "c.progress_bar": "x, y, width, height, percent (0-100), color, border color",
    "c.bars": "list of values, x, y, width, height, color",
    "c.sparkline": "list of values, x, y, width, height, color",
    "c.gauge": "center x, base y, radius, percent (0-100), color, label",
    "c.trend_arrow": "x, y, direction (up/down/flat)",
    "c.stat": "big value, small label, x, y",
    "c.kv": "x, y, label, value, width, dotted-leader color",
    "c.table": "rows (list of columns), x, y, width",
    "c.badge": "text, x, y, background color, text color",
    "c.header": "title, background color, icon name",
    "c.status_dot": "x, y, status (ok/warn/error), label",
    "c.scoreboard": "home team, away team, home score, away score, status",
    "c.image": "file name, x, y (top-left)",
    "c.icon": "icon name, x, y, color, scale",
    "c.sprite": "pixel-art text, x, y, color, scale",
    "c.bitmap": "grid of 0s and 1s, x, y, color",
    "c.grid": "columns, rows, padding",
}
_toolbox_cache = None


def _toolbox_payload():
    """Build (once, then cache) the toolbox data: a preview data-URI for every helper
    snippet and every font. The snippets are our own constant strings, never user input,
    so exec-ing them to render the preview is safe and keeps preview == inserted code."""
    global _toolbox_cache
    if _toolbox_cache is not None:
        return _toolbox_cache
    from .canvas import Canvas
    from .fonts import list_fonts, get_glyphs, font_height, text_width
    from .preview import _data_uri

    helpers = []
    for group, name, desc, snippet, ph, override in _TOOLBOX_HELPERS:
        c = Canvas(64, 32)
        try:
            exec(override or snippet, {"c": c})
        except Exception:  # noqa: BLE001
            pass
        helpers.append({"group": group, "name": name, "desc": desc, "snippet": snippet,
                        "ph": ph, "args": _TOOLBOX_ARGS.get(name, ""),
                        "img": _data_uri(c.to_png_bytes())})

    fonts = []
    for fname in list_fonts():
        g = get_glyphs(fname)
        sample = "".join(ch for ch in "ABC abc 0123" if g.get(ch)) or "".join(sorted(g)[:8]) or "?"
        h = max(1, int(font_height(fname)))
        w = max(1, int(text_width(fname, sample)))
        c = Canvas(w + 2, h + 2)
        try:
            c.text(sample, 1, 1, font=fname, color="white")
        except Exception:  # noqa: BLE001
            pass
        fonts.append({"name": fname, "h": h, "letters": bool(g.get("A")),
                      "img": _data_uri(c.to_png_bytes()), "iw": w + 2, "ih": h + 2})

    from .draw_helpers import _load_icons
    icons = []
    for iname, matrix in sorted(_load_icons().items()):
        if not matrix or not matrix[0]:
            continue
        ih, iw = len(matrix), len(matrix[0])
        s = 3 if max(iw, ih) <= 10 else 2
        c = Canvas(iw * s, ih * s)
        try:
            c.icon(iname, 0, 0, color="white", scale=s)
        except Exception:  # noqa: BLE001
            pass
        icons.append({"name": iname, "img": _data_uri(c.to_png_bytes()), "iw": iw * s, "ih": ih * s})

    from .colors import NAMED
    colors = [{"name": n, "hex": "#%02x%02x%02x" % tuple(NAMED[n][:3])} for n in sorted(NAMED)]

    _toolbox_cache = {"helpers": helpers, "fonts": fonts, "icons": icons, "colors": colors}
    return _toolbox_cache


def _scaffold_new_app(dest, slug, name, width, category, settings, refresh=300):
    """Write a fresh, working starter app tailored to the Create New App dialog: the
    chosen panel width, its category, how often it refreshes, and a list of starter
    settings (each a {"type", "label"} the user picked). Always starts from a working
    example so the new app renders on the very first Save, never a blank page."""
    dest.mkdir(parents=True, exist_ok=True)
    try:
        from .cli import _git_author
        author = _git_author() or "your-name"
    except Exception:  # noqa: BLE001
        author = "your-name"

    inputs = ""
    if settings:
        rows = ["inputs:"]
        for i, spec in enumerate(settings, start=1):
            rows += _new_setting_yaml(i, spec)
        inputs = "\n".join(rows) + "\n"

    (dest / "manifest.yaml").write_text(
        "gdn: 1\n"
        f"id: {slug}\n"
        "version: 0.1.0\n"
        # json.dumps -> a double-quoted scalar that's always valid YAML, so a name
        # or git author with a colon, '#', or quote in it can't corrupt the file.
        f"name: {json.dumps(name)}\n"
        f"author: {json.dumps(author)}\n"
        "description: A new Glance app.\n"
        f"category: {category}\n"
        "entry: app.star\n"
        f"width: {width}\n"
        "height: 32\n"
        f"refresh: {int(refresh)}\n"
        "pages: [main]\n"
        + inputs, encoding="utf-8")

    title = "".join(ch for ch in name.upper() if ch not in '"\\')[:18] or "HELLO"
    lines = [
        f"# {name}: a new Glance app. Edit me!",
        "",
        "def main(c, ctx):",
        '    c.fill("black")',
        f'    c.text_center("{title}", 2, font="6x8", color="green")',
    ]
    if settings:
        lines += ['    msg = ctx.inputs.get("setting1", "")',
                  "    if msg:",
                  '        c.text_center(str(msg).upper(), 16, font="5x7", color="white")']
    else:
        lines += ['    c.text_center("HELLO", 16, font="5x7", color="white")']
    (dest / "app.star").write_text("\n".join(lines) + "\n", encoding="utf-8")
    (dest / ".gitignore").write_text("build/\n*.gdnapp\n", encoding="utf-8")


# ============================================================================
# Styling, matches the GDN brand: dark, LED-green (#00FF00), Montserrat.
# ============================================================================
_CSS = """
@import url('https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap');
:root {
  color-scheme: dark;
  --bg: #0a0d0c; --surface: #111614; --surface2: #0c100e;
  --border: #1c2420; --border2: #2a352e;
  --green: #00ff00; --green-soft: #2bff6e; --green-dark: #00220a;
  --text: #e6e9e7; --muted: #a7b0ab; --dim: #828d87;
  --red: #ff9a9a; --red-bg: #1a0f10; --red-border: #5a2530;
}
* { box-sizing: border-box; }
html, body { height: 100%; margin: 0; }
body { font: 13.5px/1.5 'Montserrat', system-ui, -apple-system, sans-serif;
       background: var(--bg); color: var(--text);
       display: flex; flex-direction: column; }
kbd { font: 600 10.5px 'JetBrains Mono', ui-monospace, Consolas, monospace;
      background: rgba(0,0,0,.28); border-radius: 4px; padding: 1px 5px; margin-left: 6px; }

/* ---- header -------------------------------------------------------- */
header { display: flex; align-items: center; gap: 12px; padding: 10px 16px;
         border-bottom: 1px solid rgba(0,255,0,.14); background: #0b0e0d; flex-wrap: wrap; }
.brand { display: flex; align-items: center; gap: 9px; font-weight: 800;
         font-size: 15px; letter-spacing: -.2px; }
.brand .dot { width: 11px; height: 11px; border-radius: 3px; background: var(--green);
              box-shadow: 0 0 14px rgba(0,255,0,.55); }
.applbl { display: flex; align-items: center; gap: 7px; font-size: 12px; color: var(--muted); }
select { padding: 6px 10px; border-radius: 8px; background: var(--surface);
         color: var(--text); border: 1px solid var(--border2); font: inherit;
         font-size: 12.5px; max-width: 230px; cursor: pointer; }
#appsel { padding: 6px 10px; border-radius: 8px; background: var(--surface); color: var(--text); border: 1px solid var(--border2); font: inherit; font-size: 12.5px; width: 205px; }
#appsel::placeholder { color: var(--dim); }
.appwrap { position: relative; display: inline-block; }
.appmenu { position: absolute; top: calc(100% + 4px); left: 0; z-index: 50; min-width: 205px; max-height: 320px; overflow-y: auto; background: var(--surface); border: 1px solid var(--border2); border-radius: 8px; padding: 4px; box-shadow: 0 12px 30px rgba(0,0,0,.5); }
.appitem { padding: 6px 9px; border-radius: 6px; font-size: 12.5px; color: var(--text); cursor: pointer; white-space: nowrap; }
.appitem:hover { background: var(--green-dark); color: var(--green-soft); }
.appitem.cur { color: var(--green-soft); }
.appitem.sel { background: var(--green-dark); color: var(--green-soft); }
.appmenu .none { padding: 6px 9px; color: var(--dim); font-size: 12px; }
button { padding: 7px 13px; border: 1px solid transparent; border-radius: 8px;
         font: inherit; font-size: 12.5px; font-weight: 600; cursor: pointer; white-space: nowrap; }
button.accent { background: var(--green); color: var(--green-dark); font-weight: 700;
                box-shadow: 0 0 16px rgba(0,255,0,.22); }
button.accent:hover { background: var(--green-soft); }
button.ghost { background: transparent; color: #cfd7d2; border-color: var(--border2); }
button.ghost:hover { border-color: rgba(43,255,110,.5); color: var(--green-soft); }
button.small { padding: 3px 10px; font-size: 12px; }
#tbxbtn { display: inline-flex; align-items: center; gap: 6px; background: var(--green-dark);
          color: var(--green-soft); border-color: rgba(43,255,110,.45); font-weight: 700; }
#tbxbtn:hover { background: rgba(0,255,0,.12); border-color: var(--green-soft); }
#tbxbtn kbd { margin-left: 2px; }
.tbxwrap { position: relative; }
.coach { position: absolute; top: calc(100% + 10px); left: 0; width: 250px; z-index: 30;
         background: var(--surface); border: 1px solid rgba(43,255,110,.45); border-radius: 10px;
         padding: 12px 14px; font-size: 12.5px; line-height: 1.5; color: var(--muted);
         box-shadow: 0 12px 30px rgba(0,0,0,.5), 0 0 20px rgba(0,255,0,.08); }
.coach b { display: block; color: var(--text); margin-bottom: 3px; }
.coach::before { content: ""; position: absolute; top: -6px; left: 26px; width: 10px; height: 10px;
                 background: var(--surface); transform: rotate(45deg);
                 border-left: 1px solid rgba(43,255,110,.45); border-top: 1px solid rgba(43,255,110,.45); }
.coach-btns { display: flex; gap: 8px; margin-top: 10px; }
#save { min-width: 172px; display: inline-flex; align-items: center; justify-content: center; }
.modal .mlabel { display: block; font-size: 12px; color: var(--muted); margin: 0 0 5px; }
.modal .mfull, .modal select { width: 100%; }
.card-head { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 4px; }
.spacer { flex: 1; }
.status { font-size: 12px; color: var(--muted); padding: 5px 12px; border-radius: 999px;
          border: 1px solid var(--border); background: var(--surface2); max-width: 40vw;
          overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.status.ok  { color: var(--green-soft); border-color: rgba(43,255,110,.4); background: rgba(0,255,0,.07); }
.status.bad { color: var(--red); border-color: var(--red-border); }

/* ---- two panes ------------------------------------------------------ */
main { flex: 1; display: flex; min-height: 0; }
.left, .right { min-width: 0; display: flex; flex-direction: column; }
.left { flex: 1; min-width: 480px; }
.right { flex: 1.35; }
.left { border-right: 1px solid var(--border); }
.pane-head { display: flex; align-items: center; gap: 8px; padding: 8px 12px;
             border-bottom: 1px solid var(--border); background: #0b0e0d; flex-wrap: wrap; }
/* slim editor toolbar: the Toolbox + Reload live here so the top row (tabs + Save) never wraps */
.edbar { display: flex; align-items: center; gap: 10px; padding: 6px 12px;
         border-bottom: 1px solid var(--border); background: #0b0e0d; }
.edbar-hint { font-size: 11.5px; color: var(--dim); min-width: 0;
              overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }

/* editor tabs: which file you're looking at */
.tabs { display: flex; gap: 4px; }
.tab { padding: 5px 12px; border-radius: 8px; font-size: 12.5px; cursor: pointer;
       color: var(--muted); border: 1px solid transparent; }
.tab:hover { color: var(--text); background: rgba(255,255,255,.03); }
.tab .sub { display: block; font-size: 10.5px; color: var(--dim); font-weight: 500; }
.tab.active { background: var(--surface); color: var(--text); border-color: var(--border2); }
.tab.active .sub { color: var(--green-soft); }
.tab.missing { opacity: .7; }

/* the "this file is missing" helper banner */
.banner { display: flex; align-items: center; gap: 10px; padding: 9px 14px;
          background: rgba(0,255,0,.05); border-bottom: 1px solid var(--border);
          font-size: 12.5px; color: var(--muted); flex-wrap: wrap; }
.banner b { color: var(--text); }
.banner button { padding: 5px 11px; font-size: 12px; }

/* the editor: a transparent textarea over a color-highlighted <pre> twin. Every metric
   that affects where a glyph lands MUST be identical on both, or the caret drifts. */
.edwrap { position: relative; flex: 1; min-height: 0; background: var(--surface2); }
#ed, #edhl { position: absolute; inset: 0; margin: 0; border: 0; box-sizing: border-box;
             padding: 14px 16px;
             font: 13px/1.55 'JetBrains Mono', ui-monospace, Consolas, monospace;
             font-variant-ligatures: none; letter-spacing: normal; tab-size: 4;
             white-space: pre-wrap; overflow-wrap: break-word; word-break: normal;
             direction: ltr; text-align: left; scrollbar-gutter: stable; }
#ed { z-index: 1; width: 100%; height: 100%; resize: none; outline: 0; overflow: auto;
      padding: 14px 16px 14px 68px;            /* 16 base + 46 gutter + 6 code gap = matches .hlc */
      background: transparent; color: transparent; caret-color: #d9e0dc;
      -webkit-text-fill-color: transparent; }
#ed::selection { background: rgba(0,255,0,.20); color: transparent; -webkit-text-fill-color: transparent; }
#edhl { z-index: 0; overflow: hidden; pointer-events: none; user-select: none; color: #d9e0dc; }
.hlrow { display: flex; }                     /* one row per source line, so numbers track wrapping */
.gutn { flex: 0 0 46px; box-sizing: border-box; padding-right: 12px; text-align: right;
        color: #566b60; user-select: none; border-right: 1px solid var(--border); }
.hlc { flex: 1 1 auto; min-width: 0; padding-left: 6px;
       white-space: pre-wrap; overflow-wrap: break-word; word-break: normal; }
.tk-str  { color: #9fe0b0; }                 /* strings, brand-console green */
.tk-com  { color: var(--dim); }              /* comments, dim */
.tk-kw   { color: #e8d48a; }                 /* def / if / for / return */
.tk-num  { color: #8ecdf5; }                 /* numbers */
.tk-call { color: var(--green-soft); }       /* c.text(...) calls pop in green */
.tk-fn   { color: #cdb4f8; }                 /* other calls: main(, len( */
.tk-key  { color: var(--green-soft); }       /* YAML keys */
#edhl .sq { text-decoration: underline wavy #ff5555; text-decoration-thickness: 1px;
            text-decoration-skip-ink: none; text-underline-offset: 3px; }  /* error squiggle */
.pane-foot.haslint { color: var(--red); }
.fixbtn { margin-left: 8px; padding: 1px 8px; font: 600 11px 'Montserrat', sans-serif;
          background: var(--green-dark); color: var(--green-soft); vertical-align: middle;
          border: 1px solid rgba(43,255,110,.45); border-radius: 6px; cursor: pointer; }
.fixbtn:hover { background: rgba(0,255,0,.12); }
/* autocomplete popup (optional) */
.acmenu { position: absolute; z-index: 12; min-width: 200px; max-width: 340px; max-height: 220px;
          overflow-y: auto; background: var(--surface); border: 1px solid var(--border2);
          border-radius: 8px; padding: 4px; box-shadow: 0 12px 30px rgba(0,0,0,.5);
          font: 12.5px 'JetBrains Mono', ui-monospace, monospace; }
.acit { display: flex; align-items: center; gap: 8px; padding: 4px 8px; border-radius: 6px;
        color: var(--text); cursor: pointer; white-space: nowrap; }
.acit.sel { background: var(--surface2); color: var(--green-soft); }
.acit .achint { margin-left: auto; color: var(--dim); font-size: 11px; padding-left: 14px; }
.acit .acsw { width: 12px; height: 12px; border-radius: 3px; border: 1px solid var(--border2); flex: 0 0 auto; }
body.dropping::after { content: "Drop your PNG to add it to this app"; position: fixed; inset: 0;
  z-index: 60; display: flex; align-items: center; justify-content: center;
  font: 700 18px 'Montserrat', sans-serif; color: var(--green-soft);
  background: rgba(0,20,5,.72); border: 3px dashed rgba(43,255,110,.6); pointer-events: none; }
/* pixel-art sprite editor */
.modal.spr { width: 480px; max-width: 92vw; }
.modal.spr h2 { margin: 0 0 4px; font-size: 18px; }
.sprsub { color: var(--muted); font-size: 12.5px; margin: 0 0 10px; }
.spr-toolbar { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; margin: 8px 0; }
.spr-pal { display: flex; flex-wrap: wrap; gap: 4px; }
.spr-sw { width: 20px; height: 20px; border-radius: 4px; border: 1px solid var(--border2); cursor: pointer; padding: 0; }
.spr-sw.sel { outline: 2px solid var(--green); outline-offset: 1px; }
.spr-sw.erase { background: repeating-linear-gradient(45deg,#333 0 4px,#111 4px 8px); }
#sprcanvas { display: block; margin: 8px auto; image-rendering: pixelated; background: #000;
  border: 1px solid var(--border2); border-radius: 6px; cursor: crosshair; touch-action: none; }
.pane-foot { padding: 6px 14px; border-top: 1px solid var(--border);
             font-size: 11.5px; color: var(--dim); }

/* ---- right pane: the live preview ----------------------------------- */
.right { background: #090b0a; }
.rhead { justify-content: flex-start; }
.ptitle { font-size: 12px; text-transform: uppercase; letter-spacing: .9px;
          color: var(--muted); font-weight: 700; }
.toggle { display: inline-flex; align-items: center; gap: 6px; font-size: 12px;
          color: var(--muted); cursor: pointer; }
.toggle input[type=checkbox] { accent-color: var(--green); }
.rhead input[type=datetime-local] { background: var(--surface2); color: var(--text);
       border: 1px solid var(--border2); border-radius: 6px; padding: 3px 6px;
       font: inherit; font-size: 12px; }
.coords { margin-left: auto; font: 600 11.5px 'JetBrains Mono', ui-monospace, monospace;
          color: var(--dim); white-space: nowrap; }
.coords.live { color: var(--green-soft); }
.rbody { flex: 1; overflow: auto; padding: 16px; position: relative; }
.sp { display: inline-block; width: 14px; height: 14px; border: 2px solid rgba(0,255,0,.25); border-top-color: var(--green); border-radius: 50%; animation: gspin .7s linear infinite; vertical-align: -2px; }
@keyframes gspin { to { transform: rotate(360deg); } }
.busy { position: absolute; inset: 0; display: flex; align-items: center; justify-content: center; gap: 10px; background: rgba(8,12,14,.6); color: #dfefe0; font-weight: 600; z-index: 6; }
button.accent.working { opacity: .9; cursor: progress; }
button.accent .sp { border-color: rgba(0,0,0,.3); border-top-color: #0b0f14; }
.rhint { font-size: 12px; color: var(--dim); margin: 0 0 14px; }

/* cards: inputs form + console */
.card { background: var(--surface); border: 1px solid var(--border); border-radius: 12px;
        padding: 14px 16px; margin-bottom: 16px; }
.card-title { font-size: 11.5px; text-transform: uppercase; letter-spacing: .8px;
              color: var(--muted); font-weight: 700; margin-bottom: 2px; }
.card-hint { font-size: 11.5px; color: var(--dim); margin-bottom: 10px; }
.inputs { display: flex; flex-wrap: wrap; gap: 14px; }
.inputs .f { display: flex; flex-direction: column; gap: 4px; min-width: 130px; }
.inputs label { font-size: 11.5px; color: var(--muted); font-weight: 600; }
.inputs .help { font-size: 11.5px; color: var(--dim); max-width: 210px; }
.inputs input, .inputs select { padding: 6px 9px; border-radius: 7px;
       border: 1px solid var(--border2); background: var(--surface2); color: var(--text);
       font: inherit; font-size: 12.5px; }
.inputs input[type=color] { padding: 2px; width: 60px; height: 30px; }
.inputs input[type=checkbox] { width: 17px; height: 17px; accent-color: var(--green); }

/* the "+ Add page" bar under the rendered pages */
.addpagebar { display: flex; align-items: center; gap: 10px; margin: 2px 0 20px; }
.addpagebar .addpagehint { color: var(--muted); font-size: 12px; }
#addpagebtn { border-style: dashed; }

/* each rendered page of the app */
.panel { margin-bottom: 20px; }
.panel .h { display: flex; gap: 10px; align-items: baseline; margin-bottom: 10px; }
.panel .h .name { font-weight: 700; font-size: 14px; }
.panel .h .dims { color: var(--muted); font-size: 12px; letter-spacing: .3px;
                  font-family: 'JetBrains Mono', ui-monospace, Consolas, monospace; }
.editimg { margin-left: 6px; padding: 2px 10px; font: 600 11px 'Montserrat', sans-serif;
           border-radius: 6px; border: 1px solid var(--border2); background: transparent;
           color: var(--muted); cursor: pointer; align-self: center; }
.editimg:hover { border-color: rgba(43,255,110,.5); color: var(--green-soft); }
/* the per-page remove button (only shown when an app has more than one page) */
.pagex { margin-left: 6px; width: 22px; height: 22px; padding: 0; line-height: 1;
         border-radius: 6px; border: 1px solid var(--border2); background: transparent;
         color: var(--muted); cursor: pointer; font-size: 15px; align-self: center; }
.pagex:hover { border-color: rgba(229,72,77,.6); color: #ff6b6b; background: rgba(229,72,77,.08); }
.editimg.active { background: var(--green); color: var(--green-dark); border-color: var(--green);
                  box-shadow: 0 0 10px rgba(0,255,0,.25); }
.screen-wrap { overflow-x: auto; display: flex; justify-content: safe center; padding: 16px; border-radius: 12px;
        background: radial-gradient(120% 140% at 50% 0%, #131714 0%, #090b0a 100%);
        border: 1px solid var(--border); }
.screen { position: relative; display: inline-block; line-height: 0; border-radius: 3px;
          box-shadow: 0 0 40px rgba(0,255,0,.10); }
.screen img { image-rendering: pixelated; display: block;
       -webkit-user-drag: none; user-select: none; }   /* never native-drag the panel image */
.screen.grid::after { content: ""; position: absolute; inset: 0; pointer-events: none;
   background-image: linear-gradient(to right, rgba(0,0,0,.34) 1px, transparent 1px),
     linear-gradient(to bottom, rgba(0,0,0,.34) 1px, transparent 1px);
   background-size: var(--cell) var(--cell); mix-blend-mode: multiply; }

/* draggable image-placement boxes, one per c.image() call.
   Outline (not border) so the box never shifts the geometry; the PNG ghost paints
   only while actually dragging, so a selected image is never drawn on top of itself. */
.imgbox { position: absolute; box-sizing: border-box; cursor: move; z-index: 5;
          outline: 1px dashed rgba(0,255,0,.6); outline-offset: -1px;
          background-size: 100% 100%; background-repeat: no-repeat; image-rendering: pixelated;
          background-image: none; opacity: 0; transition: opacity .1s; touch-action: none;
          -webkit-user-drag: none; user-select: none; }
.placing .imgbox { opacity: .6; }                                /* visible outline while the tool is open */
.imgbox:hover, .imgbox.sel { opacity: 1; }                       /* full outline on hover/select */
.imgbox.sel { outline-style: solid; outline-color: var(--green); }
.imgbox.drag { opacity: 1; outline-style: solid; outline-color: var(--green);
               background-image: var(--img); }                   /* show the PNG only while dragging */
.imgbox.locked { cursor: default; outline-color: rgba(255,255,255,.35); }
.imgbox.art { outline-color: rgba(120,210,255,.75); }            /* pixel art: a distinct hue from images */
.imgbox.art.sel { outline-color: rgba(120,210,255,1); }
.imgbox.art.drag { outline-color: rgba(120,210,255,1); background-image: none; }   /* no PNG to show */
.imgbox::after { content: ""; position: absolute; inset: -6px; }   /* fat hit area for tiny sprites */
.imgbox .rz { position: absolute; right: -5px; bottom: -5px; width: 10px; height: 10px;
              background: var(--green); border: 1px solid #04210b; border-radius: 2px;
              cursor: nwse-resize; display: none; z-index: 2; }
.imgbox.sel .rz { display: block; }
.imgbox .imgx { position: absolute; top: -9px; right: -9px; width: 16px; height: 16px; z-index: 3;
                display: none; align-items: center; justify-content: center; cursor: pointer;
                background: var(--red-border); color: #fff; border-radius: 50%; font-size: 12px; line-height: 1; }
.imgbox.sel .imgx { display: flex; }
.pngpicks { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 8px; }

/* ---- Toolbox: font browser + helper inventory ---------------------- */
.modal.tbx { width: 820px; max-width: 94vw; height: min(620px, 88vh); padding: 0;
             display: flex; flex-direction: column; overflow: hidden; }
.tbx-head { display: flex; align-items: center; gap: 10px; padding: 12px 16px;
            border-bottom: 1px solid var(--border2); }
.tbx-title { font-weight: 800; font-size: 15px; }
.tbx-tabs { display: flex; gap: 4px; margin-left: 6px; }
.tbx-tab { padding: 4px 12px; border-radius: 8px; font: 600 12.5px 'Montserrat', sans-serif;
           border: 1px solid transparent; background: transparent; color: var(--muted); cursor: pointer; }
.tbx-tab:hover { color: var(--text); }
.tbx-tab.active { background: var(--surface2); color: var(--green-soft); border-color: var(--border2); }
.tbxdocs { padding: 4px 11px; border-radius: 8px; border: 1px solid var(--border2); color: #cfd7d2;
           font: 600 12px 'Montserrat', sans-serif; text-decoration: none; }
.tbxdocs:hover { border-color: rgba(43,255,110,.5); color: var(--green-soft); }
.tbx-body { flex: 1; overflow-y: auto; padding: 14px 16px; }
.tbx-loading { color: var(--dim); padding: 24px; text-align: center; }
.tbx-group { font-size: 11px; text-transform: uppercase; letter-spacing: .8px; color: var(--muted);
             font-weight: 700; margin: 16px 0 8px; }
.tbx-group:first-child { margin-top: 0; }
.tbx-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(160px, 1fr)); gap: 10px; }
.tbx-tile { display: flex; flex-direction: column; gap: 4px; padding: 8px; text-align: left;
            background: var(--surface2); border: 1px solid var(--border2); border-radius: 10px; cursor: pointer; }
.tbx-tile:hover { border-color: rgba(43,255,110,.55); }
.tbx-tile img { width: 100%; height: 62px; object-fit: contain; background: #000; border-radius: 6px;
                image-rendering: pixelated; }
.tbx-tile .nm { font: 600 12px 'JetBrains Mono', ui-monospace, monospace; color: var(--green-soft); }
.tbx-tile .ds { font-size: 11px; color: var(--dim); }
.tbx-foot { padding: 9px 16px; border-top: 1px solid var(--border2); background: var(--surface2);
            font: 12px/1.4 'JetBrains Mono', ui-monospace, monospace; color: #cfe9d2;
            white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.tbx-frow { display: flex; align-items: center; gap: 12px; padding: 7px 6px; border-radius: 8px; cursor: pointer; }
.tbx-frow:hover { background: var(--surface2); }
.tbx-frow .fname { flex: 0 0 128px; font: 600 12px 'JetBrains Mono', ui-monospace, monospace; color: var(--text); }
.tbx-frow .fprev { flex: 1; min-width: 0; display: flex; align-items: center; gap: 10px; }
.tbx-frow .fprev img { background: #000; image-rendering: pixelated; border-radius: 4px; }
.tbx-frow .ftag { font-size: 10.5px; color: var(--dim); }
.tbx-frow .fchip { flex: 0 0 auto; font: 600 11px 'JetBrains Mono', ui-monospace, monospace; }

/* errors + console text */
.err { white-space: pre-wrap; font-family: 'JetBrains Mono', ui-monospace, monospace;
       font-size: 12px; color: var(--red); background: var(--red-bg);
       border: 1px solid var(--red-border); border-radius: 10px; padding: 14px; }
.err::before { content: "Something went wrong, here's the message:"; display: block;
       font-family: 'Montserrat', sans-serif; font-weight: 700; color: #ffc2c2;
       margin-bottom: 8px; }
#console { margin: 0; color: #9fe0b0; white-space: pre-wrap; max-height: 190px;
           overflow: auto; font: 12px/1.55 'JetBrains Mono', ui-monospace, monospace; }
#console .prob { color: var(--red); }
#console .tip { color: #e8d48a; }

/* ---- Debug log (failed requests) ------------------------------------- */
#dbgbtn { position: fixed; right: 14px; bottom: 14px; z-index: 69;
  display: inline-flex; align-items: center; gap: 7px; padding: 6px 12px;
  border-radius: 999px; cursor: pointer;
  font: 600 11.5px 'Montserrat', sans-serif; color: var(--dim);
  background: var(--surface2); border: 1px solid var(--border); }
#dbgbtn:hover { color: var(--muted); border-color: var(--border2); }
.dbg-count { min-width: 17px; height: 17px; padding: 0 5px; border-radius: 999px;
  display: inline-flex; align-items: center; justify-content: center;
  font: 700 10.5px 'JetBrains Mono', ui-monospace, monospace;
  color: var(--red); background: var(--red-bg); border: 1px solid var(--red-border); }
.dbgpanel { position: fixed; right: 14px; bottom: 52px; z-index: 70;
  width: min(520px, calc(100vw - 28px)); max-height: min(60vh, 540px);
  display: flex; flex-direction: column;
  background: var(--surface); border: 1px solid var(--border2); border-radius: 12px;
  box-shadow: 0 24px 70px rgba(0,0,0,.6), 0 0 0 1px rgba(0,255,0,.08); }
.dbg-head { display: flex; align-items: center; gap: 8px; padding: 10px 12px;
  border-bottom: 1px solid var(--border); }
.dbg-title { font: 800 13px 'Montserrat', sans-serif; color: var(--text); }
.dbg-hint { font-size: 11px; color: var(--dim); }
.dbg-list { overflow-y: auto; padding: 8px; display: flex; flex-direction: column; gap: 6px; }
.dbg-empty { padding: 14px 10px; font-size: 12px; color: var(--dim); }
.dbg-item { border: 1px solid var(--border); border-radius: 9px; background: var(--surface2); }
.dbg-item summary { display: flex; align-items: center; gap: 8px; padding: 7px 10px;
  cursor: pointer; list-style: none; min-width: 0; }
.dbg-item summary::-webkit-details-marker { display: none; }
.dbg-item[open] > summary { border-bottom: 1px solid var(--border); }
.dbg-badge { flex: 0 0 auto; padding: 1px 7px; border-radius: 999px;
  font: 700 10.5px 'JetBrains Mono', ui-monospace, monospace;
  color: var(--red); background: var(--red-bg); border: 1px solid var(--red-border); }
.dbg-label { font: 600 12px 'JetBrains Mono', ui-monospace, monospace; color: var(--text);
  overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.dbg-n { flex: 0 0 auto; color: var(--red); font: 700 11px 'JetBrains Mono', ui-monospace, monospace; }
.dbg-time { margin-left: auto; flex: 0 0 auto;
  font: 11px 'JetBrains Mono', ui-monospace, monospace; color: var(--dim); }
.dbg-msg { padding: 8px 10px 0; font-size: 12px; color: var(--red); }
.dbg-detail { margin: 6px 10px 10px; padding: 9px 10px; border-radius: 7px;
  background: var(--bg); border: 1px solid var(--border);
  font: 11.5px/1.55 'JetBrains Mono', ui-monospace, monospace; color: var(--muted);
  white-space: pre-wrap; word-break: break-word; overflow: auto; max-height: 220px; }

/* ---- Create-New-App modal ------------------------------------------- */
.overlay { position: fixed; inset: 0; background: rgba(0,0,0,.62); display: flex;
           align-items: center; justify-content: center; z-index: 40; }
.modal { width: 420px; max-width: 92vw; max-height: 90vh; overflow-y: auto;
         background: var(--surface);
         border: 1px solid var(--border2); border-radius: 14px; padding: 22px 24px;
         box-shadow: 0 24px 70px rgba(0,0,0,.6), 0 0 0 1px rgba(0,255,0,.08); }
.modal h2 { margin: 0 0 6px; font-size: 16px; font-weight: 800; }
.modal p { margin: 0 0 14px; font-size: 12.5px; color: var(--muted); }
.modal input { width: 100%; padding: 9px 11px; border-radius: 8px; font: inherit;
         border: 1px solid var(--border2); background: var(--surface2); color: var(--text); }
.modal .slug { font: 11.5px 'JetBrains Mono', monospace; color: var(--green-soft);
         margin: 8px 0 0; min-height: 16px; }
.modal .mErr { font-size: 12px; color: var(--red); margin: 6px 0 0; min-height: 16px; }
.modal input.invalid { border-color: var(--red); background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='6' height='3'><path d='M0 2.5 Q1.5 0.5 3 2.5 T6 2.5' fill='none' stroke='%23ff9a9a' stroke-width='0.9'/></svg>"); background-repeat: repeat-x; background-position: left bottom; }
.modal-btns { display: flex; justify-content: flex-end; gap: 8px; margin-top: 16px; }
.modal .mhint { font-size: 11.5px; color: var(--dim); margin: 0 0 8px; }
.newsettings { display: flex; flex-direction: column; gap: 6px; margin: 0 0 8px; }
.setrow { display: flex; flex-wrap: wrap; gap: 6px; align-items: center; }
.modal .setrow select { flex: 0 0 128px; width: auto; }
.modal .setrow input { flex: 1 1 auto; width: auto; min-width: 0; }
.modal .setrow input.setchoices { flex: 1 1 100%; }   /* choices wrap to their own line */
.setrow .setremove { flex: 0 0 auto; padding: 4px 10px; }

/* ---- Publish (Validate & Submit) modal ------------------------------ */
.modal ol.pubsteps { margin: 0 0 12px; padding-left: 20px; font-size: 12.5px;
         color: var(--muted); line-height: 1.5; }
.modal ol.pubsteps li { margin: 5px 0; }
.modal ol.pubsteps b { color: var(--text); font-weight: 700; }
.pubnote { font-size: 12px; color: var(--dim); margin: 0 0 12px; }
.pubagree { display: flex; gap: 9px; align-items: flex-start; font-size: 12.5px;
         color: var(--text); cursor: pointer; padding: 10px 12px; border-radius: 9px;
         border: 1px solid var(--border2); background: var(--surface2); }
.pubagree input { width: 16px; height: 16px; margin: 1px 0 0; flex: 0 0 auto;
         accent-color: var(--green); cursor: pointer; }
.pubprogress { font: 12px/1.5 'JetBrains Mono', ui-monospace, monospace;
         color: var(--green-soft); margin: 12px 0 0; display: flex; align-items: center; gap: 8px; }
.pubprogress .pubok { color: var(--green-soft); }
.pubprogress .pubok a { color: var(--green); text-decoration: underline; }
.importprev { max-width: 100%; image-rendering: pixelated; background: #000;
         border: 1px solid var(--border2); border-radius: 6px; padding: 6px; margin: 0 0 6px; display: block; }
/* Delete-app: a red-tinted ghost button + a red confirm button */
.ghost.danger:hover { color: #ffd0d0; border-color: var(--red-border); background: var(--red-bg); }
.accent.danger { background: #d94651; color: #fff; box-shadow: 0 0 14px rgba(217,70,81,.35); }
.accent.danger:hover { background: #e35862; }
.accent.danger:disabled { background: #4a2a2d; color: #b99; box-shadow: none; cursor: default; }
/* ---- Validate result popup (LED pixel check / X) --------------------- */
.vpop { position: fixed; left: 50%; top: 40%; z-index: 60;
        transform: translate(-50%, -50%);
        display: flex; flex-direction: column; align-items: center; gap: 4px;
        min-width: 264px; max-width: 340px; padding: 24px 34px 22px;
        background: var(--surface); border: 1px solid var(--border2); border-radius: 14px;
        box-shadow: 0 24px 70px rgba(0,0,0,.6), 0 0 0 1px rgba(0,255,0,.08);
        text-align: center; }
.vpop::before { content: ""; position: absolute; inset: 0; border-radius: inherit; pointer-events: none;
        background: repeating-linear-gradient(0deg, rgba(0,0,0,.2) 0 1px, transparent 1px 3px);
        opacity: .5; }
.vpop.ok   { border-color: rgba(43,255,110,.45); cursor: pointer; }
.vpop.fail { border-color: var(--red-border);
        box-shadow: 0 24px 70px rgba(0,0,0,.6), 0 0 22px rgba(255,120,120,.14); }
.vpop.in { animation: vin .28s cubic-bezier(.2,1.4,.4,1) both; }
.vpop.ok.in { animation: vin .28s cubic-bezier(.2,1.4,.4,1) both,
              vpulse .8s ease-in-out .3s 2; }
.vpop.out { animation: vout .18s ease-in forwards; }
@keyframes vin  { 0% { opacity: 0; transform: translate(-50%,-50%) scale(.88); }
                  70% { transform: translate(-50%,-50%) scale(1.03); }
                  100% { opacity: 1; transform: translate(-50%,-50%) scale(1); } }
@keyframes vout { to { opacity: 0; transform: translate(-50%,-50%) scale(.95); } }
@keyframes vpulse {
  0%, 100% { box-shadow: 0 24px 70px rgba(0,0,0,.6), 0 0 16px rgba(0,255,0,.14); }
  50%      { box-shadow: 0 24px 70px rgba(0,0,0,.6), 0 0 36px rgba(0,255,0,.38); } }
.vicon { height: 66px; display: flex; align-items: center; justify-content: center; margin: 2px 0 8px; }
.vmark { position: relative; width: 56px; height: 56px; display: inline-block; }
#vcheck { color: var(--green); filter: drop-shadow(0 0 8px rgba(0,255,0,.55)); }
#vcross { color: var(--red);   filter: drop-shadow(0 0 8px rgba(255,120,120,.45)); }
#vcheck .ck { position: absolute; left: 16px; top: 3px; width: 19px; height: 40px;
              border: solid currentColor; border-width: 0 7px 7px 0; transform: rotate(45deg); }
#vcross .x1, #vcross .x2 { position: absolute; left: 3px; top: 24px; width: 50px; height: 7px;
              background: currentColor; border-radius: 4px; }
#vcross .x1 { transform: rotate(45deg); }
#vcross .x2 { transform: rotate(-45deg); }
.vmark.play { animation: vmpop .34s cubic-bezier(.2,1.5,.4,1) both; }   /* mark pops in */
@keyframes vmpop { 0% { opacity: 0; transform: scale(.4); }
                   60% { opacity: 1; transform: scale(1.12); }
                   100% { opacity: 1; transform: scale(1); } }
.vhead { font-size: 17px; font-weight: 800; letter-spacing: -.2px; }
.vpop.ok .vhead   { color: var(--green-soft); }
.vpop.fail .vhead { color: var(--red); }
.vsub { font: 12px/1.5 'JetBrains Mono', ui-monospace, monospace; color: var(--muted); }
.vclose { position: absolute; top: 8px; right: 8px; width: 26px; height: 26px; padding: 0;
          display: none; align-items: center; justify-content: center;
          background: transparent; border: 1px solid transparent; border-radius: 7px;
          color: var(--dim); font-size: 12px; line-height: 1; cursor: pointer; }
.vpop.fail .vclose { display: inline-flex; }
.vclose:hover { color: var(--red); border-color: var(--red-border); background: var(--red-bg); }
@media (prefers-reduced-motion: reduce) {
  .vpop.in, .vpop.ok.in, .vpop.out, .vicon svg.play .px {
    animation-duration: 1ms; animation-delay: 0ms; } }

/* ---- a setting the code never reads --------------------------------- */
.inputs .f.unused { border-left: 2px solid var(--red-border); padding-left: 10px; }
.deadtag { margin-left: 7px; padding: 1px 7px; border-radius: 999px; font-size: 10px;
           font-weight: 700; letter-spacing: .3px; text-transform: uppercase;
           color: var(--red); background: var(--red-bg); border: 1px solid var(--red-border); }
.deadfix { display: flex; flex-direction: column; align-items: flex-start; gap: 6px;
           max-width: 230px; margin-top: 2px; }
.deadfix span { font-size: 11.5px; color: var(--dim); }

/* ---- welcome screen -------------------------------------------------- */
/* Sits in the flex flow where <main> would be (not a fixed overlay), so the header
   stays usable and every modal keeps its own stacking order. */
.lander { flex: 1; min-height: 0; overflow-y: auto;
          background: radial-gradient(1200px 560px at 50% -10%, rgba(0,255,0,.06), transparent 70%), var(--bg); }
.modesw { display: inline-flex; border: 1px solid var(--border2); border-radius: 8px; overflow: hidden; flex-shrink: 0; }
.modesw a { padding: 5px 12px; font-size: 12.5px; font-weight: 600; color: var(--muted); text-decoration: none; cursor: pointer; }
.modesw a:hover { color: var(--text); }
.modesw a.on { background: rgba(43,255,110,.14); color: var(--green); cursor: default; }
header button:disabled, header input:disabled { opacity: .4; cursor: default; }
header button:disabled:hover { border-color: var(--border2); color: #cfd7d2; }
.landwrap { max-width: 980px; margin: 0 auto; padding: 26px 24px 40px;
            display: flex; flex-direction: column; gap: 16px; }
.landcard { background: var(--surface); border: 1px solid var(--border);
            border-radius: 16px; padding: 22px 24px; }

/* hero */
.landhero { display: grid; grid-template-columns: minmax(0,1fr) minmax(0,1.15fr);
            gap: 28px; align-items: center; padding: 30px 28px; }
.landtitle { margin: 0; font-size: 31px; font-weight: 800; letter-spacing: -.9px; line-height: 1.15; }
.landtitle .hgreen { color: var(--green-soft); }
.landsub { margin: 12px 0 0; color: var(--muted); font-size: 13.5px; max-width: 40ch; line-height: 1.6; }
.landactions { display: flex; align-items: center; gap: 18px; flex-wrap: wrap; margin: 22px 0 0; }
.landactions button.accent { padding: 11px 20px; font-size: 14px; border-radius: 10px; }
.landquick { color: var(--green-soft); font-size: 13px; font-weight: 700; text-decoration: none; }
.landquick:hover { text-decoration: underline; }

/* hero visual: the editor window + the panel it draws */
/* Code above, panel below: a 128x32 panel is 4:1, so it reads as a strip under the
   code that draws it rather than a column beside it. */
.herovis { display: flex; flex-direction: column; gap: 12px; }
@media (max-width: 900px) { .landhero { grid-template-columns: 1fr; } }
.codewin, .ledwin { background: #0c100e; border: 1px solid var(--border2); border-radius: 11px;
                    overflow: hidden; display: flex; flex-direction: column; }
.winbar { display: flex; align-items: center; gap: 6px; padding: 7px 10px;
          background: #0f1412; border-bottom: 1px solid var(--border); }
.tl { width: 9px; height: 9px; border-radius: 50%; display: inline-block; }
.tl.r { background: #ff5f57; } .tl.y { background: #febc2e; } .tl.g { background: #28c840; }
.wintab { margin-left: 6px; font: 11px 'JetBrains Mono', ui-monospace, monospace; color: var(--muted); }
.winnote { margin-left: auto; font: 10px 'JetBrains Mono', ui-monospace, monospace; color: var(--dim); }
.codebody { margin: 0; padding: 11px 12px; font: 10.5px/1.75 'JetBrains Mono', ui-monospace, monospace;
            color: #d9e0dc; overflow-x: auto; }
.codebody .ln { display: inline-block; width: 15px; color: #4a554e; user-select: none; }
.codebody .kw { color: #c792ea; } .codebody .fn { color: #82aaff; }
.codebody .st { color: var(--green-soft); } .codebody .nm { color: #f78c6c; }
.codebody .pa { color: #a7b0ab; }
.ledwin .leddot { width: 7px; height: 7px; border-radius: 50%; background: var(--green);
                  box-shadow: 0 0 9px rgba(0,255,0,.6); display: inline-block; }
.ledstage { display: grid; place-items: center; padding: 13px 14px;
            background: #000; border-top: 1px solid #10160f; }
.ledimg { width: 100%; height: auto; display: block;
          image-rendering: pixelated; border-radius: 2px;
          filter: drop-shadow(0 0 16px rgba(0,255,0,.24)); }

/* section heads */
.landhead { display: flex; align-items: center; gap: 9px; }
.lh-ico { color: var(--green-soft); display: inline-flex; }
.lh-title { font-size: 11.5px; font-weight: 800; letter-spacing: .7px;
            text-transform: uppercase; color: var(--text); }
.landcount { font-size: 11.5px; color: var(--dim); }
.landhead .spacer { flex: 1; }
.sortlbl { display: inline-flex; align-items: center; gap: 7px; font-size: 11.5px; color: var(--dim); }
.sortlbl select { padding: 5px 9px; font-size: 11.5px; border-radius: 8px; max-width: 150px; }
.viewtog { display: inline-flex; gap: 3px; padding: 3px; border-radius: 9px;
           background: var(--surface2); border: 1px solid var(--border2); }
.viewtog button { padding: 4px 8px; border-radius: 6px; background: transparent;
                  border: 0; color: var(--dim); display: inline-flex; }
.viewtog button:hover { color: var(--text); }
.viewtog button.on { background: var(--green-dark); color: var(--green-soft); }

/* app grid / list. Chips size to their name so nothing is ever truncated - app
   folder names are how you tell them apart, and "ported-christmascount..." isn't. */
.landapps { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 15px; }
.landapps.list { flex-direction: column; flex-wrap: nowrap; gap: 5px; }
.landapp { display: inline-flex; align-items: center; gap: 9px; padding: 10px 13px; text-align: left;
           background: var(--surface2); border: 1px solid var(--border2); border-radius: 10px;
           color: var(--text); font-size: 12.5px; font-weight: 600; }
.landapp:hover { border-color: rgba(43,255,110,.55); color: var(--green-soft); background: #0e1410; }
.landapp .aico { color: #55705f; flex: 0 0 auto; display: inline-flex; }
.landapp:hover .aico { color: var(--green-soft); }
.landapp-name { white-space: nowrap; }
.landapps.list .landapp { width: 100%; }
.landapp.last { border-color: rgba(43,255,110,.42); }
.landapp-tag { margin-left: auto; flex: 0 0 auto; font-size: 9.5px; font-weight: 700;
               letter-spacing: .3px; text-transform: uppercase; color: var(--green-soft);
               background: var(--green-dark); border-radius: 999px; padding: 2px 7px; }
.landnone { color: var(--dim); font-size: 13px; padding: 6px 0; }
.landnone code { font-family: 'JetBrains Mono', ui-monospace, monospace; color: var(--muted); }

/* new here? cards */
.landlinks { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
             gap: 11px; margin-top: 15px; }
.landlinks a { display: flex; align-items: flex-start; gap: 11px; padding: 14px;
               border: 1px solid var(--border2); border-radius: 12px;
               background: var(--surface2); text-decoration: none; }
.landlinks a:hover { border-color: rgba(43,255,110,.5); background: #0e1410; }
.ltile { flex: 0 0 auto; width: 34px; height: 34px; border-radius: 9px;
         display: grid; place-items: center; color: var(--green-soft);
         background: var(--green-dark); border: 1px solid rgba(43,255,110,.22); }
.ltxt { min-width: 0; }
.ltxt b { display: block; font-size: 12.5px; color: var(--text); margin-bottom: 3px; }
.ltxt span { display: block; font-size: 11.5px; color: var(--dim); line-height: 1.5; }
.lchev { margin-left: auto; align-self: center; color: #4a554e; flex: 0 0 auto; }
.landlinks a:hover .lchev { color: var(--green-soft); }

/* ---- Sequence preview: your app in the scroll, between two neighbors ---- */
#seqcard .seqbezels { display: flex; flex-direction: column; gap: 10px; margin: 10px 0 12px; }
.seqbezel { background: #05060a; border: 1px solid #1b2230; border-radius: 10px;
            padding: 10px 12px; }
.seqbezel canvas { display: block; height: auto; margin: 0 auto; border-radius: 3px;
                   cursor: zoom-in; }
.seqbezel .seqplate { text-align: center; margin-top: 6px; font-size: 11px;
                      font-weight: 700; letter-spacing: .12em; color: #5a6880; }
.seqctl { display: flex; flex-wrap: wrap; gap: 14px; align-items: center; margin: 6px 0 2px; }
.seqseg { display: flex; border: 1px solid var(--edge, #2a3330); border-radius: 7px;
          overflow: hidden; }
.seqseg button { background: transparent; color: var(--dim); border: 0; cursor: pointer;
                 font: inherit; font-size: 11.5px; padding: 5px 10px;
                 border-right: 1px solid var(--edge, #2a3330); }
.seqseg button:last-child { border-right: 0; }
.seqseg button.on { background: var(--green-dark, #123a1f); color: var(--green-soft, #2bff6e);
                    font-weight: 700; }
#seqoverlay { position: fixed; inset: 0; z-index: 90; display: none; flex-direction: column;
              align-items: center; justify-content: center; gap: 14px;
              background: rgba(4,5,9,.94); padding: 24px; }
#seqoverlay.open { display: flex; }
#seqoverlay canvas { height: auto; border-radius: 6px;
                     box-shadow: 0 20px 80px rgba(0,0,0,.8); }
#seqoverlay .seqotitle { font-weight: 700; letter-spacing: .12em; color: #7a8aa8; }

[hidden] { display: none !important; }
"""


# ============================================================================
# Frontend logic, vanilla JS, no build step.
# ============================================================================
_JS = r"""
let files = {};        // filename -> current editor content
let missing = [];      // filenames not on disk for the open app
let currentApp = null; // app folder name
let appList = [];      // every app in apps/ (for the searchable picker)
let activeTab = 'app.star';
let pristine = {};     // last saved/loaded copy of `files`, for unsaved-change checks
let loadSeq = 0;       // drops out-of-order /files responses when switching apps fast
let renderSeq = 0;     // drops out-of-order /frames.json responses (stale previews)
let _inT;              // debounce timer for live edits to the settings form
let inputSchema = [];  // the open app's settings, as the last render described them

const esc = s => String(s).replace(/[&<>"']/g, c =>
  ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const $ = id => document.getElementById(id);
const appQS = () => currentApp ? 'app=' + encodeURIComponent(currentApp) : '';
const slugify = s => s.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '') || 'my-app';

/* ==== Debug log: a structured record of every failed Studio request ==== */
const DBG_MAX = 50;
const dbgLog = [];     // newest first: {t, label, method, url, status, message, detail, n}
let dbgUnseen = 0;
const _dbgStamp = () => new Date().toISOString().replace('T', ' ').slice(0, 19);
function dbgAdd(e) {
  const top = dbgLog[0];
  if (top && top.label === e.label && String(top.status) === String(e.status)
      && top.message === e.message && top.detail === e.detail) {
    top.n += 1; top.t = _dbgStamp();     // repeat of the same failure: count it, don't spam
  } else {
    e.n = 1; e.t = _dbgStamp();
    dbgLog.unshift(e);
    if (dbgLog.length > DBG_MAX) dbgLog.pop();
    if ($('dbgpanel').hidden) dbgUnseen++;
  }
  dbgPaintBadge();
  if (!$('dbgpanel').hidden) dbgRender();
}
function dbgPaintBadge() {
  const b = $('dbgcount');
  b.textContent = dbgUnseen > 99 ? '99+' : String(dbgUnseen);
  b.hidden = dbgUnseen === 0;
}
function dbgToggle(show) {
  const p = $('dbgpanel');
  p.hidden = (show === undefined) ? !p.hidden : !show;
  if (!p.hidden) { dbgUnseen = 0; dbgPaintBadge(); dbgRender(); }
}
function dbgRender() {
  const list = $('dbglist');
  if (!dbgLog.length) {
    list.innerHTML = '<div class="dbg-empty">No failures recorded. When a request to the Studio server fails, the details land here.</div>';
    return;
  }
  list.innerHTML = dbgLog.map((e, i) => `
    <details class="dbg-item"${i === 0 ? ' open' : ''}>
      <summary>
        <span class="dbg-badge">${esc(String(e.status))}</span>
        <span class="dbg-label">${esc(e.label)}</span>
        ${e.n > 1 ? '<span class="dbg-n">x' + e.n + '</span>' : ''}
        <span class="dbg-time">${esc(e.t.slice(11))}</span>
      </summary>
      ${e.message ? '<div class="dbg-msg">' + esc(e.message) + '</div>' : ''}
      <pre class="dbg-detail">${esc(e.method + ' ' + e.url + (e.detail ? '\n\n' + e.detail : ''))}</pre>
    </details>`).join('');
}
async function dbgCopy() {
  const lines = ['Glance Dev Studio debug log (newest first)',
                 'Page: ' + location.href, 'App: ' + (currentApp || '?'), ''];
  dbgLog.forEach(e => {
    lines.push('[' + e.t + '] ' + e.label + (e.n > 1 ? ' (x' + e.n + ')' : ''));
    lines.push('  ' + e.method + ' ' + e.url + '  ->  ' + e.status);
    if (e.message) lines.push('  ' + e.message);
    if (e.detail) lines.push(e.detail.split('\n').map(l => '  | ' + l).join('\n'));
    lines.push('');
  });
  const text = lines.join('\n');
  try { await navigator.clipboard.writeText(text); }
  catch (e) {
    const ta = document.createElement('textarea');
    ta.value = text; document.body.appendChild(ta); ta.select();
    document.execCommand('copy'); ta.remove();
  }
  const b = $('dbgcopy'); b.textContent = 'Copied'; setTimeout(() => { b.textContent = 'Copy log'; }, 1200);
}
/* fetch wrapper: same return shape as `await (await fetch(u)).json()`, but any failure
   (network throw, non-JSON reply, non-2xx status, or {ok:false}) is recorded first. */
async function apiFetch(url, opts, label) {
  opts = opts || {};
  const method = (opts.method || 'GET').toUpperCase();
  label = label || url.split('?')[0];
  let r;
  try { r = await fetch(url, opts); }
  catch (e) {
    dbgAdd({label, method, url, status: 'network',
            message: 'No response at all. Studio may have stopped, or this tab outlived it.',
            detail: String(e)});
    throw e;
  }
  const raw = await r.text();
  let d = null;
  try { d = JSON.parse(raw); } catch (e) {}
  if (d === null) {
    const msg = 'HTTP ' + r.status + ' with a non-JSON reply. Another program may be on this port, or the server hit an unhandled error.';
    dbgAdd({label, method, url, status: r.status, message: msg,
            detail: raw.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim().slice(0, 1500)});
    throw new Error(msg);
  }
  if (!r.ok || d.ok === false) {
    dbgAdd({label, method, url, status: r.status,
            message: d.error || d.message || ('HTTP ' + r.status),
            detail: d.detail || d.where || ''});
  }
  if (!r.ok && d.ok !== false) throw new Error(d.error || ('HTTP ' + r.status));
  return d;
}
// named colors -> hex, so a color setting whose default is "red" doesn't show black
const COLOR_HEX = {white:'#ffffff', black:'#000000', red:'#ff0000', green:'#00ff00',
  blue:'#0000ff', yellow:'#ffff00', cyan:'#00ffff', orange:'#ffa500', magenta:'#ff00ff'};
// Live edits fire on every keystroke; wait for a pause so we don't launch a render
// (a whole sandbox subprocess) per character and race their responses.
function debouncedRender() { clearTimeout(_inT); _inT = setTimeout(() => render(), 180); }
// Have the current editor contents drifted from what's on disk?
function isDirty() {
  files[activeTab] = $('ed').value;
  return Object.keys(files).some(f => (files[f] || '') !== (pristine[f] || ''));
}

/* ---- syntax highlighting: a small regex tokenizer that paints a <pre> behind the
   textarea (whose own text is transparent), so the code shows color like an editor.
   Strings/comments come first so a '#' inside a string is not read as a comment. ---- */
const _STAR_TOKS = [
  ['str',  String.raw`"{3}[\s\S]*?(?:"{3}|$)|'{3}[\s\S]*?(?:'{3}|$)|"(?:\\.|[^"\\\n])*(?:"|$)|'(?:\\.|[^'\\\n])*(?:'|$)`],
  ['com',  String.raw`#[^\n]*`],
  ['kw',   String.raw`\b(?:def|lambda|if|elif|else|for|in|not|and|or|return|break|continue|pass|load|True|False|None)\b`],
  ['num',  String.raw`\b0[xX][0-9a-fA-F]+\b|\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b`],
  ['call', String.raw`\b[A-Za-z_]\w*(?:\s*\.\s*[A-Za-z_]\w*)+(?=\s*\()`],
  ['fn',   String.raw`\b[A-Za-z_]\w*(?=\s*\()`],
];
const _YAML_TOKS = [
  ['str', String.raw`"(?:\\.|[^"\\\n])*(?:"|$)|'(?:''|[^'\n])*(?:'|$)`],
  ['com', String.raw`(?:^|[ \t])#[^\n]*`],
  ['key', String.raw`^[ \t]*(?:-[ \t]+)?[A-Za-z_][\w.-]*(?=:(?:[ \t]|$))`],
  ['kw',  String.raw`\b(?:true|false|yes|no|null)\b`],
  ['num', String.raw`(?<![\w."'#-])-?\d+(?:\.\d+)?(?![\w-])`],
];
function _mkHl(toks) {
  const re = new RegExp(toks.map(([, s]) => '(' + s + ')').join('|'), 'gm');
  return (src, markLine) => {
    let rows = '', buf = '', line = 1, last = 0, m; re.lastIndex = 0;
    const flush = () => {                          // close the current line into its own numbered row
      const code = (line === markLine && buf) ? '<span class="sq">' + buf + '</span>' : buf;
      rows += '<div class="hlrow"><span class="gutn">' + line + '</span><span class="hlc">' + code + '</span></div>';
      buf = '';
    };
    const emit = (text, cls) => {                  // split so no span (or squiggle) crosses a newline
      const parts = text.split('\n');
      for (let i = 0; i < parts.length; i++) {
        if (i) { flush(); line++; }
        if (parts[i]) buf += cls ? '<span class="tk-' + cls + '">' + esc(parts[i]) + '</span>' : esc(parts[i]);
      }
    };
    while ((m = re.exec(src))) {
      if (m.index > last) emit(src.slice(last, m.index));
      let cls = 'fn';
      for (let i = 0; i < toks.length; i++) if (m[i + 1] !== undefined) { cls = toks[i][0]; break; }
      emit(m[0], cls);
      last = re.lastIndex;
      if (m[0].length === 0) re.lastIndex++;
    }
    emit(src.slice(last));
    flush();                                       // the final line (may be empty)
    return rows;
  };
}
const hlStar = _mkHl(_STAR_TOKS), hlYaml = _mkHl(_YAML_TOKS);
function paintHl() {
  const ed = $('ed'), hl = $('edhl'); if (!hl) return;
  const src = ed.value;
  const mk = (activeTab === 'app.star' && lintMark) ? lintMark.line : 0;
  hl.innerHTML = activeTab === 'manifest.yaml' ? hlYaml(src, 0) : hlStar(src, mk);
  hl.scrollTop = ed.scrollTop; hl.scrollLeft = ed.scrollLeft;
}

/* ---- live syntax check: a red squiggle under the first error line in app.star ---- */
let lintErr = null, lintMark = null, _lintT = null, _lintSeq = 0, _lintLast = null;
function scheduleLint() { clearTimeout(_lintT); _lintT = setTimeout(lintNow, 500); }
async function lintNow() {
  if (activeTab !== 'app.star') { lintErr = null; applyLint(); return; }
  const text = $('ed').value;
  if (text === _lintLast) { applyLint(); return; }
  const seq = ++_lintSeq;
  let d;
  try { d = await (await fetch('lint', {method: 'POST', headers: {'Content-Type': 'application/json'},
    body: JSON.stringify({file: 'app.star', text})})).json(); }
  catch (e) { return; }                                    // Studio unreachable: stay silent
  if (seq !== _lintSeq || $('ed').value !== text) return;  // superseded by newer text
  _lintLast = text;
  lintErr = (d.errors && d.errors[0]) || null;
  applyLint();
}
function caretLine() { const ed = $('ed'); return ed.value.slice(0, ed.selectionStart).split('\n').length; }
function applyLint() {
  const show = (lintErr && caretLine() !== lintErr.line) ? lintErr : null;   // don't nag the line you're typing
  if ((show && show.line) !== (lintMark && lintMark.line)) { lintMark = show; paintHl(); }
  const foot = $('edfoot'); if (!foot) return;
  if (lintErr) {
    const fix = _fixLabel(lintErr);
    foot.innerHTML = 'Line ' + lintErr.line + ': ' + esc(lintErr.msg) +
      (fix ? ' <button class="fixbtn" id="fixbtn">' + esc(fix) + '</button>' : '');
    const fb = $('fixbtn'); if (fb) fb.addEventListener('click', applyQuickFix);
  } else {
    foot.textContent = 'These are the real files on your computer, edit them here or in any other program.';
  }
  foot.classList.toggle('haslint', !!lintErr);
}
// Offer a one-click fix for the errors beginners hit most (today: indentation).
function _fixLabel(err) { return /indent/i.test(err.msg || '') ? 'Fix indentation' : null; }
function applyQuickFix() {
  if (!lintErr || !/indent/i.test(lintErr.msg || '')) return;
  const ed = $('ed'), lineNo = lintErr.line, lines = ed.value.split('\n');
  if (lineNo < 1 || lineNo > lines.length) return;
  let prev = '';
  for (let j = lineNo - 2; j >= 0; j--) { if (lines[j].trim()) { prev = lines[j]; break; } }
  const prevIndent = (prev.match(/^[ \t]*/) || [''])[0].replace(/\t/g, '    ');
  const want = /:\s*$/.test(prev) ? prevIndent + '    ' : prevIndent;   // inside a block, else match it
  const cur = lines[lineNo - 1], fixed = want + cur.replace(/^[ \t]+/, '');
  if (fixed === cur) { setStatus('That line looks right, the problem may be the line above.', 'bad'); return; }
  const start = lines.slice(0, lineNo - 1).reduce((a, l) => a + l.length + 1, 0);
  ed.focus(); ed.setSelectionRange(start, start + cur.length);
  document.execCommand('insertText', false, fixed);   // splice via execCommand to keep undo
  scheduleLint();
  setStatus('Fixed the indentation on line ' + lineNo + '.', 'ok');
}

function setStatus(msg, cls) {
  const el = $('status');
  el.textContent = msg; el.title = msg;
  el.className = 'status' + (cls ? ' ' + cls : '');
}

/* ---- the welcome screen ---------------------------------------------- */
/* Studio launched with no app named (the double-click launchers do exactly that)
   used to drop you into whichever app sorted first, which read as "Studio is the
   asteroids app". Open on a welcome screen instead: create something, pick something,
   or go read the docs. */
const LAST_APP = 'gdn.studio.lastApp';
const RECENT_APPS = 'gdn.studio.recentApps';   // most-recent-first, for the "Recently opened" sort
const LAND_SORT = 'gdn.studio.landSort';
const LAND_VIEW = 'gdn.studio.landView';
const lsGet = (k, d) => { try { return localStorage.getItem(k) ?? d; } catch (e) { return d; } };
const lsSet = (k, v) => { try { localStorage.setItem(k, v); } catch (e) {} };

function rememberApp(n) {
  lsSet(LAST_APP, n);
  const list = recentApps().filter(a => a !== n);
  list.unshift(n);
  lsSet(RECENT_APPS, JSON.stringify(list.slice(0, 30)));
}
function lastApp() { return lsGet(LAST_APP, null); }
function recentApps() {
  try { const v = JSON.parse(lsGet(RECENT_APPS, '[]')); return Array.isArray(v) ? v : []; }
  catch (e) { return []; }
}

function sortedApps() {
  const mode = lsGet(LAND_SORT, 'az');
  const apps = appList.slice();
  if (mode === 'za') return apps.sort((a, b) => b.localeCompare(a));
  if (mode === 'recent') {
    const seen = recentApps();
    // Apps you've opened, most recent first; everything else keeps A-Z behind them.
    return apps.sort((a, b) => {
      const ia = seen.indexOf(a), ib = seen.indexOf(b);
      if (ia !== -1 && ib !== -1) return ia - ib;
      if (ia !== -1) return -1;
      if (ib !== -1) return 1;
      return a.localeCompare(b);
    });
  }
  return apps.sort((a, b) => a.localeCompare(b));
}

function setDocTitle(name) {
  // The tab name follows the app you're actually in. It used to be baked in at page
  // load and never updated, so it always named the app Studio started on.
  document.title = name ? name + ', Glance Dev Studio' : 'Glance Dev Studio';
}

const APP_ICON = '<span class="aico"><svg width="14" height="14" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="1.8" y="3.4" width="12.4" height="9.2" rx="1.6"/><path d="M4.6 6.6h2.2v2.2H4.6z" fill="currentColor" stroke="none"/><path d="M9 7h3"/><path d="M9 9.6h2"/></svg></span>';

function paintLanderApps() {
  const last = lastApp();
  const view = lsGet(LAND_VIEW, 'grid');
  const box = $('landapps');
  box.className = 'landapps' + (view === 'list' ? ' list' : '');
  box.innerHTML = appList.length
    ? sortedApps().map(a => `<button class="landapp${a === last ? ' last' : ''}" data-app="${esc(a)}">
         ${APP_ICON}<span class="landapp-name">${esc(a)}</span>
         ${a === last ? '<span class="landapp-tag">last opened</span>' : ''}</button>`).join('')
    : '<div class="landnone">No apps in <code>apps/</code> yet. Create your first one above.</div>';
  $('landcount').textContent = appList.length === 1 ? '1 app' : appList.length + ' apps';
  $('viewgrid').classList.toggle('on', view !== 'list');
  $('viewlist').classList.toggle('on', view === 'list');
  $('landsort').value = lsGet(LAND_SORT, 'az');
}

function showLander() {
  paintLanderApps();
  $('lander').hidden = false;
  $('mainpane').hidden = true;
  landerControls(true);
  setDocTitle(null);
  setStatus('Pick an app, or create one');
}
function hideLander() {
  $('lander').hidden = true;
  $('mainpane').hidden = false;
  landerControls(false);
}
function landerControls(off) {
  // Nothing in the header acts on "the current app" until there is one. The app search
  // stays live, though: with a folder full of apps it beats scanning the grid.
  ['delbtn', 'validate', 'mergebtn'].forEach(id => {
    const el = $(id); if (el) el.disabled = off;
  });
}

async function openApp(name) {
  if (!name || !appList.includes(name)) return;
  currentApp = name;
  $('appsel').value = name;
  rememberApp(name);
  setDocTitle(name);
  hideLander();
  rebuildInputs();
  await loadFiles();
}

/* ---- the app picker -------------------------------------------------- */
/* Returns true when an app is open, false when the welcome screen took over. */
async function loadApps(selectName) {
  try {
    const d = await apiFetch('apps', {}, 'list apps');
    appList = d.apps || [];
    // ?app=<name> in the address bar deep-links straight to that app
    const urlApp = new URLSearchParams(location.search).get('app');
    if (!currentApp) {
      if (urlApp && appList.includes(urlApp)) currentApp = urlApp;
      else if (!d.landing) currentApp = d.current;   // `gdn studio apps/foo` names an app
    }
    if (selectName) currentApp = selectName;
    if (!currentApp) { showLander(); return false; }
    $('appsel').value = currentApp;
    rememberApp(currentApp);
    setDocTitle(currentApp);
    return true;
  } catch (e) { return true; /* single-app fallback: the picker just stays empty */ }
}

/* searchable app picker: a filter box plus a dropdown of every app in apps/ */
function appMenuHTML(filter) {
  const f = (filter || '').toLowerCase();
  const items = appList.filter(a => a.toLowerCase().includes(f));
  if (!items.length) return '<div class="none">No matching app</div>';
  return items.map(a =>
    `<div class="appitem ${a === currentApp ? 'cur' : ''}" role="option" data-app="${esc(a)}">${esc(a)}</div>`).join('');
}
function openAppMenu(filter) { const m = $('appmenu'); m.innerHTML = appMenuHTML(filter); m.hidden = false; }
function closeAppMenu() { $('appmenu').hidden = true; }
function pickApp(name) {
  closeAppMenu();
  if (name && name !== currentApp && appList.includes(name)) {
    if (isDirty() && !confirm('You have unsaved changes that will be lost. Switch app anyway?')) {
      $('appsel').value = currentApp; return;
    }
    currentApp = name; $('appsel').value = name;
    rememberApp(name); setDocTitle(name);
    hideLander();          // picked from the header while the welcome screen was up
    rebuildInputs(); loadFiles();
  } else { $('appsel').value = currentApp; }
}

/* ---- Add a setting: writes the YAML into manifest.yaml for you -------- */
function openInputModal() {
  ['inkey', 'inlabel', 'indefault', 'inchoices'].forEach(id => $(id).value = '');
  $('intype').value = 'free-text';
  $('inchoicewrap').hidden = true;
  $('inerr').textContent = '';
  $('inkey').classList.remove('invalid');
  $('inputmodal').hidden = false;
  $('inkey').focus();
}
function closeInputModal() { $('inputmodal').hidden = true; const b = $('addinput'); if (b) b.focus(); }
function liveKeyCheck() {
  // Live red-invalid feedback for the setting name: '_' and '-' break the render
  // descriptor, so they're rejected here the same way addInput() rejects them.
  const key = $('inkey').value.trim();
  const bad = key !== '' && !/^[a-zA-Z][a-zA-Z0-9]*$/.test(key);
  $('inkey').classList.toggle('invalid', bad);
  $('inerr').textContent = bad ? 'Letters and numbers only, start with a letter — no _ or - (they break app settings).' : '';
}
function yamlVal(v) {
  // Wrap anything YAML would misread, colons, '#', brackets, quotes, leading or
  // trailing spaces, and bool/null look-alikes (yes/no/on/off), in a safe
  // double-quoted scalar. Backslashes and quotes inside are escaped, not deleted.
  v = String(v);
  if (v === '' || v !== v.trim() || /[:#\[\]{}",'&*!|>%@`]/.test(v)
      || /^[-?]\s/.test(v) || /^(true|false|yes|no|on|off|null|~)$/i.test(v))
    return '"' + v.replace(/\\/g, '\\\\').replace(/"/g, '\\"') + '"';
  return v;
}
function addInput() {
  const key = $('inkey').value.trim();
  const label = $('inlabel').value.trim() || key;
  const w = $('intype').value;
  const def = $('indefault').value.trim();
  if (!key) { $('inerr').textContent = 'Give the setting a name first.'; return; }
  if (!/^[a-zA-Z][a-zA-Z0-9]*$/.test(key)) {
    $('inerr').textContent = 'Name must be letters and numbers and start with a letter — no _ or - (they break app settings).'; return; }
  let m = files['manifest.yaml'] || '';
  // key is validated above, so it's safe to build a RegExp from it.
  if (new RegExp('^\\s*-\\s*key:\\s*' + key + '\\s*$', 'm').test(m)) {
    $('inerr').textContent = 'There is already a setting called "' + key + '".'; return; }
  const type = (w === 'dropdown' || w === 'selection') ? 'choice' : (w === 'number' ? 'number' : 'string');
  let block = '  - key: ' + key + '\n    type: ' + type +
              '\n    app_input_type: ' + w + '\n    label: ' + yamlVal(label) + '\n';
  if (w === 'dropdown' || w === 'selection') {
    const list = $('inchoices').value.split(',').map(s => s.trim()).filter(Boolean);
    if (!list.length) { $('inerr').textContent = 'Add at least one choice.'; return; }
    block += '    choices: [' + list.map(yamlVal).join(', ') + ']\n';
  }
  if (def) block += '    default: ' + yamlVal(def) + '\n';

  const inputsLine = /^inputs:[ \t]*(#.*)?$/m;   // tolerate a trailing comment
  if (inputsLine.test(m)) {
    m = m.replace(/^inputs:[ \t]*(#.*)?\r?\n/m, mm => mm + block);   // add under the existing list
  } else {
    m = m.replace(/\s*$/, '') + '\n\ninputs:\n' + block;            // no inputs yet, start the list
  }
  files['manifest.yaml'] = m;
  closeInputModal();
  switchTab('manifest.yaml');   // show the YAML that was written
  $('ed').value = m;
  save();                       // save + re-render so the new control appears
}

/* ---- the editor ------------------------------------------------------ */
async function loadFiles() {
  const seq = ++loadSeq;
  $('save').disabled = true;   // no saving until we know which app's files we hold
  try {
    const d = await apiFetch('files?' + appQS(), {}, 'load files');
    // A newer switch superseded us, or the response is for a different app: drop it,
    // so app A's files can never be written into app B's folder.
    if (seq !== loadSeq || (d.app && d.app !== currentApp)) return;
    files = d.files || {};
    pristine = JSON.parse(JSON.stringify(files));   // the on-disk baseline
    missing = d.missing || [];
    selKey = null; for (const k in assetDims) delete assetDims[k];   // fresh app, fresh images
    lintErr = lintMark = _lintLast = null;                           // and a fresh lint state
    // Only show the app.py tab for apps that actually use it (Python apps).
    $('tab-py').hidden = missing.includes('app.py');
    activeTab = !missing.includes('app.star') ? 'app.star'
              : !missing.includes('app.py') ? 'app.py' : 'app.star';
    $('ed').value = files[activeTab] || '';
    paintTabs();
    paintBanner();
    $('inputs').innerHTML = '';   // fresh app: don't carry the last app's values over
    rebuildInputs();
    await render(true);
    refreshDiskMtime();
  } catch (e) {
    if (seq === loadSeq) setStatus('Couldn’t open this app. Is Studio still running?', 'bad');
  } finally {
    if (seq === loadSeq) $('save').disabled = false;
  }
}

/* ---- auto-reload when the files change on disk (edited in VS Code, git pull, etc.) ---- */
let _diskMtime = 0, _diskNagged = false;
async function refreshDiskMtime() {
  try { const d = await (await fetch('mtime?' + appQS())).json(); _diskMtime = d.mtime || 0; _diskNagged = false; }
  catch (e) {}
}
async function pollDisk() {
  if (document.hidden) return;
  let d; try { d = await (await fetch('mtime?' + appQS())).json(); } catch (e) { return; }
  if (!d.mtime) return;
  if (!_diskMtime) { _diskMtime = d.mtime; return; }
  if (d.mtime > _diskMtime + 0.001) {
    if (!isDirty()) { await loadFiles(); setStatus('Reloaded, the files changed on disk.', 'ok'); }
    else if (!_diskNagged) { _diskNagged = true;
      setStatus('Heads up, these files changed on disk. Reload to see them (loses unsaved edits).', 'bad'); }
  }
}
function paintTabs() {
  document.querySelectorAll('.tab').forEach(t => {
    t.classList.toggle('active', t.dataset.f === activeTab);
    t.classList.toggle('missing', missing.includes(t.dataset.f));
  });
}
function switchTab(name) {
  files[activeTab] = $('ed').value;   // stash edits before switching
  activeTab = name;
  lintErr = lintMark = _lintLast = null;   // don't carry one tab's squiggle onto another
  $('ed').value = files[name] || '';
  paintTabs();
}
/* If a required file is missing, offer to create a working starter for it.
   (Apps built on app.py don't need an app.star, so we don't nag about it.) */
function paintBanner() {
  const need = ['manifest.yaml', 'app.star'].filter(f => missing.includes(f))
    .filter(f => f !== 'app.star' || missing.includes('app.py'));
  const b = $('banner');
  if (!need.length) { b.hidden = true; b.innerHTML = ''; return; }
  const what = f => f === 'manifest.yaml' ? 'the settings file every app needs'
                                          : 'the code that draws the screen';
  b.innerHTML = need.map(f =>
    `<span>This app has no <b>${f}</b>, ${what(f)}.</span>
     <button class="accent" onclick="createStarter('${f}')">Create it for me</button>`
  ).join('');
  b.hidden = false;
}
async function createStarter(fname) {
  try {
    const r = await fetch('starter?' + appQS(), {
      method: 'POST', headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({file: fname})});
    const d = await r.json();
    if (!d.ok) { setStatus(d.error, 'bad'); return; }
    setStatus('Added a starter ' + fname + ', edit away', 'ok');
    await loadFiles();
  } catch (e) { setStatus('Couldn’t reach the Studio server.', 'bad'); }
}

/* ---- saving ---------------------------------------------------------- */
async function save() {
  const btn = $('save'), lbl = btn.innerHTML;
  btn.disabled = true; btn.classList.add('working');
  btn.innerHTML = '<span class="sp"></span> Rendering&hellip;';
  try {
    files[activeTab] = $('ed').value;
    // Write only what actually changed. This never litters the folder with empty
    // extras, and it won't stomp a file you edited in another program but didn't
    // touch here (that file still matches `pristine`, so we skip it).
    const out = {};
    for (const f in files) {
      const cur = files[f] || '', was = pristine[f] || '';
      if (cur === was) continue;                          // untouched, leave it alone
      if (missing.includes(f) && !cur.trim()) continue;   // don't create an empty file
      out[f] = files[f];
    }
    setStatus('Saving…');
    const r = await fetch('files?' + appQS(), {method: 'POST',
      headers: {'Content-Type': 'application/json'}, body: JSON.stringify(out)});
    const d = await r.json();
    setStatus(d.ok ? 'Saved ✓' : ('Couldn’t save: ' + d.error), d.ok ? 'ok' : 'bad');
    if (d.ok) refreshDiskMtime();   // our own save moved the mtime; don't flag it as external
    if (d.ok) {
      missing = missing.filter(f => !(f in out));
      pristine = JSON.parse(JSON.stringify(files));   // this is the new on-disk baseline
    } else {
      showCheckResults({problems: [d.error]});          // full message, the pill truncates it
    }
    paintBanner();
    rebuildInputs();   // the manifest may have changed the inputs
    await render(true);
  } catch (e) {
    setStatus('Couldn’t save. Is Studio still running?', 'bad');
  } finally {
    btn.disabled = false; btn.classList.remove('working'); btn.innerHTML = lbl;
  }
}

/* ---- checking (Validate / Validate & Merge) --------------------------- */
/* ---- Validate result popup (LED pixel check / X) --------------------- */
let vresTimer = 0;
function hideValidateResult() {
  const el = $('vresult');
  if (el.hidden) return;
  clearTimeout(vresTimer); vresTimer = 0;
  el.classList.remove('in');
  el.classList.add('out');
  setTimeout(() => { el.hidden = true; el.classList.remove('out'); }, 180);
}
function showValidateResult(ok, message, nProblems) {
  const el = $('vresult');
  clearTimeout(vresTimer); vresTimer = 0;
  el.classList.remove('out');
  el.classList.toggle('ok', !!ok);
  el.classList.toggle('fail', !ok);
  $('vcheck').hidden = !ok;
  $('vcross').hidden = !!ok;
  $('vhead').textContent = ok ? 'Looks good' : 'Found problems';
  let sub = message || '';
  if (ok) sub = sub.replace(/^looks good[,.!]?\s*/i, '') || 'Every page draws cleanly';
  else if (typeof nProblems === 'number' && nProblems > 0)
    sub = nProblems + ' issue' + (nProblems === 1 ? '' : 's') + ', see the console';
  else sub = sub.replace(/^problem found[,.!]?\s*/i, '') || 'See the console below';
  $('vsub').textContent = sub.charAt(0).toUpperCase() + sub.slice(1);
  el.hidden = false;
  // restart the pop-in and the pixel-by-pixel draw, even if already showing
  el.classList.remove('in'); void el.offsetWidth; el.classList.add('in');
  const icon = ok ? $('vcheck') : $('vcross');
  $('vcheck').classList.remove('play'); $('vcross').classList.remove('play');
  void icon.getBoundingClientRect(); icon.classList.add('play');
  if (ok) vresTimer = setTimeout(hideValidateResult, 2000);   // success dismisses itself
}
function showCheckResults(d) {
  const lines = [];
  (d.problems || []).forEach(p => lines.push('<span class="prob">✗ ' + esc(p) + '</span>'));
  (d.tips || []).forEach(t => lines.push('<span class="tip">• ' + esc(t) + '</span>'));
  if (lines.length) {
    $('console').innerHTML = lines.join('\n');
    $('consolecard').hidden = false;
  }
}
async function runCheck(url, btn) {
  const other = btn.id === 'validate' ? $('mergebtn') : $('validate');
  const lbl = btn.innerHTML;
  btn.disabled = true; other.disabled = true;   // a check can take a few seconds
  btn.innerHTML = '<span class="sp"></span> Checking&hellip;';
  setStatus('Checking…');
  try {
    const d = await apiFetch(url + '?' + appQS(), {}, url);
    setStatus(d.message, d.ok ? 'ok' : 'bad');
    showCheckResults(d);
    showValidateResult(d.ok, d.message, (d.problems || []).length);
  } catch (e) {
    setStatus('Couldn’t run the check. Is Studio still running?', 'bad');
  } finally {
    btn.disabled = false; other.disabled = false; btn.innerHTML = lbl;
  }
}
function validate() { return runCheck('validate', $('validate')); }
/* ---- Publish (Validate & Submit): confirm, then fork + push + PR ----- */
function openSubmitModal() {
  $('pubslug').textContent = currentApp || 'your app';
  $('submitagree').checked = false;
  $('submitagree').disabled = false;
  $('submitgo').disabled = true;
  $('submitgo').textContent = 'Publish';
  $('submitgo').onclick = doSubmit;
  $('submitcancel').hidden = false;
  $('submitcancel').disabled = false;
  $('submiterr').textContent = '';
  $('pubprogress').hidden = true; $('pubprogress').innerHTML = '';
  $('submitmodal').hidden = false;
}
function closeSubmitModal() { $('submitmodal').hidden = true; }
async function doSubmit() {
  $('submitgo').disabled = true; $('submitcancel').disabled = true; $('submitagree').disabled = true;
  $('submiterr').textContent = '';
  $('pubprogress').hidden = false;
  $('pubprogress').innerHTML = '<span class="sp"></span> Publishing&hellip; creating your fork the first time can take a few seconds.';
  setStatus('Publishing…');
  try {
    const d = await apiFetch('submit?' + appQS(), { method: 'POST' }, 'publish');
    if (d.ok) {
      const link = d.pr_url ? ' <a href="' + esc(d.pr_url) + '" target="_blank" rel="noopener">View it on GitHub &#8599;</a>' : '';
      $('pubprogress').innerHTML = '<span class="pubok">Your pull request is open.' + link + '</span>';
      setStatus(d.message, 'ok');
      $('submitgo').textContent = 'Done'; $('submitgo').disabled = false; $('submitgo').onclick = closeSubmitModal;
      $('submitcancel').hidden = true;
    } else {
      $('pubprogress').hidden = true;
      $('submiterr').textContent = d.message || 'Publishing didn’t finish.';
      setStatus(d.message || 'Publishing didn’t finish.', 'bad');
      showCheckResults(d);
      $('submitcancel').disabled = false; $('submitagree').disabled = false;
      $('submitgo').disabled = !$('submitagree').checked;
    }
  } catch (e) {
    $('pubprogress').hidden = true;
    $('submiterr').textContent = 'Couldn’t reach Studio. Is it still running?';
    $('submitcancel').disabled = false; $('submitagree').disabled = false; $('submitgo').disabled = false;
  }
}

/* Download each rendered page as a crisp (nearest-neighbor upscaled) PNG. */
function savePng() {
  const imgs = document.querySelectorAll('#panels .screen img');
  if (!imgs.length) { setStatus('Render your app first, then Save PNG.', 'bad'); return; }
  imgs.forEach((img, i) => {
    const w = img.naturalWidth, h = img.naturalHeight;
    if (!w) return;
    const scale = Math.max(4, Math.floor(1024 / w));
    const cv = document.createElement('canvas'); cv.width = w * scale; cv.height = h * scale;
    const ctx = cv.getContext('2d'); ctx.imageSmoothingEnabled = false;
    ctx.drawImage(img, 0, 0, w * scale, h * scale);
    const nm = ((img.closest('.panel') && img.closest('.panel').querySelector('.name')
                 && img.closest('.panel').querySelector('.name').textContent) || 'panel')
                 .replace(/[^a-z0-9]+/gi, '-').toLowerCase().replace(/^-|-$/g, '') || 'panel';
    const a = document.createElement('a');
    a.href = cv.toDataURL('image/png');
    a.download = (imgs.length > 1 ? nm + '-' + (i + 1) : nm) + '.png';
    document.body.appendChild(a); a.click(); a.remove();
  });
  setStatus('Saved PNG' + (imgs.length > 1 ? 's' : '') + ' to your downloads.', 'ok');
}

/* ---- the inputs form -------------------------------------------------- */
/* Builds one control per input in the manifest, matching its app_input_type. */
function widgetFor(i) {
  const w = (i.app_input_type || '').trim().toLowerCase();
  if (w) return w;
  if (i.type === 'choice' && i.choices) return 'dropdown';
  if (i.type === 'number') return 'number';
  return 'free-text';
}
function inputField(i) {
  const val = i.default == null ? '' : String(i.default);
  const w = widgetFor(i);
  const key = esc(i.key);
  const opts = () => (i.choices || []).map(c =>
    `<option ${String(c) === val ? 'selected' : ''}>${esc(String(c))}</option>`).join('');
  if ((w === 'dropdown' || w === 'selection') && i.choices)
    return `<select name="${key}" ${w === 'selection' ? 'multiple size="3"' : ''}>${opts()}</select>`;
  if (w === 'checkbox') {
    const on = ['1', 'true', 'yes', 'on'].includes(val.toLowerCase());
    return `<input type="checkbox" name="${key}" ${on ? 'checked' : ''}>`;
  }
  if (w === 'color') {
    // A color input only accepts #rrggbb; map a named default (red) to hex and
    // fall back to white so it never silently shows black.
    let cv = String(val).trim().toLowerCase();
    if (COLOR_HEX[cv]) cv = COLOR_HEX[cv];
    if (!/^#[0-9a-f]{6}$/i.test(cv)) cv = '#ffffff';
    return `<input type="color" name="${key}" value="${cv}">`;
  }
  if (w === 'date' || w === 'date-past') {
    const cap = w === 'date-past' ? ` max="${new Date().toISOString().slice(0, 10)}"` : '';
    return `<input type="date" name="${key}" value="${esc(val)}"${cap}>`;
  }
  if (w === 'number') return `<input type="number" name="${key}" value="${esc(val)}">`;
  if (w === 'api-key') return `<input type="password" name="${key}" value="${esc(val)}" autocomplete="off" spellcheck="false">`;
  return `<input type="text" name="${key}" value="${esc(val)}">`;
}
function buildInputs(schema) {
  const box = $('inputs');
  // Keep whatever the user typed into the preview form across a rebuild, so a Save
  // (or adding a setting) doesn't snap every field back to its manifest default.
  const prev = {};
  box.querySelectorAll('[name]').forEach(el => {
    prev[el.name] = el.type === 'checkbox' ? el.checked : el.value;
  });
  inputSchema = schema || [];
  box.innerHTML = inputSchema.map(i => {
    // A setting the code never reads still shows up here (it IS declared), but it does
    // nothing and Validate fails on it. Say so where the user is looking, and offer the
    // one line of code that fixes it, instead of leaving it to a failed check later.
    const dead = i.used === false;
    return `<div class="f${dead ? ' unused' : ''}">
      <label>${esc(i.label || i.key)}${dead ? '<span class="deadtag">not used in code</span>' : ''}</label>
      ${inputField(i)}
      ${i.help ? `<span class="help">${esc(i.help)}</span>` : ''}
      ${dead ? `<div class="deadfix">
        <span>Your code never reads this setting, so it changes nothing and Validate will fail.</span>
        <button class="ghost small" data-use="${esc(i.key)}"
                title="Add a ctx.inputs.get(&quot;${esc(i.key)}&quot;) line to app.star">Use it in my code</button>
      </div>` : ''}
    </div>`;
  }).join('')
    || '<div class="help">No settings yet. Use the "+ Add setting" button to make one.</div>';
  box.dataset.built = 'yes';
  $('inputscard').hidden = false;
  box.querySelectorAll('[name]').forEach(el => {
    if (el.name in prev && !el.multiple) {
      if (el.type === 'checkbox') el.checked = prev[el.name]; else el.value = prev[el.name];
    }
    el.addEventListener('input', debouncedRender);
  });
  box.querySelectorAll('[data-use]').forEach(b =>
    b.addEventListener('click', () => useSetting(b.dataset.use)));
}

/* ---- re-attach a setting the code stopped reading --------------------- */
function starLiteral(i) {
  // The setting's manifest default, written the way Starlark wants it.
  const d = i.default;
  const num = i.type === 'number' || widgetFor(i) === 'number';
  if (d == null || String(d) === '') return num ? '0' : '""';
  if (num && !isNaN(Number(d))) return String(Number(d));
  return '"' + String(d).replace(/\\/g, '\\\\').replace(/"/g, '\\"') + '"';
}
async function useSetting(key) {
  const i = inputSchema.find(s => s.key === key);
  if (!i) return;
  files[activeTab] = $('ed').value;      // stash on-screen edits before rewriting anything
  const src0 = files['app.star'] || '';
  // Drop the line at the top of the first page function, which is where a setting is
  // read in practice. Matching `def <name>(c, ctx):` keeps us off helper functions.
  const m = /^def[ \t]+\w+[ \t]*\([ \t]*c[ \t]*,[ \t]*ctx[ \t]*\)[ \t]*:[ \t]*\r?\n/m.exec(src0);
  if (!m) {
    setStatus('Add a page function first, like: def main(c, ctx):', 'bad');
    return;
  }
  const name = /^[A-Za-z_]\w*$/.test(key) ? key : (key.replace(/\W/g, '') || 'setting');
  const at = m.index + m[0].length;
  const line = '    ' + name + ' = ctx.inputs.get("' + key + '", ' + starLiteral(i) + ')\n';
  const src = src0.slice(0, at) + line + src0.slice(at);

  if (activeTab !== 'app.star') switchTab('app.star');   // show the change being made
  files['app.star'] = src;
  $('ed').value = src;
  await save();   // save() owns the status while it runs, so say our piece after it
  setStatus('Added ' + name + ' to app.star. Now draw it somewhere.', 'ok');
}
function inputsQS() {
  const qs = new URLSearchParams();
  document.querySelectorAll('#inputs [name]').forEach(el => {
    // Always send true or false. If we sent nothing when unchecked, the server
    // would fall back to the default and a default-on box could never be turned off.
    if (el.type === 'checkbox') { qs.set(el.name, el.checked ? 'true' : 'false'); return; }
    if (el.multiple) {
      const picked = [...el.selectedOptions].map(o => o.value).join(',');
      if (picked) qs.set(el.name, picked);
      return;
    }
    qs.set(el.name, el.value);
  });
  return qs.toString();
}
function rebuildInputs() { $('inputs').dataset.built = 'no'; }

/* ---- the live preview -------------------------------------------------- */
async function render(showBusy) {
  const seq = ++renderSeq;
  const busy = showBusy ? $('busy') : null;
  if (busy) busy.hidden = false;
  try {
  const parts = [inputsQS(), appQS()];
  const nowv = $('nowfld').value;
  if (nowv) parts.push('now=' + encodeURIComponent(nowv));
  let d;
  try {
    d = await apiFetch('frames.json?' + parts.filter(Boolean).join('&'), {}, 'render preview');
  } catch (e) {
    if (seq === renderSeq)
      $('panels').innerHTML = '<div class="err">Couldn’t reach the Studio server. Is it still running?</div>';
    return;
  }
  if (seq !== renderSeq) return;   // a newer render already superseded this one

  if ($('inputs').dataset.built !== 'yes') buildInputs(d.inputs);

  // print() output from the app goes to the console card
  const logs = d.logs || [];
  $('console').textContent = logs.join('\n');
  if (!logs.length) $('console').textContent = 'Nothing printed yet. Add a print(...) to your code and it shows up here.';
  $('consolecard').hidden = false;

  const panels = $('panels');
  if (!d.ok) { placeStructSig = ''; panels.innerHTML = `<div class="err">${esc(d.error)}</div>`; return; }
  const grid = $('grid').checked;
  const hasImg = parseImages(starText()).length > 0;      // only offer "Edit images" if a PNG is drawn
  const avail = Math.max(220, panels.clientWidth - 36);   // room inside the pane
  // Zoom each page as big as fits (2-16x) so the whole panel is always visible.
  const scales = d.pages.map(p => Math.max(2, Math.min(16, Math.floor(avail / p.w))));
  const sig = (grid ? 'g|' : '') + d.pages.map((p, i) => p.name + ':' + p.w + 'x' + p.h + '@' + scales[i]).join('|');
  const imgs = panels.querySelectorAll('.screen img');
  if (sig === placeStructSig && imgs.length === d.pages.length) {
    d.pages.forEach((p, i) => { imgs[i].src = p.dataUri; });   // same layout: swap pixels, keep the image boxes
  } else {
    placeStructSig = sig;
    panels.innerHTML = d.pages.map((p, i) => {
      const scale = scales[i], cls = grid ? 'screen grid' : 'screen';
      // The raw page-function name ("sign") means nothing to a user; only label a panel when
      // it has a real title, or when there are several pages to tell apart.
      const label = (p.title && p.title !== p.name) ? p.title : (d.pages.length > 1 ? p.name : '');
      // Only offer to remove a page when there's more than one (an app needs at least one).
      const rmx = d.pages.length > 1
        ? `<button class="pagex" data-page="${esc(p.name)}" title="Remove this page">×</button>` : '';
      return `<div class="panel"><div class="h">${label ? `<span class="name">${esc(label)}</span>` : ''}
        <span class="dims">${p.w}×${p.h} pixels</span>${rmx}</div>
        <div class="screen-wrap"><div class="${cls}" style="--cell:${scale}px" data-page="${esc(p.name)}">
          <img src="${p.dataUri}" width="${p.w * scale}" height="${p.h * scale}" draggable="false"></div></div></div>`;
    }).join('');
    wireHover();
  }
  updateEditButtons(hasImg);
  attachPlacer(d.pages);   // reconcile the draggable image boxes with the fresh render
  seqFrames(d.pages);      // feed the sequence preview the same fresh frames
  } finally { if (busy) busy.hidden = true; }
}
/* Point at the preview and the readout shows which pixel is under the mouse. */
function wireHover() {
  const co = $('coords');
  document.querySelectorAll('.screen img').forEach(img => {
    img.onmousemove = e => {
      const r = img.getBoundingClientRect();
      co.textContent = 'x ' + Math.floor((e.clientX - r.left) / r.width * img.naturalWidth) +
                       ', y ' + Math.floor((e.clientY - r.top) / r.height * img.naturalHeight);
      co.classList.add('live');
    };
    img.onmouseleave = () => { co.textContent = 'x, y'; co.classList.remove('live'); };
  });
}

/* ==== Place an image: drag a PNG on the panel, the c.image(...) code follows ====
   Fable-audited rewrite: write-back is one deterministic text splice (no execCommand,
   so it can't strand the caret or no-op on delete), boxes are reconciled rather than
   destroyed mid-drag, the save is immediate on release, and the image ghost shows only
   while actually dragging (outline the rest of the time). */
let placed = [];          // c.image(...) calls parsed out of the current app.star
let placedByKey = {};     // key -> call, so a drag always uses the freshest spans
let selKey = null;        // which image is selected (a "file#n" key)
let lastPages = [];       // page list from the last render
let placeActive = false;  // is the Place-image tool open?
let placeStructSig = '';  // signature of the preview layout, for in-place pixel swaps
const assetDims = {};     // "app/file" -> {w, h} natural pixel size, cached
let _placeDrag = null;    // in-flight drag state
let _placeSaveT = null;   // debounce timer for arrow-key nudges
let _rebuildPending = false;
let _saveBusy = false, _saveDirty = false;   // serialize saves: no out-of-order writes
let _placeUndo = [];      // app.star snapshots for Ctrl+Z on a box
const cssEsc = s => (window.CSS && CSS.escape) ? CSS.escape(s) : String(s).replace(/[^\w-]/g, '\\$&');

function starText() { return activeTab === 'app.star' ? $('ed').value : (files['app.star'] || ''); }
function setPlaced(list) { placed = list; placedByKey = {}; list.forEach(c => { placedByKey[c.key] = c; }); }

// Find every single-line c.image("file", x, y[, w=..][, h=..]) call and the exact
// character spans of its number arguments, so a drag can rewrite just those numbers.
function parseImages(text) {
  const list = [];
  const defRe = /^[ \t]*def[ \t]+([A-Za-z_]\w*)[ \t]*\(/gm;
  const defs = []; let dm;
  while ((dm = defRe.exec(text))) defs.push({name: dm[1], at: dm.index});
  const pageOf = at => { let n = null; for (const d of defs) { if (d.at < at) n = d.name; else break; } return n; };
  const callRe = /([A-Za-z_]\w*)\.image\(\s*(["'])([^"'\n]*?)\2\s*,([^()\n]*)\)/g;
  const counts = {}; let m;
  while ((m = callRe.exec(text))) {
    const lineStart = text.lastIndexOf('\n', m.index) + 1;
    if (text.slice(lineStart, m.index).indexOf('#') !== -1) continue;   // commented out
    const file = m[3], argsRaw = m[4];
    const argsStart = m.index + m[0].length - argsRaw.length - 1;
    const nums = {x: null, y: null, w: null, h: null};
    const spans = {x: null, y: null, w: null, h: null};
    let positional = 0, editable = true, pm;
    const partRe = /[^,]+/g;
    while ((pm = partRe.exec(argsRaw))) {
      const piece = pm[0];
      const kw = piece.match(/^\s*([wh])\s*=\s*(-?\d+)\s*$/);
      const pos = piece.match(/^\s*(-?\d+)\s*$/);
      if (kw) {
        const s = argsStart + pm.index + piece.indexOf(kw[2]);
        nums[kw[1]] = parseInt(kw[2], 10); spans[kw[1]] = [s, s + kw[2].length];
      } else if (pos) {
        const key = ['x', 'y', 'w', 'h'][positional];
        if (key) { const s = argsStart + pm.index + piece.indexOf(pos[1]);
          nums[key] = parseInt(pos[1], 10); spans[key] = [s, s + pos[1].length]; }
        positional++;
      } else { if (positional < 2) editable = false; positional++; }
    }
    if (nums.x === null || nums.y === null) editable = false;
    const ord = (counts[file] = (counts[file] || 0) + 1);
    list.push({key: file + '#' + ord, file, kind: 'image', recv: m[1], x: nums.x, y: nums.y,
      w: nums.w, h: nums.h, spans, callStart: m.index, callEnd: m.index + m[0].length,
      closeParen: m.index + m[0].length - 1, page: pageOf(m.index), editable});
  }
  // Also make c.bitmap(matrix, x, y, color) and c.sprite("...", x, y, ...) draggable. Their
  // first argument holds commas/brackets, so scan arguments by nesting depth, not a flat regex.
  const paRe = /([A-Za-z_]\w*)\.(bitmap|sprite)\(/g;
  const paCounts = {}; let pm2;
  while ((pm2 = paRe.exec(text))) {
    const recv = pm2[1], fn = pm2[2], openParen = pm2.index + pm2[0].length - 1;
    const ls = text.lastIndexOf('\n', pm2.index) + 1;
    if (text.slice(ls, pm2.index).indexOf('#') !== -1) continue;   // commented out
    let depth = 0, str = null, escd = false; const commas = []; let close = -1;
    for (let i = openParen; i < text.length; i++) {
      const ch = text[i];
      if (str) { if (escd) escd = false; else if (ch === '\\') escd = true; else if (ch === str) str = null; continue; }
      if (ch === '"' || ch === "'") str = ch;
      else if (ch === '(' || ch === '[' || ch === '{') depth++;
      else if (ch === ')' || ch === ']' || ch === '}') { if (--depth === 0) { close = i; break; } }
      else if (ch === ',' && depth === 1) commas.push(i);
    }
    if (close === -1 || commas.length < 2) continue;               // need first-arg, x, y
    const arg0 = text.slice(openParen + 1, commas[0]);
    const xRaw = text.slice(commas[0] + 1, commas[1]);
    const yRaw = text.slice(commas[1] + 1, commas.length > 2 ? commas[2] : close);
    const xm2 = xRaw.match(/-?\d+/), ym2 = yRaw.match(/-?\d+/);
    if (!xm2 || !ym2) continue;
    const xs = commas[0] + 1 + xRaw.indexOf(xm2[0]), ys = commas[1] + 1 + yRaw.indexOf(ym2[0]);
    let w = 8, h = 8;
    if (fn === 'bitmap') {
      h = Math.max(1, (arg0.match(/\[/g) || []).length - 1);       // outer bracket + one per row
      const fr = arg0.match(/\[([^\[\]]*)\]/);
      w = fr ? fr[1].split(',').length : 8;
    } else {
      const sm = arg0.match(/(['"])([\s\S]*?)\1/), body = sm ? sm[2] : '';
      const lines = body.split(/\\n|\n/);
      h = lines.length; w = Math.max(1, ...lines.map(l => l.length));
      const scM = text.slice(commas[1], close).match(/scale\s*=\s*(\d+)/);
      const sc = scM ? parseInt(scM[1], 10) : 1; w *= sc; h *= sc;
    }
    const ord2 = (paCounts[fn] = (paCounts[fn] || 0) + 1);
    list.push({key: fn + '#' + ord2, file: fn + ' art', kind: fn, recv,
      x: parseInt(xm2[0], 10), y: parseInt(ym2[0], 10), w, h,
      spans: {x: [xs, xs + xm2[0].length], y: [ys, ys + ym2[0].length], w: null, h: null},
      callStart: pm2.index, callEnd: close + 1, closeParen: close,
      page: pageOf(pm2.index), editable: true, noResize: true});
  }
  return list;
}

function spliceText(text, edits) {
  edits = edits.slice().sort((a, b) => b.start - a.start);   // right-to-left keeps spans valid
  for (const e of edits) text = text.slice(0, e.start) + e.str + text.slice(e.end);
  return text;
}

// Deterministic write-back: splice the text, assign it straight to the editor value.
// This fires no input event, never moves focus, and empty-string edits (delete) just
// work, unlike the old multi-span execCommand that stranded the caret and corrupted.
function commitImageEdits(edits, immediate) {
  if (!edits.length) return;
  const before = starText();
  const t = spliceText(before, edits);
  if (t === before) return;                 // no-op (e.g. a plain click): don't dirty or save
  _placeUndo.push(before); if (_placeUndo.length > 25) _placeUndo.shift();
  files['app.star'] = t;
  if (activeTab === 'app.star') {
    const ed = $('ed'), sc = ed.scrollTop, had = document.activeElement === ed, ss = ed.selectionStart;
    ed.value = t; ed.scrollTop = sc;
    if (had) ed.setSelectionRange(ss, ss);
  }
  setPlaced(parseImages(t));
  refreshBoxes();
  schedulePlacementSave(immediate);
}
function placeUndo() {
  if (!_placeUndo.length) return;
  const before = _placeUndo.pop();
  files['app.star'] = before;
  if (activeTab === 'app.star') { const ed = $('ed'), sc = ed.scrollTop; ed.value = before; ed.scrollTop = sc; }
  setPlaced(parseImages(before)); refreshBoxes(); schedulePlacementSave(true);
  setStatus('Undid the last image change.', 'ok');
}
function schedulePlacementSave(immediate) {
  clearTimeout(_placeSaveT);
  if (immediate) savePlacement(); else _placeSaveT = setTimeout(savePlacement, 300);
}
async function savePlacement() {
  if (_saveBusy) { _saveDirty = true; return; }    // serialize -> no out-of-order disk writes
  _saveBusy = true;
  try {
    const body = files['app.star'];
    const r = await fetch('files?' + appQS(), {method: 'POST',
      headers: {'Content-Type': 'application/json'}, body: JSON.stringify({'app.star': body})});
    const d = await r.json();
    if (!d.ok) setStatus('Couldn’t save the move: ' + d.error, 'bad');
    else { pristine['app.star'] = body; await render(false); }   // quiet render, no busy overlay
  } catch (e) { setStatus('Couldn’t save the move. Is Studio running?', 'bad'); }
  finally { _saveBusy = false; if (_saveDirty) { _saveDirty = false; savePlacement(); } }
}

/* ---- the draggable overlay boxes ---- */
function screenFor(page) {
  const s = [...document.querySelectorAll('#panels .screen')];
  return s.find(x => x.dataset.page === page) || s[0] || null;
}
function scaleOf(scr) { return parseInt((scr.style.getPropertyValue('--cell') || '1').replace('px', ''), 10) || 1; }
function panelDims(scr) { const i = scr.querySelector('img'); return {w: i ? i.naturalWidth : 64, h: i ? i.naturalHeight : 32}; }
function effSize(call) {
  const d = assetDims[currentApp + '/' + call.file];
  return {w: call.w != null ? call.w : (d ? d.w : 16), h: call.h != null ? call.h : (d ? d.h : 16)};
}
function positionBox(box, call, scr) {
  const s = scaleOf(scr), z = effSize(call);
  box.style.left = (call.x * s) + 'px'; box.style.top = (call.y * s) + 'px';
  box.style.width = (z.w * s) + 'px'; box.style.height = (z.h * s) + 'px';
}
function createBox(call, scr) {
  const box = document.createElement('div');
  box.className = 'imgbox' + (call.editable ? '' : ' locked') + (call.kind !== 'image' ? ' art' : '');
  box.tabIndex = 0; box.dataset.key = call.key; box._call = call;
  if (call.kind === 'image')                                    // pixel art has no asset image
    box.style.setProperty('--img', `url(asset?${appQS()}&file=${encodeURIComponent(call.file)})`);
  if (!call.noResize) { const rz = document.createElement('div'); rz.className = 'rz'; box.appendChild(rz); }
  const x = document.createElement('div'); x.className = 'imgx'; x.textContent = '×'; x.title = 'Remove'; box.appendChild(x);
  positionBox(box, call, scr); scr.appendChild(box); wireBox(box);
  if (call.kind === 'image') {
    const dk = currentApp + '/' + call.file;
    if ((call.w == null || call.h == null) && !assetDims[dk]) {
      const probe = new Image();
      probe.onload = () => { assetDims[dk] = {w: probe.naturalWidth, h: probe.naturalHeight};
        const c2 = placedByKey[box.dataset.key]; if (box.isConnected && c2) positionBox(box, c2, box.closest('.screen')); };
      probe.src = 'asset?' + appQS() + '&file=' + encodeURIComponent(call.file);
    }
  }
  return box;
}
function clearBoxes() { document.querySelectorAll('.imgbox').forEach(b => b.remove()); }
// Reconcile boxes with the parsed calls WITHOUT destroying nodes, so focus and an
// in-flight drag survive. A full clear+recreate only happens when a structural render
// rebuilt the screens under us.
function refreshBoxes() {
  if (!placeActive) { clearBoxes(); return; }
  if (_placeDrag) { _rebuildPending = true; return; }   // never disturb an active drag
  const have = {};
  document.querySelectorAll('.imgbox').forEach(b => { have[b.dataset.key] = b; });
  Object.keys(have).forEach(k => { if (!placedByKey[k]) have[k].remove(); });
  placed.forEach(call => {
    const scr = screenFor(call.page);
    const box = have[call.key];
    if (!scr) { if (box) box.remove(); return; }
    if (!box) createBox(call, scr);
    else { if (box.closest('.screen') !== scr) scr.appendChild(box);
           box._call = call; box.classList.toggle('locked', !call.editable); positionBox(box, call, scr); }
  });
  applySelection();
}
function applySelection() {
  document.querySelectorAll('.imgbox.sel').forEach(b => b.classList.remove('sel'));
  if (!selKey) return;
  const b = document.querySelector('.imgbox[data-key="' + cssEsc(selKey) + '"]');
  if (!b) return;
  b.classList.add('sel');
  const ae = document.activeElement;
  if (ae && ae.classList && ae.classList.contains('imgbox')) b.focus({preventScroll: true});
}
function attachPlacer(pages) {
  if (pages) lastPages = pages;
  setPlaced(parseImages(starText()));
  refreshBoxes();
}
function showPlaceCoord(d) {
  const co = $('coords'); co.classList.add('live');
  const call = placedByKey[d.key] || {file: ''};
  co.textContent = call.file + '  x ' + d.nx + ', y ' + d.ny + (d.mode === 'resize' ? '  ' + d.nw + '×' + d.nh : '');
}
function wireBox(box) {
  box.addEventListener('pointerdown', e => {
    const call = placedByKey[box.dataset.key]; if (!call) return;
    selKey = call.key; applySelection();
    if (e.target.classList.contains('imgx')) { deleteImage(call); return; }
    if (!call.editable) { revealImage(call); return; }
    e.preventDefault();
    try { box.setPointerCapture(e.pointerId); } catch (_) {}
    box.focus({preventScroll: true});
    const scr = box.closest('.screen'), dims = panelDims(scr), z = effSize(call);
    _placeDrag = {key: call.key, box, scale: scaleOf(scr),
      mode: e.target.classList.contains('rz') ? 'resize' : 'move',
      cx: e.clientX, cy: e.clientY, x0: call.x, y0: call.y, w0: z.w, h0: z.h,
      pw: dims.w, ph: dims.h, nx: call.x, ny: call.y, nw: z.w, nh: z.h, moved: false};
    box.classList.add('drag');
  });
  box.addEventListener('pointermove', e => {
    const d = _placeDrag; if (!d || d.box !== box) return;
    const dx = Math.round((e.clientX - d.cx) / d.scale), dy = Math.round((e.clientY - d.cy) / d.scale);
    if (!d.moved && dx === 0 && dy === 0) return;
    if (d.mode === 'move') {
      d.nx = Math.max(0, Math.min(Math.max(0, d.pw - d.w0), d.x0 + dx));   // keep the whole image on the panel
      d.ny = Math.max(0, Math.min(Math.max(0, d.ph - d.h0), d.y0 + dy));
      box.style.left = (d.nx * d.scale) + 'px'; box.style.top = (d.ny * d.scale) + 'px';
    } else {
      d.nw = Math.max(1, Math.min(d.pw, d.w0 + dx)); d.nh = Math.max(1, Math.min(d.ph, d.h0 + dy));
      box.style.width = (d.nw * d.scale) + 'px'; box.style.height = (d.nh * d.scale) + 'px';
    }
    d.moved = true; showPlaceCoord(d);
  });
  const finish = cancelled => {
    const d = _placeDrag; if (!d || d.box !== box) return;
    _placeDrag = null; box.classList.remove('drag');
    if (cancelled || !d.moved) {
      const call = placedByKey[box.dataset.key], scr = box.closest('.screen');
      if (call && scr) positionBox(box, call, scr);       // revert the visual, no write
    } else commitDrag(d);
    if (_rebuildPending) { _rebuildPending = false; refreshBoxes(); }
  };
  box.addEventListener('pointerup', () => finish(false));
  box.addEventListener('pointercancel', () => finish(true));
  box.addEventListener('lostpointercapture', () => finish(true));
  box.addEventListener('keydown', e => {
    if ((e.ctrlKey || e.metaKey) && (e.key === 'z' || e.key === 'Z')) { e.preventDefault(); placeUndo(); return; }
    const call = placedByKey[box.dataset.key]; if (!call || !call.editable) return;
    const step = e.shiftKey ? 8 : 1;
    const mv = {ArrowLeft: [-step, 0], ArrowRight: [step, 0], ArrowUp: [0, -step], ArrowDown: [0, step]}[e.key];
    if (mv) {
      e.preventDefault();
      const scr = box.closest('.screen'), dims = panelDims(scr), z = effSize(call);
      const nx = Math.max(0, Math.min(Math.max(0, dims.w - z.w), call.x + mv[0]));   // stay fully on the panel
      const ny = Math.max(0, Math.min(Math.max(0, dims.h - z.h), call.y + mv[1]));
      commitImageEdits([{start: call.spans.x[0], end: call.spans.x[1], str: String(nx)},
                        {start: call.spans.y[0], end: call.spans.y[1], str: String(ny)}], false);
    } else if (e.key === 'Delete' || e.key === 'Backspace') { e.preventDefault(); deleteImage(call); }
    else if (e.key === 'Escape') box.blur();
  });
}
function commitDrag(d) {
  const call = placedByKey[d.key]; if (!call || !call.editable) return;
  const edits = [];
  if (d.mode === 'move') {
    edits.push({start: call.spans.x[0], end: call.spans.x[1], str: String(d.nx)});
    edits.push({start: call.spans.y[0], end: call.spans.y[1], str: String(d.ny)});
  } else {
    const ins = [];   // handle w and h independently, insert only the missing kwargs
    if (call.spans.w) edits.push({start: call.spans.w[0], end: call.spans.w[1], str: String(d.nw)});
    else ins.push('w = ' + d.nw);
    if (call.spans.h) edits.push({start: call.spans.h[0], end: call.spans.h[1], str: String(d.nh)});
    else ins.push('h = ' + d.nh);
    if (ins.length) edits.push({start: call.closeParen, end: call.closeParen, str: ', ' + ins.join(', ')});
  }
  commitImageEdits(edits, true);   // immediate save on release
}
function revealImage(call) {
  switchTab('app.star'); const ed = $('ed'); ed.focus();
  ed.setSelectionRange(call.callStart, call.callEnd);
  const line = ed.value.slice(0, call.callStart).split('\n').length;
  ed.scrollTop = Math.max(0, (line - 3) * 20);
  setStatus(call.file + ' is positioned by code, edit it in app.star.', 'ok');
}
function defBodyWouldEmpty(text, s, e) {
  const nt = text.slice(0, s) + text.slice(e);
  const ms = [...nt.slice(0, s).matchAll(/^([ \t]*)def[ \t]+\w+[ \t]*\([^\n]*:[ \t]*$/gm)];
  if (!ms.length) return false;
  const def = ms[ms.length - 1], defIndent = def[1].length, bodyStart = def.index + def[0].length;
  for (const ln of nt.slice(bodyStart).split('\n')) {
    const tr = ln.trim();
    if (!tr || tr[0] === '#') continue;                          // blank or comment
    if ((ln.match(/^[ \t]*/)[0]).length <= defIndent) break;     // dedent = end of body
    return false;                                                // a real statement remains
  }
  return true;
}
function deleteImage(call) {
  const text = starText();
  const s = text.lastIndexOf('\n', call.callStart - 1) + 1;
  let e = text.indexOf('\n', call.callEnd); e = e === -1 ? text.length : e + 1;
  const indent = (text.slice(s).match(/^[ \t]*/) || [''])[0] || '    ';
  const str = defBodyWouldEmpty(text, s, e) ? indent + 'pass\n' : '';   // don't leave an empty def
  selKey = null;
  commitImageEdits([{start: s, end: e, str}], true);
  setStatus('Removed ' + call.file + '. Press Ctrl+Z on an image to undo.', 'ok');
}

/* ---- open/close the tool and insert a new image ---- */
// Both toggles (the header "Place image" and the per-panel "Edit images") reflect
// whether the tool is on.
function syncPlaceButtons() {
  $('placebtn').classList.toggle('accent', placeActive);
  document.querySelectorAll('.editimg').forEach(b => b.classList.toggle('active', placeActive));
}
// Put an "Edit images" button right next to the panel size, but only when the app
// actually draws a PNG, so people can jump straight into editing an existing image.
function updateEditButtons(hasImg) {
  document.querySelectorAll('#panels .panel .h').forEach(h => {
    let btn = h.querySelector('.editimg');
    if (hasImg && !btn) {
      btn = document.createElement('button');
      btn.className = 'editimg'; btn.type = 'button'; btn.textContent = 'Edit art';
      btn.title = 'Drag the images and pixel art on this panel to move them';
      h.appendChild(btn);
    } else if (!hasImg && btn) { btn.remove(); }
    if (btn) btn.classList.toggle('active', placeActive);
  });
}
function openPlace() { placeActive = true; document.body.classList.add('placing'); $('placecard').hidden = false; syncPlaceButtons(); setPlaced(parseImages(starText())); refreshBoxes(); }
function closePlace() { placeActive = false; document.body.classList.remove('placing'); _placeDrag = null; $('placecard').hidden = true; $('placepick').hidden = true; selKey = null; syncPlaceButtons(); clearBoxes(); }
async function openInsertPicker() {
  let d;
  try { d = await (await fetch('pngs?' + appQS())).json(); } catch (e) { setStatus('Couldn’t list images.', 'bad'); return; }
  const pngs = d.pngs || [], wrap = $('placepick');
  wrap.innerHTML = pngs.length
    ? pngs.map(f => `<button class="ghost small pngpick" data-file="${esc(f)}">${esc(f)}</button>`).join('')
    : '<div class="help">No PNGs in this app yet. Add a .png to its assets folder, then reopen this.</div>';
  wrap.hidden = false;
}
function insertImage(file) {
  const text = starText();
  const page = (lastPages[0] && lastPages[0].name) || null;
  let insertAt = text.length, indent = '    ', recv = 'c';
  if (page) {
    const dm = new RegExp('^([ \\t]*)def[ \\t]+' + page + '[ \\t]*\\(([^)\\n]*)\\)[ \\t]*:', 'm').exec(text);
    if (dm) {
      recv = (dm[2].split(',')[0] || 'c').trim() || 'c';
      const bodyStart = dm.index + dm[0].length, after = text.slice(bodyStart);
      const nextDef = after.search(/\n[ \t]*def[ \t]/);
      insertAt = nextDef === -1 ? text.length : bodyStart + nextDef;
      const bl = after.match(/\n([ \t]+)\S/); if (bl) indent = bl[1];
    }
  }
  const pd = lastPages[0] ? {w: lastPages[0].w, h: lastPages[0].h} : {w: 64, h: 32};
  const dim = assetDims[currentApp + '/' + file], iw = dim ? dim.w : 16, ih = dim ? dim.h : 16;
  const x = Math.max(0, Math.floor((pd.w - iw) / 2)), y = Math.max(0, Math.floor((pd.h - ih) / 2));
  const pre = text.slice(0, insertAt), lead = (pre.length && !pre.endsWith('\n')) ? '\n' : '';
  const lineText = lead + indent + recv + '.image("' + file + '", ' + x + ', ' + y + ')\n';
  $('placepick').hidden = true;
  commitImageEdits([{start: insertAt, end: insertAt, str: lineText}], true);
  const mine = placed.filter(c => c.file === file); selKey = mine.length ? mine[mine.length - 1].key : null;
  applySelection();
  setStatus('Added ' + file + '. Drag it into place.', 'ok');
}

/* ---- drag-and-drop a PNG onto Studio to import it ---------------------- */
function declareAsset(name) {
  let m = files['manifest.yaml'] || '';
  const e = name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  if (new RegExp('^\\s*-\\s*' + e + '\\s*$', 'm').test(m)) return;                 // already a block item
  if (new RegExp('^assets:[ \\t]*\\[[^\\]]*' + e, 'm').test(m)) return;            // already in a flow list
  if (/^assets:[ \t]*\[/m.test(m))
    m = m.replace(/^(assets:[ \t]*\[)([^\]]*)(\])/m, (_, a, mid, z) => a + (mid.trim() ? mid + ', ' : '') + name + z);
  else if (/^assets:[ \t]*(#.*)?$/m.test(m))
    m = m.replace(/^assets:[ \t]*(#.*)?\r?\n/m, mm => mm + '  - ' + name + '\n');
  else
    m = m.replace(/\s*$/, '') + '\nassets:\n  - ' + name + '\n';
  files['manifest.yaml'] = m;
  if (activeTab === 'manifest.yaml') $('ed').value = m;                            // shim repaints the highlight
}
async function uploadDroppedImage(file) {
  if (missing.includes('app.star') && !missing.includes('app.py')) {
    setStatus('Drop-in images need an app.star app.', 'bad'); return; }
  setStatus('Adding ' + file.name + '…');
  const fd = new FormData(); fd.append('file', file);
  let d;
  try { d = await apiFetch('upload-image?' + appQS(), {method: 'POST', body: fd}, 'upload image'); }
  catch (e) { setStatus('Couldn’t upload. Is Studio still running?', 'bad'); return; }
  if (!d.ok) { setStatus(d.error, 'bad'); return; }
  assetDims[currentApp + '/' + d.name] = {w: d.w, h: d.h};     // so insertImage centers for the true size
  declareAsset(d.name);
  if (activeTab !== 'app.star') switchTab('app.star');
  if (!placeActive) openPlace();
  insertImage(d.name);                                          // centered c.image(...), selected to drag
  if ((files['manifest.yaml'] || '') !== (pristine['manifest.yaml'] || '')) {
    try {
      await fetch('files?' + appQS(), {method: 'POST', headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({'manifest.yaml': files['manifest.yaml']})});
      pristine['manifest.yaml'] = files['manifest.yaml'];
    } catch (e) {}
  }
  setStatus('Added ' + d.name + (d.resized ? ' (shrunk to fit the panel)' : '') + '. Drag it into place.', 'ok');
}
/* Confirm before importing a dropped file, so a stray drag (e.g. while trying to move
   an image) can't silently copy a file into the app and add a draw call. */
let _pendingImport = null, _pendingImportURL = null;
function askImport(file) {
  _pendingImport = file;
  $('importname').textContent = file.name || 'this image';
  const pv = $('importpreview');
  if (_pendingImportURL) { URL.revokeObjectURL(_pendingImportURL); _pendingImportURL = null; }
  if (/^image\//.test(file.type || '')) {
    _pendingImportURL = URL.createObjectURL(file); pv.src = _pendingImportURL; pv.hidden = false;
  } else pv.hidden = true;
  $('importmodal').hidden = false;
}
function closeImport() {
  $('importmodal').hidden = true; _pendingImport = null;
  if (_pendingImportURL) { URL.revokeObjectURL(_pendingImportURL); _pendingImportURL = null; }
}
function confirmImport() {
  const f = _pendingImport;
  $('importmodal').hidden = true; _pendingImport = null;
  if (_pendingImportURL) { URL.revokeObjectURL(_pendingImportURL); _pendingImportURL = null; }
  if (f) uploadDroppedImage(f);
}

/* ---- pixel-art sprite editor (paints a grid, writes c.bitmap / c.sprite) ---- */
let sprGrid = [], sprW = 16, sprH = 16, sprColor = 'green', sprEdit = null, _sprDrag = null;
function sprColorHex(name) {
  const c = ((tbxData && tbxData.colors) || []).find(x => x.name === name);
  return c ? c.hex : (name === 'white' ? '#ffffff' : name === 'black' ? '#000000' : '#00dc46');
}
function sprAllocBlank(w, h) { sprGrid = []; for (let y = 0; y < h; y++) { sprGrid.push([]); for (let x = 0; x < w; x++) sprGrid[y].push(null); } sprW = w; sprH = h; }
function sprAlloc(w, h) {                 // resize, keeping the overlapping top-left region
  const old = sprGrid, ow = sprW, oh = sprH; sprGrid = [];
  for (let y = 0; y < h; y++) { sprGrid.push([]); for (let x = 0; x < w; x++) sprGrid[y].push((y < oh && x < ow && old[y]) ? old[y][x] : null); }
  sprW = w; sprH = h;
}
function sprCell() { return Math.max(6, Math.floor(Math.min(320 / sprW, 320 / sprH))); }
function drawSpr() {
  const cv = $('sprcanvas'); if (!cv) return;
  const cell = sprCell(); cv.width = sprW * cell; cv.height = sprH * cell;
  const ctx = cv.getContext('2d');
  ctx.fillStyle = '#000'; ctx.fillRect(0, 0, cv.width, cv.height);
  for (let y = 0; y < sprH; y++) for (let x = 0; x < sprW; x++)
    if (sprGrid[y][x]) { ctx.fillStyle = sprColorHex(sprGrid[y][x]); ctx.fillRect(x * cell, y * cell, cell, cell); }
  ctx.strokeStyle = 'rgba(255,255,255,.09)'; ctx.lineWidth = 1;
  for (let x = 0; x <= sprW; x++) { ctx.beginPath(); ctx.moveTo(x * cell + .5, 0); ctx.lineTo(x * cell + .5, cv.height); ctx.stroke(); }
  for (let y = 0; y <= sprH; y++) { ctx.beginPath(); ctx.moveTo(0, y * cell + .5); ctx.lineTo(cv.width, y * cell + .5); ctx.stroke(); }
}
function sprCellAt(e) {
  const cv = $('sprcanvas'), r = cv.getBoundingClientRect();
  const x = Math.floor((e.clientX - r.left) / (r.width / sprW)), y = Math.floor((e.clientY - r.top) / (r.height / sprH));
  return (x >= 0 && x < sprW && y >= 0 && y < sprH) ? { x, y } : null;
}
function renderSprPal() {
  const cols = (tbxData && tbxData.colors) || [{ name: 'white', hex: '#fff' }, { name: 'red', hex: '#f33' },
    { name: 'green', hex: '#0d4' }, { name: 'blue', hex: '#48f' }, { name: 'yellow', hex: '#fd4' }, { name: 'gray', hex: '#999' }];
  $('sprpal').innerHTML = cols.map(c =>
    `<button class="spr-sw${c.name === sprColor ? ' sel' : ''}" data-c="${esc(c.name)}" title="${esc(c.name)}" style="background:${c.hex}"></button>`).join('') +
    `<button class="spr-sw erase${sprColor === null ? ' sel' : ''}" data-c="" title="Eraser"></button>`;
}
function sprBounds() {
  let a = sprW, b = sprH, c = -1, d = -1;
  for (let y = 0; y < sprH; y++) for (let x = 0; x < sprW; x++) if (sprGrid[y][x]) { if (x < a) a = x; if (x > c) c = x; if (y < b) b = y; if (y > d) d = y; }
  return c < 0 ? null : { x0: a, y0: b, x1: c, y1: d };
}
function sprSerialize() {
  const bb = sprBounds();
  if (!bb) { $('sprerr').textContent = 'Paint at least one pixel first.'; return null; }
  const used = [], rows = [];
  for (let y = bb.y0; y <= bb.y1; y++) { const r = []; for (let x = bb.x0; x <= bb.x1; x++) { const c = sprGrid[y][x]; r.push(c); if (c && used.indexOf(c) < 0) used.push(c); } rows.push(r); }
  if (used.length === 1)
    return 'c.bitmap([' + rows.map(r => '[' + r.map(c => c ? 1 : 0).join(',') + ']').join(',') + '], 2, 2, "' + used[0] + '")';
  const ch = 'ABCDEFGHJKLMNPQRSTUVWZ';
  const art = rows.map(r => r.map(c => c ? ch[used.indexOf(c)] : '.').join('')).join('\\n');
  const leg = '{' + used.map((c, i) => '"' + ch[i] + '": "' + c + '"').join(', ') + '}';
  return 'c.sprite("' + art + '", 2, 2, legend=' + leg + ')';
}
function sprFindCall(text, caret) {
  const re = /([A-Za-z_]\w*)\.(bitmap|sprite)\(/g; let m;
  while ((m = re.exec(text))) {
    let i = re.lastIndex - 1, depth = 0, q = null;
    for (; i < text.length; i++) { const c = text[i];
      if (q) { if (c === q && text[i - 1] !== '\\') q = null; continue; }
      if (c === '"' || c === "'") q = c; else if (c === '(') depth++; else if (c === ')') { depth--; if (!depth) { i++; break; } } }
    const start = m.index, end = i, ls = text.lastIndexOf('\n', start) + 1;
    if (text.slice(ls, start).indexOf('#') >= 0) continue;
    if (caret >= start && caret <= end) return { start, end, kind: m[2], text: text.slice(start, end) };
  }
  return null;
}
function loadSprFromCall(call) {
  try {
    if (call.kind === 'bitmap') {
      const mm = /\.bitmap\(\s*(\[[\s\S]*?\])\s*,\s*-?\d+\s*,\s*-?\d+\s*,\s*["']([a-z]+)["']/.exec(call.text);
      if (!mm) return false;
      const mat = JSON.parse(mm[1]), col = mm[2], h = mat.length, w = Math.max.apply(null, mat.map(r => r.length));
      if (w > 32 || h > 32) return false;
      sprAllocBlank(Math.max(8, w), Math.max(8, h));
      for (let y = 0; y < h; y++) for (let x = 0; x < mat[y].length; x++) if (mat[y][x]) sprGrid[y][x] = col;
      sprColor = col;
    } else {
      const mm = /\.sprite\(\s*["']([\s\S]*?)["']\s*,\s*-?\d+\s*,\s*-?\d+\s*(?:,\s*color\s*=\s*["']([a-z]+)["'])?\s*(?:,\s*legend\s*=\s*(\{[^}]*\}))?/.exec(call.text);
      if (!mm) return false;
      const arr = mm[1].replace(/\\n/g, '\n').replace(/^\n+|\n+$/g, '').split('\n');
      const defc = mm[2] || 'white'; let leg = {};
      if (mm[3]) { try { leg = JSON.parse(mm[3].replace(/'/g, '"')); } catch (e) { return false; } }
      const h = arr.length, w = Math.max.apply(null, arr.map(r => r.length));
      if (w > 32 || h > 32) return false;
      sprAllocBlank(Math.max(8, w), Math.max(8, h)); let first = null;
      for (let y = 0; y < h; y++) { const row = arr[y]; for (let x = 0; x < row.length; x++) { const c = row[x]; if (c === ' ' || c === '.') continue; const col = leg[c] || defc; sprGrid[y][x] = col; if (!first) first = col; } }
      sprColor = first || defc;
    }
    sprEdit = { start: call.start, end: call.end };
    return true;
  } catch (e) { return false; }
}
function openSprModal() {
  sprEdit = null; $('sprerr').textContent = '';
  _tbCaret = (activeTab === 'app.star') ? $('ed').selectionStart : null;
  const call = (activeTab === 'app.star') ? sprFindCall($('ed').value, $('ed').selectionStart) : null;
  if (!(call && loadSprFromCall(call))) { sprAllocBlank(16, 16); sprColor = 'green'; sprEdit = null; }
  if (!tbxData) fetch('toolbox.json').then(r => r.json()).then(d => { tbxData = d; renderSprPal(); drawSpr(); }).catch(() => {});
  $('sprsize').value = sprW + 'x' + sprH;
  $('sprok').textContent = sprEdit ? 'Update code' : 'Insert code';
  renderSprPal(); $('sprmodal').hidden = false; drawSpr();
}
function closeSprModal() { $('sprmodal').hidden = true; sprEdit = null; }
function insertSprite() {
  const code = sprSerialize(); if (!code) return;
  if (sprEdit) {
    if (activeTab !== 'app.star') switchTab('app.star');
    const ed = $('ed'); ed.focus(); ed.setSelectionRange(sprEdit.start, sprEdit.end);
    document.execCommand('insertText', false, code); files['app.star'] = ed.value;
    closeSprModal(); setStatus('Updated your pixel art.', 'ok');
  } else { closeSprModal(); insertHelper(code, null); }
}

/* ---- Create New App ---------------------------------------------------- */
/* The Create New App dialog builds its starter settings as rows: one type dropdown
   and an optional label each, so people pick WHAT kind of setting, not just how many. */
const NEW_SETTING_TYPES = [
  ['free-text', 'Text box'], ['number', 'Number'], ['dropdown', 'Dropdown'],
  ['selection', 'Multi-select'], ['checkbox', 'Checkbox'], ['date', 'Date'], ['color', 'Color'],
  ['api-key', 'API key'],
];
const SET_HAS_CHOICES = t => t === 'dropdown' || t === 'selection';
function newSettingRow(type, label, choices) {
  const opts = NEW_SETTING_TYPES.map(([v, t]) =>
    `<option value="${v}"${v === type ? ' selected' : ''}>${t}</option>`).join('');
  // A dropdown / multi-select needs its options: show a comma-separated field for them.
  return `<div class="setrow">
    <select class="settype">${opts}</select>
    <input class="setlabel" placeholder="Label (optional)" maxlength="40" value="${esc(label || '')}">
    <button class="ghost small setremove" type="button" title="Remove this setting">&times;</button>
    <input class="setchoices" placeholder="Choices, comma separated (e.g. Red, Green, Blue)"
           value="${esc(choices || '')}"${SET_HAS_CHOICES(type) ? '' : ' hidden'}>
  </div>`;
}
function addSettingRow(type, label, choices) {
  const box = $('newsettings');
  if (box.querySelectorAll('.setrow').length >= 8) return;   // manifest cap
  box.insertAdjacentHTML('beforeend', newSettingRow(type || 'free-text', label || '', choices || ''));
}
function collectNewSettings() {
  return [...$('newsettings').querySelectorAll('.setrow')].map(r => {
    const type = r.querySelector('.settype').value;
    const s = { type: type, label: r.querySelector('.setlabel').value.trim() };
    if (SET_HAS_CHOICES(type)) {
      s.choices = r.querySelector('.setchoices').value.split(',').map(c => c.trim()).filter(Boolean);
    }
    return s;
  });
}
function openNewModal() {
  $('newerr').textContent = '';
  $('newname').value = '';
  $('newslug').textContent = '';
  $('newwidth').value = '128';
  $('newcat').value = 'Lifestyle';
  $('newrefresh').value = '300';
  $('newsettings').innerHTML = '';
  addSettingRow('free-text', '');   // start with one text setting
  $('newmodal').hidden = false;
  $('newname').focus();
}
function closeNewModal() { $('newmodal').hidden = true; const b = $('newbtn'); if (b) b.focus(); }
async function createApp() {
  const name = $('newname').value.trim();
  if (!name) { $('newerr').textContent = 'Give your app a name first.'; return; }
  const body = {
    name: name,
    width: parseInt($('newwidth').value, 10) || 128,
    category: $('newcat').value,
    refresh: parseInt($('newrefresh').value, 10) || 300,
    settings: collectNewSettings(),
  };
  try {
    const r = await fetch('new', {method: 'POST',
      headers: {'Content-Type': 'application/json'}, body: JSON.stringify(body)});
    const d = await r.json();
    if (!d.ok) { $('newerr').textContent = d.error; return; }
    closeNewModal();
    hideLander();                    // created from the welcome screen: go straight to it
    currentApp = d.app;
    await loadApps(d.app);           // the new app appears in the picker, selected
    setStatus('Created ' + d.app + '. Open the Toolbox to add text, charts, and shapes.', 'ok');
    rebuildInputs();
    loadFiles();
  } catch (e) { $('newerr').textContent = "Couldn't reach the Studio server."; }
}

/* ---- Add a page: name it, then wire up manifest.yaml + app.star together ----
   A page is a name in manifest `pages:` AND a matching `def <name>(c, ctx)` in
   app.star; the two must stay in lock-step or the render errors. This adds both at
   once from a single "name it" prompt, so a new page draws immediately. */
// Names Starlark won't accept as a function, plus the globals Studio injects.
const PAGE_RESERVED = new Set(['and','or','not','in','is','if','elif','else','for',
  'while','def','return','pass','break','continue','load','lambda','as','assert','del',
  'import','from','global','nonlocal','raise','try','except','finally','with','yield',
  'class','true','false','none','c','ctx','color','math','http','fmt','struct','print']);
function pageSlugify(s) {
  return String(s || '').toLowerCase().replace(/[^a-z0-9_]+/g, '_')
    .replace(/^_+|_+$/g, '').replace(/^([0-9])/, 'p$1');
}
function openAddPageModal() {
  if (!currentApp) { setStatus('Open an app first, then add a page.', 'bad'); return; }
  if (missing.includes('app.star')) {
    setStatus('Adding a page needs an app.star app.', 'bad'); return; }
  $('pageerr').textContent = '';
  $('pagename').value = '';
  $('pageslug').textContent = '';
  $('pagemodal').hidden = false;
  $('pagename').focus();
}
function closeAddPageModal() { $('pagemodal').hidden = true; const b = $('addpagebtn'); if (b) b.focus(); }
/* Add `slug` to the manifest `pages:` list, handling both the flow form
   (pages: [a, b]) and the block form (pages:\n  - a). Returns {text} or {error}. */
function addPageToManifest(m, slug) {
  const flow = m.match(/^([ \t]*)pages:[ \t]*\[([^\]]*)\]/m);
  if (flow) {
    const items = flow[2].split(',').map(s => s.trim()).filter(Boolean);
    if (items.includes(slug)) return {error: 'already'};
    return {text: m.replace(flow[0], flow[1] + 'pages: [' + items.concat(slug).join(', ') + ']')};
  }
  const block = m.match(/^([ \t]*)pages:[ \t]*(#.*)?\r?\n((?:[ \t]*-[ \t]*.*(?:\r?\n|$))+)/m);
  if (block) {
    const names = [...block[3].matchAll(/^[ \t]*-[ \t]*(.+?)[ \t]*$/gm)].map(x => x[1]);
    if (names.includes(slug)) return {error: 'already'};
    const ind = (block[3].match(/^([ \t]*)-/m) || [null, '  '])[1];
    const chunk = block[0].endsWith('\n') ? block[0] : block[0] + '\n';
    return {text: m.replace(block[0], chunk + ind + '- ' + slug + '\n')};
  }
  return {text: m.replace(/\s*$/, '') + '\npages: [' + slug + ']\n'};   // no pages: key yet
}
function pageDefExists(src, slug) {
  return new RegExp('^[ \\t]*def[ \\t]+' + slug + '[ \\t]*\\(', 'm').test(src);
}
function appendPageDef(src, slug) {
  const stub = 'def ' + slug + '(c, ctx):\n' +
               '    c.fill("black")\n' +
               '    c.text_center("' + slug.toUpperCase().slice(0, 18) + '", 12, font="6x8", color="green")\n';
  return src.replace(/\s*$/, '') + '\n\n\n' + stub;
}
async function doAddPage() {
  const raw = $('pagename').value.trim();
  const slug = pageSlugify(raw);
  if (!slug) { $('pageerr').textContent = 'Give the page a name (letters, numbers, or underscores).'; return; }
  if (PAGE_RESERVED.has(slug)) { $('pageerr').textContent = '“' + slug + '” is a reserved word, pick another name.'; return; }
  files[activeTab] = $('ed').value;                 // stash the current edits first
  const star = files['app.star'] || '';
  if (pageDefExists(star, slug)) { $('pageerr').textContent = 'A page called “' + slug + '” already exists.'; return; }
  const res = addPageToManifest(files['manifest.yaml'] || '', slug);
  if (res.error === 'already') { $('pageerr').textContent = 'A page called “' + slug + '” is already listed.'; return; }
  files['manifest.yaml'] = res.text;
  files['app.star'] = appendPageDef(star, slug);
  try {
    const d = await apiFetch('files?' + appQS(), {method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({'app.star': files['app.star'], 'manifest.yaml': files['manifest.yaml']})}, 'add page');
    if (d && d.ok === false) { $('pageerr').textContent = d.error || 'Couldn’t save the new page.'; return; }
  } catch (e) { $('pageerr').textContent = 'Couldn’t reach Studio to save the page.'; return; }
  pristine['app.star'] = files['app.star'];
  pristine['manifest.yaml'] = files['manifest.yaml'];
  closeAddPageModal();
  activeTab = 'app.star';                            // show the new def, ready to draw
  $('ed').value = files['app.star'];
  paintTabs(); paintHl();
  const at = files['app.star'].search(new RegExp('^def[ \\t]+' + slug + '\\b', 'm'));
  if (at >= 0) { $('ed').focus(); $('ed').setSelectionRange(at, at); }
  rebuildInputs();
  render(true);
  setStatus('Added page “' + slug + '”. Draw it in the ' + slug + '() function.', 'ok');
}

/* ---- Remove a page: the × on a panel, undoing an Add page ----
   Strips the page from manifest `pages:` and deletes its `def` block from app.star. */
let _pageToRemove = null;
function reEsc(s) { return String(s).replace(/[.*+?^${}()|[\]\\]/g, '\\$&'); }
function removePageFromManifest(m, slug) {
  const flow = m.match(/^([ \t]*)pages:[ \t]*\[([^\]]*)\]/m);
  if (flow) {
    const items = flow[2].split(',').map(s => s.trim()).filter(Boolean).filter(x => x !== slug);
    return flow[1] === undefined ? m : m.replace(flow[0], flow[1] + 'pages: [' + items.join(', ') + ']');
  }
  const block = m.match(/^([ \t]*)pages:[ \t]*(#.*)?\r?\n((?:[ \t]*-[ \t]*.*(?:\r?\n|$))+)/m);
  if (block) {
    const re = new RegExp('^[ \\t]*-[ \\t]*' + reEsc(slug) + '[ \\t]*\\r?\\n?', 'm');
    return m.replace(block[3], block[3].replace(re, ''));
  }
  return m;
}
function removePageDef(src, slug) {
  if (!src.endsWith('\n')) src += '\n';
  // the def line, then every blank or indented (body) line until the next top-level line
  const re = new RegExp('^[ \\t]*def[ \\t]+' + reEsc(slug) +
    '[ \\t]*\\([^\\n]*\\)[ \\t]*:[^\\n]*\\n(?:[ \\t]*\\n|[ \\t]+[^\\n]*\\n)*', 'm');
  return src.replace(re, '').replace(/\n{3,}/g, '\n\n');
}
function openRemovePageModal(page) {
  if (!page) return;
  if ((lastPages ? lastPages.length : 0) <= 1) {
    setStatus('An app needs at least one page, so this one can’t be removed.', 'bad'); return; }
  _pageToRemove = page;
  $('pagedelname').textContent = page;
  $('pagedelname2').textContent = page;
  $('pagedelerr').textContent = '';
  $('pagedelmodal').hidden = false;
  $('pagedelcancel').focus();
}
function closeRemovePageModal() { $('pagedelmodal').hidden = true; _pageToRemove = null; }
async function doRemovePage() {
  const slug = _pageToRemove;
  if (!slug) { closeRemovePageModal(); return; }
  files[activeTab] = $('ed').value;                      // stash edits first
  files['manifest.yaml'] = removePageFromManifest(files['manifest.yaml'] || '', slug);
  files['app.star'] = removePageDef(files['app.star'] || '', slug);
  try {
    const d = await apiFetch('files?' + appQS(), {method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({'app.star': files['app.star'], 'manifest.yaml': files['manifest.yaml']})}, 'remove page');
    if (d && d.ok === false) { $('pagedelerr').textContent = d.error || 'Couldn’t save the change.'; return; }
  } catch (e) { $('pagedelerr').textContent = 'Couldn’t reach Studio to remove the page.'; return; }
  pristine['app.star'] = files['app.star'];
  pristine['manifest.yaml'] = files['manifest.yaml'];
  closeRemovePageModal();
  if (activeTab === 'app.star') { $('ed').value = files['app.star']; paintHl(); }
  else if (activeTab === 'manifest.yaml') { $('ed').value = files['manifest.yaml']; paintHl(); }
  rebuildInputs();
  render(true);
  setStatus('Removed page “' + slug + '”.', 'ok');
}

/* ---- Delete app: confirm with a checkbox, then remove the folder ---- */
function openDeleteModal() {
  if (!currentApp) { setStatus('No app is selected to delete.', 'bad'); return; }
  $('delname').textContent = currentApp; $('delname2').textContent = currentApp;
  $('delagree').checked = false; $('delagree').disabled = false;
  $('delok').disabled = true; $('delcancel').disabled = false;
  $('delerr').textContent = '';
  $('delmodal').hidden = false;
}
function closeDeleteModal() { $('delmodal').hidden = true; }
async function doDeleteApp() {
  $('delok').disabled = true; $('delcancel').disabled = true; $('delagree').disabled = true;
  $('delerr').textContent = '';
  try {
    const d = await apiFetch('delete-app?' + appQS(), {method: 'POST'}, 'delete app');
    if (d.ok) {
      closeDeleteModal();
      currentApp = d.next;
      await loadApps(d.next);
      rebuildInputs(); loadFiles();
      setStatus('Deleted ' + d.deleted + '. Now showing ' + d.next + '.', 'ok');
    } else {
      $('delerr').textContent = d.error || 'Couldn’t delete the app.';
      $('delcancel').disabled = false; $('delagree').disabled = false;
      $('delok').disabled = !$('delagree').checked;
    }
  } catch (e) {
    $('delerr').textContent = 'Couldn’t reach Studio. Is it still running?';
    $('delcancel').disabled = false; $('delagree').disabled = false; $('delok').disabled = false;
  }
}

/* ==== Toolbox: fonts + drawing-helper inventory ==== */
let tbxData = null;    // {helpers, fonts} loaded once from /toolbox.json
let _tbCaret = null;   // editor caret position snapshot when the toolbox opened

const TBX_SEEN = 'gdnStudio.tbxSeen';
function tbxSeen() { try { return !!localStorage.getItem(TBX_SEEN); } catch (e) { return true; } }
function dismissTbxCoach(open) {
  try { localStorage.setItem(TBX_SEEN, '1'); } catch (e) {}
  const c = $('tbxcoach'); if (c) c.hidden = true;
  if (open) openToolbox();
}
async function openToolbox() {
  dismissTbxCoach(false);
  _tbCaret = (activeTab === 'app.star') ? $('ed').selectionStart : null;
  $('tbxmodal').hidden = false;
  if (!tbxData) {
    try { tbxData = await (await fetch('toolbox.json')).json(); }
    catch (e) { $('tbxbody').innerHTML = '<div class="tbx-loading">Couldn’t load the toolbox. Is Studio still running?</div>'; return; }
  }
  pickTbxTab('insert');
}
function closeToolbox() { $('tbxmodal').hidden = true; }
function pickTbxTab(tab) {
  document.querySelectorAll('.tbx-tab').forEach(t => t.classList.toggle('active', t.dataset.tab === tab));
  if (tab === 'fonts') renderTbxFonts();
  else if (tab === 'icons') renderTbxIcons();
  else renderTbxHelpers();
}
function renderTbxIcons() {
  if (!tbxData || !tbxData.icons || !tbxData.icons.length) {
    $('tbxbody').innerHTML = '<div class="tbx-loading">No icons found.</div>'; return; }
  $('tbxbody').innerHTML = '<div class="tbx-group">Built-in icons &middot; click to add c.icon(...)</div><div class="tbx-grid">' +
    tbxData.icons.map((ic, i) =>
      `<button class="tbx-tile" data-kind="icon" data-i="${i}">
        <img src="${ic.img}" alt=""><span class="nm">${esc(ic.name)}</span></button>`).join('') + '</div>';
}
function renderTbxHelpers() {
  if (!tbxData) return;
  const order = [], by = {};
  tbxData.helpers.forEach((h, i) => { if (!by[h.group]) { order.push(h.group); by[h.group] = []; } by[h.group].push(i); });
  $('tbxbody').innerHTML = order.map(g =>
    `<div class="tbx-group">${esc(g)}</div><div class="tbx-grid">` +
    by[g].map(i => { const h = tbxData.helpers[i];
      return `<button class="tbx-tile" data-kind="helper" data-i="${i}">
        <img src="${h.img}" alt=""><span class="nm">${esc(h.name)}</span>
        <span class="ds">${esc(h.desc)}</span></button>`; }).join('') + '</div>').join('');
}
function renderTbxFonts() {
  if (!tbxData) return;
  const groups = [['Small (8px and under)', f => f.h <= 8],
                  ['Medium (9 to 16px)', f => f.h > 8 && f.h <= 16],
                  ['Large (17px and up)', f => f.h > 16]];
  const idx = tbxData.fonts.map((f, i) => i);
  $('tbxbody').innerHTML = groups.map(([label, pred]) => {
    const list = idx.filter(i => pred(tbxData.fonts[i])).sort((a, b) => tbxData.fonts[a].h - tbxData.fonts[b].h);
    if (!list.length) return '';
    return `<div class="tbx-group">${esc(label)}</div>` + list.map(i => {
      const f = tbxData.fonts[i], s = f.h <= 8 ? 3 : f.h <= 16 ? 2 : 1;
      return `<div class="tbx-frow" data-kind="fontrow" data-i="${i}">
        <span class="fname">${esc(f.name)} &middot; ${f.h}px</span>
        <span class="fprev"><img src="${f.img}" width="${f.iw * s}" height="${f.ih * s}" alt="">
          ${f.letters ? '' : '<span class="ftag">numbers only</span>'}</span>
        <button class="ghost small fchip" data-kind="font" data-i="${i}">font=&quot;${esc(f.name)}&quot;</button>
      </div>`; }).join('');
  }).join('');
}
function tbxCaretPos() { const ed = $('ed'); return _tbCaret != null ? Math.min(_tbCaret, ed.value.length) : ed.value.length; }
// Drop a helper snippet in on its own line at the caret, indented like the code around
// it, and select the first placeholder so the user can just start typing.
function insertHelper(snippet, ph) {
  closeToolbox();
  if (activeTab !== 'app.star') switchTab('app.star');
  const ed = $('ed'); ed.focus();
  const pos = tbxCaretPos();
  const ls = ed.value.lastIndexOf('\n', pos - 1) + 1;
  let le = ed.value.indexOf('\n', pos); if (le === -1) le = ed.value.length;
  const line = ed.value.slice(ls, le);
  let base;
  if (line.trim() !== '') {                       // caret line has code: open a new line below it
    const indent = (line.match(/^[ \t]*/) || [''])[0];
    ed.setSelectionRange(le, le);
    document.execCommand('insertText', false, '\n' + indent + snippet);
    base = le + 1 + indent.length;
  } else {                                        // blank line: fill it, indent like the code above
    const above = ed.value.slice(0, ls).split('\n').reverse().find(l => l.trim() !== '');
    const indent = above ? (above.match(/^[ \t]*/) || [''])[0] : '    ';
    ed.setSelectionRange(ls, le);
    document.execCommand('insertText', false, indent + snippet);
    base = ls + indent.length;
  }
  files['app.star'] = ed.value;
  const at = ph ? snippet.indexOf(ph) : -1;
  if (at >= 0) ed.setSelectionRange(base + at, base + at + ph.length);
  setStatus('Added ' + snippet.split('(')[0] + '(...). Press Ctrl+S to see it.', 'ok');
}
function insertFontKwarg(name) {
  closeToolbox();
  if (activeTab !== 'app.star') switchTab('app.star');
  const ed = $('ed'); ed.focus();
  const pos = tbxCaretPos(); ed.setSelectionRange(pos, pos);
  document.execCommand('insertText', false, 'font="' + name + '"');
  files['app.star'] = ed.value;
  setStatus('Added font="' + name + '".', 'ok');
}

/* ================= optional autocomplete =================================
   Suggests helpers (c.*), font names, named colors, and manifest setting keys
   as you type. Off/on via the Suggestions toggle; insertion goes through
   execCommand so undo + highlighting + the linter all keep working. */
let acOn = true; const AC_KEY = 'gdnStudio.autocomplete';
try { acOn = localStorage.getItem(AC_KEY) !== '0'; } catch (e) {}
let acItems = [], acIdx = 0, acCtx = null;
const AC_COLORARGS = /\b(?:color|bg|fill|outline|stroke|dots|border|track|key_color|value_color|label_color|home_color|away_color|score_color|header_color|bar_color)\s*=\s*["']([a-z]*)$/;

function acInputKeys() {
  return [...new Set([...document.querySelectorAll('#inputs [name]')].map(e => e.name).filter(Boolean))];
}
function acMethodList() {
  if (!tbxData || !tbxData.helpers) return [];
  const seen = {}, out = [];
  tbxData.helpers.forEach(h => { const m = /^c\.([A-Za-z_]\w*)/.exec(h.name || '');
    if (m && !seen[m[1]]) { seen[m[1]] = 1; out.push({ name: m[1], args: h.args || '' }); } });
  return out;
}
function acInString(left) {           // is the caret inside an open quote on this line?
  let q = null;
  for (let i = 0; i < left.length; i++) { const c = left[i];
    if (q) { if (c === q) q = null; } else if (c === '"' || c === "'") q = c; else if (c === '#') return false; }
  return !!q;
}
function acDetect() {
  const ed = $('ed');
  if (activeTab !== 'app.star' || ed.selectionStart !== ed.selectionEnd) return null;
  const pos = ed.selectionStart, ls = ed.value.lastIndexOf('\n', pos - 1) + 1, left = ed.value.slice(ls, pos);
  let m;
  if ((m = /\bfont\s*=\s*["']([A-Za-z0-9_]*)$/.exec(left)) && tbxData && tbxData.fonts) {
    const items = tbxData.fonts.filter(f => f.name.toLowerCase().startsWith(m[1].toLowerCase()))
      .map(f => ({ label: f.name, insert: f.name, hint: f.h + 'px' }));
    return items.length ? { items, start: pos - m[1].length, end: pos } : null;
  }
  if ((m = /\bctx\s*\.\s*inputs\s*\.\s*get\(\s*["'](\w*)$/.exec(left))) {
    const items = acInputKeys().filter(k => k.toLowerCase().startsWith(m[1].toLowerCase()))
      .map(k => ({ label: k, insert: k, hint: 'setting' }));
    return items.length ? { items, start: pos - m[1].length, end: pos } : null;
  }
  if ((m = AC_COLORARGS.exec(left)) && tbxData && tbxData.colors) {
    const items = tbxData.colors.filter(c => c.name.startsWith(m[1]))
      .map(c => ({ label: c.name, insert: c.name, sw: c.hex }));
    return items.length ? { items, start: pos - m[1].length, end: pos } : null;
  }
  if (!acInString(left) && (m = /(?:^|[^\w."'])([A-Za-z_]\w*)\.(\w*)$/.exec(left)) && m[1] === 'c') {
    const items = acMethodList().filter(x => x.name.toLowerCase().startsWith(m[2].toLowerCase()))
      .map(x => ({ label: 'c.' + x.name, insert: x.name + '(', hint: x.args }));
    return items.length ? { items, start: pos - m[2].length, end: pos } : null;
  }
  return null;
}
function acHide() { acItems = []; acCtx = null; const el = $('acmenu'); if (el) el.hidden = true; }
function acCaretXY() {                // caret pixel position, read off the #edhl mirror
  const ed = $('ed'), hl = $('edhl'), pos = ed.selectionStart, before = ed.value.slice(0, pos);
  const line = before.split('\n').length, col = pos - (before.lastIndexOf('\n') + 1);
  const row = hl.querySelectorAll('.hlrow')[line - 1]; if (!row) return null;
  const hlc = row.querySelector('.hlc'); if (!hlc) return null;
  const w = document.createTreeWalker(hlc, NodeFilter.SHOW_TEXT);
  let acc = 0, node, target = null, off = 0;
  while ((node = w.nextNode())) { const len = node.textContent.length;
    if (acc + len >= col) { target = node; off = col - acc; break; } acc += len; }
  const r = document.createRange();
  if (target) { r.setStart(target, Math.min(off, target.textContent.length)); r.collapse(true); }
  else { r.selectNodeContents(hlc); r.collapse(false); }
  const rect = r.getClientRects()[0] || hlc.getBoundingClientRect();
  const wrap = hl.parentElement.getBoundingClientRect();
  return { left: rect.left - wrap.left, top: rect.bottom - wrap.top, wrapH: hl.parentElement.clientHeight };
}
function acPaint() {
  $('acmenu').innerHTML = acItems.map((it, i) =>
    `<div class="acit${i === acIdx ? ' sel' : ''}" data-i="${i}">` +
    (it.sw ? `<i class="acsw" style="background:${it.sw}"></i>` : '') +
    `<span class="acnm">${esc(it.label)}</span>` +
    (it.hint ? `<span class="achint">${esc(it.hint)}</span>` : '') + '</div>').join('');
}
function acShow(det) {
  acItems = det.items; acIdx = 0; acCtx = { start: det.start, end: det.end };
  const el = $('acmenu'); acPaint(); el.hidden = false;
  const xy = acCaretXY(); if (!xy) return;
  let top = xy.top + 2;
  if (top + el.offsetHeight > xy.wrapH) top = Math.max(2, xy.top - el.offsetHeight - 20);
  el.style.left = Math.max(2, xy.left) + 'px';
  el.style.top = top + 'px';
}
let _acFetching = false;
async function acEnsureData() {          // the fonts/colors/methods come from the toolbox payload
  if (tbxData || _acFetching) return; _acFetching = true;
  try { tbxData = await (await fetch('toolbox.json')).json(); } catch (e) {}
  _acFetching = false;
  if (acOn && document.activeElement === $('ed')) acOnInput();   // retry now that the data is here
}
function acOnInput() {
  if (!acOn) { acHide(); return; }
  if (!tbxData) acEnsureData();          // lazy-load once; this keystroke retries when it arrives
  const det = acDetect(); if (det) acShow(det); else acHide();
}
function acMove(d) {
  if (!acItems.length) return;
  acIdx = (acIdx + d + acItems.length) % acItems.length; acPaint();
  const sel = $('acmenu').querySelector('.acit.sel'); if (sel) sel.scrollIntoView({ block: 'nearest' });
}
function acAccept() {
  const it = acItems[acIdx]; if (!it || !acCtx) { acHide(); return; }
  const ed = $('ed'); ed.setSelectionRange(acCtx.start, acCtx.end);
  document.execCommand('insertText', false, it.insert);   // undoable; fires input -> highlight + lint
  acHide();
}

/* ---- wire everything up ------------------------------------------------ */
window.addEventListener('DOMContentLoaded', async () => {
  // #now=... in the address bar prefills time travel (set before the first render)
  if (location.hash.startsWith('#now='))
    $('nowfld').value = decodeURIComponent(location.hash.slice(5));

  // Wire every control up FIRST. If the first load is slow or the app's manifest is
  // broken, the buttons must still work, never a page that looks fine but does nothing.
  $('save').addEventListener('click', save);
  $('reload').addEventListener('click', () => {
    if (isDirty() && !confirm('Reloading will discard your unsaved changes. Reload from disk?')) return;
    rebuildInputs(); loadFiles();
  });
  $('validate').addEventListener('click', validate);
  $('dbgbtn').addEventListener('click', () => dbgToggle());
  $('dbgclose').addEventListener('click', () => dbgToggle(false));
  $('dbgcopy').addEventListener('click', dbgCopy);
  $('dbgclear').addEventListener('click', () => { dbgLog.length = 0; dbgUnseen = 0; dbgPaintBadge(); dbgRender(); });
  $('vclose').addEventListener('click', hideValidateResult);
  $('vresult').addEventListener('click', () => {
    if ($('vresult').classList.contains('ok')) hideValidateResult();   // click skips the wait
  });
  $('mergebtn').addEventListener('click', openSubmitModal);
  $('pngbtn').addEventListener('click', savePng);
  setInterval(pollDisk, 2000);   // auto-reload when the files change on disk
  // Drag a PNG anywhere onto Studio to import it into the app.
  let _dragDepth = 0;
  ['dragenter', 'dragover'].forEach(ev => document.addEventListener(ev, e => {
    if (![...(e.dataTransfer ? e.dataTransfer.types : [])].includes('Files')) return;
    e.preventDefault(); if (e.dataTransfer) e.dataTransfer.dropEffect = 'copy';
    if (ev === 'dragenter') { _dragDepth++; document.body.classList.add('dropping'); }
  }));
  document.addEventListener('dragleave', () => { if (--_dragDepth <= 0) { _dragDepth = 0; document.body.classList.remove('dropping'); } });
  document.addEventListener('drop', e => {
    if (![...(e.dataTransfer ? e.dataTransfer.types : [])].includes('Files')) return;
    e.preventDefault(); _dragDepth = 0; document.body.classList.remove('dropping');
    const file = [...e.dataTransfer.files][0]; if (file) askImport(file);   // confirm before importing
  });
  // Never let a drag that STARTS inside the preview become a native image-drag: Chrome
  // hands the panel <img> back to the drop handler as a "download.png" file, which then
  // re-imports it. Box moves use pointer events, so this doesn't affect moving an image.
  document.addEventListener('dragstart', e => {
    if (e.target && e.target.closest && e.target.closest('#panels')) e.preventDefault();
  });
  $('importcancel').addEventListener('click', closeImport);
  $('importok').addEventListener('click', confirmImport);
  $('importmodal').addEventListener('click', e => { if (e.target === $('importmodal')) closeImport(); });
  $('newbtn').addEventListener('click', openNewModal);
  $('landnew').addEventListener('click', openNewModal);
  $('landapps').addEventListener('click', e => {
    const b = e.target.closest('[data-app]');
    if (b) openApp(b.dataset.app);
  });
  $('landsort').addEventListener('change', () => { lsSet(LAND_SORT, $('landsort').value); paintLanderApps(); });
  $('viewgrid').addEventListener('click', () => { lsSet(LAND_VIEW, 'grid'); paintLanderApps(); });
  $('viewlist').addEventListener('click', () => { lsSet(LAND_VIEW, 'list'); paintLanderApps(); });
  $('newok').addEventListener('click', createApp);
  $('newcancel').addEventListener('click', closeNewModal);
  $('delbtn').addEventListener('click', openDeleteModal);
  $('delagree').addEventListener('change', () => { $('delok').disabled = !$('delagree').checked; });
  $('delcancel').addEventListener('click', closeDeleteModal);
  $('delok').addEventListener('click', doDeleteApp);
  $('delmodal').addEventListener('click', e => { if (e.target === $('delmodal')) closeDeleteModal(); });
  $('newname').addEventListener('input', () =>
    { $('newslug').textContent = 'Folder: apps/' + slugify($('newname').value || ''); });
  $('newname').addEventListener('keydown', e => { if (e.key === 'Enter') createApp(); });
  $('addpagebtn').addEventListener('click', openAddPageModal);
  $('pageok').addEventListener('click', doAddPage);
  $('pagecancel').addEventListener('click', closeAddPageModal);
  $('pagemodal').addEventListener('click', e => { if (e.target === $('pagemodal')) closeAddPageModal(); });
  $('pagename').addEventListener('input', () => {
    const s = pageSlugify($('pagename').value);
    $('pageslug').textContent = s ? 'Function: def ' + s + '(c, ctx):' : '';
  });
  $('pagename').addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); doAddPage(); } });
  $('pagedelok').addEventListener('click', doRemovePage);
  $('pagedelcancel').addEventListener('click', closeRemovePageModal);
  $('pagedelmodal').addEventListener('click', e => { if (e.target === $('pagedelmodal')) closeRemovePageModal(); });
  $('newmodal').addEventListener('click', e => { if (e.target === $('newmodal')) closeNewModal(); });
  $('newaddsetting').addEventListener('click', () => addSettingRow('free-text', ''));
  $('newsettings').addEventListener('click', e => {
    const rm = e.target.closest('.setremove'); if (rm) rm.closest('.setrow').remove();
  });
  $('newsettings').addEventListener('change', e => {
    const sel = e.target.closest('.settype'); if (!sel) return;   // toggle the choices field
    sel.closest('.setrow').querySelector('.setchoices').hidden = !SET_HAS_CHOICES(sel.value);
  });

  const asel = $('appsel');
  asel.addEventListener('focus', () => { openAppMenu(''); asel.select(); });
  asel.addEventListener('input', () => openAppMenu(asel.value));
  asel.addEventListener('blur', () => setTimeout(() => {
    closeAppMenu(); if (asel.value !== currentApp) asel.value = currentApp; }, 150));
  asel.addEventListener('keydown', e => {
    const menu = $('appmenu');
    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
      e.preventDefault();
      if (menu.hidden) openAppMenu(asel.value);
      const items = [...menu.querySelectorAll('.appitem')];
      if (!items.length) return;
      let idx = items.findIndex(it => it.classList.contains('sel'));
      idx = e.key === 'ArrowDown' ? Math.min(items.length - 1, idx + 1) : Math.max(0, idx - 1);
      items.forEach(it => it.classList.remove('sel'));
      items[idx].classList.add('sel'); items[idx].scrollIntoView({ block: 'nearest' });
    } else if (e.key === 'Enter') {
      e.preventDefault();
      const sel = menu.querySelector('.appitem.sel');
      const typed = asel.value.trim().toLowerCase();
      const exact = appList.find(a => a.toLowerCase() === typed);   // exact match wins over sort order
      if (sel) pickApp(sel.dataset.app);
      else if (exact) pickApp(exact);
      else { const first = menu.querySelector('.appitem'); if (first) pickApp(first.dataset.app); }
      asel.blur();
    } else if (e.key === 'Escape') { asel.value = currentApp; closeAppMenu(); asel.blur(); }
  });
  $('appmenu').addEventListener('mousedown', e => {
    const it = e.target.closest('.appitem'); if (it) { e.preventDefault(); pickApp(it.dataset.app); }
  });

  $('addinput').addEventListener('click', openInputModal);
  $('incancel').addEventListener('click', closeInputModal);
  $('inok').addEventListener('click', addInput);
  $('inkey').addEventListener('input', liveKeyCheck);
  $('intype').addEventListener('change', () => {
    const w = $('intype').value;
    $('inchoicewrap').hidden = !(w === 'dropdown' || w === 'selection');
  });
  $('inputmodal').addEventListener('click', e => { if (e.target === $('inputmodal')) closeInputModal(); });
  // Enter in any Add-setting field adds it, mirroring the Create-app dialog.
  ['inkey', 'inlabel', 'indefault', 'inchoices'].forEach(id =>
    $(id).addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); addInput(); } }));
  // Escape closes whichever dialog is open.
  document.addEventListener('keydown', e => {
    if (e.key !== 'Escape') return;
    if (!$('newmodal').hidden) closeNewModal();
    if (!$('pagemodal').hidden) closeAddPageModal();
    if (!$('pagedelmodal').hidden) closeRemovePageModal();
    if (!$('inputmodal').hidden) closeInputModal();
    if (!$('tbxmodal').hidden) closeToolbox();
    if (!$('sprmodal').hidden) closeSprModal();
    if (!$('submitmodal').hidden && !$('submitagree').disabled) closeSubmitModal();
    if (!$('importmodal').hidden) closeImport();
    if (!$('delmodal').hidden) closeDeleteModal();
    if (!$('vresult').hidden) hideValidateResult();
    if (!$('tbxcoach').hidden) dismissTbxCoach(false);
  });
  // Publish modal
  $('submitagree').addEventListener('change', () => { $('submitgo').disabled = !$('submitagree').checked; });
  $('submitcancel').addEventListener('click', closeSubmitModal);
  $('submitmodal').addEventListener('click', e => { if (e.target === $('submitmodal') && !$('submitagree').disabled) closeSubmitModal(); });
  // pixel-art sprite editor
  $('sprbtn').addEventListener('click', openSprModal);
  $('sprcancel').addEventListener('click', closeSprModal);
  $('sprok').addEventListener('click', insertSprite);
  $('sprclear').addEventListener('click', () => { sprAllocBlank(sprW, sprH); drawSpr(); });
  $('sprsize').addEventListener('change', () => { const p = $('sprsize').value.split('x').map(Number); sprAlloc(p[0], p[1]); drawSpr(); });
  $('sprpal').addEventListener('click', e => { const sw = e.target.closest('.spr-sw'); if (!sw) return; sprColor = sw.dataset.c || null; renderSprPal(); });
  $('sprmodal').addEventListener('click', e => { if (e.target === $('sprmodal')) closeSprModal(); });
  (function () {
    const scv = $('sprcanvas');
    scv.addEventListener('pointerdown', e => { const c = sprCellAt(e); if (!c) return; scv.setPointerCapture(e.pointerId);
      _sprDrag = { erase: sprColor === null || sprGrid[c.y][c.x] === sprColor }; sprGrid[c.y][c.x] = _sprDrag.erase ? null : sprColor; drawSpr(); });
    scv.addEventListener('pointermove', e => { if (!_sprDrag) return; const c = sprCellAt(e); if (c) { sprGrid[c.y][c.x] = _sprDrag.erase ? null : sprColor; drawSpr(); } });
    scv.addEventListener('pointerup', () => { _sprDrag = null; });
  })();

  $('grid').addEventListener('change', render);
  $('nowfld').addEventListener('change', render);
  let _rz; window.addEventListener('resize', () => { clearTimeout(_rz); _rz = setTimeout(render, 150); });
  $('nowclear').addEventListener('click', () => { $('nowfld').value = ''; render(); });
  $('placebtn').addEventListener('click', () => { placeActive ? closePlace() : openPlace(); });
  $('panels').addEventListener('click', e => {
    const px = e.target.closest('.pagex');
    if (px) { openRemovePageModal(px.dataset.page); return; }
    if (e.target.closest('.editimg')) { placeActive ? closePlace() : openPlace(); }
  });
  $('placeclose').addEventListener('click', closePlace);
  $('placeadd').addEventListener('click', openInsertPicker);
  $('placepick').addEventListener('click', e => {
    const b = e.target.closest('.pngpick'); if (b) insertImage(b.dataset.file);
  });
  // Two-way sync: hand-editing a coordinate in the code moves the box too. Programmatic
  // edits assign ed.value (which fires no input event), so this only sees real typing.
  let _pp; $('ed').addEventListener('input', () => {
    if (!placeActive || activeTab !== 'app.star' || _placeDrag) return;
    clearTimeout(_pp); _pp = setTimeout(() => { setPlaced(parseImages(starText())); refreshBoxes(); }, 250);
  });

  // Toolbox (fonts + helper inventory)
  $('tbxbtn').addEventListener('click', openToolbox);
  $('tbxcoachok').addEventListener('click', () => dismissTbxCoach(true));
  $('tbxcoachno').addEventListener('click', () => dismissTbxCoach(false));
  $('tbxclose').addEventListener('click', closeToolbox);
  $('tbxmodal').addEventListener('click', e => { if (e.target === $('tbxmodal')) closeToolbox(); });
  document.querySelectorAll('.tbx-tab').forEach(t => t.addEventListener('click', () => pickTbxTab(t.dataset.tab)));
  const withComment = (s, a) => a ? s + '   # ' + a : s;
  $('tbxbody').addEventListener('click', e => {
    const el = e.target.closest('[data-kind]'); if (!el || !tbxData) return;
    const i = parseInt(el.dataset.i, 10), kind = el.dataset.kind;
    if (kind === 'helper') { const h = tbxData.helpers[i]; insertHelper(withComment(h.snippet, h.args), h.ph); }
    else if (kind === 'icon') insertHelper('c.icon("' + tbxData.icons[i].name + '", 2, 2)   # x, y, color', null);
    else if (kind === 'font') insertFontKwarg(tbxData.fonts[i].name);
    else if (kind === 'fontrow') insertHelper(
      withComment('c.text("TEXT", 2, 12, font="' + tbxData.fonts[i].name + '", color="white")', 'text, x, y, font, color'), 'TEXT');
  });
  $('tbxbody').addEventListener('mouseover', e => {
    const t = e.target.closest('.tbx-tile'); if (!t || !tbxData) return;
    const i = parseInt(t.dataset.i, 10);
    $('tbxfoot').textContent = t.dataset.kind === 'icon'
      ? 'c.icon("' + tbxData.icons[i].name + '", 2, 2)'
      : withComment(tbxData.helpers[i].snippet, tbxData.helpers[i].args);
  });
  document.querySelectorAll('.tab').forEach(t =>
    t.addEventListener('click', () => switchTab(t.dataset.f)));
  const ed = $('ed');
  ed.addEventListener('keydown', e => {
    if (!$('acmenu').hidden && acItems.length) {           // autocomplete owns these keys while open
      if (e.key === 'ArrowDown') { e.preventDefault(); acMove(1); return; }
      if (e.key === 'ArrowUp') { e.preventDefault(); acMove(-1); return; }
      if (e.key === 'Enter' || e.key === 'Tab') { e.preventDefault(); acAccept(); return; }
      if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); acHide(); return; }
    }
    if ((e.ctrlKey || e.metaKey) && e.key === 's') { e.preventDefault(); if (!$('save').disabled) save(); }
    if ((e.ctrlKey || e.metaKey) && (e.key === 'b' || e.key === 'B')) { e.preventDefault(); openToolbox(); }
    // insertText keeps the browser's native undo stack intact (assigning .value wipes it).
    if (e.key === 'Tab') { e.preventDefault(); document.execCommand('insertText', false, '    '); }
  });
  // Syntax highlighting: repaint on every edit (typing, paste, execCommand) and keep the
  // colored layer scrolled with the textarea.
  ed.addEventListener('input', paintHl);
  ed.addEventListener('input', scheduleLint);
  ed.addEventListener('input', acOnInput);   // after paintHl, so the mirror is fresh when we measure
  ed.addEventListener('keyup', applyLint);    // a suppressed error appears once the caret leaves its line
  ed.addEventListener('click', applyLint);
  ed.addEventListener('scroll', () => { const hl = $('edhl'); hl.scrollTop = ed.scrollTop; hl.scrollLeft = ed.scrollLeft; acHide(); });
  ed.addEventListener('blur', () => setTimeout(acHide, 150));   // let a menu click land first
  $('acmenu').addEventListener('mousedown', e => {
    const it = e.target.closest('.acit'); if (!it) return;
    e.preventDefault(); acIdx = parseInt(it.dataset.i, 10); acAccept();
  });
  $('actoggle').checked = acOn;
  $('actoggle').addEventListener('change', () => {
    acOn = $('actoggle').checked;
    try { localStorage.setItem(AC_KEY, acOn ? '1' : '0'); } catch (e) {}
    if (!acOn) acHide();
  });
  // Programmatic `ed.value = ...` (loadFiles, switchTab, addInput, the placement tool) fires
  // no input event, so shim the value setter to repaint and re-lint too.
  const _edVal = Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value');
  Object.defineProperty(ed, 'value', { configurable: true,
    get() { return _edVal.get.call(this); },
    set(v) { _edVal.set.call(this, v); paintHl(); scheduleLint(); acHide(); } });
  // Warn before closing the tab with unsaved edits.
  window.addEventListener('beforeunload', e => { if (isDirty()) { e.preventDefault(); e.returnValue = ''; } });

  // Now load the app, listeners are already live so a failure here can't brick the UI.
  try {
    if (await loadApps()) await loadFiles();   // false: the welcome screen is showing
  } catch (e) {
    setStatus('Couldn’t load your apps. Is Studio still running?', 'bad');
  }
  if (!tbxSeen()) { const c = $('tbxcoach'); if (c) c.hidden = false; }   // one-time Toolbox hint

  // Deep links (used by the docs + screenshots): #new opens the create dialog
  // (#new=Name prefills it), #validate / #merge run a check, #xy shows a sample readout.
  if (location.hash.startsWith('#new')) {
    openNewModal();
    const nm = location.hash.startsWith('#new=') ? decodeURIComponent(location.hash.slice(5)) : '';
    if (nm) { $('newname').value = nm; $('newslug').textContent = 'Folder: apps/' + slugify(nm); }
  }
  if (location.hash === '#validate') validate();
  if (location.hash === '#merge') validateMerge();
  if (location.hash === '#xy') {
    $('coords').textContent = 'x 96, y 14'; $('coords').classList.add('live');
  }
});

/* ==== Sequence preview: the app playing in the scroll between neighbors ====
   Frames come from the same /frames.json render the live preview uses, so the
   sequence updates on every save. Each panel pixel is drawn as a round LED;
   names ride the label band pinned to the left edge of their own app, stick
   at the panel's left edge, and are pushed off by the app's end bar. */
const SEQ = {
  S: 5, SB: 14, LH: 55, GAP: 20,   // SB: dot scale for the enlarged V2, so a
                                   // 64-wide panel stays crisp blown up
  frames: [],            // [{name, img, dots}] - the open app's pages, in order
  nb: null,              // {prev: {img, dots}, next: {img, dots}} once loaded
  offset: 0, flip: 0, mult: 1, playing: true, seams: false, useNb: true,
  hidden: false, last: null, started: false,
};
SEQ.TOP = SEQ.LH + SEQ.GAP;
try { if (matchMedia('(prefers-reduced-motion: reduce)').matches) SEQ.playing = false; } catch (e) {}

function seqDots(img, S) {
  S = S || SEQ.S;
  const t = document.createElement('canvas');
  t.width = img.naturalWidth; t.height = img.naturalHeight;
  const tc = t.getContext('2d');
  tc.drawImage(img, 0, 0);
  const d = tc.getImageData(0, 0, t.width, t.height).data;
  const out = document.createElement('canvas');
  out.width = t.width * S; out.height = t.height * S;
  const oc = out.getContext('2d');
  oc.fillStyle = '#000'; oc.fillRect(0, 0, out.width, out.height);
  const r = S * 0.42;
  for (let y = 0; y < t.height; y++) for (let x = 0; x < t.width; x++) {
    const k = (y * t.width + x) * 4;
    oc.fillStyle = (d[k] < 8 && d[k+1] < 8 && d[k+2] < 8) ? '#0d1017'
      : 'rgb(' + d[k] + ',' + d[k+1] + ',' + d[k+2] + ')';
    oc.beginPath(); oc.arc(x*S + S/2, y*S + S/2, r, 0, 6.2832); oc.fill();
  }
  return out;
}

function seqLoad(src) {
  return new Promise(res => {
    const im = new Image();
    im.onload = () => res(im);
    im.onerror = () => res(null);
    im.src = src;
  });
}

let seqGen = 0;
async function seqFrames(pages) {           // called from render() on every preview
  const gen = ++seqGen;
  // A page can change with TIME (a per-minute rotation) without having more
  // pages. Render the app one and two minutes ahead too; where a page's
  // pixels differ, those variants become TURNS - the sequence shows the
  // next one each time the app re-enters the glass, like the real panel
  // does across refreshes.
  const base = $('nowfld').value ? new Date($('nowfld').value) : new Date();
  const p2 = n => String(n).padStart(2, '0');
  const fmtN = d => d.getFullYear() + '-' + p2(d.getMonth() + 1) + '-' +
                p2(d.getDate()) + 'T' + p2(d.getHours()) + ':' + p2(d.getMinutes());
  const extra = await Promise.all([1, 2].map(k => {
    const qs = [inputsQS(), appQS(),
                'now=' + encodeURIComponent(fmtN(new Date(base.getTime() + k * 60000)))]
      .filter(Boolean).join('&');
    return fetch('frames.json?' + qs).then(r => r.json()).catch(() => null);
  }));
  if (gen !== seqGen) return;               // superseded by a newer render
  const frames = [];
  for (let i = 0; i < pages.length; i++) {
    const name = (pages[i].title && pages[i].title !== pages[i].name
                  ? pages[i].title : pages[i].name).toUpperCase();
    const uris = [pages[i].dataUri];
    extra.forEach(d => {
      const p = d && d.ok && d.pages && d.pages[i];
      if (p && p.dataUri && uris.indexOf(p.dataUri) < 0) uris.push(p.dataUri);
    });
    const ims = await Promise.all(uris.map(seqLoad));
    if (gen !== seqGen) return;
    const vars = ims.filter(Boolean).map(im => ({ img: im, dots: seqDots(im) }));
    // Turns play back-to-back like pages of the same app: PAGE 1/3, 2/3,
    // 3/3 in one pass. One turn = just the page name, no counter.
    vars.forEach((v, k) => frames.push({
      name: name + (vars.length > 1 ? ' ' + (k + 1) + '/' + vars.length : ''),
      img: v.img, dots: v.dots,
    }));
  }
  SEQ.frames = frames;
  if (!SEQ.started) seqStart();
}

async function seqStart() {
  SEQ.started = true;
  try {
    const d = await (await fetch('neighbors.json')).json();
    SEQ.nb = {};
    for (const k of ['prev', 'next', 'prev64', 'next64']) {
      const im = await seqLoad(d[k] || '');
      if (im) SEQ.nb[k] = { img: im, dots: seqDots(im) };
    }
  } catch (e) { SEQ.nb = {}; }
  const cvs = document.querySelectorAll('#seqbezels canvas');
  cvs.forEach(cv => {
    cv.width = parseInt(cv.getAttribute('data-w'), 10) * SEQ.S;
    cv.height = 32 * SEQ.S + SEQ.TOP;
    cv.title = 'Click to enlarge';
    cv.addEventListener('click', () => seqEnlarge(cv));
  });
  requestAnimationFrame(seqTick);
}

function seqList(v2) {                      // [{name, you, img, dots, w}] in play order
  const you = SEQ.frames.map(f => ({
    name: f.name, you: true, img: f.img, dots: f.dots,
    w: f.img.naturalWidth }));
  if (!SEQ.useNb || !SEQ.nb) return you;
  // The V2 panel keeps 64-wide company; the Scroll panels get the 192s.
  const pv = v2 ? SEQ.nb.prev64 : SEQ.nb.prev;
  const nx = v2 ? SEQ.nb.next64 : SEQ.nb.next;
  const out = [];
  if (pv) out.push({ name: 'PREVIOUS APP', you: false, img: pv.img,
    dots: pv.dots, w: pv.img.naturalWidth });
  out.push(...you);
  if (nx) out.push({ name: 'NEXT APP', you: false, img: nx.img,
    dots: nx.dots, w: nx.img.naturalWidth });
  return out;
}

// The enlarged V2 draws at the big dot scale; its dot bitmaps are built
// lazily and live on the frame objects (which are remade on every render,
// so they can never go stale).
function seqBig(f) {
  if (!f.big) f.big = seqDots(f.img, SEQ.SB);
  return f.big;
}

function seqDrawPanel(cv, seq, tw) {
  const bigV2 = cv.id === 'seqbig' && cv.hasAttribute('data-v2');
  const S = bigV2 ? SEQ.SB : SEQ.S;
  const LH = 11 * S, GAP = 4 * S, TOP = LH + GAP;
  const D = f => bigV2 ? seqBig(f) : f.dots;
  const viewW = parseInt(cv.getAttribute('data-w'), 10);
  const ctx = cv.getContext('2d');
  ctx.fillStyle = '#05070c'; ctx.fillRect(0, 0, viewW * S, LH);
  ctx.fillStyle = '#05060a'; ctx.fillRect(0, LH, viewW * S, GAP);
  ctx.fillStyle = '#000'; ctx.fillRect(0, TOP, viewW * S, 32 * S);
  if (cv.hasAttribute('data-v2')) {
    // V2 is a PAGE-FLIP product: no scrolling. Each frame dwells ~3s, then
    // the panel updates to the next one (the speed control scales the dwell).
    const idx = Math.floor(SEQ.flip / 3) % seq.length;
    const f = seq[idx];
    ctx.drawImage(D(f), Math.max(0, ((viewW - f.w) >> 1)) * S, TOP);
    ctx.font = (f.you ? '700 ' : '600 ') + (f.you ? 7 : 6) * S + 'px ' +
               'ui-monospace, Menlo, monospace';
    ctx.fillStyle = f.you ? '#78dcff' : '#6e7a94';
    ctx.textAlign = 'left';
    ctx.textBaseline = 'middle';
    ctx.fillText(f.name, 2 * S, LH / 2 + 2);
    return;
  }
  ctx.textBaseline = 'middle';
  const start = -(SEQ.offset % tw) - tw;
  for (let x = start; x < viewW; ) {
    for (let i = 0; i < seq.length; i++) {
      const f = seq[i];
      if (x + f.w > 0 && x < viewW) {
        const rx = Math.round(x);
        ctx.drawImage(f.dots, rx * S, TOP);
        // sticky-left name: rides its app in, pins at the panel edge, and is
        // pushed off by the app's own end bar
        ctx.font = (f.you ? '700 ' : '600 ') + (f.you ? 7 : 6) * S + 'px ' +
                   'ui-monospace, Menlo, monospace';
        ctx.fillStyle = f.you ? '#78dcff' : '#6e7a94';
        ctx.textAlign = 'left';
        const pad = 2 * S, lw = ctx.measureText(f.name).width;
        let lx = Math.max(rx * S + pad, pad);
        lx = Math.min(lx, (rx + f.w) * S - lw - pad);
        ctx.fillText(f.name, lx, LH / 2 + 2);
        const prev = seq[(i + seq.length - 1) % seq.length];
        ctx.fillStyle = (f.you && prev.you) ? '#31567a' : '#39445a';
        ctx.fillRect(rx * S, 0, 2, TOP);
        if (SEQ.seams) {
          ctx.fillStyle = 'rgba(232,176,74,0.85)';
          ctx.fillRect(rx * S, TOP, 2, S * 2);
          ctx.fillRect(rx * S, TOP + 30 * S, 2, S * 2);
        }
      }
      x += f.w;
    }
  }
}

function seqDrawAll() {
  if (!SEQ.frames.length) return;
  // A 64-wide app gets its real product too: the V2 panel, with 64-wide
  // apps for company. Wider apps hide it.
  const w0 = SEQ.frames[0].img.naturalWidth;
  const v2b = $('seqv2');
  if (v2b) v2b.hidden = (w0 !== 64);
  document.querySelectorAll('#seqbezels canvas').forEach(cv => {
    const isv2 = cv.hasAttribute('data-v2');
    if (isv2 && w0 !== 64) return;
    const seq = seqList(isv2);
    if (!seq.length) return;
    seqDrawPanel(cv, seq, seq.reduce((s, f) => s + f.w, 0));
  });
  const ov = $('seqoverlay');
  if (ov && ov.classList.contains('open')) {
    const big = $('seqbig');
    const seq = seqList(big.hasAttribute('data-v2'));
    if (seq.length) seqDrawPanel(big, seq, seq.reduce((s, f) => s + f.w, 0));
  }
}

function seqTick(t) {
  if (SEQ.playing && !SEQ.hidden && SEQ.frames.length) {
    if (SEQ.last !== null) {
      const dt = (t - SEQ.last) / 1000;
      SEQ.offset += dt * 42 * SEQ.mult;   // the Scroll panels move
      SEQ.flip += dt * SEQ.mult;          // the V2 dwell clock ticks
    }
    SEQ.last = t;
    seqDrawAll();
  } else { SEQ.last = null; }
  requestAnimationFrame(seqTick);
}

function seqEnlarge(cv) {
  const w = cv.getAttribute('data-w');
  const isv2 = cv.hasAttribute('data-v2');
  const big = $('seqbig');
  big.setAttribute('data-w', w);
  if (isv2) big.setAttribute('data-v2', '1'); else big.removeAttribute('data-v2');
  const bs = isv2 ? SEQ.SB : SEQ.S;   // the V2 blows up: render it dense
  big.width = parseInt(w, 10) * bs;
  big.height = 32 * bs + 15 * bs;
  if (isv2) {
    big.style.width = 'min(46vw, 820px)';   // its own product, its own scale
  } else {
    // normalized on the Premier: every Scroll panel enlarges at the same LED scale
    const f = parseInt(w, 10) / 640;
    big.style.width = 'min(' + (94 * f) + 'vw, ' + Math.round(1700 * f) + 'px)';
  }
  $('seqotitle').textContent = isv2 ? 'V2 · 64' : 'SCROLL · ' +
    (w === '192' ? 'STUDIO 192' : w === '384' ? 'PRO 384' : 'PREMIER 640');
  $('seqoverlay').classList.add('open');
  seqDrawAll();
}

document.addEventListener('DOMContentLoaded', () => {
  const sc = $('seqcard');
  if (!sc) return;
  $('seqhide').addEventListener('click', () => {
    SEQ.hidden = !SEQ.hidden;
    $('seqbezels').hidden = SEQ.hidden;
    document.querySelector('#seqcard .seqctl').hidden = SEQ.hidden;
    $('seqhide').textContent = SEQ.hidden ? 'Show' : 'Hide';
  });
  const seg = $('seqspeed');
  seg.querySelectorAll('button').forEach(b => b.addEventListener('click', () => {
    seg.querySelectorAll('button').forEach(x => x.classList.remove('on'));
    b.classList.add('on');
    SEQ.mult = parseFloat(b.getAttribute('data-mult'));
  }));
  $('seqplay').addEventListener('click', () => {
    SEQ.playing = !SEQ.playing;
    $('seqplay').textContent = SEQ.playing ? 'Pause' : 'Play';
    if (!SEQ.playing) seqDrawAll();
  });
  if (!SEQ.playing) $('seqplay').textContent = 'Play';
  $('seqnb').addEventListener('change', e => { SEQ.useNb = !e.target.checked; seqDrawAll(); });
  $('seqseams').addEventListener('change', e => { SEQ.seams = e.target.checked; seqDrawAll(); });
  $('seqoverlay').addEventListener('click', e => {
    if (e.target === $('seqoverlay')) $('seqoverlay').classList.remove('open');
  });
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape') $('seqoverlay').classList.remove('open');
  });
});
"""


# ============================================================================
# The page itself.
# ============================================================================
_HTML = """<!doctype html><html><head><meta charset="utf-8">
<title>Glance Dev Studio</title><style>__CSS__</style></head><body>

<header>
  <span class="brand"><span class="dot"></span> Glance Dev Studio</span>
  <span class="modesw"><a class="on">Apps</a><a href="gif/" title="Make an animated GIF for your Glance">GIFs</a></span>
  <label class="applbl">App
    <span class="appwrap">
      <input id="appsel" placeholder="Search apps&hellip;" autocomplete="off"
             title="Type to search your apps, or pick one from the list">
      <div class="appmenu" id="appmenu" role="listbox" hidden></div>
    </span>
  </label>
  <button class="ghost" id="newbtn"
          title="Start a brand-new app from a working example">+ Create New App</button>
  <button class="ghost danger" id="delbtn"
          title="Permanently delete the current app from apps/">Delete app</button>
  <span class="spacer"></span>
  <span class="status" id="status">Ready</span>
  <button class="ghost" id="validate"
          title="Check that every page of your app draws with no errors">Validate</button>
  <button class="ghost" id="mergebtn"
          title="Check your app, then open a pull request to submit it (the Glance team reviews and merges)">Validate &amp; Submit</button>
</header>

<main id="mainpane">
  <!-- LEFT: your code -->
  <section class="left">
    <div class="pane-head">
      <div class="tabs">
        <div class="tab active" data-f="app.star">app.star<span class="sub">the drawing</span></div>
        <div class="tab" data-f="manifest.yaml">manifest.yaml<span class="sub">the settings</span></div>
        <div class="tab" data-f="app.py" id="tab-py" hidden>app.py<span class="sub">python code</span></div>
      </div>
      <span class="spacer"></span>
      <button class="accent" id="save"
              title="Save your changes and redraw the preview">Save &amp; Render<kbd>Ctrl+S</kbd></button>
    </div>
    <div class="edbar">
      <span class="tbxwrap">
        <button class="ghost" id="tbxbtn"
                title="Browse fonts and drawing helpers, click one to add it to your code"><svg width="11" height="11" viewBox="0 0 12 12" aria-hidden="true"><path fill="currentColor" d="M0 0h5v5H0zM7 0h5v5H7zM0 7h5v5H0zM7 7h5v5H7z"/></svg>Toolbox<kbd>Ctrl+B</kbd></button>
        <div class="coach" id="tbxcoach" hidden>
          <b>Add things without typing code.</b>
          The Toolbox shows every font, chart, and shape with a picture. Click one and Studio
          drops the code in for you.
          <div class="coach-btns">
            <button class="accent small" id="tbxcoachok">Show me</button>
            <button class="ghost small" id="tbxcoachno">Got it</button>
          </div>
        </div>
      </span>
      <label class="toggle" title="Suggest helpers, fonts, colors, and settings as you type, turn it off any time"><input type="checkbox" id="actoggle"> Autocomplete</label>
      <span class="edbar-hint">Fonts, charts, and shapes, click to add them.</span>
      <span class="spacer"></span>
      <button class="ghost" id="sprbtn" title="Draw pixel art on a grid, Studio writes the code">Pixel art</button>
      <button class="ghost" id="reload"
              title="Re-read the files from your computer, use this if you changed them in another program">Reload</button>
    </div>
    <div class="banner" id="banner" hidden></div>
    <div class="edwrap">
      <pre id="edhl" aria-hidden="true"></pre>
      <textarea id="ed" spellcheck="false" autocomplete="off" autocapitalize="off"></textarea>
      <div id="acmenu" class="acmenu" role="listbox" hidden></div>
    </div>
    <div class="pane-foot" id="edfoot">These are the real files on your computer, edit them here or in any other program.</div>
  </section>

  <!-- RIGHT: the live preview -->
  <section class="right">
    <div class="pane-head rhead">
      <span class="ptitle">Live preview</span>
      <label class="toggle" title="Draw a faint line around every pixel">
        <input type="checkbox" id="grid" checked> Pixel grid</label>
      <label class="toggle" title="See what your app shows at a different date and time, great for clocks and countdowns">
        Time travel <input type="datetime-local" id="nowfld"></label>
      <button class="ghost small" id="nowclear" title="Back to right now">Now</button>
      <button class="ghost small" id="placebtn"
              title="Drop a PNG on the panel and drag it into place">Place image</button>
      <button class="ghost small" id="pngbtn"
              title="Download the panel as a crisp PNG image">Save PNG</button>
      <span class="coords" id="coords"
            title="Point at the preview to see which pixel is under your mouse">x, y</span>
    </div>
    <div class="rbody">
      <div class="busy" id="busy" hidden><span class="sp"></span> Rendering&hellip;</div>
      <div id="panels"><p class="rhint">Rendering your preview&hellip;</p></div>
      <div class="addpagebar" id="addpagebar">
        <button class="ghost small" id="addpagebtn"
                title="Add another screen your app cycles through">+ Add page</button>
        <span class="addpagehint">A page is one screen. Glance cycles through them.</span>
      </div>
      <div class="card" id="seqcard">
        <div class="card-head">
          <span class="card-title">Preview your app in action</span>
          <button class="ghost small" id="seqhide">Hide</button>
        </div>
        <div class="card-hint">SCROLL is dynamic &mdash; your app plays in a moving sequence
          with other apps. Make sure the text stays readable as it scrolls (people watch from
          10&ndash;30 feet), that nothing merges with the apps before and after it, and judge
          it on the Studio panel: if it reads well there, it looks good on every size.</div>
        <div class="seqbezels" id="seqbezels">
          <div class="seqbezel" id="seqv2" hidden><canvas data-w="64" data-v2="1" style="width:10%"
            aria-label="V2 64 panel"></canvas><div class="seqplate">V2 &middot; 64</div></div>
          <div class="seqbezel"><canvas data-w="192" style="width:30%"
            aria-label="Studio 192 panel"></canvas><div class="seqplate">SCROLL &middot; STUDIO 192</div></div>
          <div class="seqbezel"><canvas data-w="384" style="width:60%"
            aria-label="Pro 384 panel"></canvas><div class="seqplate">SCROLL &middot; PRO 384</div></div>
          <div class="seqbezel"><canvas data-w="640" style="width:100%"
            aria-label="Premier 640 panel"></canvas><div class="seqplate">SCROLL &middot; PREMIER 640</div></div>
        </div>
        <div class="seqctl">
          <div class="seqseg" id="seqspeed">
            <button data-mult="0.25">&frac14;&times;</button>
            <button data-mult="0.5">&frac12;&times;</button>
            <button data-mult="1" class="on">1&times;</button>
            <button data-mult="2">2&times;</button>
          </div>
          <button class="ghost small" id="seqplay">Pause</button>
          <label class="toggle"><input type="checkbox" id="seqnb"> Hide neighboring apps</label>
          <label class="toggle"><input type="checkbox" id="seqseams"> Mark app seams</label>
        </div>
      </div>
      <div class="card" id="placecard" hidden>
        <div class="card-head">
          <span class="card-title">Place an image</span>
          <button class="ghost small" id="placeclose">Done</button>
        </div>
        <div class="card-hint">Drag an image on the panel to move it. Click one, then use the
          arrow keys to nudge it a pixel at a time (hold Shift for 8). Drag the green corner to
          resize. The code updates as you go.</div>
        <button class="ghost small" id="placeadd">+ Add an image</button>
        <div class="pngpicks" id="placepick" hidden></div>
      </div>
      <div class="card" id="inputscard" hidden>
        <div class="card-head">
          <span class="card-title">Your app&rsquo;s settings</span>
          <button class="ghost small" id="addinput" title="Add a setting without writing any YAML">+ Add setting</button>
        </div>
        <div class="card-hint">People fill these in when they add your app. Try different values, the preview updates as you type.</div>
        <div class="inputs" id="inputs" data-built="no"></div>
      </div>
      <div class="card" id="consolecard" hidden>
        <div class="card-title">Messages from your code</div>
        <div class="card-hint">Anything your code prints shows up here, plus details when you press Validate.</div>
        <pre id="console"></pre>
      </div>
    </div>
  </section>
</main>

<!-- Welcome screen: shown when Studio is launched without naming an app -->
<section class="lander" id="lander" hidden>
  <div class="landwrap">

    <div class="landcard landhero">
      <div class="herotext">
        <h1 class="landtitle">Welcome to<br><span class="hgreen">Glance Dev Studio</span></h1>
        <p class="landsub">Write an app, watch it draw on a live LED panel, and publish it to Glance.</p>
        <div class="landactions">
          <button class="accent" id="landnew">+ Create a new app</button>
          <a class="landquick" href="https://glance-led.dev/docs/getting-started/quickstart"
             target="_blank" rel="noopener">Read the quickstart &rarr;</a>
        </div>
      </div>

      <div class="herovis">
        <!-- Real app.star, and the panel beside it is the actual render of it. -->
        <div class="codewin">
          <div class="winbar">
            <span class="tl r"></span><span class="tl y"></span><span class="tl g"></span>
            <span class="wintab">app.star</span>
          </div>
<pre class="codebody"><span class="ln">1</span><span class="kw">def</span> <span class="fn">main</span>(c, ctx):
<span class="ln">2</span>    c.<span class="fn">clear</span>()
<span class="ln">3</span>    c.<span class="fn">text</span>(<span class="st">"HELLO WORLD!"</span>, <span class="nm">10</span>, <span class="nm">10</span>,
<span class="ln">4</span>           <span class="pa">font=</span><span class="st">"8x12"</span>, <span class="pa">color=</span><span class="st">"green"</span>)</pre>
        </div>

        <div class="ledwin">
          <div class="winbar">
            <span class="leddot"></span>
            <span class="wintab">panel</span>
            <span class="winnote">128&times;32</span>
          </div>
          <div class="ledstage">
            <img class="ledimg" id="ledhero" src="__HELLO_PANEL__"
                 alt="An LED panel showing HELLO WORLD! in green pixel type">
          </div>
        </div>
      </div>
    </div>

    <div class="landcard">
      <div class="landhead">
        <span class="lh-ico" aria-hidden="true"><svg width="15" height="15" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M1.75 4.25V12.25a1 1 0 0 0 1 1h10.5a1 1 0 0 0 1-1V6.25a1 1 0 0 0-1-1H7.75l-1.5-2H2.75a1 1 0 0 0-1 1Z"/></svg></span>
        <span class="lh-title">Open an app</span>
        <span class="landcount" id="landcount"></span>
        <span class="spacer"></span>
        <label class="sortlbl">Sort by
          <select id="landsort">
            <option value="az">Name (A&ndash;Z)</option>
            <option value="za">Name (Z&ndash;A)</option>
            <option value="recent">Recently opened</option>
          </select>
        </label>
        <span class="viewtog">
          <button id="viewgrid" title="Grid view" aria-label="Grid view"><svg width="14" height="14" viewBox="0 0 16 16" fill="currentColor"><rect x="1.5" y="1.5" width="5.5" height="5.5" rx="1.2"/><rect x="9" y="1.5" width="5.5" height="5.5" rx="1.2"/><rect x="1.5" y="9" width="5.5" height="5.5" rx="1.2"/><rect x="9" y="9" width="5.5" height="5.5" rx="1.2"/></svg></button>
          <button id="viewlist" title="List view" aria-label="List view"><svg width="14" height="14" viewBox="0 0 16 16" fill="currentColor"><rect x="1.5" y="2.5" width="13" height="2.2" rx="1.1"/><rect x="1.5" y="6.9" width="13" height="2.2" rx="1.1"/><rect x="1.5" y="11.3" width="13" height="2.2" rx="1.1"/></svg></button>
        </span>
      </div>
      <div class="landapps" id="landapps"></div>
    </div>

    <div class="landcard">
      <div class="landhead">
        <span class="lh-ico" aria-hidden="true"><svg width="15" height="15" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M6 10 3 9.2l1.6-2.4a7.5 7.5 0 0 1 6.6-3.6l1.6.1.1 1.6a7.5 7.5 0 0 1-3.6 6.6L7.9 13 6 10Z"/><path d="M5.6 11.2 3.4 13.4"/></svg></span>
        <span class="lh-title">New here?</span>
      </div>
      <div class="landlinks">
        <a href="https://glance-led.dev/docs/getting-started/quickstart" target="_blank" rel="noopener">
          <span class="ltile"><svg width="17" height="17" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M6 10 3 9.2l1.6-2.4a7.5 7.5 0 0 1 6.6-3.6l1.6.1.1 1.6a7.5 7.5 0 0 1-3.6 6.6L7.9 13 6 10Z"/><path d="M5.6 11.2 3.4 13.4"/></svg></span>
          <span class="ltxt"><b>Quickstart</b><span>Install it, run it, get your first render.</span></span>
          <span class="lchev"><svg width="14" height="14" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m6 3.5 5 4.5-5 4.5"/></svg></span></a>
        <a href="https://glance-led.dev/docs/guides/your-first-app" target="_blank" rel="noopener">
          <span class="ltile"><svg width="17" height="17" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><path d="m5.5 5.5-3 2.5 3 2.5M10.5 5.5l3 2.5-3 2.5"/></svg></span>
          <span class="ltxt"><b>Your first app</b><span>Build a real app one step at a time.</span></span>
          <span class="lchev"><svg width="14" height="14" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m6 3.5 5 4.5-5 4.5"/></svg></span></a>
        <a href="https://glance-led.dev/docs/reference/drawing-api" target="_blank" rel="noopener">
          <span class="ltile"><svg width="17" height="17" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M12.5 2.2a1.7 1.7 0 0 1 1.3 2.9l-5.4 5.4-2.4.7.7-2.4 5.4-5.4c.1-.1.3-.2.4-.2Z"/><path d="M6 12.2c0 1.2-1 2.1-2.2 2.1-.7 0-1.4-.2-1.8-.5.6-.2.9-.8.9-1.6 0-1.2 1-2.1 2.1-2.1"/></svg></span>
          <span class="ltxt"><b>Drawing API</b><span>Every <code>c.*</code> call you draw with.</span></span>
          <span class="lchev"><svg width="14" height="14" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m6 3.5 5 4.5-5 4.5"/></svg></span></a>
        <a href="https://glance-led.dev/docs/guides" target="_blank" rel="noopener">
          <span class="ltile"><svg width="17" height="17" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M8 4.2C6.9 3.3 5.5 2.9 3.5 2.9a1 1 0 0 0-1 1v7.6a1 1 0 0 0 1 1c2 0 3.4.4 4.5 1.3 1.1-.9 2.5-1.3 4.5-1.3a1 1 0 0 0 1-1V3.9a1 1 0 0 0-1-1c-2 0-3.4.4-4.5 1.3Zm0 0v9.6"/></svg></span>
          <span class="ltxt"><b>All the guides</b><span>Images, pages, settings, time, publishing.</span></span>
          <span class="lchev"><svg width="14" height="14" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m6 3.5 5 4.5-5 4.5"/></svg></span></a>
      </div>
    </div>

  </div>
</section>

<!-- Create-New-App dialog -->
<div class="overlay" id="newmodal" hidden>
  <div class="modal">
    <h2>Create a new app</h2>
    <p>Studio copies a working template app into a new folder, so you start from
       something that already runs, never a blank page. Set it up below, then edit it.</p>
    <label class="mlabel" for="newname">App name</label>
    <input id="newname" placeholder="e.g. My Weather" maxlength="60">
    <div class="slug" id="newslug"></div>
    <label class="mlabel" for="newwidth">Panel width</label>
    <select id="newwidth" class="mfull">
      <option value="64">64 x 32 (one panel)</option>
      <option value="128" selected>128 x 32 (two panels)</option>
      <option value="192">192 x 32 (three panels)</option>
      <option value="384">384 x 32 (six panels, the max)</option>
    </select>
    <label class="mlabel" for="newcat">Category</label>
    <select id="newcat" class="mfull">
      <option>Lifestyle</option><option>Sports</option><option>Finance</option>
      <option>Weather</option><option>Time</option><option>News</option>
      <option>Entertainment</option><option>Science</option><option>Fun</option>
      <option>Other</option>
    </select>
    <label class="mlabel" for="newrefresh">Refresh every</label>
    <select id="newrefresh" class="mfull">
      <option value="60">1 minute</option>
      <option value="300" selected>5 minutes</option>
      <option value="900">15 minutes</option>
      <option value="1800">30 minutes</option>
      <option value="3600">1 hour</option>
      <option value="21600">6 hours</option>
      <option value="86400">1 day</option>
    </select>
    <div class="mhint">How often Glance fetches fresh data and redraws your app. You can
       change this any time in <code>manifest.yaml</code> (the <code>refresh:</code> line).</div>
    <label class="mlabel">Settings to start with</label>
    <div class="mhint">Pick a type for each. You can add more, or fine-tune them, later.</div>
    <div class="newsettings" id="newsettings"></div>
    <button class="ghost small" id="newaddsetting" type="button">+ Add a setting</button>
    <div class="mErr" id="newerr"></div>
    <div class="modal-btns">
      <button class="ghost" id="newcancel">Cancel</button>
      <button class="accent" id="newok">Create app</button>
    </div>
  </div>
</div>

<!-- Add-page dialog -->
<div class="overlay" id="pagemodal" hidden>
  <div class="modal">
    <h2>Add a page</h2>
    <p>A page is one screen your app shows, and Glance cycles through them. Studio adds it
       to your <code>manifest.yaml</code> and writes a matching <code>def</code> in your
       code, so the new page draws right away, ready for you to edit.</p>
    <label class="mlabel" for="pagename">Page name</label>
    <input id="pagename" placeholder="e.g. scores" maxlength="40">
    <div class="slug" id="pageslug"></div>
    <div class="mhint">Used as the page's function name in <code>app.star</code>, so stick to
       letters, numbers, and underscores.</div>
    <div class="mErr" id="pageerr"></div>
    <div class="modal-btns">
      <button class="ghost" id="pagecancel">Cancel</button>
      <button class="accent" id="pageok">Add page</button>
    </div>
  </div>
</div>

<!-- Remove-page confirm dialog -->
<div class="overlay" id="pagedelmodal" hidden>
  <div class="modal">
    <h2>Remove the “<span id="pagedelname">page</span>” page?</h2>
    <p>This deletes the <code id="pagedelname2">page</code> entry from
       <code>manifest.yaml</code> and its <code>def</code> function from <code>app.star</code>.
       You can still undo it in the editor (Ctrl+Z) or with git.</p>
    <div class="mErr" id="pagedelerr"></div>
    <div class="modal-btns">
      <button class="ghost" id="pagedelcancel">Cancel</button>
      <button class="ghost danger" id="pagedelok">Remove page</button>
    </div>
  </div>
</div>

<!-- Add-setting dialog -->
<div class="overlay" id="inputmodal" hidden>
  <div class="modal">
    <h2>Add a setting</h2>
    <p>Choose the kind of control people see. Studio writes the YAML into your
       manifest.yaml, no typing required.</p>
    <label class="mlabel" for="inkey">Name (used in your code)</label>
    <input id="inkey" placeholder="e.g. zip" maxlength="40">
    <label class="mlabel" for="inlabel">Label people see</label>
    <input id="inlabel" placeholder="e.g. Zip code" maxlength="60">
    <label class="mlabel" for="intype">Type of control</label>
    <select id="intype" class="mfull">
      <option value="free-text">Text box</option>
      <option value="number">Number</option>
      <option value="dropdown">Dropdown (pick one)</option>
      <option value="selection">Multi-select (pick many)</option>
      <option value="checkbox">Checkbox (on / off)</option>
      <option value="date">Date</option>
      <option value="date-past">Date (past only)</option>
      <option value="color">Color</option>
      <option value="api-key">API key</option>
    </select>
    <div id="inchoicewrap" hidden>
      <label class="mlabel" for="inchoices">Choices (comma separated)</label>
      <input id="inchoices" placeholder="e.g. red, green, blue">
    </div>
    <label class="mlabel" for="indefault">Default value (optional)</label>
    <input id="indefault" placeholder="optional">
    <div class="mErr" id="inerr"></div>
    <div class="modal-btns">
      <button class="ghost" id="incancel">Cancel</button>
      <button class="accent" id="inok">Add setting</button>
    </div>
  </div>
</div>

<!-- Toolbox: font browser + drawing-helper inventory -->
<div class="overlay" id="tbxmodal" hidden>
  <div class="modal tbx">
    <div class="tbx-head">
      <span class="tbx-title">Toolbox</span>
      <div class="tbx-tabs">
        <button class="tbx-tab active" data-tab="insert">Insert</button>
        <button class="tbx-tab" data-tab="icons">Icons</button>
        <button class="tbx-tab" data-tab="fonts">Fonts</button>
      </div>
      <span class="spacer"></span>
      <a class="tbxdocs" href="https://glance-led.dev" target="_blank" rel="noopener">Dev docs &#8599;</a>
      <button class="ghost small" id="tbxclose">Close</button>
    </div>
    <div class="tbx-body" id="tbxbody"><div class="tbx-loading">Loading the toolbox&hellip;</div></div>
    <div class="tbx-foot" id="tbxfoot">Hover a tile to see the code it adds. Click to drop it in at your cursor.</div>
  </div>
</div>

<div class="overlay" id="sprmodal" hidden>
  <div class="modal spr">
    <h2>Pixel art</h2>
    <p class="sprsub">Click or drag to paint. Click a filled pixel with the same color to erase it. Studio writes the code into your app.</p>
    <div class="spr-toolbar">
      <label class="mlabel">Grid
        <select id="sprsize">
          <option value="8x8">8 x 8</option>
          <option value="16x8">16 x 8</option>
          <option value="16x16" selected>16 x 16</option>
          <option value="24x16">24 x 16</option>
          <option value="32x16">32 x 16</option>
          <option value="32x32">32 x 32</option>
        </select></label>
      <div class="spr-pal" id="sprpal"></div>
      <button class="ghost small" id="sprclear" type="button">Clear</button>
    </div>
    <canvas id="sprcanvas" width="320" height="320"></canvas>
    <div class="mErr" id="sprerr"></div>
    <div class="modal-btns">
      <button class="ghost" id="sprcancel" type="button">Cancel</button>
      <button class="accent" id="sprok" type="button">Insert code</button>
    </div>
  </div>
</div>

<!-- Validate result: an LED-pixel check or X that draws itself, pixel by pixel -->
<div class="vpop" id="vresult" hidden>
  <button class="vclose" id="vclose" type="button" title="Dismiss" aria-label="Dismiss">&#10005;</button>
  <div class="vicon">
    <span class="vmark" id="vcheck"><i class="ck"></i></span>
    <span class="vmark" id="vcross" hidden><i class="x1"></i><i class="x2"></i></span>
  </div>
  <div class="vhead" id="vhead">Looks good</div>
  <div class="vsub" id="vsub"></div>
</div>

<!-- Validate & Submit: explain what publishing does, get the OK, then do it -->
<div class="overlay" id="submitmodal" hidden>
  <div class="modal">
    <h2>Publish your app</h2>
    <p>You don't need to know git or how to fork, Studio does it all for you with the
       GitHub sign-in you already use. Here's what happens when you click Publish:</p>
    <ol class="pubsteps">
      <li>Make sure you have your own <b>fork</b> (your personal copy of the app catalog on
          GitHub), and <b>create one for you</b> if you don't have it yet.</li>
      <li>Commit <b id="pubslug">your app</b> and push it to your fork on its own branch.</li>
      <li>Open a <b>pull request</b> to add it to the app catalog.</li>
    </ol>
    <p class="pubnote">Nothing is merged automatically, the Glance team reviews every app.
       Your other files aren't touched, and you can publish more apps the same way with no
       re-setup.</p>
    <label class="pubagree"><input type="checkbox" id="submitagree">
      <span>I understand Studio will create a fork if needed and run these git and GitHub
      actions for me.</span></label>
    <div class="pubprogress" id="pubprogress" hidden></div>
    <div class="mErr" id="submiterr"></div>
    <div class="modal-btns">
      <button class="ghost" id="submitcancel" type="button">Cancel</button>
      <button class="accent" id="submitgo" type="button" disabled>Publish</button>
    </div>
  </div>
</div>

<!-- Delete-app confirmation: a checkbox the user must tick, then it removes the folder -->
<div class="overlay" id="delmodal" hidden>
  <div class="modal">
    <h2>Delete this app?</h2>
    <p>This permanently removes <b id="delname">this app</b> and its whole folder from
       <code>apps/</code>, its code, images, and previews. This can't be undone.</p>
    <label class="pubagree"><input type="checkbox" id="delagree">
      <span>Yes, permanently delete <b id="delname2">this app</b> from apps/.</span></label>
    <div class="mErr" id="delerr"></div>
    <div class="modal-btns">
      <button class="ghost" id="delcancel" type="button">Cancel</button>
      <button class="accent danger" id="delok" type="button" disabled>Delete app</button>
    </div>
  </div>
</div>

<!-- Confirm before importing a dropped image file -->
<div class="overlay" id="importmodal" hidden>
  <div class="modal">
    <h2>Import this image?</h2>
    <p>Studio will copy <b id="importname">this image</b> into this app's <code>assets/</code>
       folder and add a line to draw it. Only import images you meant to add to your app.</p>
    <img id="importpreview" class="importprev" alt="Dropped image preview" hidden>
    <div class="modal-btns">
      <button class="ghost" id="importcancel" type="button">Cancel</button>
      <button class="accent" id="importok" type="button">Import image</button>
    </div>
  </div>
</div>

<!-- Sequence preview, enlarged: one panel full-screen -->
<div id="seqoverlay" role="dialog" aria-modal="true" aria-label="Enlarged panel view">
  <div class="seqotitle" id="seqotitle">SCROLL &middot; STUDIO 192</div>
  <canvas id="seqbig"></canvas>
  <div class="card-hint">esc or click outside to close</div>
</div>

<!-- Debug log: failed Studio requests, for pasting into a bug report -->
<button id="dbgbtn" type="button"
        title="Recent request failures. Copy the log when reporting a problem.">
  Debug<span class="dbg-count" id="dbgcount" hidden>0</span>
</button>
<aside class="dbgpanel" id="dbgpanel" hidden>
  <div class="dbg-head">
    <span class="dbg-title">Debug log</span>
    <span class="dbg-hint">Failed requests, newest first</span>
    <span class="spacer"></span>
    <button class="ghost small" id="dbgcopy" type="button"
            title="Copy the whole log so you can paste it into a report">Copy log</button>
    <button class="ghost small" id="dbgclear" type="button">Clear</button>
    <button class="ghost small" id="dbgclose" type="button" aria-label="Close">&#10005;</button>
  </div>
  <div class="dbg-list" id="dbglist"></div>
</aside>

<script>__JS__</script>
</body></html>"""


def studio_html(app_dir: Path) -> str:
    """The single-page Studio UI (the app name only seeds the title)."""
    page = (_HTML.replace("__CSS__", _CSS).replace("__JS__", _JS)
                 .replace("__HELLO_PANEL__", _HELLO_PANEL))
    return page.replace("<title>Glance Dev Studio</title>",
                        f"<title>{html.escape(app_dir.name)}, Glance Dev Studio</title>")


# ============================================================================
# Flask server.
# ============================================================================
def create_server(app_dir: Path):
    from flask import Flask, Response, jsonify, request

    app_dir = Path(app_dir).resolve()

    def _looks_like_app(p):
        return ((p / "manifest.yaml").exists() or (p / "app.star").exists()
                or (p / "app.py").exists())

    def _find_apps_root(d):
        # New apps must always land in the project's apps/ folder, no matter where
        # Studio was launched from. Checked most-confident first.
        if d.name == "apps":
            return d                         # launched on the apps/ folder itself
        if d.parent.name == "apps":
            return d.parent                  # normal: launched on apps/<name>
        for p in [d] + list(d.parents):
            if (p / "apps").is_dir():
                return p / "apps"            # launched on the project root
            if p.name == "apps":
                return p
        return d.parent                      # last resort

    base = _find_apps_root(app_dir)  # the apps/ folder, for the picker + Create New App

    # Did the user name an app, or just launch Studio in the project? A real app always
    # lives directly inside apps/, so anything else (the project root, which is what the
    # double-click launchers use, or the gdn package folder, which has its own app.py)
    # means "no app chosen".
    picked_an_app = app_dir.parent == base and _looks_like_app(app_dir)

    # With no app chosen the front end opens on the welcome screen. The server still
    # needs *some* app behind it, so requests that arrive without ?app= have something
    # to read: fall back to the first real app in apps/, and never try to render the SDK
    # itself as if it were an app.
    if not picked_an_app and base.is_dir():
        here = sorted(p for p in base.iterdir() if p.is_dir() and _looks_like_app(p))
        if here:
            app_dir = here[0]

    def _list_apps():
        """Every sibling folder that looks like an app (has a manifest or code)."""
        try:
            names = {p.name for p in base.iterdir()
                     if (p / "manifest.yaml").exists() or (p / "app.star").exists()
                     or (p / "app.py").exists()}
            names.add(app_dir.name)
            return sorted(names)
        except Exception:  # noqa: BLE001
            return [app_dir.name]

    def _resolve():
        """The app the request targets: ?app=<name> if it's a valid sibling, else the
        one the Studio was launched on. Never escapes the apps/ folder."""
        name = request.args.get("app")
        if name:
            cand = (base / name).resolve()
            if cand.parent == base and cand.is_dir():
                return cand
        return app_dir

    def _starter_dir():
        """The template that `gdn new` scaffolds from (the Starlark example)."""
        from .cli import TEMPLATES
        return TEMPLATES / "example-star"

    server = Flask("gdn.studio")

    @server.after_request
    def _no_cache(resp):
        # This is a local dev tool that gets restarted with new code often. Never let
        # the browser serve a stale page/script, or a restart silently runs old JS.
        resp.headers["Cache-Control"] = "no-store, must-revalidate"
        resp.headers["Pragma"] = "no-cache"
        resp.headers["X-GDN-Studio"] = "1"     # so the client can tell a real 500 from a wrong-port page
        return resp

    @server.errorhandler(Exception)
    def _json_errors(e):
        # The UI always expects JSON. This is a local dev tool, so returning the real
        # exception text + traceback is a feature (the browser Debug log shows it verbatim),
        # not a leak. An HTML 500 page would only reach the front end as a parse failure.
        import traceback
        from werkzeug.exceptions import HTTPException
        if isinstance(e, HTTPException):
            return jsonify({"ok": False, "error": f"{e.code} {e.name}: {e.description}",
                            "where": request.path}), e.code
        return jsonify({"ok": False, "error": f"{type(e).__name__}: {e}",
                        "where": request.path, "detail": traceback.format_exc()[-4000:]}), 500

    # ---- the page -----------------------------------------------------
    @server.get("/")
    def index():
        # _resolve() so a ?app= deep link gets that app's name in the tab, not the one
        # Studio happened to start on. The front end keeps it in step after that.
        return studio_html(_resolve())

    # ---- app browsing + files ------------------------------------------
    @server.get("/apps")
    def apps():
        return jsonify({"apps": _list_apps(), "current": app_dir.name,
                        # No app was named on the command line, so open on the welcome
                        # screen rather than dropping the user into an arbitrary app.
                        "landing": not picked_an_app})

    @server.get("/files")
    def get_files():
        d = _resolve()
        contents, absent = {}, []
        for f in EDITABLE:
            if (d / f).exists():
                contents[f] = (d / f).read_text(encoding="utf-8")
            else:
                contents[f] = ""
                absent.append(f)
        return jsonify({"app": d.name, "files": contents, "missing": absent})

    @server.get("/mtime")
    def files_mtime():
        """Latest change-time of the editable files, so the browser can auto-reload
        when you edit them in another program."""
        d = _resolve()
        latest = 0.0
        for f in EDITABLE:
            try:
                latest = max(latest, (d / f).stat().st_mtime)
            except OSError:
                pass
        return jsonify({"mtime": latest})

    @server.post("/files")
    def save_files():
        d = _resolve()
        data = request.get_json(force=True, silent=True) or {}
        # Safety net against cross-app writes: never let one app's manifest be
        # saved into a different app's folder. If the incoming manifest carries
        # the id of another existing app, refuse. (This is what clobbered the
        # message app with countdown when duplicate Studios got confused.)
        man = data.get("manifest.yaml")
        if isinstance(man, str):
            mm = re.search(r'(?m)^id:[ \t]*([A-Za-z0-9_-]+)', man)
            incoming = mm.group(1) if mm else None
            if incoming and incoming != d.name and base.is_dir():
                others = {p.name for p in base.iterdir() if p.is_dir()}
                if incoming in others:
                    return jsonify({"ok": False, "error": (
                        f"That looks like the \"{incoming}\" app's manifest, not \"{d.name}\". "
                        f"Refusing to save it into the {d.name} folder. "
                        f"Re-select {d.name} in the app list, then save.")})
        try:
            for fname in EDITABLE:
                if fname in data and isinstance(data[fname], str):
                    # writes restricted to the whitelisted names in the app folder
                    (d / fname).write_text(data[fname], encoding="utf-8")
            return jsonify({"ok": True, "error": None})
        except Exception as e:  # noqa: BLE001
            return jsonify({"ok": False, "error": str(e)})

    # ---- image placement tool ------------------------------------------
    @server.get("/pngs")
    def pngs():
        """List the PNG files an app can draw (its assets/ folder, then its root),
        for the Place-image picker."""
        d = _resolve()
        found = []
        for folder in (d / "assets", d):
            if folder.is_dir():
                for p in sorted(folder.glob("*.png")):
                    if p.name not in found:
                        found.append(p.name)
        return jsonify({"pngs": found})

    @server.get("/asset")
    def asset():
        """Serve one PNG from an app's folder, for the draggable placement overlay.
        Only a bare filename is honored, so a request can't escape the app folder."""
        d = _resolve()
        name = Path(request.args.get("file", "")).name   # basename only, no traversal
        if not name.lower().endswith(".png"):
            return ("not a png", 404)
        for folder in (d / "assets", d):
            f = folder / name
            if f.is_file():
                return Response(f.read_bytes(), mimetype="image/png")
        return ("not found", 404)

    @server.post("/upload-image")
    def upload_image():
        """Save a dropped PNG into the app's assets/ folder, downscaled to fit the panel."""
        from PIL import Image
        import io
        d = _resolve()
        f = request.files.get("file")
        if f is None:
            return jsonify({"ok": False, "error": "No file arrived."})
        raw = f.read(8 * 1024 * 1024 + 1)                       # hard cap: 8 MB
        if len(raw) > 8 * 1024 * 1024:
            return jsonify({"ok": False, "error": "That image is over 8 MB. Use a smaller file."})
        try:
            im = Image.open(io.BytesIO(raw)); im.load()
        except Exception:  # noqa: BLE001
            return jsonify({"ok": False, "error": "That file isn't an image Studio can read."})
        if im.format != "PNG":
            return jsonify({"ok": False, "error": f"That's a {im.format or 'non-PNG'} file. "
                            "Panels use PNGs, re-export it as .png and drop it again."})
        stem = Path(f.filename or "image").stem
        name = re.sub(r"-{2,}", "-", re.sub(r"[^a-z0-9._-]+", "-", stem.lower())).strip("-.") or "image"
        from .runner import load_manifest
        try:
            m = load_manifest(d)
        except Exception:  # noqa: BLE001
            m = {}
        pw, ph = int(m.get("width", 192) or 192), int(m.get("height", 32) or 32)
        resized = False
        if im.width > pw or im.height > ph:                    # never bigger than the panel
            k = min(pw / im.width, ph / im.height)
            im = im.convert("RGBA").resize((max(1, round(im.width * k)),
                                            max(1, round(im.height * k))), Image.LANCZOS)
            resized = True
        folder = d / "assets"; folder.mkdir(exist_ok=True)
        final, n = f"{name}.png", 2
        while (folder / final).exists() or (d / final).exists():   # never overwrite; suffix instead
            final = f"{name}-{n}.png"; n += 1
        if resized:
            im.save(folder / final)
        else:
            (folder / final).write_bytes(raw)                  # keep original bytes if untouched
        return jsonify({"ok": True, "name": final, "w": im.width, "h": im.height, "resized": resized})

    @server.get("/toolbox.json")
    def toolbox():
        """The font browser + drawing-helper inventory, each with a rendered preview."""
        return jsonify(_toolbox_payload())

    # ---- Create New App -------------------------------------------------
    @server.post("/new")
    def new_app():
        """Scaffold apps/<slug>/ tailored to the Create New App dialog: the
        chosen panel width, category, and number of starter settings."""
        from .cli import _slugify
        data = request.get_json(force=True, silent=True) or {}
        name = str(data.get("name", "")).strip()
        if not name:
            return jsonify({"ok": False, "error": "Give your app a name first."})
        slug = _slugify(name)
        dest = base / slug
        # dest.iterdir() raises if a stray *file* named apps/<slug> exists, so test
        # is_file() first, otherwise the create dialog would 500 with no message.
        if dest.exists() and (dest.is_file() or any(dest.iterdir())):
            return jsonify({"ok": False,
                            "error": f'There is already an app called "{slug}", pick another name.'})
        try:
            width = int(data.get("width") or 128)
            width = 128 if (width < 1 or width > 384) else width
            category = str(data.get("category") or "Other").strip() or "Other"
            try:
                refresh = int(data.get("refresh") or 300)
            except (TypeError, ValueError):
                refresh = 300
            refresh = 60 if refresh < 60 else (86400 if refresh > 86400 else refresh)
            raw = data.get("settings")
            if isinstance(raw, list):
                specs = [s for s in raw if isinstance(s, dict)][:8]
            elif isinstance(raw, bool):
                specs = []
            elif isinstance(raw, int):            # legacy: a plain count of text settings
                specs = [{"type": "free-text"} for _ in range(max(0, min(8, raw)))]
            else:
                specs = []
            _scaffold_new_app(dest, slug, name, width, category, specs, refresh=refresh)
            return jsonify({"ok": True, "app": slug})
        except Exception as e:  # noqa: BLE001
            return jsonify({"ok": False, "error": f"Couldn't create the app: {e}"})

    @server.post("/delete-app")
    def delete_app():
        """Permanently delete an app folder from apps/. The browser dialog confirms first
        (a checkbox the user must tick), and this refuses anything outside apps/."""
        import shutil
        name = request.args.get("app") or (request.get_json(silent=True) or {}).get("app")
        if not name:
            return jsonify({"ok": False, "error": "No app was specified to delete."})
        cand = (base / name).resolve()
        if cand.parent != base.resolve() or not cand.is_dir():
            return jsonify({"ok": False, "error": "That app isn't inside the apps/ folder."})
        others = [a for a in _list_apps() if a != cand.name]
        if not others:
            return jsonify({"ok": False,
                            "error": "This is your only app. Create another before deleting this one."})
        try:
            shutil.rmtree(cand)
        except Exception as e:  # noqa: BLE001
            return jsonify({"ok": False, "error": f"Couldn't delete the folder: {e}"})
        return jsonify({"ok": True, "deleted": cand.name, "apps": others, "next": others[0]})

    @server.post("/starter")
    def starter_file():
        """Write one starter file (manifest.yaml or app.star) into an app that's
        missing it, the one-click fix behind the editor banner."""
        from .cli import _personalize
        d = _resolve()
        data = request.get_json(force=True, silent=True) or {}
        fname = str(data.get("file", ""))
        if fname not in REQUIRED:
            return jsonify({"ok": False, "error": f"Can't create {fname!r} here."})
        if (d / fname).exists():
            return jsonify({"ok": False, "error": f"{fname} already exists."})
        try:
            src = _starter_dir() / fname
            (d / fname).write_text(src.read_text(encoding="utf-8"), encoding="utf-8")
            if fname == "manifest.yaml":
                _personalize(d)  # name the manifest after this folder, not the template
            return jsonify({"ok": True})
        except Exception as e:  # noqa: BLE001
            return jsonify({"ok": False, "error": str(e)})

    # ---- rendering + checking -------------------------------------------
    @server.get("/neighbors.json")
    def neighbors():
        """Stock neighbor frames for the sequence preview: the app that plays
        before yours and the one after, shipped with the SDK."""
        import base64 as _b64
        out = {}
        d = Path(__file__).resolve().parent / "data" / "sequence"
        for k, fn in (("prev", "prev.png"), ("next", "next.png"),
                      ("prev64", "prev64.png"), ("next64", "next64.png")):
            p = d / fn
            if p.exists():
                out[k] = ("data:image/png;base64,"
                          + _b64.b64encode(p.read_bytes()).decode("ascii"))
        return jsonify(out)

    @server.get("/frames.json")
    def frames():
        """Render every page of the app, the live preview polls this."""
        inputs = {k: v for k, v in request.args.items() if k not in ("app", "now")}
        now = request.args.get("now") or None
        try:
            return jsonify(render_frames(_resolve(), inputs, now=now))
        except Exception as e:  # noqa: BLE001
            # A broken manifest.yaml (bad YAML, non-numeric width) throws before the
            # renderer's own try/except. Return it as a normal error the UI can show,
            # never a 500 HTML page that the front end can't parse.
            return jsonify({"ok": False, "error": f"Couldn't read this app: {e}",
                            "app": None, "inputs": [], "pages": [], "logs": []})

    @server.post("/lint")
    def lint():
        """Parse-only syntax check of the (unsaved) app.star buffer. Never runs the app,
        it's the same starlark.parse the renderer does before eval, ~1ms, so it's safe to
        call on every typing pause. Returns the first syntax/indentation error, if any."""
        import starlark
        data = request.get_json(force=True, silent=True) or {}
        text = data.get("text")
        if data.get("file") != "app.star" or not isinstance(text, str) or not text.strip():
            return jsonify({"errors": []})
        try:
            starlark.parse("app.star", text)
            return jsonify({"errors": []})
        except Exception as e:  # noqa: BLE001  (starlark.StarlarkError on a bad parse)
            s = str(e)
            loc = re.search(r"-->\s*app\.star:(\d+):(\d+)", s)
            msg = next((ln[6:].strip() for ln in s.splitlines() if ln.startswith("error:")), "syntax error")
            msg = re.sub(r"^Parse error:\s*", "", msg)
            msg = re.sub(r",?\s*expected one of.*$", "", msg)
            line = int(loc.group(1)) if loc else 1
            col = int(loc.group(2)) if loc else 1
            if msg == "incorrect indentation" and col > 1:
                lines = text.splitlines()
                if line <= len(lines) and col > len(lines[line - 1]):
                    line += 1
            return jsonify({"errors": [{"line": line, "col": col, "msg": msg}]})

    def _check(d: Path) -> dict:
        """Full check: does every page draw, and does the linter like the files?
        Returns plain-language results for the status pill + console."""
        from .check import check_app
        problems, tips = [], []
        try:
            res = render_frames(d, {})
        except Exception as e:  # noqa: BLE001
            res = {"ok": False, "error": f"Couldn't read this app: {e}", "pages": []}
        if not res.get("ok"):
            problems.append(str(res.get("error")))
        lint_errors, lint_warns = check_app(d)
        problems.extend(lint_errors)
        tips.extend(lint_warns)
        if problems:
            return {"ok": False, "message": "Problem found, details below",
                    "problems": problems, "tips": tips}
        n = len(res.get("pages", []))
        msg = f"Looks good, {n} page{'' if n == 1 else 's'} draw{'s' if n == 1 else ''} cleanly"
        if tips:
            msg += f" ({len(tips)} tip{'' if len(tips) == 1 else 's'} below)"
        return {"ok": True, "message": msg, "problems": [], "tips": tips}

    @server.get("/validate")
    def validate():
        d = _resolve()
        result = _check(d)
        if result.get("ok"):
            # Refresh the app's catalog preview images so preview/ always matches the code.
            try:
                from .preview import write_previews
                write_previews(d)
            except Exception:  # noqa: BLE001
                pass           # never fail validation because a preview couldn't be saved
        return jsonify(result)

    @server.post("/submit")
    def submit():
        # Validate, then create a fork (if needed), push the app, and open a pull
        # request, all through the developer's GitHub sign-in. The git/GitHub work is
        # in gdn/submit.py; the browser modal takes their OK before this runs.
        from .submit import submit_via_fork, SubmitError
        d = _resolve()
        result = _check(d)
        if not result["ok"]:
            result["message"] = "Fix this first, details below"
            return jsonify(result)
        try:
            info = submit_via_fork(d)
        except SubmitError as e:
            msg = str(e)
            return jsonify({"ok": False, "message": msg.split("\n", 1)[0], "problems": [msg]})
        except Exception as e:  # noqa: BLE001
            return jsonify({"ok": False, "message": f"Couldn't publish: {e}"})
        try:
            webbrowser.open(info["pr_url"])
        except Exception:  # noqa: BLE001
            pass
        forked = "Created your fork, then " if info.get("created_fork") else ""
        return jsonify({"ok": True,
                        "pr_url": info["pr_url"], "fork": info["fork"], "branch": info["branch"],
                        "message": f"{forked}opened your pull request on {info['fork']}."})

    # GIFs live in the same Studio: the header's "Apps | GIFs" switch opens GIF Studio at
    # /gif/ (gdn/studio_gif.py), saving to the project's gifs/ folder next to apps/.
    try:
        from werkzeug.middleware.dispatcher import DispatcherMiddleware
        from .studio_gif import create_server as _gif_server, _find_gifs_root
        gif_app = _gif_server(_find_gifs_root(base.parent if base.name == "apps" else app_dir),
                              mounted=True)
        server.wsgi_app = DispatcherMiddleware(server.wsgi_app, {"/gif": gif_app.wsgi_app})

    except Exception:  # noqa: BLE001
        pass           # never let the GIF side stop the app Studio from starting

    return server


def serve(app_dir, host: str = "127.0.0.1", port: int = 8766, open_browser: bool = True):
    # Refuse to start a second copy on a port that's already serving. On Windows
    # two instances can share a port and route requests into a hung one, which
    # makes both appear frozen. Point the user at the running one instead.
    import socket
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as probe:
        probe.settimeout(0.3)
        if probe.connect_ex((host, port)) == 0:
            raise SystemExit(
                f"Glance Dev Studio already appears to be running at http://{host}:{port}/\n"
                "Open that in your browser, or stop the other one first (Ctrl+C in its\n"
                "terminal) and relaunch. Two copies on one port make both hang.")

    server = create_server(app_dir)
    url = f"http://{host}:{port}/"
    print(f"Glance Dev Studio: {url}   (Ctrl+C to stop)")
    if open_browser:
        try:
            webbrowser.open(url)
        except Exception:  # noqa: BLE001
            pass
    server.run(host=host, port=port, debug=False, use_reloader=False, threaded=True)
