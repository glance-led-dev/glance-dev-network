# NBA Game Leaders (192x32)
#
# DESIGN. One screen per game. The score sits in a quiet block on the left;
# the three big numbers are the game highs in points, rebounds and assists,
# each with the leader's team badge beside it and name below it.
# Everything stays inside x 8-183 so neighbor apps never touch it.
#
# WHICH GAMES. Live games first, then final scores. An app has a fixed number of
# pages, so the four pages show four games at a time and move on to the next
# four at every refresh. Before the first tip-off, last night's final scores stay up.
# On a one-game night (the Finals) the spare pages show each team's own leaders.
#
# DATA. ESPN's public scoreboard, no key. Before tip-off that feed fills
# "leaders" with SEASON AVERAGES, so games that have not started are never drawn.

URL = "https://site.api.espn.com/apis/site/v2/sports/basketball/nba/scoreboard"
PAGES = 4               # keep equal to the page count in manifest.yaml
REFRESH = 60            # keep equal to refresh in manifest.yaml

WHITE = "#F4F7FF"
DIM = "#8A94AD"
LINE = "#2A3145"
BALL = "#F26A1B"
LIVE = "#FF3B30"
AMBER = "#E8B04A"

L, R = 8, 183                   # scroll safe zone
LEFT_W = 37                     # score block, x 8-44
COLS = [48, 94, 140]            # left edge of each leader column
COL_W = 43                      # "MCDANIELS" is 43px at 4x7
NUM_W = 22                      # most a number may take: 22 + gap 3 + badge 18
RULES = [46, 92, 138]

STATS = [["points", "PTS"], ["rebounds", "REB"], ["assists", "AST"]]

# ESPN code: [code shown, badge fill, badge ink]. Dark team colors are lifted
# so the badge still reads on a black panel.
TEAMS = {
    "ATL": ["ATL", "#C8102E", "#FFFFFF"], "BOS": ["BOS", "#008348", "#FFFFFF"],
    "BKN": ["BKN", "#D8DCE2", "#000000"], "CHA": ["CHA", "#008CA8", "#FFFFFF"],
    "CHI": ["CHI", "#CE1141", "#FFFFFF"], "CLE": ["CLE", "#860038", "#FDBB30"],
    "DAL": ["DAL", "#0064B1", "#FFFFFF"], "DEN": ["DEN", "#1B3A6B", "#FEC524"],
    "DET": ["DET", "#1D42BA", "#FFFFFF"], "GS": ["GSW", "#FDB927", "#1D428A"],
    "HOU": ["HOU", "#CE1141", "#FFFFFF"], "IND": ["IND", "#FDBB30", "#002D62"],
    "LAC": ["LAC", "#C8102E", "#FFFFFF"], "LAL": ["LAL", "#552583", "#FDB927"],
    "MEM": ["MEM", "#5D76A9", "#FFFFFF"], "MIA": ["MIA", "#98002E", "#FFFFFF"],
    "MIL": ["MIL", "#00602B", "#FFFFFF"], "MIN": ["MIN", "#266092", "#FFFFFF"],
    "NO": ["NOP", "#85714D", "#FFFFFF"], "NY": ["NYK", "#1D55B8", "#FFFFFF"],
    "OKC": ["OKC", "#007AC1", "#FFFFFF"], "ORL": ["ORL", "#0077C0", "#FFFFFF"],
    "PHI": ["PHI", "#1D55B8", "#FFFFFF"], "PHX": ["PHX", "#E56020", "#FFFFFF"],
    "POR": ["POR", "#E03A3E", "#FFFFFF"], "SAC": ["SAC", "#5A2D81", "#FFFFFF"],
    "SA": ["SAS", "#C4CED4", "#000000"], "TOR": ["TOR", "#CE1141", "#FFFFFF"],
    "UTAH": ["UTA", "#5B2BA0", "#FFFFFF"], "UTA": ["UTA", "#5B2BA0", "#FFFFFF"],
    "WSH": ["WAS", "#C8283C", "#FFFFFF"],
}

