# Chelsea FC fan app for Glance LED, adapted from chris-smith's Arsenal FC app.
# Each 64x32 page uses the original header, score/opponent area and footer.
# Scores are always Chelsea first. All incoming match times are UTC.
BLUE = "#1763D9"
SKY = "#7FC6FF"
WHITE = "white"
GRAY = "#98ABC3"
NODATA_BG = "#080D19"
NODATA_TITLE = "#E8B04A"
NODATA_SUB = "#9AACC6"

ESPN_TEAM = "363"
SPORTSDB_TEAM = "133610"
SOCCER = "https://site.api.espn.com/apis/site/v2/sports/soccer/"
SCHEDULE = SOCCER + "all/teams/" + ESPN_TEAM + "/schedule"
PL_TABLE = "https://site.api.espn.com/apis/v2/sports/soccer/eng.1/standings"
FD_BASE = "https://api.football-data.org/v4"

MARK_X = 1
HEAD_X0 = 22
RIGHT = 63
CX = 32
HEAD_Y = 2
HERO_Y = 10
HERO_H = 16
FOOT_Y = 27

FONTH = {"10x16": 16, "10x16_bold": 16, "7x12": 12, "6x8": 8, "5x7": 7, "5x7b": 7, "4x5": 5}

MONTHS = {
    "01": "JAN", "02": "FEB", "03": "MAR", "04": "APR",
    "05": "MAY", "06": "JUN", "07": "JUL", "08": "AUG",
    "09": "SEP", "10": "OCT", "11": "NOV", "12": "DEC",
}

WEEKDAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]

# Standard UTC offsets for the six choices in the original app.
TZ_OFFSET = {
    "UK": 0, "US EASTERN": -5, "US CENTRAL": -6, "US MOUNTAIN": -7,
    "US PACIFIC": -8, "CENTRAL EUROPE": 1,
}

EUROPEAN_COMPS = [
    "uefa.champions", "uefa.europa", "uefa.europa.conf",
    "uefa.conference", "uefa.europa.conference", "uefa.super_cup",
]

# 5x5 star — the European-night badge, drawn next to the kickoff day
# instead of reaching for a new accent color.
STAR = [
    [0, 0, 1, 0, 0],
    [1, 1, 1, 1, 1],
    [0, 1, 1, 1, 0],
    [0, 1, 0, 1, 0],
    [1, 0, 0, 0, 1],
]

# Result -> [chip label, chip fill, chip text], from one table so the word
# and the color can never disagree. Text flips to black on the bright fills.
OUTCOME = {
    "W": ["WIN", WHITE, "black"],
    "D": ["DRAW", SKY, "black"],
    "L": ["LOSS", BLUE, WHITE],
}

FORM_COLOR = {"W": WHITE, "D": SKY, "L": BLUE}

# Common long club names, shortened to fit a 64px panel; anything unmapped
# still falls through fit_clip's hard-clip, so no name can overflow.
CLUB_SHORT = {
    "MANCHESTER UNITED": "MAN UTD",
    "MANCHESTER CITY": "MAN CITY",
    "TOTTENHAM HOTSPUR": "SPURS",
    "WEST HAM UNITED": "WEST HAM",
    "BRIGHTON AND HOVE ALBION": "BRIGHTON",
    "WOLVERHAMPTON WANDERERS": "WOLVES",
    "NOTTINGHAM FOREST": "FOREST",
    "CRYSTAL PALACE": "PALACE",
    "LEICESTER CITY": "LEICESTER",
    "SHEFFIELD UNITED": "SHEFF UTD",
    "WEST BROMWICH ALBION": "WEST BROM",
    "IPSWICH TOWN": "IPSWICH",
    "LEEDS UNITED": "LEEDS",
    "NEWCASTLE UNITED": "NEWCASTLE",
    "BRIGHTON & HOVE ALBION": "BRIGHTON",
    "PARIS SAINT-GERMAIN": "PSG",
    "AFC BOURNEMOUTH": "BOURNEMOUTH",
}

