# DESIGN. Will It Rain? answers one question for people who want the
# weather without reading a forecast. The design is simple: the question, one 
# plain word for the answer, and a picture that says the same thing, for the ZIP 
# code the user entered.
#
#   +-------------------------------------------------------------+
#   | 35216                                      TODAY   (strip)  |  y 0-6
#   +-------------------------------------+-------------+---------+
#   | WILL IT        (4x5, white)         | 16x15       |            y 8-22
#   | RAIN? / SNOW?  (4x5, white)         | picture     |
#   +-------------------------------------+-------------+
#   |          UNLIKELY   (6x8, the answer's color)                |  y 24-31
#   +-------------------------------------------------------------+
#
# The strip shows where and when, in black on a bar filled with the answer's 
# color, so the whole top of the panel already says the answer from across a room. 
# The question reads down into the answer. The question says SNOW instead of RAIN 
# when the forecast mentions snow.
#
# Row budget: strip 7 + gap 1 + picture 15 + gap 1 + answer 8 = 32. That is
# why the answer is 6x8 (the size of the shared no-data title) and the
# pictures are 15 rows tall. The answer still has to own a full-width row:
# UNLIKELY is 55 px in 6x8, too wide to sit beside a 16 px picture.
#
# The strip's right word is TODAY or TONIGHT; for the "tomorrow" setting it
# is the weekday (THU), because "35216" plus "TOMORROW" is 64 px with a 1 px
# gap and the two run together.
#
# Five answers, five colors, all on black. Dry colors at one end (sun yellow,
# green), amber in the middle where Glance uses it for "attention", and the
# two wet answers in blues, the darker one matching the raindrops. Red is
# left out on purpose: GDN keeps red for alarms, and rain isn't one. Contrast
# on black, after RGB565 (WCAG formula, used as a yardstick because GDN gives
# no number): yellow 15.9:1, green 11.6:1, amber/orange 9.1:1, sky blue
# 13.8:1, blue 7.0:1. Black text on the strip gets the same ratios.

# ---------------------------------------------------------------- data path
#
# Location is the GDN two-hop standard: ZIP -> api.zippopotam.us (lat/lon,
# cached a day) -> api.weather.gov/points (which NWS office and forecast grid
# covers that spot, cached a day) -> that office's forecast. The forecast is
# the same 12-hour periods weather.gov shows for the location ("Today",
# "Tonight", ...), each with the office's chance of precipitation.
#
# The render service gives each request 4 seconds, and NWS's forecast
# endpoint is sometimes slower than that when the forecast isn't already in
# NWS's own cache (Glance's NWS Forecast app was seen failing a first fetch
# and succeeding seconds later). Two things keep that from blanking the panel:
#   - The requests match Glance's own NWS apps exactly: the same User-Agent
#     and the same coordinate format, so they share the render service's
#     response cache with NWS Forecast, NWS Day Ahead and Morning Forecast.
#   - If a fresh fetch fails, the app reads the last good copy from that cache
#     (forecast up to 6 hours old, grid lookup up to 30 days). That second
#     http.get never touches the network: a disk-cache miss falls through to
#     the in-render memo, which already holds the failed response. pick()
#     skips periods that have ended, so an older copy still answers for the
#     right period.

UA = {"User-Agent": "glance-dev-network (glance-led.com)"}

# refresh in manifest.yaml is 1800 s; the forecast fetch's ttl matches it.
FORECAST_TTL = 1800
FORECAST_STALE_TTL = 21600   # 6 h: last good forecast, used only when a fresh fetch fails
POINTS_TTL = 86400
POINTS_STALE_TTL = 2592000   # 30 days: an office/grid assignment almost never changes

ANSWERS = ["NO", "UNLIKELY", "MAYBE", "LIKELY", "YES"]
COLORS = ["#FFD23C", "#00DC46", "#FF8C00", "#78DCFF", "#4696FF"]

LEGEND = {
    "S": "#FFD23C",   # sun
    "M": "#F0E6B4",   # moon
    "C": "#DCE6F0",   # cloud outline
    "D": "#4A5468",   # filled storm cloud
    "R": "#4696FF",   # rain (same blue as YES)
    "W": "#C8F0FF",   # snow
    "B": "#FFD23C",   # lightning
}

