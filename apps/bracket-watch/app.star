# Bracket Watch (192x32): projected men's or women's NCAA tournament field.
#
# Numbers come from a college basketball model (ratings, 5,000 simulated
# seasons, conference tournaments, a selection and seeding formula fitted to
# past NCAA fields) that a scheduled job rebuilds every hour and publishes as
# one JSON file per gender (github.com/cdav23/bracket-watch-data). The app
# reads that file - GitHub first, the jsDelivr mirror if GitHub doesn't
# answer - and draws it. Data more than STALE_HOURS old is labeled with its
# date; with no data at all every page shows a short unavailable card.
#
# Pages: intro, No. 1 seeds (two pages), Last Four Byes, Last Four In,
# First Four Out, Next Four Out, your team. Bubble pages show at-large
# chances (making the field without the automatic bid), the order the lists
# are drawn in; the your-team page shows the overall chance.

FEEDS = [
    "https://raw.githubusercontent.com/cdav23/bracket-watch-data/feed/feed_%s.json",
    "https://cdn.jsdelivr.net/gh/cdav23/bracket-watch-data@feed/feed_%s.json",
]
FEED_TTL = 900
STALE_HOURS = 3

INK = "#F4F7FF"
DIM = "#8E9AB2"
FAINT = "#2E3546"
AMBER = "#E8B04A"
GREEN = "#3FCF6E"
LIME = "#B6E35A"
RED = "#E5484D"
ORANGE = "#E58A4D"
SKY = "#5AB8FF"
FAINT_TEXT = "#5A647A"
CHIP = {"m": "#1D4ED8", "w": "#C2185B"}
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

def gender(ctx):
    v = str(ctx.inputs.get("gender", "Men")).upper()
    return "w" if v.startswith("W") else "m"

def get_feed(ctx):
    for url in FEEDS:
        resp = http.get(url % gender(ctx), ttl_seconds = FEED_TTL)
        if resp["status_code"] != 200 or type(resp["json"]) != "dict":
            continue
        f = resp["json"]
        if f.get("v") == 1 and type(f.get("teams")) == "dict" and len(f.get("one", [])) == 4:
            f["_now"] = ctx.now.unix
            return f
    return None

def days_from_civil(y, m, d):
    y = y - 1 if m <= 2 else y
    era = y // 400
    yoe = y - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def updated_unix(f):
    u = f["updated"]
    return (days_from_civil(int(u[0:4]), int(u[5:7]), int(u[8:10])) * 86400 +
            int(u[11:13]) * 3600 + int(u[14:16]) * 60)

def stale_tag(f):
    # "" when fresh, else "AS OF NOV 30"
    if f["_now"] - updated_unix(f) <= STALE_HOURS * 3600:
        return ""
    return "AS OF " + et_day(f)

def et_day(f):
    return et_date(updated_unix(f))

def et_date(unix):
    # "NOV 30" in US Eastern time (EST; the season's few DST weeks only shift
    # the 11 PM-midnight hour)
    u = unix - 5 * 3600
    days = u // 86400
    z = days + 719468
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    return MONTHS[m - 1] + " " + str(d)

# ---------- drawing helpers ----------

KEYS = "0123456789abcdefghijklmnopqrstuvwxyz"

def draw_logo(c, lg, x, y, size):
    if lg == None:
        return
    p = lg["p"]
    d = lg["d"]
    for row in range(size):
        col = 0
        for _ in range(size):
            if col >= size:
                break
            ch = d[row * size + col]
            run = 1
            for k in range(col + 1, size):
                if d[row * size + k] != ch:
                    break
                run += 1
            if ch != ".":
                c.rect(x + col, y + row, x + col + run - 1, y + row, fill = "#" + p[KEYS.index(ch)])
            col += run

def arrow(c, x, y, up, color):
    for i in range(3):
        if up:
            c.rect(x + 2 - i, y + i, x + 2 + i, y + i, fill = color)
        else:
            c.rect(x + i, y + i, x + 4 - i, y + i, fill = color)

def move(c, t, x, y):
    # seed-line move since yesterday; returns the width drawn
    ln = t.get("ln")
    pl = t.get("pl")
    if ln == None:
        return 0
    if pl == None:
        c.text("NEW", x, y, font = "4x5", color = GREEN)
        return c.text_width("NEW", "4x5")
    if ln == pl:
        return 0
    up = ln < pl
    col = GREEN if up else RED
    arrow(c, x, y + 1, up, col)
    n = str(pl - ln if up else ln - pl)
    c.text(n, x + 6, y, font = "4x5", color = col)
    return 6 + c.text_width(n, "4x5")

