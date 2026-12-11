# Chicago NWI Marine Conditions v2.10.14
# One shared source for V2 64x32 and SCROLL 128x32.
# Current conditions and warning-detail screens preserved.
# New: selectable southern Lake Michigan nearshore/open-lake forecasts.
# Compact adaptive pages, pinned alerts and one SCROLL lake-level page.
# SCROLL preview subframes (1/3, 2/3, 3/3) are a Studio presentation detail.
# NOAA and NWS times are UTC; no imports or try/except.

WIND_MAX = 3600
TEMP_MAX = 14400
LEVEL_MAX = 7200  # Current NOAA level must be within 2 hours.
LEVEL_WEEK = 7 * 86400
LEVEL_YEAR = 365 * 86400
LAKE_CHART_DATUM_FT = 577.5  # Lake Michigan LWD elevation, IGLD85 (NOAA chart reference).
NDBC_URL = "https://www.ndbc.noaa.gov/data/latest_obs/latest_obs.txt"
NDBC_HISTORY = "https://www.ndbc.noaa.gov/data/5day2/"
LOT_URL = "https://tgftp.nws.noaa.gov/data/raw/fz/fzus53.klot.nsh.lot.txt"
IWX_URL = "https://tgftp.nws.noaa.gov/data/raw/fz/fzus53.kiwx.nsh.iwx.txt"
OPEN_URL = "https://tgftp.nws.noaa.gov/data/raw/fz/fzus63.kmkx.glf.lm.txt"
ALERT_URL = "https://api.weather.gov/alerts/active?zone=LMZ740,LMZ741,LMZ742,LMZ743,LMZ744,LMZ745,LMZ046,LMZ043,LMZ777,LMZ779,LMZ080"
# NOAA CO-OPS station 9087044: Calumet Harbor water level in feet
# above Great Lakes Low Water Datum (LWD, chart datum).
# Optional CO-OPS observations: current, 7-day and annual comparisons.
LEVEL_BASE = "https://api.tidesandcurrents.noaa.gov/api/prod/datagetter?station=9087044&product=water_level&datum=LWD&time_zone=gmt&units=english&format=json&application=Chicago_NWI_Marine"
NOAA_HEADERS = {"User-Agent": "Chicago-NWI-Marine/2.10.14", "Accept": "text/plain"}
NWS_HEADERS = {"User-Agent": "Chicago-NWI-Marine/2.10.14", "Accept": "application/geo+json"}
# NWS /products/.../latest returns JSON with the original productText.
# Use the product representation, not the GeoJSON alert representation.
NWS_PRODUCT_HEADERS = {"User-Agent": "Chicago-NWI-Marine/2.10.14", "Accept": "application/ld+json"}
LOT_API_LATEST = "https://api.weather.gov/products/types/NSH/locations/LOT/latest"

WIND_ALL = ["CMTI2", "CHII2", "CNII2", "45198", "45174", "45170"]
BUOY_ALL = ["45214", "45198", "45174", "45170"]
LOT_ZONES = ["LMZ740", "LMZ741", "LMZ742", "LMZ743", "LMZ744", "LMZ745"]
IWX_ZONES = ["LMZ046", "LMZ043"]
OPEN_ZONES = ["LMZ777", "LMZ779", "LMZ080"]
NEAR_ZONES = LOT_ZONES + IWX_ZONES
ALL_ZONES = NEAR_ZONES + OPEN_ZONES
OUTLOOK_PAGES = 4

WIND_CHOICES = {
    "Calumet Harbor (CMTI2)": "CMTI2",
    "Harrison-Dever Crib (CHII2)": "CHII2",
    "Chicago Crib": "CHII2",
    "Navy Pier (CNII2)": "CNII2",
    "Chicago Buoy (45198)": "45198",
    "Wilmette Buoy (45174)": "45174",
    "Michigan City Buoy (45170)": "45170",
}
BUOY_CHOICES = {
    "South Michigan Spotter (45214)": "45214",
    "South Spotter": "45214",
    "Chicago Buoy (45198)": "45198",
    "Wilmette Buoy (45174)": "45174",
    "Michigan City Buoy (45170)": "45170",
}
ZONE_CHOICES = {
    "Winthrop - Wilmette (LMZ740)": "LMZ740",
    "Wilmette - Northerly Island (LMZ741)": "LMZ741",
    "Northerly Island - Calumet (LMZ742)": "LMZ742",
    "Calumet - Gary (LMZ743)": "LMZ743",
    "Gary - Burns Harbor (LMZ744)": "LMZ744",
    "Burns Harbor - Michigan City (LMZ745)": "LMZ745",
    "Michigan City - New Buffalo (LMZ046)": "LMZ046",
    "Mich City-New Buffalo": "LMZ046",
    "Burns Hbr-Mich City": "LMZ745",
    "N Island-Calumet": "LMZ742",
    "Calumet-Gary": "LMZ743",
    "Gary-Burns Hbr": "LMZ744",
    "New Buffalo-St Joe": "LMZ043",
    "New Buffalo - St. Joseph (LMZ043)": "LMZ043",
    "Offshore Winthrop - Wilmette (LMZ777)": "LMZ777",
    "Offshore Wilmette - Michigan City (LMZ779)": "LMZ779",
    "Offshore Michigan City - St. Joseph (LMZ080)": "LMZ080",
}


ZONE_PRESETS = {
    "Chicago to Gary": ["LMZ742", "LMZ743"],
    "Chicago shoreline": ["LMZ740", "LMZ741", "LMZ742"],
    "Indiana shoreline": ["LMZ743", "LMZ744", "LMZ745", "LMZ046"],
    "Chicago to Michigan City": ["LMZ741", "LMZ742", "LMZ743", "LMZ744", "LMZ745"],
    "All nearshore areas": NEAR_ZONES,
    "All offshore areas": OPEN_ZONES,
    "All supported areas": ALL_ZONES,
}

# Short dropdown values keep the device config string well under the
# ESP32's 255-byte limit. Each maps to the internal name used below;
# the older long names are still accepted for saved settings.
SHORT_VALUES = {
    "AllWind": "All wind stations",
    "Calumet": "Calumet Harbor (CMTI2)",
    "ChiCrib": "Chicago Crib",
    "NavyPier": "Navy Pier (CNII2)",
    "ChiBuoy": "Chicago Buoy (45198)",
    "Wilmette": "Wilmette Buoy (45174)",
    "MichCity": "Michigan City Buoy (45170)",
    "AllBuoys": "All wave buoys",
    "SSpotter": "South Spotter",
    "ChiToGary": "Chicago to Gary",
    "ChiShore": "Chicago shoreline",
    "IndShore": "Indiana shoreline",
    "ChiToMichCity": "Chicago to Michigan City",
    "Nearshore": "All nearshore areas",
    "Offshore": "All offshore areas",
    "AllAreas": "All supported areas",
    "NIslandCalumet": "N Island-Calumet",
    "CalumetGary": "Calumet-Gary",
    "GaryBurns": "Gary-Burns Hbr",
    "BurnsMichCity": "Burns Hbr-Mich City",
    "MichCityNewBuf": "Mich City-New Buffalo",
    "NewBufStJoe": "New Buffalo-St Joe",
    "SameAsWarn": "Use my warning areas",
    "Auto": "Auto (adaptive)",
    "TmrwNight": "Tomorrow Night",
    "Rotate": "Rotate periods",
}


def _long(name):
    return SHORT_VALUES.get(name, name)


def _enabled(ctx, key):
    # Legacy saved settings may not include newly added checkboxes.
    default = "false" if key == "level" else "true"
    v = str(ctx.inputs.get(key, default)).lower()
    return v == "true" or v == "yes" or v == "on" or v == "1"


def _pick(ctx, key, default, mapping, all_label, all_codes):
    raw = ctx.inputs.get(key, default)
    if raw == None:
        raw = default
    chosen = []
    for name in str(raw).split(","):
        name = _long(name.strip())
        if name == all_label:
            return all_codes
        code = mapping.get(name)
        if code != None and code not in chosen:
            chosen.append(code)
    if len(chosen) == 0:
        return [mapping[default]]
    return chosen


def _winds(ctx):
    return _pick(ctx, "wind", "Calumet Harbor (CMTI2)", WIND_CHOICES, "All wind stations", WIND_ALL)


def _buoys(ctx):
    return _pick(ctx, "buoy", "South Spotter", BUOY_CHOICES, "All wave buoys", BUOY_ALL)


def _zone_select(ctx, key, default):
    raw = ctx.inputs.get(key, default)
    if raw == None:
        raw = default
    preset = ZONE_PRESETS.get(_long(str(raw)))
    if preset != None:
        return preset
    selected = []
    for name in str(raw).split(","):
        name = _long(name.strip())
        if name == "All supported areas":
            return ALL_ZONES
        if name == "All nearshore areas":
            for code in NEAR_ZONES:
                if code not in selected:
                    selected.append(code)
        elif name == "All offshore areas":
            for code in OPEN_ZONES:
                if code not in selected:
                    selected.append(code)
        elif name == "All six NWS areas" or name == "All six forecast areas":
            for code in LOT_ZONES:
                if code not in selected:
                    selected.append(code)
        elif name == "Use my warning areas":
            for code in _warnings_zones(ctx):
                if code not in selected:
                    selected.append(code)
        else:
            code = ZONE_CHOICES.get(name)
            if code != None and code not in selected:
                selected.append(code)
    if len(selected) == 0:
        return ZONE_PRESETS.get(default, [ZONE_CHOICES.get(default, "LMZ742")])
    # Geographic order; duplicate selections are consolidated.
    result = []
    for code in ALL_ZONES:
        if code in selected:
            result.append(code)
    return result


def _warnings_zones(ctx):
    return _zone_select(ctx, "wzones", "Chicago to Michigan City")

def _forecast_zones(ctx):
    return _zone_select(ctx, "fzones", "Chicago to Michigan City")

def _station_label(code):
    return {
        "CMTI2": "CALUMET HARBOR", "CHII2": "CHICAGO CRIB",
        "CNII2": "NAVY PIER", "45198": "CHICAGO BUOY",
        "45174": "WILMETTE BUOY", "45170": "MICH CITY BUOY",
    }.get(code, "SELECTED STATION")


def _zone_label(code):
    return {
        "LMZ740": "WINTHROP-WILMETTE", "LMZ741": "WILMETTE-N ISLAND",
        "LMZ742": "N ISLAND-CALUMET", "LMZ743": "CALUMET-GARY",
        "LMZ744": "GARY-BURNS HBR", "LMZ745": "BURNS-MICH CITY",
        "LMZ046": "MICH CITY-NEW BUFF", "LMZ043": "NEW BUFF-ST JOSEPH",
        "LMZ777": "OFF WIN-WILMETTE", "LMZ779": "OFF WIL-MICH CITY",
        "LMZ080": "OFF MICH CITY-ST JOE",
    }.get(code, code)


