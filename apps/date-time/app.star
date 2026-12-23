# Date & Weather — local date and today's weather for a US zip code. (192x32, 2 pages)
#
# DESIGN. The date is the anchor. TODAY puts the weekday over a big 10x16 date
# on the left, so the panel reads as a date app first rather than as another
# weather app, and gives the right zone to the weather at a glance: the place,
# the drawn condition, a 10x16 temperature, today's high, low, feels-like, and humidity
# in a column, and the condition by name. SKY stacks sunrise over sunset beside
# a forecast picked from a dropdown: the next six hours, three over three, each
# an hour, drawn condition, temperature, and chance of rain, with the sun times
# on the right; or the next three days, each a weekday, drawn condition, high
# over low, and type and chance of precipitation, with the sun times on the left.
#
# No clock: the app re-renders every 15 minutes (refresh 900), and a time
# drawn at that rate would sit up to 15 minutes stale. Sunrise and sunset are
# fixed times for the day, so the slow refresh never makes them wrong.
#
# Temperatures show in F or C (a dropdown). The date's color comes from a
# dropdown; the place and condition are white, and the current temperature always takes
# weather-map colors by value, white at its coldest. The labels are gray, the
# dividers dim gray. The page is black unless the weather background is on.

MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
          "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
WEEKDAYS_FULL = ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY",
                  "SATURDAY", "SUNDAY"]

# Content lives in x 4..187: a narrow margin still sets the app apart from a
# neighbouring app on the glass, and gives the weather the extra width.
LEFT = 4
RIGHT = 187
GAP = 6              # empty space on each side of a divider
DIVIDER = "#444444"  # dim gray rule between zones; fixed, not a setting
LABEL = "#969696"    # gray, for the place name and the SKY labels
HIGH_RED = "#FF3030"   # the H label on TODAY
LOW_BLUE = "#3399FF"   # the L label on TODAY
HUM_GREEN = "#33CC66"  # the HUM label on TODAY
MOON_LIT = "#FFF4C8"   # the moon's lit side, a pale cream
MOON_MARE = "#9C9682"  # the dark seas on the lit side
MOON_DIM = "#2C2C30"   # the moon's unlit side

# Compact weather glyphs, drawn at 2x (18px) beside the temperature.
SUN = [
    [0, 0, 0, 0, 1, 0, 0, 0, 0],
    [0, 1, 0, 0, 1, 0, 0, 1, 0],
    [0, 0, 1, 0, 0, 0, 1, 0, 0],
    [0, 0, 0, 1, 1, 1, 0, 0, 0],
    [1, 1, 0, 1, 1, 1, 0, 1, 1],
    [0, 0, 0, 1, 1, 1, 0, 0, 0],
    [0, 0, 1, 0, 0, 0, 1, 0, 0],
    [0, 1, 0, 0, 1, 0, 0, 1, 0],
    [0, 0, 0, 0, 1, 0, 0, 0, 0],
]
CLOUD = [
    [0, 0, 0, 1, 1, 1, 0, 0, 0],
    [0, 0, 1, 1, 1, 1, 1, 0, 0],
    [0, 1, 1, 1, 1, 1, 1, 1, 0],
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 0],
]
# A low cloud for partly cloudy nights: it covers only the bottom of the moon,
# so the phase still reads above it.
LOW_CLOUD = [
    [0, 0, 0, 0, 0, 1, 1, 0, 0],
    [0, 1, 1, 0, 1, 1, 1, 1, 0],
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 0],
]
RAINDROPS = [
    [0, 1, 0, 0, 1, 0, 0, 1, 0],
    [1, 0, 0, 1, 0, 0, 1, 0, 0],
    [0, 0, 1, 0, 0, 1, 0, 0, 0],
]
SNOWFLAKES = [
    [0, 1, 0, 0, 0, 0, 1, 0, 0],
    [1, 1, 1, 0, 0, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0],
]
LIGHTNING = [
    [0, 0, 1, 1, 0],
    [0, 0, 1, 0, 0],
    [0, 1, 1, 0, 0],
    [0, 1, 0, 0, 0],
    [1, 1, 0, 0, 0],
]
FOG = [
    [0, 0, 1, 1, 1, 1, 1, 0, 0],
    [0, 1, 1, 1, 1, 1, 1, 1, 0],
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [1, 1, 1, 1, 1, 1, 1, 0, 0],
    [0, 0, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 0, 0],
]

# The degree mark. No bitmap font carries U+00B0, and a 1px dot beside a
# 10x16 digit reads as dirt, so it is a drawn ring matched to the digit stroke.
RING = [
    [0, 1, 1, 1, 0],
    [1, 1, 0, 1, 1],
    [1, 0, 0, 0, 1],
    [1, 1, 0, 1, 1],
    [0, 1, 1, 1, 0],
]

# SKY icons, 1x: a half sun with rays on a gray horizon, yellow for sunrise and orange
# for sunset. (An up/down arrow stacked on the sun read as a cross on a grave.)
SUN_RAYS = [
    [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0],
    [0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0],
    [0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0],
    [0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0],
    [1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1],
]
HORIZON = [[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]]

