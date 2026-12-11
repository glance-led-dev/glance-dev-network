# Long Island Nets — a GDN Starlark app (192x32 SCROLL, 3 pages).
#
# DESIGN. Classic ABA-inspired Long Island Nets palette on pure black:
# royal blue (#006BB6) for brand chrome & upcoming games, crimson red (#ED174C)
# for LIVE badges and losses, crisp white (#FFFFFF) for hero scores and wins,
# sky blue (#78DCFF) for tip-off times and standings, green for WIN badges.
#
# Every page shares a fixed scroll-safe grid: 8px black padding on both outer
# edges (x0..7 and x184..191) so neighboring apps never visually merge on
# Studio (192), Pro (384), or Premier (640) scrolls. The 26x26 pixel-perfect
# Long Island Nets basketball emblem anchors the left (x8..33, y3..28),
# framed by a dim Nets-blue vertical rule at x38. All content lives inside
# x43..183 (141px wide): a 9px header row (y0..8) with a state chip on the
# left and right-aligned context on the right, over a 20px hero band (y11..30).
#
# Three pages rotate:
#   1. game   — Live score with quarter & clock while LIN is playing;
#               otherwise the next scheduled matchup and local tip-off time.
#   2. last   — Most recent completed score with WIN/LOSS chip and date.
#   3. season — Season W-L record, conference standing, and Last-5 W/L boxes.
#
# DATA. ESPN public NBA G League endpoints (no API key required):
#   - Scoreboard (ttl 60s):  live scores, period, and game clock
#   - Team schedule (ttl 300s, team id 12 = Long Island Nets):
#     full season results, next game, record, standing, and last-5 form.
# Refresh in manifest.yaml is 120s to balance live responsiveness with polite
# caching.

TEAM_ID = "12"
TEAM_ABBR = "LIN"

SCOREBOARD_URL = "https://site.api.espn.com/apis/site/v2/sports/basketball/nba-development/scoreboard"
SCHEDULE_URL = "https://site.api.espn.com/apis/site/v2/sports/basketball/nba-development/teams/12/schedule"

# Brand palette
BLUE = "#006BB6"
RED = "#ED174C"
SKY = "#78DCFF"
WHITE = "white"
GREEN = "green"
GRAY = "gray"
DIM_SCORE = "#8B95A5"
RULE = "#1C4E80"       # dim Nets royal blue divider next to the emblem
DIVIDER = "#2D3748"    # interior zone hairline
NODATA_BG = "#0B0C12"
NODATA_TITLE = "#E8B04A"
NODATA_SUB = "#6A7090"

# Scroll-safe layout geometry (192x32)
LOGO_X = 8     # 26x26 emblem spans x8..33, y3..28 (8px left scroll buffer)
LOGO_Y = 3
RULE_X = 38
X0 = 43        # content band x43..183 (141px wide; 8px right scroll buffer)
X1 = 183
HEAD_Y = 2     # 4x5 header text centered in the 9px header row (y0..8)

FONTH = {
    "10x16_bold": 16,
    "9x12_bold": 12,
    "6x8": 8,
    "5x7": 7,
    "4x5": 5,
}

SCORE_FONTS = ["10x16_bold", "9x12_bold", "6x8"]
REC_FONTS = ["9x12_bold", "6x8", "5x7"]
OPP_FONTS = ["6x8", "5x7", "4x5"]
NODATA_FONTS = ["6x8", "5x7", "4x5"]

MONTHS = {
    1: "JAN", 2: "FEB", 3: "MAR", 4: "APR",
    5: "MAY", 6: "JUN", 7: "JUL", 8: "AUG",
    9: "SEP", 10: "OCT", 11: "NOV", 12: "DEC",
}

WEEKDAYS_SHORT = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]

# Standard UTC offsets and timezone labels (DST adds +1 hour in US summer).
TZ_STD = {
    "US EASTERN": -5,
    "US CENTRAL": -6,
    "US MOUNTAIN": -7,
    "US PACIFIC": -8,
}
TZ_LABELS = {
    "US EASTERN": ["EST", "EDT"],
    "US CENTRAL": ["CST", "CDT"],
    "US MOUNTAIN": ["MST", "MDT"],
    "US PACIFIC": ["PST", "PDT"],
}

