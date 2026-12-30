# NFL Drive Tracker
#
# DESIGN. Scores on the left; the drive on the right. The hero is the number of
# yards to the end zone, and the strip below it is a football field drawn at
# exactly ONE PIXEL PER YARD, so the picture and the number always agree.
# The away team's end zone is on the left, the home team's on the right. The
# offense always moves toward the opponent's end zone.
#
# Safe zone: everything sits in x 10-181.

FEED = "https://site.api.espn.com/apis/site/v2/sports/football/nfl/scoreboard"
TTL = 60          # same as `refresh` in manifest.yaml
PAGES = 3

LEFT = 10
SCORE_R = 69      # right edge of the score column
RX = 76           # left edge of the drive zone / away end zone
RR = 181          # right edge of the drive zone / home end zone
GOAL_L = 79       # away goal line; the field is x 79..179 = 100 yards
FIELD_T = 20
FIELD_B = 30

GRAY = "#8A93A8"
AMBER = "#FFB020"
RED = "#FF4038"
YELLOW = "#FFE000"
TURF = "#04380F"
BALL = "#D9803C"

TEAMS = {
    "ARIZONA CARDINALS": "ARI",
    "ATLANTA FALCONS": "ATL",
    "BALTIMORE RAVENS": "BAL",
    "BUFFALO BILLS": "BUF",
    "CAROLINA PANTHERS": "CAR",
    "CHICAGO BEARS": "CHI",
    "CINCINNATI BENGALS": "CIN",
    "CLEVELAND BROWNS": "CLE",
    "DALLAS COWBOYS": "DAL",
    "DENVER BRONCOS": "DEN",
    "DETROIT LIONS": "DET",
    "GREEN BAY PACKERS": "GB",
    "HOUSTON TEXANS": "HOU",
    "INDIANAPOLIS COLTS": "IND",
    "JACKSONVILLE JAGUARS": "JAX",
    "KANSAS CITY CHIEFS": "KC",
    "LAS VEGAS RAIDERS": "LV",
    "LOS ANGELES CHARGERS": "LAC",
    "LOS ANGELES RAMS": "LAR",
    "MIAMI DOLPHINS": "MIA",
    "MINNESOTA VIKINGS": "MIN",
    "NEW ENGLAND PATRIOTS": "NE",
    "NEW ORLEANS SAINTS": "NO",
    "NEW YORK GIANTS": "NYG",
    "NEW YORK JETS": "NYJ",
    "PHILADELPHIA EAGLES": "PHI",
    "PITTSBURGH STEELERS": "PIT",
    "SAN FRANCISCO 49ERS": "SF",
    "SEATTLE SEAHAWKS": "SEA",
    "TAMPA BAY BUCCANEERS": "TB",
    "TENNESSEE TITANS": "TEN",
    "WASHINGTON COMMANDERS": "WSH",
}

UTC_OFFSET = {"ET": -5, "CT": -6, "MT": -7, "PT": -8}
DAYS = ["THU", "FRI", "SAT", "SUN", "MON", "TUE", "WED"]   # 1970-01-01 = THU
PLAYOFFS = {1: "WILD CARD", 2: "DIVISIONAL", 3: "CONFERENCE", 5: "SUPER BOWL"}

# ---------- safe access: a raised error would blank the panel ----------

def obj(v):
    return v if type(v) == "dict" else {}

def arr(v):
    return v if type(v) == "list" else []

def digits(v):
    s = str(v)
    return int(s) if s and s.isdigit() else None

def num(v):
    if type(v) == "int":
        return v
    if type(v) == "float":
        return int(v)
    return digits(v) if type(v) == "string" else None

def up(v, n):
    return v.upper().strip()[:n] if type(v) == "string" else ""

def clip(c, s, font, maxw):
    for n in range(len(s), 0, -1):
        if c.text_width(s[:n], font) <= maxw:
            return s[:n]
    return ""

