# State Extremes (192x32)
SMALL = False

# State Extremes: the hottest and coldest spots in your state so far today,
# with the time each was measured, plus maps of the day's highs and lows,
# the coolest high and warmest low, top gust, biggest swing, driest air,
# rain totals and snow reports. All 50 states.
#
# Readings come from every airport weather station (ASOS/AWOS) and every
# river, rain and fire-weather gauge (HADS) that reports temperature or
# rain, plus NWS snow reports, collected every 15 minutes into a small
# per-state feed with glitch filtering (github.com/cdav23/state-extremes-data):
#   - a reading 8 F off its own station's readings within 90 minutes is
#     dropped, as is a sensor stuck on one value all day
#   - a high or low far off the 6 nearest stations (adjusted 3.5 F per
#     1000 ft of elevation) is dropped
#   - rain totals need a neighbour within 30 miles that also got rain

FEED = "https://raw.githubusercontent.com/cdav23/state-extremes-data/feed/"
MIRROR = "https://cdn.jsdelivr.net/gh/cdav23/state-extremes-data@feed/"

HOT = "#FF6A2B"
COLD = "#4FA8FF"
GOLD = "#FFC93C"
DIM = "#8A93A6"
WHITE = "#FFFFFF"
LINE = "#2A3040"
WARMLOW = "#FFB070"
WET = "#2EE6A6"
SNOWC = "#CFE8FF"
GUSTC = "#9FD3FF"
LAND = "#1C2232"
AL = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
HEX = "0123456789ABCDEF"
DAY_RAMP = [(0.0, (60, 90, 255)), (0.25, (0, 190, 240)), (0.5, (60, 220, 110)), (0.75, (255, 200, 0)), (1.0, (255, 60, 20))]
TITLE_COLS = [(0.0, (255, 90, 30)), (0.45, (255, 200, 40)), (0.7, (60, 220, 160)), (1.0, (80, 160, 255))]
RAIN_RAMP = [(0.0, (40, 44, 56)), (0.05, (30, 80, 140)), (0.25, (20, 140, 230)), (0.75, (0, 210, 140)),
             (1.5, (150, 230, 40)), (2.5, (255, 210, 0)), (4.0, (255, 110, 0)), (6.0, (230, 20, 60))]
SNOW_RAMP = [(0.0, (70, 90, 130)), (2.0, (120, 170, 255)), (5.0, (170, 140, 255)), (9.0, (230, 120, 255)), (12.0, (255, 255, 255))]
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

STATE_ABBR = {
    "Alabama": "AL", "Alaska": "AK", "Arizona": "AZ", "Arkansas": "AR", "California": "CA", "Colorado": "CO",
    "Connecticut": "CT", "Delaware": "DE", "Florida": "FL", "Georgia": "GA", "Hawaii": "HI", "Idaho": "ID",
    "Illinois": "IL", "Indiana": "IN", "Iowa": "IA", "Kansas": "KS", "Kentucky": "KY", "Louisiana": "LA",
    "Maine": "ME", "Maryland": "MD", "Massachusetts": "MA", "Michigan": "MI", "Minnesota": "MN",
    "Mississippi": "MS", "Missouri": "MO", "Montana": "MT", "Nebraska": "NE", "Nevada": "NV",
    "New Hampshire": "NH", "New Jersey": "NJ", "New Mexico": "NM", "New York": "NY", "North Carolina": "NC",
    "North Dakota": "ND", "Ohio": "OH", "Oklahoma": "OK", "Oregon": "OR", "Pennsylvania": "PA",
    "Rhode Island": "RI", "South Carolina": "SC", "South Dakota": "SD", "Tennessee": "TN", "Texas": "TX",
    "Utah": "UT", "Vermont": "VT", "Virginia": "VA", "Washington": "WA", "West Virginia": "WV",
    "Wisconsin": "WI", "Wyoming": "WY",
}

# ---------- helpers ----------

X0 = 0 if SMALL else 2     # left inset for maps and the flag
LX = 0 if SMALL else 2     # left edge for text
RX = 63 if SMALL else 189  # right edge for right-aligned text


