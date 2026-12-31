# Strava Running Log — 8-page Glance Scroll showcase (1,536x32 total ribbon)
# Page 1: splash (legend: cyan calendar = 4 RECENT, orange crown = TOP 3 + time window)
# Pages 2-5: 4 most recent runs (cyan calendar tile + cyan rail + cyan GPS map)
# Pages 6-8: top 3 ranked runs by Distance, Fastest Pace, Duration, or Elevation
#            over Last Week, Last Month, 3 Months, 6 Months, or Last Year.

STRAVA_ORANGE = "#FC5200"
LIGHT_ORANGE = "#FF965A"
CYAN = "#00D2FF"
CYAN_DARK = "#001C28"
CYAN_GLOW = "#004664"
WHITE = "#FFFFFF"
GRAY = "#A5AFBE"
DEMO_AMBER = "#FFBE00"
MAP_FILL = "#0C121C"
MAP_BORDER = "#303E52"
START_GREEN = "#28E65A"
FINISH_RED = "#FF2828"
GOLD = "#FFC81E"
SILVER = "#C8C8C8"
BRONZE = "#BE6946"

RANK_COLORS = {1: GOLD, 2: SILVER, 3: BRONZE}
RUN_TYPES = {"Run": True, "TrailRun": True, "VirtualRun": True}
MONTHS = ["", "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
PRIVACY_TRIM_M = 350.0

WINDOW_DAYS = {
    "Last Week": 7,
    "Last Month": 30,
    "3 Months": 90,
    "6 Months": 180,
    "Last Year": 365,
}
WINDOW_TAGS = {
    "Last Week": "7D",
    "Last Month": "30D",
    "3 Months": "3M",
    "6 Months": "6M",
    "Last Year": "1Y",
}
SORT_PILLS = {
    "Distance": "LONGEST",
    "Fastest Pace": "FASTEST",
    "Duration": "BY TIME",
    "Elevation": "CLIMBS",
}

CHEVRON_SPRITE = [
    "....AA......",
    "...AAAA.....",
    "...AAAA.....",
    "..AAAAAA....",
    "..AA..AA....",
    ".AAA..AAA...",
    ".AA....AA...",
    ".....BB..BB.",
    ".....BBBBBB.",
    "......BBBB..",
    ".......BB...",
]
CHEVRON_LEGEND = {"A": STRAVA_ORANGE, "B": LIGHT_ORANGE}

CALENDAR_SPRITE = [
    ".#...#.",
    "#######",
    "#.....#",
    "#.#.#.#",
    "#.....#",
    "#.#.#.#",
    "#######",
]

STOPWATCH_SPRITE = [
    "..###..",
    "...#...",
    ".#####.",
    "#..#..#",
    "#..##.#",
    "#.....#",
    ".#####.",
]

BOLT_SPRITE = [
    "...##..",
    "..##...",
    ".##....",
    "#####..",
    "..##...",
    ".##....",
    ".#.....",
]

ROUTE_SPRITE = [
    ".##....",
    ".##.##.",
    "....##.",
    "..###..",
    "..##...",
    "..####.",
    "....##.",
]

CROWN_SPRITE = [
    "#..#..#",
    "##.#.##",
    "#######",
    "#######",
    "#######",
]

# Synthetic demo runs spanning 2d..240d ago with varied distance, pace, time, and climb
DEMO_RUNS = [
    {
        "days_ago": 2,
        "distance_m": 8047.0,     # 5.0 mi fast tempo (6:52/mi)
        "moving_time": 2060,      # 34:20
        "elev_m": 82.0,           # 269 ft
        "date_label": "DEC 29",
        "month": "DEC",
        "day": "29",
        "polyline": "gsqaHtfbjVka@unFqr@_~Fka@odFqr@euE",
    },
    {
        "days_ago": 4,
        "distance_m": 16093.0,    # 10.0 mi steady (7:48/mi)
        "moving_time": 4680,      # 1:18:00
        "elev_m": 245.0,          # 804 ft
        "date_label": "DEC 27",
        "month": "DEC",
        "day": "27",
        "polyline": "_xsaHpu|iVmaB_qC?ccHnvA_qCjlB~pC?bcH{zAnjC",
    },
    {
        "days_ago": 6,
        "distance_m": 11265.0,    # 7.0 mi hill trail (8:50/mi)
        "moving_time": 3710,      # 1:01:50
        "elev_m": 490.0,          # 1,608 ft
        "date_label": "DEC 25",
        "month": "DEC",
        "day": "25",
        "polyline": "o`qaHbu{iVacD??uaEy_@??_rEfbC??y`CpkA?qE~oO",
    },
    {
        "days_ago": 14,
        "distance_m": 21098.0,    # 13.1 mi half marathon (7:15/mi)
        "moving_time": 5705,      # 1:35:05
        "elev_m": 310.0,          # 1,017 ft
        "date_label": "DEC 17",
        "month": "DEC",
        "day": "17",
        "polyline": "ogpaHh_~iVoFq}EobAx`CoFugH_jAjsCnFylI_jAfnBnFmrE",
    },
    {
        "days_ago": 48,
        "distance_m": 28970.0,    # 18.0 mi mountain long run (9:12/mi)
        "moving_time": 9936,      # 2:45:36
        "elev_m": 1120.0,         # 3,675 ft
        "date_label": "NOV 13",
        "month": "NOV",
        "day": "13",
        "polyline": "_xsaHnqsiV_cBx`CnKzeD~bBbd@nvAy`C_cB_kE_hB{eD~a@ksC~vBcJ~u@n~C_cBl~C",
    },
    {
        "days_ago": 115,
        "distance_m": 42195.0,    # 26.2 mi marathon (8:14/mi)
        "moving_time": 12945,     # 3:35:45
        "elev_m": 415.0,          # 1,362 ft
        "date_label": "SEP 07",
        "month": "SEP",
        "day": "7",
        "polyline": "_mqaHdfcjV_uCgnBw|A{eDod@q}Efw@kyFod@uaEfbCmrAfbCfnBod@taEfbCbjCnd@hyFod@p}EguAbcB",
    },
    {
        "days_ago": 210,
        "distance_m": 32200.0,    # 20.0 mi trail ridge (9:05/mi)
        "moving_time": 10900,     # 3:01:40
        "elev_m": 1285.0,         # 4,216 ft
        "date_label": "JUN 04",
        "month": "JUN",
        "day": "4",
        "polyline": "ogpaHdfcjVwQuaEooBwaEod@uaE_jAq}EwQylEfYxlE~iAp}End@taEnoBvaE~MpvD",
    },
]


def _safe_int(s, fallback):
    txt = str(s or "").strip()
    if not txt:
        return fallback
    digits = ""
    for ch in txt.elems():
        if ch >= "0" and ch <= "9":
            digits += ch
        else:
            break
    if not digits:
        return fallback
    return int(digits)


def _clean_text(s):
    out = ""
    for ch in str(s or "").upper().elems():
        if (ch >= "A" and ch <= "Z") or (ch >= "0" and ch <= "9") or ch in " .:-/'#,":
            out += ch
    return out.strip()


def _fit_text(c, text, fonts, max_w):
    t = _clean_text(text)
    for f in fonts:
        if c.text_width(t, f) <= max_w:
            return (f, t)
    f = fonts[-1]
    for n in range(len(t), 0, -1):
        sub = t[:n]
        if c.text_width(sub, f) <= max_w:
            return (f, sub)
    return (f, "")


def _fmt_one_decimal(val):
    tenths = math.round(float(val) * 10.0)
    whole = tenths // 10
    frac = tenths % 10
    return str(whole) + "." + str(frac)


def _fmt_duration(seconds):
    total = int(seconds)
    if total < 0:
        total = 0
    h = total // 3600
    rem = total % 3600
    m = rem // 60
    s = rem % 60
    if h > 0:
        return str(h) + ":" + fmt.pad(m, 2) + ":" + fmt.pad(s, 2)
    return str(m) + ":" + fmt.pad(s, 2)


def _fmt_pace_num(seconds, dist_units):
    if dist_units <= 0.01:
        return "--:--"
    sec_per = math.round(float(seconds) / float(dist_units))
    m = sec_per // 60
    s = sec_per % 60
    return str(m) + ":" + fmt.pad(s, 2)


def _fmt_pace(seconds, dist_units, units):
    return _fmt_pace_num(seconds, dist_units) + "/" + units


def _parse_iso_date(raw):
    s = str(raw or "")
    if len(s) < 10:
        return ("", "", "")
    mo = _safe_int(s[5:7], 0)
    dy = _safe_int(s[8:10], 0)
    if mo < 1 or mo > 12 or dy < 1 or dy > 31:
        return ("", "", "")
    mon = MONTHS[mo]
    return (mon + " " + fmt.pad(dy, 2), mon, str(dy))


def _normalize_act(act):
    if type(act) != "dict":
        return None
    sport = str(act.get("sport_type") or act.get("type") or "")
    if sport and sport not in RUN_TYPES:
        return None
    dist = float(act.get("distance") or 0)
    moving = int(act.get("moving_time") or act.get("elapsed_time") or 0)
    if dist <= 0 or moving <= 0:
        return None
    elev = float(act.get("total_elevation_gain") or 0)
    dt_raw = str(act.get("start_date_local") or act.get("start_date") or "")
    date_label, mon, day = _parse_iso_date(dt_raw)
    m = act.get("map")
    poly = ""
    if type(m) == "dict":
        poly = str(m.get("summary_polyline") or m.get("polyline") or "")
    return {
        "distance_m": dist,
        "moving_time": moving,
        "elev_m": elev,
        "date_label": date_label,
        "month": mon,
        "day": day,
        "start_date_local": dt_raw,
        "polyline": poly,
    }


def _rank_runs(runs, sortby):
    if not runs:
        return []
    if sortby == "Fastest Pace":
        # Prefer runs >= 1 km so tiny GPS blips do not win fastest pace
        eligible = [r for r in runs if r["distance_m"] >= 1000.0]
        pool = eligible if eligible else runs
        return sorted(pool, key=lambda r: float(r["moving_time"]) / float(r["distance_m"]))[:3]
    if sortby == "Duration":
        return sorted(runs, key=lambda r: -r["moving_time"])[:3]
    if sortby == "Elevation":
        return sorted(runs, key=lambda r: (-r["elev_m"], -r["distance_m"]))[:3]
    return sorted(runs, key=lambda r: -r["distance_m"])[:3]


def _get_sortby(ctx):
    val = str(ctx.inputs.get("sortby", "Distance") or "Distance").strip()
    if val in SORT_PILLS:
        return val
    return "Distance"


def _get_window(ctx):
    val = str(ctx.inputs.get("window", "Last Year") or "Last Year").strip()
    if val in WINDOW_DAYS:
        return val
    return "Last Year"


def _load_data(ctx):
    token = str(ctx.inputs.get("apikey", "") or "").strip()
    sortby = _get_sortby(ctx)
    window = _get_window(ctx)
    win_days = WINDOW_DAYS[window]
    win_tag = WINDOW_TAGS[window]

    if not token:
        recent = DEMO_RUNS[:4]
        in_win = [r for r in DEMO_RUNS if r["days_ago"] <= win_days]
        top3 = _rank_runs(in_win, sortby)
        return {
            "status": "demo",
            "recent": recent,
            "top": top3,
            "sortby": sortby,
            "window": window,
            "win_tag": win_tag,
        }

    headers = {"Authorization": "Bearer " + token}
    # 1. Recent activities (cached 1800s to match manifest refresh)
    r1 = http.get(
        "https://www.strava.com/api/v3/athlete/activities",
        headers=headers,
        params={"per_page": "50", "page": "1"},
        ttl_seconds=1800,
    )
    sc = r1["status_code"]
    if sc == 0:
        return {"status": "offline", "head": "STRAVA OFFLINE", "sub": "RETRYING SOON", "sortby": sortby, "win_tag": win_tag}
    if sc == 401 or sc == 403:
        return {"status": "error", "head": "TOKEN EXPIRED", "sub": "REFRESH API KEY", "sortby": sortby, "win_tag": win_tag}
    if sc == 429:
        return {"status": "error", "head": "RATE LIMITED", "sub": "RETRYING LATER", "sortby": sortby, "win_tag": win_tag}
    if sc != 200 or type(r1["json"]) != "list":
        return {"status": "error", "head": "STRAVA ERROR", "sub": "HTTP " + str(sc), "sortby": sortby, "win_tag": win_tag}

    recent = []
    for act in r1["json"]:
        norm = _normalize_act(act)
        if norm != None:
            recent.append(norm)
            if len(recent) >= 4:
                break

    # 2. Activities within the selected time window (rounded to the hour for cache stability)
    now_hr = (ctx.now.unix // 3600) * 3600
    after_ts = now_hr - win_days * 86400
    if after_ts < 0:
        after_ts = 0
    r2 = http.get(
        "https://www.strava.com/api/v3/athlete/activities",
        headers=headers,
        params={"after": str(after_ts), "per_page": "200", "page": "1"},
        ttl_seconds=1800,
    )
    win_runs = []
    if r2["status_code"] == 200 and type(r2["json"]) == "list":
        for act in r2["json"]:
            norm = _normalize_act(act)
            if norm != None:
                win_runs.append(norm)
    else:
        win_runs = recent

    top3 = _rank_runs(win_runs, sortby)
    if not recent and not top3:
        return {"status": "empty", "recent": [], "top": [], "sortby": sortby, "window": window, "win_tag": win_tag}
    return {
        "status": "live",
        "recent": recent,
        "top": top3,
        "sortby": sortby,
        "window": window,
        "win_tag": win_tag,
    }


def _decode_polyline(encoded):
    if not encoded:
        return []
    pts = []
    n = len(encoded)
    idx = 0
    lat = 0
    lon = 0
    for _ in range(400):
        if idx >= n:
            break
        dlat = 0
        shift = 0
        for _b in range(12):
            if idx >= n:
                break
            b = ord(encoded[idx]) - 63
            idx += 1
            dlat = dlat | ((b & 31) << shift)
            shift += 5
            if b < 32:
                break
        lat += ~(dlat >> 1) if (dlat & 1) else (dlat >> 1)

        dlon = 0
        shift = 0
        for _b in range(12):
            if idx >= n:
                break
            b = ord(encoded[idx]) - 63
            idx += 1
            dlon = dlon | ((b & 31) << shift)
            shift += 5
            if b < 32:
                break
        lon += ~(dlon >> 1) if (dlon & 1) else (dlon >> 1)
        pts.append((lat / 100000.0, lon / 100000.0))
    return pts


def _haversine_m(p1, p2):
    la1 = math.radians(p1[0])
    lo1 = math.radians(p1[1])
    la2 = math.radians(p2[0])
    lo2 = math.radians(p2[1])
    dla = la2 - la1
    dlo = lo2 - lo1
    a = math.pow(math.sin(dla / 2.0), 2) + math.cos(la1) * math.cos(la2) * math.pow(math.sin(dlo / 2.0), 2)
    if a > 1.0:
        a = 1.0
    return 12742000.0 * math.asin(math.sqrt(a))


def _trim_privacy(pts):
    if len(pts) < 4:
        return pts
    cum = [0.0]
    for i in range(1, len(pts)):
        cum.append(cum[i - 1] + _haversine_m(pts[i - 1], pts[i]))
    total = cum[-1]
    if total <= PRIVACY_TRIM_M * 3.0:
        return pts

    start_i = 0
    for i in range(1, len(cum)):
        if cum[i] >= PRIVACY_TRIM_M:
            start_i = i
            break
    end_i = len(pts) - 1
    for i in range(len(cum) - 1, 0, -1):
        if cum[i] <= total - PRIVACY_TRIM_M:
            end_i = i
            break
    if end_i <= start_i + 1:
        return pts
    return pts[start_i:end_i + 1]


def _draw_dot_3x3(c, cx, cy, outer, center):
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            px = cx + dx
            py = cy + dy
            if px >= 135 and px <= 180 and py >= 1 and py <= 30:
                col = center if (dx == 0 and dy == 0 and center != None) else outer
                c.pixel(px, py, col)


def _draw_route_box(c, polyline_str, route_color, glow_color):
    c.rect(134, 0, 181, 31, fill=MAP_FILL, outline=MAP_BORDER)
    pts = _decode_polyline(polyline_str)
    if len(pts) < 2:
        c.text("NO GPS", 158, 13, font="4x5", color=GRAY, align="center")
        return

    pts = _trim_privacy(pts)
    lat_sum = 0.0
    for p in pts:
        lat_sum += p[0]
    cos_lat = math.cos(math.radians(lat_sum / float(len(pts))))
    if cos_lat < 0.1:
        cos_lat = 0.1

    proj = [(p[1] * cos_lat, -p[0]) for p in pts]
    min_x = proj[0][0]
    max_x = proj[0][0]
    min_y = proj[0][1]
    max_y = proj[0][1]
    for p in proj:
        if p[0] < min_x:
            min_x = p[0]
        if p[0] > max_x:
            max_x = p[0]
        if p[1] < min_y:
            min_y = p[1]
        if p[1] > max_y:
            max_y = p[1]

    w = max_x - min_x
    h = max_y - min_y
    box_x0 = 138.0
    box_y0 = 4.0
    span_x = 39.0
    span_y = 23.0
    if w < 0.000001 and h < 0.000001:
        scale = 0.0
    elif w < 0.000001:
        scale = span_y / h
    elif h < 0.000001:
        scale = span_x / w
    else:
        sx_r = span_x / w
        sy_r = span_y / h
        scale = sx_r if sx_r < sy_r else sy_r

    ox = box_x0 + (span_x - w * scale) / 2.0
    oy = box_y0 + (span_y - h * scale) / 2.0

    screen = []
    for p in proj:
        sx = math.round(ox + (p[0] - min_x) * scale)
        sy = math.round(oy + (p[1] - min_y) * scale)
        if sx < 135:
            sx = 135
        if sx > 180:
            sx = 180
        if sy < 1:
            sy = 1
        if sy > 30:
            sy = 30
        if not screen or screen[-1] != (sx, sy):
            screen.append((sx, sy))

    if len(screen) == 1:
        _draw_dot_3x3(c, screen[0][0], screen[0][1], WHITE, START_GREEN)
        return

    step = 1
    if len(screen) > 60:
        step = len(screen) // 60 + 1
    segs = []
    for i in range(0, len(screen), step):
        segs.append(screen[i])
    if segs[-1] != screen[-1]:
        segs.append(screen[-1])

    for ox_g, oy_g in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        for i in range(len(segs) - 1):
            ax = segs[i][0] + ox_g
            ay = segs[i][1] + oy_g
            bx = segs[i + 1][0] + ox_g
            by = segs[i + 1][1] + oy_g
            if ax >= 135 and ax <= 180 and bx >= 135 and bx <= 180 and ay >= 1 and ay <= 30 and by >= 1 and by <= 30:
                c.line(ax, ay, bx, by, glow_color)

    for i in range(len(segs) - 1):
        c.line(segs[i][0], segs[i][1], segs[i + 1][0], segs[i + 1][1], route_color)

    sx, sy = segs[0]
    ex, ey = segs[-1]
    if math.abs(ex - sx) <= 3 and math.abs(ey - sy) <= 3:
        _draw_dot_3x3(c, sx, sy, WHITE, START_GREEN)
    else:
        _draw_dot_3x3(c, ex, ey, WHITE, FINISH_RED)
        _draw_dot_3x3(c, sx, sy, START_GREEN, None)


def _draw_demo_badge(c, right_x, y):
    tw = c.text_width("DEMO", "4x5")
    bw = tw + 4
    x0 = right_x - bw + 1
    c.rect(x0, y, right_x, y + 6, fill=DEMO_AMBER)
    c.text("DEMO", x0 + 2, y + 1, font="4x5", color="black")


def _draw_status(c, head, sub, head_color):
    c.fill("black")
    c.rect(10, 0, 41, 31, outline=STRAVA_ORANGE)
    c.sprite(CHEVRON_SPRITE, 14, 5, legend=CHEVRON_LEGEND, scale=2)
    fh, lh = _fit_text(c, head, ["5x7", "4x7", "4x5"], 125)
    fs, ls = _fit_text(c, sub, ["4x5"], 125)
    c.text(lh, 48, 7, font=fh, color=head_color)
    c.text(ls, 48, 19, font=fs, color=GRAY)


def _draw_hero_block(c, hero_val, hero_unit, left_icon, left_txt, right_icon, right_txt, accent_color, is_demo):
    # Always stay left of DEMO (x=107..130) and the window/NEW tag (x=114..130)
    max_hero_w = 62 if hero_unit else 64
    hf, hc = _fit_text(c, hero_val, ["10x16_bold", "9x12_bold", "8x10", "6x8"], max_hero_w)
    hy = 1 if hf == "10x16_bold" else (4 if hf == "9x12_bold" else 6)
    c.text(hc, 42, hy, font=hf, color=WHITE)
    hero_right = 42 + c.text_width(hc, hf)
    if hero_unit:
        if hero_right + 3 + c.text_width(hero_unit, "5x7") <= 106:
            c.text(hero_unit, hero_right + 3, 10, font="5x7", color=accent_color)
        elif hero_right + 2 + c.text_width(hero_unit, "4x5") <= 106:
            c.text(hero_unit, hero_right + 2, 12, font="4x5", color=accent_color)

    # 2px section rail under hero
    c.rect(42, 19, 130, 20, fill=accent_color)

    # Bottom metrics row (y=23..29)
    c.sprite(left_icon, 10, 23, color=accent_color)
    lf, lc = _fit_text(c, left_txt, ["5x7", "4x7", "4x5"], 45)
    c.text(lc, 19, 23 if lf != "4x5" else 24, font=lf, color=WHITE)

    c.sprite(right_icon, 67, 23, color=accent_color)
    rf, rc = _fit_text(c, right_txt, ["5x7", "4x7", "4x5"], 56)
    c.text(rc, 76, 23 if rf != "4x5" else 24, font=rf, color=WHITE)

    if is_demo:
        _draw_demo_badge(c, 130, 0)


def _draw_recent_page(c, ctx, idx):
    data = _load_data(ctx)
    st = data["status"]
    if st == "offline" or st == "error":
        _draw_status(c, data["head"], data["sub"], STRAVA_ORANGE)
        return
    if st == "empty":
        _draw_status(c, "NO RUNS YET", "GET OUT THERE", WHITE)
        return
    runs = data["recent"]
    if idx >= len(runs):
        _draw_status(c, "END OF LOG", str(len(runs)) + " RECENT RUNS", CYAN)
        return

    run = runs[idx]
    units = "KM" if str(ctx.inputs.get("units", "MI")).upper() == "KM" else "MI"
    div = 1609.344 if units == "MI" else 1000.0
    dist_val = run["distance_m"] / div
    is_demo = st == "demo"

    c.fill("black")
    c.rect(10, 0, 38, 6, fill=CYAN)
    c.rect(10, 7, 38, 20, fill=CYAN_DARK, outline=CYAN)
    mon = _clean_text(run["month"])[:3]
    if mon:
        c.text(mon, 24, 1, font="4x5", color="black", align="center")
    day = _clean_text(run["day"])[:2]
    if day:
        df, dc = _fit_text(c, day, ["8x10", "6x8", "5x7"], 25)
        c.text(dc, 24, 9 if df == "8x10" else 10, font=df, color=WHITE, align="center")

    _draw_hero_block(
        c,
        _fmt_one_decimal(dist_val),
        units,
        STOPWATCH_SPRITE,
        _fmt_duration(run["moving_time"]),
        BOLT_SPRITE,
        _fmt_pace(run["moving_time"], dist_val, units),
        CYAN,
        is_demo,
    )
    if idx == 0:
        c.text("NEW", 130, 10, font="4x5", color=CYAN, align="right")
    _draw_route_box(c, run["polyline"], CYAN, CYAN_GLOW)


def _draw_top_page(c, ctx, idx):
    data = _load_data(ctx)
    st = data["status"]
    if st == "offline" or st == "error":
        _draw_status(c, data["head"], data["sub"], STRAVA_ORANGE)
        return
    if st == "empty":
        _draw_status(c, "NO RUNS YET", "GET OUT THERE", WHITE)
        return
    runs = data["top"]
    sortby = data["sortby"]
    win_tag = data["win_tag"]
    if idx >= len(runs):
        _draw_status(c, "TOP 3 " + win_tag, "LOG MORE RUNS", STRAVA_ORANGE)
        return

    run = runs[idx]
    rank = idx + 1
    units = "KM" if str(ctx.inputs.get("units", "MI")).upper() == "KM" else "MI"
    div = 1609.344 if units == "MI" else 1000.0
    dist_val = run["distance_m"] / div
    dist_lbl = _fmt_one_decimal(dist_val) + " " + units
    time_lbl = _fmt_duration(run["moving_time"])
    pace_lbl = _fmt_pace(run["moving_time"], dist_val, units)
    is_demo = st == "demo"
    rank_color = RANK_COLORS.get(rank, STRAVA_ORANGE)

    c.fill("black")
    c.text("#" + str(rank), 10, 1, font="9x12_bold", color=rank_color)
    if rank == 1:
        c.sprite(CROWN_SPRITE, 30, 1, color=GOLD)

    date_lbl = _clean_text(run["date_label"])[:6]
    if date_lbl:
        c.text(date_lbl, 10, 15, font="4x5", color=GRAY)

    # Tailor hero and secondary metrics to the selected sort metric
    if sortby == "Fastest Pace":
        _draw_hero_block(
            c,
            _fmt_pace_num(run["moving_time"], dist_val),
            "/" + units,
            ROUTE_SPRITE,
            dist_lbl,
            STOPWATCH_SPRITE,
            time_lbl,
            STRAVA_ORANGE,
            is_demo,
        )
    elif sortby == "Duration":
        _draw_hero_block(
            c,
            time_lbl,
            "",
            ROUTE_SPRITE,
            dist_lbl,
            BOLT_SPRITE,
            pace_lbl,
            STRAVA_ORANGE,
            is_demo,
        )
    elif sortby == "Elevation":
        elev_val = math.round(run["elev_m"] * 3.28084) if units == "MI" else math.round(run["elev_m"])
        elev_unit = "FT" if units == "MI" else "M"
        _draw_hero_block(
            c,
            fmt.commas(elev_val),
            elev_unit,
            ROUTE_SPRITE,
            dist_lbl,
            STOPWATCH_SPRITE,
            time_lbl,
            STRAVA_ORANGE,
            is_demo,
        )
    else:
        _draw_hero_block(
            c,
            _fmt_one_decimal(dist_val),
            units,
            STOPWATCH_SPRITE,
            time_lbl,
            BOLT_SPRITE,
            pace_lbl,
            STRAVA_ORANGE,
            is_demo,
        )

    c.text(win_tag, 130, 10, font="4x5", color=STRAVA_ORANGE, align="right")
    _draw_route_box(c, run["polyline"], rank_color, color.dim(rank_color, 32))


def splash(c, ctx):
    data = _load_data(ctx)
    st = data["status"]
    if st == "offline" or st == "error":
        _draw_status(c, data["head"], data["sub"], STRAVA_ORANGE)
        return
    if st == "empty":
        _draw_status(c, "NO RUNS YET", "GET OUT THERE", WHITE)
        return

    c.fill("black")
    c.rect(10, 0, 41, 31, outline=STRAVA_ORANGE)
    c.sprite(CHEVRON_SPRITE, 14, 5, legend=CHEVRON_LEGEND, scale=2)

    who = _clean_text(ctx.inputs.get("athlete", "RUNNER"))
    if not who:
        who = "RUNNER"
    poss = (who + "'") if who.endswith("S") else (who + "'S")
    ft, lt = _fit_text(c, poss + " RUNS", ["5x7", "4x7", "4x5"], 104)
    c.text(lt, 46, 2 if ft != "4x5" else 3, font=ft, color=WHITE)

    # Cyan RECENT legend pill
    c.rect(46, 12, 113, 20, fill=CYAN)
    c.sprite(CALENDAR_SPRITE, 48, 13, color="black")
    c.text(str(len(data["recent"])) + " RECENT", 58, 13, font="5x7", color="black")

    # Orange TOP 3 legend pill + time window cue
    pill_lbl = str(len(data["top"])) + " " + SORT_PILLS[data["sortby"]]
    c.rect(46, 23, 113, 31, fill=STRAVA_ORANGE)
    c.sprite(CROWN_SPRITE, 48, 25, color="black")
    pf, pc = _fit_text(c, pill_lbl, ["5x7", "4x7", "4x5"], 54)
    c.text(pc, 58, 24 if pf != "4x5" else 25, font=pf, color="black")
    c.text(data["win_tag"], 118, 25, font="4x5", color=STRAVA_ORANGE)

    is_demo = st == "demo"
    if is_demo:
        _draw_demo_badge(c, 181, 0)
    # 3-step cyan scroll chevrons pulling into Recent #1
    chev_cols = ("#003C4C", "#0082A8", CYAN)
    for i in range(3):
        col = chev_cols[i]
        for row in range(-7, 8):
            x = 163 + i * 8 - math.abs(row)
            y = 18 + row
            if is_demo and y <= 7:
                continue
            if y <= 31:
                c.rect(x - 1, y, x + 1, y, fill=col)


def recent1(c, ctx):
    _draw_recent_page(c, ctx, 0)


def recent2(c, ctx):
    _draw_recent_page(c, ctx, 1)


def recent3(c, ctx):
    _draw_recent_page(c, ctx, 2)


def recent4(c, ctx):
    _draw_recent_page(c, ctx, 3)


def top1(c, ctx):
    _draw_top_page(c, ctx, 0)


def top2(c, ctx):
    _draw_top_page(c, ctx, 1)


def top3(c, ctx):
    _draw_top_page(c, ctx, 2)