# Keep every opponent code <= 3 letters so the right scoreboard column
# (x157..183, 27px wide) never crowds the center 10x16_bold hero score.
ABBREV_SHORT = {
    "RCITY": "RIP",
    "VALLEY": "VAL",
    "MEGA": "MEG",
}

# Concise G League opponent names for the 84px matchup zone on NEXT UP.
# Unmapped future expansion teams still pass through fit_clip() cleanly.
OPP_SHORT = {
    "AUSTIN SPURS": "SPURS",
    "CAPITAL CITY GO-GO": "GO-GO",
    "CLEVELAND CHARGE": "CHARGE",
    "COACHELLA VALLEY LAKERS": "CV LAKERS",
    "COLLEGE PARK SKYHAWKS": "SKYHAWKS",
    "DELAWARE BLUE COATS": "BLUE COATS",
    "G LEAGUE IGNITE": "IGNITE",
    "G LEAGUE UNITED": "UNITED",
    "GRAND RAPIDS GOLD": "GR GOLD",
    "GREENSBORO SWARM": "SWARM",
    "IOWA WOLVES": "WOLVES",
    "LAKETOWN SQUADRON": "SQUADRON",
    "MAINE CELTICS": "CELTICS",
    "MEMPHIS HUSTLE": "HUSTLE",
    "MEXICO CITY CAPITANES": "CAPITANES",
    "MOTOR CITY CRUISE": "CRUISE",
    "NOBLESVILLE BOOM": "BOOM",
    "OKLAHOMA CITY BLUE": "OKC BLUE",
    "OSCEOLA MAGIC": "MAGIC",
    "RAPTORS 905": "RAPTORS 905",
    "RIO GRANDE VALLEY VIPERS": "RGV VIPERS",
    "RIP CITY REMIX": "REMIX",
    "SALT LAKE CITY STARS": "SLC STARS",
    "SAN DIEGO CLIPPERS": "CLIPPERS",
    "SANTA CRUZ WARRIORS": "SC WARRIORS",
    "SIOUX FALLS SKYFORCE": "SKYFORCE",
    "STOCKTON KINGS": "KINGS",
    "TEXAS LEGENDS": "LEGENDS",
    "VALLEY SUNS": "VALLEY SUNS",
    "WESTCHESTER KNICKS": "KNICKS",
    "WINDY CITY BULLS": "BULLS",
    "WISCONSIN HERD": "HERD",
}


# ---- text & layout helpers -------------------------------------------------

def fit_clip(c, text, fonts, maxw):
    """Pick the largest font in `fonts` that fits `maxw`; hard-clip if none do."""
    up = str(text or "").upper()
    if maxw <= 0 or not up:
        return "", fonts[-1]
    for f in fonts:
        if c.text_width(up, font = f) <= maxw:
            return up, f
    f = fonts[-1]
    s = up
    for _ in range(len(up)):
        if c.text_width(s, font = f) <= maxw:
            break
        s = s[:-1]
    return s, f


def chip(c, label, x0, fg, bg):
    """Draw a 9px filled status chip on the header row. Returns pixel width."""
    up = label.upper()
    w = c.text_width(up, font = "4x5") + 4
    c.rect(x0, 0, x0 + w - 1, 8, fill = bg)
    c.text(up, x0 + 2, HEAD_Y, font = "4x5", color = fg)
    return w


def brand_chrome(c):
    """Draw the Long Island Nets emblem and royal-blue rule on the left."""
    c.image("lin_logo.png", LOGO_X, LOGO_Y)
    c.vline(RULE_X, 3, 26, RULE)


def header_right(c, text, chip_w, color):
    """Draw right-aligned 4x5 header metadata bounded away from the left chip."""
    maxw = X1 - (X0 + chip_w + 4)
    t, f = fit_clip(c, text, ["4x5"], maxw)
    if t:
        c.text(t, X1, HEAD_Y, font = f, color = color, align = "right")


