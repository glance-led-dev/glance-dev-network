# Buoy Watch: one NOAA buoy, five pages. Draws at 64x32 or 192x32 from c.width.

NDBC = "https://www.ndbc.noaa.gov/"
HEAD = {"User-Agent": "glance-buoy-watch"}
FRESH_H = 3.0  # older readings are marked with their age; a buoy silent this long is offline
BACK_H = 120.0  # how far back to look for the last time a reading came in

AQUA = "#4FC3F7"
INK = "#FFFFFF"
DIM = "#8FB4CC"
GOLD = "#FFD24A"
ORANGE = "#FF9A4A"
GREEN = "#5BE0B0"
RULE = "#24465C"
RING = "#2E5570"
SHADE = "#06263F"

POINTS = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
ZONES = {"EST": -5, "EDT": -4, "CST": -6, "CDT": -5, "MST": -7, "MDT": -6, "PST": -8, "PDT": -7, "AST": -4, "ADT": -3, "AKST": -9, "AKDT": -8, "HST": -10, "HAST": -10, "HADT": -9, "HDT": -9, "SST": -11, "ChST": 10}  # GMT is left out: those readings show their age instead
SHORTER = [["BEACH", "BCH"], ["ISLAND", "IS"], ["HARBOR", "HBR"], ["HEIGHTS", "HTS"], ["STRAIT", "STR"], ["ENTRANCE", "ENTR"], ["CENTRAL ", "CEN "], ["POINT", "PT"], ["NORTH ", "N "], ["SOUTH ", "S "]]
PLAIN = {"Á": "A", "À": "A", "Ä": "A", "É": "E", "È": "E", "Í": "I", "Ó": "O", "Ö": "O", "Ú": "U", "Ü": "U", "Ñ": "N", "Ç": "C", "ʻ": "'", "’": "'"}

# Town centers, where the official point sits offshore or far from downtown.
CENTERS = {
    "ANCHORAGE, AK": [61.218, -149.900],
    "BILOXI, MS": [30.396, -88.885],
    "CORDOVA, AK": [60.543, -145.759],
    "CORPUS CHRISTI, TX": [27.801, -97.396],
    "ELFIN COVE, AK": [58.194, -136.343],
    "EMERALD ISLE, NC": [34.678, -76.951],
    "FIRE ISLAND, NY": [40.648, -73.146],
    "GALVESTON, TX": [29.301, -94.798],
    "GRAND ISLE, LA": [29.237, -89.987],
    "KARLUK, AK": [57.569, -154.455],
    "NEW YORK, NY": [40.714, -74.006],
    "PANAMA CITY BEACH, FL": [30.177, -85.805],
    "PORT ARTHUR, TX": [29.885, -93.942],
    "PORTLAND, ME": [43.657, -70.259],
    "SAN DIEGO, CA": [32.716, -117.165],
    "SAN FRANCISCO, CA": [37.775, -122.419],
    "SAN JUAN, PR": [18.466, -66.106],
    "SANIBEL, FL": [26.449, -82.022],
    "SARGENT, TX": [28.835, -95.665],
    "SITKA, AK": [57.053, -135.331],
    "VIRGINIA BEACH, VA": [36.853, -75.978],
    "YAKUTAT, AK": [59.547, -139.727],
}

BUOY = ["....Y....", "....W....", "...WWW...", "...W.W...", "..WWWWW..", ".RRRRRRR.", "RRRRRRRRR", "OOOOOOOOO", ".OOOOOOO."]
BUOY_COLORS = {"Y": GOLD, "W": "#DDE6EE", "R": "#FF5040", "O": "#FFC23C"}

# Multipliers from the feed's meters and meters per second.
UNITS = {
    "Imperial": {"h": 3.28084, "ht": "FT", "w": 2.23694, "wt": "MPH", "d": 1609.34, "dt": "MI", "c": False, "h24": False},
    "Metric": {"h": 1.0, "ht": "M", "w": 3.6, "wt": "KM/H", "d": 1000.0, "dt": "KM", "c": True, "h24": True},
    "Nautical": {"h": 3.28084, "ht": "FT", "w": 1.94384, "wt": "KT", "d": 1852.0, "dt": "NM", "c": False, "h24": True},
}

# ---------- colors and numbers

HEX = "0123456789ABCDEF"

def rgb(h):
    return [int(h[i:i + 2], 16) for i in (1, 3, 5)]

