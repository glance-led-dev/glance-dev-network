# NCAA D-II Football Scores (192x32)
#
# DESIGN. A small-college press-box scoreboard: two games side by side, school
# names in white, scores in stadium gold, with a football and "D2" on the
# post between them so the strip is never mistaken for the FBS. The team that
# is behind goes dim. A game left on its own gets the whole panel.
#
# WHICH GAMES. A Saturday has 75 or so games and an app has a fixed number of
# pages, so the four pages move on to the next set at every refresh. While
# games are live, up to three pages stay on live games and the rest cycle
# through finals. With few games left, the next kickoffs fill in. Between weeks
# last week's finals stay up until 36 hours before the next kickoff. In the
# playoffs earlier rounds stay up, so all off-season the four pages are the
# title game, the semifinals and the quarterfinals.
#
# DATA. The NCAA's own scoreboard through ncaa-api.henrygd.me (free, no key).
# ESPN's Division II feed was the alternative, but it mixes in Division III
# games and has no conferences. Game shape, all values are strings:
#   {"game": {"home": {"score": "34", "names": {"short": "Ferris St."},
#             "conferences": [{"conferenceSeo": "gliac"}]}, "away": {...},
#             "gameState": "pre|live|final", "currentPeriod": "4TH",
#             "contestClock": "03:32", "startDate": "12/19/2026",
#             "startTime": "4:00 PM ET", "startTimeEpoch": "1797714000",
#             "bracketRound": "5"}}

FEED = "https://ncaa-api.henrygd.me/scoreboard/football/d2/"
PAGES = 4               # keep equal to the page count in manifest.yaml
REFRESH = 60            # keep equal to refresh in manifest.yaml
LAST_WEEK = 16          # title game week

WHITE = "#F4F7FF"
DIM = "#7C879F"
GOLD = "#FFC72C"
GOLD_DIM = "#A3842A"
LINE = "#2A3145"
LIVE = "#FF3B30"
LEATHER = "#B5651D"

L, R = 8, 183           # scroll safe zone
CELLS = [8, 103]        # left edge of each game
CELL_W = 81             # 8-88 and 103-183, with a 14px post between

BALL = """
..LLLLL..
.LLWWWLL.
LLLLLLLLL
.LLLLLLL.
..LLLLL..
"""

CONF = {                # feed id: [setting, tag on the panel]
    "conference-carolinas": ["Carolinas", "CAROL"], "ciaa": ["CIAA", "CIAA"], "gac": ["GAC", "GAC"],
    "gliac": ["GLIAC", "GLIAC"], "glvc": ["GLVC", "GLVC"], "g-mac": ["GMAC", "GMAC"],
    "gulf-south": ["Gulf South", "GSC"], "lone-star": ["Lone Star", "LSC"],
    "mid-america-intercollegiate": ["MIAA", "MIAA"], "mec": ["Mountain East", "MEC"], "ne10": ["NE10", "NE10"],
    "nsic": ["NSIC", "NSIC"], "psac": ["PSAC", "PSAC"], "rmac": ["RMAC", "RMAC"], "sac": ["SAC", "SAC"],
    "siac": ["SIAC", "SIAC"],
}
ROUND = {"1": "ROUND 1", "2": "ROUND 2", "3": "QUARTERS", "4": "SEMIFINAL", "5": "TITLE GAME"}

