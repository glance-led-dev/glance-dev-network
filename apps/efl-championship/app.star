# DESIGN. EFL Championship ticker suite for a 192x32 GLANCE Scroll display.
# Black ground throughout, all content held inside the scroll safe zone
# (x 8..183) so neighboring apps in the ticker stream never bleed together.
# True-to-life pixel-art PNG club crests (native 16x16 for match cards and
# native 26x26 for the club spotlight, with hard-edge alpha for crisp LED
# readability) identify every club at a glance, backed by a fallback shield
# sprite for any unrecognized opponent. Red is reserved for LIVE status and
# relegation, green for automatic promotion and upcoming kickoffs, and
# gold/amber for playoffs and GOAL! celebrations.
#
# Data: ESPN public EFL Championship (eng.2) feeds — free, open, no API key.
#   - Live / current matchday scoreboard: ttl 60s (kept tight for live goals)
#   - Monthly scoreboard (+ adjacent month near month boundaries): ttl 300-3600s
#   - League standings (24 clubs, W-D-L, GD, PTS): ttl 900s
#   - Club season schedule (5-match form on CLUB page): ttl 900s
# Refresh is 300s in manifest.yaml so users can pick any number of teams (1..24)
# via multi-select with zero combination cap.

BASE = "https://site.api.espn.com/apis/"
SCOREBOARD_URL = BASE + "site/v2/sports/soccer/eng.2/scoreboard"
STANDINGS_URL = BASE + "v2/sports/soccer/eng.2/standings"

# Safe zone for 192x32 GLANCE Scroll (8px buffer on each side).
X0 = 8
X1 = 183
SW = X1 - X0 + 1  # 176px usable width

# Palette tuned for crisp contrast on a physical RGB LED matrix.
INK = "#F4F7FF"
SOFT = "#B4BED2"
DIM = "#6E7A94"
STRUCT = "#262D3D"
OFFLINE = "#485060"
EFL_SKY = "#38BDF8"
GOLD = "#FDB913"
LIVE_RED = "#FF3B30"
PROMO_GREEN = "#00E676"
WARN_AMBER = "#F59E0B"

# 2026-27 EFL Championship clubs:
# abbr -> [espn_id, short_name, primary_hex, secondary_hex]
CLUBS = {
    "BIR": ["392", "BIRMINGHAM", "#1E6BFF", "#FFFFFF"],
    "BLK": ["365", "BLACKBURN",  "#1E6BFF", "#FFFFFF"],
    "BOL": ["358", "BOLTON",     "#F4F7FF", "#2563EB"],
    "BRC": ["333", "BRISTOL C",  "#EF4444", "#FFFFFF"],
    "BUR": ["379", "BURNLEY",    "#A82858", "#6CD4FF"],
    "CAR": ["347", "CARDIFF",    "#1D70FF", "#FFFFFF"],
    "CHA": ["372", "CHARLTON",   "#E11D48", "#FFFFFF"],
    "DER": ["374", "DERBY",      "#F4F7FF", "#475569"],
    "LCN": ["314", "LINCOLN",    "#EF4444", "#FFFFFF"],
    "MID": ["369", "BORO",       "#EF4444", "#FFFFFF"],
    "MIL": ["391", "MILLWALL",   "#2563EB", "#FFFFFF"],
    "NOR": ["381", "NORWICH",    "#FFE600", "#00C853"],
    "PNE": ["394", "PRESTON",    "#F4F7FF", "#2563EB"],
    "POR": ["385", "PORTSMOUTH", "#1D70FF", "#FDB913"],
    "QPR": ["334", "QPR",        "#1D70FF", "#FFFFFF"],
    "SHU": ["398", "SHEFF UTD",  "#EF4444", "#FFFFFF"],
    "SOU": ["376", "SOUTHAMPTON","#EF4444", "#FFFFFF"],
    "STK": ["336", "STOKE",      "#EF4444", "#FFFFFF"],
    "SWA": ["318", "SWANSEA",    "#F4F7FF", "#64748B"],
    "WAT": ["395", "WATFORD",    "#FFE600", "#EF4444"],
    "WBA": ["383", "WEST BROM",  "#2563EB", "#FFFFFF"],
    "WHU": ["371", "WEST HAM",   "#A83254", "#6CD4FF"],
    "WOL": ["380", "WOLVES",     "#FDB913", "#18181B"],
    "WXM": ["352", "WREXHAM",    "#EF4444", "#00C853"],
}

ALL_CLUB_CODES = [
    "BIR", "BLK", "BOL", "BRC", "BUR", "CAR", "CHA", "DER",
    "LCN", "MID", "MIL", "NOR", "PNE", "POR", "QPR", "SHU",
    "SOU", "STK", "SWA", "WAT", "WBA", "WHU", "WOL", "WXM",
]

# ------------------------------------------------------------------ pixel art

# 8x7 pixel football for headers.
BALL_8 = """
..WWWW..
.WBWWBW.
WWBWWBWW
WBBBBBBW
WWBWWBWW
.WBWWBW.
..WWWW..
"""

# 11x11 fallback football shield (only used if an unknown/cup opponent appears).
CREST_SOLID_11 = """
..OOOOOOO..
.OPPPPPPPO.
.OPPSSSPPO.
.OPSPPPPSO.
.OPPPPPPPO.
.OPPPPPPPO.
.OPPSSSPPO.
..OPPPPPO..
...OPPPO...
....OPO....
.....O.....
"""

# 12x12 fallback hero shield (scale=2 -> 24x24).
HERO_SHIELD_12 = """
..OOOOOOOO..
.OPPPSSSSPO.
.OPPPSSSSPO.
.OPPPSSSSPO.
.OPPPSSSSPO.
.OPPPSSSSPO.
.OPPPSSSSPO.
.OPPPSSSSPO.
..OPPSSSSO..
...OPSSPO...
....OPPO....
.....OO.....
"""

# 11x9 pixel-art goal net + ball for GOAL! celebration banner.
GOAL_NET = """
WWWWWWWWWWW
W.G.G.G.G.W
WG.G.G.G.GW
W.G.BBG.G.W
WG.BBBB.GGW
W.G.BBG.G.W
WG.G.G.G.GW
W.G.G.G.G.W
WWWWWWWWWWW
"""

RED_CARD_4X6 = """
RRRR
RRRR
RRRR
RRRR
RRRR
RRRR
"""


def club_info(abbr):
    a = str(abbr).upper()
    if a in CLUBS:
        return CLUBS[a]
    return ["0", a[:10], EFL_SKY, "#FFFFFF"]


def draw_crest(c, abbr, x, y, hero = False):
    code = str(abbr).upper()
    if code in CLUBS:
        # Native-resolution pixel-perfect PNG crests (16x16 match, 26x26 hero).
        fname = code + ("26.png" if hero else "16.png")
        c.image(fname, x, y)
        return
    info = club_info(code)
    p = info[2]
    s = info[3]
    if hero:
        c.sprite(HERO_SHIELD_12, x + 1, y + 1, legend = {"O": "#E2E8F0", "P": p, "S": s}, scale = 2)
    else:
        c.sprite(CREST_SOLID_11, x + 2, y + 2, legend = {"O": "#CBD5E1", "P": p, "S": s})


def draw_ball(c, x, y):
    c.sprite(BALL_8, x, y, legend = {"W": "#FFFFFF", "B": "#1E293B"})


