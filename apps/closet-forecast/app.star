# DESIGN. Closet Forecast answers "what should I wear today?" the way a person
# would: a picture of the clothes, and one plain word. It is the sibling of
# Will It Rain? and keeps that app's grid.
#
#   +-------------------------------------------------------------+
#   | 35216                                      TODAY   (strip)  |  y 0-6
#   +-------------------------------------------------------------+
#   |      jacket        pants        umbrella   (2-4 pictures)   |  y 8-22
#   +-------------------------------------------------------------+
#   |               JACKET   (6x8, the answer's color)            |  y 24-31
#   +-------------------------------------------------------------+
#
# Row budget: strip 7 + gap 1 + pictures 15 + gap 1 + word 8 = 32.
#
# The word finishes the sentence "it's ___ weather": T-SHIRT, SWEATER,
# JACKET, COAT. The two ends of the scale are advice instead, STAY COOL and
# BUNDLE UP, because no one garment is right for everybody there. LAYERS is
# for days that start in a jacket and end in short sleeves.
#
# There is no person on the screen, only clothes, all of them cut the same for
# men and women. The strip, the word and the garment the word names share one
# color, and the colors run warm to cold. Red is left out on purpose: GDN
# keeps red for alarms.
#
# --------------------------------------------------------------- the rules
#
# Everything is decided from the lowest and highest FEELS-LIKE temperature
# (wind chill and heat index included) between 7 AM and 7 PM, in Fahrenheit.
# The low picks the outer layer, because that is what you walk out into. The
# high picks what is under it. Each cutoff is set where most people would
# agree, not where the average person would start:
#   JACKET_F  55  A Weather Channel survey put the average "sweater weather"
#                 cutoff at 60, with 59% of answers between 55 and 65. By 55
#                 most of them have already reached for something.
#   COAT_F    40  Where clothing guides move from a jacket to a winter coat.
#   SHORTS_F  80  In a YouGov poll of 5,331 US adults, 63% called 70 or lower
#                 warm enough for shorts, and 86% called 80 or lower.
#   UMBRELLA  50% More likely than not.

JACKET_F = 55       # outer layer when the day's low is under this
COAT_F = 40         # ...and it is a winter coat under this
FREEZE_F = 32       # hat and gloves: at or under this, on a day that stays cold
STAYS_COLD_F = 45   # "stays cold": the high never reaches this
BITTER_F = 20       # hat and gloves no matter how warm it gets later
TEE_F = 68          # short sleeves when the high reaches this
SHORTS_F = 80       # shorts when the high reaches this
SHORTS_LOW_F = 60   # ...and the morning isn't cooler than this
UMBRELLA_POP = 50   # percent chance, any hour of the day
SUNNY_SKY = 50      # percent cloud cover: NWS "mostly sunny" or better
BOOTS_MM = 25       # an inch of new snow

DAY_START = 7       # local hours that count as "the day"
DAY_END = 19

# ---------------------------------------------------------------- editions
#
# People get dressed once, so the answer shouldn't wander all day as a
# forecaster nudges a number. The outfit is decided twice a day:
#   6 PM  a first look at tomorrow (the strip shows the weekday)
#   5 AM  the day's outfit, which then stays put until 6 PM
#
# How that is held: http.get caches by URL, so each edition asks for the same
# NWS address with its own #tag on the end. The tag is never sent to NWS; it
# only gives the edition its own cache entry, which outlives the edition.
# There are four tags (morning/evening x even/odd day), so a location never
# has more than four files in the cache.
MORNING = 5
EVENING = 18
HOLD_TTL = 72000          # 20 h: longer than any edition, shorter than a tag's reuse
RETRY_TTL = 1800          # how long a reply with no usable forecast is kept
SPARE_TTL = 108000        # 30 h: the edition before, used only if NWS doesn't answer

UA = {"User-Agent": "glance-dev-network (glance-led.com)"}
POINTS_TTL = 86400
POINTS_STALE_TTL = 2592000   # 30 days: an office/grid assignment almost never changes

# The strip is black text on these, and the word is these on black.
ORANGE = "#FF8C00"
YELLOW = "#FFD23C"
GREEN = "#00DC46"
TEAL = "#28DCBE"
SKY = "#78DCFF"
BLUE = "#4696FF"
VIOLET = "#AA8CFF"