# Names over 62px at 4x7, written the way fans and box scores shorten them.
# Anything not listed is shortened by WORDS below.
NAMES = {
    "TEX A&M-KINGSVILLE": "KINGSVILLE", "SOUTH DAKOTA MINES": "SD MINES", "CONCORDIA-ST PAUL": "CONC-ST PAUL",
    "COLO SCH OF MINES": "COLO MINES", "WEST VA WESLEYAN": "WV WESLEYAN", "WEST VIRGINIA ST": "WV STATE",
    "OUACHITA BAPTIST": "OUACHITA", "UT PERMIAN BASIN": "UT PERMIAN", "MISSISSIPPI COL": "MISS COLLEGE",
    "GRAND VALLEY ST": "GRAND VALLEY", "CHARLESTON (WV)": "CHARLESTON", "ARK-MONTICELLO": "MONTICELLO",
    "JOHNSON C SMITH": "JC SMITH", "CALIFORNIA (PA)": "CAL (PA)", "CARSON-NEWMAN": "C-NEWMAN",
    "VIRGINIA-LYNCHBURG": "VA LYNCHBURG", "ELIZABETH CITY ST": "ELIZ CITY ST", "FAYETTEVILLE ST": "FAY'VILLE ST",
    "NORTHWEST MO ST": "NW MISSOURI", "NORTHEASTERN ST": "NE STATE", "FRANKLIN PIERCE": "FRANK PIERCE",
    "WILLIAM JEWELL": "WM JEWELL", "SAGINAW VALLEY": "SAGINAW VAL", "EAST STROUDSBURG": "E STROUDSBRG",
    "OHIO DOMINICAN": "OH DOMINICAN", "AMERICAN INT'L": "AMER INT'L",
}
WORDS = [
    ["SOUTHEASTERN", "SE"], ["SOUTHWESTERN", "SW"], ["NORTHEASTERN", "NE"], ["NORTHWESTERN", "NW"],
    ["SOUTHEAST", "SE"], ["SOUTHWEST", "SW"], ["NORTHEAST", "NE"], ["NORTHWEST", "NW"],
    ["MISSOURI", "MO"], ["MISSISSIPPI", "MISS"], ["TENNESSEE", "TENN"], ["VIRGINIA", "VA"], ["CAROLINA", "CAR"],
    ["SOUTHERN", "SO"], ["NORTHERN", "NO"], ["CENTRAL", "CENT"], ["WESTERN", "W"], ["EASTERN", "E"],
    ["NORTH", "N"], ["SOUTH", "S"], ["EAST", "E"], ["WEST", "W"],
]
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
WEEKDAYS = ["THU", "FRI", "SAT", "SUN", "MON", "TUE", "WED"]    # 1970-01-01 was a Thursday

# ---------------------------------------------------------------- safe reads

def as_dict(v):
    return v if type(v) == "dict" else {}

def as_list(v):
    return v if type(v) == "list" else []

def as_text(v):
    return "" if v == None else str(v).strip()

def as_int(v):
    s = as_text(v).split(".")[0]
    return int(s) if s.isdigit() else 0

# ---------------------------------------------------------------- dates