def odds_move(c, t, xr, y):
    # change in make-field odds since the start of yesterday, right-aligned at xr
    n = int(t["mk"] + 0.5) - int(t.get("pm", t["mk"]) + 0.5)
    if n == 0:
        return
    col = GREEN if n > 0 else RED
    txt = str(n if n > 0 else -n)
    w = c.text_width(txt, "4x5")
    c.text(txt, xr - w, y, font = "4x5", color = col)
    arrow(c, xr - w - 6, y + 1, n > 0, col)

def chevron(c, x, y, color):
    # small ">" 3 wide, 5 tall
    for i in range(3):
        c.rect(x + i, y + i, x + i, y + i, fill = color)
        c.rect(x + i, y + 4 - i, x + i, y + 4 - i, fill = color)

def region_name(f, t, short):
    # men: EAST / SOUTH / MIDWEST / WEST; women: regional city + number (PHILADELPHIA 1)
    rg = t.get("rg") or ""
    if f["g"] != "w":
        return rg.upper()
    n = f["regions"].get(rg, rg).upper()
    return n.replace("PHILADELPHIA", "PHILA") if short else n

def pct(v):
    if v == None:
        return "-"
    if v >= 99.5:
        return ">99%"
    if v < 1 and v > 0:
        return "<1%"
    return str(int(v + 0.5)) + "%"

def odds_color(v):
    if v >= 75:
        return GREEN
    if v >= 50:
        return LIME
    if v >= 25:
        return AMBER
    return RED

def name_fit(c, t, maxw, big):
    # [text, font]: full name, then a narrower font, then the short name, then the abbreviation
    fonts = ["5x7", "4x7"] if big else ["5x5", "4x5"]
    names = [t["n"].upper()]
    if t.get("s", "") != "":
        names.append(t["s"].upper())
    for n in names:
        for fnt in fonts:
            if c.text_width(n, fnt) <= maxw:
                return [n, fnt]
    return [t["a"].upper(), fonts[0]]

# tiles are TW wide at x 2 and 97, clear of the page border; header text on
# the right ends at RIGHT_X
TW = 93
RIGHT_X = 188

# short conference names for when the full one doesn't fit
CONF_SHORT = {
    "COASTAL ASSOCIATION": "CAA",
    "MISSOURI VALLEY": "MVC",
    "CONFERENCE USA": "C-USA",
    "HORIZON LEAGUE": "HORIZON",
    "PATRIOT LEAGUE": "PATRIOT",
    "MOUNTAIN WEST": "MW",
}

def border(c, ctx):
    # each page sits in its own box: full-height sides + bottom line
    ec = CHIP[gender(ctx)]
    c.line(0, 0, 0, 31, color = ec)
    c.line(191, 0, 191, 31, color = ec)
    c.line(0, 31, 191, 31, color = ec)

def header(c, g, title, color, right):
    lab = "WOMEN" if g == "w" else "MEN"
    w = c.text_width(lab, "4x5") + 4
    c.rect(0, 0, w - 1, 6, fill = CHIP[g])
    c.text(lab, 2, 1, font = "4x5", color = INK)
    c.text(title, w + 3, 0, font = "5x7", color = color)
    if right != "":
        c.text(right, RIGHT_X - c.text_width(right, "4x5"), 1, font = "4x5", color = DIM)

def rec(t):
    return str(t["w"]) + "-" + str(t["l"])

def offline(c, g):
    header(c, g, "BRACKET WATCH", AMBER, "")
    c.text("PROJECTION UNAVAILABLE", 96, 13, font = "5x7", color = DIM, align = "center")
    c.text("CHECK BACK SOON", 96, 23, font = "4x5", color = FAINT_TEXT, align = "center")

def city(s):
    return (s or "").split(",")[0].upper()

# ---------- bubble tiles ----------