ANSWERS = {
    "hot": ["STAY COOL", ORANGE],
    "tee": ["T-SHIRT", YELLOW],
    "sweater": ["SWEATER", GREEN],
    "layers": ["LAYERS", TEAL],
    "jacket": ["JACKET", SKY],
    "coat": ["COAT", BLUE],
    "bundle": ["BUNDLE UP", VIOLET],
}

# ---------------------------------------------------------------- pictures
# A is the garment's own color and D a darker shade of it; both are filled in
# when it is drawn. Every picture stands on the same bottom row.
W = "#F0F0F0"

ART = {
    "tee": [
        "...AAA...AAA...",
        ".AAAAAAAAAAAAA.",
        "AAAAAAAAAAAAAAA",
        "AAAAAAAAAAAAAAA",
        "AAADAAAAAAADAAA",
        ".AADAAAAAAADAA.",
        "...DAAAAAAAD...",
        "...AAAAAAAAA...",
        "...AAAAAAAAA...",
        "...AAAAAAAAA...",
        "...AAAAAAAAA...",
        "...AAAAAAAAA...",
        "...AAAAAAAAA...",
    ],
    "sweater": [
        "....DDDDDDD....",
        "..AAADDDDDAAA..",
        ".AAAAAAAAAAAAA.",
        "AAAAAAAAAAAAAAA",
        "AAADAAAAAAADAAA",
        "AAADAAAAAAADAAA",
        "WWWDWWWWWWWDWWW",
        "AAADWAWAWAWDAAA",
        "WWWDWWWWWWWDWWW",
        "AAADAAAAAAADAAA",
        "AAADAAAAAAADAAA",
        "AAADAAAAAAADAAA",
        "DDD.AAAAAAA.DDD",
        "....DDDDDDD....",
        "....DDDDDDD....",
    ],
    "jacket": [
        "....DDW.WDD....",
        "..AADDWWWDDAA..",
        ".AAAADDWDDAAAA.",
        "AAAAAADWDAAAAAA",
        "AAADAAAWAAADAAA",
        "AAADAAWWWAADAAA",
        "AAADAAWWWAADAAA",
        "AAADAAWWWAADAAA",
        "AAADAAWWWAADAAA",
        "AAADDDWWWDDDAAA",
        "AAADAAWWWAADAAA",
        "AAADAAWWWAADAAA",
        "DDD.AAWWWAA.DDD",
        "....DDW.WDD....",
    ],
    "coat": [
        "....WWWWWWW....",
        "...WWDDDDDWW...",
        "..AWWDDDDDWWA..",
        ".AAAWWWWWWWAAA.",
        "AAAAAAADAAAAAAA",
        "DDDDAAADAAADDDD",
        "AAADDDDDDDDDAAA",
        "AAADAAADAAADAAA",
        "DDDDAAADAAADDDD",
        "AAADDDDDDDDDAAA",
        "AAADAAADAAADAAA",
        "WWWDAAADAAADWWW",
        "WW.DDDDDDDDD.WW",
        "...AAAADAAAA...",
        "...AAAADAAAA...",
    ],
    "pants": [
        "DDDDDDDDD",
        "AAAAAAAAA",
        "AAAADAAAA",
        "AAAADAAAA",
        "AAAADAAAA",
        "AAAA.AAAA",
        "AAAA.AAAA",
        "AAAA.AAAA",
        "AAAA.AAAA",
        "AAAA.AAAA",
        "AAAA.AAAA",
        "AAAA.AAAA",
        "AAAA.AAAA",
        "AAAA.AAAA",
        "AAAA.AAAA",
    ],
    "shorts": [
        ".DDDDDDDDDDD.",
        ".AAAAAWAAAAA.",
        ".AAAAAWAAAAA.",
        "AAAAAADAAAAAA",
        "AAAAAADAAAAAA",
        "AAAAAADAAAAAA",
        "AAAAAA.AAAAAA",
        "AAAAAA.AAAAAA",
        "AAAAAA.AAAAAA",
        "DDDDDD.DDDDDD",
    ],
    "hat": [
        "....WWW....",
        "....WWW....",
        "...AAAAA...",
        "..AAAAAAA..",
        ".AADAAADAA.",
        ".AADAAADAA.",
        ".AADAAADAA.",
        "WWWWWWWWWWW",
        "WWWWWWWWWWW",
    ],
    "gloves": [
        "..AAAA.....",
        ".AAAAAA....",
        ".AAAAAA....",
        ".AAAAAA.AA.",
        ".AAAAAAAAA.",
        ".AAAAAAAA..",
        ".AAAAAAA...",
        ".AAAAAA....",
        ".WWWWWW....",
        ".WWWWWW....",
    ],
    "umbrella": [
        "......W......",
        "....RRWRR....",
        "..RRRWWWRRR..",
        ".RRRRWWWRRRR.",
        "RRRRWWWWWRRRR",
        "RRRRWWWWWRRRR",
        "R..R..W..R..R",
        "......G......",
        "......G......",
        "......G......",
        "......G......",
        "......G......",
        "......G..G...",
        "......G..G...",
        ".......GG....",
    ],
    "sunglasses": [
        "GG...........GG",
        "GGGGGGGGGGGGGGG",
        "GLKKKKG.GLKKKKG",
        "GKLKKKG.GKLKKKG",
        "GKKKKKG.GKKKKKG",
        ".GKKKG...GKKKG.",
        "..GGG.....GGG..",
    ],
    "boots": [
        ".WWWWW.WWWWW",
        ".WWWWW.WWWWW",
        "..AAAA..AAAA",
        "..AAAA..AAAA",
        "..ADDA..ADDA",
        "..AAAA..AAAA",
        ".AADDA.AADDA",
        "AAAAAAAAAAAA",
        "AAAAAAAAAAAA",
        "DDDDDDDDDDDD",
    ],
}

