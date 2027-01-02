# NCAA Wrestling Scroll Ticker (192x32)
#
# Tracks Pittsburgh, Ohio State, West Virginia, and Virginia Tech using
# MatSavant's public D1 JSON feeds:
#   - Team NCAA tournament rank & projected points
#   - Next 3 upcoming duals
#   - Top 20 ranked wrestlers (weight, Flo rank, name, W-L record), cycling
#     3 at a time each refresh so every Top 20 wrestler gets screen time.

RANKINGS_URL = "https://www.matsavant.com/data/p4p/2027.json"
SCHEDULE_URL = "https://www.matsavant.com/data/schedule/duals_2026-27.json"
ODDS_URL = "https://www.matsavant.com/data/xtp/2027/xtp_team_odds_history_2027.json"

RANKINGS_TTL = 3600
SCHEDULE_TTL = 900
ODDS_TTL = 3600

HEADERS = {
    "User-Agent": "NCAAWrestlingScroll-GlanceLED/1.0 (personal LED display)",
    "Accept": "application/json",
    "Referer": "https://www.matsavant.com/",
}

WEIGHTS = ["125", "133", "141", "149", "157", "165", "174", "184", "197", "285"]

TEAMS = {
    "pitt": {
        "slug": "pittsburgh",
        "odds_name": "Pittsburgh",
        "abbr": "PITT",
        "bg": "#003594",
        "fg": "#FFB81C",
        "accent": "#FFB81C",
    },
    "ohio_state": {
        "slug": "ohio_state",
        "odds_name": "Ohio State",
        "abbr": "OSU",
        "bg": "#BA0C2F",
        "fg": "#FFFFFF",
        "accent": "#FF4D6A",
    },
    "west_virginia": {
        "slug": "west_virginia",
        "odds_name": "West Virginia",
        "abbr": "WVU",
        "bg": "#EAAA00",
        "fg": "#000000",
        "accent": "#FFD040",
    },
    "virginia_tech": {
        "slug": "virginia_tech",
        "odds_name": "Virginia Tech",
        "abbr": "VT",
        "bg": "#861F41",
        "fg": "#FF8A1F",
        "accent": "#FF8A1F",
    },
}

OPP_ABBR = {
    "air_force": "AFA",
    "american": "AMER",
    "american_university": "AMER",
    "appalachian_state": "APP",
    "arizona_state": "ASU",
    "army": "ARMY",
    "army_west_point": "ARMY",
    "bellarmine": "BELL",
    "binghamton": "BING",
    "bloomsburg": "BLOOM",
    "brown": "BRWN",
    "bucknell": "BUCK",
    "buffalo": "BUF",
    "cal_baptist": "CBU",
    "cal_poly": "CP",
    "campbell": "CAMP",
    "central_michigan": "CMU",
    "chattanooga": "CHAT",
    "citadel": "CIT",
    "clarion": "CLAR",
    "cleveland_state": "CSU",
    "columbia": "COLU",
    "cornell": "COR",
    "csu_bakersfield": "CSUB",
    "davidson": "DAV",
    "drexel": "DREX",
    "duke": "DUKE",
    "edinboro": "EDIN",
    "franklin_and_marshall": "F&M",
    "franklin_marshall": "F&M",
    "gardner_webb": "GWU",
    "george_mason": "GMU",
    "harvard": "HARV",
    "hofstra": "HOF",
    "illinois": "ILL",
    "indiana": "IU",
    "iowa": "IOWA",
    "iowa_state": "ISU",
    "kent_state": "KENT",
    "lehigh": "LEH",
    "little_rock": "LR",
    "liu": "LIU",
    "lock_haven": "LHU",
    "maryland": "MD",
    "michigan": "MICH",
    "michigan_state": "MSU",
    "minnesota": "MINN",
    "missouri": "MIZ",
    "morgan_state": "MORG",
    "navy": "NAVY",
    "nc_state": "NCSU",
    "nebraska": "NEB",
    "north_carolina": "UNC",
    "north_carolina_state": "NCSU",
    "north_dakota_state": "NDSU",
    "northern_colorado": "UNCO",
    "northern_illinois": "NIU",
    "northern_iowa": "UNI",
    "northwestern": "NU",
    "ohio": "OHIO",
    "ohio_state": "OSU",
    "oklahoma": "OU",
    "oklahoma_state": "OKST",
    "oregon_state": "ORST",
    "penn": "PENN",
    "penn_state": "PSU",
    "pennsylvania": "PENN",
    "pitt": "PITT",
    "pittsburgh": "PITT",
    "presbyterian": "PRES",
    "princeton": "PRIN",
    "purdue": "PUR",
    "rider": "RID",
    "rutgers": "RUTG",
    "sacred_heart": "SHU",
    "siu_edwardsville": "SIUE",
    "south_dakota_state": "SDSU",
    "stanford": "STAN",
    "utah_valley": "UVU",
    "virginia": "UVA",
    "virginia_tech": "VT",
    "vmi": "VMI",
    "west_virginia": "WVU",
    "wisconsin": "WIS",
    "wyoming": "WYO",
}

