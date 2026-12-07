# Cadence Feed & Poop — Glance Developer Network app, 64x32 (GLANCE Large box).
#
# Data comes from the huckleberry-bridge, NOT from Hubitat:
#   GET <bridgeurl>/cadence  (Authorization: Bearer <bridgetoken>)
#   -> {"child": "Cadence",
#       "last_bottle_feed": {"time_local": "2026-11-25T08:20:00-08:00",
#                            "ago_minutes": 135, "amount_ml": 150, ...},
#       "last_poop":        {"time_local": "2026-11-25T09:50:00-08:00",
#                            "ago_minutes": 45, ...}}
# The GDN host fetches the bridge directly on each refresh (300 s).
# Hubitat is not needed for this route.
# Ago is computed from ctx.now.unix at render time (not the bridge's
# ago_minutes), so it is accurate when the panel draws.
#
# Layout, icons and colors match the renders in the display Space
# exactly (extracted from the Connie pamphlet, Glance box):
# background #20242A, feed amber #FBBF24, poop sky #38BDF8.
#   y  2: bottle icon (1,2) + FED 2H15M AGO   (3x7, amber)
#   y 10: 8:20AM 150ML, centred               (4x5, amber)
#   y 17: poop icon (4,17) + POOP 45M AGO     (3x7, sky)
#   y 25: 9:50AM, centred                     (4x5, sky)
# No divider line — the Space renders have none.

AMBER = "#FBBF24"
SKY = "#38BDF8"
BG = "#20242A"

# Bottle icon, 5x7. P=pink teat, w=light-gray neck, W=white milk,
# S=light-blue bottle.
BOTTLE = """
..P..
.PPP.
wwwww
SWWWS
SWWWS
SWWWS
SSSSS
"""
BOTTLE_LEGEND = {"P": "#FDA4AF", "w": "#E8EDF2", "W": "#FFFFFF", "S": "#7DD3FC"}

# Poop icon, 7x7. B=brown, W=white eyes.
POOP = """
...B...
..BBB..
..BBB..
.BBBBB.
BBWBWBB
BBBBBBB
BBBBBBB
"""
POOP_LEGEND = {"B": "#C47B42", "W": "#FFFFFF"}
#
# Fonts are UPPERCASE ONLY. Frames are still images — no scrolling;
# the panel re-renders on the manifest's refresh timer.
# http.get returns a DICT read with subscripts: resp["status_code"],
# resp["json"] — never resp.status_code.

def _ago(minutes):
    """135 -> '2H15M', 45 -> '45M', 120 -> '2H', 1500 -> '1D1H', 2880 -> '2D'.

    24 hours or more uses days and hours, no minutes."""
    minutes = int(minutes)
    if minutes < 0:
        minutes = 0
    if minutes < 60:
        return str(minutes) + "M"
    if minutes < 1440:
        hours = minutes // 60
        rest = minutes % 60
        if rest == 0:
            return str(hours) + "H"
        return str(hours) + "H" + str(rest) + "M"
    days = minutes // 1440
    hours = (minutes % 1440) // 60
    if hours == 0:
        return str(days) + "D"
    return str(days) + "D" + str(hours) + "H"


def _ago_from_event(ctx, event):
    """Ago minutes computed from ctx.now at render time, so the number
    is accurate when the panel draws, not frozen at fetch time.
    event["time_unix"] is seconds since epoch (UTC); ctx.now.unix is
    the same clock. Falls back to the bridge's ago_minutes if
    time_unix is missing (older bridge revisions)."""
    t = event.get("time_unix")
    if t == None:
        return int(event.get("ago_minutes", 0))
    mins = (int(ctx.now.unix) - int(t)) // 60
    if mins < 0:
        mins = 0
    return mins


def _clock(time_local):
    """'2026-11-25T08:20:00-08:00' -> '8:20AM' (12-hour, uppercase)."""
    if time_local == None or len(time_local) < 16:
        return ""
    hour = int(time_local[11:13])
    minute = time_local[14:16]
    suffix = "AM"
    if hour >= 12:
        suffix = "PM"
    hour12 = hour % 12
    if hour12 == 0:
        hour12 = 12
    return str(hour12) + ":" + minute + suffix


def _amount(amount_ml):
    """150 -> '150ML', 150.5 -> '150.5ML', None -> ''."""
    if amount_ml == None:
        return ""
    if amount_ml == int(amount_ml):
        return str(int(amount_ml)) + "ML"
    return str(amount_ml) + "ML"