# ------------------------------------------------------------------ house kit

ASCII_MAP = {
    "Á": "A", "À": "A", "Â": "A", "Ä": "A", "Ã": "A", "Å": "A",
    "É": "E", "È": "E", "Ê": "E", "Ë": "E",
    "Í": "I", "Ì": "I", "Î": "I", "Ï": "I",
    "Ó": "O", "Ò": "O", "Ô": "O", "Ö": "O", "Õ": "O", "Ø": "O",
    "Ú": "U", "Ù": "U", "Û": "U", "Ü": "U",
    "Ñ": "N", "Ç": "C", "Ý": "Y", "Š": "S", "Ž": "Z",
    "Ć": "C", "Č": "C", "Ł": "L", "Đ": "D", "Ğ": "G", "Ş": "S",
}

HEX_VALS = {
    "0": 0, "1": 1, "2": 2, "3": 3, "4": 4, "5": 5, "6": 6, "7": 7,
    "8": 8, "9": 9, "A": 10, "B": 11, "C": 12, "D": 13, "E": 14, "F": 15,
}


def contrast_fg(hex_col):
    # Pick crisp black or white pill text based on perceived luminance of fill.
    h = str(hex_col).strip().upper()
    if h.startswith("#"):
        h = h[1:]
    if len(h) != 6:
        return "black"
    r = HEX_VALS.get(h[0], 0) * 16 + HEX_VALS.get(h[1], 0)
    g = HEX_VALS.get(h[2], 0) * 16 + HEX_VALS.get(h[3], 0)
    b = HEX_VALS.get(h[4], 0) * 16 + HEX_VALS.get(h[5], 0)
    luma = (2126 * r + 7152 * g + 722 * b) // 10000
    return "black" if luma >= 140 else "white"


def ascii_upper(text):
    t = str(text).upper()
    out = ""
    for i in range(len(t)):
        ch = t[i]
        out = out + ASCII_MAP.get(ch, ch)
    return out


def clip(c, text, font, maxw):
    t = ascii_upper(text)
    if c.text_width(t, font) <= maxw:
        return t
    for k in range(len(t), 0, -1):
        if c.text_width(t[:k], font) <= maxw:
            return t[:k]
    return ""


def rail(c, col):
    c.rect(X0, 0, X0 + 1, 31, fill = col)


def chip(c, word, bg, x, y = 0, fg = None):
    text_col = fg if fg != None else contrast_fg(bg)
    w = c.badge(ascii_upper(word), x, y, color = text_col, bg = bg, font = "4x5")
    return x + w + 2


def draw_fallback(c, rail_col, tag, head, sub, head_col = WARN_AMBER):
    c.clear()
    rail(c, rail_col)
    draw_ball(c, X0 + 5, 1)
    chip(c, tag, rail_col, X0 + 15, 0, contrast_fg(rail_col))
    c.text("EFL CHAMPIONSHIP", X1, 1, font = "4x5", color = DIM, align = "right")
    c.hline(X0 + 4, 8, SW - 4, STRUCT)
    cx = X0 + 4 + (SW - 4) // 2
    c.text(clip(c, head, "5x7", SW - 10), cx, 12, font = "5x7", color = head_col, align = "center")
    if sub != "":
        c.text(clip(c, sub, "4x5", SW - 10), cx, 23, font = "4x5", color = DIM, align = "center")


# ---------------------------------------------------------------- safe helpers

def dig(obj, path, fallback = None):
    cur = obj
    for k in path:
        if type(cur) == "dict" and k in cur:
            cur = cur[k]
        elif type(cur) == "list" and type(k) == "int" and k >= 0 and k < len(cur):
            cur = cur[k]
        else:
            return fallback
    return fallback if cur == None else cur


def as_list(val):
    return val if type(val) == "list" else []


def to_int(val, fallback = 0):
    if val == None:
        return fallback
    if type(val) == "int":
        return val
    if type(val) == "float":
        return int(val)
    s = str(val).strip()
    if s == "":
        return fallback
    neg = False
    if s.startswith("-"):
        neg = True
        s = s[1:]
    elif s.startswith("+"):
        s = s[1:]
    acc = 0
    found = False
    for i in range(len(s)):
        ch = s[i]
        if ch >= "0" and ch <= "9":
            acc = acc * 10 + (ord(ch) - ord("0"))
            found = True
        else:
            break
    if not found:
        return fallback
    return -acc if neg else acc


def parse_match_clock(s):
    # Parses football clocks like "67'", "45'+2'", "90'+4'" -> [base_min, added_min].
    # Non-numeric clocks ("", "HT", "FT") return [-1, 0].
    t = str(s).strip().upper()
    if t == "" or t in ["HT", "FT", "AET", "PEN"]:
        return [-1, 0]
    plus_idx = t.find("+")
    if plus_idx >= 0:
        base = to_int(t[:plus_idx], -1)
        added = to_int(t[plus_idx + 1:], 0)
        return [base, added]
    return [to_int(t, -1), 0]


def pad2(n):
    return fmt.pad(n, 2)


# ------------------------------------------------------------------ time & TZ

MONTH_NAMES = ["", "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
DOW_NAMES = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]

TZ_RULES = {
    "Pacific/Honolulu": (-600, "none"),
    "America/Anchorage": (-540, "us"),
    "America/Los_Angeles": (-480, "us"),
    "America/Phoenix": (-420, "none"),
    "America/Denver": (-420, "us"),
    "America/Chicago": (-360, "us"),
    "America/Mexico_City": (-360, "none"),
    "America/New_York": (-300, "us"),
    "America/Bogota": (-300, "none"),
    "America/Halifax": (-240, "us"),
    "America/Sao_Paulo": (-180, "none"),
    "America/Argentina/Buenos_Aires": (-180, "none"),
    "UTC": (0, "none"),
    "Atlantic/Reykjavik": (0, "none"),
    "Europe/Lisbon": (0, "eu"),
    "Europe/Dublin": (0, "eu"),
    "Europe/London": (0, "eu"),
    "Europe/Madrid": (60, "eu"),
    "Europe/Paris": (60, "eu"),
    "Europe/Amsterdam": (60, "eu"),
    "Europe/Berlin": (60, "eu"),
    "Europe/Rome": (60, "eu"),
    "Europe/Stockholm": (60, "eu"),
    "Europe/Warsaw": (60, "eu"),
    "Africa/Lagos": (60, "none"),
    "Europe/Athens": (120, "eu"),
    "Europe/Helsinki": (120, "eu"),
    "Europe/Kyiv": (120, "eu"),
    "Africa/Johannesburg": (120, "none"),
    "Africa/Cairo": (120, "none"),
    "Asia/Jerusalem": (120, "none"),
    "Europe/Moscow": (180, "none"),
    "Europe/Istanbul": (180, "none"),
    "Africa/Nairobi": (180, "none"),
    "Asia/Dubai": (240, "none"),
    "Asia/Karachi": (300, "none"),
    "Asia/Kolkata": (330, "none"),
    "Asia/Dhaka": (360, "none"),
    "Asia/Bangkok": (420, "none"),
    "Asia/Jakarta": (420, "none"),
    "Asia/Shanghai": (480, "none"),
    "Asia/Singapore": (480, "none"),
    "Asia/Hong_Kong": (480, "none"),
    "Asia/Manila": (480, "none"),
    "Australia/Perth": (480, "none"),
    "Asia/Tokyo": (540, "none"),
    "Asia/Seoul": (540, "none"),
    "Australia/Adelaide": (570, "au"),
    "Australia/Brisbane": (600, "none"),
    "Australia/Sydney": (600, "au"),
    "Australia/Melbourne": (600, "au"),
    "Pacific/Auckland": (720, "nz"),
}