ICONS = {
    "0d": "\n".join([
        ".......S........",
        ".......S........",
        "..S.........S...",
        "...S.......S....",
        ".....SSSSS......",
        "....SSSSSSS.....",
        "....SSSSSSS.....",
        "SS..SSSSSSS..SS.",
        "....SSSSSSS.....",
        "....SSSSSSS.....",
        ".....SSSSS......",
        "...S.......S....",
        "..S.........S...",
        ".......S........",
        ".......S........",
    ]),
    "1d": "\n".join([
        "....S...........",
        ".S.....S........",
        "...SSS..........",
        "..SSSSS.........",
        "S.SSSSS.........",
        "..SSSSS.........",
        "...SSS.CCCC.....",
        ".S....C....C....",
        "....CCC.....CC..",
        "...C..........C.",
        "..C............C",
        "..C............C",
        "...CCCCCCCCCCCC.",
        "................",
        "................",
    ]),
    "2d-rain": "\n".join([
        "....S...........",
        ".S.....S........",
        "...SSS.CCCC.....",
        "..SSSSC....C....",
        "S.SSCCC.....CC..",
        "..SC..........C.",
        "..C............C",
        ".SC............C",
        "...CCCCCCCCCCCC.",
        "................",
        "......R.........",
        "......R....R....",
        "...........R....",
        "................",
        "................",
    ]),
    "2d-thunder": "\n".join([
        "....S...........",
        ".S.....S........",
        "...SSS.CCCC.....",
        "..SSSSC....C....",
        "S.SSCCC.....CC..",
        "..SC..........C.",
        "..C............C",
        ".SC............C",
        "...CCCCCCCCCCCC.",
        "............BB..",
        "......R....BB...",
        "......R...BBBB..",
        "............B...",
        "...........B....",
        "..........B.....",
    ]),
    "2d-snow": "\n".join([
        "....S...........",
        ".S.....S........",
        "...SSS.CCCC.....",
        "..SSSSC....C....",
        "S.SSCCC.....CC..",
        "..SC..........C.",
        "..C............C",
        ".SC............C",
        "...CCCCCCCCCCCC.",
        "................",
        "......W.........",
        ".....WWW...W....",
        "......W...WWW...",
        "...........W....",
        "................",
    ]),
    "2d-mix": "\n".join([
        "....S...........",
        ".S.....S........",
        "...SSS.CCCC.....",
        "..SSSSC....C....",
        "S.SSCCC.....CC..",
        "..SC..........C.",
        "..C............C",
        ".SC............C",
        "...CCCCCCCCCCCC.",
        "................",
        "......R.........",
        "......R....W....",
        "..........WWW...",
        "...........W....",
        "................",
    ]),
    "0n": "\n".join([
        "................",
        ".....MMMMM......",
        "...MMMMM........",
        "..MMMMM.........",
        "..MMMM..........",
        ".MMMMM..........",
        ".MMMM...........",
        ".MMMM...........",
        ".MMMM...........",
        ".MMMMM.......M..",
        "..MMMMM.....MM..",
        "..MMMMMMMMMMMM..",
        "...MMMMMMMMMM...",
        ".....MMMMMM.....",
        "................",
    ]),
    "1n": "\n".join([
        "................",
        "...MMMM.........",
        "..MMM...........",
        ".MMM............",
        ".MMM............",
        ".MMM............",
        ".MMMM..CCCC.....",
        "..MMMMC....C....",
        "....CCC.....CC..",
        "...C..........C.",
        "..C............C",
        "..C............C",
        "...CCCCCCCCCCCC.",
        "................",
        "................",
    ]),
    "2n-rain": "\n".join([
        "...MMMM.........",
        "..MMM...........",
        ".MMM...CCCC.....",
        ".MMM..C....C....",
        ".MMMCCC.....CC..",
        ".MMC..........C.",
        "..C............C",
        "..C............C",
        "...CCCCCCCCCCCC.",
        "................",
        "......R.........",
        "......R....R....",
        "...........R....",
        "................",
        "................",
    ]),
    "2n-thunder": "\n".join([
        "...MMMM.........",
        "..MMM...........",
        ".MMM...CCCC.....",
        ".MMM..C....C....",
        ".MMMCCC.....CC..",
        ".MMC..........C.",
        "..C............C",
        "..C............C",
        "...CCCCCCCCCCCC.",
        "............BB..",
        "......R....BB...",
        "......R...BBBB..",
        "............B...",
        "...........B....",
        "..........B.....",
    ]),
    "2n-snow": "\n".join([
        "...MMMM.........",
        "..MMM...........",
        ".MMM...CCCC.....",
        ".MMM..C....C....",
        ".MMMCCC.....CC..",
        ".MMC..........C.",
        "..C............C",
        "..C............C",
        "...CCCCCCCCCCCC.",
        "................",
        "......W.........",
        ".....WWW...W....",
        "......W...WWW...",
        "...........W....",
        "................",
    ]),
    "2n-mix": "\n".join([
        "...MMMM.........",
        "..MMM...........",
        ".MMM...CCCC.....",
        ".MMM..C....C....",
        ".MMMCCC.....CC..",
        ".MMC..........C.",
        "..C............C",
        "..C............C",
        "...CCCCCCCCCCCC.",
        "................",
        "......R.........",
        "......R....W....",
        "..........WWW...",
        "...........W....",
        "................",
    ]),
    "3-rain": "\n".join([
        "......CCCC......",
        ".....C....C.....",
        "..CCC......CC...",
        ".C...........C..",
        "C.............C.",
        "C..............C",
        "C..............C",
        ".CCCCCCCCCCCCCC.",
        "................",
        "................",
        "...R.......R....",
        "...R...R...R....",
        ".......R........",
        "................",
        "................",
    ]),
    "3-thunder": "\n".join([
        "......CCCC......",
        ".....C....C.....",
        "..CCC......CC...",
        ".C...........C..",
        "C.............C.",
        "C..............C",
        "C..............C",
        ".CCCCCCCCCCCCCC.",
        "................",
        "........BB......",
        "...R...BB..R....",
        "...R..BBBB.R....",
        "........B.......",
        ".......B........",
        "......B.........",
    ]),
    "3-snow": "\n".join([
        "......CCCC......",
        ".....C....C.....",
        "..CCC......CC...",
        ".C...........C..",
        "C.............C.",
        "C..............C",
        "C..............C",
        ".CCCCCCCCCCCCCC.",
        "................",
        "................",
        "...W.......W....",
        "..WWW..W..WWW...",
        "...W..WWW..W....",
        ".......W........",
        "................",
    ]),
    "3-mix": "\n".join([
        "......CCCC......",
        ".....C....C.....",
        "..CCC......CC...",
        ".C...........C..",
        "C.............C.",
        "C..............C",
        "C..............C",
        ".CCCCCCCCCCCCCC.",
        "................",
        "................",
        "...R.......R....",
        "...R...W...R....",
        "......WWW.......",
        ".......W........",
        "................",
    ]),
    "4-rain": "\n".join([
        "......CCCC......",
        ".....CDDDDC.....",
        "..CCCDDDDDDCC...",
        ".CDDDDDDDDDDDC..",
        "CDDDDDDDDDDDDDC.",
        "CDDDDDDDDDDDDDDC",
        "CDDDDDDDDDDDDDDC",
        ".CCCCCCCCCCCCCC.",
        "................",
        "..R.......R.....",
        "..R...R...R...R.",
        "......R.......R.",
        "................",
        "....R...R...R...",
        "....R...R...R...",
    ]),
    "4-thunder": "\n".join([
        "......CCCC......",
        ".....CDDDDC.....",
        "..CCCDDDDDDCC...",
        ".CDDDDDDDDDDDC..",
        "CDDDDDDDDDDDDDC.",
        "CDDDDDDDDDDDDDDC",
        "CDDDDDDDDDDDDDDC",
        ".CCCCCCCCCCCCCC.",
        "...........BB...",
        "..R.......BB....",
        "..R...R..BBBB.R.",
        "......R....B..R.",
        "..........B.....",
        ".........B......",
        "................",
    ]),
    "4-snow": "\n".join([
        "......CCCC......",
        ".....CDDDDC.....",
        "..CCCDDDDDDCC...",
        ".CDDDDDDDDDDDC..",
        "CDDDDDDDDDDDDDC.",
        "CDDDDDDDDDDDDDDC",
        "CDDDDDDDDDDDDDDC",
        ".CCCCCCCCCCCCCC.",
        "................",
        "..W.......W.....",
        ".WWW..W..WWW..W.",
        "..W..WWW..W..WWW",
        "......W.......W.",
        "................",
        "................",
    ]),
    "4-mix": "\n".join([
        "......CCCC......",
        ".....CDDDDC.....",
        "..CCCDDDDDDCC...",
        ".CDDDDDDDDDDDC..",
        "CDDDDDDDDDDDDDC.",
        "CDDDDDDDDDDDDDDC",
        "CDDDDDDDDDDDDDDC",
        ".CCCCCCCCCCCCCC.",
        "................",
        "..R.......R.....",
        "..R...W...R...W.",
        ".....WWW.....WWW",
        "......W.......W.",
        "................",
        "................",
    ]),
}

