# Winter Storm Outlook: 7-day winter storm odds for a US zip (lower 48) from
# the NWS Weather Prediction Center: Winter Storm Severity Index odds by day,
# snow and ice odds, NWS winter alerts, a national map, hot spots and WPC's
# own headline. Data comes from the cdav23/winter-storm-outlook-data feed,
# rebuilt every 30 minutes from NOAA's public map services; alerts come
# straight from api.weather.gov.
#
# Every page sits in its own box (full-height sides + bottom line) so pages
# don't run together as the device scrolls. Content stays inside x 2..189,
# y 0..29.

BLACK = "#000000"
WHITE = "#FFFFFF"
DIM = "#7F8AA3"
LINE = "#25304A"
GOLD = "#FFC93C"
ICE = "#BFE6FF"
LAND = "#111827"
BORDER = "#263451"
COAST = "#3D6AA0"
QUIET = "#5CE0A0"
FRAME = "#2D6BFF"
RX = 189
LVN = ["LIGHT", "MINOR", "MODERATE", "MAJOR", "EXTREME"]
LVS = ["LITE", "MINOR", "MOD", "MAJOR", "EXTRM"]
LVK = ["wwa", "minor", "moderate", "major", "extreme"]
AL = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
HEX = "0123456789ABCDEF"
ICE_RAMP = [(0.0, (255, 255, 255)), (0.35, (180, 232, 255)), (0.7, (95, 175, 255)), (1.0, (165, 130, 255))]
SNOWCAT = ["-", "10-39%", "40-69%", "70%+"]

# Two color schemes. "ice" = ours; "wpc" = the Weather Prediction Center's own
# WSSI map colors (Winter Weather Area, Minor, Moderate, Major, Extreme).
PALETTES = {
    "ice": {
        "lv": ["#5D7FAA", "#4FC3FF", "#8C8CFF", "#C65CFF", "#FF4FD2"],
        "map": ["#23406B", "#4FC3FF", "#8C8CFF", "#C65CFF", "#FF4FD2"],
        "snow": ["#3A4560", "#4FC3FF", "#8C8CFF", "#FF4FD2"],
        "sparkle": "#EAF6FF",
    },
    "wpc": {
        "lv": ["#D2DFE7", "#FAF5A3", "#F7962F", "#E61F26", "#9B6FD0"],
        "map": ["#3E4A55", "#FAF5A3", "#F7962F", "#E61F26", "#9B6FD0"],
        "snow": ["#3A4560", "#FAF5A3", "#F7962F", "#E61F26"],
        "sparkle": "#FFFFFF",
    },
}

def pal(ctx):
    return PALETTES.get(ctx.inputs.get("colors", "wpc"), PALETTES["wpc"])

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

def level(day):
    # worst impact level with at least a 30% chance; -1 = nothing likely
    lv = -1
    for i in range(5):
        if day[LVK[i]] >= 30:
            lv = i
    return lv

def worst_week(p):
    best, bi = -1, -1
    for i in range(7):
        lv = level(p["days"][i])
        if lv > best:
            best, bi = lv, i
    return best, bi

def frame(c, col = FRAME):
    c.line(0, 0, 0, 31, col)
    c.line(191, 0, 191, 31, col)
    c.line(0, 31, 191, 31, col)

def alert_color(D, P):
    # red warning, orange watch, yellow advisory, green none, blue when alerts couldn't be checked
    p = D["p"]
    if not p["alerts"]:
        return QUIET if p["alerts_ok"] else FRAME
    ev = p["alerts"][0]["event"]
    return P["lv"][3] if "WARNING" in ev else (P["lv"][2] if "WATCH" in ev else P["lv"][1])

def grad(c, t, x, y, font, r, shadow = None):
    n = len(t)
    for i in range(n):
        if t[i] == " ":
            continue
        px = x + (c.text_width(t[:i], font) + 1 if i > 0 else 0)
        if shadow:
            c.text(t[i], px + 1, y + 1, font = font, color = shadow)
        c.text(t[i], px, y, font = font, color = ramp(r, i / (n - 1.0)))

