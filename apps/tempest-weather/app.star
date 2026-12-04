# Tempest Weather (192x32)
#
# Live conditions from the user's own WeatherFlow Tempest station, via
# WeatherFlow's free-for-owners REST API (swd.weatherflow.com). Requires a
# personal access token from tempestwx.com > Settings > Data Authorizations.
#
# The plain-text sibling to tempest-wx-graphic: eight pages of readings in a
# label / value grid under a colored page tab - now (temp, feels, humidity,
# wind), air (pressure, 3-hour change, trend, dew point, humidity, comfort),
# wind (speed, direction, gusts, breeze, the next 12 hours' peak gust), rain
# (today, last hour, yesterday, rain time, chance, next likely rain),
# lightning (status, strike counts, last strike and distance, storm chance),
# sun (UV, solar, brightness, sunrise, sunset, daylight), the next 6 hours and
# 5 days.
#
# WeatherFlow quirks handled below: /observations/station returns pressure
# in hPa, wind lull/gust in m/s, strike distance in km and every precip total
# in mm whatever units_* asks for, so those are converted here; yesterday's
# rain prefers precip_accum_local_yesterday_final. The 3-hour pressure change
# diffs against the device-level history (index 6 = station pressure, hPa).

CARDINAL_NAMES = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
WEEKDAY_NAMES = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]

SUN_BITMAP = [
    [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0],
    [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0],
    [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0],
]

CLOUD_BITMAP = [
    [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0],
    [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0],
]

MINI_SUN_BITMAP = [
    [0, 0, 1, 1, 1, 1, 1, 0, 0],
    [0, 1, 1, 1, 1, 1, 1, 1, 0],
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 0, 1, 1, 1, 1, 1, 0, 0],
]

