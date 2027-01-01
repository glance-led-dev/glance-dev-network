# F1 - Broadcast Live (192x32).
#
# DESIGN. A broadcast timing graphic on a black ground. The F1 mark shares a
# page with the grand prix it announces, so the app identifies itself without
# spending a whole page on a logo. Every other page is a board: position,
# livery-coloured driver, gap, tyre. All pages keep EDGE (4 px) clear on both
# sides so the boards don't merge into the apps before and after this one in
# the scroll stream.
#
# A real page rotation (the panel requests one render per page, in manifest
# order -- no single page faking frames off the wall clock). Two rotations off
# one fixed 4-page manifest. Field is 22 cars (11 teams x 2 since the 2026
# grid expansion). The order board holds 8/page on a 192 panel, 9/page on
# 384/640:
#
#   BETWEEN SESSIONS                LIVE SESSION
#   1 event  F1 mark + next race    1 event  F1 mark + LIVE, flag/lap/temp
#   2 last race  P1-8 / P1-12       2 order  P1-8 / P1-9
#   3 last race  P9-16 / P13-22     3 order  P9-16 / P10-18
#   4 calendar                      4 order  P17-22 / P19-22
#
#   OFF-SEASON (season over, or next season's opener not yet run)
#   1 event  F1 mark + countdown to the opener
#   2 WDC and WCC side by side
#   3 winners  rounds 1-12
#   4 winners  rounds 13-24
#
# On a 192 panel, order1-2's last-race pages cover P1-16 only -- P17-22 don't
# have a between-sessions slot (order3 is needed for the calendar instead of
# a third last-race page). On 384/640, order1-2 already covers the full
# 22-car field (12+12), so nothing is missed there.
#
# Data: OpenF1 (api.openf1.org) for live timing, weather and stints -- free, no
# key; no "current session" endpoint, so the app checks the latest session is
# actually inside its live window (plus a post-session grace). Jolpica-Ergast
# (api.jolpi.ca) for the calendar and the last result.

# OpenF1's race_control feed reports flag state as text, not a numeric code.
F1_FLAG_COLOR = {
    "GREEN": "#22C55E",
    "YELLOW": "#FACC15",
    "DOUBLE YELLOW": "#FACC15",
    "RED": "#EF4444",
    "SAFETY CAR": "#FACC15",
    "VIRTUAL SAFETY CAR": "#FACC15",
    "CHEQUERED": "#E2E8F0",
    "CLEAR": "#22C55E",
}

# OpenF1's weather feed only exposes a binary rainfall flag -- DRY/RAIN are the
# only two conditions it can actually back up.
WEATHER_COLOR = {
    "DRY": "#FACC15",
    "RAIN": "#38BDF8",
}

# Current tyre compound: a small black chip with the compound letter in its
# real broadcast color, legible regardless of the row's livery color.
TIRE_BADGE = {
    "SOFT": ("S", "#E32227"),
    "MEDIUM": ("M", "#FFD700"),
    "HARD": ("H", "#FFFFFF"),
    "INTERMEDIATE": ("I", "#22C55E"),
    "WET": ("W", "#2563EB"),
}

# Team livery hex, keyed by Jolpica/Ergast constructorId. Live rows get their
# colour straight from OpenF1's team_colour field; the between-sessions LAST
# RACE board has no OpenF1 data, so it maps the Jolpica constructorId here to
# put each driver's name in the team colour. Same values the mock board uses.
F1_TEAM_COLOR = {
    "red_bull": "#1E5BC6",
    "mclaren": "#FF8000",
    "ferrari": "#DC0000",
    "mercedes": "#00D2BE",
    "aston_martin": "#006F62",
    "alpine": "#0090FF",
    "williams": "#005AFF",
    "rb": "#2647D8",
    "racing_bulls": "#2647D8",
    "alphatauri": "#2647D8",
    "sauber": "#C00000",
    "kick_sauber": "#C00000",
    "audi": "#C00000",
    "haas": "#B6BABD",
    "cadillac": "#C8102E",
}

def team_color(constructor_id, fallback):
    return F1_TEAM_COLOR.get(str(constructor_id).lower().strip(), fallback)

# Name/gap text on the live and post-session livery rows. Keyed by a
# lowercase substring of OpenF1's team_name (or the mock's team id).
# Mercedes' teal sat right on the black/white cutoff and came out white;
# Alpine gets its BWT pink on the blue, like the car. Everyone else keeps
# the usual black-or-white-by-brightness pick.
F1_TEAM_TEXT = {
    "mercedes": "#000000",
    "alpine": "#FF87BC",
}

def row_text_color(team_name, bg):
    t = str(team_name).lower()
    for k, v in F1_TEAM_TEXT.items():
        if k in t:
            return v
    return best_text_color(bg)

MONTHS_FULL = ["JANUARY", "FEBRUARY", "MARCH", "APRIL", "MAY", "JUNE", "JULY",
               "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER", "DECEMBER"]

COLORS = {
    "bg": "#07090D",
    "panel": "#141A22",
    "line": "#2A3544",
    "text": "#F4F7FB",
    "muted": "#8B9BB0",
    "accent": "#E10600",
    "accent2": "#FFD166",
    "error": "#FF5D73",
}

GOLD = "#FFD700"

# Clear columns at the left and right edge of every page.
EDGE = 4

# F1 mark on the event page: 44x12 keeps the 90:24 artwork's ratio and is as
# wide as the NEXT RACE tag under it (41 px in 4x5).
LOGO_W, LOGO_H = 44, 12

# Race date/time on the next-race page and the calendar: F1 red.
DATE_COLOR = "#E10600"

# Bitmap fonts have no accented glyphs and skip them silently -- "Hülkenberg"
# drew as HLKENBERG. Fold to plain ASCII after upper-casing.
ASCII_FOLD = {
    "Á": "A", "À": "A", "Â": "A", "Ä": "A", "Ã": "A", "Å": "A",
    "É": "E", "È": "E", "Ê": "E", "Ë": "E",
    "Í": "I", "Ì": "I", "Î": "I", "Ï": "I",
    "Ó": "O", "Ò": "O", "Ô": "O", "Ö": "O", "Õ": "O", "Ø": "O",
    "Ú": "U", "Ù": "U", "Û": "U", "Ü": "U",
    "Ç": "C", "Ñ": "N",
}

# The narrow event page runs circuit + session on one 92 px row.
SESSION_SHORT = {"QUALIFYING": "QUALI"}

# Lit glyph height per font, measured off the rendered previews. Rows that mix
# fonts share a bottom edge: draw each at top_for(font, row_bottom).
FONT_H = {"8x10": 10, "6x8": 8, "5x7": 7, "4x5": 5, "picopixel": 5}

def top_for(font, bottom):
    return bottom - FONT_H[font] + 1

# Broadcast abbreviations for flag states that outgrow their slot. A plain
# word-cut would turn VIRTUAL SAFETY CAR into "VIRTUAL SAFETY" -- a different
# state -- so these swap in whole instead.
FLAG_SHORT = {
    "VIRTUAL SAFETY CAR": "VSC",
    "SAFETY CAR": "SC",
    "DOUBLE YELLOW": "DBL YELLOW",
}

# Once a race weekend starts, the latest session stays up until the next one
# begins (OpenF1's "latest" moves on by itself when it does). A finished race
# instead stays up until 11:59 PM in the chosen time zone. This cap only
# catches a weekend whose race never ran, so a Friday practice can't hold the
# board for weeks.
F1_HOLD_SECONDS = 4 * 86400

# circuit_id / circuit_short_name -> (asset, native width, native height).
# Each asset is pre-sized in Python so it is drawn at its own dimensions, not
# stretched into a fixed box.
F1_TRACK_ASSET = {
    "albert_park": ("track-albert-park.png", 50, 25),
    "americas": ("track-americas.png", 35, 25),
    "bahrain": ("track-bahrain.png", 38, 25),
    "baku": ("track-baku.png", 39, 25),
    "catalunya": ("track-catalunya.png", 59, 18),
    "hungaroring": ("track-hungaroring.png", 23, 25),
    "imola": ("track-imola.png", 45, 25),
    "interlagos": ("track-interlagos.png", 41, 25),
    "istanbul": ("track-istanbul.png", 39, 25),
    "jeddah": ("track-jeddah.png", 43, 25),
    "losail": ("track-losail.png", 35, 25),
    "marina_bay": ("track-marina-bay.png", 39, 25),
    "miami": ("track-miami.png", 59, 23),
    "monaco": ("track-monaco.png", 38, 25),
    "monza": ("track-monza.png", 50, 25),
    "nurburgring": ("track-nurburgring.png", 27, 25),
    "red_bull_ring": ("track-red-bull-ring.png", 38, 25),
    "ricard": ("track-ricard.png", 58, 25),
    "rodriguez": ("track-rodriguez.png", 39, 25),
    "silverstone": ("track-silverstone.png", 25, 25),
    "vegas": ("track-vegas.png", 44, 25),
    "villeneuve": ("track-villeneuve.png", 45, 25),
    "yas_marina": ("track-yas-marina.png", 59, 24),
    "zandvoort": ("track-zandvoort.png", 29, 25),
}
FALLBACK_TRACK_W, FALLBACK_TRACK_H = 31, 26