def hexc(rgb):
    s = "#"
    for v in rgb:
        v = max(0, min(255, int(v)))
        s += HEX[v // 16] + HEX[v % 16]
    return s

def ramp(r, v):
    if v <= r[0][0]:
        return hexc(r[0][1])
    for i in range(1, len(r)):
        if v <= r[i][0]:
            a, b = r[i - 1], r[i]
            f = (v - a[0]) / (b[0] - a[0])
            return hexc([a[1][k] + (b[1][k] - a[1][k]) * f for k in range(3)])
    return hexc(r[-1][1])

def clock(hm, short = False):
    if not hm or len(hm) < 5:
        return ""
    h = int(hm[:2])
    m = hm[3:5]
    ap = "AM" if h < 12 else "PM"
    h12 = h % 12
    if h12 == 0:
        h12 = 12
    if short:
        return str(h12) + ":" + m + ap[0]
    return str(h12) + ":" + m + " " + ap

def date_text(d, year = False):
    s = MONTHS[int(d[5:7]) - 1] + " " + str(int(d[8:10]))
    if year:
        s += ", " + d[:4]
    return s

def deg(c, x, y, col, big = False):
    n = 4 if big else 3
    for i in range(n):
        c.pixel(x + i, y, col)
        c.pixel(x + i, y + n - 1, col)
        c.pixel(x, y + i, col)
        c.pixel(x + n - 1, y + i, col)

def fit(c, s, w, fonts = ["5x7", "4x5"], alt = None):
    tries = [s]
    if s.startswith("NR "):
        tries.append(s[3:])
    if alt and alt not in tries:
        tries.append(alt)
    for f in fonts:
        for t in tries:
            if c.text_width(t, f) <= w:
                return t, f
    f = fonts[-1]
    s = tries[-1]
    for _ in range(len(s)):
        if len(s) <= 1 or c.text_width(s, f) <= w:
            break
        s = s[:-1]
    return s.rstrip(" -"), f

def nm(e):
    # the 64-wide pages use the feed's short name (12 characters at most)
    if SMALL and e.get("s"):
        return e["s"]
    return e["name"]

def amt(v):
    s = str(v)
    if "." not in s:
        s += ".0"
    if s.startswith("0."):
        s = s[1:] if SMALL and len(s) > 4 else s
    return s

def rainbow(c, t, x, y, font, stroke = True, squeeze = 0):
    n = len(t)
    for i in range(n):
        if t[i] == " ":
            continue
        px = x + (c.text_width(t[:i], font) + 1 if i > 0 else 0) - (squeeze if " " in t[:i] else 0)
        col = ramp(TITLE_COLS, i / (n - 1.0))
        if stroke:
            c.text_stroke(t[i], px, y, font = font, color = col, stroke = "#1A1A1A")
        else:
            c.text(t[i], px, y, font = font, color = col)

def draw_grid(c, x0, y0, rows, fn):
    cache = {}
    for y in range(len(rows)):
        r = rows[y]
        n = len(r)
        s = 0
        for x in range(1, n + 1):
            if x == n or r[x] != r[s]:
                ch = r[s]
                if ch != ".":
                    if ch not in cache:
                        cache[ch] = fn(AL.index(ch))
                    c.line(x0 + s, y0 + y, x0 + x - 1, y0 + y, cache[ch])
                s = x

def mark(c, x, y, col):
    for d in [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, 1), (-1, 1), (1, -1)]:
        c.pixel(x + d[0], y + d[1], "#000000")
    c.pixel(x, y, col)
    for d in [(-2, 0), (2, 0), (0, -2), (0, 2)]:
        c.pixel(x + d[0], y + d[1], WHITE)

def draw_flag(c, fl, x0, y0):
    pal = fl["pal"]
    for y in range(len(fl["rows"])):
        r = fl["rows"][y]
        n = len(r)
        s = 0
        for x in range(1, n + 1):
            if x == n or r[x] != r[s]:
                c.line(x0 + s, y0 + y, x0 + x - 1, y0 + y, pal[HEX.index(r[s])])
                s = x

# ---------- feed ----------

def feed(ctx):
    name = str(ctx.inputs.get("state", "North Carolina"))
    ab = STATE_ABBR.get(name, "NC")
    for base in (FEED, MIRROR):
        resp = http.get(base + ab + ".json", ttl_seconds = 600)
        if resp["status_code"] == 200 and type(resp["json"]) == "dict" and resp["json"].get("v") == 1:
            return resp["json"]
    return {"v": 0, "abbr": ab, "name": name.upper()}