# ---------- input ----------

def _s(ctx, key, fallback):
    # An unset input can come back as None, so coerce before using it.
    v = ctx.inputs.get(key, fallback)
    if v == None:
        return fallback
    return str(v).strip()

def pad2(n):
    return str(n) if n >= 10 else "0" + str(n)

# The five named colors the color dropdowns offer. Anything else -- like a hex
# saved back when these were color wheels -- falls back to white.
TEXT_COLORS = {"White": "#FFFFFF", "Amber": "#FFBF00", "Green": "#00DC46",
               "Cyan": "#00DCDC", "Red": "#FF0000"}

def _color(ctx, key):
    return TEXT_COLORS.get(_s(ctx, key, "White"), "#FFFFFF")

# Meteorological temperature colors: the 10-degree bands of a TV/NWS
# temperature map, Fahrenheit, white when bitter cold, then purple through
# blue, green, yellow and orange to red when hot.
TEMP_BANDS = [
    [-10, "#FFFFFF"],   # below -10
    [0, "#CC66FF"],     # -10 to -1
    [10, "#9966FF"],    # 0s
    [20, "#3366FF"],    # 10s
    [32, "#3399FF"],    # 20s to freezing
    [40, "#33CCFF"],    # 32-39
    [50, "#33FFCC"],    # 40s
    [60, "#33FF66"],    # 50s
    [70, "#99FF33"],    # 60s
    [80, "#FFFF33"],    # 70s
    [90, "#FFAA00"],    # 80s
    [100, "#FF5500"],   # 90s
]
TEMP_HOT = "#FF0000"    # 100 and up

def temp_scale_color(f):
    for band in TEMP_BANDS:
        if f < band[0]:
            return band[1]
    return TEMP_HOT

# ---------- calendar ----------

def _civil_from_days(z):
    z = z + 719468
    era = (z if z >= 0 else z - 146096) // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    if m <= 2:
        y = y + 1
    return y, m, d

def local_parts(ctx, off_hours):
    # Shift to the zip's local time first, so the date turns over at local
    # midnight rather than UTC midnight.
    local = ctx.now.unix + int(off_hours * 3600.0)
    sod = local % 86400
    days = (local - sod) // 86400
    y, mo, d = _civil_from_days(days)
    return {
        "y": y,
        "mo": mo,
        "d": d,
        "wd": (days + 3) % 7,  # 0 = Monday, matches WEEKDAYS_FULL
    }

def format_date(ctx, t):
    # Choices are written as an example date. The long formats saved before
    # the 192 redesign (MM/DD/YYYY and friends) map onto their short form.
    fmt = _s(ctx, "dateformat", "SEP 14")
    mon = MONTHS[t["mo"] - 1]
    if fmt == "09/14" or fmt.startswith("MM/DD"):
        return pad2(t["mo"]) + "/" + pad2(t["d"])
    if fmt == "14/09" or fmt.startswith("DD/MM"):
        return pad2(t["d"]) + "/" + pad2(t["mo"])
    if fmt == "14 SEP" or fmt.startswith("DD MON"):
        return str(t["d"]) + " " + mon
    return mon + " " + str(t["d"])

# ---------- moon phase (same synodic-month math as the moon-phase app) ----------

SYNODIC = 29.530588853          # days, new moon to new moon
NEW_EPOCH = 947182440           # unix time of a known new moon: 2000-01-06 18:14 UTC

def _moon_phase(ctx):
    cycles = (float(ctx.now.unix) - float(NEW_EPOCH)) / 86400.0 / SYNODIC
    p = cycles - float(int(cycles))
    if p < 0.0:
        p = p + 1.0
    return p

def _moon_bitmaps(p):
    # A 9x9 disc split by the real terminator ellipse, so the icon shows the
    # actual current phase (crescent/quarter/gibbous/full) rather than a
    # fixed crescent glyph. Returns [lit part, whole disc].
    # Radius 4.5 rounds the disc (rows 5, 7, 9 ... 9, 7, 5 wide); at 4 its
    # edge-centre pixels stuck out as points.
    r = 4
    rr = 20.25
    t = math.cos(2.0 * math.pi * p)
    waxing = p < 0.5
    lit_grid = []
    disc_grid = []
    for dy in range(-r, r + 1):
        lit_row = []
        disc_row = []
        for dx in range(-r, r + 1):
            if float(dx * dx + dy * dy) > rr:
                lit_row.append(0)
                disc_row.append(0)
            else:
                w = math.sqrt(rr - float(dy * dy))
                xf = float(dx)
                lit = (xf >= t * w) if waxing else (xf <= -t * w)
                lit_row.append(1 if lit else 0)
                disc_row.append(1)
        lit_grid.append(lit_row)
        disc_grid.append(disc_row)
    return [lit_grid, disc_grid]