def day_number(y, m, d):
    # days since 1970-01-01
    y = y - 1 if m <= 2 else y
    era = y // 400
    yoe = y - era * 400
    doy = (153 * ((m + 9) % 12) + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468

def civil(days):
    # the reverse: [year, month, day]
    z = days + 719468
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    m = mp + 3 if mp < 10 else mp - 9
    return [yoe + era * 400 + (1 if m <= 2 else 0), m, doy - (153 * mp + 2) // 5 + 1]

def two(n):
    return ("0" if n < 10 else "") + str(n)

def season_week(day):
    # NCAA weeks run Sunday to Saturday; week 1 holds the Saturday before Labor Day
    y, m, _ = civil(day)
    if m < 8:
        return [y - 1, LAST_WEEK]
    sep1 = day_number(y, 9, 1)
    labor_day = sep1 + (4 - sep1) % 7
    return [y, max(1, min(LAST_WEEK, (day - (labor_day - 8)) // 7 + 1))]

# ---------------------------------------------------------------- the feed

def read_team(side):
    side = as_dict(side)
    confs = as_list(side.get("conferences"))
    names = as_dict(side.get("names"))
    name = as_text(names.get("short")) or as_text(names.get("char6"))
    return {
        "name": name.upper().replace(".", "").replace("’", "'"),
        "score": as_int(side.get("score")),
        "conf": as_text(as_dict(confs[0]).get("conferenceSeo")) if len(confs) > 0 else "",
    }

def read_game(entry, now):
    g = as_dict(as_dict(entry).get("game"))
    state = as_text(g.get("gameState")).lower()
    date = as_text(g.get("startDate")).split("/")
    if state not in ["pre", "live", "final"] or len(date) != 3 or not (date[0].isdigit() and date[1].isdigit() and date[2].isdigit()):
        return None     # canceled, postponed or unreadable
    away, home = read_team(g.get("away")), read_team(g.get("home"))
    if away["name"] == "" or home["name"] == "":
        return None
    month = max(1, min(12, int(date[0])))
    day = day_number(int(date[2]), month, int(date[1]))
    start = as_int(g.get("startTimeEpoch")) or day * 86400 + 18 * 3600
    if state == "live" and now - start > 8 * 3600:
        state = "stale"     # a small school's feed that was never closed out
    return {
        "state": state, "away": away, "home": home, "day": day, "start": start,
        "date": MONTHS[month - 1] + " " + str(int(date[1])),
        "time": as_text(g.get("startTime")).upper().replace(":00", ""),
        "period": as_text(g.get("currentPeriod")).upper(), "clock": as_text(g.get("contestClock")),
        "round": as_text(g.get("bracketRound")),
    }

def fetch(path, ttl, now):
    # -> list of games, or None if the feed could not be read
    resp = http.get(FEED + path + "/all-conf", ttl_seconds = ttl)
    if resp["status_code"] != 200 or type(resp["json"]) != "dict":
        return None
    return [g for g in [read_game(e, now) for e in as_list(resp["json"].get("games"))] if g != None]

def earlier_weeks(current, now, want):
    # Up to `want` finished weeks before the current one, newest first. Weeks are
    # checked by date, not trusted by number: the NCAA moves week 1 some years.
    first = min([g["day"] for g in current]) if len(current) > 0 else now // 86400 + 1
    year, week = season_week(max([g["day"] for g in current]) if len(current) > 0 else now // 86400)
    out = []
    for w in range(week, max(0, week - want - 1), -1):
        games = fetch(str(year) + "/" + two(w), 21600, now) or []
        games = [g for g in games if g["state"] == "final" and g["day"] < first]
        if len(games) > 0:
            first = min([g["day"] for g in games])
            out.append(games)
        if len(out) == want:
            break
    return out

def only(games, conf):
    return [g for g in games if conf == "" or g["away"]["conf"] == conf or g["home"]["conf"] == conf]

def pairs(games):
    return [games[i:i + 2] for i in range(0, len(games), 2)]

def build(current, conf, now):
    # -> [live screens, other screens]; a screen is a list of one or two games
    mine = only(current, conf)
    live = [g for g in mine if g["state"] == "live"]
    done = [g for g in mine if g["state"] in ["final", "stale"]]
    pre = sorted([g for g in mine if g["state"] == "pre"], key = lambda g: g["start"])
    if len(live) + len(done) > 0:
        room = PAGES * 2 - len(live) - len(done)
        if len(pre) > 0:
            return [pairs(live), pairs(done + pre[:max(0, room)])]
        screens = pairs(done)
        if room > 0 and len([g for g in current if g["round"] != ""]) > 0:
            # Playoffs: earlier rounds fill the spare pages, each round on its own screens
            for games in earlier_weeks(current, now, 2):
                screens += pairs([g for g in only(games, conf) if g["round"] != "" or conf != ""])
        return [pairs(live), screens[:max(PAGES, len(pairs(done)))]]
    if len(pre) > 0 and pre[0]["start"] - now < 36 * 3600:
        return [[], pairs(pre)]
    for games in earlier_weeks(current, now, 2):
        if len(only(games, conf)) > 0:
            return [[], pairs(only(games, conf))]
    return [[], pairs(pre)]

# ---------------------------------------------------------------- text

def shorten(c, name, font, maxw):
    if c.text_width(name, font) <= maxw:
        return name
    name = NAMES.get(name, name)
    for w in WORDS:
        if c.text_width(name, font) <= maxw:
            return name
        name = " ".join([w[1] if p == w[0] else p for p in name.split(" ")])
    for n in range(len(name), 0, -1):
        if c.text_width(name[:n], font) <= maxw:
            return name[:n].strip()
    return ""

# Characters a font silently leaves out: "CALIFORNIA (PA)" at 7x12 loses its brackets
LACKS = {"7x12": "()&'", "9x12": "'", "6x9": "'"}

def draws(font, names):
    return len([ch for ch in LACKS.get(font, "").elems() if ch in " ".join(names)]) == 0

def pick_font(c, names, fonts, maxw):
    # One font for both teams: the biggest that fits the longer name as written
    for f in fonts:
        if draws(f, names) and max([c.text_width(n, f) for n in names]) <= maxw:
            return f
    return fonts[-1]

def status(g, now):
    if g["state"] == "pre":
        day = WEEKDAYS[g["day"] % 7]
        return day + " " + (g["time"] if g["time"][:1].isdigit() else "TBA")
    p, clock = g["period"], g["clock"]
    if g["state"] == "final":
        ot = p.replace("FINAL", "").replace("(", "").replace(")", "").replace("/", "").strip()
        if now - g["start"] > 6 * 86400:
            return g["date"]        # an old final says when it was played
        return "FINAL" + ("/" + ot if ot.endswith("OT") else "")
    mins = as_int(clock.split(":")[0])
    empty = clock in ["", "0:00", "00:00"]
    if p.startswith("HALF") or (p == "2ND" and (empty or mins > 15)):
        return "HALFTIME"           # the feed runs a 20:00 clock at the half
    if "OT" in p or p == "":
        return p or "LIVE"
    if empty:
        return "END " + p
    return p + " " + (clock[1:] if clock.startswith("0") else clock)

def tag(g):
    if g["round"] in ROUND:
        return ROUND[g["round"]]
    a, h = g["away"]["conf"], g["home"]["conf"]
    return CONF[a][1] if a == h and a in CONF else ""

def center(c, text, x0, x1, y, font, color):
    c.text(text, x0 + (x1 - x0 + 1 - c.text_width(text, font)) // 2, y, font = font, color = color)

# ---------------------------------------------------------------- drawing

def rows(c, g, x0, x1, tops, name_fonts, score_fonts, gap):
    # Away over home, scores right-aligned. Returns nothing; draws both teams.
    a, h = g["away"], g["home"]
    played = g["state"] != "pre"
    sf = score_fonts[0]
    sw = max([c.text_width(str(t["score"]), sf) for t in [a, h]]) if played else 0
    if sw > c.text_width("88", sf):
        sf = score_fonts[1]         # a 100-point game: shrink, never clip a score
        sw = max([c.text_width(str(t["score"]), sf) for t in [a, h]])
    sh = SIZE[score_fonts[0]]
    room = x1 - x0 + 1 - (sw + gap if played else 0)
    shown = [a["name"], h["name"]] if played else [a["name"], ("" if g["round"] == "5" else "AT ") + h["name"]]    # the title game is at a neutral site
    f = pick_font(c, shown, name_fonts, room)
    for i, pair in enumerate([[a, h], [h, a]]):
        t, other = pair
        ahead = not played or t["score"] >= other["score"]
        y = tops[i]
        c.text(shorten(c, shown[i], f, room), x0, y + (sh - SIZE[f] + 1) // 2, font = f, color = WHITE if ahead else DIM)
        if played:
            s = str(t["score"])
            c.text(s, x1 + 1 - c.text_width(s, sf), y + (sh - SIZE[sf]) // 2, font = sf, color = GOLD if ahead else GOLD_DIM)

SIZE = {"9x12": 12, "7x12": 12, "5x7": 7, "4x7": 7, "4x5": 5, "8x10": 10, "6x9": 9, "10x14": 14}

def cell(c, g, x0, now):
    x1 = x0 + CELL_W - 1
    rows(c, g, x0, x1, [1, 12], ["5x7", "4x7"], ["8x10", "6x9"], 2)
    live = g["state"] == "live"
    text, label = status(g, now), tag(g)
    x = x0
    if live:
        c.rect(x0, 26, x0 + 2, 28, fill = LIVE)
        x = x0 + 5
    lw = c.text_width(label, "4x5") if label != "" else -4
    f = "5x7" if x + c.text_width(text, "5x7") + 4 + lw <= x1 + 1 else "4x7"
    if x + c.text_width(text, f) + 4 + lw > x1 + 1:
        label = ""                  # "SAT 1:30 PM ET" needs the whole line
    c.text(text, x, 24, font = f, color = WHITE if live or g["state"] == "pre" else DIM)
    if label != "":
        c.text(label, x1 + 1 - lw, 25, font = "4x5", color = LEATHER)

def ball(c, x, y):
    c.sprite(BALL, x, y, legend = {"L": LEATHER, "W": WHITE})

def post(c):
    c.vline(95, 0, 8, LINE)
    ball(c, 91, 10)
    c.text("D2", 91, 17, font = "4x5", color = WHITE)
    c.vline(95, 24, 8, LINE)

def spotlight(c, g, now):
    # One game on the whole panel
    rows(c, g, L, 124, [1, 17], ["9x12", "7x12", "6x9", "5x7"], ["10x14", "8x10"], 4)
    c.vline(128, 2, 28, LINE)
    live = g["state"] == "live"
    ball(c, 143, 2)
    c.text("D-II", 155, 2, font = "4x5", color = WHITE)
    label = tag(g) or "FOOTBALL"
    center(c, label, 132, R, 10, "4x5", LEATHER)
    text = status(g, now)
    f = "5x7" if c.text_width(text, "5x7") <= 52 else ("4x7" if c.text_width(text, "4x7") <= 52 else "4x5")
    if live:
        center(c, text, 132, R, 17, f, WHITE)
        c.rect(147, 27, 149, 29, fill = LIVE)
        c.text("LIVE", 152, 26, font = "4x5", color = LIVE)
    elif g["state"] == "pre":
        center(c, text.split(" ")[0] + " " + g["date"], 132, R, 17, "4x5", DIM)
        center(c, " ".join(text.split(" ")[1:]), 132, R, 24, "5x7", WHITE)
    else:
        center(c, "FINAL" if text == g["date"] else text, 132, R, 17, f, WHITE)
        center(c, g["date"], 132, R, 26, "4x5", DIM)

def message(c, head, sub, color):
    c.clear()
    ball(c, 91, 2)
    center(c, head, L, R, 10, "7x12", color)
    center(c, sub, L, R, 25, "4x5", DIM)

# ---------------------------------------------------------------- pages

def show(c, ctx, slot):
    c.clear()
    now = ctx.now.unix
    frame = now // REFRESH
    want = ctx.inputs.get("show", "All Division II")
    conf = ""
    for k in CONF:
        if CONF[k][0] == want:
            conf = k

    current = fetch("current", REFRESH - 5, now)
    if current == None:
        message(c, "D-II SCORES OFFLINE", "TRYING AGAIN IN A MINUTE", "#E8B04A")
        return
    if len(current) > 0 and min([g["day"] for g in current]) - now // 86400 > 8:
        # The clock is well before the feed's week: Studio's Time travel. Load that week.
        year, week = season_week(now // 86400)
        current = fetch(str(year) + "/" + two(week), 21600, now) or current
    live, other = build(current, conf, now)
    if conf != "" and len(live) + len(other) == 0:
        live, other = build(current, "", now)
    if len(live) + len(other) == 0:
        message(c, "NO D-II GAMES", "KICKOFF IS IN LATE AUGUST", WHITE)
        return

    # Live games hold up to three pages, and all four when nothing else is on
    n = PAGES if len(other) == 0 else min(PAGES - 1, len(live))
    if slot < n:
        screen = live[(frame * n + slot) % len(live)]
    else:
        screen = other[(frame * (PAGES - n) + slot - n) % len(other)]
    if len(screen) == 1:
        spotlight(c, screen[0], now)
        return
    cell(c, screen[0], CELLS[0], now)
    post(c)
    cell(c, screen[1], CELLS[1], now)

def scores_1(c, ctx):
    show(c, ctx, 0)

def scores_2(c, ctx):
    show(c, ctx, 1)

def scores_3(c, ctx):
    show(c, ctx, 2)

def scores_4(c, ctx):
    show(c, ctx, 3)