def no_feed(c, s):
    c.fill("#000000")
    if SMALL:
        c.text("STATE", 0, 1, font = "5x7", color = GOLD)
        c.text("EXTREMES", 0, 10, font = "4x5", color = GOLD)
        c.text("DATA", 0, 18, font = "4x5", color = DIM)
        c.text("UNAVAILABLE", 0, 25, font = "4x5", color = DIM)
        return
    rainbow(c, "STATE EXTREMES", LX, 1, "10x16_bold")
    c.text(s["name"] + ": DATA UNAVAILABLE - TRY AGAIN SOON", LX, 22, font = "4x5", color = DIM)

def empty(c, s, title, col):
    # early morning or a feed hiccup: nothing measured yet for this page
    c.fill("#000000")
    if SMALL:
        c.text(title, 0, 0, font = "4x5", color = col)
        c.text(s["abbr"], 63, 0, font = "4x5", color = DIM, align = "right")
        c.text("NO READINGS", 0, 12, font = "4x5", color = WHITE)
        c.text("YET TODAY", 0, 19, font = "4x5", color = WHITE)
        return
    head(c, s, title, col)
    c.text("NO READINGS YET TODAY", LX, 15, font = "5x7", color = WHITE)

def head(c, s, title, col):
    c.text(title, LX, 0, font = "5x7", color = col)
    c.text(s["abbr"] + "  AS OF " + clock(s["as_of"]), RX, 1, font = "4x5", color = DIM, align = "right")
    c.line(0, 8, 191, 8, LINE)

def s_head(c, title, col, right):
    c.text(title, 0, 0, font = "4x5", color = col)
    if right:
        c.text(right, 63, 0, font = "4x5", color = DIM, align = "right")

def map_y(mh, top = 1, room = 30):
    return top + (room - mh) // 2

def outline_map(c, s, x0, y0, big):
    draw_grid(c, x0, y0, s["hiL" if big else "hiS"], lambda i: LAND)

# ---------- pages ----------