def fit_clip(c, text, fonts, maxw):
    """Pick the largest font in `fonts` that fits maxw; hard-clip if none do."""
    for f in fonts:
        if c.text_width(text, font = f) <= maxw:
            return text, f
    f = fonts[-1]
    for i in range(len(text) - 1):
        if c.text_width(text, font = f) <= maxw:
            break
        text = text[:-1]
    return text, f

def short_club(name):
    up = name.upper()
    return CLUB_SHORT.get(up, up)

def fmt_ymd(y, m, d):
    key = str(m) if m >= 10 else "0" + str(m)
    month = MONTHS.get(key, "???")
    return month + " " + str(d)

def fmt_hm12(h, m):
    ap = "AM" if h < 12 else "PM"
    h12 = h % 12
    if h12 == 0:
        h12 = 12
    mm = str(m) if m >= 10 else "0" + str(m)
    return "%d:%s%s" % (h12, mm, ap)

def iso_ymd(y, m, d):
    mm = str(m) if m >= 10 else "0" + str(m)
    dd = str(d) if d >= 10 else "0" + str(d)
    return "%d-%s-%s" % (y, mm, dd)

# Julian day number <-> Gregorian date, so a kickoff can be shifted by a
# timezone offset (and a countdown computed) with plain integer math —
# no date library is available in this sandbox, and there's no `while`
# (see apply_tz), so this has to stay a couple of `if`s, not a loop.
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

def apply_tz(y, m, d, h, mi, offset_hours):
    total_min = h * 60 + mi + offset_hours * 60
    day_shift = 0
    if total_min < 0:
        total_min += 24 * 60
        day_shift = -1
    elif total_min >= 24 * 60:
        total_min -= 24 * 60
        day_shift = 1
    if day_shift != 0:
        y, m, d = jdn_to_ymd(ymd_to_jdn(y, m, d) + day_shift)
    return y, m, d, total_min // 60, total_min % 60

def day_label(days, y, m, d):
    """TODAY, TMRW, a weekday within the week, or the date further out."""
    if days == 0:
        return "TODAY"
    if days == 1:
        return "TMRW"
    if days >= 2 and days <= 6:
        return WEEKDAYS[(ymd_to_jdn(y, m, d) + 1) % 7]  # JDN + 1 counts from Sunday
    return fmt_ymd(y, m, d)  # far out, or a past-due edge case — just show the date

def ordinal(n):
    if n % 100 >= 11 and n % 100 <= 13:
        return "TH"
    return {1: "ST", 2: "ND", 3: "RD"}.get(n % 10, "TH")

def outcome_key(score_for, score_against):
    if score_for > score_against:
        return "W"
    if score_for == score_against:
        return "D"
    return "L"

def season_str(now):
    # EPL season spans Aug-May; treat Jul+ as the start of the new season.
    y = now.year
    if now.month >= 7:
        return "%d-%d" % (y, y + 1)
    return "%d-%d" % (y - 1, y)

def mark(c):
    c.image("cfc.png", MARK_X, 0)

def chip_width(c, text, font):
    # text_width counts the glyph spacing after the last letter, so +3
    # reads as an even 2px pad on both sides.
    return c.text_width(text, font = font) + 3

