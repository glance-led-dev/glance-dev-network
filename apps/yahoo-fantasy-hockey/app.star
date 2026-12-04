# Yahoo Fantasy Hockey - a GLANCE Scroll app (192x32, six pages).
#
# The data comes from `pub-api.fantasysports.yahoo.com`, which is the host
# Yahoo's own league pages call. It is not `fantasysports.yahooapis.com` -
# that one is the developer API, it speaks OAuth 2.0, and nothing on a panel
# can hold a token it has to refresh with a POST every hour.
#
# This host answers a plain GET with no key, no cookie and no header, for any
# league that is viewable by the public. ONE request serves every data page:
# they share a URL and a TTL just under the refresh, so the render host's
# cache answers the rest. The splash makes no request at all, so it still
# draws when Yahoo is unreachable. Measured: 1 uncached fetch per full
# six-page render, against a limit of 8.

PUB = "https://pub-api.fantasysports.yahoo.com/fantasy/v3/redzone/nhl"
UA = {"User-Agent": "glance-yahoo-fantasy-hockey (glance-led.dev)"}
TTL = 240

GROUND = "#070B16"
BAND = "#5F01D1"          # Yahoo purple
LIP = "#A06BF0"
ICE = "#DCEBF7"
DIM = "#78869C"
GOLD = "#F2C230"
GREEN = "#2FD17A"
AMBER = "#FFB020"
RED = "#FF4D5E"
WHITE = "#FFFFFF"
ROW_ALT = "#0D1424"
ROW_ME = "#1B2440"
TRACK = "#1B2335"

# Yahoo's NHL stat ids. Ten of these were read off this league's own standings
# table with the column order to match them against, so they are observed, not
# guessed: 1, 2, 4, 8, 14, 19, 23, 26, 27, 32. The rest follow Yahoo's own
# published category order. Anything not in here prints as "#id" rather than a
# label that might be wrong - a panel that lies is worse than one that shrugs.
STAT_NAME = {
    "1": "G", "2": "A", "3": "P", "4": "+/-", "5": "PIM",
    "6": "PPG", "7": "PPA", "8": "PPP", "9": "SHG", "10": "SHA",
    "11": "SHP", "12": "GWG", "13": "GTG", "14": "SOG", "15": "SH%",
    "16": "FW", "17": "FL", "18": "GS", "19": "W", "20": "L",
    "22": "GA", "23": "GAA", "24": "SA", "25": "SV", "26": "SV%",
    "27": "SHO", "31": "HIT", "32": "BLK",
}

# Rates cannot be summed across a roster. GAA and SV% are ratios, and adding
# ten goalies' save percentages together is arithmetic nonsense, so the
# category page ranks only the counting stats and says so in its header.
RATE_STATS = ["15", "23", "26"]

# A slot of "--" means Yahoo has not put the player in today's lineup, which
# in practice means their club is not playing today. BN is benched, IR is on
# injured reserve; everything else is a starting slot tonight.
GAP_SHORT = {"GAMES BACK": "BACK", "GAMES UP": "UP"}

# Every column on every page is measured against its neighbour with this
# gutter, rather than parked at a hand-picked x. Two collisions on the
# team page came from hardcoded columns that were right for the data in
# front of me and wrong one character later.
GUT = 8
CREST_W = 18   # assets/logos
CREST_SM_W = 15  # assets/logos_sm
BENCH_SLOTS = ["BN", "IR", "IR+", "NA", "--", ""]

HURT = {"O": "OUT", "IR": "IR", "IR-LT": "IR-LT", "IR-NR": "IR",
        "DTD": "DTD", "NA": "NA", "SUSP": "SUSP", "COVID-19": "COVID"}
HURT_COLOR = {"O": RED, "IR": RED, "IR-LT": RED, "IR-NR": RED,
              "DTD": AMBER, "NA": DIM, "SUSP": RED, "COVID-19": AMBER}

ORD = ["TH", "ST", "ND", "RD", "TH", "TH", "TH", "TH", "TH", "TH"]

# Yahoo sends the club as the abbreviation the crest files are named after.
# Utah is the only one that disagrees with the repo's filename.
TEAM_FIX = {"UTA": "utah"}


def dget(d, k, dflt):
    if type(d) != "dict":
        return dflt
    v = d.get(k, dflt)
    return dflt if v == None else v


def num(v, dflt):
    """Leading integer of a string, or dflt. Yahoo sends ranks as strings."""
    s = str(v).strip()
    if s == "":
        return dflt
    neg = False
    if s[0] == "-" or s[0] == "+":
        neg = s[0] == "-"
        s = s[1:]
    n = 0
    got = False
    for ch in s.elems():
        if ch >= "0" and ch <= "9":
            n = n * 10 + (ord(ch) - 48)
            got = True
        elif ch == ".":
            break
        else:
            return dflt
    if not got:
        return dflt
    return -n if neg else n


