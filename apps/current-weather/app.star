WEEKDAY_NAMES = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
CARDINAL_NAMES = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
CARDINAL_VECTORS = [
    (0, -8),
    (6, -6),
    (8, 0),
    (6, 6),
    (0, 8),
    (-6, 6),
    (-8, 0),
    (-6, -6),
]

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


# ---- pure-math / formatting helpers (no round(), no %-width specifiers, no while) ----

def civil_from_days(z):
    # Howard Hinnant's days-since-epoch -> (year, month, day). z = days since 1970-01-01.
    z = z + 719468
    era = (z // 146097) if z >= 0 else ((z - 146096) // 146097)
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = (mp + 3) if mp < 10 else (mp - 9)
    if m <= 2:
        y = y + 1
    return (y, m, d)


def days_from_civil(y, m, d):
    yy = (y - 1) if m <= 2 else y
    era = (yy // 400) if yy >= 0 else ((yy - 399) // 400)
    yoe = yy - era * 400
    mm = (m + 9) if m <= 2 else (m - 3)
    doy = (153 * mm + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


def compass_index(deg):
    return int((deg + 22.5) // 45) % 8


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


def format2(value):
    sign = "-" if value < 0 else ""
    cents = round_int(abs(value) * 100)
    whole = cents // 100
    frac = cents % 100
    return sign + str(whole) + "." + pad_int(frac, 2)


def format4(value):
    sign = "-" if value < 0 else ""
    units = round_int(abs(value) * 10000)
    whole = units // 10000
    frac = units % 10000
    return sign + str(whole) + "." + pad_int(frac, 4)


def zip_str(v):
    if type(v) == "int":
        # A number input the user cleared arrives as 0. Treat that as unset so
        # main() shows "SET ZIP OR LAT/LON" rather than looking up "00000" and
        # reporting the far more alarming "ZIP LOOKUP FAILED".
        if v <= 0:
            return ""
        return pad_int(v, 5)
    return str(v).strip()


def time_of_day_str(iso_time):
    hour24 = int(iso_time[11:13])
    minute = int(iso_time[14:16])
    ampm = "AM" if hour24 < 12 else "PM"
    hour12 = hour24 % 12
    if hour12 == 0:
        hour12 = 12
    return str(hour12) + ":" + pad_int(minute, 2) + " " + ampm


def date_from_iso(iso_time):
    return (int(iso_time[0:4]), int(iso_time[5:7]), int(iso_time[8:10]))


def wmo_to_cond(code):
    if code == 0 or code == 1:
        return "Clear"
    elif code == 3:
        return "Clouds"
    elif code == 45 or code == 48:
        return "Fog"
    elif code in (51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82):
        return "Rain"
    elif code in (71, 73, 75, 77, 85, 86):
        return "Snow"
    elif code in (95, 96, 99):
        return "Thunderstorm"
    else:
        return "Clouds"


def sum_precip(values):
    total = 0.0
    for v in values:
        if v != None:
            total += v
    return total


# ---- network (all keyless) ----

def fetch_zip_geo(zip):
    return http.get("https://api.zippopotam.us/us/" + zip, ttl_seconds=2592000)


def fetch_weather(lat, lon):
    return http.get(
        "https://api.open-meteo.com/v1/forecast",
        params={
            "latitude": lat,
            "longitude": lon,
            "current": "temperature_2m,apparent_temperature,weather_code,is_day,wind_speed_10m,wind_direction_10m,wind_gusts_10m,uv_index,relative_humidity_2m,dew_point_2m,pressure_msl",
            "daily": "weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max",
            "temperature_unit": "fahrenheit",
            "wind_speed_unit": "mph",
            "timezone": "auto",
            "forecast_days": "4",
        },
        ttl_seconds=3600,
    )


def fetch_air_quality(lat, lon):
    return http.get(
        "https://air-quality-api.open-meteo.com/v1/air-quality",
        params={"latitude": lat, "longitude": lon, "current": "us_aqi", "timezone": "auto"},
        ttl_seconds=3600,
    )


def fetch_precip_recent(lat, lon, past_days):
    return http.get(
        "https://api.open-meteo.com/v1/forecast",
        params={
            "latitude": lat,
            "longitude": lon,
            "daily": "precipitation_sum",
            "past_days": str(past_days),
            "forecast_days": "1",
            "timezone": "auto",
            "precipitation_unit": "inch",
        },
        ttl_seconds=3600,
    )


def fetch_precip_archive(lat, lon, start_date, end_date):
    return http.get(
        "https://archive-api.open-meteo.com/v1/archive",
        params={
            "latitude": lat,
            "longitude": lon,
            "daily": "precipitation_sum",
            "start_date": start_date,
            "end_date": end_date,
            "timezone": "auto",
            "precipitation_unit": "inch",
        },
        ttl_seconds=21600,
    )


def fetch_pressure_history(lat, lon):
    return http.get(
        "https://api.open-meteo.com/v1/forecast",
        params={
            "latitude": lat,
            "longitude": lon,
            "hourly": "pressure_msl",
            "past_days": "1",
            "forecast_days": "1",
            "timezone": "auto",
        },
        ttl_seconds=3600,
    )


def pressure_trend(lat, lon, current_iso_time):
    resp = fetch_pressure_history(lat, lon)
    if resp["status_code"] != 200:
        return None

    hourly = resp["json"]["hourly"]
    times = hourly["time"]
    pressures = hourly["pressure_msl"]

    current_hour = current_iso_time[0:13]
    idx = -1
    for i in range(len(times)):
        if times[i][0:13] == current_hour:
            idx = i
            break
    if idx == -1 or idx < 3:
        return None

    now_p = pressures[idx]
    past_p = pressures[idx - 3]
    if now_p == None or past_p == None:
        return None

    diff = now_p - past_p
    if diff >= 1.0:
        return "rising"
    elif diff <= -1.0:
        return "falling"
    else:
        return "flat"


def fetch_alerts(lat, lon):
    return http.get(
        "https://api.weather.gov/alerts/active",
        params={"point": str(lat) + "," + str(lon)},
        headers={"User-Agent": "GDN-Weather-App (glance-led-panel)", "Accept": "application/geo+json"},
        ttl_seconds=3600,
    )


def alert_color(event):
    if "Warning" in event:
        return "red"
    elif "Watch" in event:
        return "#FF8800"
    elif "Advisory" in event:
        return "amber"
    else:
        return "#3399FF"


def get_alert_features(lat, lon):
    resp = fetch_alerts(lat, lon)
    if resp["status_code"] != 200:
        return []
    return resp["json"].get("features", [])


def resolve_location(zip):
    resp = fetch_zip_geo(zip)
    if resp["status_code"] != 200:
        return None
    places = resp["json"].get("places", [])
    if len(places) == 0:
        return None
    place = places[0]
    city = place["place name"] + ", " + place["state abbreviation"]
    return {"city": city, "lat": place["latitude"], "lon": place["longitude"]}


def trim_zeros(v):
    # "36.2000" -> "36.2", "-75.0000" -> "-75" (display only)
    if "." not in v:
        return v
    v = v.rstrip("0")
    return v.rstrip(".")

def get_location(c, ctx):
    lat_in = ctx.inputs.get("lat", "")
    lon_in = ctx.inputs.get("lon", "")
    lat_s = str(lat_in).strip() if lat_in != None else ""
    lon_s = str(lon_in).strip() if lon_in != None else ""

    if lat_s and lon_s:
        c.fill("#000000")
        lat_r = format4(float(lat_s))
        lon_r = format4(float(lon_s))
        # coordinates name themselves: a nearest-town lookup can pick a
        # neighboring town
        return {"city": trim_zeros(lat_r) + ", " + trim_zeros(lon_r), "lat": lat_r, "lon": lon_r}

    zip = zip_str(ctx.inputs.get("zip", ""))
    if not zip:
        draw_error(c, "set zip or lat/lon")
        return None

    loc = resolve_location(zip)
    c.fill("#000000")
    if loc == None:
        draw_error(c, "zip lookup failed")
        return None
    return loc


# ---- drawing helpers ----

def draw_header(c, city, time_str):
    c.text(city.upper(), 2, 1, font = "4x5", color = "white", align = "left")
    c.text(time_str.upper(), 126, 1, font = "4x5", color = "white", align = "right")
    c.line(0, 7, 127, 7, "#333333")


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


def draw_bolt(c, x, y):
    c.line(x + 11, y + 9, x + 8, y + 15, "amber")
    c.line(x + 8, y + 15, x + 12, y + 15, "amber")
    c.line(x + 12, y + 15, x + 9, y + 21, "amber")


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
    elif cond == "Rain":
        draw_cloud(c, x, y, "#888888")
        draw_rain(c, x, y)
    elif cond == "Thunderstorm":
        draw_cloud(c, x, y, "#666666")
        draw_bolt(c, x, y)
    elif cond == "Snow":
        draw_cloud(c, x, y, "#AAAAAA")
        draw_snow(c, x, y)
    elif cond == "Clouds":
        draw_cloud(c, x, y, "#AAAAAA")
    else:
        draw_cloud(c, x, y, "#999999")


def draw_mini_sun(c, x, y):
    c.bitmap(MINI_SUN_BITMAP, x, y, "amber")


def draw_mini_cloud(c, x, y, color):
    c.bitmap(MINI_CLOUD_BITMAP, x, y, color)


def draw_mini_rain(c, x, y):
    c.line(x + 3, y + 6, x + 2, y + 8, "#3399FF")
    c.line(x + 8, y + 6, x + 7, y + 8, "#3399FF")


def draw_mini_snow(c, x, y):
    c.pixel(x + 3, y + 7, "white")
    c.pixel(x + 8, y + 7, "white")
    c.pixel(x + 5, y + 8, "white")


def draw_mini_bolt(c, x, y):
    c.line(x + 7, y + 6, x + 5, y + 8, "amber")
    c.line(x + 5, y + 8, x + 8, y + 8, "amber")


def draw_mini_icon(c, cond, x, y):
    if cond == "Clear":
        draw_mini_sun(c, x + 1, y)
    elif cond == "Rain":
        draw_mini_cloud(c, x, y, "#888888")
        draw_mini_rain(c, x, y)
    elif cond == "Thunderstorm":
        draw_mini_cloud(c, x, y, "#666666")
        draw_mini_bolt(c, x, y)
    elif cond == "Snow":
        draw_mini_cloud(c, x, y, "#AAAAAA")
        draw_mini_snow(c, x, y)
    elif cond == "Clouds":
        draw_mini_cloud(c, x, y, "#AAAAAA")
    else:
        draw_mini_cloud(c, x, y, "#999999")


def draw_compass(c, cx, cy, deg):
    c.rect(cx - 9, cy - 9, cx + 9, cy + 9, outline = "#555555")

    c.text("N".upper(), cx, cy - 9 + 1, font = "4x5", color = "#888888", align = "center")
    c.text("S".upper(), cx, cy + 9 - 6, font = "4x5", color = "#888888", align = "center")
    c.text("E".upper(), cx + 6, cy - 2, font = "4x5", color = "#888888", align = "center")
    c.text("W".upper(), cx - 6, cy - 2, font = "4x5", color = "#888888", align = "center")

    idx = compass_index(deg)
    dx, dy = CARDINAL_VECTORS[idx]
    c.line(cx, cy, cx + dx, cy + dy, "red")
    c.pixel(cx + dx, cy + dy, "red")


def draw_gauge(c, label, display_str, value_scaled, max_scaled, color, x0, y0, y1):
    c.text(label.upper(), x0, y0, font = "5x7", color = "white", align = "left")
    c.text(display_str.upper(), x0, y0 + 9, font = "7x12", color = color, align = "left")

    bar_x0 = x0 + 36
    bar_x1 = bar_x0 + 8
    c.rect(bar_x0, y0, bar_x1, y1, outline = "#555555")

    bar_h = y1 - y0
    fill_h = (bar_h * value_scaled) // max_scaled
    if fill_h > bar_h:
        fill_h = bar_h
    if fill_h < 0:
        fill_h = 0
    if fill_h > 0:
        fill_top = y1 - fill_h
        c.rect(bar_x0 + 1, fill_top, bar_x1 - 1, y1 - 1, fill = color)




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


def humidity_color(h):
    if h < 20:
        return "#0066FF"
    elif h < 30:
        return "#00AAFF"
    elif h < 50:
        return "#33CC66"
    elif h < 60:
        return "amber"
    elif h < 70:
        return "#FF8800"
    elif h < 80:
        return "#FF4400"
    else:
        return "#FF0000"


def uv_color(v):
    if v < 3:
        return "green"
    elif v < 6:
        return "amber"
    elif v < 8:
        return "#FF8800"
    elif v < 11:
        return "red"
    else:
        return "#8833CC"


def aqi_color(v):
    if v <= 50:
        return "green"
    elif v <= 100:
        return "amber"
    elif v <= 150:
        return "#FF8800"
    elif v <= 200:
        return "red"
    elif v <= 300:
        return "#8833CC"
    else:
        return "#660033"


# ---- 192 layout ----
# Big numbers, few of them: one or two readings per page in large type,
# with the city and time on NOW only. Each page is boxed (sides + bottom) so
# pages don't run together as the device scrolls.

BG = "#000000"
DIM = "#8A93A8"
WHITE = "#F4F7FF"
FRAME = "#2D6BFF"
RX = 189

def frame(c):
    c.line(0, 0, 0, 31, FRAME)
    c.line(191, 0, 191, 31, FRAME)
    c.line(0, 31, 191, 31, FRAME)

def draw_error(c, msg):
    c.fill(BG)
    c.text(msg.upper(), 4, 12, font = "5x7", color = "red", align = "left")
    frame(c)

def load_page(c, ctx):
    # [location, open-meteo json] or None (error already drawn). Draws the
    # page box; only NOW shows the city and time.
    loc = get_location(c, ctx)
    if loc == None:
        frame(c)
        return None
    resp = fetch_weather(loc["lat"], loc["lon"])
    if resp["status_code"] != 200:
        draw_error(c, "weather error")
        return None
    c.fill(BG)
    frame(c)
    return [loc, resp["json"]]

def label(c, text, x, y, align = "left"):
    c.text(text, x, y, font = "4x5", color = DIM, align = align)

def cond_word(code, is_day):
    if code == 0:
        return "CLEAR" if not is_day else "SUNNY"
    if code == 1:
        return "MOSTLY CLEAR" if not is_day else "MOSTLY SUNNY"
    if code == 2:
        return "PARTLY CLOUDY"
    if code == 3:
        return "CLOUDY"
    if code in (45, 48):
        return "FOG"
    if code in (51, 53, 55, 56, 57):
        return "DRIZZLE"
    if code in (61, 63, 66):
        return "RAIN"
    if code in (65, 67):
        return "HEAVY RAIN"
    if code in (71, 73, 77):
        return "SNOW"
    if code == 75:
        return "HEAVY SNOW"
    if code in (80, 81, 82):
        return "SHOWERS"
    if code in (85, 86):
        return "SNOW SHOWERS"
    if code in (95, 96, 99):
        return "T-STORMS"
    return "CLOUDY"

def wind_word(mph):
    for lim, word in [[1, "CALM"], [8, "LIGHT"], [13, "BREEZY"], [19, "BREEZY"], [25, "WINDY"], [39, "VERY WINDY"]]:
        if mph < lim:
            return word
    return "STORMY"

def aqi_word(v):
    for lim, word in [[51, "GOOD"], [101, "MODERATE"], [151, "SENSITIVE"], [201, "UNHEALTHY"], [301, "VERY BAD"]]:
        if v < lim:
            return word
    return "HAZARDOUS"

def uv_word(v):
    for lim, word in [[3, "LOW"], [6, "MODERATE"], [8, "HIGH"], [11, "VERY HIGH"]]:
        if v < lim:
            return word
    return "EXTREME"

def weekday_of(iso):
    y, m, d = date_from_iso(iso)
    return WEEKDAY_NAMES[(days_from_civil(y, m, d) + 4) % 7]

# ---- pages ----

RULE = "#1E2638"

def unit_after(c, value_font, text, x, y, color, unit):
    # big number with a small unit tucked at its lower right; text centered at x
    tw = c.text_width(text, value_font)
    uw = c.text_width(unit, "4x5") + 1 if unit else 0
    left = x - (tw + uw) // 2
    c.text(text, left, y, font = value_font, color = color)
    if unit:
        h = 15 if value_font == "10x16" else 24
        c.text(unit, left + tw + 1, y + h - 5, font = "4x5", color = color)

def num_word(c, num, word, cx, color):
    # big number with its category word beside it, centered as a pair
    nw = c.text_width(num, "10x16")
    left = cx - (nw + 4 + c.text_width(word, "5x7")) // 2
    c.text(num, left, 11, font = "10x16", color = color)
    c.text(word, left + nw + 4, 19, font = "5x7", color = color)

def format1(v):
    t = round_int(v * 10)
    return str(t // 10) + "." + str(t % 10)

def current(c, ctx):
    d = load_page(c, ctx)
    if d == None:
        return
    loc, cur, daily = d[0], d[1]["current"], d[1]["daily"]
    temp = cur.get("temperature_2m", None)
    code = cur.get("weather_code", 3)
    is_day = cur.get("is_day", 1) == 1
    cond = wmo_to_cond(code)
    if cond == "Clear" and not is_day:
        draw_moon(c, 7, 13)
    else:
        draw_icon(c, cond, 4, 13)
    if temp == None:
        c.text("--", 30, 6, font = "16x24", color = DIM)
    else:
        ts = str(round_int(temp))
        c.text(ts, 30, 6, font = "16x24", color = temp_color(temp))
        c.text("F", 30 + c.text_width(ts, "16x24") + 2, 7, font = "5x7", color = temp_color(temp))
    c.line(98, 8, 98, 29, RULE)
    # header: city at the left, time at the right; then sky, feels, high / low
    t = time_of_day_str(cur["time"])
    c.text(t, RX, 0, font = "4x5", color = DIM, align = "right")
    city = loc["city"].upper()
    room = RX - c.text_width(t, "4x5") - 6 - 3
    for _ in range(len(city)):
        if c.text_width(city, "4x5") <= room:
            break
        city = city[:-1]
    c.text(city.strip(), 3, 0, font = "4x5", color = WHITE)
    c.text(cond_word(code, is_day), RX, 7, font = "5x7", color = WHITE, align = "right")
    feels = cur.get("apparent_temperature", None)
    if feels != None:
        label(c, "FEELS LIKE", 102, 16)
        c.text(str(round_int(feels)), RX, 15, font = "5x7", color = temp_color(feels), align = "right")
    hi = daily["temperature_2m_max"][0]
    lo = daily["temperature_2m_min"][0]
    if hi != None and lo != None:
        label(c, "HIGH / LOW", 102, 24)
        los = str(round_int(lo))
        c.text(los, RX, 23, font = "5x7", color = temp_color(lo), align = "right")
        sx = RX - c.text_width(los, "5x7") - 2
        c.text("/", sx, 23, font = "5x7", color = DIM, align = "right")
        c.text(str(round_int(hi)), sx - c.text_width("/", "5x7") - 2, 23, font = "5x7", color = temp_color(hi), align = "right")

def conditions(c, ctx):
    d = load_page(c, ctx)
    if d == None:
        return
    cur = d[1]["current"]
    hum = cur.get("relative_humidity_2m", None)
    dew = cur.get("dew_point_2m", None)
    label(c, "HUMIDITY", 48, 3, "center")
    if hum != None:
        unit_after(c, "10x16", str(round_int(hum)), 48, 11, humidity_color(hum), "%")
    c.line(96, 2, 96, 29, RULE)
    label(c, "DEW POINT", 144, 3, "center")
    if dew != None:
        unit_after(c, "10x16", str(round_int(dew)), 144, 11, temp_color(dew), "F")

def wind(c, ctx):
    d = load_page(c, ctx)
    if d == None:
        return
    cur = d[1]["current"]
    mph = cur.get("wind_speed_10m", 0.0) or 0.0
    gust = cur.get("wind_gusts_10m", None)
    deg = cur.get("wind_direction_10m", 0) or 0
    if mph < 1:
        label(c, "WIND", 4, 3)
        c.text("CALM", 4, 11, font = "10x16", color = WHITE)
    else:
        ms = str(round_int(mph))
        c.text(ms, 4, 4, font = "16x24", color = "#4FA8FF")
        x = 4 + c.text_width(ms, "16x24") + 2
        c.text("WIND", x, 5, font = "4x5", color = DIM)
        c.text("MPH", x, 22, font = "5x7", color = "#4FA8FF")
        label(c, "FROM", 92, 3, "center")
        c.text(CARDINAL_NAMES[compass_index(deg)], 92, 11, font = "10x16", color = WHITE, align = "center")
    c.line(110, 2, 110, 29, RULE)
    label(c, "GUSTS", 150, 3, "center")
    if gust != None:
        unit_after(c, "10x16", str(round_int(gust)), 150, 11, "#4FA8FF" if gust >= 1 else WHITE, "MPH")

def rainfall(c, ctx):
    d = load_page(c, ctx)
    if d == None:
        return
    loc, cur = d[0], d[1]["current"]
    year, month, day = date_from_iso(cur["time"])
    local_days = days_from_civil(year, month, day)
    day_of_year = local_days - days_from_civil(year, 1, 1)
    recent_days = day_of_year if day_of_year <= 92 else 92
    if recent_days < day - 1:
        recent_days = day - 1
    today_total, month_total, year_total = 0.0, 0.0, 0.0
    recent = fetch_precip_recent(loc["lat"], loc["lon"], recent_days)
    if recent["status_code"] == 200:
        values = recent["json"]["daily"]["precipitation_sum"]
        year_total = sum_precip(values)
        month_total = sum_precip(values[len(values) - day:] if len(values) >= day else values)
        if len(values) > 0 and values[-1] != None:
            today_total = values[-1]
    if day_of_year > 92:
        oy, om, od = civil_from_days(local_days - 93)
        arch = fetch_precip_archive(loc["lat"], loc["lon"], pad_int(year, 4) + "-01-01", pad_int(oy, 4) + "-" + pad_int(om, 2) + "-" + pad_int(od, 2))
        if arch["status_code"] == 200:
            year_total += sum_precip(arch["json"]["daily"]["precipitation_sum"])
    months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
    for i, row in enumerate([["RAIN TODAY", today_total], [months[month - 1] + " RAIN", month_total], [str(year) + " RAIN", year_total]]):
        cx = 2 + i * 62 + 31
        label(c, row[0], cx, 3, "center")
        unit_after(c, "10x16", format2(row[1]) if row[1] < 10 else format1(row[1]), cx, 11, "#4FA8FF" if row[1] > 0 else WHITE, "IN")
        if i > 0:
            c.line(2 + i * 62, 2, 2 + i * 62, 29, RULE)

def uv_aqi(c, ctx):
    d = load_page(c, ctx)
    if d == None:
        return
    loc, cur = d[0], d[1]["current"]
    uv = cur.get("uv_index", 0.0) or 0.0
    aqi = None
    aq = fetch_air_quality(loc["lat"], loc["lon"])
    if aq["status_code"] == 200:
        aqi = aq["json"]["current"].get("us_aqi", None)
    label(c, "UV INDEX", 48, 3, "center")
    num_word(c, str(round_int(uv)), uv_word(uv), 48, uv_color(uv))
    c.line(96, 2, 96, 29, RULE)
    label(c, "AIR QUALITY", 144, 3, "center")
    if aqi != None:
        num_word(c, str(round_int(aqi)), aqi_word(aqi), 144, aqi_color(aqi))
    else:
        c.text("N/A", 144, 13, font = "5x7", color = DIM, align = "center")

def forecast(c, ctx):
    d = load_page(c, ctx)
    if d == None:
        return
    daily = d[1]["daily"]
    cw = 188 // 4
    probs = daily.get("precipitation_probability_max", []) or []
    for i in range(4):
        if i >= len(daily["time"]):
            break
        x0 = 2 + i * cw
        name = "TODAY" if i == 0 else weekday_of(daily["time"][i])
        p = probs[i] if i < len(probs) else None
        ps = (str(p) + "%") if p != None and p >= 20 else ""
        w = c.text_width(name, "4x5") + ((3 + c.text_width(ps, "4x5")) if ps else 0)
        nx = x0 + (cw - w) // 2 + 1
        c.text(name, nx, 2, font = "4x5", color = "#E8B04A" if i == 0 else WHITE)
        if ps:
            c.text(ps, nx + c.text_width(name, "4x5") + 3, 2, font = "4x5", color = "#4FA8FF")
        draw_mini_icon(c, wmo_to_cond(daily["weather_code"][i]), x0 + 4, 14)
        hi, lo = daily["temperature_2m_max"][i], daily["temperature_2m_min"][i]
        if hi != None:
            c.text(str(round_int(hi)), x0 + cw - 4, 10, font = "7x12", color = temp_color(hi), align = "right")
        if lo != None:
            c.text(str(round_int(lo)), x0 + cw - 4, 22, font = "5x7", color = temp_color(lo), align = "right")
        if i > 0:
            c.line(x0, 2, x0, 29, RULE)

def alert_rank(event):
    # NWS hazard-map priority (1 = most urgent) and color; unlisted events last
    return NWS_HAZARDS.get(event.upper(), [999, "#C0C0C0"])

def led_color(hexc):
    # Some NWS map colors (dark red, maroon...) are too dim on an LED panel;
    # lift those to a readable brightness, keeping the hue.
    r, g, b = hex_to_rgb_cw(hexc)
    m = max(r, g, b)
    if m >= 170 or m == 0:
        return hexc
    k = 200.0 / m
    return rgb_hex_cw(min(255, int(r * k)), min(255, int(g * k)), min(255, int(b * k)))

HEXD = "0123456789ABCDEF"

def hex_to_rgb_cw(h):
    h = h.lstrip("#").upper()
    v = [HEXD.index(ch) for ch in h.elems()]
    return v[0] * 16 + v[1], v[2] * 16 + v[3], v[4] * 16 + v[5]

def rgb_hex_cw(r, g, b):
    return "#" + HEXD[r // 16] + HEXD[r % 16] + HEXD[g // 16] + HEXD[g % 16] + HEXD[b // 16] + HEXD[b % 16]

def until_str(iso, now_iso):
    # "TIL 6:45 PM" today, "TIL SAT 6 AM" another day
    if not iso:
        return ""
    t = time_of_day_str(iso).replace(":00 ", " ")
    if iso[0:10] == now_iso[0:10]:
        return "TIL " + t
    return "TIL " + weekday_of(iso) + " " + t

def alerts(c, ctx):
    d = load_page(c, ctx)
    if d == None:
        return
    loc, now_iso = d[0], d[1]["current"]["time"]
    label(c, "NWS ALERTS", 3, 1)
    feats = get_alert_features(loc["lat"], loc["lon"])
    # one entry per event type (NWS often sends the same alert for several
    # segments), most urgent first by the NWS hazard-map priority
    seen = {}
    items = []
    for f in feats:
        p = f.get("properties", {})
        ev = str(p.get("event", "ALERT")).upper()
        if ev in seen:
            continue
        seen[ev] = True
        rank = alert_rank(ev)
        items.append([rank[0], ev, led_color(rank[1]), p.get("ends", None) or p.get("expires", None)])
    items = sorted(items, key = lambda it: it[0])
    if len(items) == 0:
        c.text("NONE ACTIVE", 96, 12, font = "7x12", color = "#4ADE80", align = "center")
        return
    if len(items) > 2:
        c.text("+" + str(len(items) - 2) + " MORE", RX, 1, font = "4x5", color = DIM, align = "right")
    if len(items) == 1:
        ev, col, ends = items[0][1], items[0][2], items[0][3]
        f = "7x12" if c.text_width(ev, "7x12") <= 184 else "5x7"
        c.text(ev, 96, 10 if f == "7x12" else 12, font = f, color = col, align = "center")
        c.text(until_str(ends, now_iso), 96, 23, font = "5x7", color = WHITE, align = "center")
        return
    for i in range(2):
        ev, col, ends = items[i][1], items[i][2], items[i][3]
        y = 9 + i * 11
        u = until_str(ends, now_iso)
        c.text(u, RX, y + 1, font = "4x5", color = WHITE, align = "right")
        room = RX - c.text_width(u, "4x5") - 6 - 3
        f = "5x7" if c.text_width(ev, "5x7") <= room else "4x5"
        while_ev = ev
        for _ in range(len(ev)):
            if c.text_width(while_ev, f) <= room:
                break
            while_ev = while_ev[:-1]
        c.text(while_ev.strip(), 3, y if f == "5x7" else y + 1, font = f, color = col)

NWS_HAZARDS = {
    "TSUNAMI WARNING": [1, "#FD6347"],
    "TORNADO WARNING": [2, "#FF0000"],
    "EXTREME WIND WARNING": [3, "#FF8C00"],
    "SEVERE THUNDERSTORM WARNING": [4, "#FFA500"],
    "FLASH FLOOD WARNING": [5, "#8B0000"],
    "FLASH FLOOD STATEMENT": [6, "#8B0000"],
    "SEVERE WEATHER STATEMENT": [7, "#00FFFF"],
    "SHELTER IN PLACE WARNING": [8, "#FA8072"],
    "EVACUATION IMMEDIATE": [9, "#7FFF00"],
    "CIVIL DANGER WARNING": [10, "#FFB6C1"],
    "NUCLEAR POWER PLANT WARNING": [11, "#4B0082"],
    "RADIOLOGICAL HAZARD WARNING": [12, "#4B0082"],
    "HAZARDOUS MATERIALS WARNING": [13, "#4B0082"],
    "FIRE WARNING": [14, "#A0522D"],
    "CIVIL EMERGENCY MESSAGE": [15, "#FFB6C1"],
    "LAW ENFORCEMENT WARNING": [16, "#C0C0C0"],
    "STORM SURGE WARNING": [17, "#B524F7"],
    "HURRICANE FORCE WIND WARNING": [18, "#CD5C5C"],
    "HURRICANE WARNING": [19, "#DC143C"],
    "TYPHOON WARNING": [20, "#DC143C"],
    "SPECIAL MARINE WARNING": [21, "#FFA500"],
    "BLIZZARD WARNING": [22, "#FF4500"],
    "SNOW SQUALL WARNING": [23, "#C71585"],
    "ICE STORM WARNING": [24, "#8B008B"],
    "HEAVY FREEZING SPRAY WARNING": [25, "#00BFFF"],
    "WINTER STORM WARNING": [26, "#FF69B4"],
    "LAKE EFFECT SNOW WARNING": [27, "#008B8B"],
    "DUST STORM WARNING": [28, "#FFE4C4"],
    "BLOWING DUST WARNING": [29, "#FFE4C4"],
    "HIGH WIND WARNING": [30, "#DAA520"],
    "TROPICAL STORM WARNING": [31, "#B22222"],
    "STORM WARNING": [32, "#9400D3"],
    "TSUNAMI ADVISORY": [33, "#D2691E"],
    "TSUNAMI WATCH": [34, "#FF00FF"],
    "AVALANCHE WARNING": [35, "#1E90FF"],
    "EARTHQUAKE WARNING": [36, "#8B4513"],
    "VOLCANO WARNING": [37, "#2F4F4F"],
    "ASHFALL WARNING": [38, "#A9A9A9"],
    "FLOOD WARNING": [39, "#00FF00"],
    "COASTAL FLOOD WARNING": [40, "#228B22"],
    "LAKESHORE FLOOD WARNING": [41, "#228B22"],
    "ASHFALL ADVISORY": [42, "#696969"],
    "HIGH SURF WARNING": [43, "#228B22"],
    "EXTREME HEAT WARNING": [44, "#C71585"],
    "TORNADO WATCH": [45, "#FFFF00"],
    "SEVERE THUNDERSTORM WATCH": [46, "#DB7093"],
    "FLASH FLOOD WATCH": [47, "#2E8B57"],
    "GALE WARNING": [48, "#DDA0DD"],
    "FLOOD STATEMENT": [49, "#00FF00"],
    "EXTREME COLD WARNING": [50, "#0000FF"],
    "FREEZE WARNING": [51, "#483D8B"],
    "RED FLAG WARNING": [52, "#FF1493"],
    "STORM SURGE WATCH": [53, "#DB7FF7"],
    "HURRICANE WATCH": [54, "#FF00FF"],
    "HURRICANE FORCE WIND WATCH": [55, "#9932CC"],
    "TYPHOON WATCH": [56, "#FF00FF"],
    "TROPICAL STORM WATCH": [57, "#F08080"],
    "STORM WATCH": [58, "#FFE4B5"],
    "TROPICAL CYCLONE LOCAL STATEMENT": [59, "#FFE4B5"],
    "WINTER WEATHER ADVISORY": [60, "#7B68EE"],
    "AVALANCHE ADVISORY": [61, "#CD853F"],
    "COLD WEATHER ADVISORY": [62, "#AFEEEE"],
    "HEAT ADVISORY": [63, "#FF7F50"],
    "FLOOD ADVISORY": [64, "#00FF7F"],
    "COASTAL FLOOD ADVISORY": [65, "#7CFC00"],
    "LAKESHORE FLOOD ADVISORY": [66, "#7CFC00"],
    "HIGH SURF ADVISORY": [67, "#BA55D3"],
    "DENSE FOG ADVISORY": [68, "#708090"],
    "DENSE SMOKE ADVISORY": [69, "#F0E68C"],
    "SMALL CRAFT ADVISORY": [70, "#D8BFD8"],
    "BRISK WIND ADVISORY": [71, "#D8BFD8"],
    "HAZARDOUS SEAS WARNING": [72, "#D8BFD8"],
    "DUST ADVISORY": [73, "#BDB76B"],
    "BLOWING DUST ADVISORY": [74, "#BDB76B"],
    "LAKE WIND ADVISORY": [75, "#D2B48C"],
    "WIND ADVISORY": [76, "#D2B48C"],
    "FROST ADVISORY": [77, "#6495ED"],
    "FREEZING FOG ADVISORY": [78, "#008080"],
    "FREEZING SPRAY ADVISORY": [79, "#00BFFF"],
    "LOW WATER ADVISORY": [80, "#A52A2A"],
    "LOCAL AREA EMERGENCY": [81, "#C0C0C0"],
    "WINTER STORM WATCH": [82, "#4682B4"],
    "RIP CURRENT STATEMENT": [83, "#40E0D0"],
    "BEACH HAZARDS STATEMENT": [84, "#40E0D0"],
    "GALE WATCH": [85, "#FFC0CB"],
    "AVALANCHE WATCH": [86, "#F4A460"],
    "HAZARDOUS SEAS WATCH": [87, "#483D8B"],
    "HEAVY FREEZING SPRAY WATCH": [88, "#BC8F8F"],
    "FLOOD WATCH": [89, "#2E8B57"],
    "COASTAL FLOOD WATCH": [90, "#66CDAA"],
    "LAKESHORE FLOOD WATCH": [91, "#66CDAA"],
    "HIGH WIND WATCH": [92, "#B8860B"],
    "EXTREME HEAT WATCH": [93, "#800000"],
    "EXTREME COLD WATCH": [94, "#5F9EA0"],
    "FREEZE WATCH": [95, "#00FFFF"],
    "FIRE WEATHER WATCH": [96, "#FFDEAD"],
    "EXTREME FIRE DANGER": [97, "#E9967A"],
    "911 TELEPHONE OUTAGE": [98, "#C0C0C0"],
    "COASTAL FLOOD STATEMENT": [99, "#6B8E23"],
    "LAKESHORE FLOOD STATEMENT": [100, "#6B8E23"],
    "SPECIAL WEATHER STATEMENT": [101, "#FFE4B5"],
    "MARINE WEATHER STATEMENT": [102, "#FFDAB9"],
    "AIR QUALITY ALERT": [103, "#808080"],
    "AIR STAGNATION ADVISORY": [104, "#808080"],
    "HAZARDOUS WEATHER OUTLOOK": [105, "#EEE8AA"],
    "HYDROLOGIC OUTLOOK": [106, "#90EE90"],
    "SHORT TERM FORECAST": [107, "#98FB98"],
    "ADMINISTRATIVE MESSAGE": [108, "#C0C0C0"],
    "TEST": [109, "#F0FFFF"],
    "CHILD ABDUCTION EMERGENCY": [110, "#FFFFFF"],
    "BLUE ALERT": [111, "#FFFFFF"],
}

MOON_BITMAP = [
    [0, 0, 0, 1, 1, 1, 1, 0, 0, 0],
    [0, 0, 1, 1, 1, 1, 0, 0, 0, 0],
    [0, 1, 1, 1, 1, 0, 0, 0, 0, 0],
    [1, 1, 1, 1, 0, 0, 0, 0, 0, 0],
    [1, 1, 1, 1, 0, 0, 0, 0, 0, 0],
    [1, 1, 1, 1, 0, 0, 0, 0, 0, 0],
    [1, 1, 1, 1, 1, 0, 0, 0, 0, 0],
    [0, 1, 1, 1, 1, 1, 0, 0, 0, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 0, 0, 1, 1, 1, 1, 1, 0, 0],
]

def draw_moon(c, x, y):
    c.bitmap(MOON_BITMAP, x, y, "#DDE6F5")