def _fit_clip(c, text, font, maxw):
    """Longest prefix of text that fits maxw in font, or '' if none does."""
    text = str(text)
    if c.text_width(text, font) <= maxw:
        return text
    for k in range(len(text), 0, -1):
        if c.text_width(text[:k], font) <= maxw:
            return text[:k]
    return ""


def _nodata(c, title, sub):
    """Error / no-data screen: two short centred lines, never a crash."""
    c.fill(BG)
    title = _fit_clip(c, title.upper(), "5x7", 62)
    c.text(title, 32, 5, font = "5x7", color = "amber", align = "center")
    sub = _fit_clip(c, sub.upper(), "4x5", 62)
    c.text(sub, 32, 18, font = "4x5", color = "gray", align = "center")


def main(c, ctx):
    bridgeurl = str(ctx.inputs.get("bridgeurl", "")).strip()
    token = str(ctx.inputs.get("bridgetoken", "")).strip()

    if bridgeurl == "" or token == "":
        _nodata(c, "NO SETUP", "SEE SETTINGS")
        return

    # No trailing slash on the bridge URL, so /cadence joins cleanly.
    # (No negative indexing in Starlark — use endswith/len instead.)
    if bridgeurl.endswith("/"):
        bridgeurl = bridgeurl[:len(bridgeurl) - 1]
    # Accept a bare host ("x.run.app") as well as a full https:// URL.
    if "://" not in bridgeurl:
        bridgeurl = "https://" + bridgeurl

    resp = http.get(
        bridgeurl + "/cadence",
        headers = {"Authorization": "Bearer " + token},
        ttl_seconds = 300,
    )
    if resp["status_code"] != 200 or resp["json"] == None:
        _nodata(c, "NO DATA", "STATUS " + str(resp["status_code"]))
        return

    data = resp["json"]
    feed = data.get("last_bottle_feed")
    poop = data.get("last_poop")
    if feed == None or poop == None:
        _nodata(c, "NO DATA", "NO FEED OR POOP FOUND")
        return

    # --- Feed line ------------------------------------------------------
    # Each main line is centred as one block (icon + gap + text).
    feed_main = ("FED " + _ago(_ago_from_event(ctx, feed)) + " AGO").upper()
    if c.text_width(feed_main, "3x7") > 64 - 8:
        # Ago-only fallback if the full line ever overflows (e.g. 25H+).
        feed_main = ("FED " + _ago(_ago_from_event(ctx, feed))).upper()
    feed_main = _fit_clip(c, feed_main, "3x7", 64 - 8)
    feed_icon_x = (64 - (5 + 3 + c.text_width(feed_main, "3x7"))) // 2
    if feed_icon_x < 0:
        feed_icon_x = 0

    feed_detail = _clock(feed.get("time_local", ""))
    amount = _amount(feed.get("amount_ml"))
    if amount != "":
        feed_detail = feed_detail + " " + amount
    feed_detail = feed_detail.upper()
    if c.text_width(feed_detail, "4x5") > 64:
        feed_detail = ""  # ago-only fallback; never draw off-panel

    # --- Poop line ------------------------------------------------------
    poop_main = ("POOP " + _ago(_ago_from_event(ctx, poop)) + " AGO").upper()
    if c.text_width(poop_main, "3x7") > 64 - 9:
        poop_main = ("POOP " + _ago(_ago_from_event(ctx, poop))).upper()
    poop_main = _fit_clip(c, poop_main, "3x7", 64 - 9)
    poop_icon_x = (64 - (7 + 2 + c.text_width(poop_main, "3x7"))) // 2
    if poop_icon_x < 0:
        poop_icon_x = 0

    poop_detail = _clock(poop.get("time_local", "")).upper()
    if c.text_width(poop_detail, "4x5") > 64:
        poop_detail = ""

    # --- Draw -----------------------------------------------------------
    c.fill(BG)
    c.sprite(BOTTLE, feed_icon_x, 2, legend = BOTTLE_LEGEND)
    c.text(feed_main, feed_icon_x + 8, 2, font = "3x7", color = AMBER)
    if feed_detail != "":
        c.text(feed_detail, 32, 10, font = "4x5", color = AMBER, align = "center")
    c.sprite(POOP, poop_icon_x, 17, legend = POOP_LEGEND)
    c.text(poop_main, poop_icon_x + 9, 17, font = "3x7", color = SKY)
    if poop_detail != "":
        c.text(poop_detail, 32, 25, font = "4x5", color = SKY, align = "center")