DIVIDER = "#1E2638"
GRAY = "#8A95AD"
DIM = "#5E6982"
WHITE = "#FFFFFF"
GREEN = "#00DC46"
GOLD = "#FFD23F"


def _civil_date(unix_ts):
    """Return YYYY-MM-DD (UTC-5 EST approximation for US dual dates)."""
    local = unix_ts - 5 * 3600
    z = (local // 86400) + 719468
    era = (z if z >= 0 else z - 146096) // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    y = yoe + era * 400 + (1 if m <= 2 else 0)
    ms = ("0" + str(m)) if m < 10 else str(m)
    ds = ("0" + str(d)) if d < 10 else str(d)
    return str(y) + "-" + ms + "-" + ds


def _short_date(iso_date):
    """Format YYYY-MM-DD as M/D (e.g. 2027-01-08 -> 1/8)."""
    parts = iso_date.split("-")
    if len(parts) != 3:
        return iso_date
    m = int(parts[1])
    d = int(parts[2])
    return str(m) + "/" + str(d)


def _opp_code(team_obj):
    slug = str(team_obj.get("slug", "")).strip().lower()
    if slug in OPP_ABBR:
        return OPP_ABBR[slug]
    name = str(team_obj.get("name", slug)).strip().upper()
    if len(name) <= 4:
        return name
    return name[:4]


def _fit_clip(c, text, font, max_w):
    s = str(text).strip().upper()
    if c.text_width(s, font=font) <= max_w:
        return s
    for _ in range(len(s)):
        if len(s) <= 1 or c.text_width(s + ".", font=font) <= max_w:
            break
        s = s[:-1]
    return s.strip() + "."


def _last_name(full_name):
    parts = [p for p in str(full_name).strip().split(" ") if p]
    if not parts:
        return ""
    if len(parts) >= 2 and parts[-1].upper() in ("JR", "JR.", "SR", "SR.", "II", "III", "IV"):
        return parts[-2].upper()
    return parts[-1].upper()


def _is_undefeated(record):
    s = str(record).strip()
    return s.endswith("-0") and s != "0-0"


def _fetch_all():
    r_rank = http.get(RANKINGS_URL, headers=HEADERS, ttl_seconds=RANKINGS_TTL)
    r_sched = http.get(SCHEDULE_URL, headers=HEADERS, ttl_seconds=SCHEDULE_TTL)
    r_odds = http.get(ODDS_URL, headers=HEADERS, ttl_seconds=ODDS_TTL)

    rankings = r_rank["json"] if r_rank["status_code"] == 200 and r_rank["json"] else None
    schedule = r_sched["json"] if r_sched["status_code"] == 200 and r_sched["json"] else None
    odds = r_odds["json"] if r_odds["status_code"] == 200 and r_odds["json"] else None
    return (rankings, schedule, odds)


def _get_team_rank(odds, odds_name):
    """Return (rank_int, proj_pts_float) from latest MatSavant odds snapshot."""
    if not odds or "days" not in odds or not odds["days"]:
        return (None, None)
    last_day = odds["days"][-1]
    teams = last_day.get("teams", {})
    if not teams:
        return (None, None)
    # Sort descending by projected points (index 0)
    ranked = sorted(teams.items(), key=lambda kv: -kv[1][0])
    for idx, kv in enumerate(ranked):
        if kv[0] == odds_name:
            return (idx + 1, kv[1][0])
    return (None, None)


def _get_upcoming_duals(schedule, slug, today_iso):
    """Return up to 3 upcoming duals as (short_date, vs_or_at, opp_abbr)."""
    if not schedule:
        return []
    out = []
    for d in schedule:
        dt = str(d.get("date", ""))
        if dt < today_iso:
            continue
        ta = d.get("team_a", {})
        tb = d.get("team_b", {})
        sa = str(ta.get("slug", ""))
        sb = str(tb.get("slug", ""))
        if sa != slug and sb != slug:
            continue
        # Skip already-completed duals
        if d.get("result"):
            continue
        opp = tb if sa == slug else ta
        home = str(d.get("home", ""))
        loc = "VS" if home == slug else ("@" if home == str(opp.get("slug", "")) else "VS")
        out.append((_short_date(dt), loc, _opp_code(opp)))
        if len(out) >= 3:
            break
    return out


def _get_top20_wrestlers(rankings, slug, sort_by):
    """Return list of dicts for team's Top 20 wrestlers."""
    if not rankings or "weights" not in rankings:
        return []
    weights = rankings["weights"]
    found = []
    for wt in WEIGHTS:
        for w in weights.get(wt, []):
            if str(w.get("team_slug", "")) != slug:
                continue
            rk = w.get("rank", 99)
            if rk != None and rk <= 20:
                found.append({
                    "wt": int(wt),
                    "rank": int(rk),
                    "name": _last_name(w.get("name", "")),
                    "record": str(w.get("record", "")).strip(),
                })
    if sort_by == "Weight Class":
        found = sorted(found, key=lambda x: (x["wt"], x["rank"]))
    else:
        found = sorted(found, key=lambda x: (x["rank"], x["wt"]))
    return found


def _draw_team_page(c, ctx, team_key):
    c.fill("black")
    info = TEAMS[team_key]
    slug = info["slug"]
    sort_by = str(ctx.inputs.get("sortby", "Best Rank")).strip()

    rankings, schedule, odds = _fetch_all()
    if rankings == None and schedule == None and odds == None:
        c.rect(8, 1, 9, 30, fill=info["bg"])
        c.text_center(info["abbr"] + " WRESTLING", 7, font="5x7", color=info["accent"])
        c.text_center("DATA OFFLINE", 18, font="4x5", color=GRAY)
        return

    today_iso = _civil_date(ctx.now.unix)
    team_rank, proj_pts = _get_team_rank(odds, info["odds_name"])
    duals = _get_upcoming_duals(schedule, slug, today_iso)
    wrestlers = _get_top20_wrestlers(rankings, slug, sort_by)

    # Left team accent rail (inside scroll safe zone)
    c.rect(8, 1, 9, 30, fill=info["bg"])

    # --- Header bar (y 1..7) ---
    abbr = info["abbr"]
    pill_w = c.text_width(abbr, font="4x5") + 4
    c.rect(12, 1, 12 + pill_w - 1, 7, fill=info["bg"])
    c.text(abbr, 14, 2, font="4x5", color=info["fg"])

    hx = 12 + pill_w + 4
    if team_rank != None:
        rk_str = "#" + str(team_rank)
        c.text(rk_str, hx, 2, font="4x5", color=WHITE)
        hx += c.text_width(rk_str, font="4x5") + 4
        if proj_pts != None:
            pts_str = str(int(proj_pts * 10 + 0.5) / 10.0) + " PTS"
            c.text(pts_str, hx, 2, font="4x5", color=GOLD)
    else:
        c.text("UNRANKED", hx, 2, font="4x5", color=GRAY)

    # Right header: Top 20 count & rotation page indicator
    total_w = len(wrestlers)
    groups = (total_w + 2) // 3 if total_w > 0 else 1
    grp_idx = (ctx.now.unix // 60) % groups
    if total_w > 3:
        meta_str = "TOP20:" + str(total_w) + " " + str(grp_idx + 1) + "/" + str(groups)
    else:
        meta_str = "TOP20:" + str(total_w)
    c.text(meta_str, 182, 2, font="4x5", color=GRAY, align="right")

    # Header hairline
    c.line(12, 8, 182, 8, DIVIDER)

    # --- Left Zone (x 12..82): Upcoming Schedule ---
    row_ys = [10, 17, 24]
    if duals:
        for i, d in enumerate(duals[:3]):
            y = row_ys[i]
            dt_col = info["accent"] if i == 0 else DIM
            opp_col = WHITE if i == 0 else GRAY
            dt_s = d[0]
            c.text(dt_s, 12, y, font="4x5", color=dt_col)
            opp_s = d[1] + " " + d[2]
            opp_fit = _fit_clip(c, opp_s, "4x5", 45)
            c.text(opp_fit, 37, y, font="4x5", color=opp_col)
    else:
        c.text("NO DUALS", 12, 14, font="4x5", color=GRAY)
        c.text("SCHEDULED", 12, 21, font="4x5", color=DIM)

    # Vertical hairline between Schedule and Top 20 Wrestlers
    c.line(85, 10, 85, 30, DIVIDER)

    # --- Right Zone (x 89..182): Top 20 Wrestlers + Records ---
    if wrestlers:
        start = grp_idx * 3
        page_w = wrestlers[start:start + 3]
        for i, w in enumerate(page_w):
            y = row_ys[i]
            wt_s = str(w["wt"])
            rk_s = "#" + str(w["rank"])
            rec_s = w["record"] if w["record"] else "--"

            # Measure right-aligned record first to prevent collisions
            rec_w = c.text_width(rec_s, font="4x5")
            rec_col = GREEN if _is_undefeated(rec_s) else WHITE
            c.text(rec_s, 182, y, font="4x5", color=rec_col, align="right")

            # Weight + rank on left
            c.text(wt_s, 89, y, font="4x5", color=info["accent"])
            rk_col = GOLD if w["rank"] <= 5 else GRAY
            c.text(rk_s, 106, y, font="4x5", color=rk_col)

            # Wrestler last name cleanly bounded before record
            name_x = 123
            max_name_w = max(8, (182 - rec_w - 3) - name_x)
            name_fit = _fit_clip(c, w["name"], "4x5", max_name_w)
            c.text(name_fit, name_x, y, font="4x5", color=WHITE)
    else:
        c.text("NO TOP 20", 89, 14, font="4x5", color=GRAY)
        c.text("WRESTLERS", 89, 21, font="4x5", color=DIM)


def pitt(c, ctx):
    _draw_team_page(c, ctx, "pitt")


def ohio_state(c, ctx):
    _draw_team_page(c, ctx, "ohio_state")


def west_virginia(c, ctx):
    _draw_team_page(c, ctx, "west_virginia")


def virginia_tech(c, ctx):
    _draw_team_page(c, ctx, "virginia_tech")
