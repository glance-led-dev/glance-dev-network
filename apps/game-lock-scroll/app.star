# Game Lock Scroll - the whole NFL week on one scrolling strip.
#
# A 384x32 scroll companion to Game Lock. The strip is a sequence of
# 64px segments (six per page, three pages): a title segment, then one
# segment per game - real team logos, and for each game the kickoff in
# the panel's timezone before it starts, the score and clock while it
# is live, and the final score once it ends.
#
# Which games: while any game is live, the strip carries the live
# games only. When nothing is live it carries the full slate - finals
# and upcoming kickoffs in start order. Data is ESPN's public
# scoreboard feed (no key), the same feed Game Lock uses; every page
# makes the same cached request (45s), so one render fetches once and
# the pages agree.
#
# Team logos are bundled PNG assets (ESPN scoreboard art, 22x16). The
# runtime returns http.get bodies as text, so logos cannot be fetched
# at render time; they ship with the app.
#
# DEMO screens use embedded sample data and never touch the network.
SB_URL = "https://site.api.espn.com/apis/site/v2/sports/football/nfl/scoreboard"
TTL = 45

TEAMS = ["ARI", "ATL", "BAL", "BUF", "CAR", "CHI", "CIN", "CLE", "DAL", "DEN",
         "DET", "GB", "HOU", "IND", "JAX", "KC", "LAC", "LAR", "LV", "MIA",
         "MIN", "NE", "NO", "NYG", "NYJ", "PHI", "PIT", "SEA", "SF", "TB",
         "TEN", "WSH"]


LOGOS_BIG = {
    "ARI": "assets/logos-big/ari.png", "ATL": "assets/logos-big/atl.png",
    "BAL": "assets/logos-big/bal.png", "BUF": "assets/logos-big/buf.png",
    "CAR": "assets/logos-big/car.png", "CHI": "assets/logos-big/chi.png",
    "CIN": "assets/logos-big/cin.png", "CLE": "assets/logos-big/cle.png",
    "DAL": "assets/logos-big/dal.png", "DEN": "assets/logos-big/den.png",
    "DET": "assets/logos-big/det.png", "GB": "assets/logos-big/gb.png",
    "HOU": "assets/logos-big/hou.png", "IND": "assets/logos-big/ind.png",
    "JAX": "assets/logos-big/jax.png", "KC": "assets/logos-big/kc.png",
    "LAC": "assets/logos-big/lac.png", "LAR": "assets/logos-big/lar.png",
    "LV": "assets/logos-big/lv.png", "MIA": "assets/logos-big/mia.png",
    "MIN": "assets/logos-big/min.png", "NE": "assets/logos-big/ne.png",
    "NO": "assets/logos-big/no.png", "NYG": "assets/logos-big/nyg.png",
    "NYJ": "assets/logos-big/nyj.png", "PHI": "assets/logos-big/phi.png",
    "PIT": "assets/logos-big/pit.png", "SEA": "assets/logos-big/sea.png",
    "SF": "assets/logos-big/sf.png", "TB": "assets/logos-big/tb.png",
    "TEN": "assets/logos-big/ten.png", "WSH": "assets/logos-big/wsh.png",
}

WHITE = "#FFFFFF"
DIM = "#7A7A7A"
FAINT = "#3A3A3A"
GOLD = "#FFC72C"
RED = "#FF4040"

# Layout (64x32). Team rows are 6x8 at y=2 (away) and y=13 (home); the
# score ends at x=38, the possession dot sits at x=40-42, and the status
# block lives right of the divider at x=43; bottom line is 4x5 y=25.
ABBR_X = 2
SCORE_R = 39
DOT_X = 40
DIV_X = 43
STAT_X = 45
RIGHT = 63
BOT_Y = 25
BOT_W = 62
SAFE = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:/-+#()"
ZONES = {
    "ET": [-5, "EST", "EDT"],
    "CT": [-6, "CST", "CDT"],
    "MT": [-7, "MST", "MDT"],
    "PT": [-8, "PST", "PDT"],
    "AKT": [-9, "AKST", "AKDT"],
    "HT": [-10, "HST", "HST"],
}
DAY_NAMES = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
def clean(v, n = 40):
    if type(v) != "string":
        return ""
    s = v.replace("&", " AND ")
    s = "".join([ch if ch in SAFE else " " for ch in s[:80].upper().elems()])
    return " ".join(s.split())[:n]