def tile(c, f, tid, x, y, kind):
    # 95x12: logo | name + make-field % / record + move ... right tag
    t = f["teams"][tid]
    draw_logo(c, t.get("lg"), x, y, 12)
    mk = t["mk"] - t["au"]
    ptxt = pct(mk)
    pw = c.text_width(ptxt, "5x5")
    nf = name_fit(c, t, TW - 15 - pw - 4, False)
    c.text(nf[0], x + 15, y + 1, font = nf[1], color = INK)
    c.text(ptxt, x + TW - pw, y + 1, font = "5x5", color = odds_color(mk))
    sub = rec(t)
    c.text(sub, x + 15, y + 7, font = "4x5", color = DIM)
    used = 15 + c.text_width(sub, "4x5") + 4
    mw = move(c, t, x + used, y + 7)
    if mw > 0:
        used += mw + 4
    tag = ""
    col = SKY
    if kind == "seed":
        tag = str(t["ln"]) + " SEED"
    elif kind == "or":
        col = AMBER
        # where its Opening Round game is: Dayton / Wichita (men), the host campus (women)
        site = city(t.get("ors") or t.get("pod"))
        for cand in [site, site[:7]] if site != "" else ["OPEN RD"]:
            tag = cand
            if used + c.text_width(cand, "4x5") <= TW:
                break
    elif kind == "net" and t.get("net") != None:
        tag = "NET " + str(t["net"])
        col = DIM
    if tag != "" and used + c.text_width(tag, "4x5") <= TW:
        c.text(tag, x + TW - c.text_width(tag, "4x5"), y + 7, font = "4x5", color = col)

def list_page(c, ctx, key, title, color, right, kind):
    g = gender(ctx)
    f = get_feed(ctx)
    if f == None:
        return offline(c, g)
    st = stale_tag(f)
    header(c, g, title, color, st if st != "" else right)
    ids = f[key]
    for i in range(len(ids)):
        if i > 3:
            break
        tile(c, f, ids[i], 2 if i % 2 == 0 else 97, 7 if i < 2 else 19, kind)
    c.rect(96, 8, 96, 31, fill = FAINT)

# ---------- pages ----------

def updated_text(f):
    return et_day(f)

def comma(n):
    s = str(n)
    return s[:-3] + "," + s[-3:] if len(s) > 3 else s

def intro_body(c, ctx):
    g = gender(ctx)
    f = get_feed(ctx)
    if f == None:
        return offline(c, g)
    top = f["teams"][f["one"][0]]
    c.rect(0, 0, 191, 0, fill = CHIP[g])
    c.rect(0, 31, 191, 31, fill = CHIP[g])
    draw_logo(c, top.get("lb"), 3, 6, 20)
    c.text("BRACKET", 29, 3, font = "10x10", color = AMBER)
    c.text("WATCH", 29 + c.text_width("BRACKET", "10x10") + 5, 3, font = "10x10", color = INK)
    st = stale_tag(f)
    rows = [["rise", "TOP RISE", GREEN], ["fall", "TOP DROP", RED]]
    if st != "" or (f.get("rise") == None and f.get("fall") == None):
        # old data (its movers are old news) or nothing moved: what the field is
        c.text(("WOMEN'S" if g == "w" else "MEN'S") + " FIELD OF " + str(f["field"]), 29, 15, font = "4x5", color = SKY)
        c.text(st if st != "" else comma(f["sims"]) + " SIMULATED SEASONS", 29, 24, font = "4x5", color = AMBER if st != "" else DIM)
        return
    for i in range(2):
        key, lab, col = rows[i]
        tid = f.get(key)
        if tid == None:
            continue
        t = f["teams"][tid]
        y = 15 + 9 * i
        c.text(lab, 29, y, font = "4x5", color = DIM)
        x = 29 + c.text_width("TOP DROP", "4x5") + 5
        tail = pct(t["pm"]) + "    " + pct(t["mk"])
        nm = t["n"].upper()
        room = RIGHT_X - x - c.text_width(tail, "4x5") - 6
        if c.text_width(nm, "4x5") > room and t.get("s", "") != "":
            nm = t["s"].upper()
        if c.text_width(nm, "4x5") > room:
            nm = t["a"]
        c.text(nm, x, y, font = "4x5", color = INK)
        x += c.text_width(nm, "4x5") + 5
        a0 = pct(t["pm"])
        c.text(a0, x, y, font = "4x5", color = DIM)
        x += c.text_width(a0, "4x5") + 2
        chevron(c, x, y, col)
        c.text(pct(t["mk"]), x + 5, y, font = "4x5", color = col)