MINI_CLOUD_BITMAP = [
    [0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
]

# ---------- small input helper ----------
# An unset/cleared input can come back as None even with a fallback given to
# ctx.inputs.get(), so coerce before using it (see apps/local-aqi, apps/stocks, etc).

def _s(ctx, key, fallback):
    v = ctx.inputs.get(key, fallback)
    if v == None:
        return fallback
    return v

def _n(ctx, key, fallback):
    v = ctx.inputs.get(key, fallback)
    if v == None:
        return fallback
    return float(v)

# ---------- pure-math / formatting helpers (no round(), no while) ----------

def compass_index(deg):
    return int((deg + 11.25) // 22.5) % 16

def round_int(x):
    if x >= 0:
        return int(x + 0.5)
    else:
        return int(x - 0.5)

def pad_int(n, width):
    s = str(n)
    sign = ""
    if s[0] == "-":
        sign = "-"
        s = s[1:]
    for i in range(width):
        if len(s) >= width:
            break
        s = "0" + s
    return sign + s

def format1(value):
    neg = value < 0
    v = -value if neg else value
    tenths = round_int(v * 10)
    whole = tenths // 10
    frac = tenths % 10
    s = str(whole) + "." + str(frac)
    if neg and (whole != 0 or frac != 0):
        s = "-" + s
    return s

def format2(value):
    # Strip the sign first, like format1/format4 - floor-division of a
    # negative int splits (whole, frac) wrong (e.g. -136 // 1000 == -1, not
    # 0), which silently corrupted every negative reading this formatted.
    neg = value < 0
    v = -value if neg else value
    cents = round_int(v * 100)
    whole = cents // 100
    frac = cents % 100
    s = str(whole) + "." + pad_int(frac, 2)
    if neg and (whole != 0 or frac != 0):
        s = "-" + s
    return s

def format3(value):
    neg = value < 0
    v = -value if neg else value
    thousandths = round_int(v * 1000)
    whole = thousandths // 1000
    frac = thousandths % 1000
    s = str(whole) + "." + pad_int(frac, 3)
    if neg and (whole != 0 or frac != 0):
        s = "-" + s
    return s

def format4(value):
    # Used for signed lat/lon - unlike format2/format3, must not rely on
    # floor-division of a negative int (e.g. -751234 // 10000 == -76, not
    # -75), so it strips the sign first like format1 does.
    neg = value < 0
    v = -value if neg else value
    tenthousandths = round_int(v * 10000)
    whole = tenthousandths // 10000
    frac = tenthousandths % 10000
    s = str(whole) + "." + pad_int(frac, 4)
    if neg and (whole != 0 or frac != 0):
        s = "-" + s
    return s

def c_to_f(celsius):
    return celsius * 1.8 + 32.0

def mm_to_in(mm):
    return mm / 25.4

def hpa_to_inhg(hpa):
    return hpa * 0.0295299830714

def km_to_mi(km):
    return km * 0.621371

def mps_to_mph(mps):
    return mps * 2.23693629

# Reduces a raw station-pressure reading to sea level using the station's
# elevation and current temperature (NWS/hypsometric approximation - the
# same method WeatherFlow's own sea_level_pressure field is believed to use,
# but computed here from a user-supplied elevation instead of WeatherFlow's
# on-file value, in case that's wrong).
def sea_level_pressure(station_inhg, elevation_ft, temp_c):
    elevation_m = elevation_ft * 0.3048
    ratio = 1.0 - (0.0065 * elevation_m) / (temp_c + 0.0065 * elevation_m + 273.15)
    return station_inhg / math.pow(ratio, 5.257)

def date_from_iso(iso_time):
    return (int(iso_time[0:4]), int(iso_time[5:7]), int(iso_time[8:10]))

def days_from_civil(y, m, d):
    # Howard Hinnant's civil-date -> days-since-epoch (1970-01-01).
    yy = (y - 1) if m <= 2 else y
    era = (yy // 400) if yy >= 0 else ((yy - 399) // 400)
    yoe = yy - era * 400
    mm = (m + 9) if m <= 2 else (m - 3)
    doy = (153 * mm + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def clamp(v, lo, hi):
    if v < lo:
        return lo
    if v > hi:
        return hi
    return v

def civil_from_days(z):
    # Howard Hinnant's days-since-epoch -> civil-date, the inverse of
    # days_from_civil() above.
    z = z + 719468
    era = (z if z >= 0 else z - 146096) // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = (mp + 3) if mp < 10 else (mp - 9)
    if m <= 2:
        y = y + 1
    return y, m, d

def day_of_year(y, m, d):
    return days_from_civil(y, m, d) - days_from_civil(y, 1, 1) + 1

def sun_arc_brightness(lat, lon, yday, off_hours, local_hour):
    # Sunrise-equation solar elevation approximation (same formula
    # apps/world-clock uses for its own sunrise/sunset display) - returns
    # 0 outside daylight hours, ramping smoothly up to 1 at solar noon via
    # a half-sine arc across the daylight span.
    decl = 23.45 * math.sin(math.radians(360.0 / 365.0 * (yday - 81)))
    cosw = clamp(-math.tan(math.radians(lat)) * math.tan(math.radians(decl)), -1.0, 1.0)
    w = math.degrees(math.acos(cosw)) / 15.0
    noon = 12.0 - lon / 15.0 + off_hours
    sunrise = noon - w
    sunset = noon + w
    if local_hour < sunrise or local_hour > sunset or sunset <= sunrise:
        return 0.0
    t = (local_hour - sunrise) / (sunset - sunrise)
    return clamp(math.sin(math.pi * t), 0.0, 1.0)

def header_colors(station, epoch):
    tz_offset_min = station["tz_offset_min"]
    local_epoch = epoch + tz_offset_min * 60
    secs_of_day = local_epoch % 86400
    days = (local_epoch - secs_of_day) // 86400
    local_hour = secs_of_day / 3600.0
    y, m, d = civil_from_days(days)
    yday = day_of_year(y, m, d)
    brightness = sun_arc_brightness(station["lat"], station["lon"], yday, tz_offset_min / 60.0, local_hour)
    level = round_int(brightness * 255)
    bg_color = rgb_to_hex(level, level, 0)
    text_color = "black" if brightness > 0.5 else "white"
    return bg_color, text_color

def fit_font(c, text, options, maxw):
    # Picks the largest font that fits, so a wide value (e.g. a negative or
    # 3-digit temp) never runs into a neighboring fixed-position element.
    for f in options:
        if c.text_width(text, f) <= maxw:
            return f
    return options[len(options) - 1]

def epoch_to_local_hhmm(epoch, tz_offset_min):
    local_epoch = epoch + tz_offset_min * 60
    secs_of_day = local_epoch % 86400
    hour24 = secs_of_day // 3600
    minute = (secs_of_day % 3600) // 60
    ampm = "AM" if hour24 < 12 else "PM"
    hour12 = hour24 % 12
    if hour12 == 0:
        hour12 = 12
    return str(hour12) + ":" + pad_int(minute, 2) + " " + ampm

def tempest_icon_to_cond(icon):
    if icon == None:
        return "Clouds"
    if "thunderstorm" in icon:
        return "Thunderstorm"
    if "sleet" in icon:
        return "Sleet"
    if "snow" in icon:
        return "Snow"
    if "rain" in icon:
        return "Rain"
    if "fog" in icon:
        return "Fog"
    if "windy" in icon:
        return "Windy"
    if "partly-cloudy" in icon:
        if "night" in icon:
            return "PartlyCloudyNight"
        return "PartlyCloudy"
    if "clear" in icon:
        if "night" in icon:
            return "ClearNight"
        return "Clear"
    return "Clouds"

# ---------- DEMO sample data ----------
# Typing the literal token DEMO swaps every fetch for these canned responses
# (a muggy July afternoon with a storm on top of the station), so catalog
# previews show the real layout instead of the setup message. A panel with
# no token still gets "SET API TOKEN"; DEMO only fires if typed on purpose.

DEMO_TOKEN = "DEMO"

def is_demo_token(token):
    return str(token).strip().upper() == DEMO_TOKEN

DEMO_STATION = {"token": DEMO_TOKEN, "station_id": 0, "device_id": 0, "name": "PINE HOLLOW", "lat": 38.0, "lon": -84.5, "tz_offset_min": -240}

DEMO_OBSERVATION = {"status_code": 200, "json": {"obs": [{"timestamp": 1784143200, "air_temperature": 29.0, "feels_like": 30.9, "relative_humidity": 62, "dew_point": 20.6, "wet_bulb_temperature": 23.2, "station_pressure": 1012.0, "sea_level_pressure": 1012.9, "pressure_trend": "falling", "wind_lull": 2.1, "precip": 0.12, "precip_accum_local_day": 4.8, "precip_accum_last_1hr": 3.0, "precip_accum_local_yesterday_final": 12.4, "precip_minutes_local_day": 47, "lightning_strike_count_last_1hr": 47, "lightning_strike_count_last_3hr": 132, "lightning_strike_last_epoch": 1784142780, "lightning_strike_last_distance": 11, "uv": 6.2, "solar_radiation": 742, "brightness": 59000}]}}

DEMO_BETTER_FORECAST = {"status_code": 200, "json": {"current_conditions": {"air_temperature": 29.0, "feels_like": 30.9, "relative_humidity": 62, "dew_point": 20.6, "icon": "thunderstorm", "wind_avg": 9, "wind_direction": 200, "wind_gust": 17, "pressure_trend": "falling", "uv": 6.2}, "forecast": {"hourly": [{"time": 1784145600, "local_hour": 16, "air_temperature": 28.3, "conditions": "Thunderstorms Likely", "icon": "thunderstorm", "precip": 2.5, "precip_probability": 70, "wind_gust": 20}, {"time": 1784149200, "local_hour": 17, "air_temperature": 27.1, "conditions": "Thunderstorms Likely", "icon": "thunderstorm", "precip": 1.8, "precip_probability": 60, "wind_gust": 24}, {"time": 1784152800, "local_hour": 18, "air_temperature": 26.0, "conditions": "Rain Likely", "icon": "rainy", "precip": 1.2, "precip_probability": 50, "wind_gust": 22}, {"time": 1784156400, "local_hour": 19, "air_temperature": 25.4, "conditions": "Rain Likely", "icon": "rainy", "precip": 0.6, "precip_probability": 40, "wind_gust": 18}, {"time": 1784160000, "local_hour": 20, "air_temperature": 25.0, "conditions": "Partly Cloudy", "icon": "partly-cloudy-day", "precip": 0.2, "precip_probability": 20, "wind_gust": 15}, {"time": 1784163600, "local_hour": 21, "air_temperature": 24.3, "conditions": "Partly Cloudy", "icon": "partly-cloudy-night", "precip": 0, "precip_probability": 10, "wind_gust": 13}, {"time": 1784167200, "local_hour": 22, "air_temperature": 23.6, "conditions": "Clear", "icon": "clear-night", "precip": 0, "precip_probability": 0, "wind_gust": 11}, {"time": 1784170800, "local_hour": 23, "air_temperature": 23.1, "conditions": "Clear", "icon": "clear-night", "precip": 0, "precip_probability": 0, "wind_gust": 10}, {"time": 1784174400, "local_hour": 0, "air_temperature": 22.8, "conditions": "Clear", "icon": "clear-night", "precip": 0, "precip_probability": 0, "wind_gust": 9}, {"time": 1784178000, "local_hour": 1, "air_temperature": 22.5, "conditions": "Clear", "icon": "clear-night", "precip": 0, "precip_probability": 0, "wind_gust": 9}, {"time": 1784181600, "local_hour": 2, "air_temperature": 22.3, "conditions": "Clear", "icon": "clear-night", "precip": 0, "precip_probability": 0, "wind_gust": 8}, {"time": 1784185200, "local_hour": 3, "air_temperature": 22.1, "conditions": "Clear", "icon": "clear-night", "precip": 0, "precip_probability": 0, "wind_gust": 8}, {"time": 1784188800, "local_hour": 4, "air_temperature": 22.0, "conditions": "Clear", "icon": "clear-night", "precip": 0, "precip_probability": 0, "wind_gust": 8}, {"time": 1784192400, "local_hour": 5, "air_temperature": 21.9, "conditions": "Clear", "icon": "clear-night", "precip": 0, "precip_probability": 0, "wind_gust": 8}, {"time": 1784196000, "local_hour": 6, "air_temperature": 22.4, "conditions": "Partly Cloudy", "icon": "partly-cloudy-day", "precip": 0, "precip_probability": 0, "wind_gust": 9}, {"time": 1784199600, "local_hour": 7, "air_temperature": 23.8, "conditions": "Clear", "icon": "clear-day", "precip": 0, "precip_probability": 0, "wind_gust": 10}, {"time": 1784203200, "local_hour": 8, "air_temperature": 25.3, "conditions": "Clear", "icon": "clear-day", "precip": 0, "precip_probability": 0, "wind_gust": 12}, {"time": 1784206800, "local_hour": 9, "air_temperature": 26.7, "conditions": "Clear", "icon": "clear-day", "precip": 0, "precip_probability": 0, "wind_gust": 13}, {"time": 1784210400, "local_hour": 10, "air_temperature": 27.9, "conditions": "Clear", "icon": "clear-day", "precip": 0, "precip_probability": 0, "wind_gust": 14}, {"time": 1784214000, "local_hour": 11, "air_temperature": 28.9, "conditions": "Partly Cloudy", "icon": "partly-cloudy-day", "precip": 0, "precip_probability": 10, "wind_gust": 15}, {"time": 1784217600, "local_hour": 12, "air_temperature": 29.6, "conditions": "Partly Cloudy", "icon": "partly-cloudy-day", "precip": 0, "precip_probability": 10, "wind_gust": 15}, {"time": 1784221200, "local_hour": 13, "air_temperature": 30.0, "conditions": "Partly Cloudy", "icon": "partly-cloudy-day", "precip": 0.1, "precip_probability": 20, "wind_gust": 16}, {"time": 1784224800, "local_hour": 14, "air_temperature": 30.2, "conditions": "Partly Cloudy", "icon": "partly-cloudy-day", "precip": 0.2, "precip_probability": 20, "wind_gust": 16}, {"time": 1784228400, "local_hour": 15, "air_temperature": 30.1, "conditions": "Partly Cloudy", "icon": "partly-cloudy-day", "precip": 0.1, "precip_probability": 20, "wind_gust": 15}, {"time": 1784232000, "local_hour": 16, "air_temperature": 29.6, "conditions": "Partly Cloudy", "icon": "partly-cloudy-day", "precip": 0, "precip_probability": 10, "wind_gust": 14}], "daily": [{"day_start_local": 1784088000, "air_temp_high": 30.1, "air_temp_low": 21.9, "precip_probability": 70, "icon": "thunderstorm", "sunrise": 1784109888, "sunset": 1784161512}, {"day_start_local": 1784174400, "air_temp_high": 30.2, "air_temp_low": 22.4, "precip_probability": 20, "icon": "partly-cloudy-day", "sunrise": 1784196288, "sunset": 1784247912}, {"day_start_local": 1784260800, "air_temp_high": 31.4, "air_temp_low": 23.0, "precip_probability": 40, "icon": "thunderstorm", "sunrise": 1784282688, "sunset": 1784334312}, {"day_start_local": 1784347200, "air_temp_high": 28.6, "air_temp_low": 21.2, "precip_probability": 60, "icon": "rainy", "sunrise": 1784369088, "sunset": 1784420712}, {"day_start_local": 1784433600, "air_temp_high": 27.3, "air_temp_low": 19.8, "precip_probability": 10, "icon": "clear-day", "sunrise": 1784455488, "sunset": 1784507112}]}}}

# Positional device rows: [epoch, lull, avg, gust (m/s), dir, interval, pressure (hPa), temp (C)]
DEMO_DEVICE_OBS = {"status_code": 200, "json": {"obs": [[1784088000, 1.2, 1.8, 3.0, 200, 60, 1015.4, 23.6], [1784088600, 1.2, 1.9, 3.1, 200, 60, 1015.4, 23.6], [1784089200, 1.3, 1.9, 3.2, 200, 60, 1015.4, 23.5], [1784089800, 1.3, 2.0, 3.4, 200, 60, 1015.3, 23.5], [1784090400, 1.4, 2.1, 3.5, 200, 60, 1015.3, 23.5], [1784091000, 1.4, 2.2, 3.6, 200, 60, 1015.3, 23.5], [1784091600, 1.5, 2.2, 3.7, 200, 60, 1015.3, 23.4], [1784092200, 1.5, 2.3, 3.8, 200, 60, 1015.3, 23.4], [1784092800, 1.6, 2.4, 3.9, 200, 60, 1015.2, 23.4], [1784093400, 1.6, 2.4, 4.1, 200, 60, 1015.2, 23.3], [1784094000, 1.7, 2.5, 4.2, 200, 60, 1015.2, 23.3], [1784094600, 1.7, 2.6, 4.3, 200, 60, 1015.2, 23.3], [1784095200, 1.7, 2.6, 4.4, 200, 60, 1015.2, 23.2], [1784095800, 1.8, 2.7, 4.5, 200, 60, 1015.1, 23.2], [1784096400, 1.8, 2.7, 4.5, 200, 60, 1015.1, 23.2], [1784097000, 1.9, 2.8, 4.6, 200, 60, 1015.1, 23.2], [1784097600, 1.9, 2.8, 4.7, 200, 60, 1015.1, 23.1], [1784098200, 1.9, 2.9, 4.8, 200, 60, 1015.1, 23.1], [1784098800, 1.9, 2.9, 4.9, 200, 60, 1015.0, 23.1], [1784099400, 2.0, 2.9, 4.9, 200, 60, 1015.0, 23.0], [1784100000, 2.0, 3.0, 5.0, 200, 60, 1015.0, 23.0], [1784100600, 2.0, 3.0, 5.0, 200, 60, 1015.0, 23.0], [1784101200, 2.0, 3.0, 5.1, 200, 60, 1015.0, 22.9], [1784101800, 2.0, 3.1, 5.1, 200, 60, 1014.9, 22.9], [1784102400, 2.1, 3.1, 5.1, 200, 60, 1014.9, 22.9], [1784103000, 2.1, 3.1, 5.2, 200, 60, 1014.9, 22.9], [1784103600, 2.1, 3.1, 5.2, 200, 60, 1014.9, 22.8], [1784104200, 2.1, 3.1, 5.2, 200, 60, 1014.9, 22.8], [1784104800, 2.1, 3.1, 5.2, 200, 60, 1014.8, 22.8], [1784105400, 2.1, 3.1, 5.2, 200, 60, 1014.8, 22.7], [1784106000, 2.1, 3.1, 5.2, 200, 60, 1014.8, 22.7], [1784106600, 2.1, 3.1, 5.2, 200, 60, 1014.8, 22.7], [1784107200, 2.1, 3.1, 5.2, 200, 60, 1014.8, 22.6], [1784107800, 2.0, 3.1, 5.1, 200, 60, 1014.7, 22.6], [1784108400, 2.0, 3.1, 5.1, 200, 60, 1014.7, 22.6], [1784109000, 2.0, 3.0, 5.0, 200, 60, 1014.7, 22.6], [1784109600, 2.0, 3.0, 5.0, 200, 60, 1014.7, 22.5], [1784110200, 2.0, 3.0, 4.9, 200, 60, 1014.7, 22.7], [1784110800, 2.0, 2.9, 4.9, 200, 60, 1014.6, 23.0], [1784111400, 1.9, 2.9, 4.8, 200, 60, 1014.6, 23.2], [1784112000, 1.9, 2.8, 4.7, 200, 60, 1014.6, 23.5], [1784112600, 1.9, 2.8, 4.7, 200, 60, 1014.6, 23.7], [1784113200, 1.8, 2.8, 4.6, 200, 60, 1014.6, 23.9], [1784113800, 1.8, 2.7, 4.5, 200, 60, 1014.5, 24.2], [1784114400, 1.8, 2.6, 4.4, 200, 60, 1014.5, 24.4], [1784115000, 1.7, 2.6, 4.3, 200, 60, 1014.5, 24.7], [1784115600, 1.7, 2.5, 4.2, 200, 60, 1014.5, 24.9], [1784116200, 1.6, 2.5, 4.1, 200, 60, 1014.5, 25.1], [1784116800, 1.6, 2.4, 4.0, 200, 60, 1014.4, 25.3], [1784117400, 1.6, 2.3, 3.9, 200, 60, 1014.4, 25.6], [1784118000, 1.5, 2.3, 3.8, 200, 60, 1014.4, 25.8], [1784118600, 1.5, 2.2, 3.7, 200, 60, 1014.4, 26.0], [1784119200, 1.4, 2.1, 3.6, 200, 60, 1014.4, 26.2], [1784119800, 1.4, 2.1, 3.4, 200, 60, 1014.3, 26.4], [1784120400, 1.3, 2.0, 3.3, 200, 60, 1014.3, 26.6], [1784121000, 1.3, 1.9, 3.2, 200, 60, 1014.3, 26.8], [1784121600, 1.2, 1.8, 3.1, 200, 60, 1014.3, 27.0], [1784122200, 1.2, 1.8, 2.9, 200, 60, 1014.3, 27.2], [1784122800, 1.1, 1.7, 2.8, 200, 60, 1014.2, 27.4], [1784123400, 1.1, 1.6, 2.7, 200, 60, 1014.2, 27.6], [1784124000, 1.0, 1.5, 2.6, 200, 60, 1014.2, 27.8], [1784124600, 1.0, 1.5, 2.5, 200, 60, 1014.2, 27.9], [1784125200, 0.9, 1.4, 2.3, 200, 60, 1014.2, 28.1], [1784125800, 0.9, 1.3, 2.2, 200, 60, 1014.1, 28.3], [1784126400, 0.8, 1.3, 2.1, 200, 60, 1014.1, 28.4], [1784127000, 0.8, 1.2, 2.0, 200, 60, 1014.1, 28.6], [1784127600, 0.8, 1.1, 1.9, 200, 60, 1014.1, 28.7], [1784128200, 0.7, 1.1, 1.8, 200, 60, 1014.1, 28.9], [1784128800, 0.7, 1.0, 1.7, 200, 60, 1014.0, 29.0], [1784129400, 0.6, 1.0, 1.6, 200, 60, 1014.0, 29.1], [1784130000, 0.6, 0.9, 1.5, 200, 60, 1014.0, 29.2], [1784130600, 0.6, 0.9, 1.4, 200, 60, 1014.0, 29.3], [1784131200, 0.5, 0.8, 1.3, 200, 60, 1014.0, 29.4], [1784131800, 0.5, 0.8, 1.3, 200, 60, 1013.9, 29.5], [1784132400, 0.5, 0.7, 1.2, 200, 60, 1013.8, 29.6], [1784133000, 0.4, 0.7, 1.1, 200, 60, 1013.7, 29.7], [1784133600, 0.4, 0.6, 1.1, 200, 60, 1013.6, 29.8], [1784134200, 0.4, 0.6, 1.0, 200, 60, 1013.5, 29.8], [1784134800, 0.4, 0.6, 1.0, 200, 60, 1013.4, 29.9], [1784135400, 0.4, 0.5, 0.9, 200, 60, 1013.3, 30.0], [1784136000, 0.4, 0.5, 0.9, 200, 60, 1013.2, 30.0], [1784136600, 0.3, 0.5, 0.8, 200, 60, 1013.1, 30.0], [1784137200, 0.3, 0.5, 0.8, 200, 60, 1013.0, 30.1], [1784137800, 0.3, 0.5, 0.8, 200, 60, 1012.9, 30.1], [1784138400, 0.3, 0.5, 0.8, 200, 60, 1012.8, 30.1], [1784139000, 0.3, 0.5, 0.8, 200, 60, 1012.7, 30.1], [1784139600, 0.3, 0.5, 0.8, 200, 60, 1012.6, 30.0], [1784140200, 0.3, 0.5, 0.8, 200, 60, 1012.5, 29.8], [1784140800, 4.7, 7.0, 11.7, 200, 60, 1012.4, 29.7], [1784141400, 0.3, 0.5, 0.9, 200, 60, 1012.3, 29.5], [1784142000, 0.4, 0.5, 0.9, 200, 60, 1012.2, 29.4], [1784142600, 0.4, 0.6, 0.9, 200, 60, 1012.1, 29.2], [1784143200, 0.4, 0.6, 1.0, 200, 60, 1012.0, 29.1], [1784056500, 1.0, 1.8, 3.0, 180, 60, 1016.1, 25.0], [1784056800, 1.0, 1.8, 3.0, 180, 60, 1016.1, 25.0], [1784057100, 1.0, 1.8, 3.0, 180, 60, 1016.1, 25.0]]}}

# ---------- network ----------

def fetch_stations(token):
    return http.get(
        "https://swd.weatherflow.com/swd/rest/stations",
        params = {"token": token},
        ttl_seconds = 3600,
    )

def fetch_observation(token, station_id):
    if is_demo_token(token):
        return DEMO_OBSERVATION
    # units_temp is deliberately omitted: WeatherFlow rounds its own C->F
    # conversion to whole degrees, throwing away the decimal precision we
    # want. Native units_temp (Celsius) keeps full precision - see c_to_f().
    # units_precip is also omitted: every precip_accum_* field this app reads
    # ignores it and always comes back in native mm - confirmed live for
    # today, yesterday, and last-hour totals. Converted client-side instead,
    # see mm_to_in().
    return http.get(
        "https://swd.weatherflow.com/swd/rest/observations/station/" + str(station_id),
        params = {
            "token": token,
            "units_wind": "mph",
            "units_pressure": "inhg",
            "units_distance": "mi",
        },
        ttl_seconds = 900,
    )

def fetch_device_observations(token, device_id, time_start, time_end):
    if is_demo_token(token):
        return DEMO_DEVICE_OBS
    # VERIFICATION NOTE: unlike the station-level endpoints above, this
    # device-level endpoint returns "obs" as an array of positional-value
    # arrays, not named-field dicts - per WeatherFlow's published Swagger
    # docs the station_pressure value sits at index 6:
    # [epoch, wind_lull, wind_avg, wind_gust, wind_direction,
    #  wind_sample_interval, station_pressure, air_temperature, ...].
    # Not verified live. Also likely subject to the same ignore-units-params
    # behavior already confirmed on the station obs endpoint - not passing
    # units_pressure here at all, converting from hPa unconditionally.
    return http.get(
        "https://swd.weatherflow.com/swd/rest/observations/device/" + str(device_id),
        params = {
            "token": token,
            "time_start": str(time_start),
            "time_end": str(time_end),
        },
        ttl_seconds = 300,
    )

def fetch_better_forecast(token, station_id):
    if is_demo_token(token):
        return DEMO_BETTER_FORECAST
    # units_temp omitted for the same reason as fetch_observation() above.
    # units_precip omitted too, though not currently proven for this specific
    # endpoint - no precip field is read from better_forecast today, so this
    # is just staying consistent/honest rather than a confirmed fix here.
    return http.get(
        "https://swd.weatherflow.com/swd/rest/better_forecast",
        params = {
            "station_id": str(station_id),
            "token": token,
            "units_wind": "mph",
            "units_pressure": "inhg",
        },
        ttl_seconds = 300,
    )

def resolve_station(ctx):
    token = _s(ctx, "token", "")
    if not token:
        return None, "no token"
    if is_demo_token(token):
        return DEMO_STATION, None

    resp = fetch_stations(token)
    if resp["status_code"] != 200:
        return None, "auth failed"

    stations = resp["json"].get("stations", [])
    if len(stations) == 0:
        return None, "no stations"

    chosen = stations[0]

    # Tempest sensor's device_id (device_type "ST") is needed for the
    # historical-observation lookup pressure-change uses, since the
    # station-level obs/forecast endpoints only carry current readings.
    devices = chosen.get("devices", [])
    device_id = None
    for d in devices:
        if d.get("device_type", None) == "ST":
            device_id = d.get("device_id", None)
            break
    if device_id == None and len(devices) > 0:
        device_id = devices[0].get("device_id", None)

    return {
        "token": token,
        "station_id": chosen.get("station_id"),
        "device_id": device_id,
        "name": chosen.get("public_name", None) or chosen.get("name", "STATION"),
        "lat": chosen.get("latitude", 0),
        "lon": chosen.get("longitude", 0),
        "tz_offset_min": chosen.get("timezone_offset_minutes", 0),
    }, None

# ---------- drawing helpers ----------

def draw_header(c, name, time_str, station, epoch):
    bg_color, text_color = header_colors(station, epoch)
    c.rect(0, 0, c.width - 1, 6, fill = bg_color)
    c.text(name.upper(), 2, 1, font = "4x5", color = text_color, align = "left")
    c.text(time_str.upper(), c.width - 2, 1, font = "4x5", color = text_color, align = "right")
    c.line(0, 7, c.width - 1, 7, "#333333")

def draw_sun(c, x, y):
    c.bitmap(SUN_BITMAP, x, y, "amber")
    cx = x + 7
    cy = y + 7
    c.line(cx, cy - 9, cx, cy - 7, "amber")
    c.line(cx, cy + 7, cx, cy + 9, "amber")
    c.line(cx - 9, cy, cx - 7, cy, "amber")
    c.line(cx + 7, cy, cx + 9, cy, "amber")
    c.line(cx - 7, cy - 7, cx - 5, cy - 5, "amber")
    c.line(cx + 5, cy - 5, cx + 7, cy - 7, "amber")
    c.line(cx - 7, cy + 7, cx - 5, cy + 5, "amber")
    c.line(cx + 5, cy + 5, cx + 7, cy + 7, "amber")

def draw_cloud(c, x, y, color):
    c.bitmap(CLOUD_BITMAP, x, y, color)

def draw_partly_cloudy(c, x, y):
    c.bitmap(SUN_BITMAP, x + 6, y - 2, "amber")
    draw_cloud(c, x, y + 5, "#AAAAAA")

def draw_moon(c, x, y):
    cx = x + 7
    cy = y + 5
    c.fill_circle(cx, cy, 7, "#DDDDDD")
    c.fill_circle(cx - 3, cy - 2, 7, "#000000")

def draw_partly_cloudy_night(c, x, y):
    draw_moon(c, x + 6, y - 2)
    draw_cloud(c, x, y + 5, "#AAAAAA")

def draw_rain(c, x, y):
    c.line(x + 4, y + 10, x + 3, y + 14, "#3399FF")
    c.line(x + 9, y + 10, x + 8, y + 14, "#3399FF")
    c.line(x + 14, y + 10, x + 13, y + 14, "#3399FF")

def draw_snow(c, x, y):
    c.pixel(x + 4, y + 11, "white")
    c.pixel(x + 9, y + 12, "white")
    c.pixel(x + 14, y + 11, "white")
    c.pixel(x + 6, y + 14, "white")
    c.pixel(x + 11, y + 14, "white")

def draw_sleet(c, x, y):
    draw_cloud(c, x, y, "#999999")
    c.line(x + 4, y + 10, x + 3, y + 13, "#3399FF")
    c.pixel(x + 9, y + 12, "white")
    c.line(x + 14, y + 10, x + 13, y + 13, "#3399FF")

def draw_bolt(c, x, y):
    c.line(x + 11, y + 9, x + 8, y + 15, "amber")
    c.line(x + 8, y + 15, x + 12, y + 15, "amber")
    c.line(x + 12, y + 15, x + 9, y + 21, "amber")

def draw_fog(c, x, y):
    draw_cloud(c, x, y, "#999999")
    c.line(x + 2, y + 10, x + 17, y + 10, "#CCCCCC")
    c.line(x, y + 12, x + 19, y + 12, "#CCCCCC")

def draw_windy(c, x, y):
    c.line(x + 2, y + 6, x + 14, y + 6, "#AAAAAA")
    c.line(x + 14, y + 6, x + 16, y + 4, "#AAAAAA")
    c.line(x, y + 10, x + 12, y + 10, "#AAAAAA")
    c.line(x + 12, y + 10, x + 14, y + 12, "#AAAAAA")
    c.line(x + 4, y + 14, x + 16, y + 14, "#AAAAAA")

def draw_arrow_up(c, x, y, color):
    c.line(x + 2, y, x + 2, y + 4, color)
    c.line(x, y + 2, x + 2, y, color)
    c.line(x + 4, y + 2, x + 2, y, color)

def draw_arrow_down(c, x, y, color):
    c.line(x + 2, y, x + 2, y + 4, color)
    c.line(x, y + 2, x + 2, y + 4, color)
    c.line(x + 4, y + 2, x + 2, y + 4, color)

def draw_arrow_flat(c, x, y, color):
    c.line(x, y + 2, x + 4, y + 2, color)

def draw_icon(c, cond, x, y):
    if cond == "Clear":
        draw_sun(c, x, y)
    elif cond == "ClearNight":
        draw_moon(c, x, y)
    elif cond == "PartlyCloudy":
        draw_partly_cloudy(c, x, y)
    elif cond == "PartlyCloudyNight":
        draw_partly_cloudy_night(c, x, y)
    elif cond == "Rain":
        draw_cloud(c, x, y, "#888888")
        draw_rain(c, x, y)
    elif cond == "Sleet":
        draw_sleet(c, x, y)
    elif cond == "Thunderstorm":
        draw_cloud(c, x, y, "#666666")
        draw_bolt(c, x, y)
    elif cond == "Snow":
        draw_cloud(c, x, y, "#AAAAAA")
        draw_snow(c, x, y)
    elif cond == "Fog":
        draw_fog(c, x, y)
    elif cond == "Windy":
        draw_windy(c, x, y)
    elif cond == "Clouds":
        draw_cloud(c, x, y, "#AAAAAA")
    else:
        draw_cloud(c, x, y, "#999999")


# (top, bottom) pixel extent of each big icon, relative to the y anchor passed
# to draw_icon - these shapes vary a lot in height (a plain cloud is 9px tall,
# a thunderstorm's bolt reaches 21px below its anchor), so centering the icon
# in its content band means each condition needs its own anchor offset.
def icon_vextent(cond):
    if cond == "Clear":
        return (-2, 16)
    elif cond == "ClearNight":
        return (-2, 12)
    elif cond == "PartlyCloudy":
        return (-2, 13)
    elif cond == "PartlyCloudyNight":
        return (-4, 13)
    elif cond == "Rain" or cond == "Snow":
        return (0, 14)
    elif cond == "Sleet":
        return (0, 13)
    elif cond == "Thunderstorm":
        return (0, 21)
    elif cond == "Fog":
        return (0, 12)
    elif cond == "Windy":
        return (4, 14)
    else:
        return (0, 8)

def centered_icon_y(cond, band_top, band_bottom):
    top, bottom = icon_vextent(cond)
    band_mid = (band_top + band_bottom) // 2
    return band_mid - (top + bottom) // 2

# Half-scale icon set for the 3-column forecast page - the full-size icons
# above (up to 20px wide, 21px tall for a thunderbolt) don't fit a ~42px
# column alongside a weekday label and hi/lo text.
def draw_mini_sun(c, x, y):
    c.bitmap(MINI_SUN_BITMAP, x, y, "amber")

def draw_mini_cloud(c, x, y, color):
    c.bitmap(MINI_CLOUD_BITMAP, x, y, color)

def draw_mini_partly_cloudy(c, x, y):
    c.bitmap(MINI_SUN_BITMAP, x + 4, y - 2, "amber")
    draw_mini_cloud(c, x, y + 3, "#AAAAAA")

def draw_mini_rain(c, x, y):
    c.line(x + 3, y + 6, x + 2, y + 8, "#3399FF")
    c.line(x + 8, y + 6, x + 7, y + 8, "#3399FF")

def draw_mini_snow(c, x, y):
    c.pixel(x + 3, y + 7, "white")
    c.pixel(x + 8, y + 7, "white")
    c.pixel(x + 5, y + 8, "white")

def draw_mini_sleet(c, x, y):
    draw_mini_cloud(c, x, y, "#999999")
    c.pixel(x + 3, y + 7, "#3399FF")
    c.pixel(x + 8, y + 7, "white")

def draw_mini_bolt(c, x, y):
    c.line(x + 7, y + 6, x + 5, y + 8, "amber")
    c.line(x + 5, y + 8, x + 8, y + 8, "amber")

def draw_mini_fog(c, x, y):
    draw_mini_cloud(c, x, y, "#999999")
    c.line(x + 1, y + 7, x + 10, y + 7, "#CCCCCC")

def draw_mini_windy(c, x, y):
    c.line(x + 1, y + 4, x + 9, y + 4, "#AAAAAA")
    c.line(x, y + 7, x + 8, y + 7, "#AAAAAA")

def draw_mini_icon(c, cond, x, y):
    if cond == "Clear" or cond == "ClearNight":
        draw_mini_sun(c, x + 1, y)
    elif cond == "PartlyCloudy" or cond == "PartlyCloudyNight":
        draw_mini_partly_cloudy(c, x, y)
    elif cond == "Rain":
        draw_mini_cloud(c, x, y, "#888888")
        draw_mini_rain(c, x, y)
    elif cond == "Sleet":
        draw_mini_sleet(c, x, y)
    elif cond == "Thunderstorm":
        draw_mini_cloud(c, x, y, "#666666")
        draw_mini_bolt(c, x, y)
    elif cond == "Snow":
        draw_mini_cloud(c, x, y, "#AAAAAA")
        draw_mini_snow(c, x, y)
    elif cond == "Fog":
        draw_mini_fog(c, x, y)
    elif cond == "Windy":
        draw_mini_windy(c, x, y)
    elif cond == "Clouds":
        draw_mini_cloud(c, x, y, "#AAAAAA")
    else:
        draw_mini_cloud(c, x, y, "#999999")

def rgb_to_hex(r, g, b):
    digits = "0123456789ABCDEF"
    r = 0 if r < 0 else (255 if r > 255 else r)
    g = 0 if g < 0 else (255 if g > 255 else g)
    b = 0 if b < 0 else (255 if b > 255 else b)
    return "#" + digits[r // 16] + digits[r % 16] + digits[g // 16] + digits[g % 16] + digits[b // 16] + digits[b % 16]

def strike_distance_color(mi):
    if mi <= 4:
        return "#FF0000"
    elif mi <= 8:
        return "#FF4400"
    elif mi <= 12:
        return "#FF8800"
    elif mi <= 16:
        return "amber"
    elif mi <= 20:
        return "#CCCC33"
    else:
        return "yellow"

# Fixed 5-tier band scales for the segmented meter (see draw_segment_gauge
# below). Each metric's colors are hand-picked rather than sampled off a
# continuous low->high lerp: a lerp anchored at a near-black "zero" made the
# bottom (already-lit) bands nearly indistinguishable from the dimmed,
# not-yet-reached ones at low readings - confirmed by rendering solar=40 and
# brightness=300, both of which looked almost entirely dark. Fixed, clearly
# saturated colors per tier avoid that regardless of how low the reading is.

# Standard EPA UV Index scale (Low/Moderate/High/Very High/Extreme) - these
# specific 5 colors are the widely recognized ones for UV specifically.
UV_BAND_LOWS = [0.0, 3.0, 6.0, 8.0, 11.0]
UV_BAND_COLORS = ["#00A000", "#DCC800", "#FF8800", "#DC0000", "#8833CC"]

SOLAR_BAND_LOWS = [0.0, 280.0, 560.0, 840.0, 1120.0]
SOLAR_BAND_COLORS = ["#663300", "#996600", "#CC9900", "#FFCC00", "#FFEE66"]

BRIGHT_BAND_LOWS = [0.0, 2000.0, 4000.0, 6000.0, 8000.0]
BRIGHT_BAND_COLORS = ["#334455", "#667788", "#99AABB", "#CCDDEE", "#FFFFFF"]

def hex_to_rgb(hexcolor):
    return (int(hexcolor[1:3], 16), int(hexcolor[3:5], 16), int(hexcolor[5:7], 16))

def dim_hex(hexcolor, factor):
    r, g, b = hex_to_rgb(hexcolor)
    return rgb_to_hex(round_int(r * factor), round_int(g * factor), round_int(b * factor))

# Multi-color segmented meter, like a hardware LED bargraph: 5 stacked bands,
# each keeping its OWN band color when lit (not recolored to match the
# current value), dimmed to ~15% brightness when not yet reached. Replaces
# the single-flat-color fill this page used to have.
def draw_segment_gauge(c, label, value_str, band_lows, band_colors, value, x0, x1):
    cx = (x0 + x1) // 2
    c.text(label.upper(), cx, 9, font = "4x5", color = "white", align = "center")

    n = len(band_lows)
    bar_top = 15
    bar_bottom = 25
    seg_h = (bar_bottom - bar_top) // n

    lit_count = 0
    for low in band_lows:
        if value >= low:
            lit_count += 1

    for i in range(n):
        seg_top = bar_bottom - (i + 1) * seg_h
        seg_bottom = bar_bottom - i * seg_h - 1
        color = band_colors[i] if i < lit_count else dim_hex(band_colors[i], 0.15)
        c.rect(x0, seg_top, x1, seg_bottom, fill = color)

    value_color = band_colors[lit_count - 1] if lit_count > 0 else "#888888"
    c.text(value_str.upper(), cx, 26, font = "4x5", color = value_color, align = "center")

def draw_error(c, msg):
    c.fill("#000000")
    c.text(msg.upper(), 4, 12, font = "5x7", color = "red", align = "left")
    frame(c)

def pressure_color(inhg):
    if inhg < 29.000:
        return "#FF0000"
    elif inhg <= 29.800:
        return "#FF8800"
    elif inhg <= 30.200:
        return "amber"
    elif inhg <= 30.500:
        return "#33CC66"
    else:
        return "#0066FF"

def wind_color(mph):
    if mph < 6:
        return "#0033FF"
    elif mph < 11:
        return "#0066FF"
    elif mph < 18:
        return "#00AAFF"
    elif mph < 27:
        return "#00CCCC"
    elif mph < 35:
        return "#33CC66"
    elif mph < 45:
        return "amber"
    elif mph < 55:
        return "#FF8800"
    elif mph < 66:
        return "#FF4400"
    else:
        return "#FF0000"

def pressure_change_color(change):
    a = change if change >= 0 else -change
    if a <= 0.003:
        return "#33CC66"
    elif a <= 0.040:
        return "#AACC33"
    elif a <= 0.090:
        return "amber"
    elif a <= 0.180:
        return "#FF8800"
    else:
        return "#FF0000"

def temp_color(f):
    if f < 20:
        return "#0033FF"
    elif f < 32:
        return "#0066FF"
    elif f < 45:
        return "#00AAFF"
    elif f < 55:
        return "#00CCCC"
    elif f < 65:
        return "#33CC66"
    elif f < 75:
        return "amber"
    elif f < 85:
        return "#FF8800"
    elif f < 95:
        return "#FF4400"
    else:
        return "#FF0000"

def dew_point_color(temp, dew_point):
    # Colors by dew point depression (temp - dew point), not an absolute
    # dew point value - a small spread means the air is nearly saturated
    # (feels muggy) regardless of the actual temperature, so e.g. 90/88F
    # and 70/68F both read as "red" even though one is much hotter.
    spread = temp - dew_point
    if spread < 0:
        spread = 0
    if spread >= 20:
        return "#33CC66"
    elif spread >= 12:
        return "#AACC33"
    elif spread >= 6:
        return "amber"
    elif spread >= 3:
        return "#FF8800"
    else:
        return "#FF0000"

def last_strike_color(minutes_ago):
    if minutes_ago < 1:
        return "#FF0000"
    elif minutes_ago <= 14:
        return "#FF4400"
    elif minutes_ago <= 59:
        return "#FF8800"
    elif minutes_ago <= 299:
        return "amber"
    elif minutes_ago <= 2879:
        return "#33CC66"
    else:
        return "#0066FF"

def strikes_last_hour_color(count):
    if count <= 60:
        return "yellow"
    elif count <= 120:
        return "amber"
    elif count <= 180:
        return "#FF8800"
    elif count <= 300:
        return "#FF4400"
    else:
        return "#FF0000"

def strikes_last_3hr_color(count):
    if count <= 180:
        return "yellow"
    elif count <= 360:
        return "amber"
    elif count <= 540:
        return "#FF8800"
    elif count <= 900:
        return "#FF4400"
    else:
        return "#FF0000"

def rain_duration_color(minutes):
    if minutes <= 59:
        return "#99CCFF"
    elif minutes <= 179:
        return "#3399FF"
    elif minutes <= 359:
        return "#0066FF"
    elif minutes <= 719:
        return "#0033CC"
    else:
        return "#0022AA"

def rain_last_hour_color(inches):
    if inches <= 0.109:
        return "#0066FF"
    elif inches <= 0.309:
        return "#00CCCC"
    elif inches <= 1.009:
        return "amber"
    elif inches <= 2.099:
        return "#FF8800"
    else:
        return "#FF0000"

def rain_daily_color(inches):
    if inches <= 0.500:
        return "#0066FF"
    elif inches <= 1.000:
        return "#00CCCC"
    elif inches <= 2.000:
        return "amber"
    elif inches <= 3.000:
        return "#FF8800"
    else:
        return "#FF0000"

def humidity_color(h):
    if h < 20:
        return "#0033FF"
    elif h < 35:
        return "#0066FF"
    elif h < 50:
        return "#00AAFF"
    elif h < 60:
        return "#00CCCC"
    elif h < 70:
        return "#33CC66"
    elif h < 80:
        return "amber"
    elif h < 90:
        return "#FF8800"
    elif h < 95:
        return "#FF4400"
    else:
        return "#FF0000"

# ---------- shared station load ----------

def load_station(c, ctx):
    station, err = resolve_station(ctx)
    if station == None:
        c.fill("#000000")
        if err == "no token":
            draw_error(c, "set api token")
        elif err == "station not found":
            draw_error(c, "station not found")
        elif err == "no stations":
            draw_error(c, "no stations found")
        else:
            draw_error(c, "auth failed")
        return None
    return station

# ---------- 192 layout ----------
# Every page sits in its own box (full-height sides + bottom line) so pages
# don't run together as the device scrolls; content stays inside x 2..189,
# y 0..29. A header row (a colored page tab, the station name, the time)
# over a body of label / value readings - dim label, bright colored value.
# No art beyond the small weather icons: this is the plain-text sibling to
# tempest-wx-graphic, for people who'd rather read numbers.

BG = "#000000"
DIM = "#7E8AA6"
FAINT = "#3A4560"
RULE = "#1E2638"
WHITE = "#F4F7FF"
GREEN = "#4ADE80"
RX = 189             # right edge of the content
ROWS = [7, 15, 23]   # body rows (7px each, 1px apart): 4x5 labels sit 1px lower than 5x7 values
FRAME = "#2D6BFF"
COLS = [[2, 93], [98, RX]]

TAB = {
    "NOW": "#E8B04A", "AIR": "#3CC6B0", "WIND": "#4FA8FF", "RAIN": "#2E7BFF",
    "LIGHTNING": "#B07CFF", "SUN": "#FF9F2E", "NEXT HOURS": "#5FD36A", "5 DAY": "#9FD3FF",
}

def head(c, station, ts, title):
    # Draws the page tab; NOW adds the station name and time. Returns the x
    # where a headline can start.
    c.fill(BG)
    col = TAB[title]
    w = c.text_width(title, "4x5") + 4
    c.rect(2, 0, w + 1, 6, fill = col)
    c.text(title, 4, 1, font = "4x5", color = "#000000" if brightness_of(col) > 140 else "#FFFFFF")
    frame(c)
    if title != "NOW":
        return w + 6
    t = epoch_to_local_hhmm(ts, station["tz_offset_min"])
    c.text(t, RX, 1, font = "4x5", color = DIM, align = "right")
    c.text(clip(c, str(station["name"]).upper(), RX - c.text_width(t, "4x5") - 6 - (w + 6)), w + 6, 1, font = "4x5", color = WHITE)
    return w + 6

def clip(c, text, room):
    if c.text_width(text, "4x5") <= room:
        return text
    for _ in range(len(text)):
        text = text[:-1]
        if c.text_width(text, "4x5") <= room:
            break
    return text.rstrip()

def headline(c, d, parts, right = RX):
    # parts: [[text, color], ...] drawn left to right after the page tab.
    # The first part is clipped if it must be; later parts that don't fit
    # whole are left off rather than cut mid-word.
    x = d[4]
    for i, part in enumerate(parts):
        t, col = part[0], part[1]
        if i > 0 and x + c.text_width(t, "4x5") > right:
            break
        t = clip(c, t, right - x)
        if t.strip():
            c.text(t, x, 1, font = "4x5", color = col)
            x += c.text_width(t, "4x5")

def frame(c):
    c.line(0, 0, 0, 31, FRAME)
    c.line(191, 0, 191, 31, FRAME)
    c.line(0, 31, 191, 31, FRAME)

def brightness_of(hexc):
    r, g, b = hex_to_rgb(hexc)
    return (r * 299 + g * 587 + b * 114) // 1000

def cell(c, col, row, label, value, color, y = None):
    x0, x1 = COLS[col]
    if y == None:
        y = ROWS[row]
    c.text(label, x0, y + 1, font = "4x5", color = DIM)
    lw = c.text_width(label, "4x5")
    f = "5x7"
    if x0 + lw + 4 + c.text_width(value, f) > x1:
        f = "4x5"
    c.text(value, x1, y if f == "5x7" else y + 1, font = f, color = color, align = "right")

def split(c):
    c.line(95, 7, 95, 29, RULE)

def hm12(epoch, tz):
    # "4:55P"
    s = epoch_to_local_hhmm(epoch, tz)
    return s[:-3] + s[-2:-1]

def hour12(epoch, tz):
    # "2P"
    local = epoch + tz * 60
    h = (local % 86400) // 3600
    ap = "A" if h < 12 else "P"
    h = h % 12
    if h == 0:
        h = 12
    return str(h) + ap

def weekday(epoch, tz):
    days = (epoch + tz * 60) // 86400
    return WEEKDAY_NAMES[(days + 4) % 7]

def compact_int(n):
    s = str(round_int(n))
    if len(s) > 3:
        s = s[:-3] + "," + s[-3:]
    return s

BEAUFORT = [[1, "CALM"], [4, "LIGHT AIR"], [8, "LIGHT BREEZE"], [13, "GENTLE BREEZE"], [19, "MODERATE"], [25, "FRESH BREEZE"], [32, "STRONG BREEZE"], [39, "NEAR GALE"], [47, "GALE"], [55, "STRONG GALE"], [64, "STORM"], [74, "VIOLENT STORM"]]
COMPASS_WORDS = {"N": "NORTH", "E": "EAST", "S": "SOUTH", "W": "WEST", "NE": "NORTHEAST", "SE": "SOUTHEAST", "SW": "SOUTHWEST", "NW": "NORTHWEST"}

def beaufort(mph):
    for lim, word in BEAUFORT:
        if mph < lim:
            return word
    return "HURRICANE"

def comfort(dew_f):
    if dew_f < 50:
        return ["DRY", "#9FD3FF"]
    if dew_f < 60:
        return ["COMFORTABLE", GREEN]
    if dew_f < 65:
        return ["STICKY", "#E8D84A"]
    if dew_f < 70:
        return ["MUGGY", "#FF9F2E"]
    return ["OPPRESSIVE", "#FF4F4F"]

def uv_word(uv):
    for lim, word, col in [[3, "LOW", "#4ADE80"], [6, "MODERATE", "#E8D84A"], [8, "HIGH", "#FF9F2E"], [11, "VERY HIGH", "#FF4F4F"]]:
        if uv < lim:
            return [word, col]
    return ["EXTREME", "#B07CFF"]

def load_all(c, ctx, title):
    # [station, obs, forecast json, timestamp, headline x] or None (error already drawn).
    station = load_station(c, ctx)
    if station == None:
        return None
    obs_resp = fetch_observation(station["token"], station["station_id"])
    fc_resp = fetch_better_forecast(station["token"], station["station_id"])
    if obs_resp["status_code"] != 200 and fc_resp["status_code"] != 200:
        draw_error(c, "station error")
        return None
    obs_list = (obs_resp["json"] or {}).get("obs", []) if obs_resp["status_code"] == 200 else []
    obs = obs_list[0] if len(obs_list) > 0 else {}
    fc = (fc_resp["json"] or {}) if fc_resp["status_code"] == 200 else {}
    ts = obs.get("timestamp", 0) or fc.get("current_conditions", {}).get("time", 0)
    hx = head(c, station, ts, title)
    return [station, obs, fc, ts, hx]

def pick(obs, cur, key):
    v = obs.get(key, None)
    if v == None:
        v = cur.get(key, None)
    return v

MINI_MOON_BITMAP = [
    [0, 0, 0, 1, 1, 1, 1, 0, 0],
    [0, 1, 1, 1, 1, 0, 0, 0, 0],
    [0, 1, 1, 1, 0, 0, 0, 0, 0],
    [1, 1, 1, 0, 0, 0, 0, 0, 0],
    [1, 1, 1, 0, 0, 0, 0, 0, 0],
    [1, 1, 1, 0, 0, 0, 0, 0, 0],
    [0, 1, 1, 1, 0, 0, 0, 0, 0],
    [0, 1, 1, 1, 1, 0, 0, 0, 0],
    [0, 0, 0, 1, 1, 1, 1, 0, 0],
]

def col_head(c, x0, cw, name, color, pct):
    # Column title with the rain chance beside it (10% and up).
    ps = (str(pct) + "%") if pct >= 10 else ""
    w = c.text_width(name, "4x5") + (3 + c.text_width(ps, "4x5") if ps else 0)
    x = x0 + (cw - w) // 2 + 1
    c.text(name, x, 7, font = "4x5", color = color)
    if ps:
        c.text(ps, x + c.text_width(name, "4x5") + 3, 7, font = "4x5", color = "#4FA8FF")

def mini_icon(c, icon, x, y):
    # The shared mini icons have no night versions; after dark a pale
    # crescent stands in for the sun.
    cond = tempest_icon_to_cond(icon)
    if cond == "ClearNight":
        c.bitmap(MINI_MOON_BITMAP, x + 2, y, "#DDE6F5")
        return
    if cond == "PartlyCloudyNight":
        c.bitmap(MINI_MOON_BITMAP, x + 5, y - 2, "#DDE6F5")
        draw_mini_cloud(c, x, y + 3, "#AAAAAA")
        return
    draw_mini_icon(c, cond, x, y)

# ---------- pages ----------

def current(c, ctx):
    d = load_all(c, ctx, "NOW")
    if d == None:
        return
    station, obs, fc = d[0], d[1], d[2]
    cur = fc.get("current_conditions", {})
    temp = c_to_f(pick(obs, cur, "air_temperature") or 0.0)
    tcol = temp_color(temp)
    cond = tempest_icon_to_cond(cur.get("icon", None))
    draw_icon(c, cond, 3, centered_icon_y(cond, 7, 29))
    t = format1(temp)
    f = fit_font(c, t, ["16x24", "10x16"], 66)
    ty = 6 if f == "16x24" else 10
    c.text(t, 28, ty, font = f, color = tcol)
    c.text("F", 28 + c.text_width(t, f) + 2, ty + 1, font = "5x7", color = tcol)
    feels = pick(obs, cur, "feels_like")
    feels = c_to_f(feels) if feels != None else temp
    c.line(108, 7, 108, 29, RULE)
    # Feels-like only differs in wind chill or heat index weather; otherwise
    # that row shows the last hour's temperature change.
    gap = feels - temp
    if gap >= 1.0 or gap <= -1.0:
        c.text("FEELS", 112, ROWS[0] + 1, font = "4x5", color = DIM)
        c.text(format1(feels) + "F", RX, ROWS[0], font = "5x7", color = temp_color(feels), align = "right")
    else:
        c.text("LAST HR", 112, ROWS[0] + 1, font = "4x5", color = DIM)
        past = past_sample(station, d[3], 1, 7)
        if past != None:
            ch = temp - c_to_f(past)
            ch = round_int(ch * 10) / 10.0
            c.text(("+" if ch >= 0 else "") + format1(ch) + "F", RX, ROWS[0], font = "5x7", color = "#FF9F2E" if ch >= 1 else ("#4FA8FF" if ch <= -1 else WHITE), align = "right")
        else:
            c.text("-", RX, ROWS[0], font = "5x7", color = DIM, align = "right")
    # Today's high and low with times: measured so far (station history
    # since midnight) merged with the hourly forecast for the rest of today.
    hi, hi_t, lo, lo_t = day_extremes(station, fc, d[3])
    tz = station["tz_offset_min"]
    for i, row in enumerate([["HIGH", hi, hi_t], ["LOW", lo, lo_t]]):
        y = ROWS[i + 1]
        c.text(row[0], 112, y + 1, font = "4x5", color = DIM)
        if row[1] == None:
            c.text("-", RX, y, font = "5x7", color = DIM, align = "right")
            continue
        col = temp_color(row[1])
        when = " " + hm12(row[2], tz)
        c.text(when, RX, y + 1, font = "4x5", color = DIM, align = "right")
        x = RX - c.text_width(when, "4x5")
        num = str(round_int(row[1]))
        c.text(num, x, y, font = "5x7", color = col, align = "right")

def day_extremes(station, fc, now):
    tz = station["tz_offset_min"]
    hi, hi_t, lo, lo_t = None, 0, None, 0
    if station["device_id"] != None and now > 0:
        midnight = now - (now + tz * 60) % 86400
        hist = fetch_device_observations(station["token"], station["device_id"], midnight, now)
        if hist["status_code"] == 200:
            for row in (hist["json"] or {}).get("obs", []) or []:
                if len(row) <= 7 or row[0] < midnight or row[7] == None:
                    continue
                if hi == None or row[7] > hi:
                    hi, hi_t = row[7], row[0]
                if lo == None or row[7] < lo:
                    lo, lo_t = row[7], row[0]
    today = (now + tz * 60) // 86400
    for h in (fc.get("forecast", {}).get("hourly", []) or [])[:25]:
        t = h.get("time", 0)
        v = h.get("air_temperature", None)
        if v == None or t <= now or (t + tz * 60) // 86400 != today:
            continue
        if hi == None or v > hi:
            hi, hi_t = v, t
        if lo == None or v < lo:
            lo, lo_t = v, t
    if hi == None:
        return None, 0, None, 0
    return c_to_f(hi), hi_t, c_to_f(lo), lo_t

def wet_bulb_color(f):
    # Neutral in between; ice blue at or below freezing (rain can cool to
    # snow), yellow to red as heat stress climbs.
    if f <= 32:
        return "#9FD3FF"
    if f >= 85:
        return "#FF4F4F"
    if f >= 80:
        return "#FF9F2E"
    if f >= 75:
        return "#E8D84A"
    return WHITE

def part_of_day(epoch, now, tz):
    # "THIS AFTERNOON", "TONIGHT", "TOMORROW MORNING"... for a forecast hour
    # up to a day ahead.
    local = epoch + tz * 60
    h = (local % 86400) // 3600
    same_day = local // 86400 == (now + tz * 60) // 86400
    if same_day:
        if h < 5:
            return "OVERNIGHT"
        if h < 12:
            return "THIS MORNING"
        if h < 17:
            return "THIS AFTERNOON"
        if h < 21:
            return "THIS EVENING"
        return "TONIGHT"
    if h < 5:
        return "TONIGHT"
    if h < 12:
        return "TOMORROW MORNING"
    if h < 17:
        return "TOMORROW AFTERNOON"
    return "TOMORROW NIGHT"

def past_pressure(station, ts, hours):
    # Station pressure (inHg) `hours` ago, or None.
    v = past_sample(station, ts, hours, 6)
    return hpa_to_inhg(v) if v != None else None

def past_sample(station, ts, hours, idx):
    # Device-history value at array index `idx` (6 = station pressure hPa,
    # 7 = air temp C) nearest `hours` ago, or None if no sample lands within
    # 10 minutes of it.
    if station["device_id"] == None or ts <= 0:
        return None
    target = ts - hours * 3600
    dev = fetch_device_observations(station["token"], station["device_id"], target - 300, target + 300)
    if dev["status_code"] != 200:
        return None
    best, off = None, 0
    for row in (dev["json"] or {}).get("obs", []) or []:
        if len(row) <= idx or row[idx] == None:
            continue
        o = row[0] - target
        if o < 0:
            o = -o
        if best == None or o < off:
            best, off = row, o
    if best == None or off >= 600:
        return None
    return best[idx]

def conditions(c, ctx):
    d = load_all(c, ctx, "AIR")
    if d == None:
        return
    station, obs, fc, ts = d[0], d[1], d[2], d[3]
    cur = fc.get("current_conditions", {})
    sp = obs.get("station_pressure", None)
    station_in = hpa_to_inhg(sp) if sp != None else (cur.get("station_pressure", 0.0) or 0.0)
    elev = _n(ctx, "elevationft", 0.0)
    if elev > 0:
        press = sea_level_pressure(station_in, elev, pick(obs, cur, "air_temperature") or 0.0)
    elif obs.get("sea_level_pressure", None) != None:
        press = hpa_to_inhg(obs["sea_level_pressure"])
    else:
        press = station_in
    p3 = past_pressure(station, ts, 3)
    p24 = past_pressure(station, ts, 24)
    ch3 = station_in - p3 if p3 != None else None
    ch24 = station_in - p24 if p24 != None else None

    # headline from the 3-hour change (falls back to WeatherFlow's trend word)
    if ch3 != None:
        a = ch3 if ch3 >= 0 else -ch3
        if a < 0.02:
            words, hcol = ["PRESSURE STEADY"], WHITE
        else:
            words = ["PRESSURE " + ("RISING" if ch3 > 0 else "FALLING") + (" SLOWLY" if a < 0.06 else (" FAST" if a >= 0.10 else ""))]
            hcol = pressure_change_color(ch3)
    else:
        trend = str(obs.get("pressure_trend", cur.get("pressure_trend", "")) or "").upper()
        words, hcol = ["PRESSURE " + trend] if trend else ["PRESSURE"], WHITE
    dew = c_to_f(pick(obs, cur, "dew_point") or 0.0)
    temp = c_to_f(pick(obs, cur, "air_temperature") or 0.0)
    wb = pick(obs, cur, "wet_bulb_temperature")
    word = comfort(dew)
    # comfort word sits at the right end of the header, over the dew point
    c.text(word[0], RX, 1, font = "4x5", color = word[1], align = "right")
    headline(c, d, [[words[0], hcol]], RX - c.text_width(word[0], "4x5") - 6)
    split(c)
    cell(c, 0, 0, "PRESSURE", format2(press) + " IN", pressure_color(press))
    cell(c, 0, 1, "3 HR CHANGE", (("+" if ch3 >= 0 else "") + format2(ch3)) if ch3 != None else "N/A", pressure_change_color(ch3) if ch3 != None else FAINT)
    cell(c, 0, 2, "24 HR CHANGE", (("+" if ch24 >= 0 else "") + format2(ch24)) if ch24 != None else "N/A", pressure_change_color(ch24) if ch24 != None else FAINT)
    cell(c, 1, 0, "DEW POINT", format1(dew) + "F", dew_point_color(temp, dew))
    if wb != None:
        wbf = c_to_f(wb)
        cell(c, 1, 1, "WET BULB", format1(wbf) + "F", wet_bulb_color(wbf))
    else:
        cell(c, 1, 1, "WET BULB", "-", DIM)
    hum = pick(obs, cur, "relative_humidity") or 0
    cell(c, 1, 2, "HUMIDITY", str(round_int(hum)) + "%", humidity_color(hum))

def wind(c, ctx):
    d = load_all(c, ctx, "WIND")
    if d == None:
        return
    station, obs, fc, now = d[0], d[1], d[2], d[3]
    cur = fc.get("current_conditions", {})
    # live station wind (m/s, whatever units_wind asks) over the forecast
    # pipeline's smoothed current_conditions (already mph)
    if obs.get("wind_avg", None) != None:
        mph = mps_to_mph(obs["wind_avg"])
        gust = mps_to_mph(obs["wind_gust"]) if obs.get("wind_gust", None) != None else None
        deg = obs.get("wind_direction", 0) or 0
    else:
        mph = cur.get("wind_avg", 0.0) or 0.0
        gust = cur.get("wind_gust", None)
        deg = cur.get("wind_direction", 0) or 0
    tz = station["tz_offset_min"]
    # strongest gust the station has measured since local midnight
    # (device history row: [epoch, lull, avg, gust, ...], m/s)
    top, top_t = None, 0
    if station["device_id"] != None and now > 0:
        midnight = now - (now + tz * 60) % 86400
        hist = fetch_device_observations(station["token"], station["device_id"], midnight, now)
        if hist["status_code"] == 200:
            for row in (hist["json"] or {}).get("obs", []) or []:
                if len(row) > 3 and row[0] >= midnight and row[3] != None and (top == None or row[3] > top):
                    top, top_t = row[3], row[0]
    top = mps_to_mph(top) if top != None else None
    card = CARDINAL_NAMES[compass_index(deg)]
    col = WHITE if mph < 1 else wind_color(mph)

    peak, peak_t = 0, 0
    for h in (fc.get("forecast", {}).get("hourly", []) or [])[:13]:
        g = h.get("wind_gust", 0) or 0
        if h.get("time", 0) >= now and g > peak:
            peak, peak_t = g, h.get("time", 0)
    if peak > 0:
        headline(c, d, [["GUSTS NEAR ", DIM], [str(round_int(peak)), wind_color(peak)], [" " + part_of_day(peak_t, now, station["tz_offset_min"]), DIM]])
    else:
        headline(c, d, [["LIGHT WINDS NEXT 12 HRS", DIM]])

    big = "CALM" if mph < 1 else str(round_int(mph))
    c.text(big, 2, 7, font = "10x16", color = col)
    x = 2 + c.text_width(big, "10x16") + 3
    if mph >= 1:
        c.text("MPH", x, 8, font = "4x5", color = DIM)
        c.text(card, x, 15, font = "5x7", color = WHITE)
        c.text("FROM " + str(round_int(deg)) + " DEG", 2, 25, font = "4x5", color = DIM)
    else:
        c.text("NO WIND", 2, 25, font = "4x5", color = DIM)
    # wider right column here: the peak row carries a time
    x0 = 76
    c.line(x0 - 3, 7, x0 - 3, 29, RULE)
    for i, row in enumerate([["GUSTS", (str(round_int(gust)) + " MPH") if gust != None else "-", wind_color(gust) if gust and round_int(gust) > 0 else WHITE],
                             ["PEAK TODAY", "", WHITE],
                             ["BREEZE", beaufort(mph).replace(" BREEZE", ""), WHITE]]):
        c.text(row[0], x0, ROWS[i] + 1, font = "4x5", color = DIM)
        if row[1]:
            c.text(row[1], RX, ROWS[i], font = "5x7", color = row[2], align = "right")
    if top != None:
        tcol = wind_color(top) if round_int(top) > 0 else WHITE
        when = " " + hm12(top_t, tz)
        c.text(when, RX, ROWS[1] + 1, font = "4x5", color = DIM, align = "right")
        x = RX - c.text_width(when, "4x5")
        c.text(" MPH", x, ROWS[1] + 1, font = "4x5", color = tcol, align = "right")
        x -= c.text_width(" MPH", "4x5")
        c.text(str(round_int(top)), x, ROWS[1], font = "5x7", color = tcol, align = "right")
    else:
        c.text("-", RX, ROWS[1], font = "5x7", color = DIM, align = "right")

def rainfall(c, ctx):
    d = load_all(c, ctx, "RAIN")
    if d == None:
        return
    station, obs, fc, now = d[0], d[1], d[2], d[3]
    tz = station["tz_offset_min"]
    today = mm_to_in(obs.get("precip_accum_local_day", 0.0) or 0.0)
    hr = obs.get("precip_accum_last_1hr", None)
    hr = mm_to_in(hr) if hr != None else None
    yest = obs.get("precip_accum_local_yesterday_final", None)
    if yest == None:
        yest = obs.get("precip_accum_local_yesterday", None)
    yest = mm_to_in(yest) if yest != None else None
    mins = obs.get("precip_minutes_local_day", 0) or 0
    daily = fc.get("forecast", {}).get("daily", []) or []
    chance = daily[0].get("precip_probability", 0) if len(daily) > 0 else 0
    nxt, ahead = "", 0.0
    for h in (fc.get("forecast", {}).get("hourly", []) or [])[:49]:
        if h.get("time", 0) < now:
            continue
        ahead += h.get("precip", 0.0) or 0.0
        if nxt == "" and (h.get("precip_probability", 0) or 0) >= 40:
            nxt = hour12(h["time"], tz)
            if weekday(h["time"], tz) != weekday(now, tz):
                nxt = weekday(h["time"], tz) + " " + nxt
    ahead = mm_to_in(ahead)
    if (obs.get("precip", 0) or 0) > 0 or (hr != None and hr > 0):
        if today < 0.005:
            headline(c, d, [["SPRINKLING NOW", "#4FA8FF"], [" - NOTHING MEASURABLE YET", DIM]])
        else:
            headline(c, d, [["RAINING NOW", "#4FA8FF"], [" - " + format2(today) + " IN TODAY", DIM]])
    elif nxt:
        headline(c, d, [["DRY", WHITE], [" - RAIN LIKELY BY ", DIM], [nxt, "#4FA8FF"]])
    else:
        headline(c, d, [["DRY", WHITE], [" - NO RAIN LIKELY IN 48 HRS", DIM]])
    split(c)
    cell(c, 0, 0, "TODAY", format2(today) + " IN", rain_daily_color(today))
    cell(c, 0, 1, "LAST HOUR", (format2(hr) + " IN") if hr != None else "-", rain_last_hour_color(hr) if hr != None else WHITE)
    cell(c, 0, 2, "YESTERDAY", (format2(yest) + " IN") if yest != None else "-", rain_daily_color(yest) if yest != None else WHITE)
    cell(c, 1, 0, "RAIN TIME", (str(mins // 60) + "H " + str(mins % 60) + "M") if mins >= 60 else (str(mins) + " MIN"), rain_duration_color(mins))
    cell(c, 1, 1, "CHANCE TODAY", str(chance) + "%", WHITE if chance < 30 else "#4FA8FF")
    cell(c, 1, 2, "NEXT 48 HRS", format2(ahead) + " IN", rain_daily_color(ahead) if ahead > 0 else DIM)

def lightning(c, ctx):
    d = load_all(c, ctx, "LIGHTNING")
    if d == None:
        return
    station, obs, fc, now = d[0], d[1], d[2], d[3]
    n1 = obs.get("lightning_strike_count_last_1hr", 0) or 0
    n3 = obs.get("lightning_strike_count_last_3hr", 0) or 0
    last = obs.get("lightning_strike_last_epoch", None)
    dist = obs.get("lightning_strike_last_distance", None)
    mi = km_to_mi(dist) if dist != None else None
    ago_s, ago_m = "NEVER", 999999
    if last:
        ago_m = (now - last) // 60
        if ago_m < 1:
            ago_s = "JUST NOW"
        elif ago_m < 60:
            ago_s = str(ago_m) + " MIN AGO"
        elif ago_m < 2880:
            ago_s = str(ago_m // 60) + " HRS AGO"
        else:
            ago_s = str(ago_m // 1440) + " DAYS AGO"
    if n1 > 0 and mi != None and mi <= 10:
        status, scol = "NEARBY - GO INSIDE", "#FF4F4F"
    elif n3 > 0:
        status, scol = "STORMS IN THE AREA", "#FF9F2E"
    else:
        status, scol = "ALL CLEAR", GREEN
    storm_h = ""
    for h in (fc.get("forecast", {}).get("hourly", []) or [])[:13]:
        if h.get("time", 0) >= now and "thunder" in str(h.get("icon", "")):
            storm_h = hour12(h["time"], station["tz_offset_min"])
            break
    headline(c, d, [[status, scol], [(" - STORMS AT " + storm_h) if storm_h else " - NONE EXPECTED", "#B07CFF" if storm_h else DIM]])
    c.line(95, 7, 95, 29, RULE)
    cell(c, 0, 0, "LAST HOUR", str(n1) if n1 else "NONE", strikes_last_hour_color(n1) if n1 else DIM, 10)
    cell(c, 0, 0, "LAST 3 HRS", str(n3) if n3 else "NONE", strikes_last_3hr_color(n3) if n3 else DIM, 21)
    cell(c, 1, 0, "LAST", ago_s, last_strike_color(ago_m) if last else DIM, 10)
    cell(c, 1, 0, "DISTANCE", (format1(mi) + " MI") if mi != None else "-", strike_distance_color(mi) if mi != None else DIM, 21)

def uv(c, ctx):
    d = load_all(c, ctx, "SUN")
    if d == None:
        return
    station, obs, fc, now = d[0], d[1], d[2], d[3]
    cur = fc.get("current_conditions", {})
    tz = station["tz_offset_min"]
    u = pick(obs, cur, "uv") or 0.0
    solar = pick(obs, cur, "solar_radiation") or 0
    lux = pick(obs, cur, "brightness") or 0
    w = uv_word(u)
    daily = fc.get("forecast", {}).get("daily", []) or []
    rise = daily[0].get("sunrise", 0) if len(daily) > 0 else 0
    sset = daily[0].get("sunset", 0) if len(daily) > 0 else 0
    rise2 = daily[1].get("sunrise", 0) if len(daily) > 1 else 0
    sset2 = daily[1].get("sunset", 0) if len(daily) > 1 else 0
    dl = (sset - rise) // 60 if rise and sset else 0
    dl2 = (sset2 - rise2) // 60 if rise2 and sset2 else 0

    def span(m):
        return (str(m // 60) + "H " + pad_int(m % 60, 2) + "M") if m >= 60 else (str(m) + " MIN")

    if rise and now < rise:
        parts = [["SUNRISE IN ", DIM], [span((rise - now) // 60), "#FFCC33"]]
    elif sset and now < sset:
        parts = [["SUNSET IN ", DIM], [span((sset - now) // 60), "#FF9F2E"]]
    elif rise2:
        parts = [["SUNRISE IN ", DIM], [span((rise2 - now) // 60), "#FFCC33"]]
    else:
        parts = [["SUN", DIM]]
    if u >= 6:
        parts = [["UV " + w[0] + " - ", w[1]]] + parts
    elif dl and dl2:
        diff = dl2 - dl
        if diff != 0:
            parts = parts + [[" / TMRW " + ("+" if diff > 0 else "-") + str(diff if diff > 0 else -diff) + " MIN", DIM]]
    headline(c, d, parts)
    split(c)
    cell(c, 0, 0, "UV INDEX", format1(u) + " " + w[0], w[1])
    cell(c, 0, 1, "SOLAR W/M2", compact_int(solar), "#FFCC33" if solar > 0 else DIM)
    cell(c, 0, 2, "BRIGHT LUX", compact_int(lux), WHITE if lux > 0 else DIM)
    cell(c, 1, 0, "SUNRISE", hm12(rise, tz) if rise else "-", "#FFCC33")
    cell(c, 1, 1, "SUNSET", hm12(sset, tz) if sset else "-", "#FF9F2E")
    cell(c, 1, 2, "DAYLIGHT", span(dl) if dl else "-", WHITE)

def hourly(c, ctx):
    d = load_all(c, ctx, "NEXT HOURS")
    if d == None:
        return
    station, fc, now = d[0], d[2], d[3]
    tz = station["tz_offset_min"]
    hrs = [h for h in (fc.get("forecast", {}).get("hourly", []) or [])[:12] if h.get("time", 0) >= now - 1800][:6]
    if len(hrs) == 0:
        c.text("FORECAST UNAVAILABLE", 2, 15, font = "5x7", color = DIM)
        return
    temps = [c_to_f(h.get("air_temperature", 0.0) or 0.0) for h in hrs]
    lo, hi = min(temps), max(temps)
    wet = [h for h in hrs if (h.get("precip_probability", 0) or 0) >= 40]
    rng = (str(round_int(lo)) + "-" + str(round_int(hi))) if round_int(lo) != round_int(hi) else str(round_int(hi))
    parts = [[rng + "F", temp_color(hi)]]
    if wet:
        parts.append([" - RAIN LIKELY " + hour12(wet[0]["time"], tz), "#4FA8FF"])
    else:
        parts.append([" - " + str(hrs[len(hrs) - 1].get("conditions", "") or "").upper(), DIM])
    headline(c, d, parts)
    cw = 188 // 6
    for i, h in enumerate(hrs):
        x0 = 2 + i * cw
        p = h.get("precip_probability", 0) or 0
        col_head(c, x0, cw, hour12(h["time"], tz), WHITE if i > 0 else "#E8B04A", p)
        mini_icon(c, h.get("icon", None), x0 + 2, 17)
        t = c_to_f(h.get("air_temperature", 0.0) or 0.0)
        c.text(str(round_int(t)), x0 + cw - 2, 17, font = "5x7", color = temp_color(t), align = "right")
        if i > 0:
            c.line(x0, 7, x0, 29, RULE)

def forecast(c, ctx):
    d = load_all(c, ctx, "5 DAY")
    if d == None:
        return
    station, fc = d[0], d[2]
    tz = station["tz_offset_min"]
    days = (fc.get("forecast", {}).get("daily", []) or [])[:5]
    if len(days) == 0:
        c.text("FORECAST UNAVAILABLE", 2, 15, font = "5x7", color = DIM)
        return
    names = [weekday(dd.get("day_start_local", 0) + 43200, tz) for dd in days]
    highs = [c_to_f(dd.get("air_temp_high", 0.0) or 0.0) for dd in days]
    wi = 0
    for k in range(len(days)):
        if highs[k] > highs[wi]:
            wi = k
    parts = [["WARMEST ", DIM], [names[wi] + " " + str(round_int(highs[wi])), temp_color(highs[wi])]]
    pi = 0
    for k in range(len(days)):
        if (days[k].get("precip_probability", 0) or 0) > (days[pi].get("precip_probability", 0) or 0):
            pi = k
    pp = days[pi].get("precip_probability", 0) or 0
    if pp >= 30:
        parts += [[" / RAIN ", DIM], [names[pi] + " " + str(pp) + "%", "#4FA8FF"]]
    else:
        parts += [[" - MOSTLY DRY", DIM]]
    headline(c, d, parts)
    cw = 188 // 5
    for i, dd in enumerate(days):
        x0 = 2 + i * cw
        name = weekday(dd.get("day_start_local", 0) + 43200, tz)
        col_head(c, x0, cw, name, "#E8B04A" if i == 0 else WHITE, dd.get("precip_probability", 0) or 0)
        mini_icon(c, dd.get("icon", None), x0 + 4, 17)
        hi = c_to_f(dd.get("air_temp_high", 0.0) or 0.0)
        lo = c_to_f(dd.get("air_temp_low", 0.0) or 0.0)
        c.text(str(round_int(hi)), x0 + cw - 4, 13, font = "5x7", color = temp_color(hi), align = "right")
        c.text(str(round_int(lo)), x0 + cw - 4, 22, font = "4x5", color = temp_color(lo), align = "right")
        if i > 0:
            c.line(x0, 7, x0, 29, RULE)