def days_from_civil(y, m, d):
    yr = y - (1 if m <= 2 else 0)
    era = yr // 400 if yr >= 0 else (yr - 399) // 400
    yoe = yr - era * 400
    mp = m + (9 if m <= 2 else -3)
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


def civil_from_days(z):
    z2 = z + 719468
    era = z2 // 146097 if z2 >= 0 else (z2 - 146096) // 146097
    doe = z2 - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + (3 if mp < 10 else -9)
    y = y + (1 if m <= 2 else 0)
    return [y, m, d]


def weekday_from_days(z):
    # 1970-01-01 (z=0) was Thursday (3) where Monday=0.
    return (z + 3) % 7


def nth_sunday(y, m, n):
    z1 = days_from_civil(y, m, 1)
    dow1 = weekday_from_days(z1)
    first_sun = 1 + ((6 - dow1) % 7)
    return first_sun + (n - 1) * 7


def last_sunday(y, m):
    ny = y + 1 if m == 12 else y
    nm = 1 if m == 12 else m + 1
    z_last = days_from_civil(ny, nm, 1) - 1
    dow = weekday_from_days(z_last)
    back = (dow - 6) % 7
    return civil_from_days(z_last - back)[2]


def tz_offset_minutes(ctx):
    tz = str(ctx.inputs.get("timezone", "America/New_York"))
    rule = TZ_RULES.get(tz, (-300, "us"))
    base = rule[0]
    kind = rule[1]
    if kind == "none":
        return base
    y = ctx.now.year
    now_min = ctx.now.unix // 60
    if kind == "us":
        start = days_from_civil(y, 3, nth_sunday(y, 3, 2)) * 1440 + 120 - base
        end = days_from_civil(y, 11, nth_sunday(y, 11, 1)) * 1440 + 60 - base
        return base + 60 if (now_min >= start and now_min < end) else base
    if kind == "eu":
        start = days_from_civil(y, 3, last_sunday(y, 3)) * 1440 + 60
        end = days_from_civil(y, 10, last_sunday(y, 10)) * 1440 + 60
        return base + 60 if (now_min >= start and now_min < end) else base
    if kind == "au":
        end = days_from_civil(y, 4, nth_sunday(y, 4, 1)) * 1440 + 120 - base
        start = days_from_civil(y, 10, nth_sunday(y, 10, 1)) * 1440 + 120 - base
        return base + 60 if (now_min < end or now_min >= start) else base
    if kind == "nz":
        end = days_from_civil(y, 4, nth_sunday(y, 4, 1)) * 1440 + 120 - base
        start = days_from_civil(y, 9, last_sunday(y, 9)) * 1440 + 120 - base
        return base + 60 if (now_min < end or now_min >= start) else base
    return base


def parse_iso_utc_minutes(s):
    # Parses "2026-12-05T15:00Z" or "2026-12-05T15:00:00Z" -> UTC minutes since epoch.
    t = str(s)
    if len(t) < 16:
        return 0
    y = to_int(t[0:4], 0)
    mo = to_int(t[5:7], 0)
    d = to_int(t[8:10], 0)
    hh = to_int(t[11:13], 0)
    mm = to_int(t[14:16], 0)
    if y < 2000 or mo < 1 or mo > 12 or d < 1 or d > 31:
        return 0
    return days_from_civil(y, mo, d) * 1440 + hh * 60 + mm


def format_local_kickoff(utc_min, off_min):
    if utc_min <= 0:
        return ["TBD", "TBD", "TBD"]
    loc = utc_min + off_min
    days = loc // 1440
    rem = loc - days * 1440
    hh = rem // 60
    mm = rem % 60
    ymd = civil_from_days(days)
    dow = DOW_NAMES[weekday_from_days(days)]
    mon = MONTH_NAMES[ymd[1]]
    day = ymd[2]
    ampm = "A" if hh < 12 else "P"
    h12 = hh % 12
    if h12 == 0:
        h12 = 12
    time_s = str(h12) + ":" + pad2(mm) + ampm
    date_s = dow + " " + mon + " " + str(day)
    return [date_s, time_s, dow + " " + time_s]


# ------------------------------------------------------------ user inputs

def is_truthy(val):
    s = str(val).strip().lower()
    return s in ["true", "1", "yes", "on"]


def parse_tracked_teams(ctx):
    # Returns [effective_tracked, show_all, user_picked].
    show_all = is_truthy(ctx.inputs.get("showall", "false"))
    raw = ctx.inputs.get("teams", "WOL")
    picked = []
    if type(raw) == "list":
        for item in raw:
            code = str(item).strip().upper()
            if code in CLUBS and code not in picked:
                picked.append(code)
    else:
        txt = str(raw).upper().replace("|", ",").replace(";", ",").replace(" ", ",")
        for part in txt.split(","):
            code = part.strip()
            if code in CLUBS and code not in picked:
                picked.append(code)
    if len(picked) == 0:
        picked = ["WOL"]
    if show_all:
        return [ALL_CLUB_CODES, True, picked]
    return [picked, False, picked]


def resolve_spotlight(ctx, user_picked):
    spot = str(ctx.inputs.get("spotlight", "AUTO")).strip().upper()
    if spot in CLUBS:
        return [spot, True]
    if len(user_picked) > 0:
        return [user_picked[0], False]
    return ["WOL", False]


def effective_tracked(tracked, spot, explicit_spot):
    if explicit_spot and spot not in tracked:
        return [spot] + tracked
    return tracked


def goal_alert_mode(ctx):
    mode = str(ctx.inputs.get("goalalert", "live")).strip().lower()
    if mode in ["live", "always", "off"]:
        return mode
    return "live"


# --------------------------------------------------------------- ESPN feeds