# circuit_short_name (from OpenF1 sessions) -> circuit_id (Jolpica/asset key).
CIRCUIT_ALIAS = {
    "melbourne": "albert_park",
    "sakhir": "bahrain",
    "jeddah": "jeddah",
    "shanghai": "shanghai",
    "suzuka": "suzuka",
    "miami": "miami",
    "imola": "imola",
    "monte carlo": "monaco",
    "monaco": "monaco",
    "catalunya": "catalunya",
    "barcelona": "catalunya",
    "montreal": "villeneuve",
    "spielberg": "red_bull_ring",
    "silverstone": "silverstone",
    "spa-francorchamps": "spa",
    "spa": "spa",
    "budapest": "hungaroring",
    "hungaroring": "hungaroring",
    "zandvoort": "zandvoort",
    "monza": "monza",
    "baku": "baku",
    "singapore": "marina_bay",
    "marina bay": "marina_bay",
    "austin": "americas",
    "mexico city": "rodriguez",
    "interlagos": "interlagos",
    "sao paulo": "interlagos",
    "las vegas": "vegas",
    "lusail": "losail",
    "losail": "losail",
    "yas marina": "yas_marina",
    "abu dhabi": "yas_marina",
}

SHAPE_POINTS = {
    "roadcourse": [(0.1, 0.1), (0.4, 0.0), (0.6, 0.2), (0.5, 0.4), (0.9, 0.3), (1.0, 0.6), (0.7, 0.9), (0.4, 0.7), (0.2, 1.0), (0.0, 0.6)],
}

# ---------- small helpers ----------

def safe_input(ctx, key, fallback):
    value = ctx.inputs.get(key, fallback)
    if value == None or value == "":
        return fallback
    return value

# Every API string goes through here before it's drawn. Prefer ending on a
# whole word ("MIAMI INTERNATIONAL" from "... AUTODROME") unless that throws
# away more than ~30% of the characters; otherwise cut mid-word and end on
# ".." so the cut reads as deliberate. "" only when not even ".." fits.
def fit_text(c, text, font, max_w):
    if text == "" or c.text_width(text, font) <= max_w:
        return text
    words = text.split(" ")
    for i in range(len(words) - 1, 0, -1):
        cand = " ".join(words[:i])
        if c.text_width(cand, font) <= max_w:
            if len(cand) * 10 >= len(text) * 7:
                return cand
            break
    for n in range(len(text) - 1, 0, -1):
        cand = text[:n].rstrip(" -") + ".."
        if c.text_width(cand, font) <= max_w:
            return cand
    return ""

# Largest font first; within a font, the fullest wording that fits. Past the
# last font, hard-clip the shortest wording.
def fit_ladder(c, variants, fonts, max_w):
    for f in fonts:
        for v in variants:
            if c.text_width(v, f) <= max_w:
                return v, f
    f = fonts[len(fonts) - 1]
    return fit_text(c, variants[len(variants) - 1], f, max_w), f

# "SAUDI ARABIAN GRAND PRIX" -> "SAUDI ARABIAN GP" -> "SAUDI ARABIAN"; a
# hyphenated name also tries its first half (BARCELONA-CATALUNYA -> BARCELONA).
def race_variants(name):
    out = [name]
    if name.endswith(" GRAND PRIX"):
        base = name[:len(name) - len(" GRAND PRIX")]
        out.append(base + " GP")
        out.append(base)
        if "-" in base:
            out.append(base.split("-")[0])
    elif " GRAND PRIX " in name:
        # "BAHRAIN GRAND PRIX IN SEPANG" -> "BAHRAIN GP IN SEPANG": keep the
        # whole name and let the font ladder shrink it rather than cut it off.
        out.append(name.replace(" GRAND PRIX ", " GP "))
    return out

def up(s):
    t = str(s).upper()
    for k, v in ASCII_FOLD.items():
        t = t.replace(k, v)
    return t

def yiq_of(hex_color):
    h = hex_color.lstrip("#")
    if len(h) < 6:
        return 128
    r = int(h[0:2], 16)
    g = int(h[2:4], 16)
    b = int(h[4:6], 16)
    return (r * 299 + g * 587 + b * 114) // 1000

def best_text_color(hex_color):
    return "#111111" if yiq_of(hex_color) >= 150 else "#FFFFFF"

def http_json(url, ttl, params = None):
    if params:
        response = http.get(url, params = params, ttl_seconds = ttl)
    else:
        response = http.get(url, ttl_seconds = ttl)
    status = response["status_code"]
    if status != 200:
        return {"ok": False, "status": status}
    data = response["json"]
    if data == None:
        return {"ok": False, "status": status}
    return {"ok": True, "status": status, "data": data}

def clean_name(raw):
    return str(raw).strip().upper()

def short_circuit(name):
    t = str(name).upper()
    for pre in ("AUTODROMO NAZIONALE DI ", "AUTODROMO INTERNAZIONALE ",
                "AUTODROMO INTERNACIONAL ", "AUTODROMO ",
                "CIRCUIT DE BARCELONA-", "CIRCUIT DE ", "CIRCUIT PARK ",
                "CIRCUIT OF THE ", "CIRCUIT GILLES ", "CIRCUIT "):
        if t.startswith(pre):
            t = t[len(pre):]
    for suf in (" INTERNATIONAL CIRCUIT", " STREET CIRCUIT", " CITY CIRCUIT",
                " GRAND PRIX CIRCUIT", " RACE CIRCUIT", " CIRCUIT",
                " INTERNATIONAL AUTODROME", " AUTODROME"):
        if t.endswith(suf):
            t = t[:-len(suf)]
    # No character cap here -- the drawing side measures and truncates to the
    # pixels it actually has.
    return t.strip()

def mark_duplicate_names(rows):
    counts = {}
    for row in rows:
        n = row["name"]
        counts[n] = counts.get(n, 0) + 1
    for row in rows:
        if counts.get(row["name"], 0) <= 1:
            row["initial"] = ""
    return rows

# ---------- time ----------