# Too long for a column, and better known this way. Any other last name that
# will not fit falls back to the first name (CUNNINGHAM -> CADE).
NICK = {"GILGEOUS-ALEXANDER": "SGA", "WEMBANYAMA": "WEMBY"}
SUFFIX = ["JR.", "JR", "SR.", "SR", "II", "III", "IV", "V"]
ACCENTS = {
    "Á": "A", "À": "A", "Ä": "A", "Ã": "A", "Å": "A", "Ā": "A", "Ą": "A", "Č": "C", "Ć": "C", "Ç": "C",
    "Đ": "D", "É": "E", "È": "E", "Ê": "E", "Ë": "E", "Ē": "E", "Ę": "E", "Ě": "E", "Ģ": "G", "Ğ": "G",
    "Í": "I", "Î": "I", "Ï": "I", "İ": "I", "Ī": "I", "Ł": "L", "Ļ": "L", "Ñ": "N", "Ń": "N", "Ņ": "N",
    "Ó": "O", "Ö": "O", "Ô": "O", "Õ": "O", "Ø": "O", "Ō": "O", "Ř": "R", "Š": "S", "Ś": "S", "Ş": "S",
    "Ș": "S", "Ţ": "T", "Ț": "T", "Ú": "U", "Ü": "U", "Ū": "U", "Ů": "U", "Ý": "Y", "Ž": "Z", "Ź": "Z",
    "Ż": "Z", "’": "'",
}
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

# ---------------------------------------------------------------- safe reads

def as_dict(v):
    return v if type(v) == "dict" else {}

def as_list(v):
    return v if type(v) == "list" else []

def as_text(v):
    return "" if v == None else str(v).strip()

def as_int(v):
    # "32", 32 and 32.0 all mean 32; anything else is 0
    s = as_text(v).split(".")[0]
    return int(s) if s.isdigit() else 0

def caps(v):
    s = as_text(v).upper()
    for k in ACCENTS:
        s = s.replace(k, ACCENTS[k])
    return s

# ---------------------------------------------------------------- dates

def civil(days):
    # days since 1970-01-01 -> [year, month, day]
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

# ---------------------------------------------------------------- the feed

def fetch(days, ttl):
    # -> list of events, or None if the feed could not be read
    y, m, d = civil(days)
    resp = http.get(URL, params = {"dates": str(y) + two(m) + two(d)}, ttl_seconds = ttl)
    if resp["status_code"] != 200 or type(resp["json"]) != "dict":
        return None
    return as_list(resp["json"].get("events"))

def read_leaders(comp):
    out = {}
    for cat in as_list(comp.get("leaders")):
        cat = as_dict(cat)
        rows = as_list(cat.get("leaders"))
        top = as_dict(rows[0]) if len(rows) > 0 else {}
        value = as_int(top.get("value"))
        name = caps(as_dict(top.get("athlete")).get("displayName"))
        if value > 0 and name != "":
            out[as_text(cat.get("name"))] = [value, name]
    return out

def clock_text(status, state):
    kind = as_dict(status.get("type"))
    period = as_int(status.get("period"))
    detail = caps(kind.get("shortDetail"))
    if state == "post":
        ots = period - 4
        return "FINAL" if ots <= 0 else ("FINAL/OT" if ots == 1 else "F/" + str(ots) + "OT")
    if detail.startswith("HALF"):
        return "HALF"
    q = "Q" + str(period) if period <= 4 else ("OT" if period == 5 else str(period - 4) + "OT")
    if detail.startswith("END"):
        return "END " + q
    return q + " " + as_text(status.get("displayClock"))