def _zone_short(code):
    return {
        "LMZ740": "WIN-WIL", "LMZ741": "WIL-NI", "LMZ742": "NI-CAL",
        "LMZ743": "CAL-GRY", "LMZ744": "GRY-BH", "LMZ745": "BH-MCY",
        "LMZ046": "MCY-NB", "LMZ043": "NB-SJ",
        "LMZ777": "WIN-WIL O", "LMZ779": "WIL-MCY O", "LMZ080": "MCY-SJ O",
    }.get(code, code)


def _forecast_zone_span(zones):
    # A single NWS product section may apply to multiple marine zones.
    # Never label all of those waters with just the FIRST selected zone.
    # Only collapse a numeric range if every selected zone is consecutive.
    if len(zones) == 0:
        return "SELECTED WATERS"
    if len(zones) == 1:
        return zones[0]
    first = zones[0]
    consecutive = True
    for i in range(1, len(zones)):
        if not zones[i].startswith("LMZ") or not first.startswith("LMZ"):
            consecutive = False
            break
        if int(zones[i][3:]) != int(zones[i - 1][3:]) + 1:
            consecutive = False
            break
    if consecutive:
        return first + "-" + zones[-1][3:]
    # For disconnected selected zones, don't imply that the omitted
    # intermediate waters are covered by this product.
    result = first
    for code in zones[1:]:
        result += "/" + code[3:]
    return result


def _forecast_scope(group):
    # Compact but truthful location label for one forecast group.
    zones = group["zones"]
    span = _forecast_zone_span(zones)
    title = group["title"]
    if "CHICAGO SHORE" in title:
        return "CHI " + span
    if "INDIANA SHORE" in title:
        return "IND " + span
    if "SOUTH OPEN LAKE" in title:
        return "OPEN " + span
    if "CHICAGO/INDIANA" in title:
        return "CHI/IND " + span
    if len(zones) == 1:
        # Put the zone ID first so it remains visible if a long geographic
        # label would otherwise be clipped on a narrow V2 display.
        return span + " " + title
    return span


def _fit(c, label, font, width):
    for n in range(len(label), -1, -1):
        if c.text_width(label[:n], font=font) <= width:
            return label[:n]
    return ""


def _off(c, section):
    c.fill("black")
    _anchors(c)
    _header(c, "CHICAGO NWI MARINE", "green", "4x7")
    c.line(0, 9, 127, 9, "darkgray")
    c.text(section + " OFF", 2, 15, font="5x7", color="darkgray")


def _digits(value):
    if value == "":
        return False
    for i in range(len(value)):
        if value[i] < "0" or value[i] > "9":
            return False
    return True


def _num(value):
    if value == "" or value == "MM" or value == "-":
        return None
    digits = 0
    dots = 0
    for i in range(len(value)):
        ch = value[i]
        if ch >= "0" and ch <= "9":
            digits += 1
        elif ch == ".":
            dots += 1
        elif ch == "-" and i == 0:
            pass
        else:
            return None
    if digits == 0 or dots > 1:
        return None
    return float(value)


def _leap(y):
    return y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)


def _month_days(y, m):
    if m == 2:
        return 29 if _leap(y) else 28
    if m == 4 or m == 6 or m == 9 or m == 11:
        return 30
    return 31


def _epoch(y, m, d, h, minute):
    y = y - (1 if m <= 2 else 0)
    era = y // 400
    yoe = y - era * 400
    mp = m + (9 if m <= 2 else -3)
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    days = era * 146097 + doe - 719468
    return days * 86400 + h * 3600 + minute * 60

def _year_month(now):
    days = now // 86400
    for y in range(1970, 2200):
        size = 366 if _leap(y) else 365
        if days < size:
            for m in range(1, 13):
                size = _month_days(y, m)
                if days < size:
                    return y, m
                days -= size
            return y, 12
        days -= size
    return 2199, 12


def _age(cols, start, now):
    if len(cols) < start + 5:
        return None
    for i in range(start, start + 5):
        if not _digits(cols[i]):
            return None
    y = int(cols[start])
    m = int(cols[start + 1])
    d = int(cols[start + 2])
    h = int(cols[start + 3])
    minute = int(cols[start + 4])
    if y < 2020 or m < 1 or m > 12:
        return None
    if d < 1 or d > _month_days(y, m) or h > 23 or minute > 59:
        return None
    age = now - _epoch(y, m, d, h, minute)
    return age if age >= -120 else None


def _product_age(body, now):
    # WMO header e.g. FZUS53 KLOT 301548 (UTC day/hour/minute).
    # Require an actual WMO header. Do not label missing or future dates STALE.
    stamp = ""
    for line in body.split("\n")[:20]:
        parts = line.split()
        if len(parts) >= 3 and len(parts[2]) == 6 and _digits(parts[2]):
            if len(parts[0]) == 6 and parts[0][:2] == "FZ":
                stamp = parts[2]
                break
    if stamp == "":
        return None
    day = int(stamp[:2])
    hour = int(stamp[2:4])
    minute = int(stamp[4:6])
    y, m = _year_month(now)
    months = [(y, m)]
    if m == 1:
        months.append((y - 1, 12))
    else:
        months.append((y, m - 1))
    if m == 12:
        months.append((y + 1, 1))
    else:
        months.append((y, m + 1))
    nearest = None
    for year, month in months:
        if day < 1 or day > _month_days(year, month):
            continue
        if hour > 23 or minute > 59:
            continue
        age = now - _epoch(year, month, day, hour, minute)
        # Ignore dates in the future; some GDS time-travel settings predate the feed.
        if age >= -600 and (nearest == None or age < nearest):
            nearest = age
    return nearest


def _kts(mps):
    return str(int(mps * 1.943844 + 0.5))


