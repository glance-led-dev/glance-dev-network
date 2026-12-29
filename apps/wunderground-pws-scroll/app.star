# app.star - PWS Weather Underground (v2.0.0)

# =============================================================================
# Shared helpers: credentials, errors, sensor checks
# =============================================================================

def get_creds(ctx):
    station = str(ctx.inputs.get("stationid", "") or "").strip().upper()
    apikey = str(ctx.inputs.get("apikey", "") or "").strip()
    return station, apikey

def status_to_err(code):
    if code in [401, 403]:
        return "BADKEY"
    if code in [204, 404]:
        return "NOSTATION"
    return "DOWN"

def draw_demo(c):
    c.rect(10, 0, 181, 8, fill="amber")
    c.text_center("DEMO - SAMPLE DATA", 1, font="5x7", color="black")
    c.image("clear-day.png", 12, 9, w=21, h=17)
    c.text("72", 36, 10, font="7x12", color="green")
    c.rect(54, 11, 56, 13, fill="green")
    c.text("ADD API KEY AND", 64, 12, font="4x5", color="amber")
    c.text("STATION ID IN APP", 64, 20, font="4x5", color="white")

def draw_problem(c, err, detail="", station=""):
    if err == "NOKEY":
        draw_demo(c)
        return

    header = "PWS ERROR"
    hdr_fill = "red"
    logo = "wunderground.png"
    if err == "BADKEY":
        line1, line2 = "BAD API KEY", "CHECK WU KEYS PAGE"
    elif err == "NOSTATION":
        line1, line2 = "NO DATA FOR STATION", "CHECK STATION ID"
    elif err == "NWS":
        header = "ALERTS ERROR"
        logo = "nws.png"
        line1, line2 = "NWS UNAVAILABLE", "TRY AGAIN LATER"
    elif err == "SENSOR":
        header = "STATION CHECK"
        hdr_fill = "amber"
        line1 = detail + " READING INVALID"
        line2 = "CHECK " + station.upper()[:16] if station else "CHECK STATION"
    else:
        line1, line2 = "WU UNAVAILABLE", "TRY AGAIN LATER"

    c.rect(10, 0, 181, 8, fill=hdr_fill)
    c.text_center(header, 1, font="5x7", color="black")
    c.image(logo, 12, 9, w=25, h=20)
    c.text(line1, 42, 12, font="4x5", color="amber")
    c.text(line2, 42, 22, font="4x5", color="white")

def temp_ok(t, unit_label):
    if t == None:
        return False
    v = float(t)
    if v == -40:
        return False                    # same in F and C: the sensor-fault value
    if unit_label == "C":
        v = v * 9 / 5 + 32
    return v > -60 and v < 140

def sensor_fault(obs, data_key, unit_label, scope):
    """Returns the name of the bad sensor, or "" when the readings look sane."""
    d = obs.get(data_key, {})

    if scope == "wind":
        k = 0.621371 if unit_label == "C" else 1.0
        speed = float(d.get("windSpeed", 0) or 0) * k
        gust = float(d.get("windGust", 0) or 0) * k
        if speed > 200 or gust > 250:
            return "WIND"
        return ""

    t = d.get("temp")
    if not temp_ok(t, unit_label):
        return "TEMP"

    dew = d.get("dewpt")
    if dew != None and float(dew) > float(t) + 3:
        return "DEWPOINT"

    h = obs.get("humidity")
    if h != None and (float(h) < 0 or float(h) > 100):
        return "HUMIDITY"

    p = d.get("pressure")
    if p != None:
        pf = float(p)
        if unit_label == "C":
            if pf < 680 or pf > 1100:
                return "PRESSURE"
        else:
            if pf < 20 or pf > 32.5:
                return "PRESSURE"
    return ""

def centered(c, s, font, x0, x1):
    x = x0 + ((x1 - x0 + 1) - c.text_width(s, font)) // 2
    if x < x0:
        x = x0
    return x