def read_game(event):
    # -> a game that has started, or None
    event = as_dict(event)
    comps = as_list(event.get("competitions"))
    comp = as_dict(comps[0]) if len(comps) > 0 else {}
    status = as_dict(event.get("status")) or as_dict(comp.get("status"))
    kind = as_dict(status.get("type"))
    state = as_text(kind.get("state"))
    # A postponed game is "post" but not completed
    if state != "in" and not (state == "post" and kind.get("completed") == True):
        return None
    sides = {}
    for side in as_list(comp.get("competitors")):
        side = as_dict(side)
        sides[as_text(side.get("homeAway"))] = {
            "code": caps(as_dict(side.get("team")).get("abbreviation")),
            "score": as_int(side.get("score")),
            "leaders": read_leaders(side),
        }
    if "home" not in sides or "away" not in sides:
        return None
    return {"live": state == "in", "clock": clock_text(status, state), "away": sides["away"], "home": sides["home"]}

def started(events):
    games = [g for g in [read_game(e) for e in events] if g != None]
    return [g for g in games if g["live"]] + [g for g in games if not g["live"]]

def first_tip(events):
    # "12/25 - 8:00 PM EST" -> "8:00 PM ET"
    for e in events:
        kind = as_dict(as_dict(as_dict(e).get("status")).get("type"))
        detail = caps(kind.get("shortDetail"))
        if as_text(kind.get("state")) == "pre" and " - " in detail:
            return detail.split(" - ")[1].replace(" EST", " ET").replace(" EDT", " ET")
    return ""

# ---------------------------------------------------------------- drawing