def fnum(v):
    """A stat value, or zero. Rosters carry the odd null."""
    t = type(v)
    if t == "int" or t == "float":
        return v
    return 0


def shown(v):
    """63.0 -> 63, 63.5 -> 63.5. Roto half points are real; trailing
    zeroes are just noise on a panel this size."""
    f = fnum(v)
    if f == int(f):
        return str(int(f))
    return str(f)


def ordinal(n):
    if n >= 11 and n <= 13:
        return str(n) + "TH"
    return str(n) + ORD[n % 10]


# The panel fonts are ASCII. An NHL roster is full of Stutzle, Hronek,
# Forsberg and Lindholm - leave the accents in and the glyph is simply absent,
# with no error anywhere to say a letter went missing.
FOLD = [
    ["\u00c4", "A"], ["\u00c5", "A"], ["\u00c0", "A"], ["\u00c1", "A"], ["\u00c2", "A"],
    ["\u00c6", "AE"], ["\u00c7", "C"], ["\u010c", "C"], ["\u00c8", "E"], ["\u00c9", "E"],
    ["\u00ca", "E"], ["\u00cb", "E"], ["\u011a", "E"], ["\u00cd", "I"], ["\u00cc", "I"],
    ["\u00ce", "I"], ["\u00cf", "I"], ["\u00d1", "N"], ["\u0147", "N"], ["\u00d6", "O"],
    ["\u00d8", "O"], ["\u00d3", "O"], ["\u00d2", "O"], ["\u00d4", "O"], ["\u0158", "R"],
    ["\u0160", "S"], ["\u00dc", "U"], ["\u00da", "U"], ["\u00d9", "U"], ["\u016e", "U"],
    ["\u00dd", "Y"], ["\u017d", "Z"], ["\u00df", "SS"], ["\u0110", "D"], ["\u010e", "D"],
    ["\u0164", "T"], ["\u013d", "L"], ["\u0141", "L"],
]


def ascii_up(s):
    """Upper-case, then fold the accents a hockey roster is full of."""
    t = str(s).upper()
    for pair in FOLD:
        if pair[0] in t:
            t = t.replace(pair[0], pair[1])
    out = ""
    for ch in t.elems():
        out += ch if ch >= " " and ch <= "~" else ""
    return out


def clip(c, t, font, maxw):
    """Trim to fit. The renderer clips silently at the canvas edge, so a name
    that is one pixel too long vanishes a letter with no error anywhere."""
    s = ascii_up(t)
    if c.text_width(s, font) <= maxw:
        return s
    for i in range(len(s), 0, -1):
        if c.text_width(s[0:i], font) <= maxw:
            return s[0:i]
    return ""


def crest(p, folder = "logos"):
    """The asset name for a player's NHL club, or None if we have no crest.

    Two sets ship. `logos` is 18x15 for the page where the crests ARE the
    content; `logos_sm` is 15x12 so two injury rows fit a 32-pixel panel
    exactly. Both are rasterised from 500px art rather than resized at draw
    time - c.image only resamples nearest, which would undo the work."""
    ab = str(dget(p, "team", "")).lower()
    if ab == "":
        return None
    ab = TEAM_FIX.get(ab.upper(), ab)
    return "assets/" + folder + "/nhl_" + ab + ".png"


def card(c, title, line, tint):
    """Every failure says which one it is. A blank panel is the one outcome
    that tells the owner nothing."""
    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    c.rect(0, 0, 191, 7, fill = tint)
    c.text("YAHOO FANTASY HOCKEY", 4, 1, font = "5x7", color = WHITE)
    c.text(title, 96, 11, font = "9x12_bold", color = WHITE, align = "center")
    c.text(line, 96, 25, font = "4x5", color = DIM, align = "center")