def _days_from_civil(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = (yy if yy >= 0 else yy - 399) // 400
    yoe = yy - era * 400
    mm = m + (-3 if m > 2 else 9)
    doy = (153 * mm + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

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

def ordinal_suffix(day):
    if day == 11 or day == 12 or day == 13:
        return "TH"
    r = day % 10
    if r == 1:
        return "ST"
    if r == 2:
        return "ND"
    if r == 3:
        return "RD"
    return "TH"

def parse_iso(s):
    text = str(s)
    y = int(text[0:4])
    mo = int(text[5:7])
    d = int(text[8:10])
    h = int(text[11:13]) if len(text) >= 16 else 0
    mi = int(text[14:16]) if len(text) >= 16 else 0
    return y, mo, d, h, mi

def offset_seconds_for_zone(tz_name):
    r = http.get("https://timeapi.io/api/TimeZone/zone",
                 params = {"timeZone": tz_name}, ttl_seconds = 3600)
    if r["status_code"] != 200 or r["json"] == None:
        return None
    return r["json"].get("currentUtcOffset", {}).get("seconds", None)

def panel_offset_seconds(ctx):
    tz_name = safe_input(ctx, "timezone", "Europe/London")
    off = offset_seconds_for_zone(tz_name)
    return off if off != None else 0

def _pad2(n):
    return ("0" + str(n)) if n < 10 else str(n)

def format_iso_utc(unix_ts):
    days = unix_ts // 86400
    secs_of_day = unix_ts % 86400
    y, mo, d = _civil_from_days(days)
    hh = secs_of_day // 3600
    mm = (secs_of_day % 3600) // 60
    ss = secs_of_day % 60
    return str(y) + "-" + _pad2(mo) + "-" + _pad2(d) + "T" + _pad2(hh) + ":" + _pad2(mm) + ":" + _pad2(ss)

def format_ampm(lh, lm):
    ampm = "AM" if lh < 12 else "PM"
    h12 = lh % 12
    if h12 == 0:
        h12 = 12
    mm_txt = "0" + str(lm) if lm < 10 else str(lm)
    return str(h12) + ":" + mm_txt + ampm

def local_dt(ctx, date_str, time_str):
    # F1's schedule gives true UTC (date + "HH:MM:SSZ").
    if date_str == "":
        return "TBD"
    t = time_str if time_str != "" else "00:00:00Z"
    y, mo, d, h, mi = parse_iso(date_str + "T" + t)
    utc_unix = _days_from_civil(y, mo, d) * 86400 + h * 3600 + mi * 60
    local_unix = utc_unix + panel_offset_seconds(ctx)
    ly, lmo, ld = _civil_from_days(local_unix // 86400)
    secs_of_day = local_unix % 86400
    lh = secs_of_day // 3600
    lm = (secs_of_day % 3600) // 60
    return MONTHS_FULL[lmo - 1][:3] + " " + str(ld) + ordinal_suffix(ld) + " " + format_ampm(lh, lm)

def local_daydate(ctx, date_str, time_str):
    if date_str == "":
        return "TBD"
    t = time_str if time_str != "" else "00:00:00Z"
    y, mo, d, h, mi = parse_iso(date_str + "T" + t)
    utc_unix = _days_from_civil(y, mo, d) * 86400 + h * 3600 + mi * 60
    local_unix = utc_unix + panel_offset_seconds(ctx)
    ly, lmo, ld = _civil_from_days(local_unix // 86400)
    return MONTHS_FULL[lmo - 1][:3] + " " + str(ld)

def _today_days(ctx):
    return ctx.now.unix // 86400

# ---------- track drawing ----------

def draw_track_shape(c, shape, x, y, w, h, color):
    pts = SHAPE_POINTS.get(shape, SHAPE_POINTS["roadcourse"])
    n = len(pts)
    scaled = []
    for i in range(n):
        px, py = pts[i]
        scaled.append((x + int(px * w), y + int(py * h)))
    for i in range(n):
        a = scaled[i]
        b = scaled[(i + 1) % n]
        c.line(a[0], a[1], b[0], b[1], color)

def track_asset_dims(circuit_id):
    entry = F1_TRACK_ASSET.get(str(circuit_id))
    if entry == None:
        return "", FALLBACK_TRACK_W, FALLBACK_TRACK_H
    return entry

def circuit_key_from_short(short_name):
    s = str(short_name).lower().strip()
    if s in CIRCUIT_ALIAS:
        return CIRCUIT_ALIAS[s]
    return s.replace(" ", "_").replace("-", "_")

def draw_f1_track(c, asset, x, y, w, h):
    if asset != "":
        c.image(asset, x, y, w = w, h = h)
    else:
        draw_track_shape(c, "roadcourse", x, y, w, h, COLORS["muted"])

def cap_track_dims(native_w, native_h, max_w, max_h):
    w, h = float(max_w), float(max_w) * float(native_h) / float(native_w)
    if h > max_h:
        h = float(max_h)
        w = float(max_h) * float(native_w) / float(native_h)
    return max(1, int(w + 0.5)), max(1, int(h + 0.5))

def f1_logo_dims(max_w, max_h):
    ratio = 90.0 / 24.0
    w, h = float(max_w), float(max_w) / ratio
    if h > max_h:
        h = float(max_h)
        w = float(max_h) * ratio
    return max(1, int(w + 0.5)), max(1, int(h + 0.5))

# ---------- gaps ----------

def format_gap_time(delta):
    if delta == None:
        return ""
    value = float(delta)
    if value < 0:
        value = -value
    millis = int(value * 1000 + 0.5)
    secs_total = millis // 1000
    ms = millis % 1000
    if ms >= 100:
        ms_s = str(ms)
    elif ms >= 10:
        ms_s = "0" + str(ms)
    else:
        ms_s = "00" + str(ms)
    if secs_total >= 60:
        mins = secs_total // 60
        secs = secs_total % 60
        secs_s = str(secs) if secs >= 10 else "0" + str(secs)
        return "+" + str(mins) + ":" + secs_s + "." + ms_s
    return "+" + str(secs_total) + "." + ms_s

def latest_by_driver(entries):
    latest = {}
    for e in entries:
        dn = e.get("driver_number")
        if dn == None:
            continue
        latest[dn] = e
    return latest

def _last_scalar(v):
    # Qualifying's session_result carries gap_to_leader/duration as a
    # [Q1, Q2, Q3] array (nulls past a driver's last segment); Practice and
    # Race hand back a plain number. Either way, the last non-null entry is
    # the value for a driver's most advanced segment.
    if v == None:
        return None
    if type(v) == "list":
        for i in range(len(v) - 1, -1, -1):
            if v[i] != None:
                return v[i]
        return None
    return v

def _f1_row(dn, driver, pos, gap_str, stints):
    last_name = up(driver.get("last_name", ""))
    first_name = str(driver.get("first_name", ""))
    team_colour = str(driver.get("team_colour", ""))
    bg = ("#" + team_colour) if team_colour != "" else "#222222"
    compound = str(stints.get(dn, {}).get("compound", "")).upper()
    nm = last_name if last_name != "" else ("#" + str(dn))
    acr = str(driver.get("name_acronym", "")).upper()
    return {
        "pos": pos,
        "num": str(dn),
        "initial": first_name[0].upper() if first_name else "",
        "name": nm,
        "acr": acr if acr != "" else nm[:3],
        "gap": gap_str,
        "bg": bg,
        "txt_color": row_text_color(driver.get("team_name", ""), bg),
        "pos_bg": "#000000",
        "pos_txt": "#FFFFFF",
        "compound": compound,
    }

# ---------- live state (OpenF1) ----------

def fetch_f1_live(ctx):
    sresp = http_json("https://api.openf1.org/v1/sessions?session_key=latest", 30)
    if not sresp["ok"] or len(sresp["data"]) == 0:
        return None
    session = sresp["data"][0]

    sy, smo, sd, sh, smi = parse_iso(session.get("date_start", ""))
    ey, emo, ed, eh, emi = parse_iso(session.get("date_end", ""))
    start_unix = _days_from_civil(sy, smo, sd) * 86400 + sh * 3600 + smi * 60
    end_unix = _days_from_civil(ey, emo, ed) * 86400 + eh * 3600 + emi * 60
    now_unix = ctx.now.unix
    session_type = str(session.get("session_type", "Race")).upper()
    if now_unix < start_unix or now_unix > end_unix + F1_HOLD_SECONDS:
        return None
    # A finished race holds until local midnight on the day it ended. The time
    # zone lookup is only made once the race is over, when the board reads
    # /session_result instead of /position + /intervals, so the render stays
    # inside the 8-call http budget (7 OpenF1 calls + this one).
    if session_type == "RACE" and now_unix > end_unix:
        off = panel_offset_seconds(ctx)
        local_midnight = ((end_unix + off) // 86400 + 1) * 86400 - off
        if now_unix >= local_midnight:
            return None

    session_key = session.get("session_key")
    circuit_short = str(session.get("circuit_short_name", ""))

    race_name = "GRAND PRIX"
    mresp = http_json("https://api.openf1.org/v1/meetings", 3600, params = {"meeting_key": str(session.get("meeting_key", ""))})
    if mresp["ok"] and len(mresp["data"]) > 0:
        race_name = up(mresp["data"][0].get("meeting_name", "GRAND PRIX"))

    temp_txt = ""
    unit = safe_input(ctx, "tempunit", "C")
    weather_cond = "DRY"
    wresp = http_json("https://api.openf1.org/v1/weather", 60, params = {"session_key": str(session_key)})
    if wresp["ok"] and len(wresp["data"]) > 0:
        w = wresp["data"][len(wresp["data"]) - 1]
        air_temp = w.get("air_temperature")
        if air_temp != None:
            rain = w.get("rainfall", 0)
            weather_cond = "RAIN" if rain and rain > 0 else "DRY"
            temp_val = float(air_temp)
            if unit == "F":
                temp_val = temp_val * 9.0 / 5.0 + 32.0
            temp_txt = str(int(temp_val))

    drivers = {}
    dresp = http_json("https://api.openf1.org/v1/drivers", 300, params = {"session_key": str(session_key)})
    if dresp["ok"]:
        for d in dresp["data"]:
            dn = d.get("driver_number")
            if dn != None:
                drivers[dn] = d

    tresp = http_json("https://api.openf1.org/v1/stints?session_key=" + str(session_key), 60)
    stints = latest_by_driver(tresp["data"]) if tresp["ok"] else {}

    flag_str = "GREEN"
    lap_num = 0
    rcresp = http_json("https://api.openf1.org/v1/race_control?session_key=" + str(session_key), 20)
    if rcresp["ok"]:
        for e in rcresp["data"]:
            ln = e.get("lap_number")
            if ln != None:
                lap_num = int(ln)
            if e.get("category") == "Flag" and e.get("scope") == "Track" and e.get("flag") != None:
                flag_str = str(e.get("flag")).upper()

    is_race = session_type == "RACE"
    # Once the chequered flag falls, OpenF1 stops emitting new /position and
    # /intervals entries -- cars parked in the garage don't change track
    # position. The recency filter below (last 150s) then matches nothing for
    # the rest of the post-session grace window, leaving the board blank. Fall
    # back to /session_result -- the same stable final-classification endpoint
    # Practice/Qualifying already use -- once the session's scheduled end has
    # passed.
    session_over = now_unix > end_unix
    num2name = {}
    rows = []

    if is_race and not session_over:
        # Race: /position is the real running order and /intervals is the real
        # gap to the leader -- both are meaningful mid-race.
        cutoff = format_iso_utc(now_unix - 150)
        presp = http_json("https://api.openf1.org/v1/position?session_key=" + str(session_key) + "&date%3E" + cutoff, 15)
        positions = latest_by_driver(presp["data"]) if presp["ok"] else {}
        iresp = http_json("https://api.openf1.org/v1/intervals?session_key=" + str(session_key) + "&date%3E" + cutoff, 15)
        intervals = latest_by_driver(iresp["data"]) if iresp["ok"] else {}

        for dn, pos_entry in positions.items():
            interval_entry = intervals.get(dn, {})
            gap_raw = interval_entry.get("gap_to_leader")
            gap_str = ""
            if gap_raw != None:
                # OpenF1 hands back a number of seconds for cars on the lead
                # lap and a string ("+1 LAP" / "+2 LAPS") for lapped cars --
                # pass the string straight through so the board shows laps
                # down, not a time.
                gap_str = str(gap_raw).upper().strip() if type(gap_raw) == "string" else format_gap_time(gap_raw)
            row = _f1_row(dn, drivers.get(dn, {}), int(pos_entry.get("position", 0)), gap_str, stints)
            num2name[str(dn)] = row["name"]
            rows.append(row)
    else:
        # Practice/Qualifying (still running): /position is raw track order,
        # not a real classification -- it can put a driver through five
        # positions in fifteen minutes as cars cycle through out-laps and
        # in-laps. What "standings" mean here is the best-lap-time ranking,
        # which is what session_result carries (and it updates live, mid-
        # session, too). A finished Race (session_over, still within the
        # post-session grace) lands here too, since its /position feed has
        # gone stale -- session_result is also the final classification.
        # Qualifying's gap_to_leader/duration come back as a [Q1, Q2, Q3]
        # array; the last non-null entry is a driver's most advanced segment.
        # A finished Race's gap_to_leader is a plain number for lead-lap
        # finishers but a string ("+1 LAP" / "+2 LAPS") for lapped ones.
        rresp = http_json("https://api.openf1.org/v1/session_result?session_key=" + str(session_key), 15)
        last_pos = 0
        for res in (rresp["data"] if rresp["ok"] else []):
            dn = res.get("driver_number")
            if dn == None:
                continue
            if res.get("dnf"):
                gap_str = "DNF"
            elif res.get("dsq"):
                gap_str = "DSQ"
            elif res.get("dns"):
                gap_str = "DNS"
            else:
                gap_raw = _last_scalar(res.get("gap_to_leader"))
                if gap_raw == None:
                    gap_str = ""
                elif type(gap_raw) == "string":
                    gap_str = gap_raw.upper().strip()
                else:
                    gap_str = format_gap_time(gap_raw)
            # A retired driver's session_result position is null (OpenF1
            # only ranks classified finishers) -- session_result still lists
            # them in classification order after the numbered rows, so keep
            # counting on from the last real position seen.
            pos_raw = res.get("position")
            last_pos = int(pos_raw) if pos_raw != None else last_pos + 1
            row = _f1_row(dn, drivers.get(dn, {}), last_pos, gap_str, stints)
            num2name[str(dn)] = row["name"]
            rows.append(row)

    mark_duplicate_names(rows)
    n = len(rows)
    for i in range(n):
        for j in range(n - 1 - i):
            if rows[j]["pos"] > rows[j + 1]["pos"]:
                tmp = rows[j]
                rows[j] = rows[j + 1]
                rows[j + 1] = tmp

    return {
        "mode": "live",
        "session": session_type,
        "is_race": is_race,
        "race_name": race_name,
        "track_name": up(circuit_short),
        "track_key": circuit_key_from_short(circuit_short),
        "flag": flag_str,
        "lap": lap_num,
        "temp": temp_txt,
        "temp_unit": unit,
        "weather_cond": weather_cond,
        "rows": rows,
        "session_key": str(session_key),
        "num2name": num2name,
        "over": session_over,
    }

# ---------- schedule / last result (Jolpica) ----------

def fetch_f1_next(ctx):
    resp = http_json("https://api.jolpi.ca/ergast/f1/current/next.json", 1800)
    if not resp["ok"]:
        return {"ok": False, "title": "F1 SCHEDULE ERROR", "sub": "HTTP " + str(resp["status"])}
    races = resp["data"].get("MRData", {}).get("RaceTable", {}).get("Races", [])
    if len(races) == 0:
        return {"ok": False, "title": "NO RACE", "sub": "SEASON COMPLETE"}
    race = races[0]
    circuit = race.get("Circuit", {})
    return {
        "ok": True,
        "race_name": up(race.get("raceName", "GRAND PRIX")),
        "track_name": up(circuit.get("circuitName", "")),
        "circuit_id": str(circuit.get("circuitId", "")),
        "race_date": str(race.get("date", "")),
        "race_time": str(race.get("time", "")),
    }


def fetch_f1_prev_winner(circuit_id):
    # The most recent winner at this circuit, as (season, first three letters
    # of the surname, team color),
    # or None for a new circuit. Jolpica lists a circuit's wins oldest first,
    # so the first call only reads the total and the second jumps to the last.
    if circuit_id == "":
        return None
    url = "https://api.jolpi.ca/ergast/f1/circuits/" + circuit_id + "/results/1.json"
    head = http_json(url, 86400, params = {"limit": "1"})
    if not head["ok"]:
        return None
    total = int(head["data"].get("MRData", {}).get("total", "0") or "0")
    if total == 0:
        return None
    resp = http_json(url, 86400, params = {"limit": "1", "offset": str(total - 1)})
    if not resp["ok"]:
        return None
    races = resp["data"].get("MRData", {}).get("RaceTable", {}).get("Races", [])
    if len(races) == 0 or len(races[0].get("Results", [])) == 0:
        return None
    res = races[0]["Results"][0]
    return (str(races[0].get("season", "")),
            up(res.get("Driver", {}).get("familyName", ""))[:3],
            team_color(res.get("Constructor", {}).get("constructorId", ""), COLORS["text"]))

def fetch_f1_last(ctx):
    resp = http_json("https://api.jolpi.ca/ergast/f1/current/last/results.json", 3600)
    if not resp["ok"]:
        return None
    races = resp["data"].get("MRData", {}).get("RaceTable", {}).get("Races", [])
    if len(races) == 0:
        return None
    race = races[0]
    results = race.get("Results", [])
    leader_laps = int(results[0].get("laps", 0)) if len(results) > 0 else 0
    top = []
    for x in results:  # order1/order2 page through this, capped at 16 there
        drv = x.get("Driver", {})
        pos = str(x.get("position", ""))
        t = str(x.get("Time", {}).get("time", ""))
        status = str(x.get("status", ""))
        if pos == "1":
            gap = ""                      # the winner's full race time doesn't fit the 2-col board
        elif "Lap" in status:             # Jolpica: "Lapped" (or classic "+1 Lap")
            down = leader_laps - int(x.get("laps", leader_laps))
            gap = ("+" + str(down) + (" LAP" if down == 1 else " LAPS")) if down > 0 else "LAPPED"
        elif status != "Finished" and status != "":
            gap = "DNF"
        elif t != "":
            gap = t                       # others: "+11.536"
        else:
            gap = ""
        tcol = team_color(x.get("Constructor", {}).get("constructorId", ""), COLORS["text"])
        top.append((pos, up(drv.get("familyName", "")), gap, tcol))
    return {
        "race_name": up(race.get("raceName", "GRAND PRIX")),
        "circuit": up(race.get("Circuit", {}).get("circuitName", "")),
        "top": top,
    }

# ---------- calendar (Jolpica) ----------

def fetch_f1_upcoming(ctx):
    # Not-yet-run rounds this season. current.json is one keyless call, cached
    # an hour.
    resp = http_json("https://api.jolpi.ca/ergast/f1/current.json", 3600)
    if not resp["ok"]:
        return []
    races = resp["data"].get("MRData", {}).get("RaceTable", {}).get("Races", [])
    today = _today_days(ctx)
    upcoming = []
    for r in races:
        ds = str(r.get("date", ""))
        if ds == "":
            continue
        y, mo, d, _, _ = parse_iso(ds + "T00:00")
        if _days_from_civil(y, mo, d) >= today:
            upcoming.append(r)
    return upcoming

# ---------- top-level state ----------

def _mock_live(ctx, mode):
    TEAMS = [
        ("1", "M", "VERSTAPPEN", "#1E5BC6", "red bull"),
        ("4", "L", "NORRIS", "#FF8000", "mclaren"),
        ("81", "O", "PIASTRI", "#FF8000", "mclaren"),
        ("16", "C", "LECLERC", "#DC0000", "ferrari"),
        ("44", "L", "HAMILTON", "#DC0000", "ferrari"),
        ("63", "G", "RUSSELL", "#00D2BE", "mercedes"),
        ("12", "A", "ANTONELLI", "#00D2BE", "mercedes"),
        ("22", "Y", "TSUNODA", "#1E5BC6", "red bull"),
        ("14", "F", "ALONSO", "#006F62", "aston martin"),
        ("18", "L", "STROLL", "#006F62", "aston martin"),
        ("10", "P", "GASLY", "#0090FF", "alpine"),
        ("7", "J", "DOOHAN", "#0090FF", "alpine"),
        ("23", "A", "ALBON", "#005AFF", "williams"),
        ("55", "C", "SAINZ", "#005AFF", "williams"),
        ("27", "N", "HULKENBERG", "#C00000", "sauber"),
        ("5", "G", "BORTOLETO", "#C00000", "sauber"),
        ("30", "L", "LAWSON", "#2647D8", "racing bulls"),
        ("6", "I", "HADJAR", "#2647D8", "racing bulls"),
        ("87", "O", "BEARMAN", "#B6BABD", "haas"),
        ("31", "E", "OCON", "#B6BABD", "haas"),
        ("2", "S", "PEREZ", "#C8102E", "cadillac"),
        ("77", "V", "BOTTAS", "#C8102E", "cadillac"),
    ]
    comps = ["SOFT", "MEDIUM", "HARD", "MEDIUM", "SOFT"]
    rows = []
    for i in range(len(TEAMS)):
        num, ini, name, col, team = TEAMS[i]
        if i == 0:
            gap = ""
        elif i >= 20:
            gap = "+2 LAPS"
        elif i >= 18:
            gap = "+1 LAP"
        else:
            gap = format_gap_time(0.3 + i * 1.7)
        rows.append({
            "pos": i + 1, "num": num, "initial": ini, "name": name,
            "acr": name[:3],
            "gap": gap if mode == "race" else format_gap_time(0.05 + i * 0.12),
            "bg": col, "txt_color": row_text_color(team, col),
            "pos_bg": "#000000", "pos_txt": "#FFFFFF",
            "compound": comps[i % len(comps)] if mode == "race" else "SOFT",
        })
    mark_duplicate_names(rows)
    is_race = mode == "race"
    # Air temp respects the tempunit dropdown, same as the live path.
    tc = 29 if is_race else 24
    unit = safe_input(ctx, "tempunit", "C")
    tv = int(tc * 9.0 / 5.0 + 32) if unit == "F" else tc
    return {
        "mode": "live", "session": "RACE" if is_race else "QUALIFYING",
        "is_race": is_race, "race_name": "SAO PAULO GRAND PRIX",
        "track_name": "INTERLAGOS", "track_key": "interlagos",
        "flag": "GREEN" if is_race else "CHEQUERED",
        "lap": 38 if is_race else 0,
        "temp": str(tv), "temp_unit": unit, "weather_cond": "DRY",
        "rows": rows, "session_key": "mock", "num2name": {},
    }

# `_debug` = "race" / "quali" returns a mock live state so the live boards can
# be rendered without a session in progress. Not a real manifest input, so it
# is inert once shipped. Remove once checked against an actual live session.
def get_state(ctx):
    dbg = safe_input(ctx, "_debug", "")
    if dbg == "race" or dbg == "quali":
        return _mock_live(ctx, "race" if dbg == "race" else "quali")
    if dbg == "season":
        # Preview harness: the off-season pages for this year's results so far.
        return season_state(ctx, ctx.now.year, None)
    live = fetch_f1_live(ctx)
    if live != None:
        return live
    tbl = race_table("https://api.jolpi.ca/ergast/f1/current/next.json", 1800)
    if tbl == None:
        return {"mode": "error", "title": "F1 SCHEDULE ERROR", "sub": "JOLPICA DOWN"}
    # Off-season: this season has no race left, or next season's opener
    # hasn't run yet. A live weekend and the finale's day-of hold (both in
    # fetch_f1_live above) still come first.
    races = tbl.get("Races", [])
    season = int(str(tbl.get("season", ctx.now.year)) or ctx.now.year)
    if len(races) == 0:
        return season_state(ctx, season, None)
    if str(races[0].get("round", "")) == "1":
        return season_state(ctx, season - 1, races[0])
    nxt = fetch_f1_next(ctx)
    if not nxt["ok"]:
        return {"mode": "error", "title": nxt["title"], "sub": nxt["sub"]}
    return {
        "mode": "off",
        "race_name": nxt["race_name"],
        "track_name": short_circuit(nxt["track_name"]),
        "track_key": nxt["circuit_id"],
        "race_date": nxt["race_date"],
        "race_time": nxt["race_time"],
        "has_next": True,
        "prev_winner": fetch_f1_prev_winner(nxt["circuit_id"]),
    }

# ---------- off-season (Jolpica) ----------

def race_table(url, ttl):
    resp = http_json(url, ttl)
    if not resp["ok"]:
        return None
    return resp["data"].get("MRData", {}).get("RaceTable", {})

def season_winners(season):
    # Every race of the season that has a winner, in round order.
    tbl = race_table("https://api.jolpi.ca/ergast/f1/" + str(season) + "/results/1.json?limit=40", 86400)
    return tbl.get("Races", []) if tbl != None else []

def season_state(ctx, season, opener):
    # season is the one whose results are shown; the countdown is to the next.
    # With a published opener it is already right. Without one, Jolpica's
    # "next" race can claim a season too far ahead (on 1 January 2027, with
    # the 2027 calendar still empty, it says 2028), so never go past this
    # year, and step back from a year that hasn't had a race yet.
    if opener == None:
        season = min(season, ctx.now.year)
        tbl = race_table("https://api.jolpi.ca/ergast/f1/" + str(season) + "/results/1.json?limit=40", 86400)
        if tbl == None:
            # Feed down: a season with no race left is over by December, so
            # early in the year it can only be last year's.
            started = ctx.now.month > 6
        else:
            started = len(tbl.get("Races", [])) > 0
        if not started:
            season = season - 1
        tbl = race_table("https://api.jolpi.ca/ergast/f1/" + str(season + 1) + "/1.json", 86400)
        races = tbl.get("Races", []) if tbl != None else []
        opener = races[0] if len(races) > 0 else OPENER_FALLBACK.get(season + 1, None)
    return {"mode": "season", "season": season, "opener": opener}

# Openers F1 has announced before Jolpica publishes the season
# (formula1.com/en/racing/2027). Jolpica's own data wins once it appears.
OPENER_FALLBACK = {
    2027: {
        "raceName": "Bahrain Grand Prix",
        "date": "2027-03-14",
        "time": "15:00:00Z",
        "Circuit": {"circuitId": "bahrain"},
    },
}

def final_standings(season, kind):
    # The season's final driver or constructor standings, or [].
    key = "DriverStandings" if kind == "driver" else "ConstructorStandings"
    resp = http_json("https://api.jolpi.ca/ergast/f1/" + str(season) + "/" + kind + "Standings.json", 86400)
    if not resp["ok"]:
        return []
    lists = resp["data"].get("MRData", {}).get("StandingsTable", {}).get("StandingsLists", [])
    return lists[0].get(key, []) if len(lists) > 0 else []

# ---------- drawing: chrome + rows ----------

def draw_error(c, title, sub):
    c.fill(COLORS["bg"])
    c.rect(EDGE, 0, c.width - 1 - EDGE, 9, fill = COLORS["panel"])
    c.image("checkered.png", EDGE + 2, 1, w = 10, h = 8)
    c.text("FORMULA 1", EDGE + 16, 2, font = "5x7", color = COLORS["accent"])
    maxw = c.width - 2 * EDGE
    c.text(fit_text(c, str(title).upper(), "6x8", maxw), EDGE, 14, font = "6x8", color = COLORS["error"])
    c.text(fit_text(c, str(sub).upper(), "4x5", maxw), EDGE, 24, font = "4x5", color = COLORS["muted"])

def draw_page_tab(c, label, color):
    w = c.text_width(label, "4x5") + 6
    c.rect(EDGE, 0, EDGE + w, 6, fill = color)
    c.text(label, EDGE + 3, 1, font = "4x5", color = best_text_color(color))

def draw_flag_bar(c, flag):
    x1 = c.width - 1 - EDGE
    if flag == "CHEQUERED":
        seg = 6
        for i in range((x1 - EDGE + seg) // seg):
            x = EDGE + i * seg
            c.rect(x, 0, min(x + seg - 1, x1), 1, fill = "#FFFFFF" if i % 2 == 0 else "#000000")
    else:
        c.rect(EDGE, 0, x1, 1, fill = F1_FLAG_COLOR.get(flag, COLORS["muted"]))

# 192 can't hold three driver rows across, so the board runs 2 columns x 4 rows
# there and 3 x 3 on 384/640. Either way a page holds 8-9 cars, so 3 order
# pages still cover the 22-car grid (11 teams x 2 cars).
def board_cols_rows(width):
    if width >= 320:
        return 3, 3
    return 2, 4

def board_capacity(width):
    cols, rows = board_cols_rows(width)
    return cols * rows

def grid_dims(avail_w, num_cols):
    return (avail_w - 2 * (num_cols - 1)) // num_cols

def draw_driver_row_block(c, x0, x1, y0, y1, row):
    box_h = y1 - y0 + 1
    font = "5x7" if box_h >= 8 else "4x5"
    text_h = 7 if font == "5x7" else 6
    cy = y0 + (box_h - text_h) // 2
    gap_font = "4x5" if font == "5x7" else "picopixel"
    # Gap and tyre letter share the name's bottom edge. Centring each font in
    # the 7 px box on its own put picopixel 1 px below the 4x5 name.
    row_bottom = cy + FONT_H[font] - 1
    gap_cy = top_for(gap_font, row_bottom)

    pos_str = str(row["pos"]) + ")"
    pos_w = c.text_width("20)", font) + 4
    c.rect(x0, y0, x0 + pos_w - 1, y1, fill = row["pos_bg"])
    c.text(pos_str, x0 + 2, cy, font = font, color = row["pos_txt"])

    row_x0 = x0 + pos_w + 1
    bg = row["bg"]
    txt_color = row["txt_color"]
    c.rect(row_x0, y0, x1, y1, fill = bg)

    tire = TIRE_BADGE.get(str(row.get("compound", "")).upper())
    tire_w = (c.text_width("M", "4x5") + 4) if tire != None else 0
    tire_reserve = (tire_w + 3) if tire != None else 0

    num_str = str(row["num"])
    if len(num_str) < 2:
        num_str = " " * (2 - len(num_str)) + num_str
    prefix = num_str + " "
    # Narrow boards use the broadcast 3-letter code (VER, NOR, ...) instead of
    # the full surname -- a 95px column can't hold "VERSTAPPEN" plus a gap.
    if c.width < 320:
        who = row.get("acr", "") or row["name"]
    else:
        who = (row["initial"] + "." + row["name"]) if row["initial"] else row["name"]

    gap = row.get("gap", "")
    gap_w = c.text_width(gap, gap_font) if gap != "" else 0
    reserve = (gap_w + 4) if gap_w > 0 else 0
    avail = (x1 - row_x0) - 6 - reserve - tire_reserve
    who_max = avail - c.text_width(prefix, font)
    who = fit_text(c, who, font, who_max) if who_max > 0 else ""
    c.text(prefix + who, row_x0 + 3, cy, font = font, color = txt_color)

    # Order across the row's right side: ... GAP  [TIRE]. The tire chip runs
    # flush to the row's right edge -- its black fill covers the livery color
    # all the way out, so nothing coloured shows past it -- and the gap is
    # right-aligned just left of it.
    if gap != "":
        c.text(gap, x1 - 3 - tire_reserve, gap_cy, font = gap_font, color = txt_color, align = "right")

    if tire != None:
        letter, tcol = tire
        tx0 = x1 - tire_w
        c.rect(tx0, y0, x1, y1, fill = "#000000")
        c.text(letter, tx0 + tire_w // 2, top_for("4x5", row_bottom), font = "4x5", color = tcol, align = "center")

def draw_order_group(c, rows, start, y0, y1):
    cols, nrows = board_cols_rows(c.width)
    col_w = grid_dims(c.width - 2 * EDGE, cols)
    row_h = (y1 - y0 + 1) // nrows
    row_gap = 1 if row_h > 6 else 0
    idx = start
    for col in range(cols):
        cx0 = EDGE + col * (col_w + 2)
        cx1 = cx0 + col_w - 1
        for r in range(nrows):
            if idx >= len(rows):
                return
            ry0 = y0 + r * row_h
            draw_driver_row_block(c, cx0, cx1, ry0, ry0 + row_h - 1 - row_gap, rows[idx])
            idx += 1

# ---------- pages: fixed ----------

# The F1 mark and the grand prix share one page. The mark (with a NEXT RACE
# or LIVE tag under it) holds the left, the circuit outline the right, and
# three text rows centre between them. 192: EDGE 4 + logo 44 + 6 + text 92 +
# 6 + circuit 36 + EDGE 4. 384/640: the same group centred with the text
# capped at 150, plus the live flag / lap / temp column after the circuit.
def event(c, ctx):
    st = get_state(ctx)
    c.fill(COLORS["bg"])
    if st["mode"] == "error":
        draw_error(c, st["title"], st["sub"])
        return
    if st["mode"] == "season":
        _draw_countdown(c, ctx, st)
        return
    live = st["mode"] == "live"
    wide = c.width >= 320
    status_w = 116 if (live and wide) else 0
    gap = 10 if wide else 6
    asset, nw, nh = track_asset_dims(st["track_key"])
    tw, th = cap_track_dims(nw, nh, 52 if wide else 36, 28 if wide else 26)
    fixed = LOGO_W + gap + gap + tw + (gap + status_w if status_w > 0 else 0)
    text_w = min(c.width - 2 * EDGE - fixed, 150)
    x0 = (c.width - fixed - text_w) // 2

    draw_logo_block(c, x0, "FINAL" if (live and st.get("over", False)) else ("LIVE" if live else "NEXT RACE"))
    tx0 = x0 + LOGO_W + gap
    cx = tx0 + text_w // 2
    trx = tx0 + text_w + gap
    draw_f1_track(c, asset, trx, (32 - th) // 2, tw, th)

    name, nf = fit_ladder(c, race_variants(st["race_name"]), ["6x8", "5x7", "4x5", "picopixel"], text_w)
    prev = st.get("prev_winner", None) if not live else None
    if prev != None:
        # Four rows with the last winner here, 2 px apart: race (bottom 7),
        # circuit (10-14), date (bottom 23), winner in picopixel (26-30).
        c.text(name, cx, top_for(nf, 7), font = nf, color = COLORS["text"], align = "center")
        c.text(fit_text(c, st["track_name"], "4x5", text_w), cx, 10, font = "4x5", color = COLORS["muted"], align = "center")
        when = local_dt(ctx, st["race_date"], st.get("race_time", ""))
        wf = "5x7" if c.text_width(when, "5x7") <= text_w else "4x5"
        c.text(fit_text(c, when, wf, text_w), cx, top_for(wf, 23), font = wf, color = DATE_COLOR, align = "center")
        draw_prev_winner(c, prev, cx, text_w, 26)
        return
    # Row bottoms on this page: 9 (race / flag), 16 (circuit / lap),
    # 27 (date / flag row / session / temp / the logo tag).
    c.text(name, cx, top_for(nf, 9), font = nf, color = COLORS["text"], align = "center")

    if not live:
        c.text(fit_text(c, st["track_name"], "4x5", text_w), cx, 12, font = "4x5", color = COLORS["muted"], align = "center")
        when = local_dt(ctx, st["race_date"], st.get("race_time", ""))
        wf = "5x7" if c.text_width(when, "5x7") <= text_w else "4x5"
        c.text(fit_text(c, when, wf, text_w), cx, top_for(wf, 27), font = wf, color = DATE_COLOR, align = "center")
        return

    session = st.get("session", "RACE")
    if not wide:
        draw_session_row(c, st["track_name"], SESSION_SHORT.get(session, session), cx, text_w, 12)
        draw_status_row(c, st, cx, text_w, 21)
        return

    c.text(fit_text(c, st["track_name"], "4x5", text_w), cx, 12, font = "4x5", color = COLORS["muted"], align = "center")
    c.text(fit_text(c, session, "5x7", text_w), cx, 21, font = "5x7", color = COLORS["accent2"], align = "center")
    stx = trx + tw + gap
    fcol = F1_FLAG_COLOR.get(st["flag"], COLORS["muted"])
    flag_raw = str(st["flag"])
    flag, ff = fit_ladder(c, [flag_raw, FLAG_SHORT.get(flag_raw, flag_raw)], ["6x8", "5x7"], status_w)
    c.text(flag, stx, top_for(ff, 9), font = ff, color = fcol)
    if st["is_race"]:
        c.text(fit_text(c, "LAP " + str(st["lap"]), "4x5", status_w), stx, 12, font = "4x5", color = COLORS["text"])
    if st.get("temp", "") != "":
        draw_temp(c, st, stx, top_for("4x5", 27), True)

def draw_logo_block(c, x, tag):
    # The tag is LIVE while a session runs, FINAL once it has ended and is
    # being held, and NEXT RACE between weekends.
    lw, lh = f1_logo_dims(LOGO_W, LOGO_H)
    # Tag bottom-aligns with the third text row (bottom 27); the mark's 11 lit
    # rows sit at 8-18, 4 px above it.
    c.image("f1-logo.png", x + (LOGO_W - lw) // 2, 8, w = lw, h = lh)
    tcol = COLORS["error"] if tag == "LIVE" else COLORS["muted"]
    c.text(tag, x + LOGO_W // 2, top_for("4x5", 27), font = "4x5", color = tcol, align = "center")

# "2025 WINNER" (gray) then the first three letters of the surname in its
# team's colour, centred, in the small picopixel face so it sits under the
# date rather than competing with it.
def draw_prev_winner(c, prev, cx, max_w, y):
    season, name, col = prev
    label = season + " WINNER"
    lw = c.text_width(label, "picopixel")
    x = cx - (lw + 4 + c.text_width(name, "picopixel")) // 2
    c.text(label, x, y, font = "picopixel", color = COLORS["muted"])
    c.text(name, x + lw + 4, y, font = "picopixel", color = col)

# Circuit (gray) then session (amber), centred. The session is the one that
# matters live, so it keeps its width and a long circuit is truncated into
# what's left ("SPA-FRANCORCHAMPS" is 84 px on its own); under 20 px left, the
# circuit is dropped -- the outline beside the text still shows it.
def draw_session_row(c, track, session, cx, max_w, y):
    sw = c.text_width(session, "4x5")
    tw = c.text_width(track, "4x5") if track != "" else 0
    if tw > 0 and tw + 6 + sw > max_w:
        room = max_w - sw - 6
        track = fit_text(c, track, "4x5", room) if room >= 20 else ""
        tw = c.text_width(track, "4x5") if track != "" else 0
    if tw == 0:
        c.text(fit_text(c, session, "4x5", max_w), cx, y, font = "4x5", color = COLORS["accent2"], align = "center")
        return
    x = cx - (tw + 6 + sw) // 2
    c.text(track, x, y, font = "4x5", color = COLORS["muted"])
    c.text(session, x + tw + 6, y, font = "4x5", color = COLORS["accent2"])

def temp_suffix(st, with_cond):
    return st["temp_unit"] + (" " + st["weather_cond"] if with_cond else "")

def temp_width(c, st, with_cond):
    return c.text_width(st["temp"], "4x5") + 5 + c.text_width(temp_suffix(st, with_cond), "4x5")

# No bitmap font has a degree glyph (4x5 skips "°" silently), so the degree
# sign is a 3x3 ring drawn 1 px after the digits.
def draw_temp(c, st, x, y, with_cond):
    col = WEATHER_COLOR.get(st.get("weather_cond", ""), COLORS["accent2"])
    c.text(st["temp"], x, y, font = "4x5", color = col)
    dx = x + c.text_width(st["temp"], "4x5") + 1
    c.rect(dx, y, dx + 2, y + 2, fill = col)
    c.rect(dx + 1, y + 1, dx + 1, y + 1, fill = COLORS["bg"])
    c.text(temp_suffix(st, with_cond), dx + 4, y, font = "4x5", color = col)

# Flag, lap and air temp on one centred row. When it's short, drop the
# DRY/RAIN word first, then the temperature, then the lap:
# "SAFETY CAR" (57 px) + "LAP 38" (27 px) + 5 already fills the 92 px zone.
def draw_status_row(c, st, cx, max_w, y):
    flag = str(st["flag"])
    fcol = F1_FLAG_COLOR.get(flag, COLORS["muted"])
    fw = c.text_width(flag, "5x7")
    lap = ("LAP " + str(st["lap"])) if st["is_race"] else ""
    lap_w = (5 + c.text_width(lap, "4x5")) if lap != "" else 0
    if fw + lap_w > max_w and flag in FLAG_SHORT:
        flag = FLAG_SHORT[flag]
        fw = c.text_width(flag, "5x7")
    options = []
    if st.get("temp", "") != "":
        options.append((lap, True, True))
        options.append((lap, True, False))
    options.append((lap, False, False))
    options.append(("", False, False))
    lap_s, with_temp, with_cond, total = "", False, False, fw
    for opt in options:
        lap_s, with_temp, with_cond = opt
        total = fw
        if lap_s != "":
            total += 5 + c.text_width(lap_s, "4x5")
        if with_temp:
            total += 5 + temp_width(c, st, with_cond)
        if total <= max_w:
            break
    if total > max_w:
        flag = fit_text(c, flag, "5x7", max_w)
        total = c.text_width(flag, "5x7")
    x = cx - total // 2
    # LAP and temp (4x5) share the 5x7 flag's bottom edge.
    small_y = top_for("4x5", y + FONT_H["5x7"] - 1)
    c.text(flag, x, y, font = "5x7", color = fcol)
    x += c.text_width(flag, "5x7") + 5
    if lap_s != "":
        c.text(lap_s, x, small_y, font = "4x5", color = COLORS["text"])
        x += c.text_width(lap_s, "4x5") + 5
    if with_temp:
        draw_temp(c, st, x, small_y, with_cond)

# ---------- pages: running order ----------
# Two rotations off one fixed 4-page manifest. Between sessions: next race,
# last race x2, calendar. Live: event, then the order 8 cars a screen at a
# time (P1-8 / P9-16 / P17-22).

def order1(c, ctx):
    st = get_state(ctx)
    c.fill(COLORS["bg"])
    if st["mode"] == "error":
        draw_error(c, st["title"], st["sub"])
    elif st["mode"] == "season":
        _draw_champions(c, st)
    elif st["mode"] == "live":
        _draw_running_order(c, st, 0)
    else:
        _draw_last_page(c, ctx, 0)

def order2(c, ctx):
    st = get_state(ctx)
    c.fill(COLORS["bg"])
    if st["mode"] == "error":
        draw_error(c, st["title"], st["sub"])
    elif st["mode"] == "season":
        _draw_winners(c, st, 0)
    elif st["mode"] == "live":
        _draw_running_order(c, st, 1)
    else:
        _draw_last_page(c, ctx, 1)

def order3(c, ctx):
    st = get_state(ctx)
    c.fill(COLORS["bg"])
    if st["mode"] == "error":
        draw_error(c, st["title"], st["sub"])
    elif st["mode"] == "season":
        _draw_winners(c, st, 1)
    elif st["mode"] == "live":
        _draw_running_order(c, st, 2)
    else:
        _draw_calendar(c, ctx, 0)

def _draw_running_order(c, st, page):
    draw_flag_bar(c, st["flag"])
    lo = page * board_capacity(c.width)
    # No "ORDER P1-8" tab: the position badge on every row already says what
    # this page is and which range it covers.
    if lo >= len(st["rows"]):
        c.text("--", c.width // 2, 14, font = "6x8", color = COLORS["muted"], align = "center")
        return
    draw_order_group(c, st["rows"], lo, 8, 31)

# ---------- off-season cards ----------

# order3's single CALENDAR page, showing the grands prix after the next one.
# 384/640: two columns of three (6). 192: one column of four (4), so a full
# "GRAND PRIX" name never has to truncate.
def cal_per_page(width):
    return 6 if width >= 320 else 4

def _draw_calendar(c, ctx, skip):
    date_color = DATE_COLOR
    draw_page_tab(c, "CALENDAR", "#E2E8F0")
    upcoming = fetch_f1_upcoming(ctx)
    per = cal_per_page(c.width)
    # up[0] is the immediate next race -- that's already the `event` page.
    races = upcoming[1 + skip:1 + skip + per]
    if len(races) == 0:
        c.text("SEASON COMPLETE" if skip == 0 else "END OF CALENDAR", c.width // 2, 14, font = "5x7", color = COLORS["muted"], align = "center")
        return
    ncols = 2 if c.width >= 320 else 1
    rows_per = per // ncols
    line_h = 8 if c.width >= 320 else 6
    col_w = grid_dims(c.width - 2 * EDGE, ncols)
    for i in range(len(races)):
        r = races[i]
        cx0 = EDGE + (i // rows_per) * (col_w + 2)
        ry = 8 + (i % rows_per) * line_h
        dt = local_daydate(ctx, str(r.get("date", "")), str(r.get("time", "")))
        c.text(dt, cx0, ry, font = "4x5", color = date_color)
        dx = cx0 + c.text_width("SEP 00", "4x5") + 5
        nm = up(r.get("raceName", "GRAND PRIX"))
        c.text(fit_text(c, nm, "4x5", cx0 + col_w - dx - 2), dx, ry, font = "4x5", color = COLORS["text"])

# LAST RACE across order1-2: 384/640 fits 12/page (three columns of four), so
# both pages together already cover the full 22-car field. 192 fits 8/page
# (two columns of four), so order1-2 cover P1-16 -- order3 is needed for the
# single CALENDAR page instead of a third LAST RACE page, so P17-22 aren't
# shown between sessions (they still appear live, on order3, during a race).
def _draw_last_page(c, ctx, page):
    draw_page_tab(c, "LAST RACE", "#E2E8F0")
    res = fetch_f1_last(ctx)
    if res == None:
        c.text("NO RESULT AVAILABLE", c.width // 2, 14, font = "5x7", color = COLORS["muted"], align = "center")
        return
    tabx = EDGE + c.text_width("LAST RACE", "4x5") + 10
    c.text(fit_text(c, res["race_name"], "picopixel", c.width - EDGE - tabx), tabx, 1, font = "picopixel", color = COLORS["muted"])

    ncols = 3 if c.width >= 320 else 2
    per_page = ncols * 4
    top = res["top"]
    lo = page * per_page
    if lo >= len(top):
        c.text("--", c.width // 2, 18, font = "6x8", color = COLORS["muted"], align = "center")
        return

    col_w = grid_dims(c.width - 2 * EDGE, ncols)
    # Positions right-justify in a two-digit slot, names start 2 px after it,
    # so "9" and "16" share one right edge and every name lines up.
    slot_w = c.text_width("00", "4x5")
    pw = slot_w + 2
    hi = min(lo + per_page, len(top))
    for i in range(lo, hi):
        pos, name, gap, name_color = top[i]
        j = i - lo
        cx0 = EDGE + (j // 4) * (col_w + 2)
        cx1 = cx0 + col_w - 1
        ry = 8 + (j % 4) * 6
        c.text(pos, cx0 + slot_w - c.text_width(pos, "4x5"), ry, font = "4x5", color = GOLD if pos == "1" else COLORS["accent2"])
        gw = 0
        if gap != "":
            gw = c.text_width(gap, "picopixel")
            c.text(gap, cx1, top_for("picopixel", ry + FONT_H["4x5"] - 1), font = "picopixel", color = COLORS["muted"], align = "right")
        # Driver name in the team's livery colour (falls back to white if the
        # constructorId isn't in the table).
        c.text(fit_text(c, name, "4x5", cx1 - cx0 - pw - gw - 3), cx0 + pw, ry, font = "4x5", color = name_color)

# ---------- off-season pages ----------
# Once the season is over (and until next season's opener runs) the four
# pages become: the F1 mark with a countdown to the opener, the drivers' and
# constructors' champions side by side, then every race and its winner over
# two pages.

WEEKDAYS = ["THU", "FRI", "SAT", "SUN", "MON", "TUE", "WED"]   # day 0 = 1970-01-01, a Thursday

def local_day(ctx, date_str, time_str):
    t = time_str if time_str != "" else "00:00:00Z"
    y, mo, d, h, mi = parse_iso(date_str + "T" + t)
    utc_unix = _days_from_civil(y, mo, d) * 86400 + h * 3600 + mi * 60
    return (utc_unix + panel_offset_seconds(ctx)) // 86400

# The F1 mark (tagged with the coming season) on the left, the opener's
# outline on the right, and between them the grand prix, the days to go in
# F1 red and the race day. Before Jolpica publishes next season, the opener
# is unknown: the text says so and the outline is left out.
def _draw_countdown(c, ctx, st):
    wide = c.width >= 320
    gap = 10 if wide else 6
    opener = st.get("opener", None)
    tw, th, asset = 0, 0, ""
    if opener != None:
        asset, nw, nh = track_asset_dims(str(opener.get("Circuit", {}).get("circuitId", "")))
        if asset != "":
            tw, th = cap_track_dims(nw, nh, 52 if wide else 36, 28 if wide else 26)
    fixed = LOGO_W + gap + (gap + tw if tw > 0 else 0)
    text_w = min(c.width - 2 * EDGE - fixed, 150)
    x0 = (c.width - fixed - text_w) // 2
    draw_logo_block(c, x0, str(st["season"] + 1))
    tx0 = x0 + LOGO_W + gap
    cx = tx0 + text_w // 2
    if tw > 0:
        draw_f1_track(c, asset, tx0 + text_w + gap, (32 - th) // 2, tw, th)

    if opener == None:
        c.text(str(st["season"] + 1) + " SEASON", cx, top_for("6x8", 9), font = "6x8", color = COLORS["text"], align = "center")
        c.text("DATES TBA", cx, top_for("5x7", 20), font = "5x7", color = DATE_COLOR, align = "center")
        return

    name, nf = fit_ladder(c, race_variants(up(opener.get("raceName", "GRAND PRIX"))), ["6x8", "5x7", "4x5", "picopixel"], text_w)
    c.text(name, cx, top_for(nf, 9), font = nf, color = COLORS["text"], align = "center")

    day = local_day(ctx, str(opener.get("date", "")), str(opener.get("time", "")))
    left = day - (ctx.now.unix + panel_offset_seconds(ctx)) // 86400
    if left <= 0:
        c.text("RACE DAY", cx, top_for("8x10", 20), font = "8x10", color = DATE_COLOR, align = "center")
    else:
        num = str(left)
        unit = " DAY" if left == 1 else " DAYS"
        nw2 = c.text_width(num, "8x10")
        x = cx - (nw2 + c.text_width(unit, "5x7")) // 2
        c.text(num, x, top_for("8x10", 20), font = "8x10", color = DATE_COLOR)
        c.text(unit, x + nw2, top_for("5x7", 20), font = "5x7", color = COLORS["text"])
    y, m, d = _civil_from_days(day)
    when = WEEKDAYS[day % 7] + " " + MONTHS_FULL[m - 1][:3] + " " + str(d)
    c.text(when, cx, top_for("4x5", 27), font = "4x5", color = COLORS["muted"], align = "center")

# Champions' art: ("driver", season, car number) or ("team", season,
# constructorId) -> (asset, w, h). A champion without art is text only.
CHAMP_ART = {
    ("driver", 2026, "12"): ("champ-wdc-12.png", 29, 26),
    ("team", 2026, "mercedes"): ("wcc-mercedes.png", 26, 26),
}

# One champion in a half of the page: the art on the left, then the season +
# WDC / WCC in gold, the name in team colours and the points.
def _champ_half(c, x0, x1, art, title, name, color, pts):
    w = x1 - x0 + 1
    aw = art[1] + 5 if art != None else 0
    nf = "5x7" if c.text_width(name, "5x7") <= w - aw else "4x5"
    text_w = min(max(c.text_width(title, "4x5"), c.text_width(name, nf), c.text_width(pts, "4x5")), w - aw)
    bx = x0 + (w - aw - text_w) // 2
    if art != None:
        c.image(art[0], bx, (32 - art[2]) // 2, w = art[1], h = art[2])
    cx = bx + aw + text_w // 2
    c.text(title, cx, 4, font = "4x5", color = GOLD, align = "center")
    c.text(fit_text(c, name, nf, text_w), cx, top_for(nf, 19), font = nf, color = color, align = "center")
    c.text(pts, cx, 23, font = "4x5", color = COLORS["muted"], align = "center")

def _draw_champions(c, st):
    season = st["season"]
    mid = c.width // 2
    c.line(mid, 3, mid, 28, COLORS["line"])
    drivers = final_standings(season, "driver")
    teams = final_standings(season, "constructor")
    if len(drivers) > 0:
        p = drivers[0]
        drv = p.get("Driver", {})
        cons = p.get("Constructors", [{}])
        cid = str(cons[0].get("constructorId", "")) if len(cons) > 0 else ""
        num = str(drv.get("permanentNumber", ""))
        _champ_half(c, EDGE, mid - 4, CHAMP_ART.get(("driver", season, num), None),
                    str(season) + " WDC", up(drv.get("familyName", "")),
                    team_color(cid, COLORS["text"]), str(p.get("points", "")) + " PTS")
    else:
        c.text(str(season) + " WDC", mid // 2, 13, font = "4x5", color = GOLD, align = "center")
    if len(teams) > 0:
        p = teams[0]
        con = p.get("Constructor", {})
        cid = str(con.get("constructorId", ""))
        _champ_half(c, mid + 4, c.width - 1 - EDGE, CHAMP_ART.get(("team", season, cid), None),
                    str(season) + " WCC", up(con.get("name", "")),
                    team_color(cid, COLORS["text"]), str(p.get("points", "")) + " PTS")
    else:
        c.text(str(season) + " WCC", mid + mid // 2, 13, font = "4x5", color = GOLD, align = "center")

# A grand prix as fans call it, short enough to sit beside its winner.
RACE_LABEL = {
    "AUSTRALIAN": "AUSTRALIA",
    "AZERBAIJAN": "BAKU",
    "UNITED STATES": "USA",
    "MEXICO CITY": "MEXICO",
    "SAUDI ARABIAN": "SAUDI",
    "EMILIA ROMAGNA": "IMOLA",
}

def race_label(name):
    n = up(name)
    if " GRAND PRIX IN " in n:
        return n.split(" GRAND PRIX IN ")[1]     # BAHRAIN GRAND PRIX IN MALAYSIA
    if n.endswith(" GRAND PRIX"):
        n = n[:len(n) - len(" GRAND PRIX")]
    return RACE_LABEL.get(n, n)

# Every race of the season over two pages, twelve a page in three columns:
# the race in gray, its winner as the first three letters of the surname in
# team colours at the right of the column.
WIN_PER_PAGE = 12

def _draw_winners(c, st, page):
    season = st["season"]
    draw_page_tab(c, str(season) + " WINNERS", DATE_COLOR)
    races = season_winners(season)
    lo = page * WIN_PER_PAGE
    hi = min(lo + WIN_PER_PAGE, len(races))
    if lo >= len(races):
        c.text("--", c.width // 2, 18, font = "6x8", color = COLORS["muted"], align = "center")
        return
    rounds = "ROUNDS " + str(races[lo].get("round", "")) + "-" + str(races[hi - 1].get("round", ""))
    c.text(rounds, c.width - 1 - EDGE, 1, font = "picopixel", color = COLORS["muted"], align = "right")
    ncols = 3
    col_w = (c.width - 2 * EDGE - 6 * (ncols - 1)) // ncols
    for i in range(lo, hi):
        r = races[i]
        res = r.get("Results", [{}])[0]
        who = up(res.get("Driver", {}).get("familyName", ""))[:3]
        col = team_color(res.get("Constructor", {}).get("constructorId", ""), COLORS["text"])
        j = i - lo
        x0 = EDGE + (j // 4) * (col_w + 6)
        x1 = x0 + col_w - 1
        y = 8 + (j % 4) * 6
        ww = c.text_width(who, "4x5")
        c.text(who, x1, y, font = "4x5", color = col, align = "right")
        lbl = fit_text(c, race_label(r.get("raceName", "")), "picopixel", col_w - ww - 5)
        c.text(lbl, x0, top_for("picopixel", y + FONT_H["4x5"] - 1), font = "picopixel", color = COLORS["muted"])