LABEL = "#FFFFFF"



# ---------------------------------------------------------------- shared card
NODATA_FONTS = ["10x16", "6x8", "5x7", "4x5"]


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
def _days_from_civil(y, m, d):
    """Days since 1970-01-01 for a Gregorian date (Howard Hinnant's method)."""
    if m <= 2:
        y = y - 1
    era = y // 400
    yoe = y - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


def _digits(s):
    return len(s) > 0 and s.isdigit()


def parse_iso(s):
    """[unix, utc_offset_seconds] for '2026-12-16T18:00:00-06:00', or None."""
    s = str(s)
    if len(s) < 25 or s[4] != "-" or s[10] != "T" or (s[19] != "-" and s[19] != "+"):
        return None
    parts = [s[0:4], s[5:7], s[8:10], s[11:13], s[14:16], s[17:19], s[20:22], s[23:25]]
    for p in parts:
        if not _digits(p):
            return None
    off = int(parts[6]) * 3600 + int(parts[7]) * 60
    if s[19] == "-":
        off = -off
    days = _days_from_civil(int(parts[0]), int(parts[1]), int(parts[2]))
    local = days * 86400 + int(parts[3]) * 3600 + int(parts[4]) * 60 + int(parts[5])
    return [local - off, off]


# ---------------------------------------------------------------- forecast
def _get(url, ttl):
    r = http.get(url, headers = UA, ttl_seconds = ttl)
    if r["status_code"] != 200 or not r["json"]:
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
    # str(float(...)) is how Glance's NWS apps write the coordinates, so the
    # points URL -- and its cache entry -- is identical to theirs.
    return ["ok", str(float(lat)), str(float(lon))]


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