def fit(c, s, x, y, fonts, color, maxw):
    # Largest font that fits, then a hard clip.
    for f in fonts:
        if c.text_width(s, f) <= maxw:
            c.text(s, x, y, font = f, color = color)
            return
    f = fonts[-1]
    c.text(clip(c, s, f, maxw), x, y, font = f, color = color)

def right(c, s, r, y, font, color):
    c.text(s, r - c.text_width(s, font) + 1, y, font = font, color = color)

# ---------- team colors: many NFL primaries are too dark for LEDs ----------

def rgb(h):
    h = h.lower() if type(h) == "string" else ""
    if len(h) != 6 or [x for x in h.elems() if x not in "0123456789abcdef"]:
        return None
    return [int(h[i:i + 2], 16) for i in (0, 2, 4)]

def team_color(t):
    for key in ["color", "alternateColor"]:
        v = rgb(t.get(key))
        if v and max(v) >= 150:
            return "#" + t[key]
    v = rgb(t.get("color"))
    if v and max(v) >= 40:
        # Same hue, lifted until its strongest channel is bright.
        k = 200.0 / max(v)
        return "#" + "".join([("0" + "%x" % int(x * k))[-2:] for x in v])
    return "#B0B7C3"

# ---------- time ----------

def days(y, m, d):
    y = y - 1 if m <= 2 else y
    era = y // 400
    yoe = y - era * 400
    doy = (153 * (m + (-3 if m > 2 else 9)) + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468

def nth_sunday(y, m, n):
    first = days(y, m, 1)
    return first + (3 - first % 7) % 7 + 7 * (n - 1)

def kickoff(iso, zone):
    # "2026-12-27T21:25Z" -> [minutes since epoch UTC, "SUN", "3:25 PM"]
    if type(iso) != "string" or len(iso) < 16:
        return None
    p = [digits(iso[a:b]) for a, b in [(0, 4), (5, 7), (8, 10), (11, 13), (14, 16)]]
    if None in p:
        return None
    utc = days(p[0], p[1], p[2]) * 1440 + p[3] * 60 + p[4]
    std = UTC_OFFSET.get(zone, -6)
    begin = nth_sunday(p[0], 3, 2) * 1440 + (2 - std) * 60
    end = nth_sunday(p[0], 11, 1) * 1440 + (1 - std) * 60
    local = utc + (std + (1 if utc >= begin and utc < end else 0)) * 60
    h = (local // 60) % 24
    mm = local % 60
    clock = str((h + 11) % 12 + 1) + ":" + ("0" if mm < 10 else "") + str(mm)
    return [utc, DAYS[(local // 1440) % 7], clock + (" PM" if h >= 12 else " AM")]

# ---------- feed ----------

def side(t):
    team = obj(t.get("team"))
    rec = arr(t.get("records"))
    n = num(t.get("score"))
    return {
        "id": str(team.get("id") or t.get("id") or ""),
        "abbr": up(team.get("abbreviation"), 3) or "TBD",
        "color": team_color(team),
        "score": n if n != None else 0,
        "record": up(obj(rec[0]).get("summary"), 7) if rec else "",
    }

def yards_to_go(sit, offense, defense):
    # possessionText is "KC 35" (that side's 35) or "50". Working from the text
    # avoids guessing which goal line the raw yardLine counts from.
    parts = up(sit.get("possessionText"), 8).split()
    n = digits(parts[-1]) if parts else None
    if n == None or n < 0 or n > 50:
        return None
    if n == 50:
        return 50
    if len(parts) < 2:
        return None
    if parts[0] == offense["abbr"]:
        return 100 - n
    if parts[0] == defense["abbr"]:
        return n
    return None

def parse(ev, zone):
    ev = obj(ev)
    comps = arr(ev.get("competitions"))
    comp = obj(comps[0]) if comps else {}
    home, away = None, None
    for t in arr(comp.get("competitors")):
        t = obj(t)
        if t.get("homeAway") == "home":
            home = side(t)
        elif t.get("homeAway") == "away":
            away = side(t)
    if home == None or away == None:
        return None
    status = obj(comp.get("status") or ev.get("status"))
    kind = obj(status.get("type"))
    sit = obj(comp.get("situation"))
    poss = str(sit.get("possession") or "")
    off = away if poss and poss == away["id"] else (home if poss and poss == home["id"] else None)
    ytg = yards_to_go(sit, off, home if off == away else away) if off else None
    week = num(obj(ev.get("week")).get("number"))
    post = num(obj(ev.get("season")).get("type")) == 3
    return {
        "home": home,
        "away": away,
        "state": kind.get("state") or "pre",
        "name": kind.get("name") or "",
        "detail": up(kind.get("shortDetail"), 16),
        "period": num(status.get("period")) or 0,
        "clock": up(status.get("displayClock"), 5),
        "off": off["id"] if off else "",
        "down": up(sit.get("shortDownDistanceText"), 11),
        "togo": num(sit.get("distance")),
        "ytg": ytg,
        "when": kickoff(ev.get("date"), zone),
        "tbd": comp.get("timeValid") == False,
        "week": PLAYOFFS.get(week, "PLAYOFFS") if post else ("WEEK " + str(week) if week else ""),
    }

def order(g):
    # Live first, then the latest finals, then the next kickoffs.
    t = g["when"][0] if g["when"] else 0
    if g["state"] == "in":
        return (0, t)
    if g["state"] == "post":
        return (1, -t)
    return (2, t)

def pick(games, abbr, only, page, now):
    # Which game this page shows. More games than pages: the set moves on every
    # minute, so every game gets its turn.
    mine = [g for g in games if abbr and abbr in (g["home"]["abbr"], g["away"]["abbr"])]
    if only and abbr:
        return mine[0] if mine else None
    rest = [g for g in games if g not in mine]
    if mine:
        if page == 0 or not rest:
            return mine[0]
        page -= 1
    live = [g for g in rest if g["state"] == "in"]
    slots = PAGES - (1 if mine else 0)
    # While enough games are live, only live games rotate.
    pool = live if len(live) >= slots else rest
    if not pool:
        return None
    if live and len(live) < slots:
        # Live games hold the first slots; the others share what is left.
        if page < len(live):
            return live[page]
        pool = rest[len(live):]
        page -= len(live)
        slots -= len(live)
        if not pool:
            return live[page % len(live)]
    return pool[((now // 60) * slots + page) % len(pool)]

# ---------- drawing ----------

def message(c, title, sub, color):
    c.fill("black")
    c.sprite(FOOTBALL, 14, 9, legend = {"B": BALL, "W": "white"}, scale = 2)
    fit(c, title, 44, 6, ["10x16", "6x8", "5x7"], color, RR - 44)
    fit(c, sub, 44, 24, ["4x5"], GRAY, RR - 44)

FOOTBALL = """
..BBBBBBB..
.BBBBBBBBB.
BBBWWWWWBBB
BBBBWBWBBBB
BBBWWWWWBBB
.BBBBBBBBB.
..BBBBBBB..
"""

MINIBALL = """
.BBB.
BBWBB
.BBB.
"""

def team_row(c, t, y, g, other):
    c.rect(LEFT, y, LEFT + 2, y + 13, fill = t["color"])
    c.text(t["abbr"], LEFT + 6, y + 1, font = "7x12", color = "white")
    if g["state"] == "pre":
        fit_r = clip(c, t["record"], "4x5", 28)
        right(c, fit_r, SCORE_R, y + 5, "4x5", GRAY)
        return
    lost = g["state"] == "post" and t["score"] < other["score"]
    right(c, str(t["score"])[:2], SCORE_R, y, "10x14", GRAY if lost else "white")
    if g["state"] == "in" and g["off"] == t["id"]:
        c.sprite(MINIBALL, 41, y + 5, legend = {"B": BALL, "W": "white"})

def field(c, g):
    c.rect(GOAL_L, FIELD_T, GOAL_L + 100, FIELD_B, fill = TURF)
    c.rect(RX, FIELD_T, GOAL_L - 1, FIELD_B, fill = g["away"]["color"])
    c.rect(GOAL_L + 101, FIELD_T, RR, FIELD_B, fill = g["home"]["color"])
    for yd in range(10, 100, 10):
        c.vline(GOAL_L + yd, FIELD_T, FIELD_B - FIELD_T + 1, "#5E7A64" if yd == 50 else "#1E5A2A")
    if g["ytg"] == None:
        return
    east = g["off"] == g["away"]["id"]     # the away offense drives right
    d = 1 if east else -1
    x = GOAL_L + (100 - g["ytg"] if east else g["ytg"])
    n = g["togo"]
    if n and n > 0 and n < g["ytg"]:
        c.vline(x + d * n, FIELD_T, FIELD_B - FIELD_T + 1, YELLOW)
    # Line of scrimmage, with an arrowhead pointing the way the offense is going.
    # The arrow sits BEHIND the line so the tip marks the exact yard.
    c.vline(x, FIELD_T, FIELD_B - FIELD_T + 1, "white")
    for i in range(1, 5):
        px = x - d * i
        if px >= RX and px <= RR:
            c.vline(px, FIELD_T + 5 - i, 2 * i + 1, "white")

def quarter(g):
    if g["name"] == "STATUS_HALFTIME":
        return "HALFTIME"
    p = g["period"]
    if g["name"] == "STATUS_END_PERIOD":
        return "END Q" + str(p) if p <= 4 else "END OT"
    if p < 1:
        return g["detail"] or "LIVE"
    q = "Q" + str(p) if p <= 4 else ("OT" if p == 5 else str(p - 4) + "OT")
    return q + " " + g["clock"]

def live_zone(c, g):
    edge = RR + 1                           # left edge of the yards block
    if g["ytg"] != None:
        s = str(g["ytg"])
        color = RED if g["ytg"] <= 20 else "white"
        right(c, "YARDS", RR, 4, "4x5", GRAY)
        right(c, "TO TD", RR, 11, "4x5", GRAY)
        nx = RR - 27 - c.text_width(s, "10x16")
        c.text(s, nx, 2, font = "10x16", color = color)
        edge = nx
    room = edge - 3 - RX
    if g["name"] in ("STATUS_HALFTIME", "STATUS_END_PERIOD"):
        fit(c, quarter(g), RX, 2, ["10x16", "5x7"], AMBER, room)
        field(c, g)
        return
    fit(c, quarter(g), RX, 1, ["5x7", "4x5"], AMBER, room)
    line = g["down"]
    if not line:
        line = "BETWEEN PLAYS"
    fit(c, line, RX, 10, ["6x8", "5x7", "4x7", "4x5"], "white", room)
    field(c, g)

def final_zone(c, g):
    ot = g["period"] > 4
    fit(c, "FINAL" + ("/OT" if ot else ""), RX, 2, ["10x16"], "white", RR - RX)
    right(c, g["week"], RR, 24, "4x5", GRAY)
    a, h = g["away"], g["home"]
    if a["score"] == h["score"]:
        s = "TIE GAME"
    else:
        w = a if a["score"] > h["score"] else h
        s = w["abbr"] + " BY " + str(abs(a["score"] - h["score"]))
    fit(c, s, RX, 23, ["5x7"], AMBER, 60)

def pre_zone(c, g, zone):
    c.text("KICKOFF", RX, 2, font = "4x5", color = GRAY)
    right(c, g["week"], RR, 2, "4x5", GRAY)
    if "POSTPONED" in g["name"] or "CANCEL" in g["name"]:
        fit(c, "POSTPONED" if "POSTPONED" in g["name"] else "CANCELED", RX, 11, ["10x16", "6x8"], AMBER, RR - RX)
        return
    w = g["when"]
    if w == None or g["tbd"]:
        c.text("TIME TBD", RX, 11, font = "10x16", color = "white")
        return
    fit(c, w[2], RX, 11, ["10x16"], "white", 76)
    right(c, w[1], RR, 11, "6x8", AMBER)
    right(c, zone, RR, 22, "4x5", GRAY)

def draw(c, ctx, page):
    zone = str(ctx.inputs.get("timezone", "CT")).upper()
    abbr = TEAMS.get(str(ctx.inputs.get("team", "NONE")).upper(), "")
    only = str(ctx.inputs.get("games", "")).upper() == "MY TEAM ONLY"
    demo = str(ctx.inputs.get("screen", "LIVE")).upper() == "DEMO"
    if zone not in UTC_OFFSET:
        zone = "CT"
    if only and not abbr:
        message(c, "PICK A TEAM", "SET YOUR TEAM IN SETTINGS", AMBER)
        return
    if demo:
        data = DEMO
    else:
        r = http.get(FEED, ttl_seconds = TTL)
        data = r["json"] if r["status_code"] == 200 else None
        if type(data) != "dict" or type(data.get("events")) != "list":
            message(c, "NO SCORES", "SCORE FEED IS DOWN - RETRYING", AMBER)
            return
    games = [g for g in [parse(e, zone) for e in data["events"]] if g]
    games = sorted(games, key = order)
    if not games:
        message(c, "NO GAMES", "NFL SCORES RETURN ON GAME DAY", "white")
        return
    g = pick(games, abbr, only, page, ctx.now.unix)
    if g == None:
        message(c, "NO " + abbr + " GAME", "NOT ON THE SCHEDULE THIS WEEK", "white")
        return
    c.fill("black")
    team_row(c, g["away"], 1, g, g["home"])
    team_row(c, g["home"], 17, g, g["away"])
    if g["state"] == "in":
        live_zone(c, g)
    elif g["state"] == "post":
        final_zone(c, g)
    else:
        pre_zone(c, g, zone)
    if demo:
        if g["state"] == "in":
            # On the half of the field the ball is not in.
            left = g["ytg"] == None or (g["off"] == g["away"]["id"]) == (g["ytg"] < 50)
            c.text_stroke("DEMO", 94 if left else 144, 23, font = "4x5", color = AMBER)
        else:
            right(c, "DEMO", RR, 4, "4x5", AMBER)

def game1(c, ctx):
    draw(c, ctx, 0)

def game2(c, ctx):
    draw(c, ctx, 1)

def game3(c, ctx):
    draw(c, ctx, 2)

# ---------- demo games: made up, in the feed's own shape ----------

def demo_side(where, tid, abbr, color, alt, score, record):
    return {"homeAway": where, "score": score, "records": [{"summary": record}],
            "team": {"id": tid, "abbreviation": abbr, "color": color, "alternateColor": alt}}

def demo_game(a, h, state, name, period, clock, sit):
    return {"date": "2026-12-27T21:25Z", "week": {"number": 16}, "season": {"type": 2},
            "competitions": [{"competitors": [h, a], "situation": sit,
                              "status": {"period": period, "displayClock": clock,
                                         "type": {"state": state, "name": name}}}]}

DEMO = {"events": [
    demo_game(demo_side("away", "6", "DAL", "002a5c", "b0b7bc", "17", "8-7"),
              demo_side("home", "12", "KC", "e31837", "ffb612", "24", "11-4"),
              "in", "STATUS_IN_PROGRESS", 3, "8:42",
              {"possession": "6", "distance": 7, "shortDownDistanceText": "3rd & 7", "possessionText": "KC 35"}),
    demo_game(demo_side("away", "9", "GB", "204e32", "ffb612", "20", "9-6"),
              demo_side("home", "3", "CHI", "0b1c3a", "e64100", "21", "9-6"),
              "in", "STATUS_IN_PROGRESS", 4, "1:58",
              {"possession": "3", "distance": 8, "shortDownDistanceText": "1st & Goal", "possessionText": "GB 8"}),
    demo_game(demo_side("away", "2", "BUF", "00338d", "d50a0a", "31", "10-5"),
              demo_side("home", "15", "MIA", "008e97", "fc4c02", "28", "6-9"),
              "post", "STATUS_FINAL", 5, "0:00", {}),
]}
