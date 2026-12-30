# Nebraska Sports, 192x32.
#
# DESIGN. A broadcast score bug. Nebraska is always the left logo and the
# opponent the right one, both nearly full height on a bar of team color. The
# 112px between them holds three rows: the sport, one big hero (the start time
# before a game, the score during and after), and the opponent's name.

ESPN = "https://site.api.espn.com/apis/site/v2/sports/"

# ESPN numbers teams separately in baseball and softball: 158 is Nebraska in the
# other sports, but Bethune-Cookman in baseball.
SPORTS = {
    "football": {"path": "football/college-football", "id": "158", "label": "FOOTBALL"},
    "men's basketball": {"path": "basketball/mens-college-basketball", "id": "158", "label": "MEN'S BASKETBALL"},
    "women's basketball": {"path": "basketball/womens-college-basketball", "id": "158", "label": "WOMEN'S BASKETBALL"},
    "baseball": {"path": "baseball/college-baseball", "id": "99", "label": "BASEBALL"},
    "softball": {"path": "baseball/college-softball", "id": "511", "label": "SOFTBALL"},
    "volleyball": {"path": "volleyball/womens-college-volleyball", "id": "158", "label": "VOLLEYBALL"},
}

# Bundled logos, at most 28x28: [file, width, height, bar color]. Keyed by ESPN
# abbreviation, which stays the same across sports. Others get a lettered tile.
LOGOS = {
    "NEB": ["neb.png", 28, 28, "#E31937"],
    "FLA": ["fla.png", 28, 18, "#FA4616"],
    "ILL": ["ill.png", 19, 28, "#FF5F05"],
    "IU": ["iu.png", 22, 28, "#C8102E"],
    "IOWA": ["iowa.png", 28, 18, "#FCD116"],
    "MD": ["md.png", 26, 28, "#CE1126"],
    "MSU": ["msu.png", 24, 28, "#1E8A5A"],
    "MICH": ["mich.png", 28, 20, "#FFCB05"],
    "MINN": ["minn.png", 28, 17, "#FAB41C"],
    "NU": ["nu.png", 18, 28, "#6A45C8"],
    "OSU": ["osu.png", 28, 28, "#CE1838"],
    "ORE": ["ore.png", 28, 23, "#00A850"],
    "PSU": ["psu.png", 28, 19, "#2A5CC8"],
    "PUR": ["pur.png", 28, 15, "#CEB888"],
    "RUTG": ["rutg.png", 28, 25, "#CE0E2D"],
    "UCLA": ["ucla.png", 28, 14, "#2774AE"],
    "USC": ["usc.png", 19, 28, "#FFC72C"],
    "WASH": ["wash.png", 28, 19, "#6A35B8"],
    "WIS": ["wis.png", 28, 28, "#D01020"],
}

SCARLET = "#E31937"
GRAY = "#8A94A8"
AMBER = "#E8B04A"
GREEN = "green"

EDGE_L = 10       # scroll safe zone is x 10-181
EDGE_R = 181
LOGO = 28
MID_L = 41        # the middle column between the logos
MID_R = 150
MID_W = MID_R - MID_L + 1
MID = 96
HERO = "10x16_bold"
HERO_Y = 9

DAYS = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
ACCENTS = {"á": "a", "à": "a", "ã": "a", "é": "e", "è": "e", "í": "i", "ñ": "n", "ó": "o", "ö": "o", "ú": "u", "ü": "u", "ʻ": "'", "’": "'", "É": "E"}

# ---------- data ----------

def clean(v):
    s = str(v) if v != None else ""
    for a in ACCENTS:
        s = s.replace(a, ACCENTS[a])
    return s.upper().strip()

def first_comp(ev):
    comps = ev.get("competitions") or [{}]
    return comps[0]

def game_state(ev):
    status = first_comp(ev).get("status") or {}
    return (status.get("type") or {}).get("state", "")

def pick_game(events, mode):
    live = [e for e in events if game_state(e) == "in"]
    pre = [e for e in events if game_state(e) == "pre"]
    post = [e for e in events if game_state(e) == "post"]
    if mode == "Next Game":
        return pre[0] if pre else None
    if mode == "Recent Results":
        return post[-1] if post else None
    if live:
        return live[0]
    if pre:
        return pre[0]
    return post[-1] if post else None

def score_of(team):
    s = team.get("score")
    if type(s) == "dict":
        s = s.get("displayValue")
    return clean(s)

def rank_of(team):
    r = (team.get("curatedRank") or {}).get("current") or 99   # 99 = unranked
    return "#" + str(int(r)) + " " if r <= 25 else ""