def one_tile(c, f, tid, n, x):
    t = f["teams"][tid]
    draw_logo(c, t.get("lb"), x, 10, 20)
    top = str(n) + " OVERALL"
    one = pct(t["one"])
    if c.text_width(top, "4x5") + 4 + c.text_width(one, "5x7") > TW - 23:
        top = "NO. " + str(n)
    c.text(top, x + 23, 9, font = "4x5", color = AMBER)
    nf = name_fit(c, t, TW - 23, True)
    c.text(nf[0], x + 23, 16, font = nf[1], color = INK)
    rg = region_name(f, t, False)
    if c.text_width(rg, "4x5") > TW - 23 - 16:
        rg = region_name(f, t, True)
    c.text(rg, x + 23, 25, font = "4x5", color = SKY)
    if f["g"] != "w":
        cw = c.text_width(rg, "4x5") + 4
        cy = city(f["regions"].get(t.get("rg") or "", ""))
        if cw + c.text_width(cy, "4x5") <= TW - 23 - 20:
            c.text(cy, x + 23 + cw, 25, font = "4x5", color = DIM)
    one = pct(t["one"])
    c.text(one, x + TW - c.text_width(one, "5x7"), 9, font = "5x7", color = odds_color(t["one"]))
    move(c, t, x + TW - 15, 25)

def one_page(c, ctx, part):
    g = gender(ctx)
    f = get_feed(ctx)
    if f == None:
        return offline(c, g)
    st = stale_tag(f)
    header(c, g, "NO. 1 SEEDS", AMBER, st if st != "" else "CHANCE AT A 1 SEED")
    ids = f["one"][part * 2:part * 2 + 2]
    one_tile(c, f, ids[0], part * 2 + 1, 2)
    c.rect(96, 8, 96, 31, fill = FAINT)
    one_tile(c, f, ids[1], part * 2 + 2, 97)

def seeds_a_body(c, ctx):
    one_page(c, ctx, 0)

def seeds_b_body(c, ctx):
    one_page(c, ctx, 1)

def byes_body(c, ctx):
    list_page(c, ctx, "byes", "LAST FOUR BYES", GREEN, "AT-LARGE %", "seed")

def last_in_body(c, ctx):
    list_page(c, ctx, "last_in", "LAST FOUR IN", AMBER, "OPENING ROUND", "or")

def first_out_body(c, ctx):
    list_page(c, ctx, "first_out", "FIRST FOUR OUT", RED, "AT-LARGE %", "net")

def next_out_body(c, ctx):
    list_page(c, ctx, "next_out", "NEXT FOUR OUT", ORANGE, "AT-LARGE %", "net")

def find_team(f, name):
    name = name.upper()
    for tid, t in f["teams"].items():
        if t["n"].upper() == name or t["a"].upper() == name:
            return tid
    return None

def short_day(iso):
    # ESPN times are UTC: a 7 PM Eastern tip on DEC 1 is listed as 00:00Z DEC 2
    return et_date(days_from_civil(int(iso[0:4]), int(iso[5:7]), int(iso[8:10])) * 86400 +
                   int(iso[11:13]) * 3600 + int(iso[14:16]) * 60)