def as_list(x):
    return x if type(x) == "list" else []
def hexval(two):
    if len(two) != 2 or two[0] not in HEX or two[1] not in HEX:
        return -1
    return HEX[two[0]] * 16 + HEX[two[1]]
def hex2(n):
    d = "0123456789ABCDEF"
    return d[n // 16] + d[n % 16]
def team_color(hexs):
    # ESPN colours arrive as 6 hex digits, no '#'. Lift very dark colours so
    # the abbreviation still reads on a black LED panel.
    h = str(hexs).replace("#", "").lower()
    if len(h) != 6:
        return "#8A94A6"
    v = [hexval(h[0:2]), hexval(h[2:4]), hexval(h[4:6])]
    if v[0] < 0 or v[1] < 0 or v[2] < 0:
        return "#8A94A6"
    mx = max(v[0], v[1], v[2])
    if mx < 90:
        k = 90 - mx
        v = [min(255, x + k) for x in v]
    return "#" + hex2(v[0]) + hex2(v[1]) + hex2(v[2])

HEX = {"0": 0, "1": 1, "2": 2, "3": 3, "4": 4, "5": 5, "6": 6, "7": 7,
       "8": 8, "9": 9, "a": 10, "b": 11, "c": 12, "d": 13, "e": 14, "f": 15}
HEX = {"0": 0, "1": 1, "2": 2, "3": 3, "4": 4, "5": 5, "6": 6, "7": 7, "8": 8, "9": 9, "a": 10, "b": 11, "c": 12, "d": 13, "e": 14, "f": 15}
def load_env(ctx):
    screen = clean(ctx.inputs.get("screen", "LIVE"), 10).upper()
    if screen != "DEMO":
        screen = "LIVE"
    tz = clean(ctx.inputs.get("tz", "ET"), 4).upper()
    if tz not in ZONES:
        tz = "ET"
    return {"screen": screen, "demo": screen != "LIVE", "tz": tz}
def fetch_json(url, ttl = TTL):
    resp = http.get(url, ttl_seconds = ttl)
    if type(resp) != "dict":
        return None
    if resp["status_code"] != 200:
        return None
    j = resp["json"]
    if type(j) != "dict":
        return None
    return j
def fetch_board(url, ttl):
    # Parse one scoreboard payload into {"events", "week", "stype"}.
    j = fetch_json(url, ttl)
    if j == None:
        return None
    raw = j.get("events")
    if type(raw) != "list":
        return None
    week = 0
    wk = j.get("week")
    if type(wk) == "dict" and type(wk.get("number")) == "int":
        week = wk["number"]
    stype = 0
    sea = j.get("season")
    if type(sea) == "dict" and type(sea.get("type")) == "int":
        stype = sea["type"]
    events = []
    for e in raw:
        ev = norm_event(e, week, stype)
        if ev != None:
            events.append(ev)
    return {"events": events, "week": week, "stype": stype}
def norm_event(e, week, stype = 0):
    if type(e) != "dict":
        return None
    es = e.get("season")
    if type(es) == "dict" and type(es.get("type")) == "int":
        stype = es["type"]
    ew = e.get("week")
    if type(ew) == "dict" and type(ew.get("number")) == "int":
        week = ew["number"]
    comps = e.get("competitions")
    if type(comps) != "list" or len(comps) == 0:
        return None
    comp = comps[0]
    if type(comp) != "dict":
        return None
    status = comp.get("status")
    if type(status) != "dict" or type(status.get("type")) != "dict":
        status = e.get("status")
    if type(status) != "dict":
        return None
    # The status type dict gets its own name: this function also
    # carries the season type in `stype`, and rebinding it here once
    # silently turned every event's "stype" into the status dict -
    # which left the playoff next-opponent lookup comparing a dict
    # to 3 and never running.
    sty = status.get("type")
    if type(sty) != "dict":
        return None
    state = str(sty.get("state") or "")
    if state not in ["pre", "in", "post"]:
        return None
    sides = {}
    for cp in as_list(comp.get("competitors")):
        side = norm_side(cp)
        if side == None:
            continue
        ha = str(cp.get("homeAway") or "")
        if ha == "away" and "away" not in sides:
            sides["away"] = side
        elif ha == "home" and "home" not in sides:
            sides["home"] = side
        elif "home" not in sides:
            sides["home"] = side
        elif "away" not in sides:
            sides["away"] = side
    if "home" not in sides or "away" not in sides:
        return None
    period = status.get("period")
    if type(period) != "int":
        period = 0
    sit = ""
    poss = ""
    to = None
    s = comp.get("situation")
    if type(s) == "dict":
        sit = clean(str(s.get("downDistanceText") or ""), 40)
        pid = str(s.get("possession") or "")
        if pid != "":
            for k in ["away", "home"]:
                if sides[k]["id"] == pid:
                    poss = sides[k]["abbr"]
        # Timeouts remaining ride the same situation object during live
        # games (verified against ESPN's live payloads); pre and post
        # payloads carry no situation, so the pips simply never draw.
        ht = s.get("homeTimeouts")
        at = s.get("awayTimeouts")
        if type(ht) == "int" and type(at) == "int":
            to = {"home": ht, "away": at}
    detail = clean(str(sty.get("detail") or ""), 40)
    short = clean(str(sty.get("shortDetail") or ""), 40)
    return {
        "id": str(e.get("id") or ""),
        "date": str(e.get("date") or ""),
        "state": state,
        "stype": stype,
        "period": period,
        "clock": str(status.get("displayClock") or ""),
        "detail": detail if detail != "" else short,
        "halftime": "HALF" in detail.upper() or "HALF" in short.upper(),
        "week": week,
        "away": sides["away"],
        "home": sides["home"],
        "sit": sit,
        "poss": poss,
        "to": to,
    }
def norm_side(cp):
    if type(cp) != "dict":
        return None
    t = cp.get("team")
    if type(t) != "dict":
        return None
    abbr = clean(str(t.get("abbreviation") or ""), 4).upper()
    if abbr == "":
        return None
    record = ""
    recs = cp.get("records")
    if type(recs) == "list" and len(recs) > 0 and type(recs[0]) == "dict":
        record = clean(str(recs[0].get("summary") or ""), 10)
    return {
        "abbr": abbr,
        "id": str(t.get("id") or ""),
        "score": str(cp.get("score") if cp.get("score") != None else ""),
        "color": str(t.get("color") or ""),
        "record": record,
        "winner": str(cp.get("winner")).lower() == "true",
    }
def pint(s):
    return int(s) if str(s).isdigit() else 0

# ================================================================ local kickoff time
def parse_utc(s):
    # "2027-01-05T01:15:00Z" -> [year, month, day, hour, minute], or
    # None when the string is not that shape. ESPN dates are UTC.
    if type(s) != "string" or len(s) < 16:
        return None
    if s[4] != "-" or s[7] != "-" or s[10] != "T" or s[13] != ":":
        return None
    digs = s[0:4] + s[5:7] + s[8:10] + s[11:13] + s[14:16]
    for ch in digs.elems():
        if ch not in "0123456789":
            return None
    return [int(s[0:4]), int(s[5:7]), int(s[8:10]), int(s[11:13]), int(s[14:16])]
def days_from_civil(y, m, d):
    # Days since 1970-01-01 (Howard Hinnant's algorithm, public
    # domain). Pure integer math - the runtime has no date library.
    yy = y - 1 if m <= 2 else y
    era = yy // 400 if yy >= 0 else (yy - 399) // 400
    yoe = yy - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468
def civil_from_days(z):
    # Inverse of days_from_civil: [year, month, day].
    zz = z + 719468
    era = zz // 146097 if zz >= 0 else (zz - 146096) // 146097
    doe = zz - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    if m <= 2:
        y = y + 1
    return [y, m, d]
def nth_sunday(y, m, n):
    # Day-of-month of the n-th Sunday (US DST rule anchor).
    wd = (days_from_civil(y, m, 1) + 4) % 7  # 0 = Sunday
    return 1 + ((7 - wd) % 7) + (n - 1) * 7
def is_dst(y, m, d, tz):
    # US daylight time: second Sunday of March to first Sunday of
    # November, judged by local date. Kickoffs are afternoon and
    # evening games, so the 2 AM transition hour itself never
    # changes a displayed kickoff.
    if tz == "HT":
        return False
    cur = days_from_civil(y, m, d)
    start = days_from_civil(y, 3, nth_sunday(y, 3, 2))
    end = days_from_civil(y, 11, nth_sunday(y, 11, 1))
    return cur >= start and cur < end
def local_detail(ev, env):
    # The kickoff line for a pre-game in the panel's timezone:
    # "MON 5:15 PM PST", built from the event's UTC date. Falls back
    # to the feed's own detail string (Eastern, as published) when
    # the date is missing or unparseable, so a feed change can never
    # blank the line.
    p = parse_utc(ev.get("date", ""))
    z = ZONES.get(env.get("tz", "ET"))
    if p == None or z == None:
        return ev["detail"]
    mins = days_from_civil(p[0], p[1], p[2]) * 1440 + p[3] * 60 + p[4]
    loc = mins + z[0] * 60
    ymd = civil_from_days(loc // 1440)
    dst = is_dst(ymd[0], ymd[1], ymd[2], env.get("tz", "ET"))
    if dst:
        loc = mins + (z[0] + 1) * 60
        ymd = civil_from_days(loc // 1440)
    lmins = loc % 1440
    hh = lmins // 60
    mm = lmins % 60
    ampm = "AM" if hh < 12 else "PM"
    h12 = hh % 12
    if h12 == 0:
        h12 = 12
    mstr = str(mm)
    if len(mstr) == 1:
        mstr = "0" + mstr
    day = DAY_NAMES[(loc // 1440 + 4) % 7]
    zone = z[2] if dst else z[1]
    return day + " " + str(h12) + ":" + mstr + " " + ampm + " " + zone

# ================================================================ next game
def time_parts(detail):
    # (time, ampm) out of a status detail like "MON, JANUARY 4TH AT
    # 8:15 PM EST" -> ("8:15", "PM"). Same token scan kickoff_line
    # does; kept separate so kickoff_line itself stays untouched.
    toks = detail.split(" ")
    for i in range(len(toks)):
        if ":" in toks[i]:
            ampm = toks[i + 1] if i + 1 < len(toks) else ""
            return toks[i], ampm
    return "", ""
def day_abbr(detail):
    toks = detail.split(" ")
    if len(toks) == 0:
        return ""
    d = toks[0].replace(",", "")
    return d[:3]

# ================================================================ demo data
# ESPN-shaped, in norm_event's own shape: one live game, two finals,
# four upcoming - so the DEMO screens show every segment kind.

def _side(abbr, score, color, record, winner):
    return {"abbr": abbr, "id": "", "score": score, "color": color,
            "record": record, "winner": winner}

def _ev(id, date, state, period, clock, detail, away, home):
    return {"id": id, "date": date, "state": state, "stype": 2,
            "period": period, "clock": clock, "detail": detail,
            "halftime": False, "week": 17, "away": away, "home": home,
            "sit": "", "poss": "", "to": None}

DEMO_EVENTS = [
    _ev("d1", "2027-01-03T18:00Z", "post", 4, "0:00", "Final",
        _side("DET", "31", "0076B6", "11-5", True), _side("MIN", "28", "4F2683", "9-7", False)),
    _ev("d2", "2027-01-03T21:25Z", "post", 4, "0:00", "Final",
        _side("GB", "24", "175B2F", "8-7", True), _side("CHI", "17", "0B162A", "7-8", False)),
    _ev("d3", "2027-01-04T01:20Z", "post", 4, "0:00", "Final",
        _side("KC", "20", "E31837", "10-6", False), _side("BUF", "27", "00338D", "13-2", True)),
    _ev("d4", "2027-01-05T01:15Z", "pre", 0, "", "Mon, January 4th at 8:15 PM EST",
        _side("HOU", "", "002244", "6-9", False), _side("GB", "", "175B2F", "8-7", False)),
    _ev("d5", "2027-01-03T18:00Z", "pre", 0, "", "Sun, January 3rd at 1:00 PM EST",
        _side("SEA", "", "002244", "10-5", False), _side("CAR", "", "0085CA", "8-7", False)),
    _ev("d6", "2027-01-03T21:25Z", "pre", 0, "", "Sun, January 3rd at 4:25 PM EST",
        _side("PHI", "", "004C54", "11-4", False), _side("SF", "", "AA0000", "10-5", False)),
    _ev("d7", "2027-01-01T01:15Z", "pre", 0, "", "Thu, December 31st at 8:15 PM EST",
        _side("BAL", "", "241773", "10-5", False), _side("CIN", "", "FB4F14", "5-9-1", False)),
]

def load_board(env):
    if env["demo"]:
        return {"events": DEMO_EVENTS, "week": 17, "stype": 2}
    return fetch_board(SB_URL, TTL)

# ================================================================ selection

def pick_games(board):
    # The strip's rule: live games only while any game is on; the
    # full slate (finals and kickoffs, in the feed's start order)
    # when nothing is live.
    live = []
    for ev in board["events"]:
        if ev["state"] == "in":
            live.append(ev)
    if len(live) > 0:
        return live, True
    return board["events"], False

# ================================================================ segments

SEG_W = 64

def seg_kickoff(ev, env):
    # "MON 5:15 PM" for a segment: the local_detail line minus its
    # zone (the title segment carries the zone for the whole strip).
    full = local_detail(ev, env)
    toks = full.split(" ")
    zones = []
    for z in ZONES.values():
        zones.append(z[1])
        zones.append(z[2])
    if len(toks) >= 4 and toks[len(toks) - 1] in zones:
        return " ".join(toks[:len(toks) - 1])
    day = day_abbr(ev["detail"])
    tm, ampm = time_parts(ev["detail"])
    if tm != "":
        s = tm + " " + ampm
        return (day + " " + s) if day != "" else s
    return full

def strip_zone(env, games):
    # The zone abbreviation actually in force, read off the first
    # upcoming game's converted kickoff (so PDT/PST is always the
    # one the kickoffs beside it are using).
    for ev in games:
        if ev["state"] == "pre":
            toks = local_detail(ev, env).split(" ")
            return toks[len(toks) - 1]
    return ZONES[env["tz"]][1]

def draw_seg_title(c, env, board, live_mode, games, x):
    wk = ""
    if board["week"] > 0:
        wk = "WEEK " + str(board["week"])
    c.text("GAME LOCK", x + 32, 2, font = "6x8", color = WHITE, align = "center")
    c.text("SCROLL", x + 32, 12, font = "5x7", color = GOLD, align = "center")
    if live_mode:
        line = "LIVE"
        if wk != "":
            line = "LIVE - " + wk
    elif wk != "":
        line = wk + " - " + strip_zone(env, games)
    else:
        line = "NFL - " + strip_zone(env, games)
    c.text(line, x + 32, 23, font = "4x5", color = DIM, align = "center")

def draw_seg_game(c, ev, env, x):
    a = ev["away"]
    h = ev["home"]
    if a["abbr"] in LOGOS_BIG and h["abbr"] in LOGOS_BIG:
        c.image(LOGOS_BIG[a["abbr"]], x + 1, 0)
        c.image(LOGOS_BIG[h["abbr"]], x + 41, 0)
    if ev["state"] == "pre":
        c.text("VS", x + 32, 5, font = "4x5", color = DIM, align = "center")
        c.text(a["abbr"], x + 12, 18, font = "5x7", color = team_color(a["color"]), align = "center")
        c.text(h["abbr"], x + 52, 18, font = "5x7", color = team_color(h["color"]), align = "center")
        c.text(seg_kickoff(ev, env), x + 32, 27, font = "4x5", color = GOLD, align = "center")
    else:
        post = ev["state"] == "post"
        a_dim = post and h["winner"] and not a["winner"]
        h_dim = post and a["winner"] and not h["winner"]
        c.text(a["abbr"] + " " + a["score"], x + 2, 19, font = "4x5",
               color = DIM if a_dim else WHITE)
        c.text(h["score"] + " " + h["abbr"], x + 62, 19, font = "4x5",
               color = DIM if h_dim else WHITE, align = "right")
        if post:
            line = "FINAL OT" if ev["period"] > 4 else "FINAL"
            c.text(line, x + 32, 27, font = "4x5", color = DIM, align = "center")
        else:
            if ev["halftime"]:
                line = "HALF"
            elif ev["period"] > 4:
                line = "OT " + ev["clock"]
            elif ev["period"] > 0:
                line = "Q" + str(ev["period"]) + " " + ev["clock"]
            else:
                line = ev["detail"]
            c.text(line, x + 32, 27, font = "4x5", color = GOLD, align = "center")
            if ev["poss"] == a["abbr"]:
                c.rect(x + 2, 17, x + 4, 18, fill = WHITE)
            if ev["poss"] == h["abbr"]:
                c.rect(x + 59, 17, x + 61, 18, fill = WHITE)
    # dotted seam between segments
    for yy in range(2, 30, 4):
        c.rect(x + 63, yy, x + 63, yy, fill = FAINT)

def draw_notice(c, env, line1, line2):
    c.text("GAME LOCK SCROLL", 192, 4, font = "6x8", color = WHITE, align = "center")
    c.text(line1, 192, 16, font = "5x7", color = GOLD, align = "center")
    if line2 != "":
        c.text(line2, 192, 25, font = "4x5", color = DIM, align = "center")
    if env["demo"]:
        c.text("DEMO", 383, 27, font = "3x4", color = FAINT, align = "right")

def render_strip(c, ctx, page):
    env = load_env(ctx)
    c.fill("black")
    board = load_board(env)
    if board == None:
        draw_notice(c, env, "SCORES FEED DOWN", "RETRYING ON THE NEXT REFRESH")
        return
    games, live_mode = pick_games(board)
    if len(games) == 0:
        draw_notice(c, env, "NO GAMES THIS WEEK", "")
        return
    segs = ["TITLE"]
    for ev in games:
        segs.append(ev)
    n = len(segs)
    for i in range(6):
        seg = segs[(page * 6 + i) % n]
        x = i * SEG_W
        if seg == "TITLE":
            draw_seg_title(c, env, board, live_mode, games, x)
        else:
            draw_seg_game(c, seg, env, x)
    if env["demo"]:
        c.text("DEMO", 383, 27, font = "3x4", color = FAINT, align = "right")

def p1(c, ctx):
    render_strip(c, ctx, 0)

def p2(c, ctx):
    render_strip(c, ctx, 1)

def p3(c, ctx):
    render_strip(c, ctx, 2)