def _ft(meters):
    tenth = int(meters * 32.8084 + 0.5)
    return str(tenth // 10) + "." + str(tenth % 10)


def _fahr(celsius):
    return str(int(celsius * 1.8 + 32.5))


def _cardinal(deg):
    names = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
    return names[((deg * 2 + 22) // 45) % 16]


def _arrow(c, x, y, deg):
    # Direction points toward the compass bearing wind COMES FROM.
    dirs = [(0, -1), (1, -1), (1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1)]
    ux, uy = dirs[((deg + 22) // 45) % 8]
    cx = x + 6; cy = y + 4
    px = cx + ux * 5; py = cy + uy * 3
    bx = px - ux * 3; by = py - uy * 2
    c.line(cx - ux * 4, cy - uy * 3, px, py, "cyan")
    c.line(px, py, bx - uy * 2, by + ux * 2, "cyan")
    c.line(px, py, bx + uy * 2, by - ux * 2, "cyan")


# Small native-pixel marine symbol; no external PNG asset or HTTP call.
# Shown at the left and right edges of every slide header.
ANCHOR_ICON = [
    [0, 0, 1, 1, 1, 0, 0],
    [0, 0, 1, 0, 1, 0, 0],
    [0, 0, 0, 1, 0, 0, 0],
    [0, 0, 0, 1, 0, 0, 0],
    [1, 0, 0, 1, 0, 0, 1],
    [1, 0, 0, 1, 0, 0, 1],
    [0, 1, 1, 1, 1, 1, 0],
]


def _anchors(c):
    # Seven-pixel icons with one-pixel margins.
    # Reserve x=12..115 for the title between icons.
    c.bitmap(ANCHOR_ICON, 1, 0, color="cyan")
    c.bitmap(ANCHOR_ICON, 120, 0, color="cyan")


def _header(c, title, color, font):
    # Keep long area names from crossing either anchor.
    c.text(
        _fit(c, title, font, 104), 12, 0,
        font=font, color=color
    )


# NOAA OBSERVATIONS: one consolidated request.
def _ndbc(now):
    # Parse by names; NDBC sometimes adds or moves optional columns.
    result = {"status": 0, "stations": {}}
    r = http.get(NDBC_URL, headers=NOAA_HEADERS, ttl_seconds=300)
    result["status"] = r["status_code"]
    if result["status"] != 200:
        return result
    header = []
    targets = WIND_ALL + ["45214"]
    for line in r["body"].split("\n"):
        cols = line.strip().split()
        if len(cols) == 0:
            continue
        if cols[0] == "#STN":
            header = cols
            continue
        if cols[0].startswith("#") or len(header) == 0:
            continue
        if cols[0] not in targets:
            continue
        # The first seven identifiers represent STN, LAT, LON and UTC time.
        indices = {}
        for key in ["YYYY", "MM", "DD", "hh", "mm", "WDIR", "WSPD", "GST", "WVHT", "WTMP"]:
            pos = -1
            for i in range(len(header)):
                if header[i] == key:
                    pos = i
                    break
            indices[key] = pos
        datecols = []
        valid = True
        for key in ["YYYY", "MM", "DD", "hh", "mm"]:
            pos = indices[key]
            if pos < 0 or pos >= len(cols):
                valid = False
                break
            datecols.append(cols[pos])
        if not valid:
            continue
        age = _age(datecols, 0, now)
        if age == None or age > TEMP_MAX:
            continue
        fields = {}
        for key in ["WDIR", "WSPD", "GST", "WVHT", "WTMP"]:
            pos = indices[key]
            fields[key] = _num(cols[pos]) if pos >= 0 and pos < len(cols) else None
        obs = {"age": age, "dir": None, "wind": None, "gust": None, "wave": None, "water": None}
        if age <= WIND_MAX:
            direction = fields["WDIR"]
            speed = fields["WSPD"]
            gust = fields["GST"]
            wave = fields["WVHT"]
            if direction != None and direction >= 0 and direction <= 360:
                obs["dir"] = int(direction)
            if speed != None and speed >= 0 and speed < 100:
                obs["wind"] = speed
            if gust != None and gust >= 0 and gust < 100:
                obs["gust"] = gust
            if wave != None and wave >= 0 and wave < 50:
                obs["wave"] = wave
        water = fields["WTMP"]
        if water != None and water > -10 and water < 50:
            obs["water"] = water
        old = result["stations"].get(cols[0])
        if old == None or age < old["age"]:
            result["stations"][cols[0]] = obs
    return result

def _freshest(stations, codes, field, limit):
    selected = None; code_out = ""
    for code in codes:
        obs = stations.get(code)
        if obs == None or obs["age"] > limit or obs[field] == None:
            continue
        if selected == None or obs["age"] < selected["age"]:
            code_out = code; selected = obs
    return code_out, selected


def _missing(data, codes, limit):
    if data["status"] != 200:
        return "FEED ERR"
    for code in codes:
        obs = data["stations"].get(code)
        if obs != None and obs["age"] > limit:
            return "STALE"
    return "NO DATA"


def _history_temp(code, now):
    r = http.get(NDBC_HISTORY + code + "_5day.txt", headers=NOAA_HEADERS, ttl_seconds=300)
    if r["status_code"] != 200:
        return None
    best = None
    wtmp = -1
    for line in r["body"].split("\n")[:160]:
        cols = line.strip().split()
        if len(cols) == 0:
            continue
        if cols[0].startswith("#"):
            if "WTMP" in cols:
                for i in range(len(cols)):
                    if cols[i] == "WTMP":
                        wtmp = i
                        break
            continue
        if wtmp < 0 or wtmp >= len(cols) or len(cols) < 5:
            continue
        age = _age(cols, 0, now)
        if age == None or age > TEMP_MAX:
            continue
        water = _num(cols[wtmp])
        if water == None or water <= -10 or water >= 50:
            continue
        if best == None or age < best["age"]:
            best = {"age": age, "water": water}
    return best

def _history_budget(ctx):
    # Reserve NDBC + selected forecast sources + warning feed.
    # No render should exceed eight unique HTTP URLs.
    fixed = 1
    # When enabled, the Lake Level panel needs three CO-OPS URLs.
    if _enabled(ctx, "level"):
        fixed += 3
    if _enabled(ctx, "warn"):
        fixed += 1
    if _enabled(ctx, "fcst"):
        selected = _forecast_zones(ctx)
        for source in [LOT_ZONES, IWX_ZONES, OPEN_ZONES]:
            for code in selected:
                if code in source:
                    fixed += 1
                    break
    budget = 8 - fixed
    if budget < 0:
        return 0
    return budget


def _water(ctx, data):
    codes = _buoys(ctx)
    code, obs = _freshest(data["stations"], codes, "water", TEMP_MAX)
    if obs != None:
        return code, obs
    # Check all permitted station histories without exceeding HTTP cap.
    budget = _history_budget(ctx)
    for buoy in codes[:budget]:
        item = _history_temp(buoy, ctx.now.unix)
        if item != None and (obs == None or item["age"] < obs["age"]):
            code = buoy; obs = item
    return code, obs


# NWS FORECAST: parse BOTH zone ranges and lists of zone codes.
# Examples: LMZ740>742-242230-, LMZ043-046-242115-,
# LMZ080-669-671-777-779-...-242230-
def _zone_codes(line):
    # Parse consecutive LMZ code groups and short numeric ranges.
    # A six-digit group at the end is the NWS issue/expiry token, not a zone.
    text = line.strip()
    if not text.startswith("LMZ"):
        return []
    result = []
    parts = text.split("-")
    for part in parts:
        token = part.strip()
        if token.startswith("LMZ"):
            token = token[3:]
        if ">" in token:
            pair = token.split(">")
            if len(pair) == 2 and len(pair[0]) == 3 and len(pair[1]) == 3 and _digits(pair[0]) and _digits(pair[1]):
                lo = int(pair[0]); hi = int(pair[1])
                if hi >= lo and hi - lo <= 30:
                    for n in range(lo, hi + 1):
                        code = "LMZ" + ("0" if n < 100 else "") + str(n)
                        if code in ALL_ZONES and code not in result:
                            result.append(code)
        elif len(token) == 3 and _digits(token):
            code = "LMZ" + token
            if code in ALL_ZONES and code not in result:
                result.append(code)
    return result



def _parse_product(body, now):
    # NWS NSH headers use LMZ740>742-... and LMZ743>745-...,
    # with named .TONIGHT... / .FRIDAY... periods and wrapped text.
    # Reject stale bulletins but do not reject a valid period for a title mismatch.
    age = _product_age(body, now)
    if age == None:
        return {"status": "TIME N/A", "groups": []}
    if age > 86400:
        return {"status": "STALE", "groups": []}
    groups = []
    current = None
    collecting_zones = False
    for line in body.split("\n"):
        row = line.strip()
        if row.startswith("LMZ"):
            codes = _zone_codes(row)
            # Preserve the UTC issue time with each area so Auto can reject
            # elapsed named periods even if the product itself remains fresh.
            current = {"zones": codes, "periods": [], "issued": now - age} if len(codes) > 0 else None
            if current != None:
                groups.append(current)
            # A zone header ending in '-' can have an additional numeric line.
            collecting_zones = row.endswith("-") and len(row) > 0
            continue
        if collecting_zones and current != None and row != "" and len(current["periods"]) == 0:
            # Only interpret a line as a continuation if it starts with zone codes.
            first = row.split("-")[0]
            if len(first) == 3 and _digits(first):
                extended = _zone_codes("LMZ" + row)
                for code in extended:
                    if code not in current["zones"]:
                        current["zones"].append(code)
                continue
            collecting_zones = False
        if row == "$$":
            current = None
            collecting_zones = False
            continue
        if current == None:
            continue
        if row.startswith(".") and not row.startswith("..."):
            marker = row.find("...", 1)
            if marker > 1 and marker < 55:
                name = row[1:marker].strip()
                if name != "" and name.upper() != "SYNOPSIS":
                    current["periods"].append({"name": name, "text": row[marker + 3:].strip()})
                    continue
        if row != "" and len(current["periods"]) > 0:
            j = len(current["periods"]) - 1
            current["periods"][j]["text"] += " " + row
    good = []
    for group in groups:
        if len(group["periods"]) > 0:
            good.append(group)
    return {"status": "OK" if len(good) > 0 else "NO PERIODS", "groups": good}



def _group_title(codes, published):
    if len(codes) == 1:
        return _zone_label(codes[0])
    if "LMZ779" in published or "LMZ777" in published or "LMZ080" in published:
        return "SOUTH OPEN LAKE"
    chicago = False
    indiana = False
    for code in codes:
        if code in ["LMZ740", "LMZ741", "LMZ742"]:
            chicago = True
        if code in ["LMZ743", "LMZ744", "LMZ745"]:
            indiana = True
    if chicago and indiana:
        return "CHICAGO/INDIANA"
    if chicago:
        return "CHICAGO SHORE"
    if indiana:
        return "INDIANA SHORE"
    if "LMZ046" in published or "LMZ043" in published:
        return "MICH CITY-ST JOSEPH"
    return _zone_label(codes[0])


def _lot_forecast_with_fallback(now):
    # Prefer NWS dissemination's raw nearshore product when fresh. A GDN
    # host/cache may occasionally serve yesterday's (or older) raw text.
    # In that case, verify the independent NWS products API's latest issue.
    # Never replace a stale text product with an unverified / undated one.
    primary = http.get(LOT_URL, headers=NOAA_HEADERS, ttl_seconds=300)
    if primary["status_code"] == 200:
        raw = _parse_product(primary["body"], now)
        if raw["status"] == "OK":
            return raw
    else:
        raw = {"status": "FEED ERR", "groups": []}

    secondary = http.get(LOT_API_LATEST, headers=NWS_PRODUCT_HEADERS, ttl_seconds=300)
    if secondary["status_code"] == 200 and secondary["json"] != None:
        text = secondary["json"].get("productText", "")
        if text != None and text != "":
            parsed = _parse_product(text, now)
            if parsed["status"] == "OK":
                return parsed
    # If both feeds fail or are stale, keep the failure visible. Never
    # substitute another zone's forecast or assume the warning is false.
    return raw


def _read_forecasts(ctx):
    selected = _forecast_zones(ctx)
    outputs = []
    sources = [(LOT_URL, LOT_ZONES), (IWX_URL, IWX_ZONES), (OPEN_URL, OPEN_ZONES)]
    for url, coverage in sources:
        wanted = []
        for code in selected:
            if code in coverage:
                wanted.append(code)
        if len(wanted) == 0:
            continue
        if url == LOT_URL:
            parsed = _lot_forecast_with_fallback(ctx.now.unix)
        else:
            r = http.get(url, headers=NOAA_HEADERS, ttl_seconds=600)
            if r["status_code"] != 200:
                parsed = {"status": "FEED ERR", "groups": []}
            else:
                parsed = _parse_product(r["body"], ctx.now.unix)
        covered = []
        for group in parsed["groups"]:
            matches = []
            for code in wanted:
                if code in group["zones"]:
                    matches.append(code)
                    covered.append(code)
            if len(matches) > 0 and len(group["periods"]) > 0:
                outputs.append({
                    "title": _group_title(matches, group["zones"]),
                    "zones": matches, "periods": group["periods"],
                    "issued": group.get("issued", ctx.now.unix), "error": "",
                })
        for code in wanted:
            if code not in covered:
                outputs.append({
                    "title": _zone_label(code), "zones": [code], "periods": [],
                    "error": parsed["status"] if parsed["status"] != "OK" else "NO FORECAST",
                })
    return outputs


def _first_direction(text):
    words = [
        ("northwest", "NW"), ("northeast", "NE"),
        ("southwest", "SW"), ("southeast", "SE"),
        ("north", "N"), ("south", "S"), ("east", "E"), ("west", "W"),
    ]
    lower = text.lower(); first = len(lower) + 1; chosen = ""
    for word, short in words:
        at = lower.find(word)
        if at >= 0 and at < first:
            first = at; chosen = short
    return chosen


def _numbers(text, units, maximum):
    words = []
    for raw in text.lower().replace(",", " ").split():
        words.append(raw.strip(".,;:()"))
    found = []
    for i in range(1, len(words)):
        if words[i] in units and _num(words[i - 1]) != None:
            found.append(words[i - 1])
            if len(found) >= maximum:
                break
    return found

def _high(values):
    best = None
    for value in values:
        number = _num(value)
        if number != None and (best == None or number > best):
            best = number
    return (int(best) if best == int(best) else best) if best != None else None

def _wind_info(text):
    # Use wind portion before waves; do not confuse gusts with sustained wind.
    lower = text.lower(); end = lower.find("waves")
    wind = text if end < 0 else text[:end]
    glower = wind.lower(); gust_at = glower.find("gust")
    main = wind if gust_at < 0 else wind[:gust_at]
    gust_text = "" if gust_at < 0 else wind[gust_at:]
    speeds = _numbers(main, ["kt", "kts", "knots", "knot"], 12)
    peak = _high(speeds)
    gust = _high(_numbers(gust_text, ["kt", "kts", "knots", "knot"], 3))
    direction = _first_direction(main)
    at = main.lower().find("becoming")
    if at < 0:
        at = main.lower().find("veering")
    later = _first_direction(main[at + 8:]) if at >= 0 else ""
    if later != "" and later != direction and direction != "":
        direction += "-" + later
    if "variable" in main.lower():
        direction = "VAR"
    if peak == None:
        label = "WIND NOT STATED"
    else:
        label = (direction + " " if direction != "" else "") + str(peak) + "KT"
        if "or less" in main.lower():
            label = (direction + " " if direction != "" else "") + "UP TO " + str(peak) + "KT"
    if gust != None:
        label += " G" + str(gust)
    change = ""
    if at >= 0 and later != "" and direction != "":
        change = "WIND TURNS " + later
    elif "increasing" in main.lower():
        change = "WINDS INCREASING"
    elif "diminishing" in main.lower() or "decreasing" in main.lower():
        change = "WINDS DECREASING"
    return label, change


def _wave_pair(text):
    words = []
    for raw in text.lower().replace(",", " ").split():
        words.append(raw.strip(".,;:()"))
    for i in range(1, len(words)):
        if words[i] in ["ft", "feet", "foot"] and _num(words[i - 1]) != None:
            hi = words[i - 1]; lo = hi
            if i >= 3 and words[i - 2] == "to" and _num(words[i - 3]) != None:
                lo = words[i - 3]
            return (lo + "-" + hi) if lo != hi else hi
    return ""

def _wave_info(text):
    lower = text.lower(); at = lower.find("waves")
    if at < 0:
        return "--", ""
    block = lower[at:]
    first = _wave_pair(block)
    if first == "":
        return "--", ""
    if "or less" in block[:45]:
        value = first + "FT OR LESS"
    else:
        value = first + "FT"
    trend = ""
    for token, caption in [
        ("building to", "WAVES BUILD TO "),
        ("increasing to", "WAVES BUILD TO "),
        ("subsiding to", "WAVES EASE TO "),
        ("decreasing to", "WAVES EASE TO "),
    ]:
        pos = block.find(token)
        if pos >= 0:
            next_wave = _wave_pair(block[pos + len(token):])
            if next_wave != "":
                trend = caption + next_wave + "FT"
            break
    occ = block.find("occasion")
    if occ >= 0:
        extra = _wave_pair(block[occ:])
        if extra != "":
            if trend != "":
                trend += " OCC " + extra
            else:
                trend = "OCCASIONAL WAVES " + extra + "FT"
    return value, trend


def _weather(text):
    lower = text.lower()
    chance = "slight chance" in lower or "chance" in lower or "isolated" in lower
    likely = "likely" in lower and "advisory will likely" not in lower
    scattered = "scattered" in lower
    if "thunderstorm" in lower:
        label = "THUNDERSTORMS"
    elif "freezing spray" in lower or "freezing rain" in lower or "ice accumulation" in lower:
        label = "FREEZING CONDITIONS"
    elif "fog" in lower:
        label = "FOG"
    elif "snow" in lower and ("rain" in lower or "shower" in lower):
        label = "RAIN/SNOW"
    elif "snow" in lower:
        label = "SNOW"
    elif "rain" in lower or "shower" in lower or "drizzle" in lower:
        label = "RAIN"
    elif "partly sunny" in lower:
        label = "PARTLY SUNNY"
    elif "partly cloudy" in lower:
        label = "PARTLY CLOUDY"
    elif "mostly cloudy" in lower:
        label = "MOSTLY CLOUDY"
    elif "cloudy" in lower:
        label = "CLOUDY"
    elif "mostly sunny" in lower:
        label = "MOSTLY SUNNY"
    elif "sunny" in lower:
        label = "SUNNY"
    elif "clear" in lower:
        label = "CLEAR"
    else:
        label = "WIND & WAVE FORECAST"
    if chance:
        label += " POSSIBLE"
    elif likely and label not in ["MOSTLY CLOUDY", "CLOUDY"]:
        label += " LIKELY"
    elif scattered and label == "RAIN/SNOW":
        label = "SCATTERED RAIN/SNOW"
    return label


def _period_label(name):
    upper = name.upper().strip()
    if "TODAY" in upper or "THIS AFTERNOON" in upper or "THIS MORNING" in upper:
        return "TODAY"
    if "TONIGHT" in upper or "OVERNIGHT" in upper or "THIS EVENING" in upper:
        return "TONIGHT"
    days = [
        ("MONDAY", "MON"), ("TUESDAY", "TUE"), ("WEDNESDAY", "WED"),
        ("THURSDAY", "THU"), ("FRIDAY", "FRI"),
        ("SATURDAY", "SAT"), ("SUNDAY", "SUN"),
    ]
    for whole, short in days:
        if whole in upper:
            return short + " NIGHT" if "NIGHT" in upper else short
    return "FORECAST"


def _wave_forecast(ctx):
    # Use only a nearshore forecast for the closest-selected shoreline.
    selected = _forecast_zones(ctx)
    url = LOT_URL
    wanted = LOT_ZONES
    for code in selected:
        if code in IWX_ZONES:
            url = IWX_URL; wanted = IWX_ZONES
            break
        if code in LOT_ZONES:
            break
        if code in OPEN_ZONES:
            url = OPEN_URL; wanted = OPEN_ZONES
            break
    if url == LOT_URL:
        data = _lot_forecast_with_fallback(ctx.now.unix)
    else:
        r = http.get(url, headers=NOAA_HEADERS, ttl_seconds=600)
        if r["status_code"] != 200:
            return ""
        data = _parse_product(r["body"], ctx.now.unix)
    if data["status"] != "OK":
        return ""
    for group in data["groups"]:
        good = False
        for code in selected:
            if code in group["zones"] and code in wanted:
                good = True
        if good and len(group["periods"]) > 0:
            for period in group["periods"]:
                if _period_label(period["name"]) == "TODAY":
                    wave, trend = _wave_info(period["text"])
                    if wave != "--":
                        return wave
            wave, trend = _wave_info(group["periods"][0]["text"])
            if wave != "--":
                return wave
    return ""


# PAGE 1 - CURRENT CONDITIONS: unchanged two-column design.
def _orig_conditions(c, ctx):
    if not _enabled(ctx, "cond"):
        _off(c, "CONDITIONS"); return
    c.fill("black")
    _anchors(c)
    data = _ndbc(ctx.now.unix)
    wind_ids = _winds(ctx); buoy_ids = _buoys(ctx)
    wind_id, wind = _freshest(data["stations"], wind_ids, "wind", WIND_MAX)
    wave_id, wave = _freshest(data["stations"], buoy_ids, "wave", WIND_MAX)
    water_id, water = _water(ctx, data)
    if wind != None:
        heading = _station_label(wind_id) + " " + str(wind["age"] // 60) + "M"
    elif wave != None:
        heading = "WIND N/A - WAVE OBS"
    else:
        heading = "NO FRESH WIND OBS"
    _header(c, heading, "green" if wind != None else "amber", "4x7")
    c.line(0, 8, 127, 8, "darkgray")
    c.line(64, 9, 64, 31, "darkgray")
    c.text("WIND", 2, 11, font="4x7", color="white")
    if wind != None:
        speed = _kts(wind["wind"]) + "KT"
        speed_font = "4x7"
        if wind["dir"] != None:
            bearing = _cardinal(wind["dir"])
            arrow_x = 21
            bearing_x = 35
            # A three-letter bearing (e.g. SSW) needs more room.
            # Keep the full bearing and never let it touch the speed.
            if len(bearing) == 3:
                arrow_x = 19
                bearing_x = 31
                speed_font = "3x7"
            # On very strong winds, prioritize an unclipped speed.
            # The arrow remains even if the cardinal text won't fit.
            bearing_end = bearing_x + c.text_width(bearing, font="3x7")
            speed_start = 62 - c.text_width(speed, font=speed_font)
            if speed_start < bearing_end + 2:
                speed_font = "3x7"
                speed_start = 62 - c.text_width(speed, font=speed_font)
            _arrow(c, arrow_x, 10, wind["dir"])
            if speed_start >= bearing_end + 2:
                c.text(bearing, bearing_x, 11, font="3x7", color="cyan")
        c.text(_fit(c, speed, speed_font, 24), 62, 11, font=speed_font, align="right", color="green")
    else:
        c.text(_fit(c, _missing(data, wind_ids, WIND_MAX), "3x7", 35), 62, 11, font="3x7", align="right", color="amber")
    c.text("GUST", 2, 21, font="4x7", color="white")
    gust = _kts(wind["gust"]) + "KT" if wind != None and wind["gust"] != None else "--"
    c.text(_fit(c, gust, "4x7", 34), 62, 21, font="4x7", align="right", color="amber" if gust != "--" else "darkgray")
    label = "WAVE"
    if wave != None:
        value = _ft(wave["wave"]) + "FT"
    else:
        value = ""
        if _enabled(ctx, "fcst"):
            value = _wave_forecast(ctx)
            if value != "":
                label = "WAVE FCST"
        if value == "":
            value = _missing(data, buoy_ids, WIND_MAX)
    # Never replace WAVE FCST with the ambiguous label FCST.
    # On the 128x32 display, reserve room for BOTH label and height.
    # The smaller 3x7 font is only used when necessary.
    if label == "WAVE FCST" and "FT OR LESS" in value:
        value = value.replace("FT OR LESS", "FT MAX")
    label_font = "3x7" if label == "WAVE FCST" else "4x7"
    label_width = c.text_width(label, font=label_font)
    available = 126 - 68 - label_width - 3
    wavefont = "4x7" if c.text_width(value, font="4x7") <= available else "3x7"
    c.text(label, 68, 11, font=label_font, color="amber" if label == "WAVE FCST" else "white")
    c.text(_fit(c, value, wavefont, available), 126, 11, font=wavefont, align="right", color="cyan" if wave != None or label == "WAVE FCST" else "amber")
    c.text("WATER", 68, 21, font="4x7", color="white")
    if water != None:
        temp = _fahr(water["water"]) + "F"
        old = water["age"] > WIND_MAX
        if old:
            temp += " " + str(water["age"] // 3600) + "H"
        color = "amber" if old else "cyan"
    else:
        temp = _missing(data, buoy_ids, TEMP_MAX)
        color = "amber"
    font = "4x7" if c.text_width(temp, font="4x7") <= 29 else "3x7"
    c.text(_fit(c, temp, font, 31), 126, 21, font=font, align="right", color=color)


# WARNING PAGES: retain zone summary, grouped bulletins, and details.
def _rank(event):
    event = event.lower()
    if "special marine warning" in event: return 100
    if "storm warning" in event or "hurricane force wind warning" in event: return 95
    if "gale warning" in event: return 90
    if "hazardous seas warning" in event: return 85
    if "freezing spray warning" in event: return 80
    if "small craft advisory" in event: return 65
    if "storm watch" in event: return 55
    if "gale watch" in event: return 50
    if "hazardous seas watch" in event: return 45
    if "freezing spray advisory" in event: return 40
    if "dense fog advisory" in event: return 35
    if "watch" in event: return 25
    if "advisory" in event: return 20
    return 10

def _alerts(zones):
    data = {"error": False, "by_zone": {}, "bulletins": []}
    for code in zones:
        data["by_zone"][code] = []
    r = http.get(ALERT_URL, headers=NWS_HEADERS, ttl_seconds=300)
    if r["status_code"] != 200 or r["json"] == None:
        data["error"] = True
        return data
    seen = {}
    for feature in r["json"].get("features", []):
        props = feature.get("properties", {})
        event = props.get("event", "") or ""
        if event == "":
            continue
        geo = props.get("geocode", {}) or {}
        affected = geo.get("UGC", []) or []
        if len(affected) == 0:
            for url in props.get("affectedZones", []):
                bits = url.split("/")
                affected.append(bits[len(bits) - 1])
        matches = []
        for code in zones:
            if code in affected:
                matches.append(code)
        if len(matches) == 0:
            continue
        ident = feature.get("id", "") or props.get("id", "") or (event + "|" + (props.get("description", "") or ""))
        item = seen.get(ident)
        if item == None:
            item = {"event": event, "severity": props.get("severity", "") or "", "description": props.get("description", "") or "", "zones": [], "onset": props.get("onset", "") or "", "effective": props.get("effective", "") or "", "ends": props.get("ends", "") or "", "expires": props.get("expires", "") or ""}
            seen[ident] = item
            data["bulletins"].append(item)
        for code in matches:
            if code not in item["zones"]:
                item["zones"].append(code)
                data["by_zone"][code].append(item)
    # Show highest-priority marine hazards first, regardless of API arrival order.
    ordered = []
    for item in data["bulletins"]:
        inserted = False
        for i in range(len(ordered)):
            if _rank(item["event"]) > _rank(ordered[i]["event"]):
                ordered.insert(i, item)
                inserted = True
                break
        if not inserted:
            ordered.append(item)
    data["bulletins"] = ordered
    return data


def _best(items):
    chosen = None; highest = -1
    for item in items:
        level = _rank(item["event"])
        if chosen == None or level > highest:
            chosen = item; highest = level
    return chosen


def _event_code(event):
    event = event.lower()
    if "special marine warning" in event: return "SMW"
    if "gale watch" in event: return "GALE WATCH"
    if "gale warning" in event: return "GALE"
    if "storm watch" in event: return "STORM WATCH"
    if "storm warning" in event: return "STORM"
    if "small craft" in event: return "SCA"
    if "freezing spray" in event: return "FRZ SPRAY"
    if "hazardous seas" in event: return "HAZ SEAS"
    if "dense fog" in event: return "FOG"
    if "watch" in event: return "WATCH"
    if "advisory" in event: return "ADVISORY"
    return "WARN"

def _alert_color(status):
    if status == "NONE": return "green"
    if status == "N/A": return "amber"
    # Active SCAs are a prominent hazard on the LED display. They remain
    # explicitly labeled as advisories (not converted to Gale Warnings).
    if status == "SCA": return "red"
    if status == "FOG" or "WATCH" in status or status == "FRZ SPRAY": return "amber"
    return "red"

def _alert_group(item):
    name = _zone_short(item["zones"][0])
    if len(item["zones"]) > 1:
        name += "+" + str(len(item["zones"]) - 1)
    return name


def _orig_advisories(c, ctx):
    if not _enabled(ctx, "warn"):
        _off(c, "WARNINGS"); return
    c.fill("black")
    _anchors(c)
    zones = _warnings_zones(ctx)
    data = _alerts(zones)
    count = len(zones)
    if count > 6:
        batch = (ctx.now.unix // 300) % ((count + 5) // 6)
        shown = zones[batch * 6:batch * 6 + 6]
        title = "LAKE WARN " + str(batch + 1) + "/" + str((count + 5) // 6)
    else:
        shown = zones; title = "LAKE WARNINGS"
    _header(c, title, "amber", "5x7")
    c.line(0, 8, 127, 8, "darkgray")
    if len(shown) > 2:
        c.line(64, 9, 64, 31, "darkgray")
        for i in range(len(shown)):
            zone = shown[i]; item = _best(data["by_zone"][zone])
            status = "N/A" if data["error"] else "NONE" if item == None else _event_code(item["event"])
            x = 2 if i < 3 else 66
            right = 62 if i < 3 else 126
            y = 10 + (i % 3) * 7
            c.text(_zone_short(zone), x, y, font="4x5", color="white")
            c.text(status, right, y, font="4x5", align="right", color=_alert_color(status))
        return
    for i in range(len(shown)):
        zone = shown[i]; item = _best(data["by_zone"][zone])
        status = "N/A" if data["error"] else "NONE" if item == None else _event_code(item["event"])
        y = 11 + i * 10
        c.text(_fit(c, _zone_label(zone), "4x7", 92), 2, y, font="4x7", color="white")
        c.text(status, 126, y, font="5x7", align="right", color=_alert_color(status))


def _section(description, name):
    marker = "* " + name + "..."
    start = description.find(marker)
    if start < 0:
        marker = name + "..."; start = description.find(marker)
    if start < 0:
        return ""
    value = description[start + len(marker):]
    end = value.find("\n\n")
    if end >= 0:
        value = value[:end]
    end = value.find("* ")
    if end >= 0:
        value = value[:end]
    return " ".join(value.split()).strip(" .")


def _alert_wave_parts(what):
    at = what.lower().find("occasion")
    normal = what if at < 0 else what[:at]
    extra = "" if at < 0 else what[at:]
    return _wave_pair(normal), _wave_pair(extra)

def _when(value):
    value = value.upper(); at = value.find("UNTIL ")
    if at < 0:
        at = value.find("THROUGH ")
    if at >= 0:
        value = value[at:]
    changes = [
        ("UNTIL ", "TIL "), ("THROUGH ", "THRU "),
        (" MONDAY", " MON"), (" TUESDAY", " TUE"),
        (" WEDNESDAY", " WED"), (" THURSDAY", " THU"),
        (" FRIDAY", " FRI"), (" SATURDAY", " SAT"),
        (" SUNDAY", " SUN"), (" AM", "AM"), (" PM", "PM"),
    ]
    for old, new in changes:
        value = value.replace(old, new)
    return value if value != "" else "CHECK NWS END TIME"


def _iso_short(value):
    # Convert NWS ISO timestamps to America/Chicago, with US DST rules.
    # CT is used instead of raw numeric offsets; never silently show ET as CT.
    epoch = _iso_epoch(value)
    if epoch == None:
        return "TIME N/A"
    local = epoch + _central_offset(epoch) * 3600
    year, month, day, hour, minute = _epoch_parts(local)
    clock = str(hour % 12 if hour % 12 != 0 else 12)
    if minute != 0:
        clock += ":" + _two(minute)
    clock += "AM" if hour < 12 else "PM"
    return str(month) + "/" + str(day) + " " + clock + " CT"


def _epoch_parts(seconds):
    z = seconds // 86400 + 719468
    rem = seconds % 86400
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + (3 if mp < 10 else -9)
    y += 1 if m <= 2 else 0
    return y, m, d, rem // 3600, (rem % 3600) // 60

def _iso_epoch(value):
    value = str(value)
    if len(value) < 19:
        return None
    pieces = [value[0:4], value[5:7], value[8:10], value[11:13], value[14:16]]
    for part in pieces:
        if not _digits(part):
            return None
    y, m, d, hour, minute = [int(piece) for piece in pieces]
    if y < 1970 or m < 1 or m > 12 or d < 1 or d > _month_days(y, m) or hour > 23 or minute > 59:
        return None
    offset = 0
    if not value.endswith("Z"):
        at = value.find("+", 19)
        sign = 1
        if at < 0:
            at = value.find("-", 19)
            sign = -1
        if at < 0 or len(value) < at + 6:
            return None
        hh = value[at + 1:at + 3]
        mm = value[at + 4:at + 6]
        if not _digits(hh) or not _digits(mm):
            return None
        offset = sign * (int(hh) * 3600 + int(mm) * 60)
    return _epoch(y, m, d, hour, minute) - offset


def _central_offset(epoch):
    year, month, day, hour, minute = _epoch_parts(epoch)
    if month < 3 or month > 11:
        return -6
    if month > 3 and month < 11:
        return -5
    if month == 3:
        # US DST starts second Sunday of March at 08:00 UTC.
        first_weekday = (_epoch(year, 3, 1, 0, 0) // 86400 + 4) % 7
        second_sunday = 8 + (7 - first_weekday) % 7
        return -5 if epoch >= _epoch(year, 3, second_sunday, 8, 0) else -6
    # US DST ends first Sunday of November at 07:00 UTC.
    first_weekday = (_epoch(year, 11, 1, 0, 0) // 86400 + 4) % 7
    first_sunday = 1 + (7 - first_weekday) % 7
    return -6 if epoch >= _epoch(year, 11, first_sunday, 7, 0) else -5



def _alert_times(item):
    start = item.get("onset", "") or item.get("effective", "")
    end = item.get("ends", "") or item.get("expires", "")
    return _iso_short(start), _iso_short(end)


def _alert_lines(item):
    what = _section(item["description"], "WHAT")
    when = _section(item["description"], "WHEN")
    winds = _numbers(what, ["kt", "kts", "knot", "knots"], 2)
    wave, high = _alert_wave_parts(what)
    if len(winds) > 0:
        wind = "WIND " + _first_direction(what) + " " + winds[0] + "KT"
        if len(winds) > 1 and "gust" in what.lower():
            wind += " G" + winds[1]
    else:
        wind = "WAVES-ONLY WARNING" if wave != "" else "WIND NOT GIVEN"
    waves = "WAVES " + wave + "FT" if wave != "" else "SEE NWS DETAILS"
    if high != "":
        waves += " OCC" + high + "FT"
    return wind, waves, _when(when)


def _alert_brief(item):
    what = _section(item["description"], "WHAT")
    winds = _numbers(what, ["kt", "kts", "knot", "knots"], 1)
    wave, high = _alert_wave_parts(what)
    result = _first_direction(what) + winds[0] + "KT" if len(winds) > 0 else ""
    if wave != "":
        result += "/" if result != "" else "WAV"
        result += wave
        if high != "":
            result += "/" + high
        result += "FT"
    return result if result != "" else "SEE NWS"


def _orig_alert_list(c, ctx):
    if not _enabled(ctx, "warn"):
        _off(c, "WARNINGS"); return
    c.fill("black")
    _anchors(c)
    data = _alerts(_warnings_zones(ctx)); items = data["bulletins"]
    if len(items) == 0:
        _header(c, "MARINE WARNINGS", "amber", "5x7")
        msg = "NWS DATA UNAVAILABLE" if data["error"] else "NO ACTIVE WARNINGS"
        c.text(msg, 2, 14, font="5x7", color="amber" if data["error"] else "green")
        return
    _header(c, "ACTIVE WARNINGS " + str(len(items)), "amber", "5x7")
    visible = 4 if len(items) <= 4 else 3
    shown = items[:visible]
    if len(items) > 4:
        # Pin highest alert on row 1 and rotate the lower-ranked alerts
        # through rows 2-3. Clearly report their total count as well.
        pool = len(items) - 1
        offset = ((ctx.now.unix // 300) * 2) % pool
        shown = [items[0], items[1 + offset], items[1 + (offset + 1) % pool]]
    for i in range(len(shown)):
        item = shown[i]
        label = _alert_group(item) + " " + _event_code(item["event"]) + " " + _alert_brief(item)
        c.text(_fit(c, label, "4x5", 124), 2, 9 + i * 6, font="4x5", color=_alert_color(_event_code(item["event"])))
    if len(items) > 4:
        c.text(str(len(items)) + " TOTAL - OTHER ALERTS ROTATE", 2, 27, font="4x5", color="amber")


def _orig_details(c, ctx):
    if not _enabled(ctx, "warn"):
        _off(c, "WARNINGS"); return
    c.fill("black")
    _anchors(c)
    data = _alerts(_warnings_zones(ctx)); chosen = _best(data["bulletins"])
    if chosen == None:
        _header(c, "WARNING DETAILS", "amber", "5x7")
        msg = "NWS DATA UNAVAILABLE" if data["error"] else "NO ACTIVE WARNINGS"
        c.text(msg, 2, 14, font="5x7", color="amber" if data["error"] else "green")
        return
    title = _alert_group(chosen) + " " + _event_code(chosen["event"])
    wind, waves, when = _alert_lines(chosen)
    begin, end = _alert_times(chosen)
    _header(c, title, _alert_color(_event_code(chosen["event"])), "4x7")
    lines = [wind + " " + waves, "START " + begin, "END " + end]
    for i in range(3):
        c.text(_fit(c, lines[i], "4x7", 124), 2, 8 + i * 8,
               font="4x7", color="cyan" if i == 0 else "white")


# ADAPTIVE CHRONOLOGICAL OUTLOOKS
# Interleave selected forecast groups by period; keep alerts visible.
# Users can also focus on Today, Tonight, Tomorrow, Tomorrow Night,
# or rotate the displayed forecast period at the 5-minute refresh.
# When >4 distinct NWS groups are selected, rotate those groups.

def _period_focus(ctx):
    value = _long(str(ctx.inputs.get("period", "Auto")))
    if value in ["Auto (adaptive)", "Today", "Tonight", "Tomorrow", "Tomorrow Night", "Rotate periods"]:
        return value
    return "Auto (adaptive)"


def _is_night(name):
    upper = name.upper()
    return "NIGHT" in upper or "OVERNIGHT" in upper or "EVENING" in upper


def _is_today(name):
    upper = name.upper()
    return ("TODAY" in upper or "AFTERNOON" in upper or "THIS MORNING" in upper or "REST OF THE DAY" in upper) and not _is_night(name)


# NWS nearshore products name forecast periods instead of supplying an
# individual timestamp for each one. Anchor TODAY / TONIGHT and weekday
# names to the product's LOCAL issue date, not the time a page happens to
# render. Keep normal time selection unchanged for manual choices.
_FORECAST_WEEKDAYS = ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY"]


def _forecast_period_end(name, issued):
    # Return approximate END of the named period in local civil seconds.
    # This only picks the current/upcoming NWS text paragraph; it never
    # invents meteorological data or changes an NWS forecast's validity.
    name = str(name).strip().upper()
    issued_local = issued + _central_offset(issued) * 3600
    issued_day = issued_local // 86400
    issue_hour = (issued_local % 86400) // 3600
    issue_weekday = (issued_day + 3) % 7  # 1970-01-01 was Thursday.
    day = issued_day
    weekday_found = False
    for index in range(len(_FORECAST_WEEKDAYS)):
        weekday = _FORECAST_WEEKDAYS[index]
        if name == weekday or name.startswith(weekday + " "):
            day += (index - issue_weekday) % 7
            weekday_found = True
            break
    if not weekday_found:
        if "TOMORROW" in name:
            day += 1
        elif ("REST OF TONIGHT" in name or "OVERNIGHT" in name) and issue_hour < 6:
            # A product issued after midnight may describe the night that
            # began on the PREVIOUS calendar day.
            day -= 1
        elif "TONIGHT" not in name and "TODAY" not in name and "MORNING" not in name and "AFTERNOON" not in name and "EVENING" not in name and "OVERNIGHT" not in name:
            return None
    if "NIGHT" in name or "OVERNIGHT" in name:
        return (day + 1) * 86400 + 6 * 3600
    if "EARLY" in name and "MORNING" in name:
        return day * 86400 + 9 * 3600
    if "MORNING" in name and "TODAY" not in name:
        return day * 86400 + 12 * 3600
    if "EVENING" in name:
        return (day + 1) * 86400  # Through local midnight.
    return day * 86400 + 18 * 3600  # Daytime / afternoon.


def _start_period(periods, focus, now=None, issued=None):
    if focus == "Auto (adaptive)":
        if now == None or issued == None:
            return 0  # Compatibility with an older caller / test fixture.
        local_now = now + _central_offset(now) * 3600
        for i in range(len(periods)):
            cutoff = _forecast_period_end(periods[i]["name"], issued)
            # Unknown period names are retained rather than falsely
            # declaring an official product expired.
            if cutoff == None or local_now < cutoff:
                return i
        return None  # The last published period has already ended.
    if focus == "Rotate periods":
        return 0
    if focus == "Today":
        for i in range(len(periods)):
            if _is_today(periods[i]["name"]):
                return i
        return None
    if focus == "Tonight":
        for i in range(len(periods)):
            if _is_night(periods[i]["name"]):
                return i
        return None
    first_night = -1
    for i in range(len(periods)):
        if _is_night(periods[i]["name"]):
            first_night = i
            break
    if first_night < 0:
        return None
    tomorrow = -1
    for i in range(first_night + 1, len(periods)):
        if not _is_night(periods[i]["name"]):
            tomorrow = i
            break
    if focus == "Tomorrow":
        return tomorrow if tomorrow >= 0 else None
    if focus == "Tomorrow Night" and tomorrow >= 0:
        for i in range(tomorrow + 1, len(periods)):
            if _is_night(periods[i]["name"]):
                return i
    return None

def _forecast_slots(groups, now, focus):
    # Interleave valid locations by period. A single diagnostic summarizes
    # unavailable zones (including an outdated NWS product): never generate
    # one STALE page for every missing zone in the same product.
    valid = []
    errors = []
    for group in groups:
        if group["error"] == "" and len(group["periods"]) > 0:
            start = _start_period(group["periods"], focus, now,
                                  group.get("issued", now))
            if start == None:
                reason = "FORECAST PERIODS OVER" if focus == "Auto (adaptive)" else focus.upper() + " PERIOD OVER"
                errors.append({"group": group, "reason": reason})
            else:
                if focus == "Rotate periods":
                    start = (now // 900) % len(group["periods"])
                valid.append({"group": group, "start": start})
        elif group["error"] != "":
            errors.append({"group": group, "reason": group["error"]})
    slots = []
    if len(valid) > 0:
        longest = 0
        for entry in valid:
            size = len(entry["group"]["periods"]) - entry["start"]
            if size > longest:
                longest = size
        for depth in range(longest):
            for i in range(len(valid)):
                entry = valid[i]
                pos = entry["start"] + depth
                if pos < len(entry["group"]["periods"]):
                    slots.append({"group": entry["group"], "period": pos,
                                  "group_num": i + 1, "group_total": len(valid)})
    if len(errors) > 0:
        stale = 0
        feed = 0
        past = 0
        zones = []
        for item in errors:
            for code in item["group"]["zones"]:
                if code not in zones:
                    zones.append(code)
            if item["reason"] == "STALE":
                stale += 1
            elif "PERIOD OVER" in item["reason"] or "PERIODS OVER" in item["reason"]:
                past += 1
            else:
                feed += 1
        label = str(len(zones)) + " ZONES "
        if stale == len(errors):
            label += "STALE"
        elif past == len(errors):
            label += "PERIOD OVER"
        elif feed == len(errors):
            label += "FEED ERROR"
        else:
            label += "UNAVAILABLE"
        # One aggregate notice, including when some other areas are healthy.
        notice = {"group": {"title": "NWS COVERAGE", "zones": zones,
                              "periods": [], "error": label},
                  "period": None, "group_num": 1, "group_total": 1}
        # Place coverage notice behind the first period from every working area,
        # not ahead of the actual forecast for boaters.
        slots.insert(min(len(valid), len(slots)), notice)
    return slots

def _outlook(c, ctx, page, slots=None):
    if not _enabled(ctx, "fcst"):
        _off(c, "FORECAST"); return
    c.fill("black")
    _anchors(c)
    if slots == None:
        groups = _read_forecasts(ctx)
        slots = _forecast_slots(groups, ctx.now.unix, _period_focus(ctx))
    if len(slots) == 0:
        c.text("FORECAST UNAVAILABLE", 2, 12, font="5x7", color="amber")
        return
    index = page - 1
    if index >= len(slots):
        # Fixed GLANCE page count; no extra source periods were published.
        c.text("NO ADDITIONAL PERIOD", 2, 12, font="4x7", color="amber")
        return
    slot = slots[index]
    group = slot["group"]
    title = group["title"] if slot["period"] == None else _forecast_scope(group)
    if slot["period"] == None:
        pass
    elif slot["group_total"] > OUTLOOK_PAGES:
        title += " " + str(slot["group_num"]) + "/" + str(slot["group_total"])
    else:
        visible_for_group = 0
        for other in slots:
            if other["group_num"] == slot["group_num"]:
                visible_for_group += 1
        if visible_for_group > 1:
            ordinal = 1
            for other in slots[:index]:
                if other["group_num"] == slot["group_num"]:
                    ordinal += 1
            title += " " + str(ordinal) + "/" + str(visible_for_group)
    _header(c, title, "amber", "4x7")
    c.line(0, 8, 127, 8, "darkgray")
    if group["error"] != "" or len(group["periods"]) == 0:
        msg = group["error"] if group["error"] != "" else "NO FORECAST"
        c.text(_fit(c, msg, "5x7", 124), 2, 14, font="5x7", color="amber")
        return
    if slot["period"] == None:
        c.text("PERIOD NOT AVAILABLE", 2, 14, font="4x7", color="amber")
        return
    period = group["periods"][slot["period"]]
    time = _period_label(period["name"])
    weather = _weather(period["text"])
    sca_possible = "small craft advisory will likely be needed" in period["text"].lower()
    wind, wind_change = _wind_info(period["text"])
    waves, wave_change = _wave_info(period["text"])
    weather_line = time + ": " + weather
    wind_line = wind + "  WAVES " + waves
    detail_line = wave_change if wave_change != "" else wind_change
    # An NWS notice about a possible future advisory takes priority over
    # an ordinary wave-trend detail; never confuse it with an active alert.
    if sca_possible:
        detail_line = "SMALL CRAFT ADVISORY POSSIBLE"
    elif detail_line == "":
        detail_line = "NWS MARINE FORECAST"
    c.text(_fit(c, weather_line, "4x5", 124), 2, 10, font="4x5", color="amber" if "POSSIBLE" in weather or "THUNDER" in weather or "SNOW" in weather or "RAIN" in weather or "FOG" in weather else "white")
    c.text(_fit(c, wind_line, "4x5", 124), 2, 17, font="4x5", color="cyan")
    c.text(_fit(c, detail_line, "4x5", 124), 2, 24, font="4x5", color="green" if "EASE" in detail_line or "DECREAS" in detail_line else "amber" if "BUILD" in detail_line or "INCREAS" in detail_line or "ADVISORY" in detail_line else "white")



# OPTIONAL NOAA LAKE LEVEL PANEL
# Lake level is an optional rotating frame, separate from pinned warnings.
# LWD is Lake Michigan chart datum, not the lake's absolute elevation.


def _two(n):
    return ("0" if n < 10 else "") + str(n)


def _utc_hour_param(when):
    # NOAA accepts end_date=YYYYMMDD HH:MM (encoded in the URL).
    # Generate this from UTC Unix seconds without importing datetime.
    days = when // 86400
    seconds = when % 86400
    year = 1970
    month = 1

    for y in range(1970, 2200):
        span = 366 if _leap(y) else 365
        if days < span:
            year = y
            break
        days -= span

    for m in range(1, 13):
        span = _month_days(year, m)
        if days < span:
            month = m
            break
        days -= span

    day = days + 1
    hour = seconds // 3600
    return str(year) + _two(month) + _two(day) + "%20" + _two(hour) + "%3A00"


def _level_age(timestamp, now):
    # NOAA CO-OPS example: "2026-11-24 18:06" (GMT).
    if len(timestamp) < 16:
        return None
    cols = [
        timestamp[0:4], timestamp[5:7], timestamp[8:10],
        timestamp[11:13], timestamp[14:16],
    ]
    age = _age(cols, 0, now)
    if age == None or age < 0:
        return None
    return age


def _level_points(r, now):
    if r["status_code"] != 200 or r["json"] == None:
        return []
    rows = r["json"].get("data", [])
    if rows == None:
        return []
    points = []
    for item in rows:
        timestamp = str(item.get("t", ""))
        value = _num(str(item.get("v", "")))
        age = _level_age(timestamp, now)
        if age != None and value != None and value > -50 and value < 50:
            points.append({"age": age, "value": value})
    return points


def _nearest_level(points, target, max_distance):
    result = None
    distance = None
    for point in points:
        offset = point["age"] - target
        if offset < 0:
            offset = -offset
        if offset <= max_distance and (distance == None or offset < distance):
            distance = offset
            result = point
    return result


def _level_signed(value):
    negative = value < 0
    if negative:
        value = -value
    hundredths = int(value * 100 + 0.5)
    return ("-" if negative else "+") + str(hundredths // 100) + "." + _two(hundredths % 100)


def _feet_one(value):
    tenths = int(value * 10 + 0.5)
    return str(tenths // 10) + "." + str(tenths % 10)


def _inches_one(value):
    # Report year-over-year and seven-day movement in tenths of an inch.
    # Magnitude uses absolute value; direction is in _change_label.
    if value < 0:
        value = -value
    tenths = int(value * 120 + 0.5)
    return str(tenths // 10) + "." + str(tenths % 10)


def _change_label(period, current, previous):
    if previous == None:
        return period + " N/A"
    delta = current - previous["value"]
    if delta >= 0.005:
        direction = "UP"
    elif delta <= -0.005:
        direction = "DN"
    else:
        return period + " SAME"
    return period + " " + direction + " " + _inches_one(delta) + "IN"


def _level_age_label(seconds):
    if seconds < 3600:
        return str(seconds // 60) + "M"
    return str(seconds // 3600) + "H"


def _historical_level(ctx, latest, seconds_back):
    # Compare observations from roughly the same hour, avoiding tidal/seiche
    # differences caused simply by comparing unrelated times of day.
    target = latest["age"] + seconds_back
    historical_time = (ctx.now.unix // 3600) * 3600 - seconds_back
    url = LEVEL_BASE + "&end_date=" + _utc_hour_param(historical_time) + "&range=4"
    response = http.get(url, headers=NOAA_HEADERS, ttl_seconds=3600)
    return _nearest_level(_level_points(response, ctx.now.unix), target, 3 * 3600)


def _lake_level(c, ctx):
    c.fill("black")
    _anchors(c)
    _header(c, "CALUMET LAKE LEVEL", "amber", "4x7")
    c.line(0, 8, 127, 8, "darkgray")
    latest = _level_latest(ctx)
    if latest == None:
        c.text("NO FRESH LEVEL DATA", 2, 11, font="4x7", color="amber")
        c.text("CHECK NOAA 9087044", 2, 22, font="4x5", color="white")
        return
    week = _historical_level(ctx, latest, LEVEL_WEEK)
    year = _historical_level(ctx, latest, LEVEL_YEAR)
    elevation = _feet_one(LAKE_CHART_DATUM_FT + latest["value"])
    c.text(_fit(c, "ELEV " + elevation + "FT IGLD85", "4x5", 124),
           2, 10, font="4x5", color="cyan")
    trends = _change_label("7D", latest["value"], week) + "  " + _change_label("12M", latest["value"], year)
    c.text(_fit(c, trends, "4x5", 124), 2, 17, font="4x5",
           color="cyan" if week != None and year != None else "amber")
    c.text(_fit(c, "LWD " + _level_signed(latest["value"]) + "FT  " + _level_age_label(latest["age"]) + " AGO", "4x5", 124),
           2, 24, font="4x5", color="white")


def _level_latest(ctx):
    # A 24-hour fetch is more tolerant of reporting gaps than the 4-hour query.
    r = http.get(LEVEL_BASE + "&range=24", headers=NOAA_HEADERS, ttl_seconds=600)
    latest = _nearest_level(_level_points(r, ctx.now.unix), 0, LEVEL_MAX)
    return latest






def _orig_outlook4(c, ctx):
    if _enabled(ctx, "level"):
        _lake_level(c, ctx)
    else:
        _outlook(c, ctx, 4)


# --------------------------------------------------------------
# V2 COMPACT PRESENTATION AND FEATURE-AWARE PAGE DISPATCHER
# --------------------------------------------------------------

def _small(c, topic, a, b, color, location="", title_color="amber"):
    # V2 64x32: one compact page, not a separate title-only page.
    # Row 1: cyan anchor and amber topic; row 2: green station/zone.
    # Rows 3-4: priority value and supporting marine information.
    # Active marine hazards can override the normal amber heading color.
    c.fill("black")
    c.bitmap(ANCHOR_ICON, 1, 0, color="cyan")
    title_font = "4x5"
    if c.text_width(str(topic), font=title_font) > 52:
        title_font = "3x7"
    title = _fit(c, str(topic), title_font, 52)
    c.text(title, 11, 0 if title_font == "3x7" else 1,
           font=title_font, color=title_color)
    c.line(0, 8, 63, 8, "darkgray")

    place = str(location)
    if place != "":
        place_font = "4x5"
        if c.text_width(place, font=place_font) > 60:
            place_font = "3x7"
        c.text(_fit(c, place, place_font, 60), 2,
               9 if place_font == "3x7" else 10,
               font=place_font, color="green")
        main_y = 17
        detail_y = 26
    else:
        main_y = 13
        detail_y = 24

    # A longer timestamp or lake-level trend can use 3x7 instead of
    # losing the important time/value at the right side of the screen.
    main_font = "4x7"
    if c.text_width(str(a), font=main_font) > 60:
        main_font = "3x7"
    main = _fit(c, str(a), main_font, 60)
    c.text(main, 2, main_y, font=main_font, color=color)
    detail_font = "4x5"
    if c.text_width(str(b), font=detail_font) > 60:
        detail_font = "3x7"
    c.text(_fit(c, str(b), detail_font, 60), 2,
           24 if detail_font == "3x7" else detail_y,
           font=detail_font, color="white")

def _small_conditions(c, ctx, mode):
    data = _ndbc(ctx.now.unix)
    wids = _winds(ctx)
    bids = _buoys(ctx)
    wc, wind = _freshest(data["stations"], wids, "wind", WIND_MAX)
    bc, wave = _freshest(data["stations"], bids, "wave", WIND_MAX)
    tc, water = _water(ctx, data)
    if mode == "wind":
        place = _station_label(wc) if wind != None else _station_label(wids[0]) if len(wids) == 1 else "MULTIPLE STNS"
        if wind == None:
            _small(c, "WIND", _missing(data, wids, WIND_MAX),
                   "CHECK STATION", "amber", place)
        else:
            direction = _cardinal(wind["dir"]) if wind["dir"] != None else ""
            gust = _kts(wind["gust"]) + "KT" if wind["gust"] != None else "N/A"
            _small(c, "WIND", (direction + " " + _kts(wind["wind"]) + "KT").strip(),
                   "GUST " + gust, "cyan", place)
    else:
        wav = _ft(wave["wave"]) + "FT" if wave != None else "N/A"
        temp = _fahr(water["water"]) + "F" if water != None else "N/A"
        if water != None and water["age"] > WIND_MAX:
            temp += " OLD"
        buoy_labels = {
            "45214": "SOUTH SPOTTER", "45198": "CHICAGO BUOY",
            "45174": "WILMETTE BUOY", "45170": "MICH CITY BUOY",
        }
        place = buoy_labels.get(bc, bc) if wave != None else buoy_labels.get(bids[0], bids[0]) if len(bids) == 1 else "MULTIPLE BUOYS"
        _small(c, "WAVE", wav, "WATER " + temp,
               "cyan" if wave != None else "amber", place)


def _small_alert(c, ctx, mode):
    zones = _warnings_zones(ctx)
    data = _alerts(zones)
    items = data["bulletins"]  # Already ranked, strongest hazard first.
    best = _best(items)
    if data["error"]:
        _small(c, "MARINE ALERTS", "FEED ERROR", "CHECK NWS",
               "amber", "SELECTED WATERS")
        return
    if best == None:
        _small(c, "MARINE ALERTS", "NO ALERTS", "SELECTED ZONES",
               "green", str(len(zones)) + " NWS AREAS")
        return
    code = _event_code(best["event"])
    area = _alert_group(best)
    severity_color = _alert_color(code)
    if mode == "warnings":
        # A single V2 alert page now provides the hazard AND its conditions.
        # The former separate DETAILS page duplicated the wind/wave data
        # and crowded the upcoming forecasts out of the seven-page layout.
        wind, waves, when = _alert_lines(best)
        main = wind.replace("WIND ", "", 1)
        if " G" in main and c.text_width(main, font="3x7") > 60:
            main = main.split(" G")[0]
        title = "ACTIVE " + code
        # Do not truncate a WATCH so that it looks like a WARNING.
        if c.text_width(title, font="3x7") > 52:
            title = code
        # Keep the number of additional distinct active bulletins visible.
        # A different hazard never silently disappears behind the top one.
        context = area if len(items) == 1 else "A" + str(len(items)) + " " + area
        _small(c, title, main, waves, severity_color, context,
               title_color=severity_color)
    elif mode == "bulletins":
        # Legacy mode, still available but not scheduled on V2.
        wind, waves, when = _alert_lines(best)
        _small(c, "ALERT DETAILS", wind, waves, severity_color, area,
               title_color=severity_color)
    else:
        begin, end = _alert_times(best)
        # The highest-priority hazard stays on the pinned ACTIVE screen.
        # If several bulletins overlap, retain its end time and use this
        # second pinned page to expose a DIFFERENT event and affected water.
        # That avoids sacrificing either V2 forecast page to another alert.
        if len(items) > 1:
            second = 1 + (ctx.now.unix // 300) % (len(items) - 1)
            other = items[second]
            other_code = _event_code(other["event"])
            more = other_code + " " + _alert_group(other)
            if len(items) > 2:
                more = str(second) + "/" + str(len(items) - 1) + " " + more
            _small(c, "ALERTS " + str(len(items)),
                   "TIL " + end.replace(" CT", ""),
                   more, severity_color, area + " CT", title_color=severity_color)
        else:
            # Single hazard: display both start and expiration in CT.
            _small(c, "SCA TIMES" if code == "SCA" else "ALERT TIMES",
                   "TIL " + end.replace(" CT", ""),
                   "FR " + begin.replace(" CT", ""),
                   severity_color, area + " CT", title_color=severity_color)


def _small_forecast(c, ctx, page, slots=None):
    if slots == None:
        groups = _read_forecasts(ctx)
        slots = _forecast_slots(groups, ctx.now.unix, _period_focus(ctx))
    index = page - 1
    if index >= len(slots):
        _small(c, "FORECAST", "NO NEXT PERIOD", "CHECK NWS", "amber")
        return
    slot = slots[index]
    group = slot["group"]
    place = _forecast_scope(group)
    if slot["period"] == None:
        _small(c, "NWS COVERAGE", group["error"],
               "CHECK NWS FEEDS", "amber", place)
        return
    period = group["periods"][slot["period"]]
    wind, wind_trend = _wind_info(period["text"])
    waves, wave_trend = _wave_info(period["text"])
    title = _period_label(period["name"])
    main = wind.split(" G")[0]
    if main == "WIND NOT STATED":
        main = "WIND N/A"
    elif c.text_width(main, font="3x7") > 60:
        words = main.split()
        main = words[len(words) - 1] if len(words) > 0 else "WIND N/A"
    wave_text = waves.replace("FT OR LESS", "FT MAX")
    _small(c, title, main, "WAVE " + wave_text, "cyan", place)


def _small_level(c, ctx, trend=False):
    latest = _level_latest(ctx)
    if latest == None:
        _small(c, "LAKE LEVEL", "NO FRESH DATA", "NOAA 9087044",
               "amber", "CALUMET HARBOR")
        return
    week = _historical_level(ctx, latest, LEVEL_WEEK)
    if trend:
        year = _historical_level(ctx, latest, LEVEL_YEAR)
        _small(c, "LEVEL TREND", _change_label("7D", latest["value"], week),
               _change_label("12M", latest["value"], year),
               "cyan", "CALUMET HARBOR")
    else:
        elev = _feet_one(LAKE_CHART_DATUM_FT + latest["value"])
        _small(c, "LAKE LEVEL", elev + "FT",
               _change_label("7D", latest["value"], week),
               "cyan", "CALUMET HARBOR")


def _frames(ctx, small):
    frames = []
    forecast_slots = []
    if _enabled(ctx, "cond"):
        if small:
            frames.append("wind")
            frames.append("wave")
        else:
            frames.append("conditions")
    if _enabled(ctx, "warn"):
        data = _alerts(_warnings_zones(ctx))
        frames.append("warnings")
        if len(data["bulletins"]) > 0:
            # Two alert pages on V2 (conditions + times), three on SCROLL.
            # This frees a second V2 slot for marine forecasts.
            if not small:
                frames.append("bulletins")
            frames.append("details")
    if _enabled(ctx, "level"):
        frames.append("level")
        if small:
            frames.append("leveltrend")
    return {"frames": frames, "forecast_slots": []}



def _render_chosen(c, ctx, chosen, small, slots=None):
    # One dispatcher for both devices. Rendering choices never invent
    # missing observations and keep NOAA/NWS provenance in the labels.
    if chosen == "forecast_unavailable":
        if small:
            _small(c, "MARINE FORECAST", "UNAVAILABLE", "CHECK NWS", "amber")
        else:
            c.fill("black")
            _anchors(c)
            _header(c, "MARINE FORECAST", "amber", "4x7")
            c.text("NO CURRENT NWS FORECAST", 2, 15, font="4x7", color="amber")
        return
    if small:
        if chosen == "wind" or chosen == "wave":
            _small_conditions(c, ctx, chosen)
        elif chosen == "warnings" or chosen == "bulletins" or chosen == "details":
            _small_alert(c, ctx, chosen)
        elif chosen == "level" or chosen == "leveltrend":
            _small_level(c, ctx, chosen == "leveltrend")
        else:
            _small_forecast(c, ctx, int(chosen[8:]), slots)
    else:
        if chosen == "conditions":
            _orig_conditions(c, ctx)
        elif chosen == "warnings":
            _orig_advisories(c, ctx)
        elif chosen == "bulletins":
            _orig_alert_list(c, ctx)
        elif chosen == "details":
            _orig_details(c, ctx)
        elif chosen == "level":
            _lake_level(c, ctx)
        else:
            _outlook(c, ctx, int(chosen[8:]), slots)


def _available_conditions(ctx):
    # Evaluate observation freshness rather than guessing from an "All"
    # selector. Never re-use an empty WIND page as a spare V2/SCROLL page.
    data = _ndbc(ctx.now.unix)
    wc, wind = _freshest(data["stations"], _winds(ctx), "wind", WIND_MAX)
    bc, wave = _freshest(data["stations"], _buoys(ctx), "wave", WIND_MAX)
    return wind != None, wave != None


def _spare_page(c, ctx, number, small, forecasts, slots):
    # Never reuse a coverage/staleness diagnostic as filler. Actual NWS
    # forecast periods can repeat only when the manifest has spare pages.
    usable = []
    for item in forecasts:
        if item.startswith("forecast") and item != "forecast_unavailable":
            pos = int(item[8:]) - 1
            if pos < len(slots) and slots[pos]["period"] != None:
                usable.append(item)
    if len(usable) > 0:
        _render_chosen(c, ctx, usable[number % len(usable)], small, slots)
    else:
        # Never spend a spare page on a wind-reading error while another
        # valid observation, alert or forecast can be shown instead.
        if _enabled(ctx, "cond"):
            has_wind, has_wave = _available_conditions(ctx)
            if small and (has_wind or has_wave):
                mode = "wind" if has_wind and (not has_wave or number % 2 == 0) else "wave"
                _render_chosen(c, ctx, mode, small, slots)
                return
            if not small and has_wind:
                _render_chosen(c, ctx, "conditions", small, slots)
                return
        if _enabled(ctx, "warn"):
            _render_chosen(c, ctx, "warnings", small, slots)
        elif _enabled(ctx, "level"):
            _render_chosen(c, ctx, "level", small, slots)
        elif _enabled(ctx, "fcst"):
            _render_chosen(c, ctx, "forecast_unavailable", small)
        elif small:
            _small(c, "MARINE DATA", "NO FRESH DATA", "CHECK NOAA/NWS", "amber")
        else:
            _off(c, "NO FRESH DATA")


def _render_slot(c, ctx, number):
    small = c.width < 128
    page_count = 7 if small else 6
    if number >= page_count:
        return
    # Render the first conditions frame directly, without fetching
    # forecasts or warnings. Seasonal stations never become a pretend
    # live reading: a missing source is labeled on this first page only.
    if _enabled(ctx, "cond"):
        if small and number < 2:
            _small_conditions(c, ctx, "wind" if number == 0 else "wave")
            return
        if not small and number == 0:
            _orig_conditions(c, ctx)
            return

    planned = _frames(ctx, small)
    frames = planned["frames"]
    slots = planned["forecast_slots"]
    if len(frames) == 0 and not _enabled(ctx, "fcst"):
        if small:
            _small(c, "SETTINGS", "ALL OFF", "ENABLE FEEDS", "amber")
        else:
            _off(c, "ALL FEATURES")
        return

    # First: fixed conditions and alert frames. Warnings never scroll
    # out of their assigned position when forecasts rotate.
    leading = []
    for item in frames:
        if item == "wind" or item == "wave" or item == "conditions" or item == "warnings" or item == "bulletins" or item == "details":
            leading.append(item)
    if number < len(leading):
        _render_chosen(c, ctx, leading[number], small, slots)
        return

    # Last: optional lake-level frames are PINNED and displayed once
    # per page cycle. They do not wrap into forecast slots or appear
    # several times in succession when a rotation window wraps.
    trailing = []
    if _enabled(ctx, "level"):
        trailing.append("level")
        if small and "details" not in leading:
            # During active marine hazards the compact screen uses a single
            # lake-level page, reserving two pages for upcoming forecasts.
            trailing.append("leveltrend")
    ending = page_count - len(trailing)
    if number >= ending:
        index = number - ending
        _render_chosen(c, ctx, trailing[index], small, slots)
        return

    # Middle: rotate forecasts in complete windows, showing each valid
    # selected area's next period in the interleaved order. Never place
    # the lake-level panel in this list, and never use absent stations
    # as a fallback filler frame.
    forecasts = []
    if _enabled(ctx, "fcst"):
        # Fetch NWS only when rendering a forecast slot; never on the pinned
        # conditions, warnings, or lake-level pages.
        slots = _forecast_slots(_read_forecasts(ctx), ctx.now.unix, _period_focus(ctx))
        if len(slots) == 0:
            forecasts.append("forecast_unavailable")
        else:
            for i in range(len(slots)):
                forecasts.append("forecast" + str(i + 1))
    width = ending - len(leading)
    if width <= 0:
        _spare_page(c, ctx, number, small, forecasts, slots)
        return
    slot = number - len(leading)
    if len(forecasts) == 0:
        _spare_page(c, ctx, slot, small, forecasts, slots)
        return
    if len(forecasts) <= width:
        if slot < len(forecasts):
            _render_chosen(c, ctx, forecasts[slot], small, slots)
        else:
            _spare_page(c, ctx, slot, small, forecasts, slots)
        return
    # In Auto mode, reserve the first forecast slot for the current or
    # next applicable period, calculated from the official issue time.
    # Other forecast pages rotate additional selected waters and periods.
    # slots rotate other selected areas and later periods every 5 minutes.
    if width > 1 and _period_focus(ctx) == "Auto (adaptive)":
        if slot == 0:
            _render_chosen(c, ctx, forecasts[0], small, slots)
        else:
            remaining = len(forecasts) - 1
            offset = ((ctx.now.unix // 300) * (width - 1) + slot - 1) % remaining
            _render_chosen(c, ctx, forecasts[1 + offset], small, slots)
        return
    # Chunked rotation for manual forecast-timing choices, or when just
    # one forecast slot is available on the screen.
    windows = (len(forecasts) + width - 1) // width
    window = (ctx.now.unix // 300) % windows
    position = window * width + slot
    if position >= len(forecasts):
        position = slot % len(forecasts)
    _render_chosen(c, ctx, forecasts[position], small, slots)


def slide1(c, ctx):
    _render_slot(c, ctx, 0)

def slide2(c, ctx):
    _render_slot(c, ctx, 1)

def slide3(c, ctx):
    _render_slot(c, ctx, 2)

def slide4(c, ctx):
    _render_slot(c, ctx, 3)

def slide5(c, ctx):
    _render_slot(c, ctx, 4)

def slide6(c, ctx):
    _render_slot(c, ctx, 5)

def slide7(c, ctx):
    _render_slot(c, ctx, 6)

def slide8(c, ctx):
    _render_slot(c, ctx, 7)