# The things that aren't the answer keep one quiet color each.
TAN = ["#C8A05A", "#785A28"]
WHITE = ["#E6E6E6", "#6E6E6E"]
BROWN = ["#C87832", "#6E3C14"]


# ---------------------------------------------------------------- shared card
def _fit_clip(c, text, fonts, maxw):
    """[font, text] for the largest font that fits, clipping if none do."""
    pick = fonts[len(fonts) - 1]
    for f in fonts:
        if c.text_width(text, f) <= maxw:
            pick = f
            break
    t = text
    if c.text_width(t, pick) > maxw:
        for k in range(len(t), 0, -1):
            if c.text_width(t[:k], pick) <= maxw:
                t = t[:k]
                break
    return [pick, t]


def nodata(c, title, sub):
    """The catalog's shared no-data card. Narrow bands: 5-12 title, 18-22 sub."""
    c.fill("#0B0C12")
    maxw = c.width - 6
    t = _fit_clip(c, title, ["6x8", "5x7", "4x5"], maxw)
    c.text(t[1], c.width // 2, 5, font = t[0], color = "#E8B04A", align = "center")
    d = _fit_clip(c, sub, ["4x5"], maxw)
    c.text(d[1], c.width // 2, 18, font = d[0], color = "#6A7090", align = "center")


# ---------------------------------------------------------------- time
WEEKDAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]


def days_from_civil(y, m, d):
    """Days since 1970-01-01 for a Gregorian date (Howard Hinnant's method)."""
    if m <= 2:
        y = y - 1
    era = y // 400
    yoe = y - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


def year_of(days):
    """Calendar year of a day number (days since 1970-01-01)."""
    y = 1970 + days // 366
    for _ in range(3):
        if days_from_civil(y + 1, 1, 1) <= days:
            y += 1
    return y


# Standard-time offset in hours, and whether the zone changes its clocks, for
# the zone names NWS returns with a location.
ZONES = {
    "America/New_York": [-5, True], "America/Detroit": [-5, True],
    "America/Chicago": [-6, True], "America/Menominee": [-6, True],
    "America/Denver": [-7, True], "America/Boise": [-7, True],
    "America/Phoenix": [-7, False],
    "America/Los_Angeles": [-8, True],
    "America/Anchorage": [-9, True], "America/Juneau": [-9, True],
    "America/Sitka": [-9, True], "America/Nome": [-9, True],
    "America/Yakutat": [-9, True], "America/Metlakatla": [-9, True],
    "America/Adak": [-10, True],
    "Pacific/Honolulu": [-10, False],
    "America/Puerto_Rico": [-4, False], "America/St_Thomas": [-4, False],
    "Pacific/Guam": [10, False], "Pacific/Saipan": [10, False],
    "Pacific/Pago_Pago": [-11, False],
}


def zone_rule(name, lon):
    if name in ZONES:
        return ZONES[name]
    if name.startswith("America/Indiana/"):
        if name.endswith("Knox") or name.endswith("Tell_City"):
            return [-6, True]
        return [-5, True]
    if name.startswith("America/Kentucky/"):
        return [-5, True]
    if name.startswith("America/North_Dakota/"):
        return [-6, True]
    return [int(math.round(lon / 15.0)), True]


def nth_sunday(y, m, n):
    first = days_from_civil(y, m, 1)
    return first + (7 - (first + 4) % 7) % 7 + 7 * (n - 1)


def utc_offset(t, rule):
    """Seconds to add to unix time t for local time, daylight saving included."""
    std = rule[0] * 3600
    if not rule[1]:
        return std
    y = year_of((t + std) // 86400)
    start = nth_sunday(y, 3, 2) * 86400 + 7200 - std
    end = nth_sunday(y, 11, 1) * 86400 + 7200 - (std + 3600)
    return std + 3600 if t >= start and t < end else std


def edition(now, rule):
    """[day, slot, label]: which local day to dress for (days since 1970),
    which edition decides it ('am' or 'pm'), and the strip's right word."""
    local = now + utc_offset(now, rule)
    day = local // 86400
    hour = (local % 86400) // 3600
    if hour >= EVENING:
        return [day + 1, "pm", WEEKDAYS[(day + 1 + 4) % 7]]   # 1970-01-01 was a Thursday
    if hour < MORNING:
        return [day, "pm", "TODAY"]
    return [day, "am", "TODAY"]


def edition_url(url, day, slot):
    return url + "#closet-forecast-" + slot + str(day % 2)


# ---------------------------------------------------------------- forecast
def _digits(s):
    return len(s) > 0 and s.isdigit()


def _number(s):
    """True for a plain decimal like '33.4188' or '-86.7867'."""
    t = s[1:] if s.startswith("-") else s
    parts = t.split(".")
    if len(parts) > 2:
        return False
    for q in parts:
        if not _digits(q):
            return False
    return True


def _get(url, ttl):
    """[status, json or None]."""
    r = http.get(url, headers = UA, ttl_seconds = ttl)
    if r["status_code"] != 200 or type(r["json"]) != "dict":
        return [r["status_code"], None]
    return [200, r["json"]]


def locate(zip):
    """['ok', lat, lon] or [error_title, error_sub]."""
    r = http.get("https://api.zippopotam.us/us/" + zip, ttl_seconds = 86400)
    if r["status_code"] == 404:
        return ["BAD ZIP", "NOT FOUND"]
    if r["status_code"] != 200 or not r["json"]:
        return ["OFFLINE", "TRY LATER"]
    places = r["json"].get("places", [])
    if not places:
        return ["BAD ZIP", "NOT FOUND"]
    p = places[0]
    lat = str(p.get("latitude", ""))
    lon = str(p.get("longitude", ""))
    if not _number(lat) or not _number(lon):
        return ["BAD ZIP", "NOT FOUND"]
    # str(float(...)) is how Glance's own NWS apps write the coordinates, so
    # this lookup and theirs share one cache entry.
    return ["ok", str(float(lat)), str(float(lon))]


def grid_for(lat, lon):
    """['ok', grid_url, zone_rule] or [error_title, error_sub]."""
    url = "https://api.weather.gov/points/" + lat + "," + lon
    pt = _get(url, POINTS_TTL)
    if pt[0] == 404:
        return ["NO NWS", "US ZIPS ONLY"]
    if pt[1] == None:
        pt = _get(url, POINTS_STALE_TTL)   # last good copy, if there is one
    if pt[1] == None:
        return ["NO DATA", "NWS IS DOWN"]
    props = pt[1].get("properties", None) or {}
    grid = props.get("forecastGridData", None)
    if grid == None:
        return ["NO NWS", "US ZIPS ONLY"]
    return ["ok", str(grid), zone_rule(str(props.get("timeZone", "")), float(lon))]


def seconds_in(d):
    """Seconds in an ISO-8601 duration such as 'PT15H', 'P1DT3H', 'P2D'."""
    total = 0
    num = 0
    in_time = False
    for ch in d.elems():
        if ch.isdigit():
            num = num * 10 + int(ch)
            continue
        if ch == "T":
            in_time = True
        elif ch == "D":
            total += num * 86400
        elif ch == "H":
            total += num * 3600
        elif ch == "M" and in_time:
            total += num * 60
        num = 0
    return total


def span(valid):
    """[start, end] in unix seconds for '2027-01-01T12:00:00+00:00/PT2H', or
    None. NWS grid times are always UTC."""
    halves = str(valid).split("/")
    s = halves[0]
    if len(halves) != 2 or len(s) < 19 or s[4] != "-" or s[10] != "T":
        return None
    parts = [s[0:4], s[5:7], s[8:10], s[11:13], s[14:16]]
    for p in parts:
        if not _digits(p):
            return None
    t = (days_from_civil(int(parts[0]), int(parts[1]), int(parts[2])) * 86400 +
         int(parts[3]) * 3600 + int(parts[4]) * 60)
    return [t, t + seconds_in(halves[1])]


def during(props, key, t0, t1):
    """[[start, end, value], ...] for one forecast layer, trimmed to t0-t1."""
    out = []
    layer = props.get(key, None)
    if type(layer) != "dict":
        return out
    for v in layer.get("values", None) or []:
        w = span(v.get("validTime", ""))
        if w == None or w[1] <= t0 or w[0] >= t1 or v.get("value", None) == None:
            continue
        out.append([max(w[0], t0), min(w[1], t1), v["value"], w[1] - w[0]])
    return out


def fahrenheit(celsius):
    return int(math.round(celsius * 9.0 / 5.0 + 32))


def read_day(grid, day, rule):
    """The facts the outfit depends on, for 7 AM-7 PM on one local day, or
    None if the forecast doesn't cover enough of it."""
    props = grid.get("properties", None) or {}
    noon = day * 86400 + 12 * 3600
    off = utc_offset(noon - rule[0] * 3600, rule)
    t0 = day * 86400 + DAY_START * 3600 - off
    t1 = day * 86400 + DAY_END * 3600 - off

    feels = during(props, "apparentTemperature", t0, t1)
    if not feels:
        feels = during(props, "temperature", t0, t1)
    known = 0
    for r in feels:
        known += r[1] - r[0]
    if known < 3 * 3600:
        return None
    temps = [fahrenheit(r[2]) for r in feels]

    likely = []
    for r in during(props, "probabilityOfPrecipitation", t0, t1):
        # Rounded to 10% the way NWS shows it, so this agrees with weather.gov
        # and with Will It Rain?: the grid's 49 is "50%" everywhere else.
        if (int(r[2]) + 5) // 10 * 10 >= UMBRELLA_POP:
            likely.append(r)

    # Is what's likely to fall snow, or something an umbrella helps with?
    rain = False
    snow = False
    for r in likely:
        for w in during(props, "weather", r[0], r[1]):
            for one in w[2]:
                kind = str(one.get("weather", None) or "")
                if kind.find("snow") >= 0:
                    snow = True
                elif kind != "" and kind.find("fog") < 0 and kind.find("frost") < 0:
                    rain = True
    if likely and not rain and not snow:
        rain = True

    # New snow from midnight on, so an overnight snowfall still means boots.
    mm = 0.0
    for r in during(props, "snowfallAmount", t0 - DAY_START * 3600, t1):
        if r[3] > 0:
            mm += float(r[2]) * (r[1] - r[0]) / r[3]

    cloud = 0.0
    hours = 0.0
    for r in during(props, "skyCover", t0, t1):
        cloud += float(r[2]) * (r[1] - r[0])
        hours += r[1] - r[0]

    return {
        "low": min(temps),
        "high": max(temps),
        "umbrella": rain,
        "boots": mm >= BOOTS_MM,
        "sunny": hours > 0 and cloud / hours <= SUNNY_SKY and not likely,
    }


# ---------------------------------------------------------------- the outfit
def outfit(low, high, umbrella, boots, sunny):
    """[answer, [picture, ...]] from the day's feels-like low and high."""
    if low < COAT_F:
        outer = "coat"
    elif low < JACKET_F:
        outer = "jacket"
    else:
        outer = ""

    extra = []
    if boots:
        extra = ["boots"]
    elif umbrella:
        extra = ["umbrella"]
    elif sunny:
        extra = ["sunglasses"]

    if outer == "coat" and (low <= BITTER_F or (low <= FREEZE_F and high < STAYS_COLD_F)):
        # Four pictures fit only if the fourth is narrow, and sunglasses
        # aren't what this day is about.
        return ["bundle", ["coat", "hat", "gloves"] + (extra if extra != ["sunglasses"] else [])]
    if outer != "" and high >= TEE_F:
        return ["layers", [outer, "tee"] + (extra if umbrella or boots else ["pants"])]
    if outer != "":
        return [outer, [outer, "pants"] + extra]
    if high >= SHORTS_F and low >= SHORTS_LOW_F:
        return ["hot", ["tee", "shorts"] + extra]
    if high >= TEE_F:
        return ["tee", ["tee", "pants"] + extra]
    return ["sweater", ["sweater", "pants"] + extra]


# ---------------------------------------------------------------- drawing
STRIP_H = 7   # rows 0-6
ART_TOP = 8
ART_ROWS = 15


def paint(name, answer):
    """The legend for one picture. The garment the word names wears the
    answer's color; everything else keeps its own quiet one."""
    col = ANSWERS[answer][1]
    main = [col, color.dim(col, 45)]
    pair = WHITE
    if name == "pants":
        pair = TAN
    elif name == "boots":
        pair = BROWN
    elif name in ("jacket", "coat", "sweater", "hat", "gloves", "shorts"):
        pair = main
    elif name == "tee" and answer == "tee":
        pair = main
    return {"A": pair[0], "D": pair[1], "W": W, "G": "#A0A8B4", "K": "#28324A",
            "L": "#78DCFF", "R": "#4696FF"}


def draw(c, zip, when, answer, items):
    c.fill("black")
    word = ANSWERS[answer][0]
    col = ANSWERS[answer][1]

    # Strip: x 0-63, y 0-6, text y 1-5 so the padding is even.
    c.rect(0, 0, c.width - 1, STRIP_H - 1, fill = col)
    c.text(zip, 1, 1, font = "4x5", color = "black")
    c.text(when, 62, 1, font = "4x5", color = "black", align = "right")

    # Pictures: centered as a group, each centered on the band's 15 rows. The
    # widest group is coat + hat + gloves + umbrella, 15+11+11+13 = 50 px.
    total = 0
    for n in items:
        total += len(ART[n][0])
    gap = {2: 8, 3: 5, 4: 3}[len(items)]
    x = (c.width - total - gap * (len(items) - 1)) // 2
    for n in items:
        rows = ART[n]
        y = ART_TOP + (ART_ROWS - len(rows)) // 2
        c.sprite("\n".join(rows), x, y, legend = paint(n, answer))
        x += len(rows[0]) + gap

    # Word: y 24-31, centered. BUNDLE UP and STAY COOL are the widest, 59 px.
    c.text(word, c.width // 2, 24, font = "6x8", color = col, align = "center")


def main(c, ctx):
    zip = str(ctx.inputs.get("zip", "")).strip()
    if zip == "":
        nodata(c, "NO ZIP", "SET A ZIP")
        return
    if len(zip) != 5 or not zip.isdigit():
        nodata(c, "BAD ZIP", "USE 5 DIGITS")
        return
    loc = locate(zip)
    if loc[0] != "ok":
        nodata(c, loc[0], loc[1])
        return
    g = grid_for(loc[1], loc[2])
    if g[0] != "ok":
        nodata(c, g[0], g[1])
        return

    rule = g[2]
    ed = edition(ctx.now.unix, rule)
    day = ed[0]
    got = _get(edition_url(g[1], day, ed[1]), HOLD_TTL)
    facts = read_day(got[1], day, rule) if got[1] != None else None
    if facts == None and got[1] != None:
        # A reply with nothing usable in it isn't worth holding all day.
        got = _get(edition_url(g[1], day, ed[1]), RETRY_TTL)
        facts = read_day(got[1], day, rule) if got[1] != None else None
    if facts == None:
        # NWS didn't answer: fall back to the edition before this one, which
        # already covers this day.
        prev = edition_url(g[1], day, "pm") if ed[1] == "am" else edition_url(g[1], day - 1, "am")
        got = _get(prev, SPARE_TTL)
        facts = read_day(got[1], day, rule) if got[1] != None else None
    if facts == None:
        nodata(c, "NO DATA", "NWS IS DOWN" if got[1] == None else "TRY LATER")
        return
    fit = outfit(facts["low"], facts["high"], facts["umbrella"], facts["boots"], facts["sunny"])
    draw(c, zip, ed[2], fit[0], fit[1])