def my_team_body(c, ctx):
    g = gender(ctx)
    f = get_feed(ctx)
    if f == None:
        return offline(c, g)
    want = str(ctx.inputs.get("team", "North Carolina"))
    tid = find_team(f, want)
    if tid == None:
        header(c, g, want.upper(), INK, "")
        c.text("NO " + ("WOMEN'S" if g == "w" else "MEN'S") + " TEAM IN DIVISION I", 96, 17, font = "4x5", color = DIM, align = "center")
        return
    t = f["teams"][tid]
    draw_logo(c, t.get("lb"), 2, 6, 20)
    ln = t.get("ln")
    x = 25
    if ln != None:
        s = str(ln)
        c.text(s, x, 2, font = "16x20", color = INK)
        c.text("SEED", x + c.text_width(s, "16x20") + 2, 4, font = "4x5", color = DIM)
        move(c, t, x + c.text_width(s, "16x20") + 2, 11)
        c.text(region_name(f, t, True), x, 25, font = "4x5", color = SKY)
    else:
        c.text("OUT", x, 2, font = "16x20", color = RED)
        dropped = tid in f.get("dropped", [])
        lab = "DROPPED" if dropped else ("FIRST 4" if tid in f["first_out"] else ("NEXT 4" if tid in f["next_out"] else ""))
        c.text(lab, x, 25, font = "4x5", color = RED if dropped else ORANGE)
    lx = 80
    if ln != None:
        # the name column starts clear of the big seed number + SEED
        lx = max(lx, x + c.text_width(str(ln), "16x20") + 2 + c.text_width("SEED", "4x5") + 5)
    else:
        lx = max(lx, x + c.text_width("OUT", "16x20") + 5)
    nf = name_fit(c, t, RIGHT_X - lx - 26, True)
    c.text(nf[0], lx, 1, font = nf[1], color = INK)
    mk = pct(t["mk"])
    c.text(mk, RIGHT_X - c.text_width(mk, "5x7"), 1, font = "5x7", color = odds_color(t["mk"]))
    odds_move(c, t, RIGHT_X, 9)
    l2 = rec(t) + ("  NET " + str(t["net"]) if t.get("net") != None else "")
    if t.get("ap") != None:
        l2 += "  AP " + str(t["ap"])
    c.text(l2, lx, 9, font = "4x5", color = DIM)
    vs = t.get("vs") or []
    if ln != None and len(vs) > 0:
        room = RIGHT_X - lx
        if t.get("or"):
            # its own Opening Round game first (the last entry is the other team in that game)
            p = f["teams"][vs[-1]]
            l3 = ""
            for cand in ["OPEN RD VS " + p["n"].upper(), "OPEN RD VS " + (p.get("s") or p["n"]).upper(),
                         "OPEN RD VS " + p["a"], "OR VS " + p["a"]]:
                l3 = cand
                if c.text_width(cand, "4x5") <= room:
                    break
            c.text(l3, lx, 16, font = "4x5", color = AMBER)
        else:
            sd = "VS " + str(17 - ln) + " "
            if len(vs) > 1:
                # first-round opponent still to come out of an Opening Round game
                l3 = sd + f["teams"][vs[0]]["a"] + " / " + f["teams"][vs[1]]["a"]
            else:
                o = f["teams"][vs[0]]
                l3 = sd + o["n"].upper()
                if c.text_width(l3, "4x5") > room and o.get("s", "") != "":
                    l3 = sd + o["s"].upper()
                if c.text_width(l3, "4x5") > room:
                    l3 = sd + o["a"]
            c.text(l3, lx, 16, font = "4x5", color = SKY)
    else:
        cn = t["cn"].upper()
        l3 = ""
        for nm in [cn, CONF_SHORT.get(cn, cn), "CONF"]:
            l3 = "WINS " + nm + " " + pct(t["au"])
            if c.text_width(l3, "4x5") <= RIGHT_X - lx:
                break
        c.text(l3, lx, 16, font = "4x5", color = SKY)
    nx = t.get("nx")
    if nx != None:
        where = "AT " if nx["site"] == "A" else "VS "
        o = f["teams"].get(nx["opp"]) or {}
        names = [nx["on"].upper()] + ([o["s"].upper()] if o.get("s", "") != "" else []) + [nx["oa"]]
        if nx.get("today") and nx.get("won") != None:
            # finished today: the result until tomorrow
            lead = ("WON " if nx["won"] else "LOST ") + where
            col = GREEN if nx["won"] else RED
            sc = nx.get("score")
            tail = ""
            if sc != None:
                tail = str(sc[0]) + "-" + str(sc[1])
                c.text(tail, RIGHT_X - c.text_width(tail, "4x5"), 24, font = "4x5", color = col)
            room = RIGHT_X - lx - (c.text_width(tail, "4x5") + 5 if tail != "" else 0)
            for nm in names:
                if c.text_width(lead + nm, "4x5") <= room:
                    break
            c.text(lead + nm, lx, 24, font = "4x5", color = col)
        else:
            lead = ("TODAY " if nx.get("today") else short_day(nx["date"]) + " ") + where
            rx = 192
            if nx.get("if_w") != None:
                lw = "L" + pct(nx["if_l"])
                ww = "W" + pct(nx["if_w"])
                rx = RIGHT_X - c.text_width(lw, "4x5")
                c.text(lw, rx, 24, font = "4x5", color = RED)
                rx -= c.text_width(ww, "4x5") + 4
                c.text(ww, rx, 24, font = "4x5", color = GREEN)
            for nm in names:
                if c.text_width(lead + nm, "4x5") <= rx - lx - 3:
                    break
            c.text(lead + nm, lx, 24, font = "4x5", color = INK)

def intro(c, ctx):
    intro_body(c, ctx)
    border(c, ctx)

def seeds_a(c, ctx):
    seeds_a_body(c, ctx)
    border(c, ctx)

def seeds_b(c, ctx):
    seeds_b_body(c, ctx)
    border(c, ctx)

def byes(c, ctx):
    byes_body(c, ctx)
    border(c, ctx)

def last_in(c, ctx):
    last_in_body(c, ctx)
    border(c, ctx)

def first_out(c, ctx):
    first_out_body(c, ctx)
    border(c, ctx)

def next_out(c, ctx):
    next_out_body(c, ctx)
    border(c, ctx)

def my_team(c, ctx):
    my_team_body(c, ctx)
    border(c, ctx)