def draw_map(c, D, x0, y0, p, P, sparkle = True):
    rows = D["map"]
    for y in range(len(rows)):
        r = rows[y]
        for x in range(len(r)):
            ch = r[x]
            if ch == "o":
                continue
            v = AL.index(ch)
            lv, b = v // 3 - 1, v % 3
            if lv < 0:
                c.pixel(x0 + x, y0 + y, COAST if b == 2 else (BORDER if b else LAND))
            else:
                col = P["map"][lv]
                if sparkle and lv >= 1 and (x * 7 + y * 11) % 13 == 0:
                    col = P["sparkle"]
                c.pixel(x0 + x, y0 + y, col)
    mx, my = x0 + p["mx"], y0 + p["my"]
    for dx, dy in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)]:
        c.pixel(mx + dx, my + dy, GOLD)

def fmt_t(iso, D):
    # "2026-12-05T14:00:00-07:00" -> "SAT 2 PM"
    if len(iso) < 13:
        return "?"
    dom = int(iso[8:10])
    dn = str(dom)
    for i in range(7):
        if D["dd"][i] == dom:
            dn = D["dn"][i]
    h = int(iso[11:13])
    ap = "AM" if h < 12 else "PM"
    h = h % 12
    if h == 0:
        h = 12
    return dn + " " + str(h) + " " + ap

def fmt_mi(n):
    s = str(n)
    if len(s) > 3:
        s = s[:-3] + "," + s[-3:]
    return s

def head(c, title, col, right):
    c.text(title, 2, 0, font = "5x7", color = col)
    if right:
        room = RX - 8 - c.text_width(title, "5x7")
        for _ in range(len(right)):
            if c.text_width(right, "4x5") <= room:
                break
            right = right[:-1].rstrip(" ")
        c.text(right, RX, 1, font = "4x5", color = DIM, align = "right")
    c.line(1, 8, 190, 8, LINE)

FEED = "https://raw.githubusercontent.com/cdav23/winter-storm-outlook-data/feed/"
MIRROR = "https://cdn.jsdelivr.net/gh/cdav23/winter-storm-outlook-data@feed/"
USER_AGENT = "GDN-Winter-Storm (glance-led-panel)"
PROBS = [0, 5, 10, 20, 30, 40, 50, 60, 70, 80, 90, 95]
PROB_CH = "0123456789AB"
SNOWK = ["s4", "s8", "s12", "ice"]
WINTER_EVENTS = ["WINTER", "BLIZZARD", "ICE STORM", "LAKE EFFECT", "SNOW SQUALL", "FREEZING RAIN", "FREEZING DRIZZLE"]

def get(url, ttl, params = None):
    h = {"User-Agent": USER_AGENT}
    if params != None:
        return http.get(url, params = params, headers = h, ttl_seconds = ttl)
    return http.get(url, headers = h, ttl_seconds = ttl)

def feed(name):
    for base in (FEED, MIRROR):
        r = get(base + name, 900)
        if r["status_code"] == 200 and type(r["json"]) == "dict":
            return r["json"]
    return None

def ascii_up(s):
    out = ""
    for ch in s.elems():
        if ch.isalnum() or ch in " -.'":
            out += ch
    return out.upper().strip()

def geocode(z):
    t = z.strip()[:5]
    if len(t) != 5 or not t.isdigit():
        return None
    r = get("https://api.zippopotam.us/us/" + t, 2592000)
    if r["status_code"] == 404:
        return None
    if r["status_code"] != 200 or r["json"] == None or len(r["json"].get("places", [])) == 0:
        return "offline"
    p = r["json"]["places"][0]
    return {"lat": float(p["latitude"]), "lon": float(p["longitude"]),
            "name": ascii_up(str(p.get("place name", t))), "st": str(p.get("state abbreviation", "")), "zip": t}