# ------------------------------------------------------------------- data
def pull(ctx):
    """One GET, shared by every page. Returns [league, players] or a reason.

    `load` would be the natural name for this and it is a Starlark keyword -
    `gdn check` passes it and only the renderer complains, so it is `pull`."""
    lid = str(dget(ctx.inputs, "leagueid", "")).strip()
    if lid == "":
        return "NOID"
    r = http.get(PUB + "?league_id=" + lid + "&format=json&player_image_type=17",
                 headers = UA, ttl_seconds = TTL)
    sc = r["status_code"]
    if sc == 403:
        # Yahoo answers 403 for a league that exists but is not public. This
        # is THE failure a new owner hits, so it gets its own card instead of
        # being lumped in with a network error they cannot do anything about.
        return "PRIVATE"
    if sc == 404:
        return "NOLEAGUE"
    if sc != 200:
        return "DOWN"
    j = r["json"]
    if j == None:
        return "BAD"
    svc = dget(j, "service", {})
    lg = dget(dget(svc, "leagues", {}), lid, None)
    if lg == None:
        return "PRIVATE"
    if len(dget(lg, "teams", {})) == 0:
        return "PRIVATE"
    return [lg, dget(svc, "players", {})]


def fail(c, why):
    if why == "NOID":
        return card(c, "SET LEAGUE ID", "THE NUMBER IN YOUR LEAGUE URL", BAND)
    if why == "PRIVATE":
        return card(c, "LEAGUE IS PRIVATE", "TURN ON PUBLIC VIEWING IN SETTINGS", "#7A2230")
    if why == "NOLEAGUE":
        return card(c, "NO SUCH LEAGUE", "CHECK THE ID IN YOUR LEAGUE URL", "#7A2230")
    if why == "DOWN":
        return card(c, "YAHOO UNREACHABLE", "WILL RETRY ON THE NEXT REFRESH", "#7A2230")
    return card(c, "BAD RESPONSE", "YAHOO SENT SOMETHING UNREADABLE", "#7A2230")


def scoring_cats(lg):
    """The league's OWN scoring categories, in its own order.

    The first build hard-coded eight ids and would have mislabelled every
    league that scores hits, faceoffs or penalty minutes. The feed says which
    categories a league scores, so the panel asks rather than assumes."""
    out = []
    for s in dget(lg, "stats", []):
        if type(s) != "dict":
            continue
        if not s.get("isScoring", False):
            continue
        sid = str(dget(s, "id", ""))
        if sid == "" or sid in RATE_STATS:
            continue
        out.append([sid, STAT_NAME.get(sid, "#" + sid), bool(s.get("isNegative", False))])
    return out


def ladder(lg):
    ts = []
    for t in dget(lg, "teams", {}).values():
        ts.append(t)
    return sorted(ts, key = lambda t: num(dget(t, "rank", "99"), 99))


def mine(lg, ctx):
    """Match on team number first, then on any part of the name. Falling back
    to the leader means a panel with a typo in it still shows the league
    rather than an error about the typo."""
    want = ascii_up(dget(ctx.inputs, "team", ""))
    rows = ladder(lg)
    if want == "":
        return rows[0]
    for t in rows:
        if str(dget(t, "id", "")) == want:
            return t
    for t in rows:
        if want in ascii_up(dget(t, "name", "")):
            return t
    return rows[0]


def live_of(t):
    rg = dget(t, "remainingGames", {})
    for v in rg.values():
        if type(v) == "dict":
            return [num(dget(v, "live_games", 0), 0),
                    num(dget(v, "remaining_games", 0), 0),
                    num(dget(v, "completed_games", 0), 0)]
    return [0, 0, 0]


def roster(lg, players, t):
    """The team's roster, joined to the player records, newest info first.

    Yahoo returns the roster as ids with a lineup slot; the names, clubs and
    positions live in a separate `players` map keyed by the same id."""
    out = []
    for r in dget(t, "players", []):
        if type(r) != "dict":
            continue
        p = dget(players, str(dget(r, "id", "")), {})
        if type(p) != "dict" or len(p) == 0:
            continue
        out.append([r, p])
    return out


def starters(lg, players, t):
    """Players Yahoo has in a scoring slot today."""
    out = []
    for rp in roster(lg, players, t):
        if str(dget(rp[0], "position", "")) not in BENCH_SLOTS:
            out.append(rp)
    return out


def injured(lg, players, t):
    out = []
    for rp in roster(lg, players, t):
        st = str(dget(rp[0], "status", ""))
        if st != "" and st in HURT:
            out.append(rp)
    return sorted(out, key = lambda rp: 0 if str(dget(rp[0], "status", "")) == "DTD" else 1)