def tv_of(comp):
    for b in comp.get("broadcasts") or []:
        name = clean((b.get("media") or {}).get("shortName"))
        if name:
            return name
    return ""

def day_number(y, m, d):
    # days since 1970-01-01
    y = y - 1 if m <= 2 else y
    era = y // 400
    yoe = y - era * 400
    doy = (153 * (m - 3 if m > 2 else m + 9) + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468

def start_parts(ev, detail, now):
    # detail is "12/31 - 12:00 PM EST", or "TBD" with the date only in ev["date"].
    # Returns [day word, date, time, AM/PM, zone].
    iso = str(ev.get("date", ""))
    if len(iso) < 13:
        return ["", "", "TBD", "", ""]
    y, m, d, hour = int(iso[0:4]), int(iso[5:7]), int(iso[8:10]), int(iso[11:13])
    bits = detail.split(" - ")
    words = bits[1].split(" ") if len(bits) == 2 else []
    timed = len(words) == 3 and "/" in bits[0]
    # a TBD game is stored as midnight Eastern: 04Z in summer, 05Z in winter
    off = (4 if words[2] == "EDT" else 5) if timed else min(hour, 5)
    day = day_number(y, m, d) - (1 if hour < off else 0)
    ahead = day - (now.unix - off * 3600) // 86400
    word = "TODAY" if ahead == 0 else DAYS[(day + 3) % 7]
    if timed:
        return [word, bits[0], words[0], words[1], "ET"]
    return [word, str(m) + "/" + str(d), "TBD", "", ""]

# ---------- drawing ----------

def fit(c, text, fonts, maxw):
    # largest font that fits; if none does, clip the text in the smallest
    for f in fonts:
        if c.text_width(text, font = f) <= maxw:
            return [text, f]
    f = fonts[-1]
    for _ in range(len(text)):
        if c.text_width(text, font = f) <= maxw:
            break
        text = text[:-1]
    return [text.strip(), f]

def fit_center(c, text, cx, y, fonts, maxw, color):
    t, f = fit(c, text, fonts, maxw)
    if t:
        # 4x5 sits 1px lower so it shares a middle with 5x7
        dy = 1 if f == "4x5" and fonts[0] == "5x7" else 0
        c.text(t, cx - c.text_width(t, font = f) // 2, y + dy, font = f, color = color)

def team_mark(c, abbr, x):
    logo = LOGOS.get(abbr)
    if logo:
        name, w, h, bar = logo
        c.image(name, x + (LOGO - w) // 2, 1 + (LOGO - h) // 2)
    else:
        bar = GRAY
        c.rect(x, 4, x + LOGO - 1, 25, fill = "#1A2030", outline = GRAY)
        fit_center(c, abbr, x + LOGO // 2, 11, ["6x8", "5x7", "4x5"], LOGO - 4, "white")
    c.rect(x, 30, x + LOGO - 1, 31, fill = bar)

def sport_row(c, label, live):
    # 12px narrower than the column, so the live dot clears the logo
    fonts = ["5x7", "4x5"]
    t, f = fit(c, label, fonts, MID_W - 12)
    fit_center(c, label, MID, 0, fonts, MID_W - 12, SCARLET)
    if live:
        x = MID - c.text_width(t, font = f) // 2
        c.rect(x - 5, 2, x - 3, 4, fill = GREEN)

def start_hero(c, parts):
    word, date, clock, ampm, zone = parts
    dw = max(c.text_width(word, font = "5x7"), c.text_width(date, font = "5x7"))
    cw = c.text_width(clock, font = HERO)
    total = dw + 6 + cw + (3 + 11 if ampm else 0)
    x = MID - total // 2
    c.text(word, x, HERO_Y, font = "5x7", color = GREEN if word == "TODAY" else AMBER)
    c.text(date, x, HERO_Y + 8, font = "5x7", color = "white")
    x += dw + 6
    c.text(clock, x, HERO_Y, font = HERO, color = "white")
    if ampm:
        c.text(ampm, x + cw + 3, HERO_Y, font = "5x7", color = "white")
        c.text(zone, x + cw + 3, HERO_Y + 8, font = "5x7", color = GRAY)

def score_hero(c, ours, theirs, top, bottom, top_color, bottom_color, dim_ours, dim_theirs):
    # 3-digit scores are 32px, which leaves 46px for the two status lines
    fit_center(c, ours, MID_L + 16, HERO_Y, [HERO, "5x7"], 32, GRAY if dim_ours else "white")
    fit_center(c, theirs, MID_R - 15, HERO_Y, [HERO, "5x7"], 32, GRAY if dim_theirs else "white")
    fit_center(c, top, MID, HERO_Y, ["5x7", "4x5"], 42, top_color)
    fit_center(c, bottom, MID, HERO_Y + 8, ["5x7", "4x5"], 42, bottom_color)

def name_row(c, prefix, rank, name, tv):
    # drop the TV network, then the ranking, before clipping a long name
    text = prefix + rank + name
    if tv and c.text_width(text, font = "4x5") + 7 + c.text_width(tv, font = "4x5") <= MID_W:
        w = c.text_width(text, font = "4x5")
        x = MID - (w + 7 + c.text_width(tv, font = "4x5")) // 2
        c.text(text, x, 26, font = "4x5", color = "white")
        c.text(tv, x + w + 7, 26, font = "4x5", color = AMBER)
        return
    if c.text_width(text, font = "4x5") > MID_W:
        text = prefix + name
    fit_center(c, text, MID, 26, ["4x5"], MID_W, "white")

def message(c, title, sub, color):
    team_mark(c, "NEB", EDGE_L)
    cx = (MID_L + EDGE_R) // 2
    w = EDGE_R - MID_L + 1
    fit_center(c, title, cx, 5, ["7x12", "6x8", "5x7"], w, color)
    fit_center(c, sub, cx, 21, ["5x7", "4x5"], w, GRAY)

def draw_game(c, sport, ev, now):
    info = SPORTS[sport]
    comp = first_comp(ev)
    us, them = None, None
    for t in comp.get("competitors") or []:
        if str((t.get("team") or {}).get("id", "")) == info["id"]:
            us = t
        else:
            them = t
    us = us or {}
    them = them or {}
    team = them.get("team") or {}
    abbr = clean(team.get("abbreviation")) or "TBD"
    name = clean(team.get("shortDisplayName")) or abbr
    state = game_state(ev)
    detail = clean(((comp.get("status") or {}).get("type") or {}).get("shortDetail"))
    away = us.get("homeAway") == "away" and not comp.get("neutralSite")

    team_mark(c, "NEB", EDGE_L)
    team_mark(c, abbr, EDGE_R - LOGO + 1)
    sport_row(c, info["label"], state == "in")

    ours, theirs = score_of(us), score_of(them)
    if state == "pre":
        start_hero(c, start_parts(ev, detail, now))
    elif not ours or not theirs:
        # postponed or canceled: there is no score to show
        fit_center(c, detail or "NO SCORE", MID, HERO_Y + 3, ["7x12", "6x8", "5x7", "4x5"], MID_W, AMBER)
    elif state == "in":
        # "4:12 - 3RD" or "TOP 5TH": two short lines either way
        bits = detail.split(" - ", 1) if " - " in detail else detail.split(" ", 1)
        score_hero(c, ours, theirs, bits[0], bits[1] if len(bits) > 1 else "", GREEN, GREEN, False, False)
    else:
        won, lost = us.get("winner") == True, them.get("winner") == True
        result = "WIN" if won else ("LOSS" if lost else "TIE")
        score_hero(c, ours, theirs, detail, result, GRAY, GREEN if won else (SCARLET if lost else "white"), lost, won)

    name_row(c, "AT " if away else "VS ", rank_of(them), name, tv_of(comp) if state != "post" else "")

def main(c, ctx):
    c.fill("black")

    raw = ctx.inputs.get("setting1", "football")
    picked = raw if type(raw) == "list" else str(raw).split(",")
    sports = [str(s).strip().lower() for s in picked]
    sports = [s for s in sports if s in SPORTS] or ["football"]
    mode = ctx.inputs.get("setting2", "Live / Today")

    games = []
    online = False
    for sport in sports:
        info = SPORTS[sport]
        # ttl matches the manifest refresh
        res = http.get(ESPN + info["path"] + "/teams/" + info["id"] + "/schedule", ttl_seconds = 300)
        if res["status_code"] != 200 or type(res["json"]) != "dict":
            continue
        online = True
        ev = pick_game(res["json"].get("events") or [], mode)
        if ev:
            games.append([sport, ev])

    if not games:
        if not online:
            message(c, "SCORES OFFLINE", "TRYING AGAIN SOON", AMBER)
        elif mode == "Recent Results":
            message(c, "NO RESULTS YET", "GO BIG RED", "white")
        else:
            message(c, "NO GAMES SET", "GO BIG RED", "white")
        return

    # several sports take turns, one per 300s refresh
    sport, ev = games[(ctx.now.unix // 300) % len(games)]
    draw_game(c, sport, ev, ctx.now)