# The near side's dark seas on the 9x9 disc, roughly where they sit on the
# real moon: Imbrium upper left, Serenitatis and Tranquillitatis upper right,
# Procellarum down the left, Fecunditatis and Nubium lower. They are drawn on
# the lit part only, so more of the face fills in as the moon waxes.
MARIA = [
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 1, 0, 0, 0, 0, 0],
    [0, 0, 1, 1, 0, 1, 1, 0, 0],
    [0, 1, 1, 0, 0, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 1, 0],
    [0, 1, 1, 0, 0, 0, 0, 1, 0],
    [0, 0, 0, 1, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
]

def _moon(c, phase, x, y, scale):
    # The unlit side is drawn dim: a few days from new moon the lit sliver
    # alone read as a stray bracket, not a moon.
    grids = _moon_bitmaps(phase)
    lit = grids[0]
    seas = [[lit[r][k] * MARIA[r][k] for k in range(9)] for r in range(9)]
    _bmp(c, grids[1], x, y, MOON_DIM, scale)
    _bmp(c, lit, x, y, MOON_LIT, scale)
    _bmp(c, seas, x, y, MOON_MARE, scale)

# ---------- lookups ----------

def geocode(ctx):
    # {"ok": True, lat, lon, place, state}, or {"ok": False, ...}. "fatal" marks
    # a zip the user has to fix; a network failure is not fatal, so the date
    # still draws.
    zip = _s(ctx, "zip", "")
    if not zip:
        return {"ok": False, "fatal": True, "title": "NO ZIP CODE", "sub": "ADD ONE IN SETTINGS"}

    # Zip codes rarely move, so cache for a day.
    r = http.get("https://api.zippopotam.us/us/" + zip, ttl_seconds = 86400)
    if r["status_code"] == 404:
        return {"ok": False, "fatal": True, "title": "BAD ZIP CODE", "sub": zip.upper() + " NOT FOUND"}
    if r["status_code"] != 200:
        return {"ok": False, "fatal": False}

    places = r["json"].get("places", [])
    if not places:
        return {"ok": False, "fatal": True, "title": "BAD ZIP CODE", "sub": zip.upper() + " NOT FOUND"}

    p = places[0]
    return {
        "ok": True,
        "lat": float(p["latitude"]),
        "lon": float(p["longitude"]),
        "place": str(p.get("place name", "")).upper(),
        "state": str(p.get("state abbreviation", "")).upper(),
    }

# The date's UTC offset rides along with the weather: Open-Meteo answers with
# the zip's utc_offset_seconds (timezone=auto, DST applied), so there is no time
# API and no second input. What follows is the FALLBACK for when the weather
# feed is down -- Eastern, worked out locally -- so a dead feed costs the
# weather, not the date.
#
# US daylight saving: 2nd Sunday in March 02:00 -> 1st Sunday in November 02:00.
EASTERN_STD = -300   # minutes east of UTC

def _dfc(y, m, d):
    """Days since the Unix epoch (Howard Hinnant's algorithm)."""
    yy = y - 1 if m <= 2 else y
    era = (yy if yy >= 0 else yy - 399) // 400
    yoe = yy - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def _nth_sunday(y, m, n):
    """Day of the month of the nth Sunday. 1970-01-01 was a Thursday."""
    wd = (_dfc(y, m, 1) + 4) % 7      # 0 = Sunday
    return 1 + (7 - wd) % 7 + 7 * (n - 1)

def offset_hours(ctx):
    """Fallback offset (US Eastern), daylight saving already applied."""
    std = EASTERN_STD
    t = ctx.now.unix // 60
    y = ctx.now.year
    start = _dfc(y, 3, _nth_sunday(y, 3, 2)) * 1440 + 120 - std
    end = _dfc(y, 11, _nth_sunday(y, 11, 1)) * 1440 + 120 - std - 60
    off = std + 60 if (t >= start and t < end) else std
    return off / 60.0

def fetch_weather(lat, lon):
    r = http.get(
        "https://api.open-meteo.com/v1/forecast",
        params = {
            "latitude": str(lat),
            "longitude": str(lon),
            "current": "temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,is_day,cloud_cover",
            "hourly": "temperature_2m,weather_code,precipitation_probability,is_day,cloud_cover",
            "daily": "temperature_2m_max,temperature_2m_min,precipitation_probability_max,weather_code,sunrise,sunset",
            "forecast_days": "4",   # today plus the next three days; late hours reach past midnight
            "temperature_unit": "fahrenheit",
            "timezone": "auto",
        },
        ttl_seconds = 900,    # matches refresh: 900 in manifest.yaml
    )
    if r["status_code"] != 200:
        return None
    j = r["json"]
    if not j:
        return None
    return j

def fetch_all(ctx):
    # Both pages start here; the second page's calls come back from the cache.
    geo = geocode(ctx)
    wxj = fetch_weather(geo["lat"], geo["lon"]) if geo["ok"] else None
    off = offset_hours(ctx)
    if wxj != None and wxj.get("utc_offset_seconds", None) != None:
        off = float(wxj["utc_offset_seconds"]) / 3600.0
    return geo, wxj, local_parts(ctx, off)