def roster_ranks(lg, players, cats):
    """Rank every team by its roster's season total in each category.

    This is NOT Yahoo's roto maths. Yahoo counts what a player produced while
    he was on your roster; this counts what the men on your roster have
    produced all season, wherever they were. It answers "is my roster built
    for this category", which is the question a panel can actually serve, and
    the page is headed ROSTER RANK so nobody reads it as the standings."""
    totals = {}
    for tid, tm in dget(lg, "teams", {}).items():
        s = {}
        for r in dget(tm, "players", []):
            ps = dget(r, "stats", {})
            if type(ps) != "dict":
                # a player who has not dressed carries stats as an empty list
                continue
            for cat in cats:
                s[cat[0]] = fnum(s.get(cat[0], 0)) + fnum(ps.get(cat[0], 0))
        totals[str(tid)] = s
    ranks = {}
    for cat in cats:
        sid = cat[0]
        order = sorted(totals.keys(), key = lambda k: fnum(totals[k].get(sid, 0)),
                       reverse = not cat[2])
        for i in range(len(order)):
            ranks.setdefault(order[i], {})[sid] = i + 1
    return [ranks, len(totals)]


def rank_color(r, n):
    if r == 0 or n == 0:
        return DIM
    if r <= max(1, n // 3):
        return GREEN
    if r > n - max(1, n // 3):
        return RED
    return AMBER


def band(c, lg, right):
    c.rect(0, 0, 191, 7, fill = BAND)
    c.rect(0, 7, 191, 7, fill = LIP)
    name = str(dget(lg, "scoringType", "")).upper()
    tag = "ROTO" if name == "ROTO" else "H2H"
    rt = ascii_up(right)
    # ROSTER RANK is nearly half the panel. Clipping the left side would eat
    # the league id a character at a time and leave a number that is simply
    # wrong, so the id is dropped whole when it does not fit.
    room = (190 - c.text_width(rt, "6x8")) - GUT - 2
    lt = "YAHOO " + tag + " " + str(dget(lg, "id", ""))
    for cand in [lt, "YAHOO " + tag, tag]:
        if c.text_width(cand, "6x8") <= room:
            lt = cand
            break
    c.text(clip(c, lt, "6x8", room), 2, 0, font = "6x8", color = WHITE)
    c.text(rt, 190, 0, font = "6x8", color = WHITE, align = "right")


def week_label(lg):
    w = dget(lg, "weekInfo", {})
    n = num(dget(w, "week", 0), 0)
    return ("WK %d" % n) if n > 0 else "SEASON"


# -------------------------------------------------------- page 1: standings
def standings(c, ctx):
    """Who is winning, and where you are in it.

    Three rows is what 32 pixels holds under a header. When the panel's owner
    is outside the top three the third row becomes theirs, because a table
    that never shows you your own team is a table about other people."""
    d = pull(ctx)
    if type(d) == "string":
        return fail(c, d)
    lg = d[0]
    rows = ladder(lg)
    me = mine(lg, ctx)
    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    band(c, lg, week_label(lg))

    show = rows[0:3]
    mr = num(dget(me, "rank", "99"), 99)
    if mr > 3 and len(rows) >= 3:
        show = [rows[0], rows[1], me]

    roto = str(dget(lg, "scoringType", "roto")) == "roto"
    for i in range(len(show)):
        t = show[i]
        y = 8 + i * 8
        is_me = dget(t, "id", "") == dget(me, "id", "")
        r = num(dget(t, "rank", "0"), 0)
        ink = WHITE if is_me else (ICE if r == 1 else DIM)

        # Three 8-pixel rows of an 8-pixel font leave no leading at all, so
        # the rows have to be told apart by tint rather than by white space.
        if is_me:
            c.rect(0, y, 191, y + 7, fill = ROW_ME)
            c.rect(0, y, 1, y + 7, fill = GOLD)
        elif i % 2 == 1:
            c.rect(0, y, 191, y + 7, fill = ROW_ALT)
        c.text(str(r), 15, y, font = "6x8",
               color = GOLD if r == 1 else ink, align = "right")
        if roto:
            val = shown(dget(t, "pf", 0))
        else:
            val = "%d-%d-%d" % (num(dget(t, "wins", 0), 0),
                                num(dget(t, "losses", 0), 0),
                                num(dget(t, "ties", 0), 0))
        vw = c.text_width(val, "6x8")
        c.text(clip(c, dget(t, "name", "?"), "6x8",
                    (190 - vw) - GUT - 19), 19, y,
               font = "6x8", color = ink)
        c.text(val, 190, y, font = "6x8", color = ink, align = "right")


# ------------------------------------------------------------- page 2: team
def team(c, ctx):
    """Your standing, as one number you can read across a room.

    The gap matters more than the total - nobody knows what 63.5 roto points
    feels like, everybody knows what ten and a half points behind feels
    like - so the gap gets the accent and the total gets the plain ink."""
    d = pull(ctx)
    if type(d) == "string":
        return fail(c, d)
    lg = d[0]
    me = mine(lg, ctx)
    rows = ladder(lg)
    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    band(c, lg, week_label(lg))

    r = num(dget(me, "rank", "0"), 0)
    lv = live_of(me)

    # The badge is sized to its own text. It used to be a fixed 148..189 box
    # with the words centred at 168, which fits "6 ON ICE" and spills two
    # pixels of dark ink past the green at "12 ON ICE" - and a busy night
    # puts a dozen of your men on the ice at once.
    ont = "%d ON ICE" % lv[0] if lv[0] > 0 else ""
    bx0 = 191
    if ont != "":
        bx0 = 189 - c.text_width(ont, "4x5") - 6
    c.text(str(r), 2, 9, font = "16x24_bold", color = WHITE)
    rw = c.text_width(str(r), "16x24_bold")
    od = ORD[r % 10] if not (r >= 11 and r <= 13) else "TH"
    c.text(od, 2 + rw + 1, 10, font = "6x8", color = DIM)

    # The name starts where the ordinal ends, not at a fixed column: a
    # two-digit rank makes the hero 16 pixels wider and 14TH ran straight
    # under the name. The right stop is the ON ICE badge when it is up.
    nx = 2 + rw + 1 + c.text_width(od, "6x8") + 4
    c.text(clip(c, dget(me, "name", "?"), "9x12_bold", bx0 - GUT - nx), nx, 8,
           font = "9x12_bold", color = WHITE)

    # A 9x12 name occupies rows 8-19 and a 6x8 value drawn low enough to clear
    # it would run past row 31, so the label stops being a row of its own and
    # becomes a small suffix sitting low against the value.
    roto = str(dget(lg, "scoringType", "roto")) == "roto"
    if roto:
        val = shown(dget(me, "pf", 0))
        lab = "PTS"
        col = ICE
    else:
        val = "%d-%d-%d" % (num(dget(me, "wins", 0), 0),
                            num(dget(me, "losses", 0), 0),
                            num(dget(me, "ties", 0), 0))
        lab = "W-L-T"
        col = ICE
    vw = c.text_width(val, "6x8")
    c.text(val, nx, 22, font = "6x8", color = col)
    c.text(lab, nx + vw + 3, 25, font = "4x5", color = DIM)
    lend = nx + vw + 3 + c.text_width(lab, "4x5")

    # The gap, in whatever currency the league counts in. A head-to-head
    # league has no running points total, so the right half of this page sat
    # empty until games back went in - which is the number those leagues
    # actually quote anyway.
    gv = ""
    gl = ""
    gc = GOLD
    other = rows[1] if r == 1 and len(rows) > 1 else rows[0]
    if roto:
        diff = fnum(dget(me, "pf", 0)) - fnum(dget(other, "pf", 0))
    else:
        diff = ((num(dget(me, "wins", 0), 0) - num(dget(other, "wins", 0), 0)) +
                (num(dget(other, "losses", 0), 0) - num(dget(me, "losses", 0), 0)))
        diff = diff / 2.0
    if r == 1 and len(rows) > 1 and diff == 0:
        # Two teams can share the top of a head-to-head table outright, and
        # "+0 GAMES UP" is a true statement that reads like a bug.
        gv = "TIED"
        gl = "AT TOP"
    elif r == 1 and len(rows) > 1:
        gv = "+" + shown(diff)
        gl = "AHEAD" if roto else "GAMES UP"
        gc = GREEN
    elif r > 1:
        gv = shown(diff) if diff < 0 else "-" + shown(diff)
        gl = "BEHIND" if roto else "GAMES BACK"
    # Anchored off the right edge, not a fixed x: a head-to-head record plus
    # its W-L-T suffix runs to x=107, and a column at 110 put the minus sign
    # of the gap hard against the T. Falls back to the short label, then
    # drops the label entirely, rather than letting either half clip.
    if gv != "":
        gw = c.text_width(gv, "6x8")
        for cand in [gl, GAP_SHORT.get(gl, gl), ""]:
            gl = cand
            tw = gw + (3 + c.text_width(gl, "4x5") if gl != "" else 0)
            if 190 - tw >= lend + 8:
                break
        gx = 190 - gw - (3 + c.text_width(gl, "4x5") if gl != "" else 0)
        if gx < lend + 8:
            gx = lend + 8
        c.text(gv, gx, 22, font = "6x8", color = gc)
        if gl != "":
            c.text(gl, gx + gw + 3, 25, font = "4x5", color = DIM)

    if ont != "":
        c.rect(bx0, 9, 189, 17, fill = GREEN)
        c.text(ont, (bx0 + 189) // 2, 11, font = "4x5",
               color = "#05240F", align = "center")


# ------------------------------------------------------------- page 3: cats
def cats(c, ctx):
    """Where your roster is strong, one column per category the league scores.

    The categories come from the league's own settings, so a league that
    scores hits and penalty minutes gets hits and penalty minutes - the first
    build hard-coded eight ids and would have mislabelled every league that
    does not use Yahoo's defaults."""
    d = pull(ctx)
    if type(d) == "string":
        return fail(c, d)
    lg = d[0]
    players = d[1]
    me = mine(lg, ctx)
    cl = scoring_cats(lg)
    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    band(c, lg, "ROSTER RANK")
    if len(cl) == 0:
        c.text("NO SCORING CATEGORIES", 96, 18, font = "6x8",
               color = DIM, align = "center")
        return

    rr = roster_ranks(lg, players, cl)
    ranks = dget(rr[0], str(dget(me, "id", "")), {})
    n = rr[1]

    show = cl[0:10]
    w = 192 // len(show)
    off = (192 - w * len(show)) // 2  # 7 cats leave 3px; centre it, do not drift
    for i in range(len(show)):
        cat = show[i]
        cx = off + i * w + w // 2
        r = num(dget(ranks, cat[0], 0), 0)
        col = rank_color(r, n)
        c.text(clip(c, cat[1], "4x5", w - 2), cx, 10, font = "4x5",
               color = DIM, align = "center")
        c.text(str(r) if r > 0 else "-", cx, 16, font = "6x8",
               color = col, align = "center")
        # A track with a filled portion, so the row reads as a shape before
        # anyone compares eight small numbers. A bare bar gave the bottom
        # categories two lit pixels, which read as dirt rather than last place.
        half = (w - 4) // 2
        c.rect(cx - half, 28, cx + half, 29, fill = TRACK)
        if r > 0 and n > 0:
            fillw = (n - r + 1) * (half * 2) // n
            if fillw > 0:
                c.rect(cx - half, 28, cx - half + fillw, 29, fill = col)


# ---------------------------------------------------------- page 4: tonight
def tonight(c, ctx):
    """Who you have in action, as the crests of the clubs they play for.

    The count is live this minute; the crests are everyone Yahoo has in a
    scoring slot today. The feed gives live games per TEAM, not per player, so
    it cannot say which of these clubs are the ones on the ice - the page says
    LINEUP over the crests rather than implying it knows."""
    d = pull(ctx)
    if type(d) == "string":
        return fail(c, d)
    lg = d[0]
    players = d[1]
    me = mine(lg, ctx)
    lv = live_of(me)
    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    band(c, lg, "TONIGHT")

    live = lv[0]
    hero = str(live)
    c.text(hero, 2, 9, font = "16x24_bold", color = GREEN if live > 0 else DIM)
    hw = c.text_width(hero, "16x24_bold")
    c.text("ON", 3 + hw, 12, font = "4x5", color = DIM)
    c.text("ICE", 3 + hw, 18, font = "4x5", color = DIM)

    ow = c.text_width("ICE", "4x5")
    if c.text_width("ON", "4x5") > ow:
        ow = c.text_width("ON", "4x5")
    x0 = 3 + hw + ow + 3
    c.text("LINEUP", x0, 9, font = "4x5", color = DIM)
    c.text("%d LEFT" % lv[1], 190, 9, font = "4x5", color = DIM, align = "right")

    # Crests, de-duplicated: one club shown once however many of your men
    # play for it, because the same logo twice reads as a rendering fault.
    seen = []
    arts = []
    for rp in starters(lg, players, me):
        a = crest(rp[1])
        if a != None and a not in seen:
            seen.append(a)
            arts.append(a)

    x = x0
    for a in arts:
        if x + CREST_W - 1 > 190:   # past here the crest would clip the edge
            break
        c.image(a, x, 17)
        x += 19                     # one clear pixel between adjacent crests
    if len(arts) == 0:
        c.text("NOBODY IN TONIGHT", x0, 20, font = "4x5", color = DIM)


# --------------------------------------------------------- page 5: injuries
def injuries(c, ctx):
    """The page that asks you to do something.

    Day-to-day sorts above out-for-the-season, because the man who might play
    tonight is the one whose slot you still have a decision to make about."""
    d = pull(ctx)
    if type(d) == "string":
        return fail(c, d)
    lg = d[0]
    players = d[1]
    me = mine(lg, ctx)
    hurt = injured(lg, players, me)
    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    band(c, lg, "%d HURT" % len(hurt) if len(hurt) > 0 else "FIT")

    if len(hurt) == 0:
        c.text("NOBODY ON THE LIST", 96, 16, font = "6x8",
               color = GREEN, align = "center")
        c.text("EVERY MAN AVAILABLE", 96, 25, font = "4x5",
               color = DIM, align = "center")
        return

    for i in range(min(2, len(hurt))):
        r = hurt[i][0]
        p = hurt[i][1]
        y = 8 + i * 12
        if i % 2 == 1:
            c.rect(0, y, 191, y + 11, fill = ROW_ALT)
        a = crest(p, "logos_sm")
        if a != None:
            c.image(a, 2, y)
        st = str(dget(r, "status", ""))
        lab = HURT.get(st, st)
        lw = c.text_width(lab, "4x5")
        c.rect(189 - lw - 2, y + 2, 190, y + 8, fill = HURT_COLOR.get(st, DIM))
        c.text(lab, 189 - lw, y + 3, font = "4x5", color = "#0B0B12")
        inx = 2 + CREST_SM_W + 7   # left margin, crest, breathing room
        c.text(clip(c, dget(p, "name", "?"), "6x8",
                    (189 - lw - 2) - GUT - inx), inx, y + 2,
               font = "6x8", color = WHITE)


# ----------------------------------------------------------- page 0: splash
# Palette for the splash only. The rest of the app is a data panel and uses
# the flat set above; this page is the broadcast open and gets its own.
SP_PURPLE = "#6001D2"
SP_VIOLET = "#9B4DFF"
SP_NAVY = "#060C1C"
SP_SKY = "#0E1A33"
SP_ICEB = "#78CFFF"
SP_SILVER = "#C4CEDA"
SP_BRIGHT = "#F5F8FF"
SP_RED = "#E62E3D"

SP_CROWD = "#111B30"
SP_CROWD_LIT = "#243352"
SP_ICE_HI = "#1B3A5E"
SP_ICE_LO = "#0A1627"

LIGHT_X = [10, 48, 86, 124, 162]
SUB = "FANTASY LEAGUE"


def lights(c):
    """Overhead pods, four lamps apiece, with the glow they throw.

    Drawn before anything else so the branding and the puck both sit in front
    of the light rather than being washed by it."""
    for lx in LIGHT_X:
        c.rect(lx - 3, 0, lx + 8, 3, fill = "#101C33")
        for i in range(4):
            x = lx + i * 3
            if x > 191:
                continue
            c.rect(x, 1, x + 1, 1, fill = SP_BRIGHT)
            c.pixel(x, 2, SP_ICEB)
        c.rect(lx - 1, 3, lx + 10, 3, fill = "#16263F")


def crowd(c):
    """A dark stand, lit unevenly. Seats are suggested, never drawn - at four
    pixels of height a literal crowd is just noise under the wordmark."""
    c.rect(0, 4, 191, 9, fill = SP_CROWD)
    for i in range(32):
        x = i * 6 + (3 if i % 2 else 0)
        if x > 190:
            continue
        c.pixel(x, 5, SP_CROWD_LIT)
        if i % 3 == 0:
            c.pixel(x + 1, 7, "#1A2740")


def streaks(c):
    """One long sweep across the back wall, with a bloom where it crosses.

    The first pass drew five crossing lines and they read as a scratched
    panel rather than as motion. One sweep, thickened in the middle and faded
    at both ends, is what actually reads as a sweep at this size."""
    # The sweep used to run from row 17 up to row 5 straight through the
    # lockup, and it was half the reason the subtitle looked like it curved
    # upward. It now sits above the branding and stays nearly level.
    c.line(0, 3, 191, 1, "#1B0F38")
    c.line(0, 4, 191, 2, "#2A1356")
    c.line(112, 9, 191, 7, "#3B1E7A")
    c.line(124, 11, 191, 9, "#4E2A9C")
    # a wash of light behind the right half, so the net is not sitting in a
    # dead corner while the branding gets all the atmosphere
    c.gradient_rect(112, 4, 191, 11, "#17213C", SP_NAVY, horizontal = False)
    c.line(112, 10, 191, 7, "#243457")


def ice(c):
    """The sheet, its two rink lines in perspective, and the lamps reflected
    in it. The reflections are what stop the bottom band reading as a floor."""
    c.gradient_rect(0, 25, 191, 31, SP_ICE_HI, SP_ICE_LO, horizontal = False)
    # The board was #3E78AA and cut the panel in half - it pulled the eye
    # harder than the wordmark did. It only has to say "the ice starts here".
    c.rect(0, 25, 191, 25, fill = "#2A5A86")
    # Rink markings run WITH the ice, not across it. The first pass put two
    # short vertical stubs in red at the top of the band and they read as two
    # stray dots rather than as a blue line and a red line in perspective.
    c.line(0, 29, 191, 27, "#1E4E86")
    c.line(0, 30, 191, 28, "#28639F")
    c.line(0, 28, 96, 26, "#7A2634")
    c.line(96, 26, 191, 29, "#7A2634")
    for lx in LIGHT_X:
        c.rect(lx + 1, 26, lx + 4, 27, fill = "#36699A")
        c.pixel(lx + 2, 29, "#1E3A58")


def goal(c, x0, y0):
    """A net seen slightly from the left: two posts, a bar, and the mesh.

    The mesh is drawn as a sparse lattice rather than every strand - at this
    size a filled grid turns into a grey block and the goal stops reading."""
    x1 = x0 + 30
    c.rect(x0, y0, x1, y0 + 1, fill = SP_RED)
    c.rect(x0, y0, x0 + 1, y0 + 12, fill = SP_RED)
    c.rect(x1 - 1, y0, x1, y0 + 12, fill = SP_RED)
    c.rect(x0, y0 + 12, x1, y0 + 12, fill = "#8E1C27")
    for i in range(7):
        gx = x0 + 3 + i * 4
        if gx < x1 - 1:
            c.line(gx, y0 + 2, gx - 2, y0 + 11, "#39506E")
    for j in range(3):
        gy = y0 + 3 + j * 3
        c.line(x0 + 2, gy, x1 - 2, gy - 1, "#32465F")
    c.rect(x0 + 2, y0 + 2, x0 + 3, y0 + 10, fill = "#1A2A3F")


def spray(c, px, py):
    """Chips of ice trailing the puck, brightest nearest the body."""
    c.pixel(px - 2, py + 4, SP_ICEB)
    c.pixel(px - 4, py + 7, "#5BA9D8")
    c.pixel(px - 3, py + 10, SP_BRIGHT)
    c.pixel(px - 6, py + 5, "#3E78AA")
    c.pixel(px - 7, py + 9, "#2F5D86")
    c.pixel(px + 26, py + 6, "#4E8FC2")
    c.pixel(px + 28, py + 9, "#2F5D86")
    # Contact: a hard shadow directly under the body and a short smear of it
    # out to the right. Without this the puck hangs in the air.
    c.rect(px + 2, py + 14, px + 21, py + 14, fill = "#071020")
    c.rect(px + 5, py + 15, px + 18, py + 15, fill = "#0D1D33")
    c.rect(px + 3, py + 13, px + 20, py + 13, fill = "#132A45")


def banner(c, x0, y0, w, h, cut):
    """The level bar the subtitle sits in.

    This leaned five pixels to the right at first and, with the light sweep
    rising behind it, the whole left side read as tilting - the lettering
    looked like it curved upward even though every glyph sat on one baseline.
    The body is level now; only the two end caps are cut, which keeps it a
    broadcast lower third rather than a plain rectangle."""
    for i in range(h):
        y = y0 + i
        # both caps slope the same way, so the bar reads as cut rather than
        # as a parallelogram leaning off its baseline
        a = x0 + (h - 1 - i) * cut // (h - 1)
        b = x0 + w - (h - 1 - i) * cut // (h - 1)
        if i == 0:
            c.rect(a, y, b, y, fill = SP_VIOLET)
        elif i == h - 1:
            c.rect(a, y, b, y, fill = "#30016E")
        else:
            c.rect(a, y, b, y, fill = SP_PURPLE)
    c.line(x0 + cut, y0, x0, y0 + h - 1, SP_VIOLET)
    c.line(x0 + w - cut, y0, x0 + w, y0 + h - 1, "#B07CFF")


def splash(c, ctx):
    """The broadcast open: arena behind, lockup left, puck and net right.

    The panel is 192x32 and the reference is a wide title card, so nothing is
    traced from it - the composition is rebuilt to these proportions. There is
    no entrance animation because a GLANCE page is a still frame; the renderer
    draws one image per refresh and has no timeline to run."""
    c.clear()
    c.gradient_rect(0, 0, 191, 24, SP_SKY, SP_NAVY, horizontal = False)
    lights(c)
    crowd(c)
    streaks(c)
    ice(c)

    goal(c, 158, 13)
    px = 124
    py = 14
    spray(c, px, py)
    c.image("assets/splash_puck.png", px, py)

    banner(c, 4, 17, 88, 8, 4)
    tx = 11
    for ch in SUB.elems():
        if ch != " ":
            c.text(ch, tx, 19, font = "4x5", color = SP_BRIGHT)
        tx += 5

    c.image("assets/splash_yahoo.png", 3, 2)
    c.image("assets/splash_shield.png", 57, 2)
    c.image("assets/splash_nhl.png", 73, 4)