def center(c, text, x0, w, y, font, color):
    c.text(text, x0 + (w - c.text_width(text, font)) // 2, y, font = font, color = color)

def clip(c, text, font, maxw):
    for n in range(len(text), 0, -1):
        if c.text_width(text[:n], font) <= maxw:
            return text[:n]
    return ""

def name_fit(c, full, maxw):
    # Last name in the widest font that fits, else a nickname or the first name.
    # 3x7 is the last resort: its M, N and W are too alike to read across a room.
    parts = [p for p in full.split(" ") if p != ""]
    first = parts[0]
    rest = [p for p in parts[1:] if p not in SUFFIX]
    last = " ".join(rest) if len(rest) > 0 else first
    for t in ([NICK[last]] if last in NICK else [last, first]):
        for f in ["5x7", "4x7"]:
            if c.text_width(t, f) <= maxw:
                return [t, f]
    return [clip(c, last, "3x7", maxw), "3x7"]

def team(code):
    return TEAMS.get(code, [code[:3], "#4A556E", "#FFFFFF"])

def badge(c, code, x, y):
    # 18 x 7, team code centered
    t = team(code)
    c.rect(x, y, x + 17, y + 6, fill = t[1])
    center(c, t[0], x, 18, y + 1, "4x5", t[2])

def leader(c, x0, label, row):
    # row: [value, full name, team code], or None before anyone has one
    if row == None:
        w = 10 + 3 + 17
        x = x0 + (COL_W - w) // 2
        c.text("0", x, 2, font = "10x16", color = DIM)
        c.text(label, x + 13, 11, font = "5x7", color = BALL)
        return
    # Never clip a number: "30" cut to "3" reads as a real stat. Shrink instead.
    value = str(row[0])
    font = "10x16" if c.text_width(value, "10x16") <= NUM_W else "6x8"
    nw = c.text_width(value, font)
    x = x0 + (COL_W - (nw + 3 + 18)) // 2
    c.text(value, x, 2 if font == "10x16" else 6, font = font, color = WHITE)
    badge(c, row[2], x + nw + 3, 2)
    c.text(label, x + nw + 3, 11, font = "5x7", color = BALL)
    t, f = name_fit(c, row[1], COL_W)
    center(c, t, x0, COL_W, 22, f, WHITE)

def pick(game, key, side, frame):
    # The game high, or one team's high. Tied teams take turns.
    rows = []
    for s in ([side] if side != "" else ["away", "home"]):
        got = game[s]["leaders"].get(key)
        if got != None:
            rows.append([got[0], got[1], game[s]["code"]])
    if len(rows) == 0:
        return None
    if len(rows) == 2:
        if rows[0][0] == rows[1][0]:
            return rows[frame % 2]
        return rows[0] if rows[0][0] > rows[1][0] else rows[1]
    return rows[0]

def draw_game(c, game, side, foot, frame):
    a, h = game["away"], game["home"]
    for t, other, y in [[a, h, 2], [h, a, 11]]:
        badge(c, t["code"], L, y)
        s = str(t["score"])
        c.text(s, L + LEFT_W - c.text_width(s, "5x7"), y, font = "5x7", color = WHITE if t["score"] >= other["score"] else DIM)
    c.text(clip(c, game["clock"], "4x5", LEFT_W), L, 20, font = "4x5", color = WHITE if game["live"] else DIM)
    if side != "":
        # Drawn in two parts: with a full space, "MEM ONLY" is 39px and hits the rule
        code = team(game[side]["code"])[0]
        c.text(code, L, 27, font = "4x5", color = BALL)
        c.text("ONLY", L + c.text_width(code, "4x5") + 2, 27, font = "4x5", color = BALL)
    elif game["live"]:
        c.rect(L, 28, L + 2, 30, fill = LIVE)
        c.text("LIVE", L + 5, 27, font = "4x5", color = LIVE)
    else:
        c.text(foot, L, 27, font = "picopixel", color = DIM)
    for i in range(3):
        c.vline(RULES[i], 3, 26, LINE)
        leader(c, COLS[i], STATS[i][1], pick(game, STATS[i][0], side, frame))

def message(c, head, sub, color):
    # No 7x12 here: it has no ":" and would draw 10:30 as 1030
    for text, fonts, y, col in [[head, ["10x16", "9x12", "8x10", "6x8"], 3, color], [sub, ["5x7", "4x5"], 22, DIM]]:
        for f in fonts:
            if c.text_width(text, f) <= R - L + 1 or f == fonts[-1]:
                center(c, clip(c, text, f, R - L + 1), L, R - L + 1, y, f, col)
                break

# ---------------------------------------------------------------- pages

def show(c, ctx, slot):
    c.clear()
    now = ctx.now.unix
    frame = now // REFRESH
    # The NBA "night" turns over at 09:00 UTC (4 or 5 AM Eastern), after the
    # last West Coast game, so no time zone or daylight-saving math is needed.
    day = (now - 9 * 3600) // 86400

    events = fetch(day, REFRESH - 5)
    games = started(events) if events != None else []
    if events != None and len(games) == 0:
        # Nothing has tipped yet: keep last night's finals up
        old = fetch(day - 1, 900)
        games = started(old) if old != None else []
        if len(games) > 0:
            day = day - 1

    if len(games) == 0:
        if events == None:
            message(c, "NBA SCORES OFFLINE", "TRYING AGAIN IN A MINUTE", AMBER)
        elif first_tip(events) != "":
            n = len(events)
            message(c, "NBA TIPS " + first_tip(events), str(n) + (" GAME TONIGHT" if n == 1 else " GAMES TONIGHT"), WHITE)
        else:
            message(c, "NO NBA GAMES", "LEADERS RETURN ON GAME NIGHT", WHITE)
        return

    date = civil(day)
    foot = "NBA " + MONTHS[date[1] - 1] + " " + str(date[2])
    if len(games) == 1:
        draw_game(c, games[0], ["", "away", "", "home"][slot], foot, frame)
    else:
        draw_game(c, games[(frame * PAGES + slot) % len(games)], "", foot, frame)

def game_1(c, ctx):
    show(c, ctx, 0)

def game_2(c, ctx):
    show(c, ctx, 1)

def game_3(c, ctx):
    show(c, ctx, 2)

def game_4(c, ctx):
    show(c, ctx, 3)
