# AUSSIE SPORTS - AFL, NRL, cricket (and optionally Super Rugby) on a
# 64x32 classic panel or a scroll panel (the layout branches on c.width): the match that matters, the next fixtures in your own
# Australian time zone, and the latest ABC Grandstand headline.
#
# Each refresh follows ONE sport and the next refresh moves to the next sport
# you picked, so all three pages always agree on what they're showing.
#
#   scores   - live score, else a fresh result, else the next match (with a
#              countdown, which in the off-season is the season opener).
#   fixtures - the next three matches, kickoff times in your zone.
#   news     - the latest ABC Grandstand headline for that sport.
#
# Data: ESPN's public site API (no key) for scores and fixtures, and the ABC
# Grandstand Sport RSS feed for news. Worst case is the cricket render:
# today's scorepanel, two Big Bash month boards and Australia's season list -
# 4 of the 8 requests a render may make. News adds one.

ESPN = "https://site.web.api.espn.com/apis/site/v2/sports/"
NEWS_FEED = "https://www.abc.net.au/news/feed/2942460/rss.xml"

# refresh in manifest.yaml is 120: live feeds cache for 60 s so a live score
# is never more than one refresh behind; each refresh rotates to the next sport.
ROTATE = 120
LIVE_TTL = 60
BOARD_TTL = 900
SEASON_TTL = 3600
NEWS_TTL = 600

BBL_LEAGUE = "8044"
INTL = ["TEST", "ODI", "T20I"]

INK = "#F4F7FF"
DIM = "#7A86A0"
FAINT = "#3A4258"
LIVE = "#22D36B"
AMBER = "#E8B04A"
OFFLINE = "#3C4043"

LEFT = 6
RIGHT = 185   # last usable column, 6 px in from the right edge

# Sport key -> label, accent, ESPN path, ABC categories for the news filter.
SPORTS = {
    "afl": {"label": "AFL", "accent": "#E4002B", "path": "australian-football/afl",
            "news": ["AUSTRALIAN RULES FOOTBALL", "AFL"]},
    "nrl": {"label": "NRL", "accent": "#00A651", "path": "rugby-league/3",
            "news": ["RUGBY LEAGUE", "NRL", "STATE OF ORIGIN"]},
    "cricket": {"label": "CRICKET", "accent": "#F2C230", "path": "cricket",
                "news": ["CRICKET"]},
    "superrugby": {"label": "SUPER RUGBY", "accent": "#1FA3E0", "path": "rugby/242041",
                   "news": ["RUGBY UNION", "SUPER RUGBY", "WALLABIES"]},
}
ORDER = ["afl", "nrl", "cricket", "superrugby"]
ALIASES = {"afl": "afl", "nrl": "nrl", "cricket": "cricket", "super rugby": "superrugby",
           "superrugby": "superrugby", "rugby league": "nrl", "rugby union": "superrugby"}

# Australian zones: standard offset in minutes, whether it observes daylight
# saving, and the two abbreviations.
ZONES = {
    "Australia/Sydney": [600, "au", "AEST", "AEDT"],
    "Australia/Melbourne": [600, "au", "AEST", "AEDT"],
    "Australia/Hobart": [600, "au", "AEST", "AEDT"],
    "Australia/Brisbane": [600, "", "AEST", "AEST"],
    "Australia/Adelaide": [570, "au", "ACST", "ACDT"],
    "Australia/Darwin": [570, "", "ACST", "ACST"],
    "Australia/Perth": [480, "", "AWST", "AWST"],
    "America/New_York": [-300, "us", "EST", "EDT"],
    "America/Chicago": [-360, "us", "CST", "CDT"],
    "America/Denver": [-420, "us", "MST", "MDT"],
    "America/Phoenix": [-420, "", "MST", "MST"],
    "America/Los_Angeles": [-480, "us", "PST", "PDT"],
    "America/Anchorage": [-540, "us", "AKST", "AKDT"],
    "Pacific/Honolulu": [-600, "", "HST", "HST"],
}

MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
DAYS = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
MON_NUM = {"Jan": 1, "Feb": 2, "Mar": 3, "Apr": 4, "May": 5, "Jun": 6, "Jul": 7,
           "Aug": 8, "Sep": 9, "Oct": 10, "Nov": 11, "Dec": 12}

# Australian domestic cricket competitions, matched on ESPN's league name.
AU_CRICKET = ["BIG BASH", "SHEFFIELD SHIELD", "ONE-DAY CUP", "MARSH CUP",
              "WOMEN'S NATIONAL CRICKET LEAGUE"]


# ================================================================ pages

def scores(c, ctx):
    sport, idx, n = current_sport(ctx)
    meta = SPORTS[sport]
    st = load_sport(ctx, sport)
    c.fill("black")
    if c.width < 128:
        if st == None:
            offline64(c, sport)
        else:
            scores64(c, ctx, sport, st["focus"])
        return
    rail(c, meta["accent"])
    if st == None:
        offline(c, meta)
        return
    m = st["focus"]
    if m == None:
        tab(c, meta["label"], meta["accent"])
        message(c, "NOTHING SCHEDULED", "NO " + meta["label"] + " FIXTURES PUBLISHED YET", LIVE)
        pips(c, idx, n)
        return
    if sport == "cricket" and m["state"] != "pre":
        cricket_card(c, ctx, meta, m)
    elif m["state"] == "pre":
        upcoming_card(c, ctx, meta, m)
    else:
        footy_card(c, meta, m)
    pips(c, idx, n)