def _first(d, key):
    # Today's value from one of Open-Meteo's daily arrays, or None.
    if d == None:
        return None
    arr = d.get(key, None)
    if arr == None or len(arr) == 0:
        return None
    return arr[0]

def whole(v):
    return int(v + 0.5) if v >= 0 else int(v - 0.5)

def deg(ctx, f):
    # Weather arrives in Fahrenheit; show it whole in the chosen unit. The
    # color scale always reads the Fahrenheit value, so 20C is 68F's color.
    if _s(ctx, "units", "F") == "C":
        return whole((f - 32) * 5 / 9)
    return whole(f)

def sun_time(s):
    # Local ISO time under timezone=auto: "2026-09-14T06:32" -> "6:32".
    if s == None or len(s) < 16:
        return "--"
    h = int(s[11]) * 10 + int(s[12]) if s[11].isdigit() and s[12].isdigit() else -1
    if h < 0:
        return "--"
    h12 = h % 12
    if h12 == 0:
        h12 = 12
    return str(h12) + ":" + s[14:16]

def hour_label(s):
    # "2026-09-14T15:00" -> "3P"; "PM" ran into the next cell.
    h = int(s[11:13])
    h12 = h % 12
    if h12 == 0:
        h12 = 12
    return str(h12) + ("A" if h < 12 else "P")

def next_hours(wxj, n):
    # The n hours after the current one, from Open-Meteo's hourly arrays
    # (local times under timezone=auto). Each is
    # [label, temp, code, rain, is_day, cloud cover %].
    cur = wxj.get("current", None)
    hourly = wxj.get("hourly", None)
    if cur == None or hourly == None:
        return []
    now = str(cur.get("time", ""))[:13]
    times = hourly.get("time", [])
    start = -1
    for i in range(len(times)):
        if str(times[i])[:13] == now:
            start = i + 1
            break
    if start < 0:
        return []
    out = []
    for i in range(start, min(start + n, len(times))):
        t = hourly["temperature_2m"][i]
        code = hourly["weather_code"][i]
        rain = hourly["precipitation_probability"][i]
        if t == None or code == None:
            continue
        cover = hourly.get("cloud_cover", [])
        out.append([hour_label(str(times[i])), t, int(code),
                    rain, int(hourly["is_day"][i] or 0) == 1,
                    cover[i] if i < len(cover) else None])
    return out

def next_days(wxj, n):
    # The n days after today, from Open-Meteo's daily arrays. Each is
    # [weekday, high, low, code, chance of precipitation].
    daily = wxj.get("daily", None)
    if daily == None:
        return []
    times = daily.get("time", [])
    out = []
    for i in range(1, min(n + 1, len(times))):
        s = str(times[i])
        hi = daily["temperature_2m_max"][i]
        lo = daily["temperature_2m_min"][i]
        code = daily["weather_code"][i]
        if len(s) < 10 or hi == None or lo == None or code == None:
            continue
        days = _dfc(int(s[0:4]), int(s[5:7]), int(s[8:10]))
        out.append([WEEKDAYS_FULL[(days + 3) % 7][:3], hi, lo, int(code),
                    daily["precipitation_probability_max"][i]])
    return out

# ---------- weather icon + condition text ----------

# Open-Meteo has no "mostly cloudy" code: 3 covers everything from mostly
# cloudy to overcast. Below this cloud cover (the NWS overcast line, 7/8 of
# the sky) a code 3 night still lets the moon through.
OVERCAST_COVER = 88

def mostly_cloudy(code, cover):
    return code == 3 and cover != None and cover < OVERCAST_COVER

RAIN_CODES = [51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82]
SNOW_CODES = [71, 73, 75, 77, 85, 86]
ICE_CODES = [56, 57, 66, 67]

def precip_type(code):
    # The kind of precipitation a day's code calls for. A dry day still shows
    # its chance, as rain.
    if code >= 95:
        return "STORM"
    if code in ICE_CODES:
        return "ICE"
    if code in SNOW_CODES:
        return "SNOW"
    return "RAIN"

def _bmp(c, bitmap, x, y, color, scale):
    for ry in range(len(bitmap)):
        row = bitmap[ry]
        for rx in range(len(row)):
            if not row[rx]:
                continue
            if scale <= 1:
                c.pixel(x + rx, y + ry, color)
            else:
                c.rect(x + rx * scale, y + ry * scale,
                       x + rx * scale + scale - 1, y + ry * scale + scale - 1,
                       fill = color)