def state_card(c, tag, title, sub, title_col, sub_col, bg):
    """Branded fallback or empty state inside the exact same scroll grid."""
    c.fill(bg)
    brand_chrome(c)
    cw = chip(c, tag, X0, WHITE, BLUE)
    header_right(c, "G LEAGUE", cw, GRAY)
    cx = (X0 + X1) // 2
    maxw = X1 - X0 + 1
    t, tf = fit_clip(c, title, NODATA_FONTS, maxw)
    c.text(t, cx, 13, font = tf, color = title_col, align = "center")
    s, sf = fit_clip(c, sub, ["4x5"], maxw)
    c.text(s, cx, 24, font = sf, color = sub_col, align = "center")


def nodata(c, title, sub):
    state_card(c, "LI NETS", title, sub, NODATA_TITLE, NODATA_SUB, NODATA_BG)


def empty_card(c, tag, title, sub):
    state_card(c, tag, title, sub, WHITE, GRAY, "black")


# ---- date & timezone math (integer JDN; no stdlib datetime in Starlark) ----

def ymd_to_jdn(y, m, d):
    a = (14 - m) // 12
    y2 = y + 4800 - a
    m2 = m + 12 * a - 3
    return d + (153 * m2 + 2) // 5 + 365 * y2 + y2 // 4 - y2 // 100 + y2 // 400 - 32045


