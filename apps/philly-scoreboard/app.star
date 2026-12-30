# Live data: ESPN's unofficial site API (no key; format can change).
API = "https://site.api.espn.com/apis/site/v2/sports/"

# Optional: your own 28x22 image files, keyed "NFL_PHI", "NFL_DAL", etc.
LOGOS = {}

TEAMS = [
    ("EAGLES", "NFL", "football/nfl", "phi", "#004C54"),
    ("PHILLIES", "MLB", "baseball/mlb", "phi", "#E81828"),
    ("76ERS", "NBA", "basketball/nba", "phi", "#006BB6"),
    ("FLYERS", "NHL", "hockey/nhl", "phi", "#F74902"),
]
WEEKDAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]

def days(y, m, d):
    y2 = y - 1 if m <= 2 else y
    yoe = y2 % 400
    doy = (153 * ((m + 9) % 12) + 2) // 5 + d - 1
    return (y2 // 400) * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468

def month_day(z):
    doe = (z + 719468) % 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    return ((mp + 2) % 12 + 1, doy - (153 * mp + 2) // 5 + 1)

def nth_sunday(y, m, n):
    first = days(y, m, 1)
    return first + (7 - (first + 4) % 7) % 7 + 7 * (n - 1)

def eastern(y, month, d, hour, minute):
    # UTC date and time -> (local day number, minute of day)
    day = days(y, month, d)
    dst = day >= nth_sunday(y, 3, 2) and day < nth_sunday(y, 11, 1)
    total = day * 1440 + hour * 60 + minute
    total -= 240 if dst else 300
    return (total // 1440, total % 1440)

def event_time(s):
    # The feed sends text such as "2027-01-03T18:00Z".
    return eastern(int(s[0:4]), int(s[5:7]), int(s[8:10]), int(s[11:13]), int(s[14:16]))

def fetch(url, ttl):
    resp = http.get(url, headers={}, params={}, ttl_seconds=ttl)
    if resp["status_code"] != 200:
        return None
    return resp["json"]

def parse(event, team, today):
    comp = event["competitions"][0]
    status = comp.get("status") or event.get("status")
    sides = {}
    for x in comp["competitors"]:
        score = x.get("score", "0")
        if type(score) == "dict":
            score = score.get("displayValue", "0")
        t = x["team"]
        sides[x["homeAway"]] = {
            "abbr": t.get("abbreviation", "?").upper(),
            "color": "#" + t.get("color", "333333"),
            "score": str(score),
        }
    if "away" not in sides or "home" not in sides:
        return None
    if "PHI" not in [sides["away"]["abbr"], sides["home"]["abbr"]]:
        return None
    for s in sides.values():
        if s["abbr"] == "PHI":
            s["color"] = team[4]
    state = status["type"]["state"]
    start = event_time(event["date"])
    if state == "in":
        rank = 0
    elif start[0] == today:
        rank = 1
    elif state == "pre" and start[0] > today:
        rank = 2
    else:
        return None
    return {"rank": rank, "start": start, "state": state, "team": team,
            "away": sides["away"], "home": sides["home"],
            "detail": status["type"].get("shortDetail", "").upper()}

def order(g):
    return g["rank"] * 100000000 + g["start"][0] * 1440 + g["start"][1]

# GDN allows 8 uncached requests per render: 4 team + 4 scoreboard.
MAX_BOARDS = 4
SEASON = {
    "NFL": [8, 9, 10, 11, 12, 1, 2],
    "MLB": [2, 3, 4, 5, 6, 7, 8, 9, 10, 11],
    "NBA": [10, 11, 12, 1, 2, 3, 4, 5, 6],
    "NHL": [9, 10, 11, 12, 1, 2, 3, 4, 5, 6],
}

def load_games(ctx):
    n = ctx.now  # a struct, in UTC
    today = eastern(n.year, n.month, n.day, n.hour, n.minute)[0]
    month = month_day(today)[0]
    best = {}
    failed = False
    # 1. Each team's current or next game.
    for team in TEAMS:
        info = fetch(API + team[2] + "/teams/" + team[3], 300)
        if info == None:
            failed = True
            continue
        for event in info.get("team", {}).get("nextEvent", []):
            g = parse(event, team, today)
            if g and (team[1] not in best or order(g) < order(best[team[1]])):
                best[team[1]] = g

    # 2. Fresher scores: live/today teams first, then other in-season teams.
    def need(team):
        g = best.get(team[1])
        if g and g["rank"] <= 1:
            return order(g)
        return 900000000000 if month in SEASON[team[1]] else 990000000000

    for team in sorted(TEAMS, key=need)[:MAX_BOARDS]:
        board = fetch(API + team[2] + "/scoreboard", 60)
        if board == None:
            failed = True
            continue
        found = None
        for event in board.get("events", []):
            g = parse(event, team, today)
            if g and (found == None or order(g) < order(found)):
                found = g
        # A live or today's game beats the team lookup.
        if found and (found["rank"] <= 1 or team[1] not in best):
            best[team[1]] = found
    return (sorted(best.values(), key=order), failed, today)

def fit_font(c, s, max_w, fonts):
    for font in fonts:
        if c.text_width(s, font) <= max_w:
            return font
    return fonts[-1]

def clip(c, s, max_w):
    for n in range(len(s), 0, -1):
        if c.text_width(s[:n], "4x5") <= max_w:
            return s[:n]
    return ""

def badge(c, x, side, league):
    key = league + "_" + side["abbr"]
    if key in LOGOS:
        c.image(LOGOS[key], x, 3, w=28, h=22)
        return
    c.rect(x, 3, x + 27, 24, fill=side["color"], outline="white")
    font = fit_font(c, side["abbr"], 24, ["7x12", "5x7", "4x5"])
    y = {"7x12": 8, "5x7": 11, "4x5": 12}[font]
    c.text_stroke(side["abbr"], x + 14, y, font, "white", stroke="black", align="center")

def labels(g, today):
    day, minute = g["start"]
    if g["state"] == "pre":
        if day == today:
            top = "TODAY"
        else:
            md = month_day(day)
            top = WEEKDAYS[(day + 4) % 7] + " " + str(md[0]) + "/" + str(md[1])
        hour = (minute // 60) % 12 or 12
        mins = ("0" if minute % 60 < 10 else "") + str(minute % 60)
        mid = str(hour) + ":" + mins + ("A" if minute < 720 else "P")
        if "TBD" in g["detail"]:
            mid = "TBD"
        elif "POSTPONED" in g["detail"]:
            mid = "PPD"
        return (top, mid)
    parts = g["detail"].split(" - ")
    top = parts[1] + " " + parts[0] if len(parts) == 2 else g["detail"]
    mid = g["away"]["score"] + "-" + g["home"]["score"]
    if "POSTPONED" in g["detail"]:
        mid = "PPD"
    return (top, mid)

def message(c, line1, line2, color):
    c.fill("black")
    c.text("PHILLY SCORES", 64, 2, font="4x5", color="#AAAAAA", align="center")
    c.text(line1, 64, 11, font="5x7", color=color, align="center")
    c.text(line2, 64, 22, font="5x7", color="white", align="center")

def draw_page(c, ctx, index):
    games, failed, today = load_games(ctx)
    if not games and failed:
        message(c, "NO SCORES", "RETRYING", "red")
        return
    if not games:
        message(c, "ALL CLEAR", "NO GAMES SET", "green")
        return
    # With fewer than 3 games, pages repeat rather than go blank.
    g = games[index % len(games)]
    c.fill("black")
    badge(c, 6, g["away"], g["team"][1])
    badge(c, 94, g["home"], g["team"][1])
    top, mid = labels(g, today)
    top_color = "green" if g["state"] == "in" else "#AAAAAA"
    c.text(clip(c, top, 54), 64, 3, font="4x5", color=top_color, align="center")
    font = fit_font(c, mid, 54, ["10x16", "7x12", "5x7", "4x5"])
    y = {"10x16": 9, "7x12": 11, "5x7": 13, "4x5": 14}[font]
    c.text(mid, 64, y, font=font, color="white", align="center")
    c.text(g["team"][0], 64, 26, font="4x5", color="#AAAAAA", align="center")

def game1(c, ctx):
    draw_page(c, ctx, 0)

def game2(c, ctx):
    draw_page(c, ctx, 1)

def game3(c, ctx):
    draw_page(c, ctx, 2)