def draw_condition(c, code, is_day, phase, cover, x, y, scale):
    # Every glyph stays inside 9 rows x scale, so nothing reaches the
    # condition text drawn one gap below the icon.
    if code == 0 or code == 1:
        if is_day:
            _bmp(c, SUN, x, y, "yellow", scale)
        else:
            _moon(c, phase, x, y, scale)
    elif code == 2:
        # Partly cloudy: sun peeking out from behind the cloud, or the moon
        # over a low cloud.
        if is_day:
            _bmp(c, SUN, x, y, "yellow", scale)
            _bmp(c, CLOUD, x, y + 3 * scale, "gray", scale)
        else:
            _moon(c, phase, x, y, scale)
            _bmp(c, LOW_CLOUD, x, y + 5 * scale, "gray", scale)
    elif mostly_cloudy(code, cover) and not is_day:
        # Mostly cloudy at night: the cloud rides higher, so only the top of
        # the moon shows over it.
        _moon(c, phase, x, y, scale)
        _bmp(c, CLOUD, x, y + 2 * scale, "gray", scale)
    elif code == 45 or code == 48:
        _bmp(c, FOG, x, y + scale, "gray", scale)
    elif code in RAIN_CODES:
        _bmp(c, CLOUD, x, y, "gray", scale)
        _bmp(c, RAINDROPS, x, y + 6 * scale, "cyan", scale)
    elif code in SNOW_CODES:
        _bmp(c, CLOUD, x, y, "gray", scale)
        _bmp(c, SNOWFLAKES, x, y + 6 * scale, "white", scale)
    elif code >= 95:
        # The bolt starts inside the cloud: at row 5 its 5 rows ran to row 9,
        # one past the 9-row box and into the condition text.
        _bmp(c, CLOUD, x, y, "gray", scale)
        _bmp(c, LIGHTNING, x + 2 * scale, y + 4 * scale, "amber", scale)
    else:
        # 3 = overcast, and any unmapped code.
        _bmp(c, CLOUD, x, y + 2 * scale, "gray", scale)

def condition_label(code, is_day, cover):
    # Each fits the ~54px left of the humidity on TODAY's bottom row.
    # Clear sky at night: moon icon, "CLEAR" text (same slot FOG etc. use).
    if code == 0:
        return "SUNNY" if is_day else "CLEAR"
    if code == 1:
        return "MOSTLY SUN" if is_day else "MOSTLY CLR"
    if code == 2:
        return "PTLY CLOUDY"
    if mostly_cloudy(code, cover) and not is_day:
        return "MOSTLY CLDY"
    if code == 3:
        return "CLOUDY"
    if code == 45:
        return "FOG"
    if code == 48:
        return "ICY FOG"
    if code == 51:
        return "LT DRIZZLE"
    if code == 53:
        return "DRIZZLE"
    if code == 55:
        return "HVY DRIZZLE"
    if code == 56:
        return "LT FZ DRZL"
    if code == 57:
        return "FZ DRIZZLE"
    if code == 61:
        return "LIGHT RAIN"
    if code == 63:
        return "RAIN"
    if code == 65:
        return "HEAVY RAIN"
    if code == 66:
        return "LT FZ RAIN"
    if code == 67:
        return "FZ RAIN"
    if code == 71:
        return "LIGHT SNOW"
    if code == 73:
        return "SNOW"
    if code == 75:
        return "HEAVY SNOW"
    if code == 77:
        return "SNOW GRAINS"
    if code == 80:
        return "LT SHOWERS"
    if code == 81:
        return "SHOWERS"
    if code == 82:
        return "HVY SHOWERS"
    if code == 85:
        return "LT SNOW SHW"
    if code == 86:
        return "SNOW SHWRS"
    if code == 95:
        return "T-STORMS"
    if code == 96:
        return "STORM + HAIL"
    if code == 99:
        return "SVR STORMS"
    return "CLOUDY"

# ---------- weather background ----------
#
# An optional backdrop for the current conditions, kept dark so every color
# drawn over it still reads: a blue sky, a starry night, a low cloud deck,
# fog lying low, slanted rain, flecks of snow, or a storm's heavy rain lit
# from above with a pale yellow bolt. The texture sits at fixed pseudo-random
# spots, so it does not shift between refreshes.