def fixtures(c, ctx):
    sport, idx, n = current_sport(ctx)
    meta = SPORTS[sport]
    st = load_sport(ctx, sport)
    c.fill("black")
    if c.width < 128:
        if st == None:
            offline64(c, sport)
        else:
            fixtures64(c, ctx, sport, st["upcoming"])
        return
    rail(c, meta["accent"])
    if st == None:
        offline(c, meta)
        return
    x = tab(c, meta["label"], meta["accent"])
    c.text("FIXTURES", x + 2, 1, font = "4x5", color = INK)
    zone = zone_of(ctx)
    right = "TIMES " + zone_abbr(zone, ctx.now.unix)
    c.text(right, RIGHT, 1, font = "4x5", color = DIM, align = "right")
    ups = st["upcoming"]
    if len(ups) == 0:
        message(c, "NO FIXTURES YET", "CHECK BACK SOON", LIVE)
        return
    y = 9
    for m in ups[:3]:
        fixture_row(c, ctx, sport, m, y)
        y += 8


def news(c, ctx):
    sport, idx, n = current_sport(ctx)
    meta = SPORTS[sport]
    c.fill("black")
    small = c.width < 128
    if not small:
        rail(c, meta["accent"])
    items = load_news()
    if items == None and small:
        head64(c, sport, "NEWS")
        msg64(c, "NEWS", "UNAVAILABLE")
        return
    if items == None:
        tab(c, "NEWS", meta["accent"])
        message(c, "NEWS UNAVAILABLE", "ABC FEED NOT RESPONDING")
        return
    mine = [it for it in items if matches_sport(it, meta["news"])]
    label = meta["label"]
    if len(mine) == 0:
        # Nothing about this sport lately: fall back to anything from the
        # sports picked, then to any Australian sport at all.
        picked = sports_picked(ctx)
        mine = [it for it in items if any_sport(it, picked)]
        label = "SPORT"
    if len(mine) == 0:
        mine = items
    if len(mine) == 0 and small:
        head64(c, sport, "NEWS")
        msg64(c, "NO HEADLINES", "", LIVE)
        return
    if len(mine) == 0:
        tab(c, "NEWS", meta["accent"])
        message(c, "NO HEADLINES", "THE ABC FEED IS EMPTY", LIVE)
        return
    # Rotate through the top three stories, one step per full sport cycle.
    k = (ctx.now.unix // (ROTATE * n)) % min(3, len(mine))
    it = mine[k]
    if small:
        news64(c, sport, label, it)
        return
    x = tab(c, label, meta["accent"])
    c.text("NEWS", x + 2, 1, font = "4x5", color = INK)
    age = ago(ctx.now.unix - it["t"]) if it["t"] > 0 else ""
    c.text(("ABC " + age).strip(), RIGHT, 1, font = "4x5", color = DIM, align = "right")
    lines = wrap(c, it["title"], "5x7", RIGHT - LEFT, 3)
    y = 9
    for ln in lines:
        c.text(ln, LEFT, y, font = "5x7", color = INK)
        y += 8


# ================================================================ 64x32
# The classic single-module panel shows one app at a time, so there is no
# rail or safe zone: every column is used. Two rows per page, smaller type.

SHORT = {"afl": "AFL", "nrl": "NRL", "cricket": "CRICKET", "superrugby": "RUGBY"}


def head64(c, sport, right, right_color = DIM):
    w = c.badge(SHORT[sport], 0, 0, color = "black", bg = SPORTS[sport]["accent"], font = "4x5")
    if right != "":
        c.text(clip(c, right, "4x5", 63 - w - 2), 63, 1, font = "4x5", color = right_color, align = "right")


def msg64(c, head, sub, color = AMBER):
    c.text(clip(c, head, "4x5", 64), 32, 12, font = "4x5", color = color, align = "center")
    if sub != "":
        c.text(clip(c, sub, "4x5", 64), 32, 20, font = "4x5", color = DIM, align = "center")


def offline64(c, sport):
    c.badge(SHORT[sport], 0, 0, color = "black", bg = OFFLINE, font = "4x5")
    msg64(c, "NO SCORES", "RETRYING")


# Cricket keeps only the innings in progress: "453 & 141/3" -> "141/3".
def last_innings(score):
    runs, overs = split_overs(score)
    parts = runs.split("&")
    return parts[-1].strip()


def row64(c, t, y, color, cricket):
    pw = max(c.text_width(t["abbr"], "4x5") + 4, 18)
    c.rect(0, y, pw - 1, y + 8, fill = lift(t["color"]))
    c.text_stroke(t["abbr"], pw // 2, y + 2, font = "4x5", color = "white", stroke = "black", align = "center")
    sc = last_innings(t["score"]) if cricket else (t["score"] if t["score"] != "" else "0")
    room = 63 - pw - 2
    if sc == "":
        word = ""
        for w in ["YET TO BAT", "TO BAT", "-"]:
            if c.text_width(w, "4x5") <= room:
                word = w
                break
        c.text(word, 63, y + 2, font = "4x5", color = DIM, align = "right")
        return
    if c.text_width(sc, "8x10") <= room:
        c.text(sc, 63, y - 1, font = "8x10", color = color, align = "right")
    else:
        c.text(clip(c, sc, "5x7", room), 63, y + 1, font = "5x7", color = color, align = "right")


def clock12(p, short):
    hh = p["h"] % 12
    if hh == 0:
        hh = 12
    t = "%d:%s" % (hh, pad2(p["mi"]))
    if short:
        t = t + ("A" if p["h"] < 12 else "P")
    return t


def scores64(c, ctx, sport, m):
    if m == None:
        head64(c, sport, "")
        msg64(c, "NOTHING", "SCHEDULED", LIVE)
        return
    cricket = sport == "cricket"
    if m["state"] == "pre":
        secs = m["start"] - ctx.now.unix
        right = "NEXT" if secs < 30 * 86400 else "OPENER"
        if m.get("tag", "") != "":
            right = m["tag"]
        head64(c, sport, right, INK)
        vs = m["home"]["abbr"] + " V " + m["away"]["abbr"]
        c.text(clip(c, vs, "5x7", 64), 32, 8, font = "5x7", color = INK, align = "center")
        if m["start"] <= 0:
            c.text("TBC", 32, 17, font = "8x10", color = AMBER, align = "center")
            return
        p = local_parts(ctx, m["start"])
        t = clock12(p, False) + ("AM" if p["h"] < 12 else "PM")
        f = "8x10" if c.text_width(t, "8x10") <= 64 else "5x7"
        c.text(t, 32, 16, font = f, color = AMBER, align = "center")
        cd = countdown(secs).replace("IN ", "").replace(" DAYS", "D")
        sub = "%s %d %s" % (DAYS[p["wd"]], p["d"], MONTHS[p["mo"] - 1])
        if cd != "":
            sub = sub + " " + cd
        c.text(clip(c, sub, "4x5", 64), 32, 27, font = "4x5", color = DIM, align = "center")
        return
    live = m["state"] == "in"
    right = "FT"
    if live:
        right = "LIVE" if cricket or m["detail"] == "" else m["detail"]
    head64(c, sport, right, LIVE if live else DIM)
    hc = INK
    ac = INK
    if not live:
        if m["home"]["winner"]:
            ac = DIM
        elif m["away"]["winner"]:
            hc = DIM
    row64(c, m["home"], 9, hc, cricket)
    row64(c, m["away"], 21, ac, cricket)


def fixtures64(c, ctx, sport, ups):
    head64(c, sport, "NEXT", INK)
    if len(ups) == 0:
        msg64(c, "NO FIXTURES", "CHECK BACK SOON", LIVE)
        return
    y = 8
    for m in ups[:2]:
        when = "TBC"
        if m["start"] > 0:
            p = local_parts(ctx, m["start"])
            when = "%s %d %s" % (DAYS[p["wd"]], p["d"], clock12(p, True))
        c.text(clip(c, when, "4x5", 64), 0, y, font = "4x5", color = AMBER)
        vs = m["home"]["abbr"] + " V " + m["away"]["abbr"]
        if sport == "cricket" and m.get("tag", "") != "":
            vs = m["tag"] + " " + vs
        c.text(clip(c, vs, "4x5", 64), 0, y + 6, font = "4x5", color = INK)
        y += 13


def news64(c, sport, label, it):
    c.badge("NEWS" if label == "SPORT" else SHORT[sport], 0, 0, color = "black",
            bg = SPORTS[sport]["accent"], font = "4x5")
    y = 8
    for ln in wrap(c, it["title"], "4x5", 64, 4):
        c.text(ln, 0, y, font = "4x5", color = INK)
        y += 6


# ================================================================ cards

# Football codes, live or finished:
#  [AFL] LIVE ..................................... Q3 12:34
#  [GEEL]          82  -  64          [SYD]
#  GEELONG        FULL TIME          SYDNEY
def footy_card(c, meta, m):
    live = m["state"] == "in"
    x = tab(c, meta["label"], meta["accent"])
    if live:
        c.badge("LIVE", x + 1, 0, color = "black", bg = LIVE, font = "4x5")
    else:
        c.text("RESULT", x + 2, 1, font = "4x5", color = INK)
    c.text(clip(c, m["venue"], "4x5", 90), RIGHT, 1, font = "4x5", color = DIM, align = "right")

    h = m["home"]
    a = m["away"]
    team_block(c, h, LEFT, "left")
    team_block(c, a, RIGHT, "right")

    mid = 96
    hs = h["score"] if h["score"] != "" else "0"
    as_ = a["score"] if a["score"] != "" else "0"
    hc = INK
    ac = INK
    if not live:
        if h["winner"]:
            ac = DIM
        elif a["winner"]:
            hc = DIM
    c.text(hs, mid - 6, 9, font = "10x16", color = hc, align = "right")
    c.rect(mid - 2, 16, mid + 1, 17, fill = DIM)
    c.text(as_, mid + 6, 9, font = "10x16", color = ac)
    status = "FULL TIME" if not live else m["detail"]
    c.text(clip(c, status, "4x5", 80), mid, 27, font = "4x5", color = LIVE if live else DIM, align = "center")


# Upcoming match: the local kickoff time is the hero.
#  [AFL] NEXT MATCH ............................ MCG
#  [GEEL]          7:30 PM          [SYD]
#  GEELONG     SAT 21 MAR - IN 3D   SYDNEY
def upcoming_card(c, ctx, meta, m):
    x = tab(c, meta["label"], meta["accent"])
    secs = m["start"] - ctx.now.unix
    head = "NEXT MATCH" if secs < 30 * 86400 else "SEASON OPENER"
    if m.get("tag", "") != "":
        head = "NEXT " + m["tag"]
    c.text(head, x + 2, 1, font = "4x5", color = INK)
    room = min(80, RIGHT - (x + 2 + c.text_width(head, "4x5")) - 5)
    c.text(clip(c, m["venue"], "4x5", room), RIGHT, 1, font = "4x5", color = DIM, align = "right")
    team_block(c, m["home"], LEFT, "left")
    team_block(c, m["away"], RIGHT, "right")
    mid = 96
    if m["start"] <= 0:
        c.text("TBC", mid, 10, font = "10x16", color = AMBER, align = "center")
        return
    p = local_parts(ctx, m["start"])
    hh = p["h"] % 12
    if hh == 0:
        hh = 12
    t = "%d:%s" % (hh, pad2(p["mi"]))
    ampm = "AM" if p["h"] < 12 else "PM"
    tw = c.text_width(t, "10x16")
    aw = c.text_width(ampm, "5x7")
    x0 = mid - (tw + 2 + aw) // 2
    c.text(t, x0, 8, font = "10x16", color = AMBER)
    c.text(ampm, x0 + tw + 2, 17, font = "5x7", color = AMBER)
    sub = "%s %d %s" % (DAYS[p["wd"]], p["d"], MONTHS[p["mo"] - 1])
    cd = countdown(secs)
    if cd != "":
        sub = sub + "  " + cd
    c.text(clip(c, sub, "4x5", 124), mid, 27, font = "4x5", color = INK, align = "center")


# Cricket, live or finished: one row per side, the score right-aligned.
#  [CRICKET] BBL LIVE ............ HEAT NEED 50 OFF 32
#  [BH] BRISBANE HEAT                     (16 OV) 69/2
#  [SS] SYDNEY SIXERS                            187/6
def cricket_card(c, ctx, meta, m):
    live = m["state"] == "in"
    x = tab(c, meta["label"], meta["accent"])
    if m["tag"] != "":
        c.text(m["tag"], x + 2, 1, font = "4x5", color = INK)
        x = x + 2 + c.text_width(m["tag"], "4x5") + 2
    if live:
        x = x + 1 + c.badge("LIVE", x + 1, 0, color = "black", bg = LIVE, font = "4x5")
    summ = shorten(m["summary"])
    c.text(clip(c, summ, "4x5", RIGHT - x - 4), RIGHT, 1, font = "4x5",
           color = LIVE if live else AMBER, align = "right")
    y = 9
    for t in [m["home"], m["away"]]:
        cricket_row(c, t, y, live)
        y += 12


def cricket_row(c, t, y, live):
    w = plate(c, LEFT, y + 1, t["abbr"], t["color"])
    runs, overs = split_overs(t["score"])
    if runs == "":
        runs = "YET TO BAT"
        rf = "4x5"
        ry = y + 3
    else:
        rf = "8x10"
        ry = y
    rw = c.text_width(runs, rf)
    col = INK
    if not live and t["winner"] == False and runs != "YET TO BAT":
        col = DIM
    c.text(runs, RIGHT, ry, font = rf, color = col, align = "right")
    edge = RIGHT - rw - 3
    if overs != "":
        ov = "(" + overs + ")"
        c.text(ov, edge, y + 3, font = "4x5", color = DIM, align = "right")
        edge = edge - c.text_width(ov, "4x5") - 3
    nx = LEFT + w + 3
    nm = t["name"] if c.text_width(t["name"], "5x7") <= edge - nx else t["short"]
    c.text(clip(c, nm, "5x7", edge - nx), nx, y + 2, font = "5x7", color = INK)


def fixture_row(c, ctx, sport, m, y):
    p = local_parts(ctx, m["start"])
    if m["start"] > 0:
        day = "%s %d %s" % (DAYS[p["wd"]], p["d"], MONTHS[p["mo"] - 1])
        hh = p["h"] % 12
        if hh == 0:
            hh = 12
        tm = "%d:%s%s" % (hh, pad2(p["mi"]), "A" if p["h"] < 12 else "P")
    else:
        day = "TBC"
        tm = ""
    c.text(day, LEFT, y, font = "5x7", color = DIM)
    c.text(tm, LEFT + 63, y, font = "5x7", color = AMBER)
    x = LEFT + 104
    if sport == "cricket" and m["tag"] != "":
        c.text(m["tag"], x, y + 1, font = "4x5", color = meta_accent(sport))
        x += c.text_width(m["tag"], "4x5") + 4
    vs = m["home"]["abbr"] + " V " + m["away"]["abbr"]
    full = m["home"]["short"] + " V " + m["away"]["short"]
    if c.text_width(full, "5x7") <= RIGHT - x:
        vs = full
    c.text(clip(c, vs, "5x7", RIGHT - x), x, y, font = "5x7", color = INK)


def team_block(c, t, x, side):
    w = c.text_width(t["abbr"], "5x7") + 6
    px = x if side == "left" else x - w + 1
    bg = lift(t["color"])
    c.rect(px, 9, px + w - 1, 19, fill = bg)
    c.text_stroke(t["abbr"], px + 3, 11, font = "5x7", color = "white", stroke = "black")
    name = t["short"]
    if c.text_width(name, "4x5") > 56:
        # "SYDNEY SIXERS" -> "SIXERS": the nickname is what fans say.
        name = name.split(" ")[-1]
    name = clip(c, name, "4x5", 56)
    if side == "left":
        c.text(name, x, 21, font = "4x5", color = DIM)
    else:
        c.text(name, x, 21, font = "4x5", color = DIM, align = "right")


def plate(c, x, y, abbr, color):
    w = c.text_width(abbr, "4x5") + 4
    w = max(w, 20)
    c.rect(x, y, x + w - 1, y + 8, fill = lift(color))
    c.text_stroke(abbr, x + w // 2, y + 2, font = "4x5", color = "white", stroke = "black", align = "center")
    return w


# "HEAT NEED 50 RUNS IN 32 BALLS" -> "HEAT NEED 50 OFF 32B"
def shorten(s):
    s = s.replace(" RUNS IN ", " OFF ").replace(" RUNS FROM ", " OFF ").replace(" BALLS", "B")
    s = s.replace(" WICKETS", " WKTS").replace(" WICKET", " WKT").replace(" INNINGS", " INNS")
    s = s.replace(" RUNS", " RUNS")
    return s


def offline(c, meta):
    tab(c, meta["label"], OFFLINE)
    message(c, "SCORES UNAVAILABLE", "ESPN FEED NOT RESPONDING - RETRYING")


def pips(c, idx, n):
    if n < 2:
        return
    x = RIGHT - (n * 3 - 1) + 1
    for i in range(n):
        c.rect(x + i * 3, 30, x + i * 3 + 1, 31, fill = INK if i == idx else FAINT)


# ================================================================ data

def current_sport(ctx):
    picks = sports_picked(ctx)
    dbg = str(ctx.inputs.get("_demo", "")).strip().lower()
    if dbg != "":
        for k in ORDER:
            if dbg.startswith(k):
                return k, 0, 1
    n = len(picks)
    idx = (ctx.now.unix // ROTATE) % n
    return picks[idx], idx, n


def sports_picked(ctx):
    raw = ctx.inputs.get("sports", "AFL, NRL, Cricket")
    parts = raw if type(raw) == "list" else str(raw).split(",")
    out = []
    for p in parts:
        k = ALIASES.get(str(p).strip().lower(), "")
        if k != "" and k not in out:
            out.append(k)
    if len(out) == 0:
        out = ["afl", "nrl", "cricket"]
    return [k for k in ORDER if k in out]


def meta_accent(sport):
    return SPORTS[sport]["accent"]


# {"focus": match or None, "upcoming": [matches]} or None when ESPN is down.
def load_sport(ctx, sport):
    dbg = str(ctx.inputs.get("_demo", "")).strip().lower()
    if dbg != "":
        return demo_state(ctx, dbg)
    if sport == "cricket":
        return load_cricket(ctx)
    return load_footy(ctx, sport)


def jget(url, ttl):
    resp = http.get(url, ttl_seconds = ttl)
    if resp["status_code"] != 200:
        return None
    j = resp["json"]
    if type(j) != "dict":
        return None
    return j


def load_footy(ctx, sport):
    j = jget(ESPN + SPORTS[sport]["path"] + "/scoreboard", LIVE_TTL)
    if j == None:
        return None
    ms = []
    for e in as_list(j.get("events")):
        m = norm_event(e, "")
        if m != None:
            ms.append(m)
    return choose(ctx, ms)


def load_cricket(ctx):
    today = jget(ESPN + "cricket/scorepanel", LIVE_TTL)
    if today == None:
        return None
    now = ctx.now.unix
    ms = panel_matches(today)
    y = ctx.now.year
    mo = ctx.now.month
    for ym in [ym_str(y, mo), ym_str(y if mo < 12 else y + 1, mo + 1 if mo < 12 else 1)]:
        b = jget(ESPN + "cricket/" + BBL_LEAGUE + "/scoreboard?dates=" + ym, BOARD_TTL)
        if b != None:
            for e in as_list(b.get("events")):
                m = norm_event(e, "BBL")
                if m != None:
                    m["rank"] = 1
                    ms.append(m)
    # Australia's men's internationals - Tests, ODIs and T20Is - for this
    # calendar year, and next year's too once this year has none left to
    # play (a January Test is in next year's list all December).
    season = jget(ESPN + "cricket/scorepanel?team=2&dates=" + str(y), SEASON_TTL)
    if season != None:
        intl = panel_matches(season)
        ms = ms + intl
        left = [m for m in intl if m["state"] != "post" and m["start"] >= ctx.now.unix - 86400]
        if len(left) < 2:
            nxt = jget(ESPN + "cricket/scorepanel?team=2&dates=" + str(y + 1), SEASON_TTL)
            if nxt != None:
                ms = ms + panel_matches(nxt)
    # The Big Bash month boards only carry abbreviations; borrow full names
    # and colours from any other copy of the same side.
    names = {}
    for m in ms:
        for t in [m["home"], m["away"]]:
            if t["name"] != t["abbr"] and t["abbr"] not in names:
                names[t["abbr"]] = t
    for m in ms:
        for t in [m["home"], m["away"]]:
            if t["name"] == t["abbr"] and t["abbr"] in names:
                src = names[t["abbr"]]
                t["name"] = src["name"]
                t["short"] = src["short"]
                if t["color"] == "":
                    t["color"] = src["color"]
    # Dedupe on id; today's live copy came first so it wins.
    seen = {}
    out = []
    for m in ms:
        if m["id"] in seen:
            continue
        seen[m["id"]] = True
        out.append(m)
    return choose(ctx, out)


def panel_matches(body):
    out = []
    for block in as_list(body.get("scores")):
        block = as_dict(block)
        lg = as_dict(as_list(block.get("leagues"))[0] if len(as_list(block.get("leagues"))) > 0 else {})
        lname = str(lg.get("name") or "").upper()
        lid = str(lg.get("id") or "")
        for e in as_list(block.get("events")):
            m = norm_event(e, "")
            if m == None:
                continue
            if not aussie(m, lname):
                continue
            if lid == BBL_LEAGUE:
                m["tag"] = "BBL"
            m["rank"] = cricket_rank(m, lname)
            out.append(m)
    return out


def aussie(m, lname):
    for t in [m["home"], m["away"]]:
        if t["abbr"].startswith("AUS"):
            return True
    for k in AU_CRICKET:
        if k in lname:
            return True
    return False


# Lower is more important: Australia men, Big Bash, Australia women, the rest.
def cricket_rank(m, lname):
    abbrs = [m["home"]["abbr"], m["away"]["abbr"]]
    if "AUS" in abbrs:
        return 0
    if "BIG BASH" in lname and "WOMEN" not in lname:
        return 1
    if "AUS-W" in abbrs:
        return 2
    return 3


# Pick the match that matters and the next three fixtures.
def choose(ctx, ms):
    now = ctx.now.unix
    live = [m for m in ms if m["state"] == "in"]
    post = sorted([m for m in ms if m["state"] == "post" and m["start"] > 0], key = lambda m: -m["start"])
    pre = sorted([m for m in ms if m["state"] == "pre" and m["start"] + 6 * 3600 >= now], key = lambda m: m["start"])
    live = sorted(live, key = lambda m: m.get("rank", 0))
    focus = None
    # A minor live match (state cricket) gives way to a big one starting
    # within 12 hours - tonight's Big Bash beats a WNCL game in progress.
    soon = sorted([m for m in pre if m["start"] - now < 12 * 3600], key = lambda m: m.get("rank", 0))
    if len(live) > 0 and len(soon) > 0 and live[0].get("rank", 0) >= 2 and soon[0].get("rank", 0) < live[0].get("rank", 0):
        focus = soon[0]
    elif len(live) > 0:
        focus = live[0]
    elif len(post) > 0 and now - post[0]["start"] < 40 * 3600:
        focus = post[0]
    elif len(pre) > 0 and pre[0]["start"] - now < 7 * 86400:
        focus = pre[0]
    elif len(post) > 0 and now - post[0]["start"] < 7 * 86400:
        focus = post[0]
    elif len(pre) > 0:
        focus = pre[0]
    ups = pre[:3]
    # Daily Big Bash games would push a Test or ODI a week away off the list,
    # so the next Australia international always keeps a row.
    if len(ups) == 3 and len([m for m in ups if m.get("rank", 0) == 0 and m["tag"] in INTL]) == 0:
        intl = [m for m in pre if m.get("rank", 0) == 0 and m["tag"] in INTL]
        if len(intl) > 0:
            ups = sorted(ups[:2] + [intl[0]], key = lambda m: m["start"])
    return {"focus": focus, "upcoming": ups}


def norm_event(e, tag):
    e = as_dict(e)
    comps = as_list(e.get("competitions"))
    if len(comps) == 0:
        return None
    comp = as_dict(comps[0])
    status = as_dict(comp.get("status")) or as_dict(e.get("status"))
    stype = as_dict(status.get("type"))
    state = str(stype.get("state") or "")
    if state not in ["pre", "in", "post"]:
        return None
    sides = {}
    for cp in as_list(comp.get("competitors")):
        cp = as_dict(cp)
        t = as_dict(cp.get("team"))
        abbr = ascii(str(t.get("abbreviation") or "")).upper()[:5]
        name = ascii(str(t.get("displayName") or t.get("name") or abbr)).upper()
        short = ascii(str(t.get("shortDisplayName") or t.get("name") or name)).upper()
        if short == abbr or short == "":
            short = name
        side = {
            "abbr": abbr,
            "name": name,
            "short": short,
            "color": str(t.get("color") or ""),
            "score": ascii(str(cp.get("score") or "")).upper(),
            "winner": str(cp.get("winner")).lower() == "true",
        }
        ha = str(cp.get("homeAway") or "")
        if ha == "away" and "away" not in sides:
            sides["away"] = side
        elif "home" not in sides:
            sides["home"] = side
        else:
            sides["away"] = side
    if "home" not in sides or "away" not in sides:
        return None
    klass = as_dict(comp.get("class"))
    fmt = str(klass.get("eventType") or "").upper()
    if tag == "" and fmt in ["TEST", "ODI", "T20", "T20I"]:
        tag = fmt
        if fmt == "T20" and klass.get("internationalClassId") not in [None, "0", 0, ""]:
            tag = "T20I"
    venue = as_dict(comp.get("venue"))
    vname = ascii(str(venue.get("fullName") or as_dict(venue.get("address")).get("city") or "")).upper()
    summ = ascii(str(status.get("summary") or "")).upper()
    if summ.startswith("STARTS AT"):
        summ = ""
    return {
        "id": str(e.get("id") or ""),
        "state": state,
        "start": iso_unix(str(comp.get("date") or e.get("date") or "")),
        "home": sides["home"],
        "away": sides["away"],
        "detail": ascii(str(stype.get("shortDetail") or stype.get("detail") or "")).upper(),
        "summary": summ,
        "venue": vname,
        "tag": tag,
        "rank": 0,
    }


# "187 & 69/2 (16 ov)" -> ("187 & 69/2", "16 OV"); "113/3 (14.1/20 ov)" -> ("113/3", "14.1 OV")
def split_overs(s):
    s = s.strip()
    k = s.find("(")
    if k < 0:
        return s, ""
    runs = s[:k].strip()
    inner = s[k + 1:].replace(")", "").strip()
    inner = inner.split(",")[0].strip()
    parts = inner.split(" ")
    ov = parts[0].split("/")[0]
    return runs, (ov + " OV") if ov != "" else ""


# ---------------------------------------------------------------- news

def load_news():
    resp = http.get(NEWS_FEED, ttl_seconds = NEWS_TTL)
    if resp["status_code"] != 200:
        return None
    body = str(resp["body"] or "")
    if "<item>" not in body:
        return None
    out = []
    for chunk in body.split("<item>")[1:]:
        title = clean(between(chunk, "<title>", "</title>")).upper()
        if title == "":
            continue
        cats = []
        for piece in chunk.split("<category")[1:]:
            k = piece.find(">")
            if k >= 0:
                cats.append(clean(piece[k + 1:].split("</category>")[0]).upper())
        out.append({"title": title, "cats": cats, "t": rss_time(between(chunk, "<pubDate>", "</pubDate>"))})
    return sorted(out, key = lambda it: -it["t"])


def matches_sport(it, keys):
    for cat in it["cats"]:
        for k in keys:
            if cat == k:
                return True
    return False


def any_sport(it, picked):
    for s in picked:
        if matches_sport(it, SPORTS[s]["news"]):
            return True
    return False


def between(s, a, b):
    i = s.find(a)
    if i < 0:
        return ""
    rest = s[i + len(a):]
    j = rest.find(b)
    return rest[:j] if j >= 0 else ""


def clean(s):
    s = s.strip()
    if s.startswith("<![CDATA["):
        s = s[9:]
        if s.endswith("]]>"):
            s = s[:-3]
    s = s.replace("&amp;", "&").replace("&#039;", "'").replace("&#39;", "'").replace("&apos;", "'")
    s = s.replace("&quot;", "\"").replace("&lt;", "<").replace("&gt;", ">")
    return ascii(s).strip()


# "Tue, 15 Dec 2026 03:27:06 +0000" -> unix
def rss_time(s):
    p = s.strip().split(" ")
    if len(p) < 5 or not p[1].isdigit() or not p[3].isdigit() or p[2] not in MON_NUM:
        return 0
    hms = p[4].split(":")
    if len(hms) < 2 or not hms[0].isdigit() or not hms[1].isdigit():
        return 0
    t = days_from_civil(int(p[3]), MON_NUM[p[2]], int(p[1])) * 86400 + int(hms[0]) * 3600 + int(hms[1]) * 60
    if len(p) >= 6 and len(p[5]) == 5 and p[5][1:].isdigit():
        off = int(p[5][1:3]) * 3600 + int(p[5][3:5]) * 60
        t = t - off if p[5][0] == "+" else t + off
    return t


def ago(secs):
    if secs < 3600:
        return "%dM AGO" % max(1, secs // 60)
    if secs < 86400:
        return "%dH AGO" % (secs // 3600)
    return "%dD AGO" % (secs // 86400)


# Map curly quotes and dashes to ASCII and drop anything else the panel
# fonts can't draw.
SUBS = {"‘": "'", "’": "'", "“": "\"", "”": "\"", "–": "-",
        "—": "-", "…": "...", "é": "E", "É": "E"}


def ascii(s):
    out = ""
    for ch in s.elems():
        if ord(ch) < 128:
            out += ch
        elif ch in SUBS:
            out += SUBS[ch]
    return out


# ================================================================ time

def zone_of(ctx):
    z = str(ctx.inputs.get("timezone", "America/New_York"))
    return z if z in ZONES else "America/New_York"


# Daylight saving, worked out for the instant being shown (not for now), so
# a March kickoff seen in December is still right across the clock change.
#   au: 2am standard on the first Sunday in October to 3am daylight
#       (= 2am standard) on the first Sunday in April.
#   us: 2am standard on the second Sunday in March to 2am daylight
#       (= 1am standard) on the first Sunday in November.
def is_dst(zone, t):
    z = ZONES[zone]
    if z[1] == "":
        return False
    std = t + z[0] * 60
    y, mo, d = civil_from_days(std // 86400)
    if z[1] == "us":
        start = days_from_civil(y, 3, first_sunday(y, 3) + 7) * 86400 + 2 * 3600
        end = days_from_civil(y, 11, first_sunday(y, 11)) * 86400 + 1 * 3600
        return std >= start and std < end
    start = days_from_civil(y, 10, first_sunday(y, 10)) * 86400 + 2 * 3600
    end = days_from_civil(y, 4, first_sunday(y, 4)) * 86400 + 2 * 3600
    return std >= start or std < end


def first_sunday(y, m):
    wd = weekday(days_from_civil(y, m, 1))
    return 1 + (6 - wd) % 7


# 0 = Monday. 1970-01-01 was a Thursday.
def weekday(days):
    return (days + 3) % 7


def offset_min(zone, t):
    z = ZONES[zone]
    return z[0] + (60 if is_dst(zone, t) else 0)


def zone_abbr(zone, t):
    z = ZONES[zone]
    return z[3] if is_dst(zone, t) else z[2]


def local_parts(ctx, t):
    zone = zone_of(ctx)
    lt = t + offset_min(zone, t) * 60
    days = lt // 86400
    y, mo, d = civil_from_days(days)
    sod = lt % 86400
    return {"y": y, "mo": mo, "d": d, "h": sod // 3600, "mi": (sod % 3600) // 60, "wd": weekday(days)}


def countdown(secs):
    if secs <= 0:
        return ""
    if secs < 3600:
        return "IN %dM" % max(1, secs // 60)
    if secs < 86400:
        return "IN %dH" % (secs // 3600)
    return "IN %d DAYS" % (secs // 86400) if secs >= 2 * 86400 else "TOMORROW"


def ym_str(y, m):
    return str(y) + pad2(m)


def iso_unix(s):
    if len(s) < 16:
        return 0
    digits = s[0:4] + s[5:7] + s[8:10] + s[11:13] + s[14:16]
    if not digits.isdigit():
        return 0
    days = days_from_civil(int(s[0:4]), int(s[5:7]), int(s[8:10]))
    return days * 86400 + int(s[11:13]) * 3600 + int(s[14:16]) * 60


def days_from_civil(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = (yy if yy >= 0 else yy - 399) // 400
    yoe = yy - era * 400
    doy = (153 * (m + (-3 if m > 2 else 9)) + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


def civil_from_days(z):
    zz = z + 719468
    era = (zz if zz >= 0 else zz - 146096) // 146097
    doe = zz - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    return [y + 1 if m <= 2 else y, m, d]


# ================================================================ kit

def tab(c, word, accent, x = 4):
    w = c.badge(word, x, 0, color = "black", bg = accent, font = "4x5")
    return x + w + 1


def rail(c, color):
    c.rect(0, 0, 1, 31, fill = color)


def message(c, head, sub, head_color = AMBER):
    c.text(clip(c, head, "5x7", RIGHT - LEFT), 96, 12, font = "5x7", color = head_color, align = "center")
    if sub != "":
        c.text(clip(c, sub, "4x5", RIGHT - LEFT), 96, 23, font = "4x5", color = DIM, align = "center")


def clip(c, text, font, maxw):
    t = str(text)
    if maxw <= 0:
        return ""
    if c.text_width(t, font) <= maxw:
        return t
    for k in range(len(t), 0, -1):
        if c.text_width(t[:k], font) <= maxw:
            return t[:k]
    return ""


# Greedy word wrap into at most `rows` lines; the last line ends in "..."
# when the headline runs long.
def wrap(c, text, font, maxw, rows):
    words = text.split(" ")
    lines = []
    cur = ""
    for i in range(len(words)):
        w = words[i]
        trial = (cur + " " + w).strip()
        if c.text_width(trial, font) <= maxw:
            cur = trial
            continue
        if cur != "":
            lines.append(cur)
        cur = clip(c, w, font, maxw)
        if len(lines) == rows:
            break
    if len(lines) < rows and cur != "":
        lines.append(cur)
    if len(lines) > rows:
        lines = lines[:rows]
    used = " ".join(lines)
    if len(used) < len(text.strip()) and len(lines) > 0:
        last = lines[-1]
        lines[-1] = clip(c, last, font, maxw - c.text_width("...", font)) + "..."
    return lines


def lift(hexs):
    """Team colours come back as 6-digit hex without '#'. Very dark ones are
    lifted so the plate still reads as a colour on an LED."""
    h = str(hexs).replace("#", "").lower()
    if len(h) != 6:
        return "#4A5570"
    v = [hexval(h[0:2]), hexval(h[2:4]), hexval(h[4:6])]
    if v[0] < 0 or v[1] < 0 or v[2] < 0:
        return "#4A5570"
    mx = max(v[0], v[1], v[2])
    if mx < 70:
        k = 70 - mx
        v = [min(255, x + k) for x in v]
    return "#" + hex2(v[0]) + hex2(v[1]) + hex2(v[2])


HEX = {"0": 0, "1": 1, "2": 2, "3": 3, "4": 4, "5": 5, "6": 6, "7": 7, "8": 8, "9": 9,
       "a": 10, "b": 11, "c": 12, "d": 13, "e": 14, "f": 15}


def hexval(two):
    if two[0] not in HEX or two[1] not in HEX:
        return -1
    return HEX[two[0]] * 16 + HEX[two[1]]


def pad2(n):
    return ("0" + str(n)) if n < 10 else str(n)


def hex2(n):
    d = "0123456789ABCDEF"
    return d[n // 16] + d[n % 16]


def as_list(x):
    return x if type(x) == "list" else []


def as_dict(x):
    return x if type(x) == "dict" else {}


# ================================================================ demo

# Hidden `_demo` input (not in the manifest) for previewing screens the
# calendar isn't showing today: afl-live, afl-ft, nrl-next, cricket-live,
# cricket-result.
def team(abbr, name, short, color, score = "", winner = False):
    return {"abbr": abbr, "name": name, "short": short, "color": color, "score": score, "winner": winner}


def demo_state(ctx, dbg):
    now = ctx.now.unix
    base = {"id": "d", "start": now - 3600, "venue": "MCG", "tag": "", "rank": 0, "summary": "", "detail": ""}
    m = dict(base)
    if dbg == "afl-live":
        m.update({"state": "in", "detail": "Q3 12:34",
                  "home": team("COLL", "COLLINGWOOD", "COLLINGWOOD", "000000", "68"),
                  "away": team("CARL", "CARLTON", "CARLTON", "0e1e2d", "61")})
    elif dbg == "afl-ft":
        m.update({"state": "post",
                  "home": team("GEEL", "GEELONG", "GEELONG", "1c3c63", "104", True),
                  "away": team("SYD", "SYDNEY", "SYDNEY", "e1251b", "87")})
    elif dbg == "nrl-next":
        m.update({"state": "pre", "start": now + 3 * 86400 + 5000, "venue": "ACCOR STADIUM",
                  "home": team("SOU", "SOUTH SYDNEY RABBITOHS", "RABBITOHS", "007a3d"),
                  "away": team("SYD", "SYDNEY ROOSTERS", "ROOSTERS", "002b5c")})
    elif dbg == "cricket-result":
        m.update({"state": "post", "tag": "TEST", "summary": "AUSTRALIA WON BY 7 WICKETS",
                  "home": team("AUS", "AUSTRALIA", "AUSTRALIA", "f3f702", "453 & 141/3", True),
                  "away": team("IND", "INDIA", "INDIA", "1646c8", "287 & 305")})
    else:
        m.update({"state": "in", "tag": "BBL", "summary": "HEAT NEED 50 RUNS IN 32 BALLS",
                  "home": team("BH", "BRISBANE HEAT", "HEAT", "14c9e1", "137/4 (14.4/20 OV)"),
                  "away": team("SS", "SYDNEY SIXERS", "SIXERS", "d917a5", "186/6")})
    up = []
    for i in range(3):
        f = dict(base)
        f.update({"state": "pre", "start": now + (i + 1) * 86400 + 30000, "tag": "BBL" if dbg.startswith("cricket") else "",
                  "home": team("STR", "ADELAIDE STRIKERS", "STRIKERS", "00aeef") if dbg.startswith("cricket") else team("RICH", "RICHMOND", "RICHMOND", "000000"),
                  "away": team("REN", "MELBOURNE RENEGADES", "RENEGADES", "e2231a") if dbg.startswith("cricket") else team("ESS", "ESSENDON", "ESSENDON", "cc2031")})
        up.append(f)
    return {"focus": m, "upcoming": up}
