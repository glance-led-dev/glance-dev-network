# PWS Dashboard | Skyline • 192 x 32 GLANCE SCROLL
# Shared Weather Underground observation, station trends and local NWS alerts.
# Three horizontal bands: location / sky / time, conditions, then observations.

NAVY = "#081b42"
INK = "#061229"
BLUE = "#114ab0"
SLATE = "#163264"
GOLD = "#ffd43b"
WHITE = "#f5faff"
WINTER_BLUE = "#548eff"
WINTER_LIGHT = "#65d9ff"
FEEL_BANDS = {"CHILL": "WIND CHILL", "HEAT": "HEAT INDEX", "FEEL": "FEELS LIKE"}

# Slim chevron trends — read clearly at 5x5.
UP = [
    [0, 0, 1, 0, 0],
    [0, 1, 1, 1, 0],
    [1, 0, 1, 0, 1],
    [0, 0, 1, 0, 0],
    [0, 0, 1, 0, 0],
]
DOWN = [
    [0, 0, 1, 0, 0],
    [0, 0, 1, 0, 0],
    [1, 0, 1, 0, 1],
    [0, 1, 1, 1, 0],
    [0, 0, 1, 0, 0],
]

def _s(ctx, key, fallback):
    v = ctx.inputs.get(key, fallback)
    if v == None:
        return fallback
    return str(v).strip()

def _f(v):
    if v == None:
        return 0.0
    return float(v)

def _i(v):
    return int(_f(v) + 0.5) if _f(v) >= 0 else int(_f(v) - 0.5)

def abs_f(x):
    return x if x >= 0 else -x

def upper(s):
    return str(s).upper()

def clip(c, text, font, maxw):
    # Longest prefix that actually fits, measured in glyphs rather than
    # counted in characters. Nothing in the draw API clips: a string one
    # pixel too wide loses that column silently and keeps going.
    t = str(text)
    if maxw <= 0:
        return ""
    if c.text_width(t, font) <= maxw:
        return t
    for k in range(len(t), 0, -1):
        if c.text_width(t[:k], font) <= maxw:
            return t[:k]
    return ""

def fit_clip(c, text, fonts, maxw):
    # [font, text] for the largest font that fits, hard-clipped if none do.
    # text_fit shrinks and then draws anyway when even its smallest option
    # overflows, which is how an alert name walks off the right edge.
    pick = fonts[len(fonts) - 1]
    for f in fonts:
        if c.text_width(text, f) <= maxw:
            pick = f
            break
    return [pick, clip(c, text, pick, maxw)]

def unit_block(obs, units):
    # WU nests readings under imperial / metric / uk_hybrid.
    if units == "m":
        block = obs.get("metric", None)
    else:
        block = obs.get("imperial", None)
    if block == None:
        return {}
    return block

def feel_temp(block, temp):
    # [which number it is, the number]. Prefer heat index when hot, wind
    # chill when cold, else the temperature itself.
    #
    hi = _f(block.get("heatIndex", temp))
    wc = _f(block.get("windChill", temp))
    if hi > temp + 0.5:
        return ["HEAT", hi]
    if wc < temp - 0.5:
        return ["CHILL", wc]
    return ["FEEL", temp]

