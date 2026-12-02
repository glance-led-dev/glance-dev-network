# NFL Playoff Race (192x32)
#
# One conference per app instance (input: AFC or NFC) - add the app twice
# for both. Two modes, picked from the calendar and ESPN's playoff games:
#
#   page         race (regular season)          postseason
#   intro        if the season ended today      playoffs / champion
#   leaders      seeds 1-4 (division leaders)   seeds 1-4
#   wildcards    seeds 5-7                      Wild Card Round
#   first_round  Wild Card Round matchups       Divisional Round
#   hunt         seeds 8-10, games back of 7    conference title game
#   top_seed     No. 1 seed race                Super Bowl
#   div1         East / North standings         East / North final
#   div2         South / West standings         South / West final
#
# Seeds and clinch marks come from ESPN's standings, so the order follows
# the NFL's tiebreakers. Marks: * No. 1 seed, Z division, Y wild card,
# X playoff berth, E eliminated.

STANDINGS_URL = "https://site.web.api.espn.com/apis/v2/sports/football/nfl/standings"
SCORES_URL = "https://site.api.espn.com/apis/site/v2/sports/football/nfl/scoreboard"
POST_WEEKS = [1, 2, 3, 5]
FEED_URL = "https://raw.githubusercontent.com/cdav23/nfl-playoff-race-data/feed/feed.json"
FEED_MIRROR = "https://cdn.jsdelivr.net/gh/cdav23/nfl-playoff-race-data@feed/feed.json"
FEED_TTL = 300

TEAM_COLORS = {
    "ARI": "#97233F", "ATL": "#A71930", "BAL": "#241773", "BUF": "#00338D", "CAR": "#0085CA", "CHI": "#0B162A",
    "CIN": "#FB4F14", "CLE": "#FF3C00", "DAL": "#003594", "DEN": "#FB4F14", "DET": "#0076B6", "GB": "#203731",
    "HOU": "#03202F", "IND": "#002C5F", "JAX": "#006778", "KC": "#E31837", "LAC": "#0080C6", "LAR": "#003594",
    "LV": "#A5ACAF", "MIA": "#008E97", "MIN": "#4F2683", "NE": "#002244", "NO": "#D3BC8D", "NYG": "#0B2265",
    "NYJ": "#125740", "PHI": "#004C54", "PIT": "#FFB612", "SEA": "#002244", "SF": "#AA0000", "TB": "#D50A0A",
    "TEN": "#4B92DB", "WSH": "#5A1414",
}

# Second team color, for banner stripes.
TEAM_ALT = {
    "ARI": "#FFB612", "ATL": "#000000", "BAL": "#9E7C0C", "BUF": "#C60C30", "CAR": "#101820", "CHI": "#C83803",
    "CIN": "#000000", "CLE": "#311D00", "DAL": "#869397", "DEN": "#002244", "DET": "#B0B7BC", "GB": "#FFB612",
    "HOU": "#A71930", "IND": "#A2AAAD", "JAX": "#D7A22A", "KC": "#FFB81C", "LAC": "#FFC20E", "LAR": "#FFA300",
    "LV": "#000000", "MIA": "#FC4C02", "MIN": "#FFC62F", "NE": "#C60C30", "NO": "#101820", "NYG": "#A71930",
    "NYJ": "#FFFFFF", "PHI": "#A5ACAF", "PIT": "#101820", "SEA": "#69BE28", "SF": "#B3995D", "TB": "#FF7900",
    "TEN": "#0C2340", "WSH": "#FFB612",
}

INK = "#F4F7FF"
DIM = "#6E7A94"
STRUCT = "#282828"
AMBER = "#E8B04A"
GOLD = "#F5C542"
GREEN = "#3FCF6E"
RED = "#E5484D"
CHIP = {"AFC": "#C8102E", "NFC": "#1D4ED8"}

PAD = 6
TILE_W = 9
NAME_GAP = 2
ROW_Y = [10, 21]
SMALL_Y = [8, 16, 24]
NAME_FONTS = ["5x7", "4x7"]

# Original pixel-art football for the intro card.
BALL = [
    "....bbbbbbbb....",
    "..bbbbbbbbbbbb..",
    ".bbbwbbbbbbwbbb.",
    "bbbbbwwwwwwbbbbb",
    "bbbbbwbwbwbbbbbb",
    "bbbbbwwwwwwbbbbb",
    ".bbbwbbbbbbwbbb.",
    "..bbbbbbbbbbbb..",
    "....bbbbbbbb....",
]
BALL_LEGEND = {"b": "#8B4A22", "w": "#F4F7FF"}
BALL_W = 16

# Original pixel-art Lombardi-style trophy for the champion banner.
TROPHY = [
    "....l....",
    "...lss...",
    "..lssss..",
    "..lssss..",
    "...sss...",
    "....s....",
    "....s....",
    "...lss...",
    "...lss...",
    "..lssss..",
    "..lssss..",
    ".lssssss.",
    ".ddddddd.",
    ".ddddddd.",
]
TROPHY_LEGEND = {"l": "#F4F7FF", "s": "#B8BEC9", "d": "#5E6470"}

# The fonts have no "@" or "*", so both are drawn: 5x5.
CHECK = ["......g", ".....g.", "g...g..", ".g.g...", "..g...."]
AT_SIGN = [".ggg.", "g.g.g", "g.ggg", "g....", ".ggg."]
STAR = ["..g..", "ggggg", ".ggg.", ".g.g.", "g...g"]

# Familiar short forms for nicknames too long for a tight column.
SHORT_NAMES = {"BUCCANEERS": "BUCS", "COMMANDERS": "WASH"}

# ---------- color helpers ----------

HEX = "0123456789ABCDEF"

def brightness(h):
    return (int(h[1:3], 16) * 299 + int(h[3:5], 16) * 587 + int(h[5:7], 16) * 114) // 1000

def lighten(h, pct):
    out = "#"
    for i in [1, 3, 5]:
        v = int(h[i:i + 2], 16)
        v = v + (255 - v) * pct // 100
        out += HEX[v // 16] + HEX[v % 16]
    return out

def team_color(a):
    return TEAM_COLORS.get(a, "#3A3F4B")

def ink_on(fill):
    return "black" if brightness(fill) > 150 else "white"

# ---------- dates (ET) ----------

DAY_NAMES = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]

def civil_from_days(z):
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

def days_from_civil(y, m, d):
    y = y - 1 if m <= 2 else y
    era = (y if y >= 0 else y - 399) // 400
    yoe = y - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def pad2(n):
    return str(n) if n >= 10 else "0" + str(n)

def iso_unix(iso):
    days = days_from_civil(int(iso[0:4]), int(iso[5:7]), int(iso[8:10]))
    return days * 86400 + int(iso[11:13]) * 3600 + int(iso[14:16]) * 60