def intro_body(c, ctx):
    s = feed(ctx)
    if s["v"] != 1:
        return no_feed(c, s)
    c.fill("#000000")
    fl = s.get("flag") or {}
    if SMALL:
        f = fl.get("S")
        if f:
            draw_flag(c, f, (20 - f["w"]) // 2, 1 + (15 - f["h"]) // 2)
        rainbow(c, "STATE", 23, 1, "5x7", False)
        rainbow(c, "EXTREMES", 23, 10, "4x5", False)
        name = s["name"]
        if c.text_width(name, "4x5") > 64:
            for a, b in [("NORTH ", "N "), ("SOUTH ", "S "), ("WEST ", "W ")]:
                name = name.replace(a, b)
        n, nf = fit(c, name, 64, ["5x7", "4x5"])
        c.text(n, 0, 18 if nf == "5x7" else 19, font = nf, color = WHITE)
        c.text(date_text(s["date"]), 0, 26, font = "4x5", color = GOLD)
        for i in range(30):
            c.line(34 + i, 27, 34 + i, 29, ramp(DAY_RAMP, i / 29.0))
        return
    f = fl.get("L")
    if f:
        draw_flag(c, f, X0 + (36 - f["w"]) // 2, (32 - f["h"]) // 2)
    rainbow(c, "STATE EXTREMES", 38 + X0, 1, "10x16_bold", squeeze = 4)
    n, nf = fit(c, s["name"], 110, ["5x7", "4x5"])
    c.text(n, 38 + X0, 20, font = nf, color = WHITE)
    c.text(date_text(s["date"]), RX, 20, font = "5x7", color = GOLD, align = "right")
    for i in range(RX + 1 - 38 - X0):
        c.line(38 + X0 + i, 29, 38 + X0 + i, 30, ramp(DAY_RAMP, i / (RX - 38.0 - X0)))

def leader(c, ctx, kind):
    s = feed(ctx)
    if s["v"] != 1:
        return no_feed(c, s)
    L = s[kind]
    col = HOT if kind == "high" else COLD
    title = ("HIGHEST" if kind == "high" else "LOWEST") + " SO FAR"
    if not L:
        return empty(c, s, "HIGH" if SMALL and kind == "high" else ("LOW" if SMALL else title), col)
    c.fill("#000000")
    e = L[0]
    if SMALL:
        s_head(c, "HIGH" if kind == "high" else "LOW", col, s["abbr"] + " " + clock(s["as_of"], True))
        v = str(e["v"])
        c.text(v, 0, 8, font = "10x16_bold", color = col)
        deg(c, c.text_width(v, "10x16_bold") + 1, 8, col)
        c.text("AT", 63, 9, font = "4x5", color = DIM, align = "right")
        c.text(clock(e["t"], True), 63, 16, font = "4x5", color = DIM, align = "right")
        n, nf = fit(c, nm(e), 64, ["5x7", "4x5"])
        c.text(n, 0, 25, font = nf, color = WHITE)
        return
    head(c, s, title, col)
    v = str(e["v"])
    c.text(v, LX, 11, font = "16x20_bold", color = col)
    w = c.text_width(v, "16x20_bold")
    deg(c, LX + 1 + w, 11, col, True)
    tx = w + 9 + LX
    n, nf = fit(c, e["name"], 102 - tx, ["5x7", "4x5"], e.get("s"))
    c.text(n, tx, 12, font = nf, color = WHITE)
    c.text("AT " + clock(e["t"]), tx, 22, font = "4x5", color = DIM)
    c.line(104, 10, 104, 31, LINE)
    y = 11
    for r in L[1:4]:
        v = str(r["v"])
        c.text(v, 108, y, font = "4x5", color = col)
        vw = c.text_width(v, "4x5")
        deg(c, 108 + vw + 1, y, col)
        n, nf = fit(c, r["name"], RX - 113 - vw, ["4x5"], r.get("s"))
        c.text(n, 113 + vw, y, font = nf, color = WHITE)
        y += 7

def high_body(c, ctx):
    leader(c, ctx, "high")

def low_body(c, ctx):
    leader(c, ctx, "low")

def temp_map(c, ctx, kind):
    s = feed(ctx)
    if s["v"] != 1:
        return no_feed(c, s)
    if kind == "hi":
        L1, L2 = s["high"], s["cool_high"]
        title, la, lb, ca, cb = "TODAY'S HIGHS", "HOTTEST", "COOLEST HIGH", HOT, COLD
    else:
        L1, L2 = s["low"], s["warm_low"]
        title, la, lb, ca, cb = "LAST NIGHT'S LOWS", "COLDEST", "WARMEST LOW", COLD, WARMLOW
    if not L1:
        return empty(c, s, ("HIGHS" if kind == "hi" else "LOWS") if SMALL else title, GOLD)
    a = L1[0]
    b = L2[0] if L2 else L1[-1]
    lo_v = min(a["v"], b["v"])
    hi_v = max(a["v"], b["v"])
    span = max(1.0, hi_v - lo_v)
    fn = lambda i: ramp(DAY_RAMP, ((-40 + i * 150.0 / 61.0) - lo_v) / span)
    c.fill("#000000")
    if SMALL:
        mw, mh = s["mapS"][0], s["mapS"][1]
        rng = str(lo_v) + "-" + str(hi_v)
        if s["smode"] == "wide":
            x0, y0 = (64 - mw) // 2, 8 + (24 - mh) // 2
            draw_grid(c, x0, y0, s[kind + "S"], fn)
            mark(c, x0 + a["S"][0], y0 + a["S"][1], ca)
            mark(c, x0 + b["S"][0], y0 + b["S"][1], cb)
            c.text("HIGHS" if kind == "hi" else "LOWS", 0, 0, font = "4x5", color = GOLD)
            c.text(rng, 59, 0, font = "4x5", color = WHITE, align = "right")
            deg(c, 60, 0, WHITE)
            return
        # tall states: map down the left, the range on the right
        y0 = (32 - mh) // 2
        draw_grid(c, 0, y0, s[kind + "S"], fn)
        mark(c, a["S"][0], y0 + a["S"][1], ca)
        mark(c, b["S"][0], y0 + b["S"][1], cb)
        tx = mw + 2
        c.text("HIGHS" if kind == "hi" else "LOWS", 63, 1, font = "4x5", color = GOLD, align = "right")
        c.text(str(hi_v if kind == "hi" else lo_v), 59, 10, font = "5x7", color = ca, align = "right")
        deg(c, 60, 10, ca)
        c.text("TO", 63, 19, font = "4x5", color = DIM, align = "right")
        c.text(str(lo_v if kind == "hi" else hi_v), 59, 25, font = "5x7", color = cb, align = "right")
        deg(c, 60, 25, cb)
        return
    mw, mh = s["mapL"][0], s["mapL"][1]
    y0 = map_y(mh)
    draw_grid(c, X0, y0, s[kind + "L"], fn)
    mark(c, X0 + a["L"][0], y0 + a["L"][1], ca)
    if L2:
        mark(c, X0 + b["L"][0], y0 + b["L"][1], cb)
    tx = mw + 5 + X0
    c.text(title, tx, 0, font = "5x7", color = GOLD)
    y = 9
    for lab, e, col in [(la, a, ca), (lb, b, cb)]:
        if lab == lb and not L2:
            break
        c.text(lab, tx, y, font = "4x5", color = DIM)
        lw = c.text_width(lab, "4x5")
        v = str(e["v"])
        c.text(v, tx + lw + 4, y, font = "4x5", color = col)
        vw = c.text_width(v, "4x5")
        deg(c, tx + lw + 5 + vw, y, col)
        c.text(clock(e["t"], True), RX, y, font = "4x5", color = DIM, align = "right")
        n, nf = fit(c, e["name"], RX - tx, ["4x5"], e.get("s"))
        c.text(n, tx, y + 6, font = nf, color = WHITE)
        y += 12

def hi_map_body(c, ctx):
    temp_map(c, ctx, "hi")

def lo_map_body(c, ctx):
    temp_map(c, ctx, "lo")

def more_body(c, ctx):
    s = feed(ctx)
    if s["v"] != 1:
        return no_feed(c, s)
    rows = []
    if s["gust"]:
        g = s["gust"][0]
        rows.append(("TOP GUST", str(g["v"]) + " MPH", GUSTC, g["name"], "AT " + clock(g["t"])))
    if s["swing"]:
        sw = s["swing"][0]
        rows.append(("BIG SWING", str(sw["v"]) + " DEG", GOLD, sw["name"], str(sw["lo"]) + "-" + str(sw["hi"]) + " DEG"))
    if s["dry"]:
        d = s["dry"][0]
        rows.append(("DRIEST", str(d["v"]) + "% RH", WARMLOW, d["name"], "AT " + clock(d["t"])))
    if not rows:
        return empty(c, s, "MORE EXTREMES", GOLD)
    c.fill("#000000")
    head(c, s, "MORE EXTREMES", GOLD)
    y = 11
    for lab, v, col, name, extra in rows:
        c.text(lab, LX, y, font = "4x5", color = DIM)
        c.text(v, 46, y, font = "4x5", color = col)
        ew = c.text_width(extra, "4x5")
        n, nf = fit(c, name, RX - 88 - ew - 4, ["4x5"])
        c.text(n, 88, y, font = nf, color = WHITE)
        c.text(extra, RX, y, font = "4x5", color = DIM, align = "right")
        y += 7

def wx_map(c, s, title, col, grid, fn, dots, top, rows, unit, count):
    mw, mh = s["mapL"][0], s["mapL"][1]
    y0 = map_y(mh)
    if grid:
        draw_grid(c, X0, y0, grid, fn)
    else:
        outline_map(c, s, X0, y0, True)
        for d in dots:
            c.pixel(X0 + d[0], y0 + d[1], ramp(SNOW_RAMP, d[2]))
    mark(c, X0 + top["L"][0], y0 + top["L"][1], col)
    tx = mw + 5 + X0
    c.text(title, tx, 0, font = "5x7", color = col)
    c.text(count, RX, 1, font = "4x5", color = DIM, align = "right")
    v = amt(top["v"]) + unit
    c.text(v, tx, 9, font = "5x7", color = col)
    vw = c.text_width(v, "5x7")
    n, nf = fit(c, top["name"], RX - tx - vw - 3, ["5x7", "4x5"], top.get("s"))
    c.text(n, tx + vw + 3, 9 if nf == "5x7" else 10, font = nf, color = WHITE)
    y = 19
    for r in rows:
        v = amt(r["v"])
        c.text(v, tx, y, font = "4x5", color = col)
        vw = c.text_width(v, "4x5")
        n, nf = fit(c, r["name"], RX - tx - vw - 3, ["4x5"], r.get("s"))
        c.text(n, tx + vw + 3, y, font = nf, color = WHITE)
        y += 6

def s_big(c, s, lab, col, right, top):
    s_head(c, lab, col, right)
    v = amt(top["v"])
    c.text(v, 0, 8, font = "10x16_bold", color = col)
    c.text("IN", c.text_width(v, "10x16_bold") + 2, 19, font = "4x5", color = col)
    n, nf = fit(c, nm(top), 64, ["5x7", "4x5"])
    c.text(n, 0, 25, font = nf, color = WHITE)

def none_today(c, s, lab, col, what, last):
    # "NO SNOWFALL TODAY" plus, on the 192, when and where it last happened
    c.fill("#000000")
    if SMALL:
        c.text(lab, 0, 0, font = "4x5", color = col)
        c.text(s["abbr"], 63, 0, font = "4x5", color = DIM, align = "right")
        c.text("NO", 0, 8, font = "5x7", color = WHITE)
        c.text(what, 0, 16, font = "5x7", color = WHITE)
        c.text("TODAY", 0, 24, font = "5x7", color = WHITE)
        return
    mw, mh = s["mapL"][0], s["mapL"][1]
    outline_map(c, s, X0, map_y(mh), True)
    tx = mw + 5 + X0
    c.text(lab, tx, 0, font = "5x7", color = col)
    c.text(s["abbr"], RX, 1, font = "4x5", color = DIM, align = "right")
    line = "NO " + what + " TODAY"
    n, nf = fit(c, line, RX - tx, ["5x7", "4x5"])
    c.text(n, tx, 10, font = nf, color = WHITE)
    if last:
        c.text("LAST: " + date_text(last["date"], True), tx, 20, font = "4x5", color = DIM)
        n, nf = fit(c, amt(last["v"]) + " IN " + last["name"], RX - tx, ["4x5"])
        c.text(n, tx, 26, font = nf, color = col)

def rain_body(c, ctx):
    s = feed(ctx)
    if s["v"] != 1:
        return no_feed(c, s)
    R = s["rain"]
    if not R:
        return none_today(c, s, "RAIN", WET, "RAIN", s.get("last_rain"))
    c.fill("#000000")
    if SMALL:
        return s_big(c, s, "RAIN", WET, "TODAY", R[0])
    wx_map(c, s, "RAIN TODAY", WET, s["rainL"], lambda i: ramp(RAIN_RAMP, i * 6.2 / 61.0), None,
           R[0], R[1:3], " IN", str(s["n_wet"]) + " WET")

def snow_body(c, ctx):
    s = feed(ctx)
    if s["v"] != 1:
        return no_feed(c, s)
    sn = s.get("snow")
    if not sn:
        return none_today(c, s, "SNOW", SNOWC, "SNOWFALL", s.get("last_snow"))
    c.fill("#000000")
    if SMALL:
        return s_big(c, s, "SNOW", SNOWC, "TODAY", sn["top"][0])
    n = sn["n"]
    wx_map(c, s, "SNOW TODAY", SNOWC, None, None, sn["dotsL"], sn["top"][0], sn["top"][1:3], " IN",
           str(n) + (" REPORT" if n == 1 else " REPORTS"))

# ---------- page frame ----------
# Each page gets its own colored edge, so pages don't run together as they scroll.

def frame(c, col):
    if SMALL:
        return
    c.line(0, 0, 0, 31, col)
    c.line(191, 0, 191, 31, col)

def intro(c, ctx):
    intro_body(c, ctx)
    frame(c, GOLD)

def high(c, ctx):
    high_body(c, ctx)
    frame(c, HOT)

def low(c, ctx):
    low_body(c, ctx)
    frame(c, COLD)

def hi_map(c, ctx):
    hi_map_body(c, ctx)
    frame(c, GOLD)

def lo_map(c, ctx):
    lo_map_body(c, ctx)
    frame(c, GOLD)

def more(c, ctx):
    more_body(c, ctx)
    frame(c, GOLD)

def rain(c, ctx):
    rain_body(c, ctx)
    frame(c, WET)

def snow(c, ctx):
    snow_body(c, ctx)
    frame(c, SNOWC)