def periods_for(lat, lon):
    """['ok', periods] or [error_title, error_sub]."""
    purl = "https://api.weather.gov/points/" + lat + "," + lon
    pt = _get(purl, POINTS_TTL)
    if pt[0] == 404:
        return ["NO NWS", "US ZIPS ONLY"]
    if pt[1] == None:
        pt = _get(purl, POINTS_STALE_TTL)
    if pt[1] == None:
        return ["NO DATA", "NWS IS DOWN"]
    url = pt[1].get("properties", {}).get("forecast", None)
    if url == None:
        return ["NO NWS", "US ZIPS ONLY"]
    f = _get(url, FORECAST_TTL)
    if f[1] == None:
        f = _get(url, FORECAST_STALE_TTL)
    if f[1] == None:
        return ["NO DATA", "NWS IS DOWN"]
    ps = f[1].get("properties", {}).get("periods", None)
    if not ps:
        return ["NO DATA", "TRY LATER"]
    return ["ok", ps]


def pick(periods, now, evening):
    """[period, when, night] for the forecast period to answer, or None.

    Daytime: today (6 AM-6 PM). After 6 PM: tonight, or tomorrow if the user
    chose that. After midnight: the coming day. Periods that already ended are
    skipped, in case a cached forecast lags the clock."""
    live = []
    for p in periods:
        e = parse_iso(p.get("endTime", ""))
        if e != None and e[0] > now:
            live.append(p)
    if not live:
        return None
    p0 = live[0]
    s0 = parse_iso(p0.get("startTime", ""))
    if s0 == None:
        return None
    if p0.get("isDaytime", False):
        return [p0, "TODAY", False]
    hour = ((now + s0[1]) % 86400) // 3600
    nextday = None
    for p in live[1:]:
        if p.get("isDaytime", False):
            nextday = p
            break
    if hour < 12:
        # after midnight, the rest of the night is not what anyone is asking
        if nextday == None:
            return None
        return [nextday, "TODAY", False]
    if evening == "TOMORROW":
        if nextday == None:
            return None
        return [nextday, "TOMORROW", False]
    return [p0, "TONIGHT", True]


def chance(p):
    """The period's chance of precipitation rounded to 10% as NWS shows it,
    or None. NWS leaves the value empty when it forecasts no precipitation."""
    pop = p.get("probabilityOfPrecipitation", None)
    v = None
    if type(pop) == "dict":
        v = pop.get("value", None)
    if v == None:
        return 0
    if type(v) != "int" and type(v) != "float":
        return None
    v = int(v)
    if v < 0:
        return None
    v = (v + 5) // 10 * 10
    if v > 100:
        v = 100
    return v