def day_of_week(y, m, d):
    """0 = Sunday ... 4 = Thursday ... 6 = Saturday (Sakamoto's method)."""
    t = [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
    if m < 3:
        y = y - 1
    return (y + y // 4 - y // 100 + y // 400 + t[m - 1] + d) % 7

# =============================================================================
# Weather Underground data
# =============================================================================

def get_obs(ctx, api_units="e"):
    station, apikey = get_creds(ctx)
    if not station or not apikey:
        return None, "NOKEY"

    url = "https://api.weather.com/v2/pws/observations/current"
    params = {
        "stationId": station,
        "format": "json",
        "units": api_units,
        "apiKey": apikey
    }
    resp = http.get(url, params=params, ttl_seconds=600)

    if resp["status_code"] != 200:
        return None, status_to_err(resp["status_code"])

    observations = resp["json"].get("observations", [])
    if not observations:
        return None, "NOSTATION"
    return observations[0], ""

def fetch_day_history(station, apikey):
    # One shared 1-day history response for pressure trend, rain rate and storm events
    return http.get(
        "https://api.weather.com/v2/pws/observations/all/1day",
        params={"stationId": station, "format": "json", "units": "e", "apiKey": apikey,
                "numericPrecision": "decimal"},
        ttl_seconds=600)

def get_history(station, apikey):
    resp = fetch_day_history(station, apikey)
    if resp["status_code"] != 200:
        return []
    return resp["json"].get("observations", [])

def get_pressure_trend(observations):
    """True if pressure swung >= 0.03 inHg in the last ~8 reports."""
    if len(observations) < 2:
        return False
    pressures = []
    for o in observations[-8:]:
        imp = o.get("imperial", {})
        p = imp.get("pressure")
        if p == None:
            p = imp.get("pressureMax") or imp.get("pressureMin")
        if p != None:
            pressures.append(float(p))
    if len(pressures) < 2:
        return False
    return (max(pressures) - min(pressures)) >= 0.03

def rain_in_window(observations, n):
    """True if any precip rate > 0 in the last n reports (8 is about 30 min, 12 is about 60 min)."""
    if len(observations) < 2:
        return False
    for o in observations[-n:]:
        rate = o.get("imperial", {}).get("precipRate") or o.get("metric", {}).get("precipRate") or 0
        if float(rate) > 0:
            return True
    return False

def format_ago(obs, ctx):
    stamp = format_storm_time(obs.get("obsTimeLocal", ""))   # e.g. "2:35 PM"
    epoch = int(obs.get("epoch", 0) or 0)
    if epoch <= 0:
        return stamp, "gray"

    mins = (ctx.now.unix - epoch) // 60
    if mins >= 180:
        return "OFFLINE", "red"
    if mins >= 60:
        return stamp, "red"      # stale reading: keep the time, flag it red
    return stamp, "gray"

# =============================================================================
# Conditions engine
# =============================================================================

def get_conditions(obs, is_day, uv, station, apikey, unit_label,
                   nws_list, falling_pressure, recent_rain, rain_last_hour):
    # ---- Data by unit ----
    if unit_label == "C":
        data_key = "metric"
    else:
        data_key = "imperial"

    obs_data = obs.get(data_key, {})

    # A reading of 0 is real data, so test for None instead of using "or"
    t_raw = obs_data.get("temp")
    temp_val = int(t_raw) if t_raw != None else 70
    d_raw = obs_data.get("dewpt")
    dew_val = int(d_raw) if d_raw != None else temp_val
    h_raw = obs.get("humidity")
    humidity = int(h_raw) if h_raw != None else 50

    wind = int(obs_data.get("windSpeed", 0) or 0)
    gust = int(obs_data.get("windGust", 0) or 0)
    precipTotal = float(obs_data.get("precipTotal", 0) or 0)
    rate = float(obs_data.get("precipRate", 0) or 0)
    pressure = float(obs_data.get("pressure", 30.0) or 30.0)
    solar = obs.get("solarRadiation", None)

    # Normalize thresholds to F / inHg / mph / in
    if unit_label == "C":
        temp = int(temp_val * 9 / 5 + 32)
        dew = int(dew_val * 9 / 5 + 32)
        pressure = pressure * 0.02953
        wind = int(wind * 0.621371)
        gust = int(gust * 0.621371)
        rate = rate / 25.4
        precipTotal = precipTotal / 25.4
    else:
        temp = temp_val
        dew = dew_val

    depression = temp - dew
    if depression < 0:
        depression = 0

    # UV / solar: 0 = no sensor, >= 1 = real sensor
    has_uv = False
    uv_val = 0.0
    if uv != None:
        uv_val = float(uv)
        if uv_val >= 1:
            has_uv = True

    has_solar = False
    solar_val = -1.0
    if solar != None:
        solar_val = float(solar)
        if solar_val >= 1:
            has_solar = True

    has_sun = has_uv or has_solar

    wind_eff = wind
    if gust > wind:
        wind_eff = gust

    sun_through = False
    if is_day:
        if (has_uv and uv_val >= 2) or (has_solar and solar_val >= 200):
            sun_through = True

    # Local date
    local = obs.get("obsTimeLocal", "")
    year = 0
    month = 0
    day = 0
    if len(local) >= 10:
        year_str = local[0:4]
        month_str = local[5:7]
        day_str = local[8:10]
        if year_str.isdigit() and month_str.isdigit() and day_str.isdigit():
            year = int(year_str)
            month = int(month_str)
            day = int(day_str)

    # Thanksgiving = 4th Thursday of November (the only Thursday between the 22nd and 28th)
    is_thanksgiving = (year > 0 and month == 11 and day >= 22 and day <= 28
                       and day_of_week(year, month, day) == 4)

    # NWS flags
    has_tstorm_watch = False
    has_sws = False
    for a in nws_list:
        ev = (a.get("event") or "").upper()
        if "SEVERE THUNDERSTORM WATCH" in ev:
            has_tstorm_watch = True
        if "SPECIAL WEATHER STATEMENT" in ev or "SEVERE WEATHER STATEMENT" in ev:
            has_sws = True

    stormy_pressure = falling_pressure and (rate > 0.0 or humidity >= 80 or wind_eff >= 15)

    is_outflow = (
        (has_sws)
        and wind_eff >= 25
        and rate < 0.10
        and (recent_rain or rain_last_hour)
    )

    # =========================================================
    # 0. NWS WARNINGS ONLY (no watches for bolt)
    # =========================================================
    for a in nws_list:
        ev = (a.get("event") or "").upper()
        if "WATCH" in ev:
            continue
        if "TORNADO WARNING" in ev:
            return "TORNADO WARNING", "tornado.png", "red"
        if "SEVERE THUNDERSTORM WARNING" in ev:
            if rate == 0.0:
                return "SEVERE T-STORM", "thunderstorms-bolt-extreme.png", "orange"
            return "SEVERE T-STORM", "rain-thunderstorms-bolt-extreme.png", "orange"

    # =========================================================
    # 1. Extreme anomalies
    # =========================================================
    if wind_eff >= 40 and rate >= 0.50 and pressure <= 29.50:
        return "DANGEROUS", "tornado.png", "red"

    # =========================================================
    # 2. Thunderstorm layer (sensors) - requires rain; Watch ignored here
    # =========================================================
    if rate >= 0.05 and stormy_pressure:
        if rate >= 0.30 or wind_eff >= 20:
            if sun_through:
                return "HEAVY T-STORM", "day-rain-thunderstorms.png", "yellow"
            return "HEAVY T-STORM", "rain-thunderstorms-extreme.png", "yellow"

        if (has_uv and uv_val >= 3) or (has_solar and solar_val >= 250):
            if temp <= 32:
                return "THUNDER SNOW", "day-snow-thunderstorms.png", "blue"
            return "THUNDERSTORM", "day-rain-thunderstorms.png", "yellow"

        if rate >= 0.20:
            return "THUNDERSTORM", "rain-thunderstorms-extreme.png", "yellow"
        if sun_through:
            return "THUNDERSTORM", "day-thunderstorms.png", "yellow"
        return "THUNDERSTORM", "rain-thunderstorms-overcast.png", "yellow"

    # Building overcast from pressure (day / very moist only)
    if falling_pressure and rate == 0.0:
        if humidity > 92 and depression <= 4:
            return "OVERCAST", "overcast-extreme.png", "#5A636A"
        if humidity > 88 and depression <= 5 and is_day:
            return "OVERCAST", "overcast.png", "#5A636A"

    # =========================================================
    # 3. SWS approach / depart + outflow
    # =========================================================
    if is_outflow:
        if humidity <= 75:
            return "OUTFLOW BOUNDARY", "wind-alert.png", "amber"
        return "STORM DEPARTING", "rain-thunderstorms.png", "yellow"

    if has_sws and rate == 0:
        if rain_last_hour:
            return "STORM DEPARTING", "rain-thunderstorms.png", "yellow"
        if is_day:
            return "STORM APPROACHING", "day-thunderstorms.png", "yellow"
        return "STORM APPROACHING", "rain-thunderstorms-overcast.png", "yellow"

    if has_sws and rate > 0:
        if rate >= 0.15:
            return "HEAVY T-STORM", "rain-thunderstorms-extreme.png", "yellow"
        return "THUNDERSTORM", "rain-thunderstorms-overcast.png", "yellow"

    # =========================================================
    # 4. Easter eggs (below storms)
    # =========================================================
    if month == 12 and day == 25:
        if rate > 0 and temp <= 35:
            return "MERRY CHRISTMAS", "christmas-tree.png", "green"
        if precipTotal >= 0.1 and temp <= 35:
            return "MERRY CHRISTMAS", "christmas-tree.png", "green"

    if month == 12 and day == 24 and not is_day and rate == 0 and humidity < 70:
        if pressure > 29.90:
            return "SILENT NIGHT", "star.png", "#447d8e"

    if month == 10 and day == 31 and not is_day:
        if humidity >= 90 or pressure <= 29.80:
            return "HALLOWEEN", "jack-o-lantern.png", "purple"

    if is_thanksgiving and is_day and rate == 0:
        if (has_uv and uv_val >= 4) or (has_solar and solar_val >= 300) or humidity < 65:
            return "HAPPY THANKSGIVING", "turkey.png", "#633f21"

    if month == 12 and rate > 0 and temp <= 34:
        return "SNOW DAY", "snowman.png", "#a0e6ec"

    if temp <= 32 and precipTotal >= 6.0 and (rate > 0 or humidity >= 80):
        return "SNOWBOUND", "snowflake.png", "#a0e6ec"

    if temp <= 10 and precipTotal >= 1.0 and rate == 0:
        return "DEEP FREEZE", "beanie.png", "purple"

    # wind-spinner: March-May only
    if month >= 3 and month <= 5 and rate == 0 and wind_eff >= 20:
        return "GUSTY", "wind-spinner.png", "#5A636A"

    if (is_day and rate == 0 and recent_rain and humidity >= 65
            and ((has_uv and uv_val >= 3) or (has_solar and solar_val >= 250))):
        return "RAINBOW", "rainbow.png", "purple"

    # =========================================================
    # 5. Wind-driven rain
    # =========================================================
    if rate > 0.01 and wind_eff >= 20 and not falling_pressure:
        return "WINDY RAIN", "umbrella-wind.png", "#0055ff"

    # =========================================================
    # 6. Liquid precip (+ sun-through)
    # =========================================================
    if rate >= 0.15:
        return "HEAVY RAIN", "rain-extreme.png", "#0055ff"
    if rate >= 0.05:
        if sun_through:
            return "RAINING", "mostly-clear-day-rain.png", "#0055ff"
        return "RAINING", "rain-overcast.png", "#0055ff"
    if rate >= 0.02:
        if sun_through:
            return "SHOWERS", "mostly-clear-day-rain.png", "#0055ff"
        return "SHOWERS", "rain.png", "#0055ff"
    if rate > 0.0:
        if sun_through:
            return "DRIZZLE", "mostly-clear-day-rain.png", "#0055ff"
        return "DRIZZLE", "drizzle.png", "#0055ff"

    # =========================================================
    # 7. Frozen / near-freezing
    # =========================================================
    if rate > 0.0 and temp >= 31 and temp <= 36 and humidity >= 70:
        return "SLEET", "sleet-overcast.png", "#0055ff"
    if rate > 0.0 and temp <= 32:
        if sun_through:
            return "SNOWING", "mostly-clear-day-snow.png", "#0055ff"
        return "SNOWING", "snow-overcast.png", "blue"
    if rate > 0.0 and temp <= 34 and temp > 32:
        return "WINTRY MIX", "sleet-overcast.png", "#0055ff"
    if rate == 0 and temp <= 32 and humidity >= 85 and falling_pressure:
        return "SNOWING", "snow-overcast.png", "blue"
    if rate == 0 and temp <= 32 and humidity >= 80:
        return "FLURRIES", "snow.png", "#0055ff"

    # =========================================================
    # 8. Dry anomalies
    # =========================================================
    if rate == 0 and wind_eff >= 15:
        if (has_uv and uv_val >= 4) or (has_solar and solar_val >= 400):
            if is_day:
                return "BREEZY", "wind-sun.png", "skyblue"
            return "BREEZY", "wind-clear.png", "skyblue"

        if (not has_uv) and (not has_solar) and humidity <= 55 and pressure >= 29.90:
            if is_day:
                return "BREEZY", "wind-sun.png", "skyblue"
            return "BREEZY", "wind-clear.png", "skyblue"

        return "WINDY", "wind.png", "#5A636A"

    if temp >= 90 and is_day and rate == 0:
        if has_sun:
            if (has_uv and uv_val >= 7) or (has_solar and solar_val >= 700):
                return "SUNNY AND HOT", "thermometer-sun.png", "amber"
        else:
            if temp >= 100 and humidity <= 40:
                return "SUNNY AND HOT", "thermometer-sun.png", "amber"

    # Strict fog (depression)
    if rate == 0 and wind_eff < 5:
        if humidity >= 98 and depression <= 2:
            return "FOGGY", "fog.png", "#5A636A"
        if humidity >= 97 and depression <= 1 and recent_rain:
            return "FOGGY", "fog.png", "#5A636A"

    # Night sky without sun sensors (do not put this in the T-Storm section)
    if not is_day and rate == 0:
        if humidity >= 92 and depression <= 3:
            return "OVERCAST", "overcast-extreme.png", "#5A636A"
        if humidity >= 87 and depression <= 4:
            return "OVERCAST", "overcast.png", "#5A636A"
        if humidity >= 80:
            return "MOSTLY CLEAR", "mostly-clear-night.png", "skyblue"
        if pressure >= 29.90:
            return "CLEAR", "clear-night.png", "skyblue"
        return "MOSTLY CLEAR", "mostly-clear-night.png", "skyblue"

    # =========================================================
    # 9. Sky - UV / solar only if reading >= 1
    # =========================================================
    if rate == 0:
        if has_uv:
            if uv_val >= 6:
                if is_day:
                    return "SUNNY", "clear-day.png", "skyblue"
                return "CLEAR", "clear-night.png", "skyblue"
            if uv_val >= 4:
                if is_day:
                    return "MOSTLY SUNNY", "mostly-clear-day.png", "skyblue"
                return "MOSTLY CLEAR", "mostly-clear-night.png", "skyblue"
            if uv_val >= 2:
                if is_day:
                    return "PARTLY CLOUDY", "partly-cloudy-day.png", "skyblue"
                return "PARTLY CLOUDY", "partly-cloudy-night.png", "skyblue"
            return "CLOUDY", "cloudy.png", "#5A636A"

        if has_solar and is_day:
            if solar_val >= 600:
                return "SUNNY", "clear-day.png", "skyblue"
            if solar_val >= 300:
                return "MOSTLY SUNNY", "mostly-clear-day.png", "skyblue"
            if solar_val >= 100:
                return "PARTLY CLOUDY", "partly-cloudy-day.png", "skyblue"
            return "CLOUDY", "cloudy.png", "#5A636A"

        # Night sky without sun sensors (humid-clear fix)
        if not is_day:
            if humidity >= 95 and depression <= 3:
                return "CLOUDY", "cloudy.png", "#5A636A"
            if humidity >= 80:
                return "MOSTLY CLEAR", "mostly-clear-night.png", "skyblue"
            if pressure >= 29.90:
                return "CLEAR", "clear-night.png", "skyblue"
            return "MOSTLY CLEAR", "mostly-clear-night.png", "skyblue"

    # =========================================================
    # 10. Day humidity / pressure guessing
    # =========================================================
    if pressure <= 29.70 and humidity >= 85:
        return "OVERCAST", "overcast.png", "#5A636A"
    if rate == 0 and humidity >= 80:
        return "CLOUDY", "cloudy.png", "#5A636A"
    if rate == 0 and humidity > 65 and humidity < 80:
        if is_day:
            return "PARTLY CLOUDY", "partly-cloudy-day.png", "skyblue"
        return "PARTLY CLOUDY", "partly-cloudy-night.png", "skyblue"
    if pressure > 29.90 and rate == 0 and humidity >= 45 and humidity < 65:
        if is_day:
            return "MOSTLY SUNNY", "mostly-clear-day.png", "skyblue"
        return "MOSTLY CLEAR", "mostly-clear-night.png", "skyblue"

    # =========================================================
    # Default
    # =========================================================
    if is_day:
        return "SUNNY", "clear-day.png", "skyblue"
    return "CLEAR", "clear-night.png", "skyblue"


# =============================================================================
# v2.0.0 Layout Helpers: hero sizing, badges, PWS mark, Station Pulse
# =============================================================================

def fit_hero_font(c, text, max_w, candidates=None):
    if candidates == None:
        candidates = ["16x20", "10x16", "7x14", "7x12", "6x8", "5x7"]
    s = str(text).upper()
    for f in candidates:
        if c.text_width(s, f) <= max_w:
            return f
    return candidates[-1]

def split_two_lines(c, text, font, max_w):
    s = str(text or "").strip().upper()
    if not s:
        return "", ""
    if c.text_width(s, font) <= max_w:
        return s, ""
    words = s.split(" ")
    line1 = ""
    idx = 0
    for w in words:
        cand = w if not line1 else (line1 + " " + w)
        if c.text_width(cand, font) <= max_w:
            line1 = cand
            idx = idx + 1
        else:
            break
    if not line1:
        # Single long word: hard-clip line1
        line1 = words[0]
        for i in range(len(line1)):
            if len(line1) > 1 and c.text_width(line1, font) > max_w:
                line1 = line1[:-1]
        idx = 1
    rem = words[idx:]
    line2 = " ".join(rem)
    if line2:
        for i in range(len(line2)):
            if len(line2) > 1 and c.text_width(line2, font) > max_w:
                line2 = line2[:-1]
    return line1, line2

def draw_bitmap_rows(c, rows, x, y, palette):
    # Draw pixel art row by row so each color can differ ('.' = transparent)
    for ry in range(len(rows)):
        row = rows[ry]
        start = -1
        cur = "."
        for rx in range(len(row) + 1):
            ch = row[rx] if rx < len(row) else "."
            if ch != cur:
                if cur != "." and start >= 0:
                    c.rect(x + start, y + ry, x + rx - 1, y + ry, fill=palette[cur])
                start = rx
                cur = ch

def draw_ok_badge(c, x, y):
    # 7x7 green rounded badge with a dark checkmark (all clear)
    rows = [
        ".GGGGG.",
        "GGGGGGG",
        "GGGGGKG",
        "GGGGKGG",
        "GKGGKGG",
        "GGKKGGG",
        ".GGGGG.",
    ]
    draw_bitmap_rows(c, rows, x, y, {"G": "puregreen", "K": "black"})

def draw_alert_badge(c, x, y):
    # 7x7 red alert triangle with a dark exclamation mark (active NWS alerts)
    rows = [
        "...R...",
        "...R...",
        "..RKR..",
        "..RKR..",
        ".RRKRR.",
        ".RRRRR.",
        "RRRKRRR",
    ]
    draw_bitmap_rows(c, rows, x, y, {"R": "red", "K": "#200000"})

def draw_pws_mark(c, x, y):
    # 13x9 pixel-art weather station: three anemometer cups on arms, mast,
    # amber sensor housing on the side, and a tripod base
    rows = [
        ".C....C....C.",
        ".C....C....C.",
        ".MMMMMMMMMMM.",
        "......M......",
        "......M.SSS..",
        "......M.SSS..",
        "......M......",
        ".....M.M.....",
        "...MMM.MMM...",
    ]
    draw_bitmap_rows(c, rows, x, y, {"C": "skyblue", "M": "#E6EDF3", "S": "amber"})


def draw_pws_mark_bg(c, x, y):
    # 15x13 asymmetric weather station, muted as a background element:
    #   top: wind vane (tail fin left, arrow head right) + anemometer cups on an offset arm
    #   middle: louvered radiation shield (pale slats with 1px gaps) on the mast
    #   bottom: mounting pole and small base
    rows = [
        "..........CCC..",
        "..........CCC..",
        "FF.VVVVVVVVAVVV",
        "FF........AAA..",
        "..........A....",
        ".......SSSSS...",
        ".......MMMMM...",
        ".......SSSSS...",
        ".......MMMMM...",
        ".......SSSSS...",
        "..........A....",
        "..........A....",
        ".........AAA...",
    ]
    draw_bitmap_rows(c, rows, x, y, {"F": "#4A3A22", "V": "#4B5560", "C": "#3E5566", "A": "#4B5560", "S": "#5C6670", "M": "#232A31"})

def get_unit_config(ctx):
    unit_pref = str(ctx.inputs.get("temperatureunit", "Fahrenheit") or "Fahrenheit").lower()
    if "hybrid" in unit_pref:
        return "h", "C", "metric", "MPH", "MM"
    elif "celsius" in unit_pref:
        return "m", "C", "metric", "KM/H", "MM"
    return "e", "F", "imperial", "MPH", "IN"

def get_pressure_color(pressure, unit_label):
    if unit_label == "C":
        if pressure >= 1020:
            return "puregreen"
        elif pressure >= 1010:
            return "skyblue"
        elif pressure >= 1002:
            return "amber"
        return "orange"
    if pressure >= 29.90:
        return "puregreen"
    elif pressure >= 29.80:
        return "skyblue"
    elif pressure >= 29.60:
        return "amber"
    return "orange"

def get_humidity_color(humidity):
    if humidity >= 90:
        return "blue"
    elif humidity >= 70:
        return "skyblue"
    elif humidity >= 40:
        return "green"
    elif humidity >= 15:
        return "amber"
    return "red"

def get_dew_color(dewpt, unit_label):
    dew_f = int(dewpt * 9 / 5 + 32) if unit_label == "C" else dewpt
    if dew_f >= 72:
        return "red"
    elif dew_f >= 65:
        return "orange"
    elif dew_f >= 55:
        return "green"
    return "skyblue"

def get_uv_color(uv):
    if uv >= 11:
        return "purple"
    elif uv >= 8:
        return "red"
    elif uv >= 6:
        return "orange"
    elif uv >= 3:
        return "amber"
    return "puregreen"

def _format_pulse(kind, rate, wind_spd, uv, humidity, pressure, dewpt, unit_label, wind_u, rain_u, falling_pressure, today):
    # Returns (kind, label, value_str, unit_str, color, has_deg)
    if kind == "rain":
        _, sc = get_rain_status(rate, unit_label)
        return kind, "RATE", fmt2(rate), rain_u + "/HR", sc, False
    if kind == "raintoday":
        return kind, "TOTAL", fmt_rain(today, unit_label), rain_u, "skyblue", False
    if kind == "wind":
        return kind, "WIND", str(wind_spd), wind_u, get_wind_color(wind_spd, unit_label), False
    if kind == "uv":
        u = int(uv)
        lvl = "LOW"
        if u >= 11:
            lvl = "EXT"
        elif u >= 8:
            lvl = "V.HI"
        elif u >= 6:
            lvl = "HIGH"
        elif u >= 3:
            lvl = "MOD"
        return kind, "UV", str(u), lvl, get_uv_color(u), False
    if kind == "humidity":
        return kind, "HUMID", str(humidity) + "%", "", get_humidity_color(humidity), False
    if kind == "pressure":
        p_str = str(int(pressure)) if unit_label == "C" else fmt2(pressure)
        p_unit = "MB" if unit_label == "C" else "IN"
        if falling_pressure:
            p_unit = "FALL"
        elif (unit_label == "C" and pressure > 0 and pressure < 1002.0) or (unit_label != "C" and pressure > 0 and pressure < 29.60):
            p_unit = "LOW"
        return kind, "PRES", p_str, p_unit, get_pressure_color(pressure, unit_label), False
    # Dew point: label "DEW", number + degree mark only (no F/C letter)
    return "dew", "DEW", str(dewpt), "", get_dew_color(dewpt, unit_label), True

def pressure_pct(pressure, unit_label):
    if unit_label == "C":
        pct = int((pressure - 980) * 100 / 70)      # 980-1050 mb -> 0-100
    else:
        pct = int((pressure - 29.0) * 50)           # 29.0-31.0 inHg -> 0-100
    return max(0, min(100, pct))

def rain_rate_series(history, data_key, n=12):
    series = []
    if history == None:
        return [0]
    recent = history[-n:] if len(history) >= n else history
    for o in recent:
        v = o.get(data_key, {}).get("precipRate")
        if v == None:
            v = o.get("imperial", {}).get("precipRate")
        series.append(float(v) if v != None else 0.0)
    if len(series) == 0:
        return [0]
    return series


def pick_station_pulse(obs, obs_data, unit_label, wind_u, rain_u, falling_pressure, pref):
    # Returns (label, value_str, unit_str, color, has_deg)
    pr = obs_data.get("precipRate")
    rate = float(pr) if pr != None else 0.0
    wind_spd = int(obs_data.get("windSpeed", 0) or 0)
    uv = obs.get("uv", 0) or 0
    humidity = int(obs.get("humidity", 0) or 0)
    pressure = float(obs_data.get("pressure", 0) or 0)
    dewpt = int(obs_data.get("dewpt", 0) or 0)

    pt = obs_data.get("precipTotal")
    today = float(pt) if pt != None else 0.0
    today_in = (today / 25.4) if unit_label == "C" else today
    today_slot = rate <= 0.0 and today_in > 0.05

    p = str(pref or "Dynamic").strip().lower()
    kind = ""
    if "total" in p:
        # "Today's Total" choice: always show today's rain total
        kind = "raintoday"
    elif "rain" in p:
        # Rain Rate choice: always the rate (with sparkline)
        kind = "rain"
    elif "wind" in p:
        kind = "wind"
    elif "uv" in p:
        kind = "uv"
    elif "humid" in p:
        kind = "humidity"
    elif "press" in p:
        kind = "pressure"
    elif "dew" in p:
        kind = "dew"
    else:
        # Dynamic priority:
        # Rain Rate (>0.01 in) > Wind Speed (>10 mph) > UV (>5) > Pressure (low storm / falling)
        # > Humidity (<15% or >90%) > Today's Rain Total (>0.05 in, not raining) > Dew Point
        rate_in = (rate / 25.4) if unit_label == "C" else rate
        wind_mph = (wind_spd * 0.621371) if (unit_label == "C" and wind_u == "KM/H") else wind_spd
        low_pres = (pressure > 0 and ((unit_label == "C" and pressure < 1002.0) or (unit_label != "C" and pressure < 29.60)))
        if rate_in > 0.01:
            kind = "rain"
        elif wind_mph > 10:
            kind = "wind"
        elif uv > 5:
            kind = "uv"
        elif low_pres or falling_pressure:
            kind = "pressure"
        elif humidity < 15 or humidity > 90:
            kind = "humidity"
        elif today_slot:
            kind = "raintoday"
        else:
            kind = "dew"

    return _format_pulse(kind, rate, wind_spd, uv, humidity, pressure, dewpt, unit_label, wind_u, rain_u, falling_pressure, today)

# =============================================================================
# Main page (Current Condition)
# =============================================================================

def _render_main(c, ctx):
    location = str(ctx.inputs.get("location", "") or "").strip()
    pulse_pref = str(ctx.inputs.get("stationpulse", "Dynamic") or "Dynamic")
    api_units, unit_label, data_key, wind_u, rain_u = get_unit_config(ctx)

    obs, err = get_obs(ctx, api_units)
    c.fill("black")

    if not obs:
        draw_problem(c, err)
        return

    fault = sensor_fault(obs, data_key, unit_label, "main")
    if fault:
        draw_problem(c, "SENSOR", fault, str(obs.get("stationID", "") or ""))
        return

    obs_data = obs.get(data_key, {})
    temp = int(obs_data.get("temp", 0) or 0)
    heat_index = int(obs_data.get("heatIndex", temp) or temp)
    wind_chill = int(obs_data.get("windChill", temp) or temp)
    uv = obs.get("uv", 0) or 0

    if location:
        loc = location.upper()[:18]
    else:
        city_name = obs.get("city") or obs.get("neighborhood") or "STATION"
        loc = city_name.upper()[:18]

    is_day = True
    local_time = obs.get("obsTimeLocal", "") or ""
    if len(local_time) >= 13:
        hour_str = local_time[11:13]
        if hour_str.isdigit():
            hour = int(hour_str)
            is_day = hour >= 6 and hour < 19

    station, apikey = get_creds(ctx)
    nws_list = get_nws_alerts(obs.get("lat"), obs.get("lon"))
    if nws_list == None:
        nws_list = []
    history = get_history(station, apikey)
    falling_pressure = get_pressure_trend(history)
    recent_rain = rain_in_window(history, 8)
    rain_last_hour = rain_in_window(history, 12)

    epoch = int(obs.get("epoch", 0) or 0)
    age_min = 0
    if epoch > 0:
        age_min = (ctx.now.unix - epoch) // 60

    if age_min >= 60:
        condition_text = "OFFLINE"
        icon_img = "not-available.png"
        header_color = "red"
    else:
        condition_text, icon_img, header_color = get_conditions(
            obs, is_day, uv, station, apikey, unit_label,
            nws_list, falling_pressure, recent_rain, rain_last_hour
        )

    # ---- Top Bar (safe zone x=10..181, y=0..6): location + badge + badge text + time ----
    # Clean black background with the neutral header underline for every state
    c.line(10, 7, 181, 7, "#30363D")

    ago, ago_color = format_ago(obs, ctx)
    if not ago and len(local_time) >= 16:
        ago = local_time[11:16]
        ago_color = "gray"

    time_w = c.text_width(ago, "4x5") if ago else 0
    time_x = 181 - time_w if ago else 181
    if ago:
        c.text(ago, time_x, 1, font="4x5", color=ago_color)

    alert_n = len(nws_list)
    if alert_n > 0:
        badge_text = str(alert_n) + (" ALERT" if alert_n == 1 else " ALERTS")
        badge_text_color = "red" if alert_n == 1 else "amber"
        if alert_n >= 3:
            badge_text_color = "red"
    else:
        badge_text = "ALL CLEAR"
        badge_text_color = "puregreen"

    # Badge label is always picopixel so it stays smaller than the 4x5 location text
    badge_font = "picopixel"
    badge_tw = c.text_width(badge_text, badge_font)
    group_w = 7 + 2 + badge_tw

    # Trim location so it never runs into the badge group
    max_loc_w = (time_x - 4) - 10 - group_w - 3
    if max_loc_w < 10:
        max_loc_w = 10
    for i in range(18):
        if len(loc) > 1 and c.text_width(loc, "5x7") > max_loc_w:
            loc = loc[:-1]
    c.text(loc, 10, 0, font="5x7", color="white")

    badge_x = 10 + c.text_width(loc, "5x7") + 3
    if badge_x + group_w - 1 <= time_x - 3:
        if alert_n > 0:
            draw_alert_badge(c, badge_x, 0)
        else:
            draw_ok_badge(c, badge_x, 0)
        bt_y = 1 if badge_font == "4x5" else 1
        c.text(badge_text, badge_x + 9, bt_y, font=badge_font, color=badge_text_color)


    # ---- Left: Condition Icon (x=10..30, y=9..25) ----
    c.image(icon_img, 10, 9, w=21, h=17)

    # ---- Hero Temperature (one hero per page, 16x20 preferred) ----
    temp_f = int(temp * 9 / 5 + 32) if unit_label == "C" else temp
    if temp_f >= 90:
        temp_color = "red"
    elif temp_f >= 80:
        temp_color = "orange"
    elif temp_f >= 60:
        temp_color = "green"
    elif temp_f >= 33:
        temp_color = "skyblue"
    else:
        temp_color = "blue"

    temp_str = str(temp)
    hero_font = fit_hero_font(c, temp_str, 46, ["16x20", "10x16", "7x14"])
    hero_y = 9 if hero_font == "16x20" else (11 if hero_font == "10x16" else 12)
    c.text(temp_str, 35, hero_y, font=hero_font, color=temp_color)
    deg_x = 35 + c.text_width(temp_str, hero_font) + 1
    c.rect(deg_x, hero_y + 1, deg_x + 2, hero_y + 3, fill=temp_color)

    # ---- Middle: station mark as muted background, then condition text + feels-like ----
    # Background element on the right side of the condition text area (drawn first)
    draw_pws_mark_bg(c, 117, 18)

    if heat_index > temp:
        feels = heat_index
    elif wind_chill < temp:
        feels = wind_chill
    else:
        feels = temp

    feels_f = int(feels * 9 / 5 + 32) if unit_label == "C" else feels
    diff = feels_f - temp_f
    if diff < 0:
        diff = -diff
    if diff <= 5:
        feels_color = "white"
    elif feels_f > 69:
        feels_color = "orange"
    elif feels_f < 49:
        feels_color = "blue"
    else:
        feels_color = "white"

    mid_x = deg_x + 5
    if mid_x < 72:
        mid_x = 72
    mid_max_w = 132 - mid_x
    if mid_max_w >= 20:
        cond_words = str(condition_text or "").strip().upper().split(" ")
        single_word = len(cond_words) == 1 and cond_words[0] != ""
        if single_word:
            # Single-word conditions use a larger font, stepping down only if too wide
            word = cond_words[0]
            cf = "4x5"
            for f in ["6x8", "5x7", "4x5"]:
                if c.text_width(word, f) <= mid_max_w:
                    cf = f
                    break
            ch = 8 if cf == "6x8" else (7 if cf == "5x7" else 5)
            cy = 10 + (14 - ch) // 2 - 3
            shown = word
            for i in range(len(shown)):
                if len(shown) > 1 and c.text_width(shown, cf) > mid_max_w:
                    shown = shown[:-1]
            c.text(shown, mid_x, cy, font=cf, color=header_color)
        else:
            # Two or more words: smaller font on two lines, as before
            cond1, cond2 = split_two_lines(c, condition_text, "4x5", mid_max_w)
            if cond1:
                c.text(cond1, mid_x, 10, font="4x5", color=header_color)
            if cond2:
                c.text(cond2, mid_x, 17, font="4x5", color=header_color)
        feels_str = "FEEL " + str(feels)
        if c.text_width(feels_str, "4x5") > mid_max_w:
            feels_str = "FL " + str(feels)
        c.text(feels_str, mid_x, 25, font="4x5", color=feels_color)
        fdeg_x = mid_x + c.text_width(feels_str, "4x5") + 1
        if fdeg_x + 1 <= 132:
            c.rect(fdeg_x, 25, fdeg_x + 1, 26, fill=feels_color)

    # ---- Right: Station Pulse Slot (x=136..181) ----
    c.line(134, 9, 134, 30, "#30363D")
    p_kind, p_lbl, p_val, p_unit, p_col, p_deg = pick_station_pulse(
        obs, obs_data, unit_label, wind_u, rain_u, falling_pressure, pulse_pref
    )
    c.text(p_lbl, centered(c, p_lbl, "4x5", 136, 181), 9, font="4x5", color=p_col)

    if p_kind == "pressure" or p_kind == "humidity":
        # Gauge design (same dial as the pre-v2 layout), value centered inside
        if p_kind == "pressure":
            pct = pressure_pct(float(obs_data.get("pressure", 0) or 0), unit_label)
        else:
            pct = int(obs.get("humidity", 0) or 0)
        c.gauge(158, 30, 15, pct, color=p_col, label=p_val, label_color="white", font="4x5", thickness=3)
    elif p_kind == "rain":
        # RATE: smaller number with the unit to its right, sparkline of recent rates below
        rate_str = p_val
        uw = c.text_width(p_unit, "picopixel")
        rf = ""
        for f in ["6x8", "5x7", "4x5"]:
            if c.text_width(rate_str, f) + 2 + uw <= 44:
                rf = f
                break
        if not rf:
            rf = "4x5"
        rw = c.text_width(rate_str, rf)
        rh = 8 if rf == "6x8" else (7 if rf == "5x7" else 5)
        ry = 15 + (8 - rh) // 2
        if rw + 2 + uw <= 44:
            rx = 137 + (44 - (rw + 2 + uw)) // 2
            c.text(rate_str, rx, ry, font=rf, color="white")
            c.text(p_unit, rx + rw + 2, ry + rh - 5, font="picopixel", color="gray")
        else:
            c.text(rate_str, 137 + (44 - rw) // 2, ry, font=rf, color="white")
        c.sparkline(rain_rate_series(history, data_key, 12), 137, 25, 43, 6, color=p_col)
    elif p_kind == "raintoday":
        # TOTAL: smaller secondary reading so it does not compete with the hero temperature
        t_str = p_val
        uw = c.text_width(p_unit, "4x5")
        tf = ""
        for f in ["7x12", "6x8", "5x7", "4x5"]:
            if c.text_width(t_str, f) + 3 + uw <= 44:
                tf = f
                break
        if not tf:
            tf = "4x5"
        tw = c.text_width(t_str, tf)
        th = 12 if tf == "7x12" else (8 if tf == "6x8" else (7 if tf == "5x7" else 5))
        ty = 15 + (16 - th) // 2
        tx = 137 + (44 - (tw + 3 + uw)) // 2
        if tx < 137:
            tx = 137
        c.text(t_str, tx, ty, font=tf, color="white")
        c.text(p_unit, tx + tw + 3, ty + th - 5, font="4x5", color="gray")
    else:
        # Dew Point / Wind Speed / UV: larger icon on the left, larger number on the right
        icon = "thermometer-raindrop.png"
        if p_kind == "wind":
            icon = "wind.png"
        elif p_kind == "uv":
            icon = "uv-index.png"
        c.image(icon, 135, 15, w=18, h=16)

        tx0 = 154
        tx1 = 181
        if p_kind == "wind":
            # Number with the wind unit to its right; stack the unit below if too wide
            # Unit stays to the right of the speed: step the number font down until both fit.
            # Only if even the smallest font cannot fit beside the unit, put the unit under the label.
            uw = c.text_width(p_unit, "picopixel")
            val_font = ""
            for f in ["7x14", "7x12", "6x8", "5x7", "4x5"]:
                if c.text_width(p_val, f) + 1 + uw <= tx1 - tx0 + 1:
                    val_font = f
                    break
            if val_font:
                val_w = c.text_width(p_val, val_font)
                vx = tx0 + ((tx1 - tx0 + 1) - (val_w + 1 + uw)) // 2
                vy = 16 if val_font in ["7x14", "7x12"] else 18
                c.text(p_val, vx, vy, font=val_font, color="white")
                uh = 14 if val_font == "7x14" else (12 if val_font == "7x12" else (8 if val_font == "6x8" else 7))
                c.text(p_unit, vx + val_w + 1, vy + uh - 5, font="picopixel", color="gray")
            else:
                val_font = fit_hero_font(c, p_val, tx1 - tx0 + 1, ["7x14", "7x12", "6x8", "5x7"])
                c.text(p_val, centered(c, p_val, val_font, tx0, tx1), 16, font=val_font, color="white")
                c.text(p_unit, 181 - uw, 9, font="picopixel", color="gray")
        elif p_kind == "uv":
            # UV number with its status word to the right
            uw = c.text_width(p_unit, "picopixel")
            val_font = ""
            for f in ["10x16", "7x14", "7x12", "6x8", "5x7"]:
                if c.text_width(p_val, f) + 2 + uw <= tx1 - tx0 + 1:
                    val_font = f
                    break
            if not val_font:
                val_font = "5x7"
            val_w = c.text_width(p_val, val_font)
            vx = tx0 + ((tx1 - tx0 + 1) - (val_w + 2 + uw)) // 2
            if vx < tx0:
                vx = tx0
            vh = 16 if val_font == "10x16" else (14 if val_font == "7x14" else (12 if val_font == "7x12" else 8))
            vy = 15 + (16 - vh) // 2
            c.text(p_val, vx, vy, font=val_font, color="white")
            c.text(p_unit, vx + val_w + 2, vy + vh - 5, font="picopixel", color=p_col)
        else:
            # Dew Point: unchanged
            extra = 3 if p_deg else 0
            val_font = fit_hero_font(c, p_val, tx1 - tx0 + 1 - extra, ["10x16", "7x14", "7x12", "6x8"])
            val_w = c.text_width(p_val, val_font)
            vx = tx0 + ((tx1 - tx0 + 1) - (val_w + extra)) // 2
            if vx < tx0:
                vx = tx0
            vh = 16 if val_font == "10x16" else (14 if val_font == "7x14" else 12)
            val_y = 16 + (16 - vh) // 2 - 1
            c.text(p_val, vx, val_y, font=val_font, color="white")
            if p_deg:
                c.rect(vx + val_w + 1, val_y, vx + val_w + 2, val_y + 1, fill="white")



# =============================================================================
# Wind page (Winds + Pressure, Humidity, Dew Point)
# =============================================================================

def get_wind_color(val, unit_label="F"):
    # Thresholds are in mph. Convert km/h to mph when needed.
    if unit_label == "C":
        val_mph = val * 0.621371
    else:
        val_mph = val

    if val_mph > 30:
        return "red"
    elif val_mph > 20:
        return "orange"
    elif val_mph > 13:
        return "amber"
    else:
        return "puregreen"

def _render_wind(c, ctx):
    api_units, unit_label, data_key, wind_u, _ = get_unit_config(ctx)

    obs, err = get_obs(ctx, api_units)
    c.fill("black")

    if not obs:
        draw_problem(c, err)
        return

    fault = sensor_fault(obs, data_key, unit_label, "wind")
    if fault:
        draw_problem(c, "SENSOR", fault, str(obs.get("stationID", "") or ""))
        return

    obs_data = obs.get(data_key, {})
    speed = int(obs_data.get("windSpeed", 0) or 0)
    gust = int(obs_data.get("windGust", 0) or 0)
    direction = int(obs.get("winddir", 0) or 0)
    pressure = float(obs_data.get("pressure", 0) or 0)
    humidity = int(obs.get("humidity", 0) or 0)
    dewpt = int(obs_data.get("dewpt", 0) or 0)

    station, apikey = get_creds(ctx)
    history = get_history(station, apikey)
    falling_pressure = get_pressure_trend(history)

    speed_color = get_wind_color(speed, unit_label)
    gust_color = get_wind_color(gust, unit_label)
    pres_color = get_pressure_color(pressure, unit_label)
    hum_color = get_humidity_color(humidity)
    dew_color = get_dew_color(dewpt, unit_label)

    if speed == 0 and gust == 0:
        compass = "CALM"
        compass_short = "CALM"
    else:
        dirs = ["NORTH", "NNE", "NE", "ENE", "EAST", "ESE", "SE", "SSE",
                "SOUTH", "SSW", "SW", "WSW", "WEST", "WNW", "NW", "NNW"]
        short_dirs = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
                      "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        d_idx = int((direction + 11.25) / 22.5) % 16
        compass = dirs[d_idx]
        compass_short = short_dirs[d_idx]

    # Pick most critical value as the single hero (Wind wins ties)
    spd_mph = (speed * 0.621371) if (unit_label == "C" and wind_u == "KM/H") else speed
    gst_mph = (gust * 0.621371) if (unit_label == "C" and wind_u == "KM/H") else gust
    peak_w = gst_mph if gst_mph > spd_mph else spd_mph
    wind_score = 3 if peak_w > 30 else (2 if peak_w > 20 else (1 if peak_w > 13 else 0))

    pres_score = 0
    if pressure > 0:
        if (unit_label == "C" and pressure < 999.0) or (unit_label != "C" and pressure < 29.50):
            pres_score = 3
        elif (unit_label == "C" and pressure < 1006.0) or (unit_label != "C" and pressure < 29.70) or falling_pressure:
            pres_score = 2
    # Notably high pressure also earns the hero slot (loses ties to wind), so the
    # pressure-high icon can appear beside the hero value
    if pres_score == 0 and pressure > 0 and not falling_pressure:
        if (unit_label == "C" and pressure >= 1019.0) or (unit_label != "C" and pressure >= 30.10):
            pres_score = 1

    hum_score = 0
    if humidity <= 10 or humidity >= 95:
        hum_score = 2
    elif humidity < 15 or humidity > 90:
        hum_score = 1

    dew_f = int(dewpt * 9 / 5 + 32) if unit_label == "C" else dewpt
    dew_score = 2 if dew_f >= 72 else (1 if dew_f >= 65 else 0)

    hero_kind = "wind"
    best_score = wind_score
    if pres_score > best_score:
        hero_kind = "pressure"
        best_score = pres_score
    if hum_score > best_score:
        hero_kind = "humidity"
        best_score = hum_score
    if dew_score > best_score:
        hero_kind = "dew"
        best_score = dew_score

    # ---- Top Bar (safe zone x=10..181, y=0..6) ----
    c.rect(10, 0, 181, 6, fill="#38424A")
    hdr_left = "WINDS" if hero_kind == "wind" else ("PRESSURE" if hero_kind == "pressure" else ("HUMIDITY" if hero_kind == "humidity" else "DEW"))
    c.text(hdr_left, 13, 1, font="4x5", color="yellow")
    gust_tag = "GUST " + str(gust) + " " + wind_u
    c.text(gust_tag, 179 - c.text_width(gust_tag, "4x5"), 1, font="4x5", color=gust_color)

    pres_str = str(int(pressure)) if unit_label == "C" else fmt2(pressure)
    pres_u = "MB" if unit_label == "C" else "IN"
    pres_pct = pressure_pct(pressure, unit_label)

    # ---- Left Hero Zone (x=10..86, y=8..31) ----
    if hero_kind == "wind":
        spd_str = str(speed)
        hero_f = fit_hero_font(c, spd_str, 44, ["10x16", "7x14", "7x12", "6x8"])
        c.text(spd_str, 12, 8, font=hero_f, color=speed_color)
        # Wind unit to the right of the speed number
        unit_x = 12 + c.text_width(spd_str, hero_f) + 3
        if unit_x + c.text_width(wind_u, "4x5") <= 86:
            c.text(wind_u, unit_x, 10, font="4x5", color="gray")
            if gust > speed:
                g_txt = "G" + str(gust)
                if unit_x + c.text_width(g_txt, "4x5") <= 86:
                    c.text(g_txt, unit_x, 18, font="4x5", color=gust_color)
        # Direction directly under speed
        c.text(compass, 12, 26, font="4x5", color="yellow")
    elif hero_kind == "pressure":
        hero_f = fit_hero_font(c, pres_str, 46, ["10x16", "7x14", "7x12", "6x8"])
        hy = 9 if hero_f == "10x16" else 10
        c.text(pres_str, 12, hy, font=hero_f, color=pres_color)
        # Pressure icon beside the hero value: high/rising vs low/falling
        high_thr = 1019.0 if unit_label == "C" else 30.10
        low_thr = 1009.0 if unit_label == "C" else 29.80
        if falling_pressure or pressure < low_thr:
            p_icon = "pressure-low.png"
        elif pressure >= high_thr:
            p_icon = "pressure-high.png"
        else:
            p_icon = "pressure-high.png"
        c.image(p_icon, 66, 8, w=20, h=17)
        tag = "FALLING" if falling_pressure else ("LOW " + pres_u if pressure < low_thr else ("HIGH " + pres_u if pressure >= high_thr else pres_u))
        c.text(tag, 12, 26, font="4x5", color=pres_color)
    elif hero_kind == "humidity":
        h_str = str(humidity) + "%"
        hero_f = fit_hero_font(c, h_str, 46, ["10x16", "7x14", "7x12", "6x8"])
        hy = 9 if hero_f == "10x16" else 10
        c.text(h_str, 12, hy, font=hero_f, color=hum_color)
        c.gauge(74, 25, 11, humidity, color=hum_color, thickness=2)
        tag = "VERY DRY" if humidity < 15 else "HIGH HUMID"
        c.text(tag, 12, 26, font="4x5", color=hum_color)
    else:
        d_str = str(dewpt)
        hero_f = fit_hero_font(c, d_str, 52, ["16x20", "10x16", "7x14"])
        # Nudge the hero up so "MUGGY" never touches the bottom of the number
        hy = 7 if hero_f == "16x20" else 8
        c.text(d_str, 12, hy, font=hero_f, color=dew_color)
        dx = 12 + c.text_width(d_str, hero_f) + 2
        c.rect(dx, hy + 1, dx + 2, hy + 3, fill=dew_color)
        c.text("MUGGY", 12, 27, font="4x5", color=dew_color)

    # ---- Right Secondary Metrics: three columns spread across x=90..181 ----
    c.line(88, 8, 88, 30, "#30363D")

    cols = []
    if hero_kind != "wind":
        cols.append("wind")
    if hero_kind != "pressure":
        cols.append("pressure")
    if hero_kind != "humidity":
        cols.append("humidity")
    if hero_kind != "dew":
        cols.append("dew")
    cols = cols[:3]

    # Spread the columns evenly across the available width with generous gaps
    ncol = len(cols)
    widths = []
    for kind in cols:
        if kind == "pressure" or kind == "humidity":
            widths.append(25)      # gauge r=12 -> 25 px wide
        elif kind == "wind":
            spd_w = c.text_width(str(speed), "6x8") + 1 + c.text_width(wind_u, "picopixel")
            widths.append(max(20, spd_w, c.text_width(compass_short, "4x5")))
        else:
            widths.append(max(16, c.text_width(str(dewpt), "6x8") + 3))

    area0 = 91
    area1 = 181
    total = 0
    for wv in widths:
        total = total + wv
    gap = 0
    if ncol > 1:
        gap = (area1 - area0 + 1 - total) // (ncol - 1)
    if gap < 2:
        gap = 2

    cursor = area0
    for ci in range(ncol):
        kind = cols[ci]
        x0 = cursor
        x1 = cursor + widths[ci] - 1
        if x1 > area1:
            x1 = area1
        cx = (x0 + x1) // 2
        cursor = x1 + 1 + gap

        if kind == "wind":
            c.text("WIND", centered(c, "WIND", "4x5", x0, x1), 9, font="4x5", color="gray")
            spd_str = str(speed)
            uw = c.text_width(wind_u, "picopixel")
            sw = c.text_width(spd_str, "6x8")
            sx = x0 + ((x1 - x0 + 1) - (sw + 1 + uw)) // 2
            if sx < x0:
                sx = x0
            c.text(spd_str, sx, 16, font="6x8", color=speed_color)
            # Unit to the right of the wind speed number
            c.text(wind_u, sx + sw + 1, 18, font="picopixel", color="gray")
            c.text(compass_short, centered(c, compass_short, "4x5", x0, x1), 26, font="4x5", color="yellow")
        elif kind == "pressure":
            c.text("PRES", centered(c, "PRES", "4x5", x0, x1), 9, font="4x5", color="gray")
            c.gauge(cx, 30, 12, pres_pct, color=pres_color, label=pres_str, label_color="white", font="4x5", thickness=2)
        elif kind == "humidity":
            c.text("HUMID", centered(c, "HUMID", "4x5", x0, x1), 9, font="4x5", color="gray")
            c.gauge(cx, 30, 12, humidity, color=hum_color, label=str(humidity) + "%", label_color="white", font="4x5", thickness=2)
        else:
            c.text("DEW", centered(c, "DEW", "4x5", x0, x1), 9, font="4x5", color="gray")
            d_str = str(dewpt)
            dw = c.text_width(d_str, "6x8")
            dx = x0 + ((x1 - x0 + 1) - (dw + 3)) // 2
            if dx < x0:
                dx = x0
            c.text(d_str, dx, 17, font="6x8", color=dew_color)
            # Degree mark only (no F/C letter)
            c.rect(dx + dw + 1, 17, dx + dw + 2, 18, fill=dew_color)



# =============================================================================
# Rain helpers
# =============================================================================

def get_rain_status(rate, unit_label="F"):
    if unit_label == "C":
        rate_in = rate / 25.4
    else:
        rate_in = rate

    if rate_in >= 0.30:
        return "DOWNPOUR", "red"
    elif rate_in >= 0.15:
        return "HEAVY", "orange"
    elif rate_in >= 0.07:
        return "MODERATE", "amber"
    elif rate_in > 0:
        return "LIGHT", "puregreen"
    else:
        return "DRY", "white"

def format_storm_time(local):
    if not local or len(local) < 16:
        return ""
    hour_str = local[11:13]
    minute = local[14:16]
    if not hour_str.isdigit():
        return ""
    hour = int(hour_str)
    ampm = "AM"
    if hour >= 12:
        ampm = "PM"
        if hour > 12:
            hour = hour - 12
    if hour == 0:
        hour = 12
    return str(hour) + ":" + minute + " " + ampm

def fmt1(x):
    v = int(x * 10 + 0.5)
    return str(v // 10) + "." + str(v % 10)

def fmt2(x):
    v = int(x * 100 + 0.5)
    frac = v % 100
    pad = "0" if frac < 10 else ""
    return str(v // 100) + "." + pad + str(frac)

def fmt_rain(x, unit_label):
    if unit_label == "C":
        return fmt1(x)
    return fmt2(x)

def format_duration(mins):
    if mins <= 0:
        return ""
    if mins < 60:
        return str(mins) + "M"
    hours = mins // 60
    rem = mins % 60
    if rem == 0:
        return str(hours) + "H"
    return str(hours) + "H " + str(rem) + "M"

def pick_line(lines, seed):
    fit = []
    for l in lines:
        if len(l) <= 28:
            fit.append(l)
    if len(fit) == 0:
        return "RAIN MONITOR"
    return fit[seed % len(fit)]

def get_storm_events(station, apikey, unit_label="F"):
    if not station or not apikey:
        return None

    scale = 25.4 if unit_label == "C" else 1.0
    gap_min = 25

    # Reuse the shared imperial 1-day history; convert precipitation for metric display
    resp = fetch_day_history(station, apikey)
    if resp["status_code"] != 200:
        return None

    observations = resp["json"].get("observations", [])
    if len(observations) < 2:
        return None

    points = []
    for o in observations:
        block = o.get("imperial", {})
        rate = block.get("precipRate")
        if rate == None:
            rate = 0
        total = block.get("precipTotal")
        if total == None:
            total = 0
        points.append({
            "epoch": int(o.get("epoch", 0) or 0),
            "rate": float(rate) * scale,
            "total": float(total) * scale,
            "local": o.get("obsTimeLocal", "")
        })

    if len(points) < 2:
        return None

    storms = []
    cur = None
    last_wet_epoch = 0

    for p in points:
        if p["rate"] > 0:
            gap = 0
            if last_wet_epoch > 0:
                gap = (p["epoch"] - last_wet_epoch) // 60
            if cur == None or (last_wet_epoch > 0 and gap > gap_min):
                if cur != None:
                    storms.append(cur)
                cur = {
                    "start_epoch": p["epoch"],
                    "start_local": p["local"],
                    "end_epoch": p["epoch"],
                    "end_local": p["local"],
                    "peak": p["rate"],
                    "total_start": p["total"],
                    "total_end": p["total"]
                }
            else:
                cur["end_epoch"] = p["epoch"]
                cur["end_local"] = p["local"]
                if p["rate"] > cur["peak"]:
                    cur["peak"] = p["rate"]
                cur["total_end"] = p["total"]
            last_wet_epoch = p["epoch"]

    if cur != None:
        storms.append(cur)
    if len(storms) == 0:
        return None

    total_wet_min = 0
    for s in storms:
        d = (s["end_epoch"] - s["start_epoch"]) // 60
        if d > 0:
            total_wet_min = total_wet_min + d

    last = storms[len(storms) - 1]
    last_p = points[len(points) - 1]
    active = last_p["rate"] > 0 or (last_p["epoch"] - last["end_epoch"]) < 15 * 60

    storm_total = last["total_end"] - last["total_start"]
    if storm_total < 0:
        storm_total = last["total_end"]

    duration_min = (last["end_epoch"] - last["start_epoch"]) // 60
    if duration_min < 0:
        duration_min = 0

    return {
        "active": active,
        "start_local": format_storm_time(last["start_local"]),
        "end_local": format_storm_time(last["end_local"]),
        "duration_min": duration_min,
        "storm_total": storm_total,
        "peak_rate": last["peak"],
        "count_today": len(storms),
        "total_wet_min": total_wet_min
    }

def get_month_precip_max(station, apikey, unit_label, local_str):
    if not station or not apikey:
        return -1.0
    if not local_str or len(local_str) < 10:
        return -1.0

    year = local_str[0:4]
    month = local_str[5:7]
    day = local_str[8:10]
    if not year.isdigit() or not month.isdigit() or not day.isdigit():
        return -1.0

    start_date = year + month + "01"
    end_date = year + month + day
    units = "m" if unit_label == "C" else "e"
    key = "metric" if unit_label == "C" else "imperial"

    url = "https://api.weather.com/v2/pws/history/daily"
    params = {
        "stationId": station,
        "format": "json",
        "units": units,
        "startDate": start_date,
        "endDate": end_date,
        "apiKey": apikey,
        "numericPrecision": "decimal"
    }
    resp = http.get(url, params=params, ttl_seconds=3600)
    if resp["status_code"] != 200:
        return -1.0

    data = resp["json"]
    rows = data.get("observations", [])
    if len(rows) == 0:
        rows = data.get("summaries", [])

    max_p = -1.0
    for r in rows:
        block = r.get(key, {})
        p = block.get("precipTotal")
        if p == None:
            continue
        pf = float(p)
        if pf > max_p:
            max_p = pf
    return max_p

def sum_daily_max(observations, key):
    # Hourly rows carry the day's running total, so take each day's highest value
    days = {}
    for o in observations:
        d = str(o.get("obsTimeLocal", "") or "")[0:10]
        v = o.get(key, {}).get("precipTotal")
        if len(d) < 10 or v == None:
            continue
        f = float(v)
        if d not in days or f > days[d]:
            days[d] = f
    total = 0.0
    for d in days:
        total = total + days[d]
    return total

def get_week_history(station, apikey, units):
    return http.get(
        "https://api.weather.com/v2/pws/observations/hourly/7day",
        params={"stationId": station, "format": "json", "units": units, "apiKey": apikey},
        ttl_seconds=1800)

def get_month_history(station, apikey, units, local_str):
    ym = local_str[0:4] + local_str[5:7]
    return http.get(
        "https://api.weather.com/v2/pws/history/daily",
        params={"stationId": station, "format": "json", "units": units,
                "startDate": ym + "01", "endDate": local_str[0:4] + local_str[5:7] + local_str[8:10],
                "apiKey": apikey, "numericPrecision": "decimal"},
        ttl_seconds=3600)

def month_rows(data):
    rows = data.get("observations", [])
    if len(rows) == 0:
        rows = data.get("summaries", [])
    return rows

def get_rain_totals(station, apikey, unit_label, local_str):
    """Returns (7 day total, month total) in the display unit. -1.0 where unavailable."""
    week_rows, month, _ = get_rain_summary_rows(station, apikey, unit_label, local_str)
    key = "metric" if unit_label == "C" else "imperial"
    week = -1.0
    if len(week_rows) > 0:
        week = sum_daily_values(week_rows, key)
    return week, month

def pad2(n):
    return ("0" + str(n)) if n < 10 else str(n)

def ymd(y, m, d):
    return str(y) + pad2(m) + pad2(d)

def shift_days(y, m, d, delta):
    for i in range(delta if delta >= 0 else -delta):
        if delta >= 0:
            d = d + 1
            if d > days_in_month(y, m):
                d = 1
                m = m + 1
                if m > 12:
                    m = 1
                    y = y + 1
        else:
            d = d - 1
            if d < 1:
                m = m - 1
                if m < 1:
                    m = 12
                    y = y - 1
                d = days_in_month(y, m)
    return y, m, d

def daily_by_date(rows, key):
    days = {}
    for r in rows:
        d = str(r.get("obsTimeLocal", "") or "")[0:10]
        v = r.get(key, {}).get("precipTotal")
        if len(d) < 10 or v == None:
            continue
        f = float(v)
        if d not in days or f > days[d]:
            days[d] = f
    return days

def sum_daily_values(rows, key):
    days = daily_by_date(rows, key)
    total = 0.0
    for d in days:
        total = total + days[d]
    return total

def get_rain_summary_rows(station, apikey, unit_label, local_str):
    # One history/daily call covering min(month start, 6 days ago)..today (<= 31 days)
    units = "m" if unit_label == "C" else "e"
    key = "metric" if unit_label == "C" else "imperial"
    rows = []
    month = -1.0
    peak = -1.0
    if not (len(local_str) >= 10 and local_str[0:4].isdigit()
            and local_str[5:7].isdigit() and local_str[8:10].isdigit()):
        return rows, month, peak

    y = int(local_str[0:4])
    m = int(local_str[5:7])
    d = int(local_str[8:10])
    sy, sm, sd = shift_days(y, m, d, -6)
    month_start = ymd(y, m, 1)
    week_start = ymd(sy, sm, sd)
    start = month_start if month_start < week_start else week_start
    end = ymd(y, m, d)
    resp = http.get(
        "https://api.weather.com/v2/pws/history/daily",
        params={"stationId": station, "format": "json", "units": units,
                "startDate": start, "endDate": end,
                "apiKey": apikey, "numericPrecision": "decimal"},
        ttl_seconds=3600)
    if resp["status_code"] != 200:
        return rows, month, peak
    rows = month_rows(resp["json"])
    if len(rows) == 0:
        return rows, month, peak

    days = daily_by_date(rows, key)
    month_prefix = local_str[0:7]
    month = 0.0
    peak = 0.0
    any_month = False
    for day in days:
        if day[0:7] == month_prefix:
            any_month = True
            month = month + days[day]
            if days[day] > peak:
                peak = days[day]
    if not any_month:
        month = -1.0
        peak = -1.0
    return rows, month, peak

def rain_col(c, x0, x1, label, value, unit, color):
    c.text(label, centered(c, label, "5x7", x0, x1), 11, font="5x7", color="skyblue")
    uw = 0
    if unit:
        uw = c.text_width(unit, "4x5") + 2
    vw = c.text_width(value, "6x8")
    x = x0 + ((x1 - x0 + 1) - vw - uw) // 2
    if x < x0:
        x = x0
    c.text(value, x, 19, font="6x8", color=color)
    if unit:
        c.text(unit, x + vw + 2, 19, font="4x5", color="gray")


def days_in_month(year, month):
    if month == 2:
        leap = (year % 4 == 0 and year % 100 != 0) or (year % 400 == 0)
        return 29 if leap else 28
    if month == 4 or month == 6 or month == 9 or month == 11:
        return 30
    return 31

def ordinal_day(d):
    suffix = "TH"
    if d % 100 < 11 or d % 100 > 13:
        if d % 10 == 1:
            suffix = "ST"
        elif d % 10 == 2:
            suffix = "ND"
        elif d % 10 == 3:
            suffix = "RD"
    return str(d) + suffix

def month_peak_text(days, month, local_str, unit_label):
    if month < 0:
        return "--"
    if month <= 0:
        return "NONE"
    best_day = ""
    best = 0.0
    for day in sorted(days.keys()):
        if day[0:7] == local_str[0:7] and day[0:10] <= local_str[0:10]:
            if days[day] > best and day[8:10].isdigit():
                best = days[day]
                best_day = day
    if best_day == "":
        return "--"
    return ordinal_day(int(best_day[8:10])) + " - " + fmt_rain(best, unit_label)

def get_week_daily_series(rows, unit_label, local_str):
    # Last 7 calendar days, oldest first, from daily history rows
    key = "metric" if unit_label == "C" else "imperial"
    days = daily_by_date(rows, key)
    series = []
    if not (len(local_str) >= 10 and local_str[0:4].isdigit() and local_str[5:7].isdigit() and local_str[8:10].isdigit()):
        return series
    y = int(local_str[0:4])
    m = int(local_str[5:7])
    d = int(local_str[8:10])
    for back in range(6, -1, -1):
        sy, sm, sd = shift_days(y, m, d, -back)
        iso = str(sy) + "-" + pad2(sm) + "-" + pad2(sd)
        series.append(days.get(iso, 0.0))
    return series
def dry_rain_summaries(days, series, local_str, unit_label, rain_u):
    week = 0.0
    wet_days = 0
    week_max = 0.0
    for v in series:
        week = week + v
        if v > 0:
            wet_days = wet_days + 1
        if v > week_max:
            week_max = v

    y = int(local_str[0:4])
    m = int(local_str[5:7])
    d = int(local_str[8:10])
    count = d if d >= 7 else 7
    recent = []
    for i in range(count):
        iso = str(y) + "-" + pad2(m) + "-" + pad2(d)
        recent.append(days.get(iso, 0.0))
        y, m, d = shift_days(y, m, d, -1)

    last = -1
    for i in range(len(recent)):
        if recent[i] > 0:
            last = i
            break
    last_text = "NO RAIN YET"
    if last == 0:
        last_text = "LAST RAIN TODAY"
    elif last == 1:
        last_text = "LAST RAIN YESTERDAY"
    elif last >= 2:
        last_text = "LAST RAIN " + str(last) + "D AGO"

    # Today is still in progress and usually dry on this page, so a wet streak
    # that ran through yesterday remains the current streak until today is wet.
    start = 0
    if recent[0] <= 0 and len(recent) > 1 and recent[1] > 0:
        start = 1
    wet_streak = recent[start] > 0
    streak = 0
    for i in range(start, len(recent)):
        if (recent[i] > 0) != wet_streak:
            break
        streak = streak + 1
    streak_text = ("WET " if wet_streak else "DRY ") + str(streak) + (" DAY" if streak == 1 else " DAYS")

    wet_text = "DRY PAST 7 DAYS"
    if wet_days > 0:
        wet_text = str(wet_days) + " OF 7 DAYS WET"

    summaries = [
        wet_text,
        "MAX " + fmt_rain(week_max, unit_label) + " " + rain_u,
        last_text,
        streak_text,
    ]
    if week > 0:
        summaries.append("AVG " + fmt_rain(week / 7.0, unit_label) + " " + rain_u + "/DAY")
    return summaries

def dry_right_width(c, label, value, unit, lf, vf):
    n = c.text_width(label, lf) + 4 + c.text_width(value, vf)
    if unit:
        n = n + 3 + c.text_width(unit, vf)
    return n

def fit_dry_right(c, labels, values, units, avail):
    result = []
    for i in range(3):
        chosen = ["picopixel", "picopixel", 100]
        for mode in [
            ["4x5", "4x5", 0],
            ["4x5", "picopixel", 1],
            ["picopixel", "4x5", 1],
            ["picopixel", "picopixel", 2],
        ]:
            if dry_right_width(c, labels[i], values[i], units[i], mode[0], mode[1]) <= avail:
                chosen = mode
                break
        result.append(chosen)
    return result

def draw_dry_rain(c, station, apikey, unit_label, rain_u, local_str, now_unix):
    # All dry Rain data comes from this single daily history response.
    week_rows, month, month_peak = get_rain_summary_rows(station, apikey, unit_label, local_str)
    key = "metric" if unit_label == "C" else "imperial"
    days = daily_by_date(week_rows, key)
    series = []
    if len(days) > 0:
        series = get_week_daily_series(week_rows, unit_label, local_str)
    week = -1.0
    wet_days = 0
    if len(series) > 0:
        week = 0.0
        for v in series:
            week = week + v
            if v > 0:
                wet_days = wet_days + 1

    peak_value = month_peak_text(days, month, local_str, unit_label)
    labels = ["LAST 7 DAYS", "THIS MONTH", "PEAK DAY"]
    values = [
        fmt_rain(week, unit_label) if week >= 0 else "--",
        fmt_rain(month, unit_label) if month >= 0 else "--",
        peak_value,
    ]
    units = []
    for v in values:
        units.append("" if v == "--" or v == "NONE" else rain_u)

    summaries = ["NO 7D DATA"]
    left_col = "gray"
    if len(series) > 0:
        summaries = dry_rain_summaries(days, series, local_str, unit_label, rain_u)
        left_col = "skyblue" if wet_days > 0 else "cyan"
    seed = int(now_unix) // 900
    left_lbl = pick_line(summaries, seed)
    caption = "7D DAILY RAIN"

    # Safe zone x=10..181 (172 px). Fit the current summary and the right-hand list,
    # stepping down only strings that do not fit. Keep the right column balanced.
    # 2 blank pixels on each side of the 1 px divider = 5 px.
    best_score = 100000
    right_need = 96
    right_fonts = fit_dry_right(c, labels, values, units, right_need)
    for rw in range(84, 133):
        avail_left = 167 - rw
        cf_pen = 0
        if c.text_width(caption, "4x5") > avail_left:
            if c.text_width(caption, "picopixel") > avail_left:
                continue
            cf_pen = 10
        rf = fit_dry_right(c, labels, values, units, rw)
        score = cf_pen
        valid = True
        for r in rf:
            if r[2] >= 100:
                valid = False
            score = score + r[2] * 30
        if not valid:
            continue
        for summary in [left_lbl]:
            if c.text_width(summary, "4x5") > avail_left:
                if c.text_width(summary, "picopixel") > avail_left:
                    valid = False
                else:
                    score = score + 6
        if not valid:
            continue
        # Prefer a reasonably wide sparkline and avoid overly large gaps on the right.
        if avail_left < 58:
            score = score + (58 - avail_left)
        if score < best_score:
            best_score = score
            right_need = rw
            right_fonts = rf

    if best_score == 100000:
        right_need = 100
        right_fonts = fit_dry_right(c, labels, values, units, right_need)

    right_x = 182 - right_need
    split_x = right_x - 3

    c.rect(10, 0, 181, 7, fill="#0055FF")
    c.text_center("NO RAIN TODAY", 1, font="5x7", color="white")

    left_x = 10
    left_end = split_x - 3
    left_w = left_end - left_x + 1

    lf = "4x5"
    if c.text_width(left_lbl, lf) > left_w:
        lf = "picopixel"
    c.text(left_lbl, left_x, 9, font=lf, color=left_col)

    cf = "4x5"
    if c.text_width(caption, cf) > left_w:
        cf = "picopixel"
    c.text(caption, left_x, 16, font=cf, color="#B0B0B0")

    if len(series) > 0:
        c.sparkline(series, left_x, 23, left_w, 8, color="skyblue" if wet_days > 0 else "#4A78B5")
    else:
        c.line(left_x, 30, left_end, 30, "#2A4A7A")

    c.line(split_x, 10, split_x, 30, "#1F3A66")

    # Right: aligned labels on the left, values and units aligned on the right.
    for i in range(3):
        y = 9 + i * 8
        rlf = right_fonts[i][0]
        rvf = right_fonts[i][1]
        c.text(labels[i], right_x, y, font=rlf, color="skyblue")
        val = values[i]
        vw = c.text_width(val, rvf)
        if units[i]:
            uw = c.text_width(units[i], rvf)
            unit_x = 182 - uw
            c.text(val, unit_x - 3 - vw, y, font=rvf, color="white")
            c.text(units[i], unit_x, y, font=rvf, color="#B0B0B0")
        else:
            c.text(val, 182 - vw, y, font=rvf, color="gray" if val == "--" else "white")

def rain_header_clock(storm, rate, today, is_month_high):
    # Clock-time storm summary (never relative minutes)
    if today <= 0 and rate <= 0:
        return "NO RAIN TODAY"
    if storm == None:
        return "RAINING NOW" if rate > 0 else "RAIN TODAY"

    active = storm["active"]
    count = storm["count_today"]
    start = storm.get("start_local", "") or ""
    end = storm.get("end_local", "") or ""

    if active and rate > 0:
        if start and count > 1:
            return "STORM " + str(count) + " SINCE " + start
        if start:
            return "RAIN SINCE " + start
        return "RAINING NOW"

    if is_month_high:
        if end:
            return "MONTH HIGH - ENDED " + end
        return "WETTEST DAY THIS MONTH"
    if start and end:
        return "STORM " + start + " - " + end
    if end:
        return "STORM ENDED " + end
    if start:
        return "RAIN AT " + start
    return "RAIN TODAY"

# =============================================================================
# Rain page
# =============================================================================

def _render_rain(c, ctx):
    station, apikey = get_creds(ctx)
    api_units, unit_label, data_key, _, rain_u = get_unit_config(ctx)

    obs, err = get_obs(ctx, api_units)
    c.fill("black")

    if not obs:
        draw_problem(c, err)
        return

    obs_data = obs.get(data_key, {})
    pt = obs_data.get("precipTotal")
    pr = obs_data.get("precipRate")
    today = float(pt) if pt != None else 0.0
    rate = float(pr) if pr != None else 0.0
    local_str = obs.get("obsTimeLocal", "") or ""

    if today <= 0.0 and rate <= 0.0:
        draw_dry_rain(c, station, apikey, unit_label, rain_u, local_str, ctx.now.unix)
        return

    storm = get_storm_events(station, apikey, unit_label)

    month_max = get_month_precip_max(station, apikey, unit_label, local_str)
    is_month_high = False
    min_record = 12.7 if unit_label == "C" else 0.50
    if month_max >= 0 and today >= month_max and today >= min_record:
        is_month_high = True

    hist_resp = get_week_history(station, apikey, api_units)

    rate_list = [0]
    total_list = [0]
    if hist_resp["status_code"] == 200:
        observations = hist_resp["json"].get("observations", [])
        recent12 = observations[-12:] if len(observations) >= 12 else observations
        total_list = []
        for o in recent12:
            v = o.get(data_key, {}).get("precipTotal")
            total_list.append(float(v) if v != None else 0.0)
        recent6 = observations[-6:] if len(observations) >= 6 else observations
        rate_list = []
        for o in recent6:
            v = o.get(data_key, {}).get("precipRate")
            rate_list.append(float(v) if v != None else 0.0)
    if len(total_list) == 0:
        total_list = [0]
    if len(rate_list) == 0:
        rate_list = [0]

    status_text, status_color = get_rain_status(rate, unit_label)

    header_text = rain_header_clock(storm, rate, today, is_month_high).upper()
    for i in range(40):
        if len(header_text) > 4 and c.text_width(header_text, "4x5") > 168:
            header_text = header_text[:-1]

    # Safe zone header x=10..181
    c.rect(10, 0, 181, 7, fill="#0055FF")
    c.text(header_text, centered(c, header_text, "4x5", 10, 181), 1, font="4x5", color="white")

    t = today / 25.4 if unit_label == "C" else today
    if t >= 5.0:
        today_color = "red"
    elif t >= 2.0:
        today_color = "orange"
    elif t >= 1.0:
        today_color = "amber"
    elif t > 0:
        today_color = "puregreen"
    else:
        today_color = "white"

    storm_val = 0.0
    if storm != None:
        storm_val = storm["storm_total"]
        if storm_val < 0:
            storm_val = 0.0
    st = storm_val / 25.4 if unit_label == "C" else storm_val
    if st >= 2.0:
        storm_color = "red"
    elif st >= 1.0:
        storm_color = "orange"
    elif st >= 0.25:
        storm_color = "amber"
    elif st > 0:
        storm_color = "puregreen"
    else:
        storm_color = "white"

    # ---- Left Hero Zone (x=10..96): Rate if raining, else Today's Total ----
    if rate > 0.0:
        hero_str = fmt2(rate)
        hero_col = status_color
        hero_unit = rain_u + "/HR"
        hero_sub = status_text.upper()
    else:
        hero_str = fmt2(today)
        hero_col = today_color
        hero_unit = rain_u
        hero_sub = "TODAY"

    hero_f = fit_hero_font(c, hero_str, 60, ["16x20", "10x16", "7x14", "6x8"])
    hy = 9 if hero_f == "16x20" else (10 if hero_f == "10x16" else 11)
    c.text(hero_str, 11, hy, font=hero_f, color=hero_col)
    ux = 11 + c.text_width(hero_str, hero_f) + 2
    if ux + c.text_width(hero_unit, "4x5") <= 96:
        c.text(hero_unit, ux, 11, font="4x5", color="gray")
    if ux + c.text_width(hero_sub, "4x5") <= 96:
        c.text(hero_sub, ux, 19, font="4x5", color=hero_col)
    elif hero_f != "16x20":
        c.text(hero_sub, 11, 26, font="4x5", color=hero_col)

    # ---- Right Zone: Secondary stats + Sparkline (x=100..181) ----
    c.line(98, 9, 98, 30, "#0055FF")
    if rate > 0.0:
        row1_lbl = "TODAY"
        row1_val = fmt2(today) + " " + rain_u
        row1_col = today_color
        row2_lbl = "STORM"
        row2_val = fmt2(storm_val) + " " + rain_u
        row2_col = storm_color
        spark_data = rate_list
    else:
        row1_lbl = "STORM"
        row1_val = fmt2(storm_val) + " " + rain_u
        row1_col = storm_color
        row2_lbl = "RATE"
        row2_val = fmt2(rate) + " " + rain_u
        row2_col = status_color
        spark_data = total_list

    c.text(row1_lbl, 101, 10, font="4x5", color="skyblue")
    c.text(row1_val, 180 - c.text_width(row1_val, "4x5"), 10, font="4x5", color=row1_col)
    c.text(row2_lbl, 101, 17, font="4x5", color="skyblue")
    c.text(row2_val, 180 - c.text_width(row2_val, "4x5"), 17, font="4x5", color=row2_col)
    c.sparkline(spark_data, 101, 24, 80, 6, color="skyblue")

# =============================================================================
# NWS alerts
# =============================================================================

def get_alert_style(event, severity):
    event = (event or "").upper()
    sev = (severity or "").upper()

    # (main_color, dark_color, icon)
    if "TORNADO WARNING" in event:
        return "#FF0000", "#8B0000", "tornado.png"
    if "SEVERE THUNDERSTORM WARNING" in event:
        return "#FFA500", "#CC7000", "code-yellow-thunderstorm.png"
    if "FLASH FLOOD WARNING" in event or "FLASH FLOOD STATEMENT" in event:
        return "#FF4444", "#8B0000", "water-alert.png"
    if "TORNADO WATCH" in event:
        return "#FFFF00", "#CCAA00", "tornado.png"
    if "SEVERE THUNDERSTORM WATCH" in event:
        return "#DB7093", "#8B3A5C", "code-yellow.png"
    if "FLASH FLOOD WATCH" in event or "FLOOD WATCH" in event:
        return "#3CCB7F", "#145A32", "water-alert.png"
    if "WINTER STORM WARNING" in event:
        return "#FF69B4", "#C71585", "snowflake.png"
    if "BLIZZARD WARNING" in event:
        return "#FF4500", "#B22222", "wind-snow.png"
    if "ICE STORM WARNING" in event:
        return "#DA70D6", "#8B008B", "nws.png"
    if "WINTER WEATHER ADVISORY" in event:
        return "#7B68EE", "#483D8B", "snowflake.png"
    if "EXCESSIVE HEAT WARNING" in event or "EXTREME HEAT WARNING" in event:
        return "#FF69B4", "#C71585", "fire-alert.png"
    if "HEAT ADVISORY" in event:
        return "#FF7F50", "#CC5500", "thermometer-alert.png"
    if "RED FLAG WARNING" in event:
        return "#FF1493", "#8B0A50", "code-red.png"
    if "FLOOD WARNING" in event:
        return "#00FF00", "#008B00", "water-alert.png"
    if "HURRICANE WARNING" in event or "TYPHOON WARNING" in event:
        return "#DC143C", "#8B0000", "hurricane.png"
    if "TROPICAL STORM WARNING" in event:
        return "#FF6666", "#B22222", "hurricane.png"
    if "SEVERE WEATHER STATEMENT" in event:
        return "#00FFFF", "#008B8B", "lightning-bolt-extreme.png"
    if "SPECIAL WEATHER STATEMENT" in event or "MARINE WEATHER STATEMENT" in event:
        return "#FFE4B5", "#FFDAB9", "thunderstorms-overcast.png"
    if "DENSE FOG ADVISORY" in event:
        return "#A0A8B0", "#708090", "fog.png"
    if "WIND ADVISORY" in event or "LAKE WIND ADVISORY" in event:
        return "#FFD700", "#DAA520", "wind-black.png"
    if "HIGH WIND WARNING" in event:
        return "#DAA520", "#B8860B", "wind.png"
    if "FLOOD ADVISORY" in event:
        return "#00FF7F", "#00994C", "water-alert.png"
    if "BEACH HAZARDS STATEMENT" in event:
        return "#40E0D0", "#1998A8", "water-tide-high.png"
    if "AIR QUALITY ALERT" in event:
        return "#808080", "#545454", "pollen-alert.png"

    # Fallback by severity
    if sev == "EXTREME":
        return "#FF0000", "#8B0000", "nws.png"
    if sev == "SEVERE":
        return "#FFA500", "#CC7000", "nws.png"
    if sev == "MODERATE":
        return "#FFFF00", "#CCAA00", "nws.png"
    if sev == "MINOR":
        return "#7B68EE", "#483D8B", "nws.png"

    return "white", "gray", "nws.png"

def severity_rank(severity):
    sev = (severity or "").upper()
    if sev == "EXTREME":
        return 0
    if sev == "SEVERE":
        return 1
    if sev == "MODERATE":
        return 2
    if sev == "MINOR":
        return 3
    return 4

def format_expires(expires_str):
    # expires looks like "2026-08-02T16:53:00-05:00"
    if not expires_str or len(expires_str) < 16:
        return ""

    hour_str = expires_str[11:13]
    minute = expires_str[14:16]

    if not hour_str.isdigit():
        return ""

    hour = int(hour_str)
    ampm = "AM"

    if hour >= 12:
        ampm = "PM"
        if hour > 12:
            hour = hour - 12
    if hour == 0:
        hour = 12

    return "UNTIL " + str(hour) + ":" + minute + " " + ampm

def format_expires_short(expires_str):
    # "2026-08-04T05:15:00-05:00" -> "8/4 5:15AM"
    if not expires_str or len(expires_str) < 16:
        return ""

    month_str = expires_str[5:7]
    day_str = expires_str[8:10]
    hour_str = expires_str[11:13]
    minute = expires_str[14:16]

    if not hour_str.isdigit():
        return ""

    month = int(month_str)
    day = int(day_str)
    hour = int(hour_str)

    ampm = "AM"
    if hour >= 12:
        ampm = "PM"
        if hour > 12:
            hour = hour - 12
    if hour == 0:
        hour = 12

    return str(month) + "/" + str(day) + " " + str(hour) + ":" + minute + ampm

def clean_alert_text(s):
    if not s:
        return ""
    s = s.replace("*", " ")
    s = s.replace("\n", " ")
    s = s.replace("\r", " ")
    s = s.replace("\t", " ")
    s = s.replace("  ", " ")
    s = s.replace("  ", " ")
    s = s.replace("  ", " ")
    return s.strip().upper()

def truncate_words(s, max_len):
    if not s:
        return ""
    if len(s) <= max_len:
        return s
    cut = s[:max_len]
    sp = cut.rfind(" ")
    if sp >= 12:
        return cut[:sp]
    return cut

def extract_what(description):
    if not description:
        return ""

    text = description
    upper = text.upper()

    # Most NWS warnings put the useful text under WHAT...; some use IMPACTS...
    start = -1
    offset = 0
    for key in ["WHAT...", "IMPACTS...", "IMPACT..."]:
        p = upper.find(key)
        if p >= 0:
            start = p
            offset = len(key)
            break

    if start >= 0:
        chunk = text[start + offset:]
        chunk_upper = chunk.upper()
        end = len(chunk)

        # Slice off the trailing sections
        for m in ["WHERE...", "WHEN...", "IMPACTS...", "LOCATIONS IMPACTED INCLUDE...",
                  "AFFECTED AREA...", "ADDITIONAL DETAILS...", "PRECAUTIONARY/PREPAREDNESS ACTIONS..."]:
            p = chunk_upper.find(m)
            if p >= 0 and p < end:
                end = p
        chunk = chunk[:end]
        return truncate_words(clean_alert_text(chunk), 100)

    # Fallback: the first line of the text
    first = text
    nl = text.find("\n")
    if nl >= 0:
        first = text[:nl]
    return truncate_words(clean_alert_text(first), 100)

def get_nws_alerts(lat, lon):
    if lat == None or lon == None:
        return None

    url = "https://api.weather.gov/alerts/active"
    params = {
        "point": str(lat) + "," + str(lon)
    }
    headers = {
        "User-Agent": "(GlancePWS, https://github.com/SlaterDen/pwswu)",
        "Accept": "application/geo+json"
    }

    resp = http.get(url, params=params, headers=headers, ttl_seconds=300)

    if resp["status_code"] != 200:
        return None

    features = resp["json"].get("features", [])
    alerts = []

    for f in features:
        props = f.get("properties", {})
        event = props.get("event", "ALERT")
        severity = props.get("severity", "Unknown")
        headline = props.get("headline", "")
        expires = props.get("expires", "") or props.get("ends", "")
        description = props.get("description", "") or ""
        hazard = extract_what(description)

        # Office name (e.g. "NWS Norman OK" -> "NORMAN")
        sender = props.get("senderName", "") or ""
        office = ""
        if sender:
            office = sender.replace("NWS ", "").replace("Nws ", "")
            parts = office.split(" ")
            if len(parts) > 0:
                office = parts[0].upper()[:10]

        main_c, dark_c, icon = get_alert_style(event, severity)

        alerts.append({
            "event": event,
            "severity": severity,
            "headline": headline,
            "expires": expires,
            "expires_text": format_expires(expires),
            "expires_short": format_expires_short(expires),
            "hazard": hazard,
            "color": main_c,
            "dark": dark_c,
            "icon": icon,
            "rank": severity_rank(severity),
            "office": office})

    # Sort highest severity first
    n = len(alerts)
    for i in range(n):
        for j in range(n - 1):
            if alerts[j]["rank"] > alerts[j + 1]["rank"]:
                tmp = alerts[j]
                alerts[j] = alerts[j + 1]
                alerts[j + 1] = tmp

    if len(alerts) > 3:
        return [alerts[0], alerts[1], alerts[2]]
    return alerts

def get_nws_office(lat, lon):
    if lat == None or lon == None:
        return ""

    url = "https://api.weather.gov/points/" + str(lat) + "," + str(lon)
    headers = {
        "User-Agent": "(GlancePWS, https://github.com/SlaterDen/pwswu)",
        "Accept": "application/geo+json"
    }

    resp = http.get(url, headers=headers, ttl_seconds=86400)
    if resp["status_code"] != 200:
        return ""

    props = resp["json"].get("properties", {})

    # 1) City from relativeLocation
    city = ""
    rel = props.get("relativeLocation", {})
    if rel:
        rel_props = rel.get("properties", {})
        city = rel_props.get("city", "") or ""
    if city:
        return city.upper()[:12]

    # 2) Fallback: 3-letter CWA office id (e.g. OUN)
    cwa = props.get("cwa", "") or ""
    if cwa:
        return cwa.upper()[:12]

    return ""


def _render_alerts(c, ctx):
    c.fill("black")

    # Alerts only need the station location; reuse the current observation in the chosen units
    api_units, _, _, _, _ = get_unit_config(ctx)
    obs, err = get_obs(ctx, api_units)
    if not obs:
        draw_problem(c, err)
        return

    lat = obs.get("lat")
    lon = obs.get("lon")
    alert_list = get_nws_alerts(lat, lon)
    if alert_list == None:
        draw_problem(c, "NWS")
        return

    # ---------- No active alerts (safe zone x=10..181) ----------
    if len(alert_list) == 0:
        office = get_nws_office(lat, lon)
        c.round_rect(38, 1, 181, 30, 5, fill="green")
        c.round_rect(38, 1, 181, 30, 5, outline="puregreen")
        c.image("nws.png", 10, 2, w=26, h=24)
        c.text("THIS STATION IS ALL CLEAR", 42, 4, font="4x5", color="black")
        if office:
            line2 = "NO ACTIVE ALERT FROM THE NWS IN " + office
        else:
            line2 = "NO ACTIVE ALERTS"
        c.text_wrapped(line2, 42, 13, 135, font="4x5", color="black")
        return

    # A Tornado / Severe T-Storm WARNING takes over the page, even when other alerts are active
    priority = None
    for a in alert_list:
        ev = (a.get("event") or "").upper()
        if "TORNADO WARNING" in ev:
            priority = a
            break
    if priority == None:
        for a in alert_list:
            ev = (a.get("event") or "").upper()
            if "SEVERE THUNDERSTORM WARNING" in ev:
                priority = a
                break

    if priority != None:
        alert_list = [priority]

    # ---------- SINGLE ALERT layout (safe zone x=10..181) ----------
    if len(alert_list) == 1:
        a = alert_list[0]
        event_name = a["event"].upper()[:23]
        fill_c = a["color"]
        edge_c = a["dark"]

        c.round_rect(10, 0, 181, 31, 0, fill=fill_c)
        c.round_rect(10, 0, 181, 31, 0, outline=edge_c)
        c.image(a["icon"], 155, 5, w=24, h=22)

        text_color = "black"
        if fill_c in ["#FF0000", "#8B0000", "#8B008B", "#C71585", "#DC143C", "#B22222", "#4B0082", "#FF4500"]:
            text_color = "white"

        # Line 1 - event name
        c.text(event_name, 13, 2, font="5x7", color=text_color)

        # Line 2 - UNTIL 4:53 PM - NORMAN
        line2 = ""
        if a["expires_text"]:
            line2 = a["expires_text"]
        if a["office"]:
            if line2:
                line2 = line2 + " - " + a["office"]
            else:
                line2 = "NWS " + a["office"]
        if len(line2) > 27:
            line2 = line2[:27]
        if line2:
            c.text(line2, 13, 11, font="4x5", color=text_color)

        # Line 3 - hazard with word wrap
        if a["hazard"]:
            c.text_wrapped(a["hazard"], 13, 18, 140, font="picopixel", color=text_color)
        return

    # ---------- MULTIPLE ALERTS layout (up to 3, safe zone x=10..181) ----------
    top = alert_list[0]
    header_color = top["color"]
    header_text_color = "black"
    if header_color in ["#FF0000", "#8B0000", "#8B008B", "#C71585", "#DC143C", "#B22222", "#4B0082"]:
        header_text_color = "white"

    c.rect(10, 0, 181, 6, fill=header_color)

    office = get_nws_office(lat, lon)
    if not office:
        office = top["office"]

    count = len(alert_list)
    if office:
        title = str(count) + " ACTIVE ALERTS IN " + office
    else:
        title = str(count) + " ACTIVE ALERTS FROM THE NWS"
    if len(title) > 34:
        title = title[:34]

    c.text_center(title, 1, font="4x5", color=header_text_color)

    y = 8
    idx = 1
    for a in alert_list:
        line = str(idx) + " " + a["event"].upper()

        # Right side: 8/4 5:15AM, right-aligned inside safe zone
        exp = a.get("expires_short", "")
        if not exp and a["expires_text"]:
            exp = a["expires_text"].replace("UNTIL ", "")
        exp_x = 180
        if exp:
            exp_x = 180 - c.text_width(exp, "4x5")
            c.text(exp, exp_x, y, font="4x5", color="gray")

        # Trim the event name until it clears the time by 4 px
        for i in range(40):
            if len(line) > 3 and 12 + c.text_width(line, "4x5") > exp_x - 4:
                line = line[:-1]
        c.text(line, 12, y, font="4x5", color=a["color"])

        y = y + 8
        idx = idx + 1

# =============================================================================
# Page Order Logic (3 active pages out of [main, wind, rain, alerts])
# =============================================================================

def resolve_page_order(ctx):
    pref = str(ctx.inputs.get("pageorder", "Dynamic") or "Dynamic").strip().lower()
    if pref == "current condition, winds, and rain":
        return ["main", "wind", "rain"]
    if pref == "current condition, rain, and winds":
        return ["main", "rain", "wind"]
    if pref == "current condition, rain, and alerts":
        return ["main", "rain", "alerts"]
    if pref == "current condition, winds, and alerts":
        return ["main", "wind", "alerts"]

    # Dynamic: Current Condition always first.
    #   Slot 2: rain if precip is active, else wind
    #   Slot 3: alerts if any NWS alerts are active, else rain if slot 2 is wind,
    #           else wind
    api_units, unit_label, data_key, wind_u, _ = get_unit_config(ctx)
    obs, _ = get_obs(ctx, api_units)
    if not obs:
        return ["main", "wind", "rain"]

    nws_list = get_nws_alerts(obs.get("lat"), obs.get("lon"))
    has_alerts = nws_list != None and len(nws_list) > 0

    obs_data = obs.get(data_key, {})
    pr = obs_data.get("precipRate")
    rate = float(pr) if pr != None else 0.0

    active_precip = rate > 0.0
    if not active_precip:
        # Active storm: rain fell within the last ~15 minutes (same rule as get_storm_events)
        station, apikey = get_creds(ctx)
        storm = get_storm_events(station, apikey, unit_label)
        if storm != None and storm.get("active", False):
            active_precip = True

    if active_precip:
        slot2 = "rain"
    else:
        slot2 = "wind"

    if has_alerts:
        slot3 = "alerts"
    elif slot2 == "wind":
        slot3 = "rain"
    else:
        slot3 = "wind"

    return ["main", slot2, slot3]

def _dispatch_page(c, ctx, page_name):
    if page_name == "main":
        _render_main(c, ctx)
    elif page_name == "wind":
        _render_wind(c, ctx)
    elif page_name == "rain":
        _render_rain(c, ctx)
    elif page_name == "alerts":
        _render_alerts(c, ctx)

# Manifest pages: [currentcondition, page2, page3]
def currentcondition(c, ctx):
    _render_main(c, ctx)

def page2(c, ctx):
    order = resolve_page_order(ctx)
    _dispatch_page(c, ctx, order[1])

def page3(c, ctx):
    order = resolve_page_order(ctx)
    _dispatch_page(c, ctx, order[2])