def mix(a, b, t):
    p, q = rgb(a), rgb(b)
    out = "#"
    for i in range(3):
        v = int(p[i] + (q[i] - p[i]) * t + 0.5)
        out += HEX[v // 16] + HEX[v % 16]
    return out

TEMPS = [[32, "#5B7CFF"], [50, "#3FB8FF"], [62, "#35E0C8"], [72, "#7BE05A"], [80, "#FFC83C"], [90, "#FF6A3C"]]

def temp_color(f):
    if f <= TEMPS[0][0]:
        return TEMPS[0][1]
    for i in range(len(TEMPS) - 1):
        a, b = TEMPS[i], TEMPS[i + 1]
        if f <= b[0]:
            return mix(a[1], b[1], (f - a[0]) / (b[0] - a[0]))
    return TEMPS[-1][1]

def near_int(v):
    return int(math.floor(v + 0.5))

def one(v):
    n = near_int(v * 10)
    return "%d.%d" % (n // 10, n % 10)

def tall(v):
    return one(v) if v < 9.95 else str(near_int(v))

def two_digits(n):
    return ("0" + str(n))[-2:]

def num(s):
    s = str(s).strip()
    body = s[1:] if s[:1] in ("-", "+") else s
    parts = body.split(".")
    if body == "" or len(parts) > 2:
        return None
    for p in parts:
        if p != "" and not p.isdigit():
            return None
    if parts[0] == "" and (len(parts) == 1 or parts[1] == ""):
        return None
    return float(s)

def compass(deg):
    return POINTS[int(math.floor(deg / 22.5 + 0.5)) % 16]

def clean(s):
    out = ""
    for ch in str(s).upper().elems():
        out += PLAIN.get(ch, ch)
    return out

# ---------- data

def get(url, ttl):
    return http.get(url, headers = HEAD, ttl_seconds = ttl)

def epoch(y, m, d, hh, mm):
    yy = y - 1 if m <= 2 else y
    era = yy // 400
    yoe = yy - era * 400
    doy = (153 * (m + (-3 if m > 2 else 9)) + 2) // 5 + d - 1
    days = era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468
    return days * 86400 + hh * 3600 + mm * 60

def table(body, now, hours):
    # Rows newest first as [age in hours, columns], back to the given age.
    rows = []
    for ln in body.split("\n"):
        if ln[:1] in ("", "#"):
            continue
        p = ln.split()
        if len(p) < 12 or not (p[0] + p[1] + p[2] + p[3] + p[4]).isdigit():
            continue
        age = (now - epoch(int(p[0]), int(p[1]), int(p[2]), int(p[3]), int(p[4]))) / 3600.0
        if age > hours:
            break
        rows.append([age, p])
    return rows

def latest(rows, i):
    # The last time this reading came in: [value, columns, age in hours].
    for r in rows:
        v = num(r[1][i]) if i < len(r[1]) else None
        if v != None:
            return [v, r[1], r[0]]
    return None

def history(rows, i, k):
    out = []
    for r in rows:
        if r[0] > 24.5:
            break
        v = num(r[1][i]) if i < len(r[1]) else None
        if v != None:
            out.append([r[0], v * k])
    return out

def between(s, a, b):
    i = s.find(a)
    if i < 0:
        return ""
    j = s.find(b, i + len(a))
    return s[i + len(a):j] if j >= 0 else ""

def trim_deg(v):
    s = str(num(v))
    return s[:-2] if s.endswith(".0") else s

def position(station):
    # [lat, lon, hours from UTC, NOAA's name]; the full station list covers buoys that are offline.
    r = get(NDBC + "data/latest_obs/" + station.lower() + ".rss", 1800)
    if r["status_code"] == 200:
        p = between(r["body"], "<georss:point>", "</georss:point>").split()
        tz = None
        for w in between(r["body"], "<strong>", "</strong>").split():
            tz = ZONES.get(w, tz)
        if len(p) == 2 and num(p[0]) != None and num(p[1]) != None:
            name = between(r["body"], "<title>Station ", "</title>")
            return [p[0], p[1], tz, name[name.find(" - ") + 3:] if name.find(" - ") >= 0 else ""]
    r = get(NDBC + "activestations.xml", 86400)
    if r["status_code"] != 200:
        return None
    tag = between(r["body"], '<station id="' + station.lower() + '"', ">")
    la, lo = between(tag, 'lat="', '"'), between(tag, 'lon="', '"')
    if num(la) == None or num(lo) == None:
        return "unknown"
    return [la, lo, None, between(tag, ' name="', '"')]

def bearing(lat1, lon1, lat2, lon2):
    # Meters and compass degrees from the first point to the second.
    a, b, d = math.radians(lat1), math.radians(lat2), math.radians(lon2 - lon1)
    h = math.pow(math.sin((b - a) / 2), 2) + math.cos(a) * math.cos(b) * math.pow(math.sin(d / 2), 2)
    y = math.sin(d) * math.cos(b)
    x = math.cos(a) * math.sin(b) - math.sin(a) * math.cos(b) * math.cos(d)
    return 12742000.0 * math.asin(min(1.0, math.sqrt(h))), (math.degrees(math.atan2(y, x)) + 360.0) % 360.0

def place(station, pos, U):
    # Distance and direction from the nearest US town, or NOAA's own name out of its reach.
    tag = "BUOY " + station
    if pos == None or pos == "unknown":
        return {"far": "", "town": tag, "st": ""}
    r = get("https://api.weather.gov/points/" + trim_deg(pos[0]) + "," + trim_deg(pos[1]), 604800)
    j = r["json"] if r["status_code"] == 200 else None
    rel = ((j or {}).get("properties") or {}).get("relativeLocation") or {}
    p = rel.get("properties") or {}
    at = (rel.get("geometry") or {}).get("coordinates") or []
    if p.get("city") and len(at) == 2:
        town, st = clean(p["city"]), clean(p.get("state") or "")
        town = town.replace("URBAN HONOLULU", "HONOLULU").replace("BARNSTABLE TOWN", "BARNSTABLE")
        mid = CENTERS.get(town + ", " + st) or [at[1], at[0]]
        dist, brg = bearing(mid[0], mid[1], num(pos[0]), num(pos[1]))
        n = near_int(dist / U["d"])
        far = "%d %s %s OF" % (n, U["dt"], compass(brg)) if n >= 1 else "NEAR"
        return {"far": far, "town": town, "st": st}
    return named(station, pos[3], U)

DIRS = {"NORTH": "N", "SOUTH": "S", "EAST": "E", "WEST": "W", "NORTHEAST": "NE", "NORTHWEST": "NW", "SOUTHEAST": "SE", "SOUTHWEST": "SW"}

def named(station, name, U):
    # NOAA names read "NE BAHAMAS - 350 NM ENE of Nassau, Bahamas" or just "Halibut Bank".
    tag = "BUOY " + station
    name = clean(name.replace("&quot;", "").replace("&amp;", "&").split("(")[0])
    w = name.replace("NM ", " NM ").split()
    for i in range(1, len(w) - 2):
        way = DIRS.get(w[i + 1], w[i + 1])
        if w[i] == "NM" and w[i - 1].isdigit() and way in POINTS:
            rest = w[i + 3:] if w[i + 2] == "OF" else w[i + 2:]
            spot = " ".join(rest).split(", ")
            n = near_int(int(w[i - 1]) * 1852.0 / U["d"])
            if spot[0] != "":
                return {"far": "%d %s %s OF" % (n, U["dt"], way), "town": spot[0], "st": ", ".join(spot[1:])}
    if len(w) > 1 and w[-1] == "BUOY":
        w = w[:-1]
    full = " ".join(w)
    if full == "":
        return {"far": "", "town": tag, "st": ""}
    if len(full) <= 14:
        return {"far": tag, "town": full, "st": ""}
    k = len(w) - 1
    for i in range(len(w) - 1, 0, -1):
        if len(" ".join(w[i:])) <= 14:
            k = i
    return {"far": " ".join(w[:k]), "town": " ".join(w[k:]), "st": "", "full": full}

def fetch(ctx):
    raw = str(ctx.inputs.get("station", "") or "").strip().upper()
    station = "".join([ch for ch in raw.elems() if ch.isalnum()])
    if station == "":
        return {"err": ["NO BUOY", "SET", "ADD A NUMBER"]}
    U = UNITS.get(ctx.inputs.get("units", "Imperial"), UNITS["Imperial"])
    now = ctx.now.unix
    base = NDBC + "data/5day2/" + station + "_5day"
    r = get(base + ".txt", 600)
    if r["status_code"] not in (200, 404):
        return {"err": ["NOAA IS", "DOWN", "TRYING AGAIN"]}
    obs = table(r["body"], now, BACK_H) if r["status_code"] == 200 else []
    pos = position(station)
    if pos == "unknown" and len(obs) == 0:
        return {"err": ["NO SUCH", "BUOY", "CHECK NUMBER"]}
    B = {"err": None, "place": place(station, pos, U), "U": U, "tz": pos[2] if type(pos) == "list" else None, "now": now}
    B["wave"] = latest(obs, 8)
    B["wind"] = latest(obs, 6)
    B["every"] = near(latest(obs, 9), B["wave"])
    B["from"] = near(latest(obs, 11), B["wave"])
    B["air"] = latest(obs, 13)
    B["water"] = latest(obs, 14)
    B["waves24"] = history(obs, 8, U["h"])
    B["wind24"] = history(obs, 6, U["w"])
    B["swell"], B["chop"], B["spec_age"] = None, None, None
    if B["wave"] != None:
        s = get(base + ".spec", 600)
        for row in (table(s["body"], now, BACK_H) if s["status_code"] == 200 else []):
            a, b = part(row[1], 6, 7, 10, U), part(row[1], 8, 9, 11, U)
            if a != None or b != None:
                B["swell"], B["chop"], B["spec_age"] = a, b, row[0]
                break
    ages = [B[k][2] for k in ("wave", "wind", "air", "water") if B[k] != None]
    B["off"] = len(ages) == 0 or min(ages) > FRESH_H
    return B

def near(a, b):
    # A wave detail counts only if it came within 3 hours of the wave height.
    return a[0] if a != None and b != None and abs(a[2] - b[2]) <= FRESH_H else None

def part(p, h, s, d, U):
    if num(p[h]) == None or num(p[s]) == None or p[d] not in POINTS:
        return None
    return [num(p[h]) * U["h"], near_int(num(p[s])), p[d]]

# ---------- drawing

def wide(c):
    return c.width >= 128

def put(c, t, x, y, font = "4x5", color = DIM, align = "left"):
    c.text_stroke(t, x, y, font = font, color = color, stroke = "#000000", align = align)

def edges(c, color):
    if wide(c):
        c.rect(0, 0, 0, 31, fill = color)
        c.rect(c.width - 1, 0, c.width - 1, 31, fill = color)

def buoy_art(c, x, y):
    for j in range(len(BUOY)):
        row = BUOY[j]
        for i in range(len(row)):
            if row[i] != ".":
                c.pixel(x + i, y + j, BUOY_COLORS[row[i]])

SEA = ["#E8FAFF", "#59C6F2"] + [mix("#1F7FC4", "#0A2F5C", i / 5.0) for i in range(6)]

def sea(c, m):
    # Taller waves draw taller and farther apart, kept below the numbers.
    h = m * 3.28084
    amp = min(3.4, max(0.6, 0.5 + h * 0.24))
    span = 13.0 + min(14.0, h * 1.3)
    top = []
    for x in range(c.width):
        k = 0.5 + 0.5 * math.cos(2 * math.pi * (x + 3) / span)
        y = near_int(28.4 - amp * (2 * math.pow(k, 1.6) - 1))
        top.append(y)
        for v in range(y, 32):
            c.pixel(x, v, SEA[v - y])
    return top

def arrow(c, cx, cy, r, src, color):
    # Points the way the wind or swell is moving.
    a = math.radians(POINTS.index(src) * 22.5 + 180)
    ux, uy = math.sin(a), -math.cos(a)
    shaft = 0.6 if r < 9 else 1.1
    for y in range(-r, r + 1):
        for x in range(-r, r + 1):
            d = math.sqrt(x * x + y * y)
            if d >= r - 0.5 and d < r + 0.5:
                c.pixel(cx + x, cy + y, RING)
            u = x * ux + y * uy
            v = abs(y * ux - x * uy)
            if (u >= 0 and u <= r - 2 and v <= (r - 2 - u) * 0.7 + 0.2) or (u < 0 and u >= 2 - r and v <= shaft):
                c.pixel(cx + x, cy + y, color)

def sea_state(m):
    for s in [[0.1, "CALM"], [0.5, "SMOOTH"], [1.25, "SLIGHT"], [2.5, "MODERATE"], [4.0, "ROUGH"], [6.0, "VERY ROUGH"], [9.0, "HIGH"]]:
        if m <= s[0]:
            return s[1]
    return "VERY HIGH"

def fit(c, forms, font, room):
    for t in forms:
        if c.text_width(t, font) <= room:
            return t
    t = forms[-1]
    for n in range(len(t), 0, -1):
        if c.text_width(t[:n].strip(), font) <= room:
            return t[:n].strip()
    return ""

def town_forms(p):
    short = p["town"]
    for s in SHORTER:
        short = short.replace(s[0], s[1])
    st = ", " + p["st"] if p["st"] != "" else ""
    return [p["town"] + st, short + st, p["town"], short]

def two_lines(c, p, x, y1, y2, room, align, col1, col2):
    if p["far"] != "":
        put(c, fit(c, [p["far"]], "4x5", room), x, y1, "4x5", col1, align)
    put(c, fit(c, town_forms(p), "4x5", room), x, y2, "4x5", col2, align)

def where(p):
    # A comma joins a buoy number to its name; "OF" and "NEAR" read straight on.
    if p.get("full"):
        return [p["full"]]
    if p["far"] == "":
        return [p["town"]]
    gap = " " if p["far"].endswith("OF") or p["far"] == "NEAR" else ", "
    return [p["far"] + gap + t for t in town_forms(p)]

def header(c, p, right, rcolor):
    # Place on the left of a wide page, sea state on the right, always 8 px apart.
    names = where(p)
    for font, forms, tags in [["5x7", names[:1], right[:1]], ["4x5", names[:1], right], ["4x5", names, right[-1:]]]:
        for tag in tags:
            room = 182 - 8 - c.text_width(tag, "5x7")
            for t in forms:
                if c.text_width(t, font) <= room:
                    put(c, t, 5, 1 if font == "5x7" else 2, font, AQUA)
                    put(c, tag, 187, 1, "5x7", rcolor, "right")
                    return
    put(c, fit(c, names, "4x5", 182), 5, 2, "4x5", AQUA)

def error(c, e):
    if wide(c):
        put(c, e[0] + " " + e[1], 96, 8, "8x12", INK, "center")
        put(c, e[2], 96, 24, "4x5", DIM, "center")
    else:
        put(c, e[0], 32, 4, "5x7", INK, "center")
        put(c, e[1], 32, 13, "5x7", INK, "center")
        put(c, e[2], 32, 25, "4x5", DIM, "center")
    edges(c, ORANGE)

def ago(age):
    return "%dH AGO" % near_int(age) if age < 23.5 else "%dD AGO" % max(1, near_int(age / 24.0))

def stamp(c, B, age):
    # [text, color]: the local time of a fresh reading, or how old a stale one is.
    if age > FRESH_H:
        return [ago(age), ORANGE]
    if B["tz"] == None:
        return ["%dM%s" % (near_int(age * 60), " AGO" if wide(c) else ""), DIM]
    m = int(math.floor((B["now"] - age * 3600.0) / 60.0 + 0.5)) + B["tz"] * 60
    h = (m // 60) % 24
    if B["U"]["h24"]:
        return ["%s:%s" % (two_digits(h), two_digits(m % 60)), DIM]
    t = "%d:%s" % ((h + 11) % 12 + 1, two_digits(m % 60))
    return [t + (" PM" if h >= 12 else " AM") if wide(c) else t, DIM]

def last_seen(c, B, title):
    # The last value behind an OFFLINE page, such as "3.0FT 5H AGO".
    U = B["U"]
    if title == "WIND" and B["wind"] != None:
        return "%d%s %s" % (near_int(B["wind"][0] * U["w"]), U["wt"], ago(B["wind"][2]))
    if title == "WAVES" and B["wave"] != None:
        return tall(B["wave"][0] * U["h"]) + U["ht"] + " " + ago(B["wave"][2])
    if title == "SWELL" and B["swell"] != None:
        return tall(B["swell"][0]) + U["ht"] + " " + ago(B["spec_age"])
    if title == "WATER + AIR":
        for k in ("water", "air"):
            if B[k] != None:
                f = B[k][0] if U["c"] else B[k][0] * 1.8 + 32
                return "%s%d%s %s" % (k.upper() + " " if wide(c) else "", near_int(f), "C" if U["c"] else "F", ago(B[k][2]))
    ages = [B[k][2] for k in ("wave", "wind", "air", "water") if B[k] != None]
    return ("LAST REPORT " if wide(c) else "LAST ") + ago(min(ages)) if len(ages) > 0 else "NO READINGS"

def off_line(t):
    if t == "NO READINGS":
        return "NO READINGS IN THE LAST 5 DAYS"
    return t if t.startswith("LAST") else "LAST READING: " + t

def missing(c, B, title, color):
    # OFFLINE when the buoy is silent, NOT REPORTED when it just lacks this reading.
    off = B["off"]
    sub = last_seen(c, B, title) if off else "BY THIS BUOY"
    if wide(c):
        buoy_art(c, 12, 10)
        c.rect(5, 20, 27, 20, fill = RULE)
        put(c, title, 38, 2, "5x7", color)
        put(c, "OFFLINE" if off else "NOT REPORTED", 38, 11, "8x12", INK)
        put(c, off_line(sub) if off else "BY THIS BUOY IN THE LAST 5 DAYS", 38, 26)
        edges(c, ORANGE if off else color)
        return
    put(c, title, 32, 1, "4x5", color, "center")
    if off:
        put(c, "OFFLINE", 32, 12, "5x7", INK, "center")
    else:
        put(c, "NOT", 32, 8, "5x7", INK, "center")
        put(c, "REPORTED", 32, 16, "5x7", INK, "center")
    put(c, sub, 32, 26, "4x5", DIM, "center")

# ---------- pages

def sea_color(m):
    for s in [[0.5, "#4FE0B0"], [1.25, "#7BE05A"], [2.5, "#FFD040"], [4.0, "#FF9A40"], [6.0, "#FF5A46"]]:
        if m <= s[0]:
            return s[1]
    return "#FF50C8"

def waves(c, ctx):
    B = fetch(ctx)
    if B["err"]:
        return error(c, B["err"])
    p = B["place"]
    if B["wave"] == None or B["off"]:
        return no_waves(c, B)
    v, row, age = B["wave"]
    when = stamp(c, B, age)
    U = B["U"]
    top = sea(c, v)
    n = tall(v * U["h"])
    if wide(c):
        buoy_art(c, 9, min(top[10:17]) - 6)
        s = sea_state(v)
        header(c, p, [s + " SEAS", s], sea_color(v))
        put(c, n, 26, 9, "10x16", sea_color(v))
        put(c, U["ht"], 26 + c.text_width(n, "10x16") + 3, 18, "5x7")
        put(c, when[0], 82, 20, "4x5", when[1])
        per, d = B["every"], B["from"]
        if per != None:
            put(c, "EVERY %d SEC" % near_int(per), 187, 10, "5x7", INK, "right")
        if d != None:
            put(c, "FROM " + compass(d), 187, 19, "4x5", DIM, "right")
        edges(c, sea_color(v))
    else:
        if age <= FRESH_H:
            put(c, when[0], 1, 14, "4x5", when[1])
            buoy_art(c, 3, min(top[4:11]) - 6)
        else:
            put(c, when[0].split(" ")[0], 1, 14, "4x5", when[1])
            put(c, "AGO", 1, 20, "4x5", when[1])
        two_lines(c, p, 63, 1, 7, 62, "right", DIM, AQUA)
        put(c, U["ht"], 63, 18, "5x7", DIM, "right")
        put(c, n, 61 - c.text_width(U["ht"], "5x7"), 13, "8x12", sea_color(v), "right")

def no_waves(c, B):
    p = B["place"]
    off = B["off"]
    if wide(c):
        buoy_art(c, 12, 14)
        c.rect(5, 24, 27, 24, fill = RULE)
        t = where(p)
        big = c.text_width(t[0], "5x7") <= 182
        put(c, t[0] if big else fit(c, t, "4x5", 182), 5, 1 if big else 2, "5x7" if big else "4x5", AQUA)
        put(c, "OFFLINE" if off else "NOT REPORTED", 38, 11, "8x12", INK)
        put(c, off_line(last_seen(c, B, "WAVES")) if off else "WAVES, BY THIS BUOY", 38, 26)
        edges(c, ORANGE if off else AQUA)
    else:
        two_lines(c, p, 32, 1, 7, 62, "center", DIM, AQUA)
        if off:
            put(c, "OFFLINE", 32, 15, "5x7", INK, "center")
            put(c, last_seen(c, B, "WAVES"), 32, 26, "4x5", DIM, "center")
        else:
            put(c, "WAVES", 32, 14, "4x5", GOLD, "center")
            put(c, "NOT", 32, 20, "4x5", INK, "center")
            put(c, "REPORTED", 32, 26, "4x5", INK, "center")

def swell_half(c, x, title, s, color, U):
    put(c, title, x + 28, 2, "4x5", color)
    if s == None:
        c.rect(x + 6, 16, x + 16, 16, fill = RING)
        put(c, "NOT", x + 28, 10, "5x7", INK)
        put(c, "REPORTED", x + 28, 19, "5x7", INK)
        return
    arrow(c, x + 11, 16, 11, s[2], color)
    n = tall(s[0])
    put(c, n, x + 28, 9, "8x12", INK)
    put(c, U["ht"], x + 28 + c.text_width(n, "8x12") + 2, 16)
    put(c, fit(c, ["%d SEC FROM %s" % (s[1], s[2]), "%d SEC, %s" % (s[1], s[2])], "4x5", 60), x + 28, 25)

def swell(c, ctx):
    B = fetch(ctx)
    if B["err"]:
        return error(c, B["err"])
    s = B["swell"]
    when = stamp(c, B, B["spec_age"]) if B["spec_age"] != None else ["", DIM]
    old = when[1] == ORANGE
    if wide(c):
        if B["off"] or (s == None and B["chop"] == None):
            return missing(c, B, "SWELL", AQUA)
        swell_half(c, 5, "SWELL", s, AQUA, B["U"])
        swell_half(c, 101, "WIND CHOP", B["chop"], GREEN, B["U"])
        put(c, when[0] if old or B["tz"] == None else when[0].split(" ")[0], 92, 2, "4x5", when[1], "right")
        c.rect(96, 4, 96, 27, fill = RULE)
        edges(c, AQUA)
        return
    if s == None or B["off"]:
        return missing(c, B, "SWELL", AQUA)
    arrow(c, 11, 16 if old else 18, 10, s[2], AQUA)
    n = tall(s[0])
    put(c, "SWELL", 26, 1, "4x5", AQUA)
    put(c, n, 26, 7, "8x12", INK)
    put(c, B["U"]["ht"], 26 + c.text_width(n, "8x12") + 2, 14)
    put(c, "%d SEC" % s[1], 26, 20, "4x5", GOLD)
    if old:
        put(c, when[0], 26, 26, "4x5", ORANGE)
        return
    put(c, when[0], 1, 1, "4x5", DIM)
    long = len(s[2]) > 2
    put(c, "FROM " + s[2], 63 if long else 26, 26, "4x5", DIM, "right" if long else "left")

def wind(c, ctx):
    B = fetch(ctx)
    if B["err"]:
        return error(c, B["err"])
    if B["wind"] == None or B["off"]:
        return missing(c, B, "WIND", GOLD)
    v, row, age = B["wind"]
    when = stamp(c, B, age)
    U = B["U"]
    n = str(near_int(v * U["w"]))
    d, g = num(row[5]), num(row[7])
    src = compass(d) if d != None else None
    gust = str(near_int(g * U["w"])) if g != None else None
    if wide(c):
        if src:
            arrow(c, 19, 16, 13, src, GOLD)
        put(c, n, 40, 2, "10x16", INK)
        put(c, U["wt"], 40 + c.text_width(n, "10x16") + 2, 11, "5x7")
        put(c, "FROM " + src if src else "WIND", 40, 23, "5x7", GOLD)
        put(c, when[0], 110, 3, "4x5", when[1], "right")
        c.rect(114, 4, 114, 27, fill = RULE)
        put(c, "GUSTS", 120, 4)
        put(c, gust or "NONE", 187, 2, "10x10" if gust else "5x7", ORANGE, "right")
        two_lines(c, B["place"], 187, 17, 25, 68, "right", DIM, AQUA)
        edges(c, GOLD)
    else:
        if src:
            arrow(c, 11, 12, 10, src, GOLD)
        big = c.text_width(n, "10x16") + 2 + c.text_width(U["wt"], "4x5") <= 38
        font = "10x16" if big else "8x12"
        put(c, n, 25, 1 if big else 3, font, INK)
        if len(n) < 3:
            put(c, U["wt"], 25 + c.text_width(n, font) + 2, 12 if big else 10)
        put(c, "GUST " + gust if gust else "NO GUSTS", 25, 19, "4x5", ORANGE)
        room = 60 - c.text_width(when[0], "4x5")
        put(c, fit(c, ["FROM " + src, src] if src else ["WIND"], "4x5", room), 1, 26, "4x5", GOLD)
        put(c, when[0], 63, 26, "4x5", when[1], "right")

def scale(c, x0, x1, y, f):
    for x in range(x0, x1 + 1):
        c.rect(x, y, x, y + 2, fill = temp_color(32 + 58.0 * (x - x0) / (x1 - x0)))
    x = x0 + near_int(max(0.0, min(1.0, (f - 32) / 58.0)) * (x1 - x0))
    x = max(x0 + 1, min(x1 - 1, x))
    c.rect(x - 1, y - 2, x + 1, y + 2, fill = INK)

def temps(c, ctx):
    B = fetch(ctx)
    if B["err"]:
        return error(c, B["err"])
    deg = [B[k][0] * 1.8 + 32 if B[k] != None else None for k in ("water", "air")]
    metric = B["U"]["c"]
    f = [None if d == None else near_int((d - 32) / 1.8 if metric else d) for d in deg]
    if B["off"] or (f[0] == None and f[1] == None):
        return missing(c, B, "WATER + AIR", AQUA)
    when = [stamp(c, B, B[k][2]) if B[k] != None else ["", DIM] for k in ("water", "air")]
    mark = deg[0] if deg[0] != None else deg[1]
    if wide(c):
        for i in range(2):
            x = [6, 104][i]
            name = ["WATER", "AIR"][i]
            put(c, name, x, 4, "5x7")
            put(c, when[i][0], x, 15, "4x5", when[i][1])
            x += max(c.text_width(name, "5x7"), c.text_width(when[i][0], "4x5")) + 5
            if f[i] == None:
                put(c, "NOT", x, 4, "5x7", INK)
                put(c, "REPORTED", x, 13, "5x7", INK)
            else:
                put(c, str(f[i]), x, 3, "10x16", temp_color(deg[i]))
                put(c, "C" if metric else "F", x + c.text_width(str(f[i]), "10x16") + 2, 3, "5x7")
        scale(c, 6, 185, 26, mark)
        edges(c, temp_color(mark))
    else:
        for i in range(2):
            x = [15, 48][i]
            put(c, ["WATER", "AIR"][i], x, 1, "4x5", DIM, "center")
            if f[i] == None:
                put(c, "NO", x, 10, "4x5", INK, "center")
                put(c, "DATA", x, 17, "4x5", INK, "center")
            else:
                t = str(f[i])
                if when[i][1] == ORANGE:
                    put(c, t, x, 7, "8x12", temp_color(deg[i]), "center")
                    put(c, fit(c, [when[i][0], when[i][0].split(" ")[0]], "4x5", 30), x, 21, "4x5", ORANGE, "center")
                    continue
                put(c, t, x, 8, "10x16" if c.text_width(t, "10x16") <= 29 else "8x12", temp_color(deg[i]), "center")
        c.rect(31, 3, 31, 23, fill = RULE)
        scale(c, 0, 63, 29, mark)

def trend(h, step):
    old = [p[1] for p in h if p[0] >= 5 and p[0] <= 7]
    if len(old) == 0 or h[0][0] > FRESH_H:
        return ""
    s = 0.0
    for v in old:
        s += v
    d = h[0][1] - s / len(old)
    return "RISING" if d >= step else ("FALLING" if d <= -step else "STEADY")

def graph(c, h, x0, x1, y0, y1, floor_top, cols):
    top = max(floor_top, max([p[1] for p in h]) * 1.12)
    shades = [cols[0]] + [mix(cols[1], cols[2], i / 24.0) for i in range(25)]
    for x in range(x0, x1 + 1):
        age = 24.0 * (x1 - x) / (x1 - x0)
        s, n = 0.0, 0
        closest = h[0]
        for p in h:
            if abs(p[0] - age) < abs(closest[0] - age):
                closest = p
            if abs(p[0] - age) <= 0.8:
                s += p[1]
                n += 1
        if n == 0:
            if abs(closest[0] - age) > FRESH_H:
                continue
            s, n = closest[1], 1
        y = near_int(y1 - (y1 - y0) * (s / n) / top)
        for v in range(y, y1 + 1):
            c.pixel(x, v, shades[v - y])

def clock(B, age):
    if B["tz"] == None:
        return "-%dH" % near_int(age)
    h = int(math.floor((B["now"] - age * 3600.0) / 3600.0 + B["tz"])) % 24
    if B["U"]["h24"]:
        return two_digits(h) + ":00"
    return "%d %s" % ((h + 11) % 12 + 1, "PM" if h >= 12 else "AM")

def day(c, ctx):
    B = fetch(ctx)
    if B["err"]:
        return error(c, B["err"])
    U = B["U"]
    sea_on = len(B["waves24"]) >= 6
    h = B["waves24"] if sea_on else B["wind24"]
    if len(h) < 6 or B["off"]:
        return missing(c, B, "LAST 24 HOURS", AQUA)
    name = "WAVES" if sea_on else "WIND"
    unit = U["ht"] if sea_on else U["wt"]
    color = AQUA if sea_on else GOLD
    cols = ["#BFF0FF", "#2089CC", "#0A2F5C"] if sea_on else ["#FFF0B0", "#C98A1E", "#3A2606"]
    show = tall if sea_on else (lambda v: str(near_int(v)))
    low_top = 0.45 * U["h"] if sea_on else 3.6 * U["w"]
    word = trend(h, 0.15 * U["h"] if sea_on else 1.8 * U["w"])
    hi, lo = h[0], h[0]
    for p in h:
        hi = p if p[1] > hi[1] else hi
        lo = p if p[1] < lo[1] else lo
    if wide(c):
        put(c, name + " 24 HOURS", 5, 1, "4x5", color)
        put(c, word, 118, 1, "4x5", GOLD if sea_on else INK, "right")
        graph(c, h, 5, 118, 9, 30, low_top, cols)
        fresh = h[0][0] <= FRESH_H
        for y, t, v, k, when in [[2, "NOW" if fresh else "LAST", h[0][1], INK, unit if fresh else clock(B, h[0][0])], [12, "HIGH", hi[1], ORANGE, clock(B, hi[0])], [22, "LOW", lo[1], AQUA, clock(B, lo[0])]]:
            put(c, t, 124, y + 1)
            put(c, show(v), 145, y, "5x7", k)
            put(c, when, 187, y + 1, "4x5", DIM, "right")
        edges(c, color)
    else:
        put(c, name, 1, 1, "4x5", color)
        put(c, word, 63, 1, "4x5", GOLD if sea_on else INK, "right")
        graph(c, h, 0, 63, 9, 31, low_top, cols)
        c.text_stroke("HIGH " + show(hi[1]) + unit, 32, 25, font = "4x5", color = INK, stroke = SHADE, align = "center")