def cell_code(N, lat, lon):
    g = N["grid"]
    r = int((g["lat1"] - lat) / g["res"])
    c = int((lon - g["lon0"]) / g["res"])
    if r < 0 or c < 0 or r >= g["h"] or c >= g["w"]:
        return ""
    tile = "r" + str(r // g["tile"]) + "c" + str(c // g["tile"])
    if tile not in N["tiles"]:
        return ""
    t = feed("t/" + tile + ".json")
    if t == None:
        return ""
    return t.get(str((r % g["tile"]) * g["tile"] + c % g["tile"]), "")

def decode(code):
    days = []
    for d in range(7):
        days.append({k: 0 for k in LVK})
    snow = []
    for d in range(3):
        snow.append({k: 0 for k in SNOWK})
    if len(code) < 47:
        return days, snow
    for li in range(5):
        for d in range(7):
            days[d][LVK[li]] = PROBS[PROB_CH.index(code[li * 7 + d])]
    for d in range(3):
        for k in range(4):
            snow[d][SNOWK[k]] = int(code[35 + d * 4 + k])
    return days, snow

NUM = {"one": "1", "two": "2", "three": "3", "four": "4", "five": "5", "six": "6"}

def find_amt(w):
    # "2 more inches for a storm total of 9 to 12 inches" reads as the total.
    for i in range(len(w) - 2):
        if w[i] == "storm" and w[i + 1] == "total" and w[i + 2] == "of":
            return first_amt(w[i + 2:]) or first_amt(w)
    return first_amt(w)

def first_amt(w):
    # First snow amount: "4 to 8 inches", "between 2 and 5 feet", "up to 3 inches".
    # Skips hourly rates, wave heights and elevations ("5000 to 7000 feet").
    w = [NUM.get(x, x) for x in w]
    for i in range(3, len(w)):
        u = "IN" if w[i] in ("inch", "inches") else ("FT" if w[i] in ("foot", "feet") else "")
        a, mid, b = w[i - 3], w[i - 2], w[i - 1]
        if not u or not b.isdigit() or int(b) > (200 if u == "IN" else 20):
            continue
        nxt = w[i + 1:i + 3]
        if nxt[:1] in (["per"], ["hourly"], ["hour"]) or nxt in (["an", "hour"], ["each", "hour"], ["every", "hour"]) or "rates" in w[max(0, i - 7):i] or "wave" in w[max(0, i - 7):i] or "waves" in w[max(0, i - 7):i]:
            continue
        if mid in ("to", "and") and a.isdigit():
            return a + "-" + b + " " + u
        if a == "up" and mid == "to":
            return "UP TO " + b + " " + u
    return ""

def find_gust(w):
    for i in range(1, len(w)):
        if w[i].startswith("mph") and w[i - 1].isdigit():
            for j in range(max(0, i - 7), i):
                if w[j].startswith("gust"):
                    return "GUSTS " + w[i - 1] + " MPH"
    return ""

def alert_list(loc):
    r = get("https://api.weather.gov/alerts/active", 900, params = {"point": str(int(loc["lat"] * 10000) / 10000.0) + "," + str(int(loc["lon"] * 10000) / 10000.0)})
    if r["status_code"] != 200 or r["json"] == None:
        return None
    out = []
    for f in r["json"].get("features", []):
        p = f.get("properties", {})
        ev = str(p.get("event", "")).upper()
        hit = False
        for k in WINTER_EVENTS:
            if k in ev:
                hit = True
        if not hit:
            continue
        desc = " ".join(str(p.get("description", "") or "").split())
        low = desc.lower()
        w = [x.strip(".,;()") for x in low.split(" ")]
        # snow amounts come from the WHAT section; IMPACTS repeats other numbers
        snow = []
        wa = low.find("what...")
        if wa >= 0:
            part = low[wa + 7:]
            if part.find("* ") >= 0:
                part = part[:part.find("* ")]
            snow = [x.strip(".,;()") for x in part.split(" ")]
        where = ""
        at = desc.find("WHERE...")
        if at >= 0:
            rest = desc[at + 8:]
            cut = len(rest)
            for s in ("*", ". "):
                k = rest.find(s)
                if k >= 0 and k < cut:
                    cut = k
            where = rest[:cut].strip(" .").upper()
        rank = 3 if "WARNING" in ev else (2 if "WATCH" in ev else 1)
        out.append({"event": ev, "onset": p.get("onset") or p.get("effective") or "", "ends": p.get("ends") or p.get("expires") or "",
                    "amt": find_amt(snow or w), "gust": find_gust(w), "where": where,
                    "blowing": 1 if "blowing snow" in low else 0,
                    "impact": "TRAVEL VERY DIFFICULT" if "very difficult" in low else ("TRAVEL DIFFICULT" if "difficult" in low else ""),
                    "rank": rank})
    return sorted(out, key = lambda a: -a["rank"])

def dist_dir(lat, lon, la, lo):
    dy = (la - lat) * 69.0
    dx = (lo - lon) * 69.17 * math.cos(math.radians((la + lat) / 2.0))
    mi = math.sqrt(dx * dx + dy * dy)
    ax, ay = abs(dx), abs(dy)
    ns = "N" if dy > 0 else "S"
    ew = "E" if dx > 0 else "W"
    if ax < ay * 0.4142:
        d = ns
    elif ay < ax * 0.4142:
        d = ew
    else:
        d = ns + ew
    return mi, d

def nearest(N, loc, key, floor):
    best = None
    for ct in N["risk"]:
        if ct[key] < floor:
            continue
        mi, d = dist_dir(loc["lat"], loc["lon"], ct["lat"], ct["lon"])
        if mi < 15:
            continue
        if best == None or mi < best["mi"]:
            best = {"name": ct["n"], "st": ct["st"], "mi": mi, "dir": d, "p": ct["minor"], "day": ct["day"]}
    if best:
        best["mi"] = int((best["mi"] + 5) // 10 * 10)
    return best

def fetch_all(ctx):
    # One dict for every page: the feed's national picture plus this zip.
    N = feed("national.json")
    if N == None or N.get("v") != 1:
        return {"err": "feed"}
    z = str(ctx.inputs.get("zip", "") or "").strip() or "27947"
    loc = geocode(z)
    if loc == "offline":
        return {"err": "offline"}
    if loc == None:
        return {"err": "zip"}
    m = N["map"]
    if loc["st"] in ("AK", "HI", "PR", "VI", "GU", "AS", "MP") or loc["lat"] < m["lat0"] or loc["lat"] > m["lat1"] or loc["lon"] < m["lon0"] or loc["lon"] > m["lon1"]:
        return {"err": "l48"}
    rows = []
    for y in range(m["h"]):
        b, l = m["base"][y], m["lv"][y]
        r = ""
        for x in range(m["w"]):
            r += "o" if b[x] == "o" else AL[int(l[x]) * 3 + int(b[x])]
        rows.append(r)
    days, snow = decode(cell_code(N, loc["lat"], loc["lon"]))
    loc["days"] = days
    loc["snow"] = snow
    found = alert_list(loc)
    loc["alerts_ok"] = found != None
    loc["alerts"] = found or []
    loc["mx"] = int((loc["lon"] - m["lon0"]) / (m["lon1"] - m["lon0"]) * m["w"])
    loc["my"] = int((m["lat1"] - loc["lat"]) / (m["lat1"] - m["lat0"]) * m["h"])
    loc["near"] = nearest(N, loc, "minor", 30)
    loc["near_snow"] = nearest(N, loc, "s8", 1)
    cities = [{"name": h["n"], "st": h["st"], "major": h["major"], "mod": h["mod"], "minor": h["minor"], "day": h["day"]} for h in N["hot"]]
    return {"err": "", "dn": N["dn"], "dd": N["dd"], "mon": N["mon"][0], "map": rows, "p": loc,
            "cities": cities, "counts": N["counts"], "wpc": N.get("wpc") or {}}

def problem(c, D):
    c.fill(BLACK)
    grad(c, "WINTER STORM", 2, 0, "10x16_bold", ICE_RAMP, "#0B2350")
    msg = {"feed": "STORM DATA ON ITS WAY", "offline": "ZIP LOOKUP OFFLINE",
           "zip": "ENTER A 5-DIGIT US ZIP", "l48": "LOWER 48 STATES ONLY"}[D["err"]]
    c.text(msg, 2, 17, font = "5x7", color = GOLD)
    sub = "TRY AGAIN SHORTLY" if D["err"] in ("feed", "offline") else "NWS WPC WINTER OUTLOOKS"
    c.text(sub, 2, 25, font = "4x5", color = DIM)
    frame(c)

# ---------- pages ----------

def intro(c, ctx):
    D = fetch_all(ctx)
    if D["err"]:
        problem(c, D)
        return
    p, P = D["p"], pal(ctx)
    c.fill(BLACK)
    # falling snow behind everything
    for y in range(31):
        for x in range(1, 191):
            h = (x * 37 + y * 91 + x * y * 7) % 61
            if h == 0:
                c.pixel(x, y, "#1C2A48")
            elif h == 30 and x > 57:
                c.pixel(x, y, "#2E4470")
    draw_map(c, D, 2, 1, p, P)
    grad(c, "WINTER STORM", 58, 0, "10x16_bold", ICE_RAMP, "#0B2350")
    cw = c.text_width("OUTLOOK", "5x7")
    ac = alert_color(D, P)
    c.rect(58, 16, 58 + cw + 3, 23, fill = ac)
    c.text("OUTLOOK", 60, 17, font = "5x7", color = WHITE if ac == FRAME else BLACK)
    c.text("7 DAYS", 58 + cw + 8, 18, font = "4x5", color = ICE)
    c.text(D["dn"][0] + " " + D["mon"] + " " + str(D["dd"][0]), RX, 18, font = "4x5", color = DIM, align = "right")
    lv, di = worst_week(p)
    if p["alerts"]:
        a = p["alerts"][0]
        msg, mc = a["event"].split(" ")[-1] + " " + fmt_t(a["onset"], D).split(" ")[0] + "-" + fmt_t(a["ends"], D).split(" ")[0], ac
    elif lv >= 1:
        msg, mc = LVN[lv] + " RISK " + D["dn"][di], P["lv"][lv]
    else:
        msg, mc = "ALL QUIET", QUIET
    nm = p["name"] + " " + p["st"]
    if 58 + c.text_width(nm, "4x5") + 10 > RX - c.text_width(msg, "4x5"):
        nm = p["name"]
    c.text(nm, 58, 25, font = "4x5", color = WHITE)
    c.text(msg, RX, 25, font = "4x5", color = mc, align = "right")
    frame(c, alert_color(D, P))

def week(c, ctx):
    D = fetch_all(ctx)
    if D["err"]:
        problem(c, D)
        return
    p, P = D["p"], pal(ctx)
    c.fill(BLACK)
    head(c, "STORM CHANCE", ICE, p["name"] + " " + p["st"])
    for i in range(7):
        d = p["days"][i]
        x = 2 + i * 27 + 13
        lv = level(d)
        c.text(D["dn"][i], x, 10, font = "4x5", color = WHITE if i > 0 else GOLD, align = "center")
        pc = d["minor"]
        col = P["lv"][max(lv, 1)] if pc >= 10 else "#3A4560"
        c.text(str(pc) + "%", x, 16, font = "6x8", color = col, align = "center")
        c.text(LVS[lv] if lv >= 0 else "-", x, 25, font = "4x5", color = P["lv"][lv] if lv >= 0 else "#3A4560", align = "center")
        if i < 6:
            c.line(2 + i * 27 + 27, 10, 2 + i * 27 + 27, 29, "#151C2C")
    frame(c, alert_color(D, P))

def snow(c, ctx):
    D = fetch_all(ctx)
    if D["err"]:
        problem(c, D)
        return
    p, P = D["p"], pal(ctx)
    c.fill(BLACK)
    c.text("SNOW", 2, 0, font = "6x8", color = ICE)
    c.text("ICE", 2, 9, font = "6x8", color = "#9FE0FF")
    c.text("ODDS", 2, 18, font = "6x8", color = ICE)
    quiet = True
    for d in range(3):
        for k in ["s4", "s8", "s12", "ice"]:
            if p["snow"][d][k] > 0:
                quiet = False
    c.line(38, 0, 38, 29, LINE)
    if quiet:
        c.text("NO HEAVY SNOW OR ICE", 44, 1, font = "5x7", color = QUIET)
        t = D["dn"][0] + "-" + D["dn"][2] + " FOR " + p["name"]
        if 44 + c.text_width(t, "4x5") > RX:
            t = D["dn"][0] + "-" + D["dn"][2]
        c.text(t, 44, 10, font = "4x5", color = DIM)
        n = p.get("near_snow")
        if n:
            c.text("NEAREST 8 IN+ ODDS", 44, 17, font = "4x5", color = ICE)
            c.text(n["name"] + " " + n["st"] + "  " + fmt_mi(n["mi"]) + " MI " + n["dir"], 44, 24, font = "4x5", color = WHITE)
        frame(c, alert_color(D, P))
        return
    labs = ["4 IN+", "8 IN+", "12 IN+", "ICE .25+"]
    keys = ["s4", "s8", "s12", "ice"]
    for r in range(4):
        c.text(labs[r], 42, 7 + r * 6, font = "4x5", color = WHITE if r < 3 else "#9FE0FF")
    for d in range(3):
        x = 100 + d * 35
        c.text(D["dn"][d], x, 0, font = "4x5", color = GOLD if d == 0 else DIM, align = "center")
        for r in range(4):
            v = p["snow"][d][keys[r]]
            c.text(SNOWCAT[v], x, 7 + r * 6, font = "4x5", color = P["snow"][v], align = "center")
    c.line(39, 5, 190, 5, LINE)
    frame(c, alert_color(D, P))

def impacts(c, ctx):
    D = fetch_all(ctx)
    if D["err"]:
        problem(c, D)
        return
    p, P = D["p"], pal(ctx)
    c.fill(BLACK)
    c.text("IMPACT", 2, 0, font = "6x8", color = ICE)
    c.text("ODDS", 2, 9, font = "6x8", color = ICE)
    c.text("7 DAYS", 2, 19, font = "4x5", color = DIM)
    top = 0
    for j in range(7):
        top = max(top, p["days"][j]["minor"])
    if top < 10:
        c.line(44, 0, 44, 29, LINE)
        c.text("NO IMPACTS EXPECTED", 48, 1, font = "5x7", color = QUIET)
        t = "UNDER 10% ALL WEEK FOR " + p["name"]
        if 48 + c.text_width(t, "4x5") > RX:
            t = "UNDER 10% ALL WEEK"
        c.text(t, 48, 10, font = "4x5", color = DIM)
        n = p.get("near")
        if n:
            c.text("NEAREST STORM RISK", 48, 17, font = "4x5", color = ICE)
            far = "  " + fmt_mi(n["mi"]) + " MI " + n["dir"]
            t = n["name"] + " " + n["st"] + far
            if 48 + c.text_width(t, "4x5") > RX:
                t = n["name"] + far
            c.text(t, 48, 24, font = "4x5", color = WHITE)
            c.text(str(n["p"]) + "% " + D["dn"][n["day"]], RX, 17, font = "4x5", color = P["lv"][1], align = "right")
        frame(c, alert_color(D, P))
        return
    c.text("PEAK DAY", 2, 25, font = "4x5", color = DIM)
    for i in range(5):
        k = LVK[i]
        best, bd = 0, 0
        for j in range(7):
            if p["days"][j][k] > best:
                best, bd = p["days"][j][k], j
        y = 1 + i * 6
        c.text(LVN[i], 50, y, font = "4x5", color = P["lv"][i])
        c.rect(94, y, 156, y + 3, fill = "#121A2A")
        if best > 0:
            c.rect(94, y, 94 + max(1, best * 62 // 100), y + 3, fill = P["lv"][i])
        c.text(str(best) + "%", 172, y, font = "4x5", color = WHITE if best > 0 else "#3A4560", align = "right")
        c.text(D["dn"][bd] if best > 0 else "", RX, y, font = "4x5", color = DIM, align = "right")
    frame(c, alert_color(D, P))

def alerts(c, ctx):
    D = fetch_all(ctx)
    if D["err"]:
        problem(c, D)
        return
    p, P = D["p"], pal(ctx)
    c.fill(BLACK)
    if not p["alerts"]:
        head(c, "WINTER ALERTS", ICE, p["name"] + " " + p["st"])
        if p["alerts_ok"]:
            c.text("NONE FOR YOU", 2, 11, font = "6x8", color = QUIET)
        else:
            c.text("ALERTS UNAVAILABLE", 2, 11, font = "6x8", color = WHITE)
        n = 0
        for k in D["counts"]:
            n += D["counts"][k]
        c.text(str(n) + " WINTER ALERTS ACROSS THE US", 2, 22, font = "4x5", color = DIM)
        frame(c, alert_color(D, P))
        return
    a = p["alerts"][0]
    col = P["lv"][3] if "WARNING" in a["event"] else (P["lv"][2] if "WATCH" in a["event"] else P["lv"][1])
    c.rect(2, 0, 189, 8, fill = col)
    c.text(a["event"], 96, 1, font = "5x7", color = BLACK, align = "center")
    when = fmt_t(a["onset"], D) + " - " + fmt_t(a["ends"], D)
    c.text(when, 2, 11, font = "5x7", color = WHITE)
    amt = a["amt"]
    if 2 + c.text_width(when, "5x7") + 8 > RX - c.text_width(amt, "5x7"):
        amt = amt.replace("UP TO ", "TO ")
    c.text(amt, RX, 11, font = "5x7", color = ICE, align = "right")
    wh = ""
    for wd in a["where"].split(" "):
        t = (wh + " " + wd).strip()
        if c.text_width(t, "4x5") > RX - 2:
            break
        wh = t
    c.text(wh.rstrip(" ,"), 2, 19, font = "4x5", color = DIM)
    extra = []
    if a["blowing"]:
        extra.append("BLOWING SNOW")
    if a["gust"]:
        extra.append(a["gust"])
    if a["impact"]:
        extra.append(a["impact"])
    line = ""
    for e in extra:
        t = (line + "  " + e).strip()
        if c.text_width(t, "4x5") <= RX - 2:
            line = t
    c.text(line, 2, 25, font = "4x5", color = "#9FD3FF")
    frame(c, alert_color(D, P))

def rank_text(ct):
    lv = 3 if ct["major"] >= 10 else (2 if ct["mod"] >= 30 else 1)
    pc = ct["major"] if lv == 3 else (ct["mod"] if lv == 2 else ct["minor"])
    return lv, pc

def us_map(c, ctx):
    D = fetch_all(ctx)
    if D["err"]:
        problem(c, D)
        return
    p, P = D["p"], pal(ctx)
    c.fill(BLACK)
    draw_map(c, D, 2, 1, p, P, False)
    x = 59
    c.text("THIS WEEK", x, 0, font = "5x7", color = ICE)
    k = D["counts"]
    c.text(str(k.get("Winter Storm Warning", 0)) + " WARNINGS", RX, 1, font = "4x5", color = P["lv"][3], align = "right")
    c.line(x, 8, 190, 8, LINE)
    if not D["cities"]:
        c.text("NO WINTER STORMS", x, 12, font = "5x7", color = QUIET)
        c.text("EXPECTED IN THE LOWER 48", x, 22, font = "4x5", color = DIM)
    for i in range(min(3, len(D["cities"]))):
        ct = D["cities"][i]
        y = 10 + i * 7
        lv, pc = rank_text(ct)
        right = LVS[lv] + " " + str(pc) + "% " + D["dn"][ct["day"]]
        rx = RX - c.text_width(right, "4x5")
        nm = ct["name"].upper() + " " + ct["st"]
        if c.text_width(nm, "4x5") > rx - x - 9:
            nm = ct["name"].upper()
        for _ in range(len(nm)):
            if c.text_width(nm, "4x5") <= rx - x - 9:
                break
            nm = nm[:-1]
        c.text(str(i + 1), x, y, font = "4x5", color = GOLD)
        c.text(nm.rstrip(" "), x + 6, y, font = "4x5", color = WHITE)
        c.text(right, RX, y, font = "4x5", color = P["lv"][lv], align = "right")
    frame(c, alert_color(D, P))

def hot_spots(c, ctx):
    D = fetch_all(ctx)
    if D["err"]:
        problem(c, D)
        return
    P = pal(ctx)
    c.fill(BLACK)
    head(c, "HOT SPOTS", ICE, "MODERATE+ IMPACT ODDS")
    if not D["cities"]:
        c.text("NONE THIS WEEK", 2, 12, font = "6x8", color = QUIET)
        c.text("NO TOWN ON OUR LIST HAS A STORM RISK", 2, 23, font = "4x5", color = DIM)
        frame(c, alert_color(D, P))
        return
    for i in range(min(6, len(D["cities"]))):
        ct = D["cities"][i]
        col, row = i // 3, i % 3
        x = 2 + col * 95
        y = 11 + row * 7
        c.text(str(i + 1), x, y, font = "4x5", color = GOLD)
        pct = str(ct["mod"]) + "%"
        nm = ct["name"].upper() + " " + ct["st"]
        room = 91 - c.text_width(pct, "4x5") - 8 - 6
        if c.text_width(nm, "4x5") > room:
            nm = ct["name"].upper()
        for _ in range(len(nm)):
            if c.text_width(nm, "4x5") <= room:
                break
            nm = nm[:-1]
        c.text(nm.rstrip(" "), x + 6, y, font = "4x5", color = WHITE)
        c.text(str(ct["mod"]) + "%", x + 91, y, font = "4x5", color = P["lv"][2] if ct["mod"] >= 30 else P["lv"][1], align = "right")
    if len(D["cities"]) > 3:
        c.line(96, 10, 96, 29, "#151C2C")
    frame(c, alert_color(D, P))

def wpc(c, ctx):
    D = fetch_all(ctx)
    if D["err"]:
        problem(c, D)
        return
    c.fill(BLACK)
    w = D["wpc"]
    if not w.get("main"):
        head(c, "WPC SAYS", ICE, "")
        c.text("NO HEAVY SNOW DISCUSSION", 2, 11, font = "5x7", color = QUIET)
        c.text("WPC WRITES IT MID-SEP TO MID-MAY", 2, 22, font = "4x5", color = DIM)
        frame(c, alert_color(D, pal(ctx)))
        return
    head(c, "WPC SAYS", ICE, w["issued"])
    words = w["main"].split(" ")
    lines, cur = [], ""
    for wd in words:
        t = (cur + " " + wd).strip()
        if c.text_width(t, "4x5") > RX - 2:
            lines.append(cur)
            cur = wd
        else:
            cur = t
    lines.append(cur)
    for i in range(min(3, len(lines))):
        c.text(lines[i], 2, 11 + i * 6, font = "4x5", color = WHITE)
    frame(c, alert_color(D, pal(ctx)))