def _hex(v):
    d = "0123456789ABCDEF"
    return d[v // 16] + d[v % 16]

def _mix(a, b, t):
    # a, b: [r, g, b] ints; t 0..1.
    return "#" + "".join([_hex(int(a[i] + (b[i] - a[i]) * t)) for i in range(3)])

def _grad(c, top, bot):
    for y in range(32):
        c.line(0, y, 191, y, _mix(top, bot, y / 31.0))

def _hash(i):
    return (i * 2654435761) % 4294967296

def bg_kind(code, is_day, cover):
    if code in [0, 1]:
        return "clear"
    if code == 2:
        return "partly"
    if code in [45, 48]:
        return "fog"
    if code >= 95:
        return "storm"
    if code in SNOW_CODES:
        return "snow"
    if code in RAIN_CODES:
        return "rain"
    return "cloudy"

def _streaks(c, n, seed, c1, c2):
    # Slanted rain: 2-3px diagonal streaks at fixed spots.
    for i in range(n):
        h = _hash(i + seed)
        x = h % 192
        y = (h // 192) % 30
        c.pixel(x, y, c1)
        c.pixel(x - 1, y + 1, c2)
        if i % 2:
            c.pixel(x - 2, y + 2, c2)

STORM_BOLT = [
    [0, 0, 0, 1, 1],
    [0, 0, 1, 1, 0],
    [0, 0, 1, 0, 0],
    [0, 1, 1, 0, 0],
    [0, 1, 1, 1, 1],
    [0, 0, 0, 1, 0],
    [0, 0, 1, 1, 0],
    [0, 0, 1, 0, 0],
    [0, 1, 0, 0, 0],
]

def weather_bg(c, code, is_day, cover, bolt_x):
    k = bg_kind(code, is_day, cover)
    if k == "clear":
        if is_day:
            _grad(c, [4, 30, 80], [14, 60, 110])
        else:
            _grad(c, [0, 0, 10], [6, 10, 34])
            for i in range(40):
                h = _hash(i + 7)
                c.pixel(h % 192, (h // 192) % 24, "#3C3C50" if i % 3 else "#64647A")
    elif k == "partly":
        # Blue sky going gray toward the bottom: half sky, half cloud.
        if is_day:
            _grad(c, [14, 52, 110], [40, 52, 68])
        else:
            _grad(c, [2, 4, 20], [22, 24, 32])
            for i in range(16):
                h = _hash(i + 7)
                c.pixel(h % 192, (h // 192) % 10, "#3C3C50")
    elif k == "cloudy":
        # A low, even overcast filling the whole page (no fade to black at
        # the bottom), with a lumpy cloud deck along the top; kept dark so
        # the gray cloud icon still stands off it.
        if is_day:
            _grad(c, [18, 20, 26], [22, 24, 30])
            deck = "#2A2D36"
        else:
            _grad(c, [10, 10, 14], [13, 13, 18])
            deck = "#1A1B21"
        for x in range(192):
            h = _hash(x // 6 + 900)
            c.line(x, 0, x, 1 + h % 3, deck)
    elif k == "fog":
        # Fog lies low: dark above, a soft haze thickening toward the ground,
        # with a few broken wisps.
        if is_day:
            _grad(c, [8, 8, 10], [30, 30, 32])
            wisp = "#26262A"
        else:
            _grad(c, [3, 3, 4], [16, 16, 18])
            wisp = "#141416"
        for i in range(14):
            h = _hash(i + 700)
            x = h % 180
            y = 12 + (h // 180) % 18
            c.line(x, y, x + 8 + (h // 5000) % 14, y, wisp)
    elif k == "rain":
        _grad(c, [10, 18, 30] if is_day else [4, 8, 16], [14, 24, 38] if is_day else [6, 12, 22])
        _streaks(c, 70, 300, "#1E3A5A", "#16304C")
    elif k == "snow":
        _grad(c, [22, 26, 34] if is_day else [8, 10, 16], [32, 36, 46] if is_day else [14, 16, 24])
        for i in range(60):
            h = _hash(i + 500)
            c.pixel(h % 192, (h // 192) % 32, "#4A4E5C")
    elif k == "storm":
        # Heavier, darker rain than "rain", lit from above by a flash, with a
        # faint bolt in open sky.
        _grad(c, [30, 26, 44], [6, 8, 16])
        _streaks(c, 110, 300, "#26304A", "#1C2438")
        if bolt_x != None:
            _bmp(c, STORM_BOLT, bolt_x, 4, "#8C8040", 2)

def paint_bg(c, ctx, wxj, bolt_x):
    # Off by default: the plain black page. On, the current conditions tint
    # the whole page behind everything else.
    if _s(ctx, "weatherbg", "Off") != "On":
        return
    cur = wxj.get("current", None) if wxj != None else None
    if cur == None:
        return
    weather_bg(c, int(cur.get("weather_code", 3)), int(cur.get("is_day", 1)) == 1,
               cur.get("cloud_cover", None), bolt_x)

# ---------- text helpers ----------

def clip(c, text, font, maxw):
    # Nothing in the API clips, so anything from a feed goes through here.
    if c.text_width(text, font) <= maxw:
        return text
    for n in range(len(text) - 1, 0, -1):
        s = text[:n].rstrip() + ".."
        if c.text_width(s, font) <= maxw:
            return s
    return ""

def place_lines(c, place, maxw):
    # Just the town (the panel already knows its state), in 4x5. A name too
    # long for one line wraps at the word break that balances the two lines
    # best; only a name that can't fit even then is clipped.
    if c.text_width(place, "4x5") <= maxw:
        return [place]
    words = place.split(" ")
    best = None
    best_w = 0
    for i in range(1, len(words)):
        a = " ".join(words[:i])
        b = " ".join(words[i:])
        w = max(c.text_width(a, "4x5"), c.text_width(b, "4x5"))
        if w <= maxw and (best == None or w < best_w):
            best = [a, b]
            best_w = w
    if best != None:
        return best
    if len(words) < 2:
        return [clip(c, place, "4x5", maxw)]
    half = len(words) // 2
    return [clip(c, " ".join(words[:half]), "4x5", maxw), clip(c, " ".join(words[half:]), "4x5", maxw)]

def nodata(c, title, sub):
    cx = (LEFT + RIGHT + 1) // 2
    w = RIGHT - LEFT + 1
    c.text(clip(c, title, "6x8", w), cx, 10, font = "6x8", color = "white", align = "center")
    c.text(clip(c, sub, "4x5", w), cx, 20, font = "4x5", color = LABEL, align = "center")

def left_zone_w(c):
    # Sized to the widest date any day can produce, so the divider and the
    # weather zone stay put from one day to the next.
    w = c.text_width("WEDNESDAY", "5x7")
    for m in MONTHS:
        w = max(w, c.text_width(m + " 30", "10x16"), c.text_width("30 " + m, "10x16"))
    return w

# ---------- pages ----------

def today(c, ctx):
    c.fill("black")
    geo, wxj, t = fetch_all(ctx)
    if not geo["ok"] and geo["fatal"]:
        nodata(c, geo["title"], geo["sub"])
        return

    # x 144 is open sky between the temperature and the H/L column.
    paint_bg(c, ctx, wxj, 144)

    # Left zone: weekday (5x7, y 3-9) over the big date (10x16, y 12-27).
    date_color = _color(ctx, "datecolor")
    lw = left_zone_w(c)
    cx = LEFT + lw // 2
    c.text(WEEKDAYS_FULL[t["wd"]], cx, 3, font = "5x7", color = date_color, align = "center")
    c.text(format_date(ctx, t), cx, 12, font = "10x16", color = date_color, align = "center")

    dx = LEFT + lw + GAP
    c.line(dx, 3, dx, 28, DIVIDER)
    rx = dx + 1 + GAP
    rw = RIGHT - rx + 1

    cur = wxj.get("current", None) if wxj != None else None
    temp = cur.get("temperature_2m", None) if cur != None else None
    if temp == None:
        c.text("NO WEATHER", rx + rw // 2, 12, font = "6x8", color = LABEL, align = "center")
        return

    # High, low, feels-like (FLS) and humidity fill a right-hand column top
    # to bottom at an even 8px pitch, the last row on the condition's line:
    # labels right-aligned on HUM's M, values left-aligned after them. The
    # column is sized for "HUM 100%"; the town, icon, temperature and
    # condition get everything left of it.
    col = RIGHT + 1 - c.text_width("HUM 100%", "4x5")
    daily = wxj.get("daily", None)
    hi = _first(daily, "temperature_2m_max")
    lo = _first(daily, "temperature_2m_min")
    rows = []
    if hi != None and lo != None:
        rows.append(["H", str(deg(ctx, hi)), HIGH_RED])
        rows.append(["L", str(deg(ctx, lo)), LOW_BLUE])
    feels = cur.get("apparent_temperature", None)
    if feels != None:
        rows.append(["FLS", str(deg(ctx, feels)), LABEL])
    hum = cur.get("relative_humidity_2m", None)
    if hum != None:
        rows.append(["HUM", str(whole(hum)) + "%", HUM_GREEN])
    vx = RIGHT + 1 - c.text_width("100%", "4x5")
    for i in range(len(rows)):
        row = rows[i]
        y = 26 - 8 * (len(rows) - 1 - i)
        c.text(row[0], vx - 2 - c.text_width(row[0], "4x5"), y, font = "4x5", color = row[2])
        c.text(row[1], vx, y, font = "4x5", color = "white")
        if row[0] in ["H", "L", "FLS"]:
            # Degrees: a single dot, level with the top of the digits.
            c.pixel(vx + c.text_width(row[1], "4x5") + 1, y, "white")
    zw = (col - 4 - rx) if len(rows) > 0 else rw

    # The town: one line (y 1-5) with the 2x icon (y 7-24) beside the 10x16
    # temperature (y 8-23). A town that wraps to two lines (y 1-11) shrinks
    # the icon to 1x (y 14-22) and the temperature to 8x10 (y 13-22).
    # The condition stays on y 26-30 either way.
    lines = place_lines(c, geo["place"], zw)
    for i in range(len(lines)):
        c.text(lines[i], rx, 1 + 6 * i, font = "4x5", color = "white")
    small = len(lines) > 1

    code = int(cur.get("weather_code", 3))
    is_day = int(cur.get("is_day", 1)) == 1
    cover = cur.get("cloud_cover", None)
    tcolor = temp_scale_color(whole(temp))
    ts = str(deg(ctx, temp))
    if small:
        draw_condition(c, code, is_day, _moon_phase(ctx), cover, rx, 14, 1)
        tx, ty, tfont = rx + 9 + 3, 13, "8x10"
    else:
        draw_condition(c, code, is_day, _moon_phase(ctx), cover, rx, 7, 2)
        # A 3-digit or below-zero reading drops to the narrower 7x16.
        tx, ty, tfont = rx + 18 + 4, 8, ("10x16" if len(ts) < 3 else "7x16")
    c.text(ts, tx, ty, font = tfont, color = tcolor)
    _bmp(c, RING, tx + c.text_width(ts, tfont) + 1, ty, tcolor, 1)

    c.text(clip(c, condition_label(code, is_day, cover), "4x5", zw), rx, 26,
           font = "4x5", color = "white")


# A 3x3 degree ring for the small hourly temperatures.
RING_SMALL = [
    [1, 1, 1],
    [1, 0, 1],
    [1, 1, 1],
]

def forecast_mode(ctx):
    return "days" if _s(ctx, "forecast", "Next 6 hours") == "Next 3 days" else "hours"

def small_temp(c, ctx, f, x, y, color):
    # A 5x7 temperature with its small ring; returns the width drawn.
    ts = str(deg(ctx, f))
    c.text(ts, x, y, font = "5x7", color = color)
    w = c.text_width(ts, "5x7")
    _bmp(c, RING_SMALL, x + w + 1, y, color, 1)
    return w + 1 + len(RING_SMALL[0])

def hour_cell(c, ctx, h, phase, x, y):
    # One hour, 15px tall from y: the hour over its drawn condition (1x, 9x9)
    # on the left; the 5x7 temperature over the 4x5 chance of rain beside it.
    c.text(h[0], x, y, font = "4x5", color = LABEL)
    draw_condition(c, h[2], h[4], phase, h[5], x, y + 6, 1)
    tx = x + c.text_width("12A", "4x5") + 2
    small_temp(c, ctx, h[1], tx, y + 1, "white")
    rain = "--" if h[3] == None else str(whole(h[3])) + "%"
    c.text(rain, tx, y + 10, font = "4x5", color = "cyan")

def day_cell(c, ctx, d, x, cellw):
    # One day, top to bottom: the weekday, the drawn condition beside the high
    # (white) over the low (gray), then the kind and chance of precipitation.
    c.text(d[0], x, 1, font = "4x5", color = LABEL)
    draw_condition(c, d[3], True, 0.0, None, x, 10, 1)
    small_temp(c, ctx, d[1], x + 12, 7, "white")
    small_temp(c, ctx, d[2], x + 12, 17, LABEL)
    chance = "--" if d[4] == None else str(whole(d[4])) + "%"
    p = precip_type(d[3]) + " " + chance
    if c.text_width(p, "4x5") > cellw:
        p = chance
    c.text(p, x, 26, font = "4x5", color = "cyan")

# A cell's widest case: "12A" beside "100" and its ring; a day's "RAIN 100%".
HOUR_CELL_W = 36
DAY_CELL_W = 40
DAYS = 3

def sun_row(c, label, value, x, y, sun_color):
    # One stacked sun row, 14px tall from y: the horizon icon, then the gray
    # label over the 6x8 time in the sun's own color.
    _bmp(c, SUN_RAYS, x, y + 4, sun_color, 1)
    _bmp(c, HORIZON, x, y + 9, "gray", 1)
    tx = x + len(SUN_RAYS[0]) + 3
    c.text(label, tx, y, font = "4x5", color = LABEL)
    c.text(value, tx, y + 6, font = "6x8", color = LABEL if value == "--" else sun_color)

def sky(c, ctx):
    c.fill("black")
    geo, wxj, t = fetch_all(ctx)
    if not geo["ok"] and geo["fatal"]:
        nodata(c, geo["title"], geo["sub"])
        return

    daily = wxj.get("daily", None) if wxj != None else None
    if daily == None:
        nodata(c, "NO WEATHER", "CHECK BACK SOON")
        return

    paint_bg(c, ctx, wxj, None)

    # The sun zone, sized to its widest text: sunrise stacked over sunset. It
    # sits on the right beside the hours, and moves to the left for the days.
    sw = len(SUN_RAYS[0]) + 3 + max(c.text_width("SUNRISE", "4x5"), c.text_width("10:15", "6x8"))
    days_mode = forecast_mode(ctx) == "days"
    sx = LEFT if days_mode else RIGHT - sw + 1
    dx = sx + sw + GAP if days_mode else sx - GAP - 1
    c.line(dx, 3, dx, 28, DIVIDER)
    sun_row(c, "SUNRISE", sun_time(_first(daily, "sunrise")), sx, 1, "yellow")
    sun_row(c, "SUNSET", sun_time(_first(daily, "sunset")), sx, 17, "orange")

    # The forecast zone, its columns spread so the last ends at the zone's
    # edge, the spare width going between them.
    fx = dx + 1 + GAP if days_mode else LEFT
    fw = (RIGHT + 1 - fx) if days_mode else (dx - GAP - LEFT)
    if days_mode:
        items = next_days(wxj, DAYS)
    else:
        items = next_hours(wxj, 6)
    if not items:
        c.text("NO FORECAST", fx + fw // 2, 13, font = "4x5", color = LABEL, align = "center")
        return

    if days_mode:
        cw = (fw - DAY_CELL_W) // (DAYS - 1)
        for i in range(len(items)):
            day_cell(c, ctx, items[i], fx + i * cw, DAY_CELL_W)
        return

    # The next six hours, three over three. Each row is 15px tall; the second
    # starts at 17, leaving 2px between them and ending on the panel's last row.
    phase = _moon_phase(ctx)
    cw = (fw - HOUR_CELL_W) // 2
    for i in range(len(items)):
        hour_cell(c, ctx, items[i], phase, fx + (i % 3) * cw, 0 if i < 3 else 17)