def jdn_to_ymd(jdn):
    a = jdn + 32044
    b = (4 * a + 3) // 146097
    c = a - (146097 * b) // 4
    d2 = (4 * c + 3) // 1461
    e = c - (1461 * d2) // 4
    m2 = (5 * e + 2) // 153
    day = e - (153 * m2 + 2) // 5 + 1
    month = m2 + 3 - 12 * (m2 // 10)
    year = 100 * b + d2 - 4800 + m2 // 10
    return year, month, day


def is_us_dst(y, m, d):
    """Approximate US DST: 2nd Sunday in March through 1st Sunday in November."""
    if m < 3 or m > 11:
        return False
    if m > 3 and m < 11:
        return True
    if m == 3:
        # Weekday of Mar 1 (0=Sun..6=Sat)
        wd1 = (ymd_to_jdn(y, 3, 1) + 1) % 7
        first_sun = 1 + ((7 - wd1) % 7)
        second_sun = first_sun + 7
        return d >= second_sun
    # November: DST ends on 1st Sunday
    wd1 = (ymd_to_jdn(y, 11, 1) + 1) % 7
    first_sun = 1 + ((7 - wd1) % 7)
    return d < first_sun


def parse_utc_iso(iso_str):
    """Parse ESPN ISO timestamp like '2026-12-12T00:30Z' -> (y, m, d, hh, mm)."""
    s = str(iso_str or "")
    if len(s) < 16:
        return None
    y_s, m_s, d_s = s[0:4], s[5:7], s[8:10]
    h_s, mi_s = s[11:13], s[14:16]
    if not (y_s.isdigit() and m_s.isdigit() and d_s.isdigit() and h_s.isdigit() and mi_s.isdigit()):
        return None
    return int(y_s), int(m_s), int(d_s), int(h_s), int(mi_s)


def utc_to_local(y, m, d, hh, mm, tz_name):
    """Convert UTC timestamp to chosen US timezone with automatic DST."""
    std = TZ_STD.get(tz_name, -5)
    dst = is_us_dst(y, m, d)
    offset = std + (1 if dst else 0)
    total = hh * 60 + mm + offset * 60
    day_shift = 0
    if total < 0:
        total += 1440
        day_shift = -1
    elif total >= 1440:
        total -= 1440
        day_shift = 1
    if day_shift != 0:
        y, m, d = jdn_to_ymd(ymd_to_jdn(y, m, d) + day_shift)
        # Re-check DST on the shifted local date near transition boundaries.
        dst = is_us_dst(y, m, d)
    tz_lbl = TZ_LABELS.get(tz_name, ["EST", "EDT"])[1 if dst else 0]
    return y, m, d, total // 60, total % 60, tz_lbl


def fmt_time_12(hh, mm):
    ap = "AM" if hh < 12 else "PM"
    h12 = hh % 12
    if h12 == 0:
        h12 = 12
    return "%d:%s%s" % (h12, fmt.pad(mm, 2), ap)


def fmt_month_day(m, d):
    return "%s %d" % (MONTHS.get(m, "???"), d)


def fmt_upcoming_day(now, tz_name, y, m, d):
    """Return TODAY, TOMORROW, or 'FRI DEC 11' relative to local today."""
    ny, nm, nd, _, _, _ = utc_to_local(now.year, now.month, now.day, now.hour, now.minute, tz_name)
    diff = ymd_to_jdn(y, m, d) - ymd_to_jdn(ny, nm, nd)
    if diff == 0:
        return "TODAY"
    if diff == 1:
        return "TOMORROW"
    wd = WEEKDAYS_SHORT[(ymd_to_jdn(y, m, d) + 1) % 7]
    return "%s %s" % (wd, fmt_month_day(m, d))


# ---- ESPN data parsing -----------------------------------------------------

def parse_score(raw):
    """Extract integer score from either ESPN scoreboard (str) or schedule (dict)."""
    if raw == None:
        return None
    if type(raw) == "dict":
        val = raw.get("displayValue")
        if val == None:
            val = raw.get("value")
        raw = val
    s = str(raw or "").strip()
    if not s:
        return None
    if "." in s:
        s = s.split(".")[0]
    if s.isdigit():
        return int(s)
    return None


def short_abbr(raw):
    up = str(raw or "OPP").upper().strip()
    mapped = ABBREV_SHORT.get(up, up)
    return mapped[:3]


def short_opp_name(team_obj):
    full = str((team_obj or {}).get("displayName") or "").upper().strip()
    if full in OPP_SHORT:
        return OPP_SHORT[full]
    short_d = str((team_obj or {}).get("shortDisplayName") or "").upper().strip()
    if short_d:
        return short_d
    return short_abbr((team_obj or {}).get("abbreviation") or "OPP")


def is_lin_team(team_obj):
    t = team_obj or {}
    tid = str(t.get("id") or "")
    abbr = str(t.get("abbreviation") or "").upper()
    return tid == TEAM_ID or abbr == TEAM_ABBR


def format_live_clock(status_obj):
    """Format live period/clock cleanly: 'Q3 4:32', 'HALFTIME', 'OT 1:15'."""
    st = status_obj or {}
    st_type = st.get("type") or {}
    detail = str(st_type.get("shortDetail") or st_type.get("detail") or "").upper()
    if "HALF" in detail:
        return "HALFTIME"
    if "END" in detail:
        return detail.replace("OF ", "")
    period = int(st.get("period") or 0)
    clock = str(st.get("displayClock") or "").strip()
    if period >= 1 and period <= 4:
        lbl = "Q%d" % period
    elif period == 5:
        lbl = "OT"
    elif period > 5:
        lbl = "%dOT" % (period - 4)
    else:
        lbl = ""
    if lbl and clock:
        return "%s %s" % (lbl, clock)
    if detail:
        return detail
    return "IN PLAY"


def parse_event(ev):
    """Normalize an ESPN G League event into a flat dict for Long Island Nets."""
    comps = ev.get("competitions") or []
    if not comps:
        return None
    comp = comps[0] or {}
    competitors = comp.get("competitors") or []
    lin_c = None
    opp_c = None
    for item in competitors:
        if is_lin_team(item.get("team")):
            lin_c = item
        else:
            opp_c = item
    if lin_c == None or opp_c == None:
        return None

    status = comp.get("status") or {}
    st_type = status.get("type") or {}
    state = str(st_type.get("state") or "").lower()
    short_detail = str(st_type.get("shortDetail") or "").upper()

    lin_score = parse_score(lin_c.get("score"))
    opp_score = parse_score(opp_c.get("score"))
    lin_home = str(lin_c.get("homeAway") or "").lower() == "home"

    opp_team = opp_c.get("team") or {}
    venue = comp.get("venue") or {}
    addr = venue.get("address") or {}
    city = str(addr.get("city") or "").upper().strip()
    st_code = str(addr.get("state") or "").upper().strip()

    season_type = (ev.get("seasonType") or {}).get("name") or ""
    won = lin_c.get("winner")
    if won == None and lin_score != None and opp_score != None:
        won = lin_score > opp_score

    return {
        "id": str(ev.get("id") or ""),
        "date": str(ev.get("date") or comp.get("date") or ""),
        "state": state,  # "in" | "post" | "pre"
        "short_detail": short_detail,
        "live_clock": format_live_clock(status),
        "is_ot": "OT" in short_detail,
        "lin_home": lin_home,
        "lin_score": lin_score,
        "opp_score": opp_score,
        "won": bool(won),
        "opp_abbr": short_abbr(opp_team.get("abbreviation")),
        "opp_name": short_opp_name(opp_team),
        "city": city,
        "state_code": st_code,
        "season_type": str(season_type).upper().strip(),
    }


def parse_standing(summary):
    """Shorten '1st in Eastern Conference Division' -> '1ST EAST'."""
    up = str(summary or "").upper().strip()
    if not up:
        return "EAST CONF"
    parts = up.split(" ")
    rank = parts[0] if parts else ""
    if "EAST" in up:
        return (rank + " EAST").strip()
    if "WEST" in up:
        return (rank + " WEST").strip()
    return up


def fetch_live_from_scoreboard():
    """Fetch today's G League scoreboard (60s TTL) to get live LIN game + clock."""
    resp = http.get(SCOREBOARD_URL, ttl_seconds = 60)
    if resp["status_code"] != 200 or resp["json"] == None:
        return None, "offline"
    for ev in resp["json"].get("events") or []:
        parsed = parse_event(ev)
        if parsed != None and parsed["state"] == "in":
            return parsed, "ok"
    return None, "ok"


def fetch_team_schedule():
    """Fetch full Long Island Nets season schedule, record, standing, and form."""
    resp = http.get(SCHEDULE_URL, ttl_seconds = 300)
    if resp["status_code"] != 200 or resp["json"] == None:
        return None, "offline"
    data = resp["json"]
    team = data.get("team") or {}
    events = data.get("events") or []

    live_game = None
    completed = []
    upcoming = []
    for ev in events:
        g = parse_event(ev)
        if g == None:
            continue
        if g["state"] == "in":
            live_game = g
        elif g["state"] == "post":
            completed.append(g)
        elif g["state"] == "pre":
            upcoming.append(g)

    last_game = completed[-1] if completed else None
    next_game = upcoming[0] if upcoming else None

    # Compute Last-5 form from the most recent completed games (oldest -> newest).
    form = []
    start_idx = len(completed) - 5 if len(completed) > 5 else 0
    for idx in range(start_idx, len(completed)):
        form.append("W" if completed[idx]["won"] else "L")

    record = str(team.get("recordSummary") or "").upper().strip()
    if not record and completed:
        wins = 0
        losses = 0
        for g in completed:
            if g["won"]:
                wins += 1
            else:
                losses += 1
        record = "%d-%d" % (wins, losses)

    season_lbl = str(team.get("seasonSummary") or "").upper().strip()
    standing = parse_standing(team.get("standingSummary"))

    return {
        "live": live_game,
        "last": last_game,
        "next": next_game,
        "record": record,
        "standing": standing,
        "season_label": season_lbl,
        "form": form,
    }, "ok"


# ---- shared scoreboard renderer (used by LIVE and LAST FINAL) --------------

def draw_score_band(c, g):
    """Render the broadcast scoreline inside x43..183, y11..30.

    Zones:
      - Left team (x43..68, center x55):  LIN + HOME/AWAY
      - Center hero (x71..153, center x112): BIG score '106-107' (10x16_bold)
      - Right team (x157..183, center x170): OPP + AWAY/HOME
    Worst-case score '142-138' is 76px in 10x16_bold (fits 83px center zone
    with 3px+ breathing room on both sides).
    """
    lin_s = str(g["lin_score"]) if g["lin_score"] != None else "0"
    opp_s = str(g["opp_score"]) if g["opp_score"] != None else "0"

    # Left column: Long Island Nets
    c.text(TEAM_ABBR, 55, 13, font = "5x7", color = SKY, align = "center")
    c.text("HOME" if g["lin_home"] else "AWAY", 55, 23, font = "4x5", color = GRAY, align = "center")

    # Right column: Opponent (always <= 3 chars via ABBREV_SHORT)
    c.text(g["opp_abbr"], 170, 13, font = "5x7", color = WHITE, align = "center")
    c.text("AWAY" if g["lin_home"] else "HOME", 170, 23, font = "4x5", color = GRAY, align = "center")

    # Center hero score: highlight leading/winning score in bright white
    full_score = "%s-%s" % (lin_s, opp_s)
    _, sf = fit_clip(c, full_score, SCORE_FONTS, 82)

    w_lin = c.text_width(lin_s, font = sf)
    w_dash = c.text_width("-", font = sf)
    w_opp = c.text_width(opp_s, font = sf)
    gap = 2
    total_w = w_lin + gap + w_dash + gap + w_opp
    sx = 112 - total_w // 2
    sy = 11 + (20 - FONTH[sf]) // 2

    lin_val = g["lin_score"] if g["lin_score"] != None else 0
    opp_val = g["opp_score"] if g["opp_score"] != None else 0
    lin_col = WHITE if lin_val >= opp_val else DIM_SCORE
    opp_col = WHITE if opp_val >= lin_val else DIM_SCORE

    c.text(lin_s, sx, sy, font = sf, color = lin_col)
    c.text("-", sx + w_lin + gap, sy, font = sf, color = GRAY)
    c.text(opp_s, sx + w_lin + gap + w_dash + gap, sy, font = sf, color = opp_col)


# ---- Page 1: LIVE SCORE (when playing) or NEXT UP --------------------------

def game(c, ctx):
    tz_name = ctx.inputs.get("timezone", "US EASTERN") or "US EASTERN"

    # 1. Check live scoreboard first for freshest live quarter/clock.
    live_g, sb_status = fetch_live_from_scoreboard()
    sched, sc_status = fetch_team_schedule()

    if live_g == None and sched != None:
        live_g = sched["live"]

    if live_g != None:
        c.clear()
        brand_chrome(c)
        cw = chip(c, "LIVE", X0, WHITE, RED)
        header_right(c, live_g["live_clock"], cw, WHITE)
        draw_score_band(c, live_g)
        return

    if sc_status != "ok" and sb_status != "ok":
        nodata(c, "FEED OFFLINE", "RETRYING SOON")
        return

    if sched == None:
        nodata(c, "NO SCHEDULE", "CHECK CONNECTION")
        return

    nxt = sched["next"]
    if nxt == None:
        # Offseason or schedule complete — show positive status, not an error.
        sub = ("RECORD " + sched["record"]) if sched["record"] else "NBA G LEAGUE"
        empty_card(c, "LI NETS", "OFFSEASON", sub)
        return

    c.clear()
    brand_chrome(c)
    cw = chip(c, "NEXT", X0, WHITE, BLUE)

    # Convert ESPN UTC tip-off timestamp into user's chosen timezone
    parsed_dt = parse_utc_iso(nxt["date"])
    if parsed_dt != None:
        ly, lm, ld, lhh, lmm, tz_lbl = utc_to_local(
            parsed_dt[0], parsed_dt[1], parsed_dt[2], parsed_dt[3], parsed_dt[4], tz_name
        )
        day_str = fmt_upcoming_day(ctx.now, tz_name, ly, lm, ld)
        time_str = fmt_time_12(lhh, lmm)
    else:
        day_str = "UPCOMING"
        time_str = "TBD"
        tz_lbl = "TIP"

    header_right(c, day_str, cw, SKY)

    # Left zone (x43..126, 84px wide): Matchup + context subline
    prefix = "VS " if nxt["lin_home"] else "@ "
    matchup, mf = fit_clip(c, prefix + nxt["opp_name"], OPP_FONTS, 84)
    c.text(matchup, X0, 12 + (8 - FONTH[mf]) // 2, font = mf, color = WHITE)

    if nxt["lin_home"]:
        sub = "HOME UNIONDALE"
    elif nxt["city"]:
        sub = "AT " + nxt["city"]
    else:
        sub = nxt["season_type"] or "G LEAGUE"
    sub_t, sub_f = fit_clip(c, sub, ["4x5"], 84)
    c.text(sub_t, X0, 24, font = sub_f, color = GRAY)

    # Vertical hairline separating matchup and tip-off time
    c.vline(130, 12, 18, DIVIDER)

    # Right zone (x134..183, 50px wide, center x158): Tip-off time + TZ label
    t_txt, t_f = fit_clip(c, time_str, ["6x8", "5x7", "4x5"], 50)
    c.text(t_txt, 158, 12 + (8 - FONTH[t_f]) // 2, font = t_f, color = SKY, align = "center")
    c.text(tz_lbl, 158, 24, font = "4x5", color = GRAY, align = "center")


# ---- Page 2: LAST FINAL SCORE ----------------------------------------------

def last(c, ctx):
    tz_name = ctx.inputs.get("timezone", "US EASTERN") or "US EASTERN"
    sched, sc_status = fetch_team_schedule()

    if sc_status != "ok" or sched == None:
        nodata(c, "FEED OFFLINE", "RETRYING SOON")
        return

    g = sched["last"]
    if g == None:
        empty_card(c, "LAST", "NO GAMES YET", "SEASON STARTS SOON")
        return

    c.clear()
    brand_chrome(c)

    if g["won"]:
        cw = chip(c, "WIN", X0, "black", GREEN)
    else:
        cw = chip(c, "LOSS", X0, WHITE, RED)

    # Right header: FINAL (or FINAL/OT) + local game date
    date_lbl = ""
    parsed_dt = parse_utc_iso(g["date"])
    if parsed_dt != None:
        _, lm, ld, _, _, _ = utc_to_local(
            parsed_dt[0], parsed_dt[1], parsed_dt[2], parsed_dt[3], parsed_dt[4], tz_name
        )
        date_lbl = fmt_month_day(lm, ld)
    fin_lbl = "FINAL/OT" if g["is_ot"] else "FINAL"
    right_lbl = (fin_lbl + " " + date_lbl).strip()
    header_right(c, right_lbl, cw, GRAY)

    draw_score_band(c, g)


# ---- Page 3: SEASON RECORD, STANDING & LAST-5 FORM -------------------------

def season(c, ctx):
    sched, sc_status = fetch_team_schedule()

    if sc_status != "ok" or sched == None:
        nodata(c, "FEED OFFLINE", "RETRYING SOON")
        return

    record = sched["record"]
    if not record:
        empty_card(c, "LI NETS", "0-0 RECORD", "PRESEASON")
        return

    c.clear()
    brand_chrome(c)
    cw = chip(c, "LI NETS", X0, WHITE, BLUE)

    seas_short = sched["season_label"]
    if len(seas_short) == 7 and seas_short[4] == "-":
        # "2026-27" -> "26-27" so header breathes comfortably
        seas_short = seas_short[2:]
    hdr = ("G LEAGUE " + seas_short).strip() if seas_short else "G LEAGUE"
    header_right(c, hdr, cw, GRAY)

    # Left zone (x43..96, 54px wide, center x69): labeled W-L record hero
    c.text("RECORD", 69, 11, font = "4x5", color = GRAY, align = "center")
    rec_t, rec_f = fit_clip(c, record, REC_FONTS, 54)
    c.text(rec_t, 69, 18 + (12 - FONTH[rec_f]) // 2, font = rec_f, color = WHITE, align = "center")

    # Vertical hairline separating record from standing & form
    c.vline(100, 12, 18, DIVIDER)

    # Right zone (x105..183, 79px wide): Standing on top, Last-5 boxes below
    st_t, st_f = fit_clip(c, sched["standing"], ["6x8", "5x7", "4x5"], 79)
    c.text(st_t, 105, 11 + (8 - FONTH[st_f]) // 2, font = st_f, color = SKY)

    # Last-5 form row (y22..28): "L5" label + up to 5 crisp 9x7 colored W/L tiles
    c.text("L5", 105, 23, font = "4x5", color = GRAY)
    form = sched["form"]
    if form:
        bx = 119
        for res in form:
            if bx + 8 > X1:
                break
            is_w = res == "W"
            bg = GREEN if is_w else RED
            fg = "black" if is_w else WHITE
            c.rect(bx, 22, bx + 8, 28, fill = bg)
            c.text(res, bx + 4, 23, font = "4x5", color = fg, align = "center")
            bx += 12
    else:
        c.text("NO FORM", 119, 23, font = "4x5", color = GRAY)