def parse_event(ev):
    comp = dig(ev, ["competitions", 0], {})
    if type(comp) != "dict":
        return None
    comps = as_list(dig(comp, ["competitors"], []))
    if len(comps) < 2:
        return None
    home = None
    away = None
    for item in comps:
        if dig(item, ["homeAway"], "") == "home":
            home = item
        else:
            away = item
    if home == None or away == None:
        home = comps[0]
        away = comps[1]

    st = dig(comp, ["status", "type"], {})
    state = str(dig(st, ["state"], "pre")).lower()
    short_det = str(dig(st, ["shortDetail"], "")).upper()
    clock_disp = str(dig(comp, ["status", "displayClock"], "")).upper()
    clk_parsed = parse_match_clock(clock_disp)

    h_abbr = str(dig(home, ["team", "abbreviation"], "HOM")).upper()
    a_abbr = str(dig(away, ["team", "abbreviation"], "AWY")).upper()
    h_id = str(dig(home, ["team", "id"], ""))
    a_id = str(dig(away, ["team", "id"], ""))
    h_score = to_int(dig(home, ["score"], 0), 0)
    a_score = to_int(dig(away, ["score"], 0), 0)

    # Parse live/final events: goals, own goals, penalties, red cards.
    goals = []
    h_reds = 0
    a_reds = 0
    for dt in as_list(dig(comp, ["details"], [])):
        tid = str(dig(dt, ["team", "id"], ""))
        if dig(dt, ["redCard"], False) == True:
            if tid == h_id:
                h_reds = h_reds + 1
            elif tid == a_id:
                a_reds = a_reds + 1
        if dig(dt, ["scoringPlay"], False) == True and dig(dt, ["shootout"], False) != True:
            clk = str(dig(dt, ["clock", "displayValue"], "")).upper()
            g_parsed = parse_match_clock(clk)
            ath = dig(dt, ["athletesInvolved", 0], {})
            nm = str(dig(ath, ["shortName"], "") or dig(ath, ["displayName"], "GOAL")).strip().upper()
            parts = [p for p in nm.split(" ") if p != ""]
            short_nm = parts[len(parts) - 1] if len(parts) > 0 else "GOAL"
            tag = ""
            if dig(dt, ["penaltyKick"], False) == True:
                tag = "(P)"
            elif dig(dt, ["ownGoal"], False) == True:
                tag = "(OG)"
            side = "home" if tid == h_id else "away"
            team_abbr = h_abbr if side == "home" else a_abbr
            goals.append({
                "team": team_abbr,
                "side": side,
                "name": short_nm,
                "clock": clk,
                "minute": g_parsed[0],
                "added": g_parsed[1],
                "tag": tag,
            })

    return {
        "id": str(dig(ev, ["id"], "")),
        "utc": parse_iso_utc_minutes(dig(ev, ["date"], "")),
        "state": state,
        "detail": short_det,
        "clock": clock_disp,
        "clock_min": clk_parsed[0],
        "clock_added": clk_parsed[1],
        "home": h_abbr,
        "away": a_abbr,
        "h_score": h_score,
        "a_score": a_score,
        "goals": goals,
        "h_reds": h_reds,
        "a_reds": a_reds,
    }


def add_month(y, m, delta):
    nm = m + delta
    if nm < 1:
        return [y - 1, 12]
    if nm > 12:
        return [y + 1, 1]
    return [y, nm]


def fetch_matches(ctx):
    # Call 1: Live / active matchday scoreboard (small payload, tight 60s cache).
    r_now = http.get(SCOREBOARD_URL, ttl_seconds = 60)
    ok_now = r_now["status_code"] == 200 and r_now["json"] != None

    # Call 2 (+ optional boundary month): Current month slate + adjacent month
    # near month start/end so Jan 1 / Dec 31 transitions never drop results or
    # upcoming fixtures (ESPN eng.2 accepts YYYYMM, not YYYYMMDD-YYYYMMDD).
    month_specs = [[ctx.now.year, ctx.now.month, 300]]
    if ctx.now.day <= 7:
        pm = add_month(ctx.now.year, ctx.now.month, -1)
        month_specs.append([pm[0], pm[1], 3600])
    elif ctx.now.day >= 24:
        nm = add_month(ctx.now.year, ctx.now.month, 1)
        month_specs.append([nm[0], nm[1], 1800])

    by_id = {}
    order = []
    any_ok = ok_now

    for spec in month_specs:
        ym = str(spec[0]) + pad2(spec[1])
        r_mon = http.get(SCOREBOARD_URL, params = {"dates": ym, "limit": "200"}, ttl_seconds = spec[2])
        if r_mon["status_code"] == 200 and r_mon["json"] != None:
            any_ok = True
            for ev in as_list(dig(r_mon["json"], ["events"], [])):
                m = parse_event(ev)
                if m != None and m["id"] != "":
                    if m["id"] not in by_id:
                        order.append(m["id"])
                    by_id[m["id"]] = m

    # Overlay live matchday last so real-time scores/clocks always win.
    if ok_now:
        for ev in as_list(dig(r_now["json"], ["events"], [])):
            m = parse_event(ev)
            if m != None and m["id"] != "":
                if m["id"] not in by_id:
                    order.append(m["id"])
                by_id[m["id"]] = m

    if not any_ok:
        return [None, False]

    out = [by_id[eid] for eid in order]
    out = sorted(out, key = lambda m: m["utc"])
    return [out, True]


def fetch_standings():
    r = http.get(STANDINGS_URL, ttl_seconds = 900)
    if r["status_code"] != 200 or r["json"] == None:
        return [None, False]
    entries = as_list(dig(r["json"], ["children", 0, "standings", "entries"], []))
    rows = []
    for e in entries:
        abbr = str(dig(e, ["team", "abbreviation"], "")).upper()
        stats = {}
        for s in as_list(dig(e, ["stats"], [])):
            nm = str(dig(s, ["name"], ""))
            stats[nm] = dig(s, ["displayValue"], dig(s, ["value"], "0"))
        rank = to_int(stats.get("rank", len(rows) + 1), len(rows) + 1)
        wins = to_int(stats.get("wins", 0), 0)
        draws = to_int(stats.get("ties", 0), 0)
        losses = to_int(stats.get("losses", 0), 0)
        pts = to_int(stats.get("points", 0), 0)
        gd = to_int(stats.get("pointDifferential", 0), 0)
        rows.append({
            "rank": rank,
            "abbr": abbr,
            "w": wins,
            "d": draws,
            "l": losses,
            "pts": pts,
            "gd": gd,
        })
    rows = sorted(rows, key = lambda x: x["rank"])
    return [rows, True]


def match_involves(m, team_list):
    return (m["home"] in team_list) or (m["away"] in team_list)


def goal_sort_key(g, tracked):
    # Order by (base_min, added_min, tracked_priority).
    bm = g["minute"] if g["minute"] >= 0 else 0
    am = g["added"] if g["added"] >= 0 else 0
    pri = 1 if g["team"] in tracked else 0
    return bm * 1000 + am * 10 + pri


def latest_goal_event(m, tracked):
    gs = m["goals"]
    if len(gs) == 0:
        return None
    best = gs[0]
    best_k = goal_sort_key(best, tracked)
    for g in gs[1:]:
        k = goal_sort_key(g, tracked)
        if k >= best_k:
            best = g
            best_k = k
    return best


def is_fresh_live_goal(m, tracked):
    if m["state"] != "in":
        return False
    # Never pin a GOAL! celebration during Halftime or after Full Time.
    if m["detail"] in ["HT", "FT", "AET", "PEN"]:
        return False
    if m["clock_min"] < 0:
        return False
    g = latest_goal_event(m, tracked)
    if g == None or g["minute"] < 0:
        return False

    cm = m["clock_min"]
    ca = m["clock_added"]
    gm = g["minute"]
    ga = g["added"]

    # Compute elapsed match minutes accurately across 45'+N and 90'+N stoppage time.
    if cm == 45 and gm == 45:
        diff = ca - ga
    elif cm >= 46 and gm == 45:
        # Second half just started: ignore first-half stoppage-time goals once > 48'.
        diff = (cm - 45) + 2
    else:
        diff = (cm + ca) - (gm + ga)

    return diff >= -1 and diff <= 6