def et_offset(unix):
    # Eastern daylight time from mid-March to early November, else standard.
    y, m, d = civil_from_days(unix // 86400)
    dst = (m > 3 and m < 11) or (m == 3 and d >= 8) or (m == 11 and d < 7)
    return (4 if dst else 5) * 3600

def et_day(unix):
    t = unix - et_offset(unix)
    return t // 86400

def et_clock(unix):
    t = unix - et_offset(unix)
    sod = t % 86400
    h = sod // 3600
    hh = h % 12
    if hh == 0:
        hh = 12
    mins = (sod % 3600) // 60
    return str(hh) + (":" + pad2(mins) if mins else "") + ("A" if h < 12 else "P")

def weekday(unix):
    return DAY_NAMES[(et_day(unix) + 3) % 7]

# ---------- data ----------

def season_of(ctx):
    # The NFL season named for the year it starts: Jan-Jul belong to the
    # previous year's season.
    t = ctx.now.unix - et_offset(ctx.now.unix)
    y, m, d = civil_from_days(t // 86400)
    return y if m >= 8 else y - 1, m

def load_standings(season, conf):
    resp = http.get(STANDINGS_URL, params = {"level": "3", "season": str(season)}, ttl_seconds = 1800)
    if resp["status_code"] != 200 or resp["json"] == None:
        return None
    out = {"teams": [], "divs": [], "played": 0, "all_seeds": {}}
    for cf in resp["json"].get("children", []):
        if cf.get("abbreviation") != conf:
            for dv in cf.get("children", []):
                for e in (dv.get("standings") or {}).get("entries", []):
                    for s in e.get("stats", []):
                        if s.get("name") == "playoffSeed":
                            out["all_seeds"][str(e["team"]["abbreviation"])] = int(s["value"])
            continue
        for dv in cf.get("children", []):
            rows = []
            for e in (dv.get("standings") or {}).get("entries", []):
                st = {}
                for s in e.get("stats", []):
                    st[s.get("name")] = s
                t = {
                    "abbr": str(e["team"]["abbreviation"]),
                    "nick": str(e["team"]["shortDisplayName"]).upper(),
                    "seed": int(st["playoffSeed"]["value"]) if "playoffSeed" in st else 99,
                    "w": int(st["wins"]["value"]) if "wins" in st else 0,
                    "l": int(st["losses"]["value"]) if "losses" in st else 0,
                    "t": int(st["ties"]["value"]) if "ties" in st else 0,
                    "rec": st["overall"]["displayValue"] if "overall" in st else "",
                    "streak": st["streak"]["displayValue"] if "streak" in st else "",
                    "div": str(dv.get("abbreviation", "")),
                    "clinch": st["clincher"]["displayValue"] if "clincher" in st else "",
                }
                out["played"] += t["w"] + t["l"] + t["t"]
                rows.append(t)
                out["teams"].append(t)
            out["divs"].append((str(dv.get("abbreviation", "")), rows))
    out["teams"] = sorted(out["teams"], key = lambda t: t["seed"])
    return out if out["teams"] else None

def parse_game(e, now):
    comps = e.get("competitions") or []
    if not comps:
        return None
    c = comps[0]
    side = {}
    for k in c.get("competitors") or []:
        tm = k.get("team") or {}
        side[k.get("homeAway")] = {"abbr": str(tm.get("abbreviation", "")), "nick": str(tm.get("shortDisplayName", "")).upper(),
                                   "score": str(k.get("score", ""))}
    if "home" not in side or "away" not in side:
        return None
    st = c.get("status") or {}
    kind = st.get("type") or {}
    start = iso_unix(str(e.get("date", "1970-01-01T00:00Z")))
    state = str(kind.get("state", "pre"))
    if start > now:
        state = "pre"     # a rewound render never sees later results
    notes = c.get("notes") or [{}]
    return {
        "home": side["home"], "away": side["away"], "start": start, "state": state,
        "period": st.get("period", 0), "detail": str(kind.get("shortDetail", "")).upper(),
        "note": str((notes[0] or {}).get("headline", "")).upper(),
    }

def load_post(season, now):
    games = []
    for wk in POST_WEEKS:
        resp = http.get(SCORES_URL, params = {"seasontype": "3", "week": str(wk), "dates": str(season)}, ttl_seconds = 300)
        if resp["status_code"] != 200 or resp["json"] == None:
            continue
        for e in resp["json"].get("events", []):
            g = parse_game(e, now)
            if g != None and "PRO BOWL" not in g["note"]:
                games.append(g)
    return games

def load_opener(season):
    # next season's first regular-season game: kickoff time and matchup
    resp = http.get(SCORES_URL, params = {"seasontype": "2", "week": "1", "dates": str(season)}, ttl_seconds = 21600)
    if resp["status_code"] != 200 or resp["json"] == None:
        return None
    first = None
    for e in resp["json"].get("events", []):
        if first == None or str(e.get("date", "")) < str(first.get("date", "")):
            first = e
    if first == None:
        return None
    return {"start": iso_unix(str(first.get("date"))), "matchup": str(first.get("shortName", "")).upper()}

def week_label(season):
    sb = http.get(SCORES_URL, ttl_seconds = 1800)
    if sb["status_code"] != 200 or sb["json"] == None:
        return ""
    j = sb["json"]
    if (j.get("season") or {}).get("year") != season or (j.get("season") or {}).get("type") != 2:
        return ""
    n = (j.get("week") or {}).get("number")
    return "" if n == None else "WEEK " + str(n)

def model(ctx):
    conf = ctx.inputs.get("conference", "AFC")
    if conf not in CHIP:
        conf = "AFC"
    season, month = season_of(ctx)
    d = load_standings(season, conf)
    if d != None and d["played"] == 0:
        # Before the new season kicks off, last season's playoffs.
        season -= 1
        month = 1
        d = load_standings(season, conf)
    if d == None:
        return None
    d["conf"] = conf
    d["season"] = season
    d["seed_of"] = dict(d["all_seeds"])
    for t in d["teams"]:
        d["seed_of"][t["abbr"]] = t["seed"]
    post = load_post(season, ctx.now.unix) if month < 8 else []
    d["post"] = post
    d["mode"] = "post" if any([g["state"] != "pre" for g in post]) else "race"
    d["week"] = week_label(season) if d["mode"] == "race" else ""
    d["offseason"] = winner(super_bowl(d)) != None
    d["opener"] = load_opener(season + 1) if d["offseason"] else None
    d["feed"] = load_feed() if d["mode"] == "race" else None
    return d

ROUND_ORDER = ["WILD CARD", "DIVISIONAL", "CHAMPIONSHIP", "SUPER BOWL"]

def round_ready(d, word):
    # a round's matchups count only once every earlier round is final
    for w in ROUND_ORDER[:ROUND_ORDER.index(word)]:
        for g in d["post"]:
            if w in g["note"] and g["state"] != "post":
                return False
    return True

def round_games(d, word, conf_only):
    out = []
    for g in d["post"]:
        if word in g["note"] and (not conf_only or g["note"].startswith(d["conf"])):
            out.append(g)
    return sorted(out, key = lambda g: g["start"])

def super_bowl(d):
    for g in d["post"]:
        if g["note"].startswith("SUPER BOWL"):
            return g
    return None

def sb_title(sb):
    # "SUPER BOWL LXI" from ESPN's game note
    words = sb["note"].split(" ") if sb != None else []
    return " ".join(words[:3]) if len(words) >= 3 else "SUPER BOWL"

def winner(g):
    if g == None or g["state"] != "post":
        return None
    hs, a = int(g["home"]["score"] or "0"), int(g["away"]["score"] or "0")
    return g["home"] if hs > a else g["away"]

def gb(t, ref):
    # games back of ref; a tie counts as half a win and half a loss
    v = ((ref["w"] - t["w"]) + (t["l"] - ref["l"])) / 2.0
    if v <= 0:
        return "-"
    s = str(v)
    return s[:-2] if s.endswith(".0") else s

# ---------- chrome ----------

def clip(c, text, font, maxw):
    t = str(text)
    if c.text_width(t, font) <= maxw:
        return t
    for k in range(len(t), 0, -1):
        if c.text_width(t[:k], font) <= maxw:
            return t[:k]
    return ""

def page_font(c, strings, maxw):
    for f in NAME_FONTS:
        ok = True
        for s in strings:
            if c.text_width(s, f) > maxw:
                ok = False
        if ok:
            return f
    return NAME_FONTS[-1]

def fit_name(c, team, maxw):
    # full nickname, else a familiar short form, else the abbreviation
    n = team["nick"]
    if c.text_width(n, NAME_FONTS[-1]) <= maxw:
        return n
    s = SHORT_NAMES.get(n)
    if s != None:
        return s
    return team["abbr"]

def chip(c, word, bg, x):
    w = c.text_width(word, "4x5") + 4
    c.round_rect(x, 0, x + w - 1, 6, 1, fill = bg)
    c.text(word, x + 2, 1, font = "4x5", color = ink_on(bg))
    return x + w

def header(c, d, title, meta = "", meta_color = DIM):
    x = chip(c, d["conf"], CHIP[d["conf"]], PAD)
    c.text(title, x + 3, 1, font = "4x5", color = INK)
    if meta != "":
        c.text(meta, c.width - PAD, 1, font = "4x5", color = meta_color, align = "right")

def message(c, head, sub, head_color):
    w = c.width - 2 * PAD
    c.text(clip(c, head, "5x7", w), c.width // 2, 12, font = "5x7", color = head_color, align = "center")
    c.text(clip(c, sub, "4x5", w), c.width // 2, 23, font = "4x5", color = DIM, align = "center")

def offline(c):
    message(c, "STANDINGS OFFLINE", "TRYING AGAIN SOON", AMBER)

def tile(c, x, y, h, team, label):
    fill = team_color(team)
    edge = lighten(fill, 45) if brightness(fill) < 64 else fill
    c.round_rect(x, y, x + TILE_W - 1, y + h - 1, 1, fill = fill, outline = edge)
    if label != "":
        font = "5x7" if h >= 9 and len(label) == 1 else "4x5"
        ty = y + (h - 7) // 2 if font == "5x7" else y + (h - 5) // 2
        c.text(label, x + TILE_W // 2, ty, font = font, color = ink_on(fill), align = "center")

def small_tile(c, x, y, team, label):
    tile(c, x, y, 7, team, "")
    if label != "":
        c.text(label, x + TILE_W // 2, y + 1, font = "4x5", color = ink_on(team_color(team)), align = "center")

def draw_at(c, cx, y, color):
    c.sprite(AT_SIGN, cx - 2, y, legend = {"g": color})

def draw_mark(c, t, x, y):
    # clinch mark after a name: drawn star for No. 1, else Z/Y/X, red E
    m = t["clinch"]
    if m == "":
        return
    if m == "*":
        c.sprite(STAR, x, y, legend = {"g": GOLD})
    else:
        c.text(m.upper()[:1], x, y, font = "4x5", color = RED if m == "e" else GREEN)

def mark_room(teams):
    # pixels to keep free after the names when any team carries a mark
    return 6 if any([t["clinch"] != "" for t in teams]) else 0

def seed_cell(c, x, y, t, label, maxw, font, color = INK):
    tile(c, x, y, 9, t["abbr"], label)
    nx = x + TILE_W + NAME_GAP
    name = clip(c, t["nick"], font, maxw)
    c.text(name, nx, y + 1, font = font, color = color)
    draw_mark(c, t, nx + c.text_width(name, font) + 1, y)

# ---------- intro ----------

def intro_card(c, kicker, hero, sub, sub_color):
    hw = c.text_width(hero, "10x16")
    x0 = max(PAD, (c.width - (BALL_W + 6 + hw)) // 2)
    hx = x0 + BALL_W + 6
    c.sprite(BALL, x0, 10, legend = BALL_LEGEND)
    c.text(kicker, hx, 1, font = "4x5", color = DIM)
    c.text(hero, hx, 8, font = "10x16", color = INK)
    c.text(sub, c.width // 2, 26, font = "4x5", color = sub_color, align = "center")

def post_stage(d):
    sb = super_bowl(d)
    if sb != None and sb["state"] != "pre":
        return sb_title(sb)
    for word, label in (("CHAMPIONSHIP", "CONFERENCE TITLE GAMES"), ("DIVISIONAL", "DIVISIONAL ROUND"), ("WILD CARD", "WILD CARD ROUND")):
        if any([g["state"] != "pre" for g in round_games(d, word, False)]):
            return label
    return "PLAYOFFS"

def c_intro(c, ctx):
    d = model(ctx)
    conf = ctx.inputs.get("conference", "AFC")
    if d == None:
        intro_card(c, "NFL " + conf, "PLAYOFF RACE", "STANDINGS OFFLINE", AMBER)
        return
    kicker = "NFL " + str(d["season"]) + " " + d["conf"]
    if d["mode"] == "race":
        intro_card(c, kicker + ("  " + d["week"] if d["week"] else ""), "PLAYOFF RACE", "IF THE SEASON ENDED TODAY", DIM)
        return
    sb = super_bowl(d)
    champ = winner(sb)
    if champ != None:
        intro_card(c, "NFL " + str(d["season"]), "CHAMPIONS", champ["nick"] + " WIN " + sb_title(sb), GOLD)
        return
    intro_card(c, kicker, "PLAYOFFS", post_stage(d), GOLD)

# ---------- race pages ----------

def c_leaders(c, ctx):
    # Seeds 1-4: the division leaders; No. 1 gets the only bye.
    # Offseason: the champion's banner.
    d = model(ctx)
    if not d:
        return offline(c)
    if d["offseason"]:
        return champion_banner(c, d)
    header(c, d, "DIVISION LEADERS", d["week"])
    lead = d["teams"][:4]
    room = 50 - mark_room(lead)
    font = page_font(c, [t["nick"] for t in lead], room)
    for i, t in enumerate(lead):
        x = PAD + (i % 2) * 94
        y = ROW_Y[i // 2]
        seed_cell(c, x, y, t, str(t["seed"]), room, font)
        c.text(t["div"], x + 86, y + 2, font = "4x5", color = DIM, align = "right")

def race_wildcards(c, d):
    # Seeds 5-7 across one row, record under each name.
    header(c, d, "WILD CARDS", d["week"])
    teams = d["teams"][4:7]
    room = 46 - mark_room(teams)
    font = page_font(c, [t["nick"] for t in teams], room)
    for i, t in enumerate(teams):
        x = PAD + i * 62
        seed_cell(c, x, 10, t, str(t["seed"]), room, font)
        c.text(t["rec"], x + TILE_W + NAME_GAP, 22, font = "4x5", color = DIM)

def race_first_round(c, d):
    # Wild Card Round if the season ended today: 7 @ 2, 6 @ 3, 5 @ 4.
    s = d["teams"]
    header(c, d, "WILD CARD ROUND", "BYE: " + s[0]["nick"], GOLD)
    font = page_font(c, [t["nick"] for t in s[1:7]], 66)
    pairs = [(7, 2), (6, 3), (5, 4)]
    # home teams sit flush right; the @ goes midway between the two columns
    hw = max([c.text_width(clip(c, s[hi - 1]["nick"], font, 66), font) for _, hi in pairs])
    aw = max([c.text_width(clip(c, s[lo - 1]["nick"], font, 66), font) for lo, _ in pairs])
    hx = c.width - PAD - hw - NAME_GAP - TILE_W
    ax = (PAD + TILE_W + NAME_GAP + aw + hx) // 2
    for i, (lo, hi) in enumerate(pairs):
        y = SMALL_Y[i]
        a, b = s[lo - 1], s[hi - 1]
        small_tile(c, PAD, y, a["abbr"], str(lo))
        c.text(clip(c, a["nick"], font, 66), PAD + TILE_W + NAME_GAP, y, font = font, color = INK)
        draw_at(c, ax, y + 1, DIM)
        small_tile(c, hx, y, b["abbr"], str(hi))
        c.text(clip(c, b["nick"], font, 66), hx + TILE_W + NAME_GAP, y, font = font, color = INK)

def stat_rows(c, d, title, teams, ref):
    header(c, d, title)
    right = c.width - PAD
    c.text("W-L", 112, 1, font = "4x5", color = DIM, align = "right")
    c.text("GB", 138, 1, font = "4x5", color = DIM, align = "right")
    c.text("STRK", right, 1, font = "4x5", color = DIM, align = "right")
    font = page_font(c, [t["nick"] for t in teams], 60)
    for i, t in enumerate(teams[:3]):
        y = SMALL_Y[i]
        small_tile(c, PAD, y, t["abbr"], str(t["seed"]))
        name = clip(c, t["nick"], font, 60)
        c.text(name, PAD + TILE_W + NAME_GAP, y, font = font, color = INK)
        draw_mark(c, t, PAD + TILE_W + NAME_GAP + c.text_width(name, font) + 1, y)
        c.text(t["rec"], 112, y + 1, font = "4x5", color = DIM, align = "right")
        c.text(gb(t, ref), 138, y, font = "5x7", color = INK, align = "right")
        sk = t["streak"]
        c.text(sk, right, y + 1, font = "4x5", color = GREEN if sk.startswith("W") else (RED if sk.startswith("L") else DIM), align = "right")

def division_pair(c, d, names):
    header(c, d, names[0] + " / " + names[1])
    for k, name in enumerate(names):
        rows = []
        for dv in d["divs"]:
            if dv[0] == name:
                rows = dv[1]
        x = PAD + k * 94
        for i, t in enumerate(rows[:4]):
            y = 8 + i * 6
            tile(c, x, y, 5, t["abbr"], "")
            col = INK if i == 0 else DIM
            # a short form only when name + mark would crowd the record
            room = 86 - c.text_width(t["rec"], "4x5") - 3 - TILE_W - 2 - (6 if t["clinch"] != "" else 0)
            name_txt = t["nick"]
            if c.text_width(name_txt, "4x5") > room and SHORT_NAMES.get(name_txt) != None:
                name_txt = SHORT_NAMES[name_txt]
            name_txt = clip(c, name_txt, "4x5", room)
            c.text(name_txt, x + TILE_W + 2, y, font = "4x5", color = col)
            draw_mark(c, t, x + TILE_W + 3 + c.text_width(name_txt, "4x5"), y)
            c.text(t["rec"], x + 86, y, font = "4x5", color = col, align = "right")
    c.line(97, 8, 97, 31, STRUCT)

# ---------- postseason pages ----------

def game_status(g, now):
    if g["state"] == "post":
        return "FINAL", DIM
    if g["state"] == "in":
        det = g["detail"]
        if "HALF" in det:
            return "HALF", GREEN
        p = g["period"]
        return ("OT" if p > 4 else "Q" + str(p)), GREEN
    if et_day(g["start"]) == et_day(now):
        return et_clock(g["start"]), INK
    return weekday(g["start"]), DIM

def game_row(c, d, g, y, font, now):
    # lower seed @ higher seed, scores, status: winner green, loser dimmed
    w = winner(g)
    seed = d["seed_of"]
    for side, x, score_x in ((g["away"], PAD, 78), (g["home"], 87, 159)):
        col = INK if w == None else (GREEN if w["abbr"] == side["abbr"] else DIM)
        s = seed.get(side["abbr"])
        small_tile(c, x, y, side["abbr"], str(s) if s != None and s < 10 else "")
        c.text(fit_name(c, side, 46), x + TILE_W + NAME_GAP, y, font = font, color = col)
        if g["state"] != "pre":
            c.text(side["score"], score_x, y, font = "5x7", color = col, align = "right")
    draw_at(c, 83, y + 1, DIM)
    if g["state"] != "post":
        st, sc = game_status(g, now)
        c.text(st, c.width - PAD, y + 1, font = "4x5", color = sc, align = "right")

def round_page(c, d, title, word, now, empty):
    games = round_games(d, word, True)
    done = len(games) > 0 and all([g["state"] == "post" for g in games])
    header(c, d, title, "FINAL" if done else "", GOLD)
    known = [g for g in games if g["home"]["abbr"] in TEAM_COLORS and g["away"]["abbr"] in TEAM_COLORS] if round_ready(d, word) else []
    if not known:
        return message(c, "NOT SET YET", empty, INK)
    names = []
    for g in known:
        names.append(fit_name(c, g["away"], 46))
        names.append(fit_name(c, g["home"], 46))
    font = page_font(c, names, 46)
    for i, g in enumerate(known[:3]):
        game_row(c, d, g, SMALL_Y[i], font, now)

def board(c, d, chip_word, chip_color, title, g, now, empty):
    # one big game: two rows, scores at the right, status in the header
    x = chip(c, chip_word, chip_color, PAD)
    c.text(title, x + 3, 1, font = "4x5", color = INK)
    if g == None or g["home"]["abbr"] not in TEAM_COLORS or g["away"]["abbr"] not in TEAM_COLORS or not round_ready(d, "SUPER BOWL" if g["note"].startswith("SUPER BOWL") else "CHAMPIONSHIP"):
        return message(c, "NOT SET YET", empty, INK)
    st, sc = game_status(g, now)
    if g["state"] == "pre" and st in DAY_NAMES:
        st = st + " " + et_clock(g["start"])
    c.text(st, c.width - PAD, 1, font = "4x5", color = GOLD if st == "FINAL" else sc, align = "right")
    w = winner(g)
    for i, side in enumerate((g["away"], g["home"])):
        y = ROW_Y[i]
        col = INK if w == None else (GREEN if w["abbr"] == side["abbr"] else DIM)
        s = d["seed_of"].get(side["abbr"])
        tile(c, PAD, y, 9, side["abbr"], str(s) if s != None else "")
        c.text(side["nick"], PAD + TILE_W + NAME_GAP, y + 1, font = "5x7", color = col)
        if g["state"] != "pre":
            c.text(side["score"], c.width - PAD, y + 1, font = "5x7", color = col, align = "right")


# ---------- offseason pages ----------

def champion_banner(c, d):
    # The whole screen in the Super Bowl winner's colors.
    sb = super_bowl(d)
    champ = winner(sb)
    other = sb["away"] if champ["abbr"] == sb["home"]["abbr"] else sb["home"]
    fill = team_color(champ["abbr"])
    alt = TEAM_ALT.get(champ["abbr"], "#FFFFFF")
    dark = "#" + "".join([HEX[(int(fill[i:i + 2], 16) * 45 // 100) // 16] + HEX[(int(fill[i:i + 2], 16) * 45 // 100) % 16] for i in (1, 3, 5)])
    c.gradient_rect(0, 0, c.width - 1, c.height - 1, fill, dark, horizontal = True)
    c.rect(0, 0, c.width - 1, 1, fill = alt)
    c.rect(0, c.height - 2, c.width - 1, c.height - 1, fill = alt)
    c.sprite(TROPHY, 6, 9, legend = TROPHY_LEGEND)
    c.text(sb_title(sb) + " CHAMPIONS", 22, 4, font = "4x5", color = GOLD)
    name = champ["nick"]
    font = "10x16_bold" if c.text_width(name, "10x16_bold") <= 116 else "5x7"
    c.text_stroke(name, 22, 11 if font == "10x16_bold" else 15, font = font, color = INK, stroke = dark)
    hs, aws = int(sb["home"]["score"] or "0"), int(sb["away"]["score"] or "0")
    c.text(str(max(hs, aws)) + "-" + str(min(hs, aws)), c.width - PAD, 12, font = "5x7", color = INK, align = "right")
    c.text("V " + other["nick"], c.width - PAD, 21, font = "4x5", color = ink_on(fill), align = "right")

def road_to_title(c, d):
    # The champion's playoff run, round by round.
    sb = super_bowl(d)
    champ = winner(sb)
    fill = team_color(champ["abbr"])
    c.gradient_rect(0, 0, c.width - 1, 6, fill, "#000000")
    c.text("ROAD TO THE TITLE", 2, 1, font = "4x5", color = GOLD)
    c.text(champ["nick"], c.width - PAD, 1, font = "4x5", color = INK, align = "right")
    rows = []
    seed = d["seed_of"].get(champ["abbr"], 99)
    for word, label in (("WILD CARD", "WILD CARD"), ("DIVISIONAL", "DIVISIONAL"), ("CHAMPIONSHIP", "CONFERENCE"), ("SUPER BOWL", "SUPER BOWL")):
        mine = [g for g in d["post"] if word in g["note"] and champ["abbr"] in (g["home"]["abbr"], g["away"]["abbr"])]
        if mine:
            rows.append((label, mine[0]))
        elif word == "WILD CARD" and seed == 1:
            rows.append((label, None))
    for i, (label, g) in enumerate(rows[:4]):
        y = 8 + i * 6
        c.text(label, 2, y, font = "4x5", color = GOLD if label == "SUPER BOWL" else DIM)
        if g == None:
            c.text("BYE AS THE NO. 1 SEED", 58, y, font = "4x5", color = DIM)
            continue
        opp = g["away"] if g["home"]["abbr"] == champ["abbr"] else g["home"]
        s = d["seed_of"].get(opp["abbr"])
        small_tile(c, 58, y - 1, opp["abbr"], str(s) if s != None else "")
        c.text(opp["nick"], 58 + TILE_W + NAME_GAP, y, font = "4x5", color = INK)
        hs, aws = int(g["home"]["score"] or "0"), int(g["away"]["score"] or "0")
        c.text(str(max(hs, aws)) + "-" + str(min(hs, aws)), c.width - PAD, y, font = "4x5", color = GREEN, align = "right")

def countdown(c, d, ctx):
    # Days until next season's opener.
    c.fill("#000000")
    c.gradient_rect(0, 0, c.width - 1, c.height - 1, "#030A1A", "#0B2A5A", horizontal = False)
    nxt = d["season"] + 1
    c.text("SEE YOU IN " + str(nxt), 4, 3, font = "4x5", color = GOLD)
    op = d["opener"]
    if op == None:
        c.text("SCHEDULE COMING", 4, 12, font = "5x7", color = INK)
        c.text("KICKOFF IN SEPTEMBER", 4, 22, font = "4x5", color = DIM)
        return
    left = et_day(op["start"]) - et_day(ctx.now.unix)
    if left > 0:
        c.text_stroke(str(left), 4, 11, font = "10x16_bold", color = INK, stroke = "#030A1A")
        x = 8 + c.text_width(str(left), "10x16_bold")
        c.text("DAY TO" if left == 1 else "DAYS TO", x, 13, font = "4x5", color = DIM)
        c.text("KICKOFF", x, 20, font = "4x5", color = DIM)
    else:
        c.text("SEASON IS", 4, 12, font = "5x7", color = INK)
        c.text("UNDERWAY", 4, 21, font = "5x7", color = GREEN)
    c.line(104, 3, 104, 28, "#2E4A7A")
    c.text("KICKOFF", 110, 3, font = "4x5", color = DIM)
    y, m, dd = civil_from_days(et_day(op["start"]))
    months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
    c.text(weekday(op["start"]) + " " + months[m - 1] + " " + str(dd), 110, 10, font = "5x7", color = INK)
    c.text(op["matchup"].replace("@", "AT"), 110, 21, font = "4x5", color = "#6FA8DC")

# ---------- pages ----------

def c_wildcards(c, ctx):
    d = model(ctx)
    if not d:
        return offline(c)
    if d["mode"] == "post":
        return round_page(c, d, "WILD CARD ROUND", "WILD CARD", ctx.now.unix, "SEEDS SET AFTER WEEK 18")
    race_wildcards(c, d)

def c_first_round(c, ctx):
    d = model(ctx)
    if not d:
        return offline(c)
    if d["mode"] == "post":
        return round_page(c, d, "DIVISIONAL ROUND", "DIVISIONAL", ctx.now.unix, "AFTER THE WILD CARD ROUND")
    race_first_round(c, d)

def c_hunt(c, ctx):
    # Race: the next three teams behind the 7 seed. Postseason: the
    # conference title game.
    d = model(ctx)
    if not d:
        return offline(c)
    if d["mode"] == "post":
        games = round_games(d, "CHAMPIONSHIP", True)
        return board(c, d, d["conf"], CHIP[d["conf"]], "CHAMPIONSHIP", games[0] if games else None, ctx.now.unix, "AFTER THE DIVISIONAL ROUND")
    stat_rows(c, d, "IN THE HUNT", d["teams"][7:10], d["teams"][6])

def c_top_seed(c, ctx):
    # Race: the race for No. 1 and the only bye. Postseason: the Super Bowl.
    d = model(ctx)
    if not d:
        return offline(c)
    if d["mode"] == "post":
        sb = super_bowl(d)
        return board(c, d, "NFL", "#013369", sb_title(sb), sb, ctx.now.unix, "AFTER THE CONFERENCE TITLE GAMES")
    stat_rows(c, d, "NO. 1 SEED RACE", d["teams"][:3], d["teams"][0])

def c_div1(c, ctx):
    d = model(ctx)
    if not d:
        return offline(c)
    if d["offseason"]:
        return road_to_title(c, d)
    division_pair(c, d, ["EAST", "NORTH"])

def c_div2(c, ctx):
    d = model(ctx)
    if not d:
        return offline(c)
    if d["offseason"]:
        return countdown(c, d, ctx)
    division_pair(c, d, ["SOUTH", "WEST"])


# ---------- your team, standings only (weeks 1-3) ----------

def ordinal(n):
    return str(n) + {1: "ST", 2: "ND", 3: "RD"}.get(n if n < 20 else n % 10, "TH")

def team_game(season, week, abbr, now):
    # this team's game in a given regular-season week, or None (bye)
    resp = http.get(SCORES_URL, params = {"seasontype": "2", "week": str(week), "dates": str(season)}, ttl_seconds = 300)
    if resp["status_code"] != 200 or resp["json"] == None:
        return None
    for e in resp["json"].get("events", []):
        g = parse_game(e, now)
        if g != None and abbr in (g["home"]["abbr"], g["away"]["abbr"]):
            return g
    return None

def your_team_plain(c, ctx, d, abbr):
    ds = d
    if not any([t["abbr"] == abbr for t in d["teams"]]):
        other = "NFC" if d["conf"] == "AFC" else "AFC"
        ds = load_standings(d["season"], other)
        if ds == None or not any([t["abbr"] == abbr for t in ds["teams"]]):
            return offline(c)
        ds["conf"] = other
    t = [x for x in ds["teams"] if x["abbr"] == abbr][0]
    rows = []
    for name, r in ds["divs"]:
        if any([x["abbr"] == abbr for x in r]):
            rows = sorted(r, key = lambda x: x["seed"])
    place = [x["abbr"] for x in rows].index(abbr) + 1
    x = chip(c, ds["conf"], CHIP[ds["conf"]], PAD)
    c.text("YOUR TEAM", x + 3, 1, font = "4x5", color = INK)
    c.text("IF IT ENDED TODAY", c.width - PAD, 1, font = "4x5", color = DIM, align = "right")
    tile(c, PAD, 9, 9, abbr, "")
    c.text(t["nick"], PAD + TILE_W + NAME_GAP, 10, font = "5x7", color = INK)
    nx = PAD + TILE_W + NAME_GAP + c.text_width(t["nick"], "5x7") + 4
    c.text(t["rec"], nx, 11, font = "4x5", color = DIM)
    sk = t["streak"]
    if sk != "":
        c.text(sk, nx + c.text_width(t["rec"], "4x5") + 5, 11, font = "4x5", color = GREEN if sk.startswith("W") else (RED if sk.startswith("L") else DIM))
    inn = t["seed"] <= 7
    big = str(t["seed"]) if inn else "OUT"
    bx = c.width - PAD
    c.text(big, bx, 9, font = "10x16", color = (GOLD if t["seed"] == 1 else GREEN) if inn else RED, align = "right")
    label = "SEED"
    if not inn:
        seven = [x for x in ds["teams"] if x["seed"] == 7]
        back = gb(t, seven[0]) if seven else ""
        label = "TIEBREAK" if back == "-" else (back + " BACK" if back != "" else "")
    lx = bx - c.text_width(big, "10x16") - 3
    c.text(label, lx, 19, font = "4x5", color = DIM, align = "right")
    room = lx - c.text_width(label, "4x5") - 5 - PAD
    div = ds["conf"] + " " + t["div"].upper().replace(ds["conf"] + " ", "")
    if place == 1:
        opts = ["LEADS " + div, "LEADS DIV"]
    else:
        g1 = gb(t, rows[0])
        opts = [ordinal(place) + " IN " + div + ", " + g1 + " GB", ordinal(place) + " " + div + " " + g1 + " GB", ordinal(place) + " IN DIV, " + g1 + " GB"]
    line = opts[-1]
    for o in opts:
        if c.text_width(o, "4x5") <= room:
            line = o
            break
    c.text(line, PAD, 19, font = "4x5", color = DIM)
    w = d["week"].split(" ")[-1] if d["week"] != "" else ""
    if not w.isdigit():
        return
    now = ctx.now.unix
    g = team_game(d["season"], int(w), abbr, now)
    if g == None or g["state"] == "post":
        g = team_game(d["season"], int(w) + 1, abbr, now)
    if g == None:
        c.text("BYE WEEK", PAD, 26, font = "4x5", color = INK)
        return
    home = g["home"]["abbr"] == abbr
    opp = g["away"] if home else g["home"]
    mine = g["home"] if home else g["away"]
    if g["state"] == "in":
        lab = "LIVE " + ("VS " if home else "AT ") + opp["nick"] + "  " + mine["score"] + "-" + opp["score"] + "  " + g["detail"]
        c.text(clip(c, lab, "4x5", c.width - 2 * PAD), PAD, 26, font = "4x5", color = GREEN)
    else:
        lab = "NEXT: " + weekday(g["start"]) + (" VS " if home else " AT ") + opp["nick"] + "  " + et_clock(g["start"])
        c.text(clip(c, lab, "4x5", c.width - 2 * PAD), PAD, 26, font = "4x5", color = INK)

# ---------- odds pages (feed) ----------

def load_feed():
    # GitHub raw first; jsDelivr's copy (can lag) if GitHub is unreachable
    for url in (FEED_URL, FEED_MIRROR):
        resp = http.get(url, ttl_seconds = FEED_TTL)
        if resp["status_code"] == 200 and resp["json"] != None and resp["json"].get("v") == 1:
            return resp["json"]
    return None

# The LED fonts have no < or >, so those are drawn.
LT_GLYPH = {'4x5': ['..g', '.g.', 'g..', '.g.', '..g'], '5x7': ['...g', '..g.', '.g..', 'g...', '.g..', '..g.', '...g'], '10x16': ['.....gg', '....gg.', '...gg..', '..gg...', '..gg...', '.gg....', 'gg.....', '.gg....', '..gg...', '..gg...', '...gg..', '....gg.', '.....gg']}
GT_GLYPH = {'4x5': ['g..', '.g.', '..g', '.g.', 'g..'], '5x7': ['g...', '.g..', '..g.', '...g', '..g.', '.g..', 'g...'], '10x16': ['gg.....', '.gg....', '..gg...', '...gg..', '...gg..', '....gg.', '.....gg', '....gg.', '...gg..', '...gg..', '..gg...', '.gg....', 'gg.....']}
GLYPH_Y = {"4x5": 0, "5x7": 0, "10x16": 1}

def ptext_width(c, s, font):
    if s[:1] in ("<", ">"):
        return len(LT_GLYPH[font][0]) + 1 + c.text_width(s[1:], font)
    return c.text_width(s, font)

def ptext(c, s, x, y, font, color, align = "left"):
    if s[:1] not in ("<", ">"):
        c.text(s, x, y, font = font, color = color, align = align)
        return
    w = ptext_width(c, s, font)
    left = x - w if align == "right" else (x - w // 2 if align == "center" else x)
    g = (LT_GLYPH if s[0] == "<" else GT_GLYPH)[font]
    c.sprite(g, left, y + GLYPH_Y[font], legend = {"g": color})
    c.text(s[1:], left + len(g[0]) + 1, y, font = font, color = color)

def alive_pct(p, mark = ""):
    # a team not yet eliminated never shows a flat 0%
    t = pct_text(p, mark)
    return "<1%" if t == "0%" else t

def pct_text(p, mark = ""):
    if p == None:
        return "-"
    if mark in ("x", "y", "z", "*"):
        return "IN"
    if mark == "e":
        return "OUT"
    if p >= 99.5:
        return ">99%"
    if p > 0 and p < 0.5:
        return "<1%"
    return str(int(p + 0.5)) + "%"

def pct_color(p):
    if p == None:
        return DIM
    if p >= 75:
        return GREEN
    if p >= 25:
        return AMBER
    return RED

def fteam(d, abbr):
    return (d["feed"] or {}).get("teams", {}).get(abbr)

def leaders_odds(c, d):
    header(c, d, "DIVISION LEADERS", "DIV TITLE %")
    lead = d["teams"][:4]
    room = 44 - mark_room(lead)
    font = page_font(c, [t["nick"] for t in lead], room)
    for i, t in enumerate(lead):
        x = PAD + (i % 2) * 94
        y = ROW_Y[i // 2]
        seed_cell(c, x, y, t, str(t["seed"]), room, font)
        f = fteam(d, t["abbr"])
        p = f["dv"] if f else None
        ptext(c, pct_text(p, "y" if t["clinch"] in ("z", "*") else ""), x + 84, y + 1, font = "5x7", color = pct_color(p), align = "right")

def wildcards_odds(c, d):
    header(c, d, "WILD CARDS", "PLAYOFF %")
    teams = d["teams"][4:7]
    room = 46 - mark_room(teams)
    font = page_font(c, [t["nick"] for t in teams], room)
    for i, t in enumerate(teams):
        x = PAD + i * 62
        seed_cell(c, x, 10, t, str(t["seed"]), room, font)
        c.text(t["rec"], x + TILE_W + NAME_GAP, 22, font = "4x5", color = DIM)
        f = fteam(d, t["abbr"])
        p = f["mk"] if f else None
        ptext(c, pct_text(p, t["clinch"]), x + 56, 21, font = "5x7", color = pct_color(p), align = "right")

def hunt_odds(c, d):
    teams = d["teams"][7:10]
    ref = d["teams"][6]
    header(c, d, "IN THE HUNT")
    right = c.width - PAD
    c.text("W-L", 112, 1, font = "4x5", color = DIM, align = "right")
    c.text("GB", 138, 1, font = "4x5", color = DIM, align = "right")
    c.text("PLAYOFF", right, 1, font = "4x5", color = DIM, align = "right")
    font = page_font(c, [t["nick"] for t in teams], 60)
    for i, t in enumerate(teams):
        y = SMALL_Y[i]
        small_tile(c, PAD, y, t["abbr"], str(t["seed"]))
        name = clip(c, t["nick"], font, 60)
        c.text(name, PAD + TILE_W + NAME_GAP, y, font = font, color = INK)
        draw_mark(c, t, PAD + TILE_W + NAME_GAP + c.text_width(name, font) + 1, y)
        c.text(t["rec"], 112, y + 1, font = "4x5", color = DIM, align = "right")
        c.text(gb(t, ref), 138, y, font = "5x7", color = INK, align = "right")
        f = fteam(d, t["abbr"])
        p = f["mk"] if f else None
        ptext(c, alive_pct(p, t["clinch"]), right, y, font = "5x7", color = pct_color(p), align = "right")

def kick_label(iso):
    u = iso_unix(iso)
    return weekday(u) + " " + et_clock(u)

def big_game(c, d):
    # This week's game that moves the conference's playoff odds most.
    f = d["feed"]
    conf = d["conf"]
    best = None
    for g in f["games"]:
        if g["rare"]:
            continue
        w = 0.0
        for m in g["moves"]:
            if m["solid"] and f["teams"][m["t"]]["conf"] == conf:
                w += abs(m["if_h"] - m["if_a"])
        w = w * g["p_home"] * (100 - g["p_home"]) / 2500.0
        if best == None or w > best[0]:
            best = (w, g)
    header(c, d, "BIGGEST GAME", "" if best == None else "PLAYOFF ODDS", DIM)
    if best == None:
        return message(c, "NO GAMES LEFT", "THIS WEEK", INK)
    g = best[1]
    a, h = g["away"], g["home"]
    small_tile(c, PAD, 8, a, "")
    an = f["teams"][a]["nick"]
    c.text(an, PAD + TILE_W + NAME_GAP, 8, font = "5x7", color = INK)
    ax = PAD + TILE_W + NAME_GAP + c.text_width(an, "5x7")
    hn = f["teams"][h]["nick"]
    hx = c.width - PAD - c.text_width(hn, "5x7")
    c.text(hn, hx, 8, font = "5x7", color = INK)
    tx = hx - TILE_W - NAME_GAP
    small_tile(c, tx, 8, h, "")
    draw_at(c, tx - 5, 9, DIM)
    c.text(kick_label(g["date"]), (ax + tx - 8) // 2, 9, font = "4x5", color = DIM, align = "center")
    movers = [m for m in g["moves"] if m["solid"] and f["teams"][m["t"]]["conf"] == conf][:3]
    for i, (lab, key, team) in enumerate([("IF " + a + " WIN", "if_a", a), ("IF " + h + " WIN", "if_h", h)]):
        y = 18 + i * 7
        col = team_color(team)
        c.text(lab, PAD, y, font = "4x5", color = col if brightness(col) > 90 else lighten(col, 45))
        for k, m in enumerate(movers):
            x = 62 + k * 44
            c.text(m["t"], x, y, font = "4x5", color = DIM)
            p = m[key]
            ptext(c, pct_text(p), x + 38, y, font = "4x5", color = pct_color(p), align = "right")

LIST_Y = [8, 14, 20, 26]
VERBS = {"top_seed": "NO.1", "division": "DIV", "playoffs": "IN", "eliminated": "OUT"}

def scenario_rows(c, d, out):
    # This week's clinch (or elimination) scenarios, four rows, likeliest first.
    f = d["feed"]
    rows = [s for s in f["clinch"] if f["teams"][s["team"]]["conf"] == d["conf"] and (s["target"] == "eliminated") == out]
    rank = {"done": 0, "live": 1, "failed": 2}
    rows = sorted(rows, key = lambda s: (rank.get(s.get("status", "live"), 1), -s["chance"]))
    title = "ELIMINATION WATCH" if out else "CLINCH WATCH"
    if not rows:
        return watch_fallback(c, d, out, title)
    more = len(rows) - len(LIST_Y)
    header(c, d, title, ("+" + str(more) + " MORE") if more > 0 else "CHANCE", DIM)
    hit = RED if out else GREEN
    for i, s in enumerate(rows[:len(LIST_Y)]):
        y = LIST_Y[i]
        t = s["team"]
        st = s.get("status", "live")
        dead = st == "failed"
        tile(c, PAD, y, 5, t, "")
        c.text(t, PAD + TILE_W + 2, y, font = "4x5", color = DIM if dead else INK)
        vcol = RED if out else (GOLD if s["target"] == "top_seed" else GREEN)
        c.text(VERBS.get(s["target"], "IN"), 34, y, font = "4x5", color = DIM if dead else vcol)
        if st == "done":
            c.text("ELIMINATED" if out else "CLINCHED", 54, y, font = "4x5", color = hit)
            c.sprite(CHECK, c.width - PAD - 7, y, legend = {"g": hit})
        elif dead:
            c.text("NOT THIS WEEK", 54, y, font = "4x5", color = DIM)
            c.text("-", c.width - PAD, y, font = "4x5", color = DIM, align = "right")
        else:
            x = 54
            segs = s.get("segs", [[s.get("short", s["ways"][0]), ""]])
            for txt, state in segs:
                if x + c.text_width(txt, "4x5") > 166:
                    break
                col = GREEN if state == "met" else (DIM if state == "fail" else INK)
                c.text(txt, x, y, font = "4x5", color = col)
                x += c.text_width(txt, "4x5")
            c.text(str(int(s["chance"] + 0.5)) + "%", c.width - PAD, y, font = "4x5", color = DIM, align = "right")
    if len(rows) < len(LIST_Y):
        done = sorted([a for a, t in f["teams"].items() if t["conf"] == d["conf"] and
                       (("e" in t.get("marks", [])) if out else any([m in t.get("marks", []) for m in ("x", "y", "z")]))])
        if done:
            lab = "ALREADY OUT" if out else "ALREADY IN"
            c.text(lab, PAD, LIST_Y[-1], font = "4x5", color = RED if out else GREEN)
            x = PAD + c.text_width(lab, "4x5") + 6
            c.text(clip(c, " ".join(done), "4x5", c.width - PAD - x), x, LIST_Y[-1], font = "4x5", color = DIM)

def watch_fallback(c, d, out, title):
    # No scenarios this week: closest to clinching, or longest shots still alive.
    f = d["feed"]
    pool = []
    for a, t in f["teams"].items():
        if t["conf"] != d["conf"]:
            continue
        marks = t.get("marks", [])
        if out and "e" not in marks and t["mk"] < 25:
            pool.append((t["mk"], a, t))
        if not out and "x" not in marks and "y" not in marks and "z" not in marks and t["mk"] >= 50:
            pool.append((-t["mk"], a, t))
    pool = sorted(pool)[:3]
    header(c, d, title, "NONE THIS WEEK", DIM)
    c.text("LONGEST SHOTS STILL ALIVE" if out else "CLOSEST TO CLINCHING", PAD, 8, font = "4x5", color = AMBER)
    c.text("PLAYOFF %", c.width - PAD, 8, font = "4x5", color = DIM, align = "right")
    for i, (_, a, t) in enumerate(pool):
        y = 14 + i * 6
        tile(c, PAD, y, 5, a, "")
        c.text(t["nick"], PAD + TILE_W + 2, y, font = "4x5", color = INK)
        c.text(t["rec"], 100, y, font = "4x5", color = DIM)
        ptext(c, alive_pct(t["mk"]), c.width - PAD, y, font = "4x5", color = pct_color(t["mk"]), align = "right")

def your_team(c, d, abbr):
    f = d["feed"]
    t = f["teams"].get(abbr)
    x = chip(c, t["conf"], CHIP[t["conf"]], PAD)
    c.text("YOUR TEAM", x + 3, 1, font = "4x5", color = INK)
    c.text("PLAYOFF %", c.width - PAD, 1, font = "4x5", color = DIM, align = "right")
    tile(c, PAD, 9, 9, abbr, "")
    c.text(t["nick"], PAD + TILE_W + NAME_GAP, 10, font = "5x7", color = INK)
    nx = PAD + TILE_W + NAME_GAP + c.text_width(t["nick"], "5x7") + 4
    c.text(t["rec"], nx, 11, font = "4x5", color = DIM)
    p = t["mk"]
    ptxt = pct_text(p, "")
    ptext(c, ptxt, c.width - PAD, 9, font = "10x16", color = pct_color(p), align = "right")
    if t["pm"] != None:
        dlt = int(p + 0.5) - int(t["pm"] + 0.5)
        if dlt != 0:
            c.text(("UP " if dlt > 0 else "DOWN ") + str(abs(dlt)), nx + c.text_width(t["rec"], "4x5") + 5, 11, font = "4x5", color = GREEN if dlt > 0 else RED)
    likely, best = "", -1.0
    for k, v in t["seeds"].items():
        if v > best:
            likely, best = k, v
    room = c.width - PAD - ptext_width(c, ptxt, "10x16") - 4 - PAD
    for gap in ("   ", "  ", " "):
        line = "DIV " + pct_text(t["dv"]) + gap + "NO.1 " + pct_text(t["one"]) + gap + "IF IN: SEED " + likely
        if c.text_width(line, "4x5") <= room:
            break
    c.text(line, PAD, 19, font = "4x5", color = DIM)
    n = t.get("nx")
    if n == None:
        return
    day = weekday(iso_unix(n["date"])) + (" VS " if n["home"] else " AT ")
    lab = day + f["teams"][n["opp"]]["nick"]
    if n["if_w"] != None:
        tail = "IF WIN " + pct_text(n["if_w"]) + "  IF LOSS " + pct_text(n["if_l"])
        if c.text_width(lab + "  " + tail, "4x5") > c.width - 2 * PAD:
            lab = day + n["opp"]
    c.text(lab, PAD, 26, font = "4x5", color = INK)
    if n["if_w"] != None:
        lx = PAD + c.text_width(lab, "4x5") + 6
        for word, val, col in (("IF WIN", n["if_w"], GREEN), ("IF LOSS", n["if_l"], RED)):
            c.text(word, lx, 26, font = "4x5", color = col)
            lx = lx + c.text_width(word, "4x5") + 3
            ptext(c, pct_text(val), lx, 26, font = "4x5", color = INK)
            lx = lx + ptext_width(c, pct_text(val), "4x5") + 6

def division_races(c, d):
    # All four divisions: each team's division-title chance.
    f = d["feed"]
    header(c, d, "DIVISION TITLE ODDS")
    for k, (name, rows) in enumerate(d["divs"]):
        x = PAD + k * 46
        c.text(name, x, 8, font = "4x5", color = AMBER)
        alive = [r for r in rows if f["teams"][r["abbr"]].get("div_alive", True)]
        for i, t in enumerate(sorted(alive, key = lambda r: -f["teams"][r["abbr"]]["dv"])[:3]):
            y = 14 + i * 6
            tile(c, x, y, 5, t["abbr"], str(t["seed"]) if t["seed"] <= 4 else "")
            c.text(t["abbr"], x + TILE_W + 2, y, font = "4x5", color = INK if i == 0 else DIM)
            p = f["teams"][t["abbr"]]["dv"]
            ptxt = pct_text(p, "y" if t["clinch"] in ("z", "*", "y") else "")
            if ptxt == "0%":
                ptxt = "<1%"
            if ptxt == ">99%":
                ptxt = "99%"
            ptext(c, ptxt, x + 42, y, font = "4x5", color = pct_color(p), align = "right")
        if k < 3:
            c.line(x + 44, 8, x + 44, 31, STRUCT)

def intro_odds(c, d):
    f = d["feed"]
    kicker = "NFL " + str(d["season"]) + " " + d["conf"] + "  WEEK " + str(f["week"])
    up, dn = None, None
    for a, t in f["teams"].items():
        if t["conf"] != d["conf"] or t["pm"] == None:
            continue
        dl = t["mk"] - t["pm"]
        if up == None or dl > up[0]:
            up = (dl, a, t)
        if dn == None or dl < dn[0]:
            dn = (dl, a, t)
    hw = c.text_width("PLAYOFF RACE", "10x16")
    x0 = max(PAD, (c.width - (BALL_W + 6 + hw)) // 2)
    hx = x0 + BALL_W + 6
    c.sprite(BALL, x0, 8, legend = BALL_LEGEND)
    c.text(kicker, hx, 0, font = "4x5", color = DIM)
    c.text("PLAYOFF RACE", hx, 6, font = "10x16", color = INK)
    if up != None and up[0] >= 1 and dn[0] <= -1:
        a1, a2 = mover_text(c, up, dn, True)
        if c.text_width(a1 + a2, "4x5") + 10 > c.width - 4:
            a1, a2 = mover_text(c, up, dn, False)
        w1 = c.text_width(a1, "4x5")
        tot = w1 + 10 + c.text_width(a2, "4x5")
        sx = (c.width - tot) // 2
        c.text(a1, sx, 26, font = "4x5", color = GREEN)
        c.text(a2, sx + w1 + 10, 26, font = "4x5", color = RED)
    elif False:
        a1 = "UP " + up[2]["nick"] + " " + str(int(up[2]["pm"] + 0.5)) + " TO " + str(int(up[2]["mk"] + 0.5)) + "%"
        a2 = "DOWN " + dn[2]["nick"] + " " + str(int(dn[2]["pm"] + 0.5)) + " TO " + str(int(dn[2]["mk"] + 0.5)) + "%"
        w1 = c.text_width(a1, "4x5")
        tot = w1 + 10 + c.text_width(a2, "4x5")
        sx = (c.width - tot) // 2
        c.text(a1, sx, 26, font = "4x5", color = GREEN)
        c.text(a2, sx + w1 + 10, 26, font = "4x5", color = RED)
    else:
        c.text("PLAYOFF ODDS FROM 10,000 SEASONS", c.width // 2, 26, font = "4x5", color = DIM, align = "center")

# ---------- new page entry points ----------

# Stages: weeks 1-3 (or no feed) standings with Your Team in place of the No. 1 seed race; 4-10 odds; 11+ odds with clinch/elimination.
# Postseason and offseason use the original eight pages.
ODDS_WEEK = 4
CLINCH_WEEK = 11

def stage(d):
    if d == None or d["mode"] != "race" or d["offseason"]:
        return "classic"
    if d["feed"] == None:
        return "early"
    w = d["week"].split(" ")[-1] if d["week"] != "" else ""
    n = int(w) if w.isdigit() else d["feed"].get("week", 0)
    if n < ODDS_WEEK:
        return "early"
    return "odds" if n < CLINCH_WEEK else "clinch"

def plain(st):
    return st in ("classic", "early")

def intro(c, ctx):
    d = model(ctx)
    if plain(stage(d)):
        return c_intro(c, ctx)
    intro_odds(c, d)

def leaders(c, ctx):
    d = model(ctx)
    if plain(stage(d)):
        return c_leaders(c, ctx)
    division_races(c, d)

def wildcards(c, ctx):
    d = model(ctx)
    if plain(stage(d)):
        return c_wildcards(c, ctx)
    wildcards_odds(c, d)

def first_round(c, ctx):
    d = model(ctx)
    if plain(stage(d)):
        return c_first_round(c, ctx)
    hunt_odds(c, d)

def hunt(c, ctx):
    d = model(ctx)
    if plain(stage(d)):
        return c_hunt(c, ctx)
    big_game(c, d)

def top_seed(c, ctx):
    d = model(ctx)
    st = stage(d)
    if st == "classic":
        return c_top_seed(c, ctx)
    if st == "early":
        return c_div1(c, ctx)
    if st == "odds":
        return c_first_round(c, ctx)
    scenario_rows(c, d, False)

def div1(c, ctx):
    d = model(ctx)
    st = stage(d)
    if st == "classic":
        return c_div1(c, ctx)
    if st == "early":
        return c_div2(c, ctx)
    if st == "odds":
        return c_top_seed(c, ctx)
    scenario_rows(c, d, True)

def div2(c, ctx):
    d = model(ctx)
    st = stage(d)
    if st == "classic":
        return c_div2(c, ctx)
    if st == "early":
        return your_team_plain(c, ctx, d, ctx.inputs.get("team", "WSH"))
    your_team(c, d, ctx.inputs.get("team", "WSH"))

def mover_text(c, up, dn, long):
    def nm(m):
        n = m[2]["nick"]
        return SHORT_NAMES.get(n, n) if long else m[1]
    return ("UP " + nm(up) + " " + str(int(up[2]["pm"] + 0.5)) + " TO " + str(int(up[2]["mk"] + 0.5)) + "%",
            "DOWN " + nm(dn) + " " + str(int(dn[2]["pm"] + 0.5)) + " TO " + str(int(dn[2]["mk"] + 0.5)) + "%")