def fmt_pres(pres, metric):
    if metric:
        return str(_i(pres))
    # two decimals for inHg
    cents = int(pres * 100 + 0.5)
    return str(cents // 100) + "." + (str(cents % 100) if cents % 100 >= 10 else "0" + str(cents % 100))

def cardinal(deg):
    # 8-point compass from degrees.
    dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
    d = int(deg) % 360
    if d < 0:
        d = d + 360
    return dirs[int((d + 22.5) / 45.0) % 8]

def observation_time(obs, now):
    # PWS current supplies local observation time as YYYY-MM-DD HH:MM:SS.
    # It keeps this header in the station's timezone without another setting.
    s = str(obs.get("obsTimeLocal", ""))
    if len(s) >= 16:
        hour = int(s[11:13])
        minute = s[14:16]
    else:
        hour = int(now.hour)
        minute = str(now.minute)
        if len(minute) < 2:
            minute = "0" + minute
    suffix = "AM"
    if hour >= 12:
        suffix = "PM"
    hour12 = hour % 12
    if hour12 == 0:
        hour12 = 12
    return str(hour12) + ":" + minute + " " + suffix

def severity_color(sev):
    s = upper(str(sev))
    if s == "EXTREME" or s == "SEVERE":
        return "red"
    if s == "MODERATE":
        return "orange"
    if s == "MINOR":
        return "yellow"
    return "cyan"

def alert_color(event, sev):
    e = upper(str(event))
    winter = (
        "WINTER" in e or
        "SNOW" in e or
        "ICE" in e or
        "FREEZ" in e or
        "BLIZZARD" in e or
        "COLD" in e
    )
    if winter:
        if "WARNING" in e:
            return WINTER_BLUE
        return WINTER_LIGHT
    if "WARNING" in e:
        return "red"
    if "WATCH" in e:
        return "yellow"
    if "ADVISORY" in e:
        return "orange"
    return severity_color(sev)

def short_alert_event(event):
    # Keep WARNING/WATCH/ADVISORY intact; shorten only long hazard names.
    s = upper(str(event))
    s = s.replace("SEVERE THUNDERSTORM", "SVR T-STORM")
    s = s.replace("HEAVY FREEZING SPRAY", "HVY FREEZE SPRAY")
    s = s.replace("HURRICANE FORCE WIND", "HURR FORCE WIND")
    s = s.replace("HAZARDOUS MATERIALS", "HAZMAT")
    s = s.replace("NUCLEAR POWER PLANT", "NUCLEAR PLANT")
    s = s.replace("RADIOLOGICAL HAZARD", "RAD HAZARD")
    s = s.replace("SHELTER IN PLACE", "SHELTER-IN-PLACE")
    s = s.replace("WINTER WEATHER", "WINTER WX")
    return s

def trend_dir(curr, prev, eps):
    # 1 = up, -1 = down, 0 = flat / unknown
    if prev == None:
        return 0
    d = curr - prev
    if d > eps:
        return 1
    if d < -eps:
        return -1
    return 0

def solar_night(daily, current, unix):
    # Compare UTC instants for the station's local day. A stale observation
    # or a panel in another time zone must not shift the sunrise/sunset.
    rises = daily.get("sunrise")
    sets = daily.get("sunset")
    if rises and sets and rises[0] and sets[0] and rises[0] < sets[0]:
        return unix < rises[0] or unix >= sets[0]
    # Some days have no sunrise or sunset at high latitudes.
    daylight = current.get("is_day")
    return daylight == 0 if daylight in [0, 1] else None

def local_night(obs, now, conditions):
    if conditions["night"] != None:
        return conditions["night"]
    # No daylight data from either service. Fall back to the local clock.
    s = str(obs.get("obsTimeLocal", ""))
    if len(s) >= 13:
        hour = int(s[11:13])
    else:
        hour = int(now.hour)
    return hour >= 18 or hour < 6

def hist_vals(obs, units):
    # Rapid-history rows use *Avg fields inside imperial/metric.
    block = unit_block(obs, units)
    temp = block.get("tempAvg", block.get("temp", None))
    pres = block.get("pressureMax", block.get("pressure", None))
    # Prefer explicit trend when WU sends it.
    pt = block.get("pressureTrend", None)
    humid = obs.get("humidityAvg", obs.get("humidity", None))
    return {
        "temp": None if temp == None else _f(temp),
        "pres": None if pres == None else _f(pres),
        "humid": None if humid == None else _f(humid),
        "ptrend": None if pt == None else _f(pt),
        "epoch": _f(obs.get("epoch", 0)),
    }

def fetch_trends(key, station, units, curr_temp, curr_pres, curr_humid):
    # Compare current reading to ~1 hour earlier from rapid history.
    r = http.get(
        "https://api.weather.com/v2/pws/observations/all/1day",
        params = {
            "stationId": station,
            "format": "json",
            "units": units,
            "numericPrecision": "decimal",
            "apiKey": key,
        },
        ttl_seconds = 300,
    )
    if r["status_code"] != 200:
        return {"temp": 0, "pres": 0, "humid": 0}

    j = r["json"]
    if not j:
        return {"temp": 0, "pres": 0, "humid": 0}
    rows = j.get("observations", None)
    if rows == None or len(rows) < 2:
        return {"temp": 0, "pres": 0, "humid": 0}

    # History is usually oldest→newest; pick a row ~45–90 minutes before the latest.
    latest = hist_vals(rows[len(rows) - 1], units)
    target = latest["epoch"] - 3600
    if target < 0:
        target = 0
    prev = hist_vals(rows[0], units)
    best_dist = abs_f(prev["epoch"] - target)
    for i in range(len(rows) - 1):
        h = hist_vals(rows[i], units)
        dist = abs_f(h["epoch"] - target)
        if dist < best_dist:
            best_dist = dist
            prev = h

    # Pressure: WU sometimes sends pressureTrend on the latest row (+/0/-).
    if latest["ptrend"] != None and latest["ptrend"] != 0:
        pdir = 1 if latest["ptrend"] > 0 else -1
    else:
        pdir = trend_dir(curr_pres, prev["pres"], 0.02 if units != "m" else 0.3)

    # Temp eps: 0.3F / 0.2C; humidity eps: 1%
    t_eps = 0.2 if units == "m" else 0.3
    return {
        "temp": trend_dir(curr_temp, prev["temp"], t_eps),
        "pres": pdir,
        "humid": trend_dir(curr_humid, prev["humid"], 1.0),
    }

def fetch_modeled_conditions(lat, lon, unix):
    # PWS hardware does not observe cloud cover. Open-Meteo supplies a current
    # WMO weather code at the station coordinates as a sky-condition cross-check.
    if lat == 0 and lon == 0:
        return {"icon": None, "phrase": "", "night": None}
    r = http.get(
        "https://api.open-meteo.com/v1/forecast",
        params = {
            "latitude": str(lat),
            "longitude": str(lon),
            "current": "weather_code,is_day",
            "daily": "sunrise,sunset",
            "forecast_days": 1,
            "timeformat": "unixtime",
            "timezone": "auto",
        },
        ttl_seconds = 300,
    )
    if r["status_code"] != 200:
        return {"icon": None, "phrase": "", "night": None}
    j = r["json"]
    if not j:
        return {"icon": None, "phrase": "", "night": None}
    current = j.get("current") or {}
    night = solar_night(j.get("daily") or {}, current, unix)
    raw_code = current.get("weather_code", None)
    if raw_code == None:
        return {"icon": None, "phrase": "", "night": night}
    code = int(raw_code)
    if code == 0 or code == 1:
        icon = 31 if night else 32
    elif code == 2:
        icon = 29 if night else 30
    elif code == 3:
        icon = 26
    elif code == 45 or code == 48:
        icon = 20
    elif code in [51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82]:
        icon = 12
    elif code in [71, 73, 75, 77, 85, 86]:
        icon = 16
    elif code in [95, 96, 99]:
        icon = 4
    else:
        icon = None
    return {"icon": icon, "phrase": "", "night": night}

def fetch_conditions(key, lat, lon, units, unix):
    # Cross-check TWC Currents On Demand against modeled sky cover. A modeled
    # cloud/fog/precip icon may replace an incorrect clear result.
    modeled = fetch_modeled_conditions(lat, lon, unix)
    if lat == 0 and lon == 0:
        return modeled
    r = http.get(
        "https://api.weather.com/v3/wx/observations/current",
        params = {
            "geocode": str(lat) + "," + str(lon),
            "units": units,
            "language": "en-US",
            "format": "json",
            "apiKey": key,
        },
        ttl_seconds = 300,
    )
    if r["status_code"] != 200:
        return modeled
    j = r["json"]
    if not j:
        return modeled
    icon = j.get("iconCode", None)
    # Resolve light independently of which service supplies the weather art.
    flag = upper(j.get("dayOrNight", ""))
    if modeled["night"] == None and flag in ["D", "N"]:
        modeled["night"] = flag == "N"
    observed = {
        "icon": None if icon == None else int(icon),
        "phrase": str(j.get("wxPhraseLong", "")),
        "night": modeled["night"],
    }
    if observed["icon"] == None:
        return modeled
    if observed["icon"] in [31, 32, 33, 34] and modeled["icon"] not in [None, 31, 32, 33, 34]:
        return modeled
    return observed

# ---------- fetch ----------

def fetch_pws(ctx):
    key = _s(ctx, "apikey", "")
    station = _s(ctx, "station", "").upper()
    units = _s(ctx, "units", "e").lower()
    label = upper(_s(ctx, "label", "MY STATION"))

    if not key:
        return {"ok": False, "title": "NO DATA", "sub": "ADD WU API KEY"}
    if not station:
        return {"ok": False, "title": "NO STATION", "sub": "SET STATION ID"}

    r = http.get(
        "https://api.weather.com/v2/pws/observations/current",
        params = {
            "stationId": station,
            "format": "json",
            "units": units,
            "numericPrecision": "decimal",
            "apiKey": key,
        },
        ttl_seconds = 300,
    )
    st = r["status_code"]
    if st == 401 or st == 403:
        return {"ok": False, "title": "BAD API KEY", "sub": "CHECK WU KEY"}
    if st == 404:
        return {"ok": False, "title": "BAD STATION", "sub": station + " NOT FOUND"}
    if st == 429:
        return {"ok": False, "title": "RATE LIMITED", "sub": "TRY AGAIN LATER"}
    if st != 200:
        return {"ok": False, "title": "WU ERROR", "sub": "HTTP " + str(st)}

    j = r["json"]
    if not j:
        return {"ok": False, "title": "NO DATA", "sub": "EMPTY RESPONSE"}

    # Expired / missing observations often come back as an errors object.
    if j.get("errors", None) != None:
        return {"ok": False, "title": "DATA EXPIRED", "sub": "STATION OFFLINE"}

    obs_list = j.get("observations", None)
    if obs_list == None or len(obs_list) == 0:
        return {"ok": False, "title": "NO OBS", "sub": "NO RECENT READING"}

    obs = obs_list[0]
    block = unit_block(obs, units)
    temp = _f(block.get("temp", 0))
    feelpair = feel_temp(block, temp)
    dew = _f(block.get("dewpt", 0))
    pres = _f(block.get("pressure", 0))
    precip_rate = _f(block.get("precipRate", 0))
    humid = _f(obs.get("humidity", 0))
    wind = _f(block.get("windSpeed", 0))
    # winddir lives on the observation root in WU current.
    wdir = _f(obs.get("winddir", block.get("winddir", 0)))
    metric = units == "m"
    trends = fetch_trends(key, station, units, temp, pres, humid)
    lat = _f(obs.get("lat", 0))
    lon = _f(obs.get("lon", 0))
    conditions = fetch_conditions(key, lat, lon, units, ctx.now.unix)
    # The station's rain gauge is more local than the gridded condition icon.
    # Any positive precip rate overrides a clear/sun/moon response.
    if precip_rate > 0:
        freezing = temp <= 1 if metric else temp <= 34
        conditions["icon"] = 16 if freezing else 12
    night = local_night(obs, ctx.now, conditions)

    return {
        "ok": True,
        "label": label,
        "temp": temp,
        "feel": feelpair[1],
        "feelkind": feelpair[0],
        "dew": dew,
        "pres": pres,
        "precip_rate": precip_rate,
        "humid": humid,
        "wind": wind,
        "wdir": wdir,
        "icon": conditions["icon"],
        "condition": conditions["phrase"],
        "night": night,
        "datetime": observation_time(obs, ctx.now),
        "metric": metric,
        "lat": lat,
        "lon": lon,
        "station": str(obs.get("stationID", station)),
        "t_temp": trends["temp"],
        "t_pres": trends["pres"],
        "t_humid": trends["humid"],
    }

def fetch_alerts(lat, lon):
    if lat == 0 and lon == 0:
        return {"ok": False, "title": "NO LOCATION", "sub": "STATION HAS NO LAT/LON"}

    # weather.gov requires a descriptive User-Agent.
    point = str(lat) + "," + str(lon)
    r = http.get(
        "https://api.weather.gov/alerts/active",
        headers = {
            "User-Agent": "(glance-pws-station, reyos86@github)",
            "Accept": "application/geo+json",
        },
        params = {"point": point},
        ttl_seconds = 300,
    )
    st = r["status_code"]
    if st != 200:
        return {"ok": False, "title": "NWS ERROR", "sub": "HTTP " + str(st)}

    j = r["json"]
    if not j:
        return {"ok": False, "title": "NWS ERROR", "sub": "EMPTY RESPONSE"}

    feats = j.get("features", [])
    if feats == None:
        feats = []

    # Product priority requested for the board:
    # WARNING first, then ADVISORY, then WATCH, then everything else.
    warnings = []
    advisories = []
    watches = []
    others = []
    for i in range(len(feats)):
        props = feats[i].get("properties", {})
        if props == None:
            props = {}
        event = upper(str(props.get("event", "ALERT")))
        sev = str(props.get("severity", ""))
        headline = upper(str(props.get("headline", "")))
        title = short_alert_event(event)
        item = {
            "event": title,
            "sev": sev,
            "color": alert_color(event, sev),
            "headline": headline,
        }
        if "WARNING" in event:
            warnings.append(item)
        elif "ADVISORY" in event:
            advisories.append(item)
        elif "WATCH" in event:
            watches.append(item)
        else:
            others.append(item)

    ordered = warnings + advisories + watches + others
    return {"ok": True, "items": ordered[0:3], "count": len(feats)}

# Sky names and artwork use the same condition code. An unavailable feed
# must not turn into an explicit claim of sunshine.
def sky_for(code, night):
    if code == None:
        return ["SKY N/A", "unknown"]
    if code in [0, 1, 2, 3, 4, 37, 38, 47]:
        return [{0: "TORNADO", 1: "TROPICAL STORM", 2: "HURRICANE"}.get(code, "THUNDERSTORM"), "storm"]
    if code in [5, 6, 7, 13, 14, 15, 16, 17, 18, 35, 41, 42, 43, 46]:
        return ["SNOW" if code not in [5, 6, 7, 17, 18, 35] else "WINTRY MIX", "snow"]
    if code in [8, 9, 10, 11, 12, 39, 40, 45]:
        return ["RAIN", "rain"]
    if code in [19, 20, 21, 22]:
        return ["FOG" if code == 20 else "HAZE", "fog"]
    if code in [23, 24]:
        return ["WINDY", "cloud"]
    if code in [26, 27, 28, 44]:
        return ["CLOUDY", "cloud"]
    if code in [29, 30]:
        return ["PARTLY CLOUDY", "part"]
    if code in [31, 32, 33, 34, 36]:
        return ["CLEAR NIGHT" if night else "SUNNY", "clear"]
    return ["COLD" if code == 25 else "SKY N/A", "unknown"]

# Palettes run from the top of the sky to the horizon, then the two ridges.
SKIES = {
    "day":   [[20, 114, 219], [171, 229, 255], "#528aa6", "#1b4a64"],
    "night": [[16, 15, 71], [66, 79, 163], "#27276c", "#101439"],
    "storm": [[32, 36, 67], [112, 92, 138], "#483f68", "#1c1c41"],
    "snow":  [[65, 134, 173], [218, 245, 255], "#abc9d9", "#456482"],
    "gray":  [[45, 62, 101], [168, 196, 222], "#526982", "#19354c"],
}

def skyline(c, kind, night):
    theme = "night" if night else "day"
    if kind in ["storm", "snow"] and not night:
        theme = kind
    elif kind in ["rain", "fog", "cloud", "unknown"] and not night:
        theme = "gray"
    top, base, far, near = SKIES[theme]
    for y in range(16):
        rgb = [(top[i] * (15 - y) + base[i] * y) // 15 for i in range(3)]
        c.line(0, 8 + y, 60, 8 + y, rgb)

    if kind in ["clear", "part"]:
        if night:
            c.fill_circle(17, 14, 5, "#ffdf9f")
            c.fill_circle(19, 12, 4, "#282977")
            for i in range(1, 14):
                c.pixel((i * 13) % 57, 9 + (i * i * 7) % 11, WHITE)
        else:
            c.fill_circle(17, 15, 6, "#ffc42c")
            c.fill_circle(17, 15, 4, "#ffe576")
    if kind in ["part", "cloud"]:
        for x, y in [[2, 14], [22, 16], [36, 12]]:
            c.rect(x, y, x + 11, y + 1, fill = "#8499c2" if night else "#dcefff")
            c.rect(x + 3, y - 2, x + 7, y - 1, fill = "#acbfda" if night else WHITE)
        if kind == "cloud":
            c.rect(6, 10, 29, 12, fill = "#6571a1" if night else "#b1c7de")
    elif kind == "storm":
        for x in range(4, 55, 5):
            c.fill_circle(x, 10, 2 + x % 3, "#30304f")
        for i in range(3):
            c.line(22 + i, 10, 16 + i, 16, "#ffed78")
            c.line(16 + i, 16, 21 + i, 16, WHITE)
            c.line(21 + i, 16, 15, 22, "#ffed78")
    elif kind == "snow":
        for i in range(1, 35):
            c.pixel((i * 23) % 59, 9 + (i * i * 7 + i * 3) % 13, WHITE)
    elif kind == "rain":
        for i in range(20):
            x = 2 + (i * 17) % 54
            y = 9 + (i * i + 5 * i) % 11
            c.line(x, y, x - 2, y + 3, "#78d7ff")
    elif kind == "fog":
        for i in range(4):
            c.line(2 + i * 3, 11 + i * 2, 35 + i * 5, 11 + i * 2, "#8194c4" if night else "#c0d5ea")

    # Silhouettes sit in front of the weather. Peaks have a one-pixel snow cap.
    for x in range(60):
        ridge = min(15 + abs_f(x - 6) // 2, 17 + abs_f(x - 28) * 2 // 5,
                    12 + abs_f(x - 44) * 7 // 10, 15 + abs_f(x - 54) * 3 // 5)
        if ridge <= 23:
            c.line(x, ridge, x, 23, far)
            if ridge <= 15:
                c.pixel(x, ridge, WHITE)
        hill = 22 - abs_f(x % 40 - 10) // 5
        c.line(x, hill, x, 23, near)
    for x in [1, 4, 8, 31, 36, 39, 48, 53]:
        h = 4 + (x * 7) % 5
        for j in range(h):
            w = min(x, j // 3)
            c.line(x - w, 24 - h + j, x + w, 24 - h + j, "#092544")

def ribbon(c, x, y, width, height, color, slope = 2):
    for row in range(height):
        left = x + (height - 1 - row) // slope
        c.line(left, y + row, min(191, left + width - 1), y + row, color)

def sky_header(c, label, sky, stamp, blue):
    # Allocate the center headline and time first. Short weather names leave
    # extra room for longer station names.
    right = 183 - c.text_width(stamp, "4x5")
    left = min(right - c.text_width(sky, "4x5") - 8,
               max(46, c.text_width(label, "4x5") + 7))
    c.rect(0, 0, left + 3, 7, fill = GOLD)
    ribbon(c, left, 0, right - left, 8, blue)
    c.text(clip(c, label, "4x5", left - 5), 3, 1, font = "4x5", color = NAVY)
    c.text(sky, (left + right + 3) // 2, 1, font = "4x5", color = WHITE, align = "center")
    c.text(stamp, 189, 1, font = "4x5", color = WHITE, align = "right")

def trend(c, x, y, direction):
    if direction != 0:
        c.bitmap(UP if direction > 0 else DOWN, x, y, WHITE)

def temperature(c, value, direction):
    # Keep the arrow and degree ring in a separate column at all widths.
    font, digits = fit_clip(c, str(_i(value)), ["11x14", "7x14", "7x12", "5x7"], 26)
    c.text(digits, 73, 12 if font == "5x7" else (10 if font == "7x12" else 9),
           font = font, color = WHITE, align = "center")
    c.bitmap([[0,1,1,0],[1,0,0,1],[1,0,0,1],[0,1,1,0]], 87, 9, WHITE)
    trend(c, 87, 17, direction)

def metric_strip(c, d):
    c.rect(0, 24, 191, 31, fill = INK)
    pressure = fmt_pres(d["pres"], d["metric"]) + (" MB" if d["metric"] else " IN")
    for x, label, value, direction in [
        [4, "HUM", str(_i(d["humid"])) + "%", d["t_humid"]],
        [62, "DEW", str(_i(d["dew"])), 0],
        [113, "PRES", pressure, d["t_pres"]],
    ]:
        c.text(label, x, 26, font = "4x5", color = GOLD)
        start = x + c.text_width(label, "4x5") + 5
        c.text(value, start, 26, font = "4x5", color = WHITE)
        end = start + c.text_width(value, "4x5")
        if label == "DEW":
            c.bitmap([[1,1,1],[1,0,1],[1,1,1]], end + 1, 26, WHITE)
        trend(c, end + 3, 26, direction)
    for x in [55, 106]:
        c.line(x, 26, x, 30, "#3b5377")

def station(c, ctx):
    d = fetch_pws(ctx)
    if not d["ok"]:
        error_page(c, d)
        return
    sky, kind = sky_for(d["icon"], d["night"])
    blue = "#65368b" if kind == "storm" else ("#303079" if d["night"] else BLUE)
    c.fill(NAVY)
    skyline(c, kind, d["night"])
    sky_header(c, d["label"] or d["station"], sky, d["datetime"], blue)
    ribbon(c, 51, 8, 43, 16, GOLD)
    ribbon(c, 53, 8, 43, 16, "#06132e")
    ribbon(c, 90, 8, 62, 16, SLATE)
    ribbon(c, 142, 8, 50, 16, blue)
    temperature(c, d["temp"], d["t_temp"])
    c.text(FEEL_BANDS[d["feelkind"]], 122, 9, font = "4x5", color = GOLD, align = "center")
    feel = str(_i(d["feel"]))
    c.text(feel, 120, 16, font = "5x7", color = WHITE, align = "center")
    c.bitmap([[1,1,1],[1,0,1],[1,1,1]], 122 + c.text_width(feel, "5x7") // 2, 16, WHITE)
    wind = cardinal(d["wdir"]) + " " + str(_i(d["wind"]))
    c.text("WIND KM/H" if d["metric"] else "WIND MPH", 170, 9,
           font = "4x5", color = GOLD, align = "center")
    c.text(wind, 169, 16, font = "5x7", color = WHITE, align = "center")
    metric_strip(c, d)

def alert_fit(c, name, width):
    # On a very long NWS title, preserve the hazard class at the end.
    if c.text_width(name, "4x5") <= width:
        return name
    for tail in [" WARNING", " ADVISORY", " WATCH"]:
        if name.endswith(tail):
            prefix = clip(c, name[:-len(tail)], "4x5", width - c.text_width(tail, "4x5") - 1)
            return prefix.strip() + tail
    return clip(c, name, "4x5", width)

def bulletin(c, heading, stamp, headline, detail, banner, symbol, clear = False):
    c.fill("#051532")
    c.rect(0, 0, 57, 31, fill = banner)
    ribbon(c, 47, 0, 83, 32, "#051532", 3)
    if clear:
        c.circle(25, 16, 9, symbol)
        for j in range(2):
            c.line(20, 16 + j, 23, 19 + j, symbol)
            c.line(23, 19 + j, 30, 12 + j, symbol)
    else:
        for j in range(18):
            half = j * 10 // 17
            c.line(25 - half, 7 + j, 25 + half, 7 + j, symbol)
        c.rect(24, 13, 26, 18, fill = INK)
        c.rect(24, 20, 26, 21, fill = INK)
    c.rect(58, 0, 191, 7, fill = banner)
    cap = 124 - c.text_width(stamp, "4x5")
    c.text(clip(c, heading, "4x5", cap), 61, 1, font = "4x5", color = WHITE)
    c.text(stamp, 188, 1, font = "4x5", color = WHITE, align = "right")
    font, title = fit_clip(c, alert_fit(c, headline, 129), ["6x8", "5x7", "4x5"], 129)
    c.text(title, 60, 12, font = font, color = WHITE)
    c.rect(53, 23, 191, 31, fill = GOLD)
    c.text(clip(c, detail, "4x5", 132), 57, 25, font = "4x5", color = INK)

def error_page(c, data):
    bulletin(c, "PWS DASHBOARD", "", data["title"], data["sub"], "#983317", GOLD)

def alerts(c, ctx):
    d = fetch_pws(ctx)
    if not d["ok"]:
        error_page(c, d)
        return
    a = fetch_alerts(d["lat"], d["lon"])
    if not a["ok"]:
        error_page(c, a)
        return
    if a["count"] == 0:
        bulletin(c, d["label"] or d["station"], d["datetime"], "ALL CLEAR", "NWS   NO ACTIVE ALERTS",
                 "#086049", WHITE, True)
        return
    top = a["items"][0]
    banner = {"red": "#b5092d", "orange": "#a5370a", "yellow": "#805600",
              WINTER_BLUE: "#2047ae", WINTER_LIGHT: "#166396"}.get(top["color"], "#135580")
    detail = "NWS   " + str(a["count"]) + " ACTIVE"
    if len(a["items"]) > 1:
        prefix = "NWS " + str(a["count"]) + "  "
        detail = prefix + alert_fit(c, a["items"][1]["event"], 131 - c.text_width(prefix, "4x5"))
    bulletin(c, d["label"] or d["station"], d["datetime"], top["event"], detail, banner, GOLD)