def level_for(pct):
    if pct <= 10:
        return 0
    if pct <= 30:
        return 1
    if pct <= 50:
        return 2
    if pct <= 70:
        return 3
    return 4


def forecast_text(p):
    return (str(p.get("shortForecast", "")) + " " + str(p.get("detailedForecast", ""))).upper()


def mentions_snow(p):
    """True when the period's forecast mentions snow at all (snow, flurries,
    rain and snow, wintry mix), so the question asks about snow."""
    t = forecast_text(p)
    return t.find("SNOW") >= 0 or t.find("FLURR") >= 0 or t.find("WINTRY") >= 0


def kind_for(p):
    """rain, thunder, snow or mix, from the forecast's own words."""
    t = forecast_text(p)
    snow = t.find("SNOW") >= 0 or t.find("FLURR") >= 0
    wet = (t.find("RAIN") >= 0 or t.find("SHOWER") >= 0 or t.find("DRIZZLE") >= 0 or
           t.find("SLEET") >= 0 or t.find("FREEZING") >= 0)
    if t.find("THUNDER") >= 0 or t.find("T-STORM") >= 0 or t.find("TSTORM") >= 0:
        return "thunder"
    if (snow and wet) or t.find("WINTRY") >= 0:
        return "mix"
    if snow:
        return "snow"
    return "rain"


def icon_key(level, night, kind):
    dn = "n" if night else "d"
    if level < 2:
        return str(level) + dn
    if level == 2:
        return "2" + dn + "-" + kind
    return str(level) + "-" + kind


# ---------------------------------------------------------------- drawing
STRIP_H = 7   # rows 0-6
WEEKDAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]


def weekday(p):
    """Three-letter local weekday of a period's start ('THU'), or None.
    Worked out from the date, not the period's name: NWS names some days
    after holidays ('Christmas Day')."""
    t = parse_iso(p.get("startTime", ""))
    if t == None:
        return None
    days = (t[0] + t[1]) // 86400
    return WEEKDAYS[(days + 4) % 7]   # 1970-01-01 was a Thursday


def draw(c, zip, noun, when, level, night, kind):
    c.fill("black")
    col = COLORS[level]

    # Strip: x 0-63, y 0-6, text y 1-5 so the padding is even. ZIP at x 1-23;
    # the right word ends at x 62. Widest right word: TONIGHT, 31 px (x 32-62),
    # leaving 8 px between the two.
    c.rect(0, 0, c.width - 1, STRIP_H - 1, fill = col)
    c.text(zip, 1, 1, font = "4x5", color = "black")
    c.text(when, 62, 1, font = "4x5", color = "black", align = "right")

    # Question, x 1-30 (WILL IT is the widest line at 30 px), centered on the
    # picture's 15 rows (y 8-22): lines at y 9-13 and 16-20.
    c.text("WILL IT", 1, 9, font = "4x5", color = LABEL)
    c.text(noun + "?", 1, 16, font = "4x5", color = LABEL)

    # Picture: 16x15 at x 47-62, y 8-22.
    c.sprite(ICONS[icon_key(level, night, kind)], 47, 8, legend = LEGEND)

    # Answer: y 24-31, full width, centered. UNLIKELY is 55 px (x 5-59).
    c.text(ANSWERS[level], c.width // 2, 24, font = "6x8", color = col, align = "center")


def main(c, ctx):
    zip = str(ctx.inputs.get("zip", "")).strip()
    evening = str(ctx.inputs.get("evening", "TONIGHT")).strip().upper()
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
    got = periods_for(loc[1], loc[2])
    if got[0] != "ok":
        nodata(c, got[0], got[1])
        return

    sel = pick(got[1], ctx.now.unix, evening)
    if sel == None:
        nodata(c, "NO DATA", "TRY LATER")
        return
    pct = chance(sel[0])
    if pct == None:
        nodata(c, "NO DATA", "TRY LATER")
        return
    level = level_for(pct)
    noun = "SNOW" if mentions_snow(sel[0]) else "RAIN"
    when = sel[1]
    if when == "TOMORROW":
        when = weekday(sel[0])
        if when == None:
            when = "TMRW"
    draw(c, zip, noun, when, level, sel[2], kind_for(sel[0]))
