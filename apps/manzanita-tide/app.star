# Manzanita Tides (64x32)
# NOAA predictions for Garibaldi. Sunset is calculated here.

STATION = "9437540"
LAT = 45.7187
LON = -123.9351

WATER = "#2E9BFF"
RISE = "#4EC3FF"
FALL = "#FFB347"
SUN = "#FF8A3C"
DIM = "#7F8CA8"


def civil_days(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = yy // 400
    yoe = yy - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468


def civil_date(days):
    z = days + 719468
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    return [yoe + era * 400 + (1 if m <= 2 else 0), m, d]


def nth_sunday(y, m, n):
    wd = (civil_days(y, m, 1) + 4) % 7
    return 1 + (7 - wd) % 7 + 7 * (n - 1)


def pacific_offset(utc_min):
    y = civil_date((utc_min - 480) // 1440)[0]
    start = civil_days(y, 3, nth_sunday(y, 3, 2)) * 1440 + 600
    end = civil_days(y, 11, nth_sunday(y, 11, 1)) * 1440 + 540
    return -420 if utc_min >= start and utc_min < end else -480


def sunset_utc(days):
    y = civil_date(days)[0]
    g = 2.0 * math.pi / 365.0 * (days - civil_days(y, 1, 1) + 0.75)
    eq = 229.18 * (0.000075 + 0.001868 * math.cos(g) - 0.032077 * math.sin(g)
                   - 0.014615 * math.cos(2 * g) - 0.040849 * math.sin(2 * g))
    dec = (0.006918 - 0.399912 * math.cos(g) + 0.070257 * math.sin(g)
           - 0.006758 * math.cos(2 * g) + 0.000907 * math.sin(2 * g)
           - 0.002697 * math.cos(3 * g) + 0.00148 * math.sin(3 * g))
    lat = math.radians(LAT)
    x = (math.cos(math.radians(90.833)) / (math.cos(lat) * math.cos(dec))
         - math.tan(lat) * math.tan(dec))
    ha = math.degrees(math.acos(x))
    return days * 1440 + int(720 - 4 * (LON - ha) - eq + 0.5)


def clock(mins):
    m = mins % 1440
    h = (m // 60) % 12
    return [str(12 if h == 0 else h) + ":" + fmt.pad(m % 60),
            "AM" if m < 720 else "PM"]


def short(mins):
    t = clock(mins)
    return t[0] + t[1][0]


def feet(v):
    n = int(abs(v) * 10 + 0.5)
    return ("-" if v < 0 and n > 0 else "") + str(n // 10) + "." + str(n % 10) + "FT"


def get_tides(now):
    d = civil_date(now // 1440 - 1)
    r = http.get("https://api.tidesandcurrents.noaa.gov/api/prod/datagetter",
                 params = {"product": "predictions", "application": "glance",
                           "datum": "MLLW", "station": STATION,
                           "time_zone": "lst_ldt", "units": "english",
                           "interval": "hilo", "format": "json",
                           "begin_date": str(d[0]) + fmt.pad(d[1]) + fmt.pad(d[2]),
                           "range": "96"},
                 ttl_seconds = 21600)
    if r["status_code"] != 200 or type(r["json"]) != "dict":
        return []
    out = []
    for row in r["json"].get("predictions", []) or []:
        t = str(row.get("t", ""))
        if len(t) < 16 or not row.get("v"):
            continue
        mins = (civil_days(int(t[0:4]), int(t[5:7]), int(t[8:10])) * 1440
                + int(t[11:13]) * 60 + int(t[14:16]))
        out.append([mins, float(row["v"]), str(row.get("type", "")) == "H"])
    return out


def local_now(ctx):
    utc = ctx.now.unix // 60
    return utc + pacific_offset(utc)


def header(c):
    c.text("MANZANITA", 1, 1, font = "4x5", color = "white")
    tops = [5, 4, 4, 3, 2, 2, 1, 1, 0, 0, 1, 1, 2, 4]
    for i in range(len(tops)):
        c.line(49 + i, tops[i], 49 + i, 5, "#2FA35A")
    c.line(47, 6, 63, 6, WATER)


def offline(c):
    c.text("NO TIDES", 32, 11, font = "6x8", color = FALL, align = "center")
    c.text("CHECK WIFI", 32, 23, font = "4x5", color = DIM, align = "center")


def next_tide(c, ctx):
    c.fill("black")
    header(c)
    now = local_now(ctx)
    prev = None
    nxt = None
    for t in get_tides(now):
        if t[0] > now:
            nxt = t
            break
        prev = t
    if nxt == None:
        offline(c)
        return

    high = nxt[2]
    col = RISE if high else FALL
    t = clock(nxt[0])
    c.text(t[0], 52, 8, font = "10x16", color = "white", align = "right")
    for i in range(5):
        y = 9 + i if high else 13 - i
        c.line(58 - i, y, 58 + i, y, col)
    c.text(t[1], 54, 18, font = "4x5", color = DIM)
    c.text(("HIGH " if high else "LOW ") + feet(nxt[1]), 1, 26, font = "4x5",
           color = col)

    if prev != None:
        f = (now - prev[0]) / float(nxt[0] - prev[0])
        full = (1 - math.cos(math.pi * f)) / 2
        full = full if high else 1 - full
        c.rect(50, 25, 63, 31, outline = "#44506A")
        w = int(full * 12 + 0.5)
        if w > 0:
            c.rect(51, 26, 50 + w, 30, fill = WATER)


def row(c, y, label, value, col):
    c.text(label, 1, y, font = "4x7", color = col)
    c.text(value, 63, y, font = "5x7", color = "white", align = "right")


def ahead(c, ctx):
    c.fill("black")
    header(c)
    now = local_now(ctx)
    hi = None
    lo = None
    for t in get_tides(now):
        if t[0] > now:
            if t[2] and hi == None:
                hi = t
            if not t[2] and lo == None:
                lo = t
    rows = [["HIGH", hi, RISE], ["LOW", lo, FALL]]
    if hi != None and lo != None and lo[0] < hi[0]:
        rows = [rows[1], rows[0]]
    y = 8
    for r in rows:
        row(c, y, r[0], short(r[1][0]) if r[1] != None else "--", r[2])
        y += 8

    utc = ctx.now.unix // 60
    s = sunset_utc(now // 1440)
    if s <= utc:
        s = sunset_utc(now // 1440 + 1)
    row(c, 24, "SUNSET", short(s + pacific_offset(s)), SUN)