def pick_hero_match(matches, tracked, spot):
    # Priority:
    # 1. Live match with a fresh goal (spotlight first, then any tracked)
    # 2. Live match (spotlight first, then any tracked)
    # 3. Upcoming match (spotlight first, then any tracked)
    # 4. Most recent completed match (spotlight first, then any tracked)
    filtered = [m for m in matches if match_involves(m, tracked)]
    if len(filtered) == 0:
        filtered = matches
    if len(filtered) == 0:
        return None

    live_spot = [m for m in filtered if m["state"] == "in" and (m["home"] == spot or m["away"] == spot)]
    live_any = [m for m in filtered if m["state"] == "in"]
    for m in live_spot:
        if is_fresh_live_goal(m, tracked):
            return m
    for m in live_any:
        if is_fresh_live_goal(m, tracked):
            return m
    if len(live_spot) > 0:
        return live_spot[0]
    if len(live_any) > 0:
        return live_any[0]

    pre_spot = [m for m in filtered if m["state"] == "pre" and (m["home"] == spot or m["away"] == spot)]
    pre_any = [m for m in filtered if m["state"] == "pre"]
    post_spot = [m for m in filtered if m["state"] == "post" and (m["home"] == spot or m["away"] == spot)]
    post_any = [m for m in filtered if m["state"] == "post"]

    if len(pre_spot) > 0:
        return pre_spot[0]
    if len(pre_any) > 0:
        return pre_any[0]
    if len(post_spot) > 0:
        return post_spot[len(post_spot) - 1]
    if len(post_any) > 0:
        return post_any[len(post_any) - 1]
    return filtered[0]


# -------------------------------------------------------- GOAL! celebration