def chip(c, text, x0, y0, h, font, fg, bg):
    """A filled label h px tall, its text centered, left edge at x0."""
    w = chip_width(c, text, font)
    c.rect(x0, y0, x0 + w - 1, y0 + h - 1, fill = bg)
    c.text(text, x0 + 2, y0 + (h - FONTH[font]) // 2, font = font, color = fg)

def versus(c, name):
    """Footer: "V" and the opponent, centered as one run."""
    name, nf = fit_clip(c, name, ["4x5"], 62 - 7)
    x = CX - (7 + c.text_width(name, font = nf)) // 2
    c.text("V", x, FOOT_Y, font = "4x5", color = GRAY)
    c.text(name, x + 7, FOOT_Y, font = nf, color = WHITE)

def state_card(c, page, title, sub, title_color, sub_color, bg):
    """Fallback card on the same grid: which page, what happened, what it means."""
    c.fill(bg)
    mark(c)
    c.text(page, RIGHT, HEAD_Y, font = "4x5", color = GRAY, align = "right")
    t, tf = fit_clip(c, title, ["6x8", "5x7", "4x5"], 62)
    c.text(t, CX, 13, font = tf, color = title_color, align = "center")
    s, sf = fit_clip(c, sub, ["4x5"], 62)
    c.text(s, CX, 24, font = sf, color = sub_color, align = "center")

def nodata(c, page, title, sub):
    state_card(c, page, title, sub, NODATA_TITLE, NODATA_SUB, NODATA_BG)

def empty_state(c, page, title, sub):
    state_card(c, page, title, sub, WHITE, GRAY, "black")

def mapping(value):
    return value if type(value) == "dict" else {}

def get_data(url, ttl = 300, params = {}, headers = {}):
    # Cache match and standings data for one five-minute panel refresh.
    resp = http.get(url, params = params, headers = headers, ttl_seconds = ttl)
    if resp["status_code"] == 200 and type(resp["json"]) == "dict":
        return resp["json"]
    return {}

def items(data, key):
    # None denotes a failed or unexpected response. [] is a valid empty feed.
    value = data.get(key)
    return value if type(value) == "list" else None

def integer(value):
    if type(value) == "dict":
        value = value.get("value") if value.get("value") != None else value.get("displayValue")
    s = str(value).strip()
    if s.endswith(".0"):
        s = s[:-2]
    digits = s[1:] if s.startswith("-") or s.startswith("+") else s
    return int(s) if digits.isdigit() else None

def date_parts(raw):
    # ESPN and football-data publish UTC. Some fixtures have a date only.
    raw = str(raw or "")
    if len(raw) < 10 or raw[4] != "-" or raw[7] != "-":
        return None
    y, m, d = integer(raw[:4]), integer(raw[5:7]), integer(raw[8:10])
    if y == None or y < 1900 or m == None or m < 1 or m > 12 or d == None or d < 1 or d > 31:
        return None
    if jdn_to_ymd(ymd_to_jdn(y, m, d)) != (y, m, d):
        return None
    h, mi = integer(raw[11:13]), integer(raw[14:16])
    timed = len(raw) >= 16 and h != None and 0 <= h and h < 24 and mi != None and 0 <= mi and mi < 60
    return (y, m, d, h if timed else 0, mi if timed else 0, timed)

def utc_minutes(y, m, d, h, mi):
    return ymd_to_jdn(y, m, d) * 1440 + h * 60 + mi

def first_sunday(y, m):
    return 1 + (-(ymd_to_jdn(y, m, 1) + 1)) % 7

def zone_offset(zone, y, m, d, h, mi):
    base = TZ_OFFSET.get(zone, 0)
    instant = utc_minutes(y, m, d, h, mi)
    if zone.startswith("US "):
        # US changes at 02:00 local on the second March / first November Sunday.
        start = utc_minutes(y, 3, first_sunday(y, 3) + 7, 2 - base, 0)
        end = utc_minutes(y, 11, first_sunday(y, 11), 1 - base, 0)
    else:
        # UK and Central Europe change at 01:00 UTC on the last March / October Sunday.
        start = utc_minutes(y, 3, 31 - (ymd_to_jdn(y, 3, 31) + 1) % 7, 1, 0)
        end = utc_minutes(y, 10, 31 - (ymd_to_jdn(y, 10, 31) + 1) % 7, 1, 0)
    return base + (1 if start <= instant and instant < end else 0)

def league_slug(event):
    league = mapping(event.get("league"))
    tag = str(league.get("slug") or league.get("abbreviation") or "").lower()
    if "." in tag and " " not in tag:
        return tag
    for link in event.get("links") or []:
        url = str(mapping(link).get("href") or "").split("?")[0]
        if "/league/" in url:
            slug = url.split("/league/")[-1].split("/")[0]
            if "." in slug:
                return slug
    season = mapping(event.get("season"))
    name = str(league.get("name") or season.get("name") or season.get("displayName") or "").lower()
    if "~l:700~" in (event.get("uid") or "") or name == "premier league" or name.endswith("english premier league"):
        return "eng.1"
    for text, slug in [
        ("conference league", "uefa.europa.conf"), ("europa league", "uefa.europa"),
        ("champions league", "uefa.champions"), ("uefa super cup", "uefa.super_cup"),
        ("fa cup", "eng.fa"), ("league cup", "eng.league_cup"),
        ("carabao cup", "eng.league_cup"), ("club world cup", "fifa.cwc"),
        ("community shield", "eng.charity"),
    ]:
        if text in name:
            return slug
    return ""

def read_games(events, default_league = ""):
    games = []
    for event in events or []:
        event = mapping(event)
        competitions = event.get("competitions") or []
        if not competitions:
            continue
        comp = mapping(competitions[0])
        che = None
        opp = None
        for side in comp.get("competitors") or []:
            side = mapping(side)
            team = mapping(side.get("team"))
            team_id = str(team.get("id") or side.get("id") or "")
            if team_id == ESPN_TEAM:
                che = side
            elif team_id:
                opp = side
        stamp = comp.get("date") or event.get("date")
        dt = date_parts(stamp)
        if che == None or opp == None or dt == None:
            continue
        status = mapping(comp.get("status") or event.get("status"))
        kind = mapping(status.get("type"))
        detail = str(kind.get("name") or "").upper()
        state = str(kind.get("state") or "").lower()
        if any([word in detail for word in ["POSTPON", "CANCEL", "ABANDON"]]):
            state = "off"
        elif kind.get("completed") == True:
            state = "post"
        opp_team = mapping(opp.get("team"))
        opponent = opp_team.get("shortDisplayName") or opp_team.get("displayName") or opp_team.get("name") or opp_team.get("abbreviation") or "TBD"
        if not dt[5] or comp.get("timeValid") == False or event.get("timeValid") == False or "TIME_TBD" in detail:
            dt = (dt[0], dt[1], dt[2], 0, 0, False)
        che_pens = integer(che.get("shootoutScore"))
        opp_pens = integer(opp.get("shootoutScore"))
        if che_pens == None:
            che_pens = integer(mapping(che.get("score")).get("shootoutScore"))
        if opp_pens == None:
            opp_pens = integer(mapping(opp.get("score")).get("shootoutScore"))
        games.append({
            "id": str(event.get("id") or comp.get("id") or stamp),
            "dt": dt, "when": utc_minutes(dt[0], dt[1], dt[2], dt[3], dt[4]),
            "state": state, "status": detail,
            "clock": str(status.get("displayClock") or kind.get("shortDetail") or ""),
            "opponent": short_club(str(opponent)), "league": league_slug(event) or default_league,
            "venue": "NEUTRAL" if comp.get("neutralSite") else ("HOME" if che.get("homeAway") == "home" else "AWAY"),
            "for": integer(che.get("score")), "against": integer(opp.get("score")),
            "pens_for": che_pens, "pens_against": opp_pens,
            "winner": che.get("winner"),
        })
    return games

def schedule(fixtures = False):
    params = {"fixture": "true"} if fixtures else {}
    return items(get_data(SCHEDULE, params = params), "events")

def live_clock(game):
    status = game["status"]
    if "HALFTIME" in status or "HALF_TIME" in status:
        return "HT"
    if "PENAL" in status or "SHOOTOUT" in status or status.endswith("_PEN"):
        return "PENS"
    if "SUSPEND" in status or "INTERRUPT" in status:
        return "PAUSE"
    clock = game["clock"].strip().replace("'", "").replace("’", "").replace(" ", "")
    if clock.replace("+", "").isdigit():
        return clock + "M"
    return {"STATUS_FIRST_HALF": "1H", "STATUS_SECOND_HALF": "2H", "STATUS_EXTRA_TIME": "ET"}.get(status, "")

def fixture_card(game, now, zone):
    y, m, d, h, mi, timed = game["dt"]
    if timed:
        y, m, d, h, mi = apply_tz(y, m, d, h, mi, zone_offset(zone, y, m, d, h, mi))
    now_offset = zone_offset(zone, now.year, now.month, now.day, now.hour, now.minute)
    ny, nm, nd, _, _ = apply_tz(now.year, now.month, now.day, now.hour, now.minute, now_offset)
    return {
        "opponent": game["opponent"], "venue": game["venue"],
        "european": game["league"] in EUROPEAN_COMPS,
        "day": day_label(ymd_to_jdn(y, m, d) - ymd_to_jdn(ny, nm, nd), y, m, d),
        "time": fmt_hm12(h, mi) if timed else "TIME TBD",
    }

def match(c, ctx):
    zone = ctx.inputs.get("timezone", "US MOUNTAIN")
    if zone not in TZ_OFFSET:
        zone = "US MOUNTAIN"
    upcoming = schedule(True)
    past = schedule()
    fixtures = read_games(upcoming)
    recent = read_games(past)
    now = ctx.now
    current = utc_minutes(now.year, now.month, now.day, now.hour, now.minute)
    # In the kickoff window a competition scoreboard also supplies the live clock.
    # A recent cup fixture can move from the fixture list into the results list mid-match.
    league = "eng.1"
    for game in fixtures + recent:
        if game["league"] and abs(game["when"] - current) <= 360:
            league = game["league"]
            break
    board_data = items(get_data(SOCCER + league + "/scoreboard"), "events")
    board = read_games(board_data, league)
    finished = {}
    for game in board + recent:
        if game["state"] in ["post", "off"]:
            finished[game["id"]] = True
    for game in board + recent + fixtures:
        if game["state"] == "in" and game["id"] not in finished and abs(game["when"] - current) <= 720:
            score = "--"
            if game["for"] != None and game["against"] != None:
                score = "%d-%d" % (game["for"], game["against"])
            draw_live(c, {"opponent": game["opponent"], "score": score, "minute": live_clock(game)})
            return
    best = None
    # If the full schedule is unavailable, a distant league fixture might be preceded by a cup tie.
    near_kickoff = [game for game in board if abs(game["when"] - current) <= 180]
    for game in fixtures + near_kickoff:
        if game["state"] != "pre" or game["id"] in finished:
            continue
        if game["dt"][5] and game["when"] < current - 180:
            continue
        if not game["dt"][5] and game["when"] // 1440 < current // 1440:
            continue
        if best == None or game["when"] < best["when"]:
            best = game
    if best != None:
        draw_next(c, fixture_card(best, now, zone))
    elif upcoming == None:
        nodata(c, "MATCH", "NO DATA", "TRY LATER")
    else:
        empty_state(c, "MATCH", "NO FIXTURE", "NOT YET SET")

def result_record(game):
    gf, ga = game["for"], game["against"]
    if gf == None or ga == None:
        return None
    outcome = outcome_key(gf, ga)
    stage = "FT"
    pf, pa = game["pens_for"], game["pens_against"]
    if pf != None and pa != None and pf != pa:
        stage, outcome = "PEN", outcome_key(pf, pa)
    elif "PENAL" in game["status"] or "SHOOTOUT" in game["status"] or game["status"].endswith("_PEN"):
        stage = "PEN"
        if game["winner"] != None:
            outcome = "W" if game["winner"] else "L"
    elif "EXTRA" in game["status"]:
        stage = "AET"
    dt = game["dt"]
    return {"opponent": game["opponent"], "score_for": gf, "score_against": ga,
            "date": fmt_ymd(dt[0], dt[1], dt[2]), "when": game["when"],
            "stage": stage, "outcome": outcome}

def fd_latest(apikey, now):
    # Use the authenticated roster to resolve Chelsea on this provider.
    headers = {"X-Auth-Token": apikey}
    teams = items(get_data(FD_BASE + "/competitions/PL/teams", ttl = 2592000, headers = headers), "teams")
    team_id = None
    for team in teams or []:
        if str(team.get("shortName") or team.get("name") or "").upper() in ["CHELSEA", "CHELSEA FC", "CHELSEA FOOTBALL CLUB"]:
            team_id = integer(team.get("id"))
            break
    if team_id == None:
        return None
    start = jdn_to_ymd(ymd_to_jdn(now.year, now.month, now.day) - 10)
    filters = {"status": "FINISHED", "dateFrom": iso_ymd(start[0], start[1], start[2]),
               "dateTo": iso_ymd(now.year, now.month, now.day)}
    matches = items(get_data(FD_BASE + "/teams/%d/matches" % team_id, params = filters, headers = headers), "matches")
    best = None
    for mt in matches or []:
        home, away = mapping(mt.get("homeTeam")), mapping(mt.get("awayTeam"))
        if team_id not in [integer(home.get("id")), integer(away.get("id"))] or mt.get("status") != "FINISHED":
            continue
        is_home = integer(home.get("id")) == team_id
        mine, theirs = ("home", "away") if is_home else ("away", "home")
        score = mapping(mt.get("score"))
        ft, pens = mapping(score.get("fullTime")), mapping(score.get("penalties"))
        dt = date_parts(mt.get("utcDate"))
        if dt == None:
            continue
        gf, ga = integer(ft.get(mine)), integer(ft.get(theirs))
        pf, pa = integer(pens.get(mine)), integer(pens.get(theirs))
        # In v4 fullTime includes the shootout goals. Remove them from the match score.
        if score.get("duration") == "PENALTY_SHOOTOUT" and pf != None and pa != None and gf != None and ga != None:
            gf, ga = gf - pf, ga - pa
        opponent = away if is_home else home
        record = result_record({
            "for": gf, "against": ga, "pens_for": pf, "pens_against": pa,
            "winner": None if not score.get("winner") else (score.get("winner") == ("HOME_TEAM" if is_home else "AWAY_TEAM")),
            "status": str(score.get("duration") or ""), "dt": dt,
            "when": utc_minutes(dt[0], dt[1], dt[2], dt[3], dt[4]),
            "opponent": short_club(opponent.get("shortName") or opponent.get("name") or "TBD"),
        })
        if record != None and (best == None or record["when"] > best["when"]):
            best = record
    return best

def fetch_last_result(now, apikey):
    events = schedule()
    best = fd_latest(apikey, now) if apikey else None
    pending = -1
    # A newer cup result can fall outside the optional provider's coverage.
    for game in read_games(events):
        if game["state"] == "post" and (best == None or game["when"] > best["when"]):
            record = result_record(game)
            if record != None:
                best = record
            else:
                pending = max(pending, game["when"])
    if pending >= 0 and (best == None or pending > best["when"]):
        return None, "pending"
    if best != None:
        return best, "ok"
    return None, "offline" if events == None else "empty"

def league_form(played):
    # Keep the five latest league matches in chronological order, including away games.
    count = min(5, played) if played != None else 5
    if count <= 0:
        return ""
    by_time = {}
    for game in read_games(schedule()):
        if game["state"] == "post" and game["league"] == "eng.1" and game["for"] != None and game["against"] != None:
            by_time[game["when"]] = outcome_key(game["for"], game["against"])
    return "".join([by_time[t] for t in sorted(by_time.keys())[-count:]])

def fetch_table_row(now):
    data = get_data(PL_TABLE)
    for group in data.get("children") or []:
        for row in mapping(group.get("standings")).get("entries") or []:
            if str(mapping(row.get("team")).get("id")) != ESPN_TEAM:
                continue
            stats = {}
            for stat in row.get("stats") or []:
                stats[stat.get("name")] = integer(stat.get("value") if stat.get("value") != None else stat.get("displayValue"))
            rank, pts, gd = stats.get("rank"), stats.get("points"), stats.get("pointDifferential")
            if rank != None and rank > 0 and pts != None and gd != None:
                return {"rank": rank, "points": pts, "goal_diff": gd, "form": league_form(stats.get("gamesPlayed"))}, "ok"
    # The original app's secondary table can be partial with the public SportsDB key.
    backup = get_data("https://www.thesportsdb.com/api/v1/json/123/lookuptable.php",
                      params = {"l": "4328", "s": season_str(now)})
    rows = items(backup, "table")
    for row in rows or []:
        if str(row.get("idTeam")) == SPORTSDB_TEAM:
            rank, pts, gd = integer(row.get("intRank")), integer(row.get("intPoints")), integer(row.get("intGoalDifference"))
            if rank != None and rank > 0 and pts != None and gd != None:
                return {"rank": rank, "points": pts, "goal_diff": gd, "form": str(row.get("strForm") or "").upper()}, "ok"
    if rows and len(rows) == 5 and sorted([integer(row.get("intRank")) or 0 for row in rows]) == [1, 2, 3, 4, 5]:
        return None, "limited"
    if data or backup:
        return None, "empty"
    return None, "offline"

def draw_live(c, m):
    c.fill("black")
    mark(c)
    # Header: the LIVE chip against the right edge, the minute fit before
    # it — stoppage time ("90+4M") drops its M to squeeze in.
    chip_x = RIGHT - chip_width(c, "LIVE", "4x5") + 1
    chip(c, "LIVE", chip_x, 0, 9, "4x5", WHITE, BLUE)
    minute = m["minute"]
    if c.text_width(minute, font = "4x5") > chip_x - 2 - HEAD_X0 and minute.endswith("M"):
        minute = minute[:-1]
    minute, _ = fit_clip(c, minute, ["4x5"], chip_x - 3 - HEAD_X0)
    c.text(minute, chip_x - 3, HEAD_Y, font = "4x5", color = SKY, align = "right")

    # Score is the hero, in white — the match isn't decided yet.
    score = m["score"]
    s, sf = fit_clip(c, score, ["10x16_bold", "6x8"], 62)
    c.text(s, CX, HERO_Y + (HERO_H - FONTH[sf]) // 2, font = sf, color = WHITE, align = "center")

    versus(c, m["opponent"])

def draw_next(c, fx):
    c.fill("black")
    mark(c)

    # Header: the kickoff day, with the star before it on European nights.
    dw = c.text_width(fx["day"], font = "4x5")
    c.text(fx["day"], RIGHT, HEAD_Y, font = "4x5", color = WHITE, align = "right")
    if fx["european"]:
        c.bitmap(STAR, RIGHT - dw - 6, HEAD_Y, color = SKY)

    # Hero: the opponent, as big as the name allows.
    name, nf = fit_clip(c, fx["opponent"], ["10x16", "7x12", "5x7", "4x5"], 62)
    c.text(name, CX, HERO_Y + (HERO_H - FONTH[nf]) // 2, font = nf, color = WHITE, align = "center")

    # Footer: HOME/AWAY left, kickoff time right.
    ha = fx["venue"]
    if ha == "NEUTRAL" and c.text_width(ha, font = "4x5") + c.text_width(fx["time"], font = "4x5") > 61:
        ha = "NEUT"
    c.text(ha, MARK_X, FOOT_Y, font = "4x5", color = WHITE if ha == "HOME" else GRAY)
    c.text(fx["time"], RIGHT, FOOT_Y, font = "4x5", color = SKY, align = "right")

def result(c, ctx):
    r, state = fetch_last_result(ctx.now, ctx.inputs.get("apikey", ""))
    if state == "pending":
        empty_state(c, "RESULT", "SCORE DUE", "CHECK BACK")
        return
    if state == "offline":
        nodata(c, "RESULT", "NO DATA", "TRY LATER")
        return
    if state == "empty":
        empty_state(c, "RESULT", "NO RESULT", "NOT YET")
        return

    c.fill("black")
    mark(c)
    header = r["stage"] + " " + r["date"]
    if c.text_width(header, font = "4x5") > RIGHT - HEAD_X0 + 1:
        stage = {"PEN": "PK", "AET": "ET"}.get(r["stage"], r["stage"])
        header = stage + " " + r["date"].replace(" ", "")
    c.text(header, RIGHT, HEAD_Y, font = "4x5", color = GRAY, align = "right")

    # Hero row, scorebug style: the outcome chip is placed first against
    # the right edge, then the score is fit and centered in what's left.
    label, bg, fg = OUTCOME[r["outcome"]]
    chip_x = RIGHT - chip_width(c, label, "5x7b") + 1
    chip(c, label, chip_x, HERO_Y + 2, 11, "5x7b", fg, bg)
    score = "%d-%d" % (r["score_for"], r["score_against"])
    s, sf = fit_clip(c, score, ["10x16_bold", "6x8"], chip_x - 3 - MARK_X)
    c.text(s, (MARK_X + chip_x - 3) // 2, HERO_Y + (HERO_H - FONTH[sf]) // 2,
           font = sf, color = WHITE, align = "center")

    versus(c, r["opponent"])

def table(c, ctx):
    row, state = fetch_table_row(ctx.now)
    if state == "offline":
        nodata(c, "TABLE", "NO DATA", "TRY LATER")
        return
    if state == "limited":
        nodata(c, "TABLE", "NO PL RANK", "TOP 5 ONLY")
        return
    if state == "empty":
        empty_state(c, "TABLE", "NO TABLE", "NOT YET SET")
        return

    c.fill("black")
    mark(c)
    c.text("PL TABLE", RIGHT, HEAD_Y, font = "4x5", color = GRAY, align = "right")

    # Hero, left zone (x1-31): league position as an ordinal, the suffix
    # set small against the top of the number.
    n = str(row["rank"])
    suffix = ordinal(row["rank"])
    nw = c.text_width(n, font = "10x16_bold")
    x = 16 - (nw + 1 + c.text_width(suffix, font = "4x5")) // 2
    c.text(n, x, HERO_Y, font = "10x16_bold", color = WHITE)
    c.text(suffix, x + nw + 1, HERO_Y, font = "4x5", color = WHITE)

    # Right zone (x35-63): points, then goal difference.
    pts = str(row["points"])
    room = RIGHT - 35 - c.text_width("PTS", font = "4x5")
    pts, pf = fit_clip(c, pts, ["6x8", "4x5", "3x4"], room)
    c.text(pts, 35, HERO_Y + 1, font = pf, color = WHITE)
    c.text("PTS", RIGHT, HERO_Y + 4, font = "4x5", color = GRAY, align = "right")
    gd = row["goal_diff"]
    gd_str = "+%d" % gd if gd > 0 else str(gd)
    c.text("GD", 35, HERO_Y + 11, font = "4x5", color = GRAY)
    c.text(gd_str, 35 + c.text_width("GD", font = "4x5") + 3, HERO_Y + 11, font = "4x5", color = WHITE)

    # Footer: last five results as W/D/L letters, most recent on the right.
    form = row["form"]
    if len(form) > 5:
        form = form[len(form) - 5:]
    if form:
        c.text("FORM", MARK_X, FOOT_Y, font = "4x5", color = GRAY)
        for i in range(len(form)):
            c.text(form[i], RIGHT - (len(form) - 1 - i) * 8, FOOT_Y, font = "4x5",
                   color = FORM_COLOR.get(form[i], GRAY), align = "right")