def draw_goal_banner(c, ctx, m, goal):
    # High-impact pixel-art GOAL! celebration takeover inside x 8..183.
    scorer_abbr = goal["team"]
    info = club_info(scorer_abbr)
    accent = info[2]
    fg_on_accent = contrast_fg(accent)

    # Subtle sparkle phase derived from ctx.now.unix so consecutive refreshes shimmer.
    phase = (ctx.now.unix // 60) % 2
    c.clear()

    # Double-bar glowing frame in scoring club's colors.
    c.rect(X0, 0, X1, 1, fill = accent)
    c.rect(X0, 30, X1, 31, fill = accent)
    c.rect(X0, 0, X0 + 1, 31, fill = accent)
    c.rect(X1 - 1, 0, X1, 31, fill = accent)

    # Pixel starburst confetti sparkles positioned cleanly clear of crest & text.
    sparks = [
        (X0 + 24, 5), (X0 + 31, 4),
        (X1 - 6, 4), (X1 - 6, 26),
    ]
    for i in range(len(sparks)):
        pt = sparks[i]
        col = "#FFFFFF" if ((i + phase) % 2 == 0) else accent
        c.pixel(pt[0], pt[1], col)
        c.pixel(pt[0] + 1, pt[1], col)

    # Left hero zone: native 16x16 scoring club crest + abbr + pixel goal net.
    draw_crest(c, scorer_abbr, X0 + 4, 4, hero = False)
    c.text(clip(c, scorer_abbr, "4x5", 16), X0 + 5, 22, font = "4x5", color = accent)
    c.sprite(GOAL_NET, X0 + 22, 18, legend = {"W": "#FFFFFF", "G": "#475569", "B": accent})

    # Center celebration zone (x = X0+38 .. X0+110): GOAL! pill + dynamic scoreline.
    c.badge("GOAL!", X0 + 38, 3, color = fg_on_accent, bg = accent, font = "5x7")
    if m["state"] == "in":
        c.status_dot(X0 + 76, 7, "down")
        clk_s = m["clock"] if m["clock"] != "" else "LIVE"
        c.text(clip(c, clk_s, "4x5", 26), X0 + 81, 5, font = "4x5", color = LIVE_RED)
    else:
        c.text("ALERT", X0 + 76, 5, font = "4x5", color = GOLD)

    # Measure scoreline tokens dynamically so double-digit scores never collide.
    h_col = accent if goal["side"] == "home" else SOFT
    a_col = accent if goal["side"] == "away" else SOFT
    h_ab = clip(c, m["home"], "5x7", 18)
    a_ab = clip(c, m["away"], "5x7", 18)
    hs_s = str(m["h_score"])
    as_s = str(m["a_score"])
    sc_font = "7x12"
    ab_font = "5x7"
    gap = 3
    w_ha = c.text_width(h_ab, ab_font)
    w_hs = c.text_width(hs_s, sc_font)
    w_dash = c.text_width("-", "6x8")
    w_as = c.text_width(as_s, sc_font)
    w_aa = c.text_width(a_ab, ab_font)
    total_w = w_ha + gap + w_hs + 2 + w_dash + 2 + w_as + gap + w_aa

    slot_x0 = X0 + 37
    slot_w = 73  # X0+37 .. X0+109 (divider is at X0+112)
    if total_w > slot_w:
        sc_font = "6x8"
        ab_font = "4x5"
        gap = 2
        w_ha = c.text_width(h_ab, ab_font)
        w_hs = c.text_width(hs_s, sc_font)
        w_as = c.text_width(as_s, sc_font)
        w_aa = c.text_width(a_ab, ab_font)
        total_w = w_ha + gap + w_hs + 2 + w_dash + 2 + w_as + gap + w_aa

    sx = slot_x0 + max(0, (slot_w - total_w) // 2)
    ab_y = 17 if ab_font == "5x7" else 18
    sc_y = 15 if sc_font == "7x12" else 17

    c.text(h_ab, sx, ab_y, font = ab_font, color = h_col)
    sx = sx + w_ha + gap
    c.text(hs_s, sx, sc_y, font = sc_font, color = h_col)
    sx = sx + w_hs + 2
    c.text("-", sx, 16, font = "6x8", color = DIM)
    sx = sx + w_dash + 2
    c.text(as_s, sx, sc_y, font = sc_font, color = a_col)
    sx = sx + w_as + gap
    c.text(a_ab, sx, ab_y, font = ab_font, color = a_col)

    # Divider + right scorer callout zone (ends at X0+170 = 178, 3px inside border).
    c.vline(X0 + 112, 4, 24, STRUCT)
    c.text("SCORER", X0 + 116, 4, font = "4x5", color = DIM)
    scorer_line = goal["name"] + goal["tag"]
    c.text(clip(c, scorer_line, "5x7", 55), X0 + 116, 11, font = "5x7", color = INK)
    min_line = goal["clock"] if goal["clock"] != "" else "GOAL"
    c.text(clip(c, min_line + " " + club_info(scorer_abbr)[1], "4x5", 55), X0 + 116, 21, font = "4x5", color = accent)


# --------------------------------------------------------- match detail card

def draw_match_detail(c, m, badge_text, badge_col, off_min):
    c.clear()
    rail(c, badge_col)

    # Header band (y 0..7): football icon + state chip + CHAMPIONSHIP tag.
    draw_ball(c, X0 + 4, 0)
    nx = chip(c, badge_text, badge_col, X0 + 14, 0, contrast_fg(badge_col))
    if m["state"] == "in" and m["clock"] != "":
        c.text(clip(c, m["clock"], "4x5", 28), nx + 1, 1, font = "4x5", color = LIVE_RED)
    c.text("CHAMPIONSHIP", X1, 1, font = "4x5", color = EFL_SKY, align = "right")
    c.hline(X0 + 4, 8, SW - 4, STRUCT)

    # Left hero zone (x 12..108): home 16x16 crest + score + away 16x16 crest.
    h_info = club_info(m["home"])
    a_info = club_info(m["away"])

    draw_crest(c, m["home"], X0 + 4, 10)
    c.text(clip(c, m["home"], "4x5", 18), X0 + 5, 27, font = "4x5", color = h_info[2])
    if m["h_reds"] > 0:
        c.sprite(RED_CARD_4X6, X0 + 22, 11, legend = {"R": LIVE_RED})

    draw_crest(c, m["away"], X0 + 80, 10)
    c.text(clip(c, m["away"], "4x5", 18), X0 + 81, 27, font = "4x5", color = a_info[2])
    if m["a_reds"] > 0:
        c.sprite(RED_CARD_4X6, X0 + 74, 11, legend = {"R": LIVE_RED})

    center_x = X0 + 50
    if m["state"] == "pre":
        c.text("VS", center_x, 15, font = "7x12", color = GOLD, align = "center")
    else:
        score_s = str(m["h_score"]) + "-" + str(m["a_score"])
        sc_font = "7x12" if c.text_width(score_s, "7x12") <= 44 else "6x8"
        sc_y = 13 if sc_font == "7x12" else 15
        c.text(score_s, center_x, sc_y, font = sc_font, color = INK, align = "center")
        st_sub = m["detail"] if m["detail"] != "" else ("LIVE" if m["state"] == "in" else "FT")
        c.text(clip(c, st_sub, "4x5", 42), center_x, 26, font = "4x5", color = LIVE_RED if m["state"] == "in" else DIM, align = "center")

    # Vertical divider between hero scoreboard and right event/kickoff pane.
    div_x = X0 + 100
    rz = div_x + 4
    rw = X1 - rz + 1  # 72px detail column
    c.vline(div_x, 10, 21, STRUCT)

    if m["state"] == "pre":
        ko = format_local_kickoff(m["utc"], off_min)
        c.text("KICKOFF", rz, 10, font = "4x5", color = DIM)
        c.text(clip(c, ko[0], "4x5", rw), rz, 17, font = "4x5", color = INK)
        c.text(clip(c, ko[1], "5x7", rw), rz, 24, font = "5x7", color = PROMO_GREEN)
    else:
        gs = m["goals"]
        if len(gs) == 0:
            lbl = "NO GOALS YET" if m["state"] == "in" else "CLEAN SHEET"
            c.text(clip(c, lbl, "4x5", rw), rz, 17, font = "4x5", color = DIM)
        else:
            start = len(gs) - 3 if len(gs) > 3 else 0
            ry = 10
            for idx in range(start, len(gs)):
                g = gs[idx]
                gcol = club_info(g["team"])[2]
                c.rect(rz, ry + 1, rz + 1, ry + 4, fill = gcol)
                line_s = g["name"] + " " + g["clock"] + g["tag"]
                c.text(clip(c, line_s, "4x5", rw - 4), rz + 4, ry, font = "4x5", color = INK if idx == len(gs) - 1 else SOFT)
                ry = ry + 7


# ----------------------------------------------------------- page 1: live

def live(c, ctx):
    tracked_info = parse_tracked_teams(ctx)
    spot_info = resolve_spotlight(ctx, tracked_info[2])
    spot = spot_info[0]
    tracked = effective_tracked(tracked_info[0], spot, spot_info[1])
    gmode = goal_alert_mode(ctx)
    off_min = tz_offset_minutes(ctx)

    res = fetch_matches(ctx)
    if not res[1]:
        draw_fallback(c, OFFLINE, "OFFLINE", "LIVE FEED UNAVAILABLE", "CHECK NETWORK CONNECTION")
        return

    matches = res[0]
    hero = pick_hero_match(matches, tracked, spot)
    if hero == None:
        draw_fallback(c, PROMO_GREEN, "EFL", "ALL CAUGHT UP", "NO SCHEDULED FIXTURES", PROMO_GREEN)
        return

    if gmode == "live" and is_fresh_live_goal(hero, tracked):
        g = latest_goal_event(hero, tracked)
        if g != None:
            draw_goal_banner(c, ctx, hero, g)
            return
    elif gmode == "always":
        # Prefer a live scoring match over past matches so live escalations never
        # show an old fixture's goal while a match is currently underway.
        live_scoring = [m for m in matches if m["state"] == "in" and match_involves(m, tracked) and len(m["goals"]) > 0]
        if len(live_scoring) > 0:
            sm = live_scoring[0]
            for m in live_scoring:
                if m["home"] == spot or m["away"] == spot:
                    sm = m
                    break
            g = latest_goal_event(sm, [spot] if (sm["home"] == spot or sm["away"] == spot) else tracked)
            if g != None:
                draw_goal_banner(c, ctx, sm, g)
                return
        # Outside live play, preview on the most recent scoring match for tracked clubs.
        scoring_ms = [m for m in matches if match_involves(m, tracked) and len(m["goals"]) > 0]
        if len(scoring_ms) > 0:
            sm = scoring_ms[len(scoring_ms) - 1]
            pick_g = latest_goal_event(sm, tracked)
            for g in sm["goals"]:
                if g["team"] == spot:
                    pick_g = g
            if pick_g != None:
                draw_goal_banner(c, ctx, sm, pick_g)
                return

    if hero["state"] == "in":
        draw_match_detail(c, hero, "LIVE", LIVE_RED, off_min)
    elif hero["state"] == "pre":
        draw_match_detail(c, hero, "NEXT", PROMO_GREEN, off_min)
    else:
        draw_match_detail(c, hero, "FINAL", EFL_SKY, off_min)


# ----------------------------------------------------------- page 2: scores

def scores(c, ctx):
    tracked_info = parse_tracked_teams(ctx)
    show_all = tracked_info[1]
    spot_info = resolve_spotlight(ctx, tracked_info[2])
    spot = spot_info[0]
    tracked = effective_tracked(tracked_info[0], spot, spot_info[1])
    off_min = tz_offset_minutes(ctx)

    res = fetch_matches(ctx)
    if not res[1]:
        draw_fallback(c, OFFLINE, "OFFLINE", "MATCHDAY UNAVAILABLE", "RETRYING NEXT REFRESH")
        return

    matches = res[0]
    filtered = [m for m in matches if match_involves(m, tracked)]
    if len(filtered) == 0:
        draw_fallback(c, PROMO_GREEN, "SCORES", "NO MATCHES FOUND", "ALL CAUGHT UP", PROMO_GREEN)
        return

    now_min = ctx.now.unix // 60
    live_ms = [m for m in filtered if m["state"] == "in"]
    near_ms = [m for m in filtered if m["state"] != "in" and abs(m["utc"] - now_min) <= 5760]
    if len(near_ms) == 0:
        # Outside active matchday window (e.g. international break), show nearest fixtures first.
        near_ms = sorted(filtered, key = lambda m: abs(m["utc"] - now_min))

    ordered = []
    for grp in [live_ms, near_ms]:
        for m in grp:
            if (m["home"] == spot or m["away"] == spot) and m not in ordered:
                ordered.append(m)
        for m in grp:
            if m not in ordered:
                ordered.append(m)

    # Rotate 4-match pages across refreshes so even all 24 teams get full coverage.
    per_page = 4
    total = len(ordered)
    num_slices = (total + per_page - 1) // per_page
    slice_idx = (ctx.now.unix // 300) % num_slices if num_slices > 1 else 0
    start = slice_idx * per_page
    shown = ordered[start:start + per_page]

    has_live = len(live_ms) > 0
    rail_col = LIVE_RED if has_live else EFL_SKY

    c.clear()
    rail(c, rail_col)
    draw_ball(c, X0 + 4, 0)
    tag = "LIVE" if has_live else "EFL"
    nx = chip(c, tag, rail_col, X0 + 14, 0, contrast_fg(rail_col))
    scope = "ALL 24" if show_all else (str(len(tracked)) + " CLUBS" if len(tracked) > 1 else tracked[0])
    c.text(clip(c, scope, "4x5", 46), nx + 1, 1, font = "4x5", color = SOFT)

    if num_slices > 1:
        pg_s = str(slice_idx + 1) + "/" + str(num_slices) + " (+" + str(total - len(shown)) + ")"
        c.text(pg_s, X1, 1, font = "4x5", color = GOLD, align = "right")
    else:
        c.text("MATCHDAY", X1, 1, font = "4x5", color = DIM, align = "right")
    c.hline(X0 + 4, 8, SW - 4, STRUCT)

    # 2 columns x 2 rows = 4 crisp match tiles inside x 12..183, y 10..31.
    col_x = [X0 + 4, X0 + 91]
    col_w = 84
    row_y = [11, 22]
    c.vline(X0 + 89, 10, 21, STRUCT)

    for i in range(len(shown)):
        m = shown[i]
        cx = col_x[i % 2]
        cy = row_y[i // 2]
        h_col = club_info(m["home"])[2]
        a_col = club_info(m["away"])[2]
        is_spot = (m["home"] == spot or m["away"] == spot)

        c.rect(cx, cy, cx + 1, cy + 3, fill = h_col)
        c.rect(cx, cy + 4, cx + 1, cy + 7, fill = a_col)

        if m["state"] == "pre":
            ko = format_local_kickoff(m["utc"], off_min)
            pair = m["home"] + "-" + m["away"]
            c.text(clip(c, pair, "4x5", 44), cx + 4, cy + 1, font = "4x5", color = GOLD if is_spot else INK)
            c.text(clip(c, ko[1], "4x5", 34), cx + col_w, cy + 1, font = "4x5", color = PROMO_GREEN, align = "right")
        else:
            # Left maxw=54 (cx+4..cx+57), right maxw=25 (cx+59..cx+83) -> >=1px guaranteed buffer.
            score_line = m["home"] + " " + str(m["h_score"]) + "-" + str(m["a_score"]) + " " + m["away"]
            c.text(clip(c, score_line, "4x5", 54), cx + 4, cy + 1, font = "4x5", color = GOLD if is_spot else INK)
            st_lbl = m["clock"] if m["state"] == "in" else "FT"
            if st_lbl == "":
                st_lbl = "LIVE"
            c.text(clip(c, st_lbl, "4x5", 25), cx + col_w, cy + 1, font = "4x5", color = LIVE_RED if m["state"] == "in" else DIM, align = "right")


# ---------------------------------------------------------- page 3: results

def results(c, ctx):
    tracked_info = parse_tracked_teams(ctx)
    spot_info = resolve_spotlight(ctx, tracked_info[2])
    spot = spot_info[0]
    tracked = effective_tracked(tracked_info[0], spot, spot_info[1])
    off_min = tz_offset_minutes(ctx)

    res = fetch_matches(ctx)
    if not res[1]:
        draw_fallback(c, OFFLINE, "OFFLINE", "RESULTS UNAVAILABLE", "RETRYING NEXT REFRESH")
        return

    matches = res[0]
    done_spot = [m for m in matches if m["state"] == "post" and (m["home"] == spot or m["away"] == spot)]
    done_tracked = [m for m in matches if m["state"] == "post" and match_involves(m, tracked)]
    done_any = [m for m in matches if m["state"] == "post"]

    pick = None
    if len(done_spot) > 0:
        pick = done_spot[len(done_spot) - 1]
    elif len(done_tracked) > 0:
        pick = done_tracked[len(done_tracked) - 1]
    elif len(done_any) > 0:
        pick = done_any[len(done_any) - 1]

    if pick == None:
        draw_fallback(c, EFL_SKY, "RESULT", "NO RECENT RESULTS", "CHECK BACK AFTER MATCHDAY", EFL_SKY)
        return

    badge_txt = "FINAL"
    badge_col = EFL_SKY
    if pick["home"] == spot or pick["away"] == spot:
        my_sc = pick["h_score"] if pick["home"] == spot else pick["a_score"]
        op_sc = pick["a_score"] if pick["home"] == spot else pick["h_score"]
        if my_sc > op_sc:
            badge_txt = "WIN"
            badge_col = PROMO_GREEN
        elif my_sc < op_sc:
            badge_txt = "LOSS"
            badge_col = LIVE_RED
        else:
            badge_txt = "DRAW"
            badge_col = WARN_AMBER

    draw_match_detail(c, pick, badge_txt, badge_col, off_min)


# ------------------------------------------------------------ page 4: table

def zone_color(rank):
    if rank <= 2:
        return PROMO_GREEN
    if rank <= 6:
        return GOLD
    if rank >= 22:
        return LIVE_RED
    return SOFT


def table(c, ctx):
    tracked_info = parse_tracked_teams(ctx)
    show_all = tracked_info[1]
    spot_info = resolve_spotlight(ctx, tracked_info[2])
    spot = spot_info[0]
    tracked = effective_tracked(tracked_info[0], spot, spot_info[1])

    res = fetch_standings()
    if not res[1]:
        draw_fallback(c, OFFLINE, "OFFLINE", "TABLE UNAVAILABLE", "RETRYING NEXT REFRESH")
        return

    rows = res[0]
    if len(rows) == 0:
        draw_fallback(c, EFL_SKY, "TABLE", "NO STANDINGS YET", "SEASON NOT STARTED", EFL_SKY)
        return

    # Show 6 rows per screen in two 3-row columns.
    picked = []
    slice_tag = ""
    if show_all:
        # Rotate through all 24 clubs in 4 slices (1-6, 7-12, 13-18, 19-24).
        per_slice = 6
        num_slices = (len(rows) + per_slice - 1) // per_slice
        s_idx = (ctx.now.unix // 300) % num_slices if num_slices > 1 else 0
        picked = rows[s_idx * per_slice:s_idx * per_slice + per_slice]
        if num_slices > 1:
            slice_tag = str(s_idx + 1) + "/" + str(num_slices)
    else:
        for r in rows:
            if r["abbr"] == spot and len(picked) < 6:
                picked.append(r)
                break
        for r in rows:
            if r["abbr"] in tracked and r not in picked and len(picked) < 6:
                picked.append(r)
        for r in rows:
            if r not in picked and len(picked) < 6:
                picked.append(r)
        picked = sorted(picked[:6], key = lambda r: r["rank"])

    picked = picked[:6]

    c.clear()
    rail(c, PROMO_GREEN)
    nx = chip(c, "TABLE", PROMO_GREEN, X0 + 4, 0, "black")
    title_s = "CHAMPIONSHIP " + slice_tag if slice_tag != "" else "EFL CHAMPIONSHIP"
    c.text(clip(c, title_s, "4x5", 104), nx + 1, 1, font = "4x5", color = EFL_SKY)
    c.text("PTS", X1, 1, font = "4x5", color = DIM, align = "right")
    c.hline(X0 + 4, 8, SW - 4, STRUCT)

    col_x = [X0 + 4, X0 + 91]
    col_w = 84
    c.vline(X0 + 89, 10, 21, STRUCT)

    for idx in range(len(picked)):
        r = picked[idx]
        col = idx // 3
        row = idx % 3
        cx = col_x[col]
        cy = 10 + row * 7
        is_tracked = (r["abbr"] in tracked and not show_all) or (r["abbr"] == spot)
        zcol = zone_color(r["rank"])

        if r["abbr"] == spot:
            c.rect(cx, cy, cx + col_w, cy + 6, fill = "#1A1E2A")

        rk_s = fmt.pad(r["rank"], 2) if r["rank"] < 10 else str(r["rank"])
        c.text(rk_s, cx + 1, cy + 1, font = "4x5", color = zcol)

        ccol = club_info(r["abbr"])[2]
        c.rect(cx + 12, cy + 2, cx + 14, cy + 4, fill = ccol)
        c.text(clip(c, r["abbr"], "4x5", 18), cx + 17, cy + 1, font = "4x5", color = GOLD if is_tracked else INK)

        gd_s = ("+" + str(r["gd"])) if r["gd"] > 0 else str(r["gd"])
        c.text(clip(c, gd_s, "4x5", 24), cx + 62, cy + 1, font = "4x5", color = DIM, align = "right")
        c.text(clip(c, str(r["pts"]), "4x5", 18), cx + col_w - 1, cy + 1, font = "4x5", color = INK if is_tracked else SOFT, align = "right")


# ------------------------------------------------------------- page 5: club

def fetch_club_form(espn_id, abbr):
    if espn_id == "" or espn_id == "0":
        return []
    url = BASE + "site/v2/sports/soccer/eng.2/teams/" + str(espn_id) + "/schedule"
    r = http.get(url, ttl_seconds = 900)
    if r["status_code"] != 200 or r["json"] == None:
        return []
    evs = as_list(dig(r["json"], ["events"], []))
    done = []
    for ev in evs:
        comp = dig(ev, ["competitions", 0], {})
        st = str(dig(comp, ["status", "type", "state"], "")).lower()
        if st != "post":
            continue
        comps = as_list(dig(comp, ["competitors"], []))
        if len(comps) < 2:
            continue
        my_sc = -1
        op_sc = -1
        for item in comps:
            ab = str(dig(item, ["team", "abbreviation"], "")).upper()
            sc_obj = dig(item, ["score"], 0)
            sc = to_int(dig(sc_obj, ["value"], sc_obj) if type(sc_obj) == "dict" else sc_obj, 0)
            if ab == abbr:
                my_sc = sc
            else:
                op_sc = sc
        if my_sc >= 0 and op_sc >= 0:
            res = "W" if my_sc > op_sc else ("L" if my_sc < op_sc else "D")
            done.append([parse_iso_utc_minutes(dig(ev, ["date"], "")), res])
    done = sorted(done, key = lambda x: x[0])
    form = [x[1] for x in done]
    if len(form) > 5:
        form = form[len(form) - 5:]
    return form


def club(c, ctx):
    tracked_info = parse_tracked_teams(ctx)
    spot_info = resolve_spotlight(ctx, tracked_info[2])
    spot = spot_info[0]
    info = club_info(spot)
    off_min = tz_offset_minutes(ctx)

    st_res = fetch_standings()
    m_res = fetch_matches(ctx)

    if not st_res[1] and not m_res[1]:
        draw_fallback(c, OFFLINE, "OFFLINE", info[1], "FEED UNAVAILABLE")
        return

    row = None
    if st_res[1]:
        for r in st_res[0]:
            if r["abbr"] == spot:
                row = r
                break

    # Pull full 5-match form from season schedule (falls back to matchday feed).
    form = fetch_club_form(info[0], spot)
    need_form = len(form) == 0
    next_m = None
    if m_res[1]:
        club_ms = [m for m in m_res[0] if m["home"] == spot or m["away"] == spot]
        for m in club_ms:
            if m["state"] == "post" and need_form:
                my_sc = m["h_score"] if m["home"] == spot else m["a_score"]
                op_sc = m["a_score"] if m["home"] == spot else m["h_score"]
                if my_sc > op_sc:
                    form.append("W")
                elif my_sc < op_sc:
                    form.append("L")
                else:
                    form.append("D")
            elif m["state"] == "pre" and next_m == None:
                next_m = m
        if len(form) > 5:
            form = form[len(form) - 5:]

    accent = info[2]
    c.clear()
    rail(c, accent)

    # Left: native 26x26 hero club crest centered vertically.
    draw_crest(c, spot, X0 + 4, 3, hero = True)

    # Center (x=42..118, 76px usable width): fits "SOUTHAMPTON" & "22W-12D-12L".
    cx = X0 + 34
    c.text(clip(c, info[1], "5x7", 76), cx, 2, font = "5x7", color = accent)

    if row != None:
        rk = row["rank"]
        zcol = zone_color(rk)
        ztag = "PROMO" if rk <= 2 else ("PLAYOFF" if rk <= 6 else ("RELEG" if rk >= 22 else "EFL"))
        c.badge("#" + str(rk) + " " + ztag, cx, 11, color = contrast_fg(zcol), bg = zcol, font = "4x5")
        rec = str(row["w"]) + "W-" + str(row["d"]) + "D-" + str(row["l"]) + "L"
        gd_s = ("+" + str(row["gd"])) if row["gd"] > 0 else str(row["gd"])
        c.text(clip(c, rec, "4x5", 76), cx, 20, font = "4x5", color = INK)
        c.text(clip(c, str(row["pts"]) + " PTS  GD " + gd_s, "4x5", 76), cx, 26, font = "4x5", color = SOFT)
    else:
        c.text(clip(c, "EFL CHAMPIONSHIP", "4x5", 76), cx, 13, font = "4x5", color = EFL_SKY)

    # Right: Recent 5-match form tiles + next fixture.
    div_x = X0 + 114
    rx = div_x + 4
    rw = X1 - rx + 1
    c.vline(div_x, 3, 26, STRUCT)

    c.text("FORM", rx, 2, font = "4x5", color = DIM)
    if len(form) == 0:
        c.text("---", rx, 9, font = "4x5", color = DIM)
    else:
        fx = rx
        for ch in form:
            fcol = PROMO_GREEN if ch == "W" else (LIVE_RED if ch == "L" else WARN_AMBER)
            c.rect(fx, 9, fx + 7, 15, fill = fcol)
            c.text(ch, fx + 2, 10, font = "4x5", color = contrast_fg(fcol))
            fx = fx + 9

    if next_m != None:
        opp = next_m["away"] if next_m["home"] == spot else next_m["home"]
        ha = "VS " if next_m["home"] == spot else "@ "
        ko = format_local_kickoff(next_m["utc"], off_min)
        c.text(clip(c, ha + opp, "4x5", rw), rx, 19, font = "4x5", color = INK)
        c.text(clip(c, ko[2], "4x5", rw), rx, 26, font = "4x5", color = PROMO_GREEN)
    else:
        c.text("NEXT: TBD", rx, 20, font = "4x5", color = DIM)
