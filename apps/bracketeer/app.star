# Bracketeer (192x32): one region's projected NCAA first-round games, one
# game per page, men's or women's - or the Opening Round.
#
# The companion to Bracket Watch, from the same hourly feed: a college
# basketball model (ratings, 5,000 simulated seasons, a selection and seeding
# formula fitted to past NCAA fields) published as one JSON file per gender
# (github.com/cdav23/bracket-watch-data). The app reads it from GitHub, or the
# jsDelivr mirror if GitHub doesn't answer; data more than STALE_HOURS old is
# labeled with its date, and with no data each page shows a short card.
#
# Region choices: the region's eight first-round games (1-16, 8-9, 5-12, 4-13,
# 6-11, 3-14, 7-10, 2-15). A slot still to come out of an Opening Round game
# shows both teams, and the win chance weighs either one by its Opening Round
# odds. Men's games are on neutral floors; the women's top-16 seeds host, so
# their games include the home edge.
#
# Opening Round choices (men Dayton / Wichita, women at-large / automatic
# bids): pages 1-6 one game each with the first-round team the winner meets;
# page 7 each team's chance to win twice (reach the second round); page 8 the
# first-round teams waiting, with the opponent each would rather draw.

FEEDS = [
    "https://raw.githubusercontent.com/cdav23/bracket-watch-data/feed/feed_%s.json",
    "https://cdn.jsdelivr.net/gh/cdav23/bracket-watch-data@feed/feed_%s.json",
]
FEED_TTL = 900
STALE_HOURS = 3

INK = "#F4F7FF"
DIM = "#8E9AB2"
FAINT = "#2E3546"
FAINT_TXT = "#5A647A"
AMBER = "#E8B04A"
GREEN = "#3FCF6E"
SKY = "#5AB8FF"
RED = "#E5484D"
CHIP = {"m": "#1D4ED8", "w": "#C2185B"}
KEYS = "0123456789abcdefghijklmnopqrstuvwxyz"
REGION_KEYS = ["East", "South", "Midwest", "West"]
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

# ---------- inputs and data ----------

def gender(ctx):
    return "w" if str(ctx.inputs.get("gender", "Men")).upper().startswith("W") else "m"

def region_key(ctx):
    # "South / Region 2" -> South (the women's region numbered 2)
    v = str(ctx.inputs.get("region", "South / Region 2")).upper()
    for k in REGION_KEYS:
        if v.startswith(k.upper()):
            return k
    return "South"

def or_mode(ctx):
    # "" = a region; "1" = Opening Round Dayton (men) / at-large (women), "2" = Wichita / automatic bids
    v = str(ctx.inputs.get("region", "")).upper()
    if not v.startswith("OPENING"):
        return ""
    return "2" if "WICHITA" in v else "1"

def get_feed(ctx):
    for url in FEEDS:
        resp = http.get(url % gender(ctx), ttl_seconds = FEED_TTL)
        if resp["status_code"] != 200 or type(resp["json"]) != "dict":
            continue
        f = resp["json"]
        if f.get("v") == 1 and type(f.get("r64")) == "dict" and type(f.get("teams")) == "dict":
            f["_now"] = ctx.now.unix
            return f
    return None

# ---------- dates ----------

def days_from_civil(y, m, d):
    y = y - 1 if m <= 2 else y
    era = y // 400
    yoe = y - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def et_date(unix):
    # "NOV 30" in US Eastern time (EST)
    z = (unix - 5 * 3600) // 86400 + 719468
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    return MONTHS[m - 1] + " " + str(d)

def stale_tag(f):
    u = f["updated"]
    t = (days_from_civil(int(u[0:4]), int(u[5:7]), int(u[8:10])) * 86400 + int(u[11:13]) * 3600 + int(u[14:16]) * 60)
    if f["_now"] - t <= STALE_HOURS * 3600:
        return ""
    return "AS OF " + et_date(t)

# ---------- drawing helpers ----------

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

def brightness(h):
    return (int(h[0:2], 16) * 299 + int(h[2:4], 16) * 587 + int(h[4:6], 16) * 114) // 1000

def team_color(t):
    # the brighter of the team's two colors, so it shows on black
    a = t.get("c") or "888888"
    b = t.get("c2") or ""
    if len(b) == 6 and brightness(b) > brightness(a) and brightness(a) < 70:
        return "#" + b
    if brightness(a) < 45:
        return "#9AA4B8"
    return "#" + a

def close(a, b):
    # two colors too alike to tell apart in the bar
    d = 0
    for i in (1, 3, 5):
        d += abs(int(a[i:i + 2], 16) - int(b[i:i + 2], 16))
    return d < 120

def pct(v):
    if v >= 99.5:
        return ">99%"
    if v < 0.5:
        return "<1%"
    return str(int(v + 0.5)) + "%"

def pct_pair(p):
    # both sides of one game, adding up to 100
    a = int(p + 0.5)
    if a >= 100:
        return [">99%", "<1%"]
    if a <= 0:
        return ["<1%", ">99%"]
    return [str(a) + "%", str(100 - a) + "%"]

def num(v):
    # a percentage without the sign, capped like pct
    if v >= 99.5:
        return ">99"
    if v < 0.5:
        return "<1"
    return str(int(v + 0.5))

def fit(c, t, font, maxw):
    for n in [t["n"].upper(), (t.get("s") or "").upper(), t["a"].upper()]:
        if n != "" and c.text_width(n, font) <= maxw:
            return n
    return t["a"].upper()

def name_fit(c, t, maxw):
    # [text, font]: full name, narrower font, short name, abbreviation
    names = [t["n"].upper()] + ([t["s"].upper()] if t.get("s", "") != "" else [])
    for n in names:
        for fnt in ["5x7", "4x7"]:
            if c.text_width(n, fnt) <= maxw:
                return [n, fnt]
    return [t["a"].upper(), "5x7"]

def rec(t):
    return str(t["w"]) + "-" + str(t["l"])

def city(s):
    return (s or "").split(",")[0].upper()

# header text on the right ends here, clear of the page border
RIGHT_X = 188

def chip(c, g):
    lab = "WOMEN" if g == "w" else "MEN"
    w = c.text_width(lab, "4x5") + 4
    c.rect(0, 0, w - 1, 6, fill = CHIP[g])
    c.text(lab, 2, 1, font = "4x5", color = INK)
    return w

def right_text(c, txt, color):
    c.text(txt, RIGHT_X - c.text_width(txt, "4x5"), 1, font = "4x5", color = color)

# ---------- one game ----------

def side(c, f, ids, seed, left):
    # one team (or an Opening Round pair) on its half; returns its accent color
    T = f["teams"]
    xl = 2 if left else 170
    tx = 24 if left else 167
    al = "left" if left else "right"
    sd = str(seed)
    sw = c.text_width(sd, "5x7") + 4
    if len(ids) == 1:
        t = T[ids[0]]
        draw_logo(c, t.get("lb"), xl, 9, 20)
        sub = rec(t) + ("  NET " + str(t["net"]) if t.get("net") != None else "")
        c.text(sub, tx, 9, font = "4x5", color = DIM, align = al)
        nf = name_fit(c, t, 67 - sw)
        if left:
            c.text(sd, tx, 16, font = "5x7", color = AMBER)
            c.text(nf[0], tx + sw, 16, font = nf[1], color = INK)
        else:
            c.text(sd, tx, 16, font = "5x7", color = AMBER, align = "right")
            c.text(nf[0], tx - sw, 16, font = nf[1], color = INK, align = "right")
        return team_color(t)
    a = T[ids[0]]
    b = T[ids[1]]
    draw_logo(c, a.get("lg"), xl if left else xl + 8, 8, 12)
    draw_logo(c, b.get("lg"), xl + 8 if left else xl, 19, 12)
    c.text("OPENING RD WINNER", tx, 9, font = "4x5", color = AMBER, align = al)
    nm = fit(c, a, "4x5", 34) + " / " + fit(c, b, "4x5", 34)
    if c.text_width(nm, "4x5") > 67 - sw:
        nm = a["a"] + " / " + b["a"]
    if left:
        c.text(sd, tx, 16, font = "5x7", color = AMBER)
        c.text(nm, tx + sw, 17, font = "4x5", color = INK)
    else:
        c.text(sd, tx, 16, font = "5x7", color = AMBER, align = "right")
        c.text(nm, tx - sw, 17, font = "4x5", color = INK, align = "right")
    return AMBER

def bar(c, p, ca, cb):
    # win chances and a tug-of-war bar in the two teams' colors
    pr = pct_pair(p)
    c.text(pr[0], 24, 24, font = "5x5", color = INK)
    c.text(pr[1], 167, 24, font = "5x5", color = INK, align = "right")
    x0 = 24 + c.text_width(pr[0], "5x5") + 4
    x1 = 167 - c.text_width(pr[1], "5x5") - 4
    split = x0 + int((x1 - x0) * p / 100 + 0.5)
    if close(ca, cb):
        cb = "#5A647A"
    if split > x0:
        c.rect(x0, 25, split - 1, 27, fill = ca)
    if split < x1:
        c.rect(split, 25, x1, 27, fill = cb)

def region_title(f, g, rk):
    if g == "w":
        return f["regions"].get(rk, rk).upper().replace("PHILADELPHIA", "PHILA")
    return rk.upper()

# UPSET ALERT (red header): the lower seed has at least UPSET_DOG % with at
# least UPSET_GAP seed lines between them; not for a slot whose team isn't
# known yet (an Opening Round game still to play on either side)
UPSET_DOG = 35
UPSET_GAP = 4

def upset(gm):
    if len(gm["a"]) != 1 or len(gm["b"]) != 1:
        return False
    return gm["s"][1] - gm["s"][0] >= UPSET_GAP and 100 - gm["p"] >= UPSET_DOG

def first_round_page(c, f, g, rk, i, w):
    games = f["r64"].get(rk) or []
    if i >= len(games):
        return
    gm = games[i]
    st = stale_tag(f)
    rt = st if st != "" else city(gm.get("site"))
    sx = RIGHT_X - c.text_width(rt, "4x5")
    title = region_title(f, g, rk)
    alert = upset(gm)
    cands = [title + " - FIRST ROUND", title + " - 1ST RD", title] if g == "m" else [title + " - 1ST RD", title]
    if alert:
        cands = [title + " - UPSET ALERT", "UPSET ALERT"]
    for cand in cands:
        if w + 3 + c.text_width(cand, "4x5") <= sx - 5:
            title = cand
            break
    c.text(title, w + 3, 1, font = "4x5", color = RED if alert else SKY)
    right_text(c, rt, AMBER if st != "" else DIM)
    ca = side(c, f, gm["a"], gm["s"][0], True)
    cb = side(c, f, gm["b"], gm["s"][1], False)
    if len(gm["a"]) == 1 and len(gm["b"]) == 1:
        # an Opening Round slot's "OPENING RD WINNER" label fills the middle
        c.text("VS", 96, 9, font = "4x5", color = FAINT_TXT, align = "center")
    bar(c, gm["p"], ca, cb)

# ---------- Opening Round ----------

def or_games(f, g, mode):
    out = []
    for x in f.get("opening", []):
        if g == "m":
            if x["site"].startswith("Dayton" if mode == "1" else "Wichita"):
                out.append(x)
        elif (x["kind"] == "at-large") == (mode == "1"):
            out.append(x)
    return out

def or_name(g, mode):
    if g == "m":
        return "DAYTON" if mode == "1" else "WICHITA"
    return "AT-LARGE" if mode == "1" else "AUTO BIDS"

def or_game_page(c, f, g, mode, i, w):
    games = or_games(f, g, mode)
    if i >= len(games):
        return
    x = games[i]
    T = f["teams"]
    title = "OPEN RD " + city(x["site"])
    c.text(title, w + 3, 1, font = "4x5", color = AMBER)
    st = stale_tag(f)
    room = RIGHT_X - (w + 3 + c.text_width(title, "4x5") + 6)
    if st != "":
        right_text(c, st, AMBER)
    elif len(x["next"]) > 0:
        o = T[x["next"][0]]
        cands = []
        for nm in [o["n"].upper()] + ([o["s"].upper()] if o.get("s", "") != "" else []) + [o["a"]]:
            cands += ["WINNER PLAYS " + str(o["ln"]) + " " + nm, "NEXT: " + str(o["ln"]) + " " + nm]
        for cand in cands:
            if c.text_width(cand, "4x5") <= room:
                right_text(c, cand, DIM)
                break
    ca = side(c, f, [x["a"]], x["seed"], True)
    cb = side(c, f, [x["b"]], x["seed"], False)
    c.text("VS", 96, 9, font = "4x5", color = FAINT_TXT, align = "center")
    bar(c, x["p"], ca, cb)

def win_two_page(c, f, g, mode, w):
    # chance to win the Opening Round game AND the first-round game, best six
    T = f["teams"]
    rows = []
    for x in or_games(f, g, mode):
        for t in (x["a"], x["b"]):
            p1 = x["p"] if t == x["a"] else 100 - x["p"]
            rows.append([p1 * x["vs_next"].get(t, 0) / 100, t, x["seed"]])
    rows = sorted(rows, reverse = True)[:6]
    c.text("WIN TWO - " + or_name(g, mode), w + 3, 1, font = "4x5", color = AMBER)
    st = stale_tag(f)
    right_text(c, st if st != "" else "REACH 2ND ROUND", AMBER if st != "" else DIM)
    for k in range(len(rows)):
        v, t, sd = rows[k]
        x = 2 if k % 2 == 0 else 97
        y = 9 + (k // 2) * 8
        c.text(str(sd), x + 1, y, font = "4x5", color = AMBER)
        pt = pct(v)
        c.text(pt, x + 92 - c.text_width(pt, "5x5"), y, font = "5x5", color = GREEN if k == 0 else INK)
        c.text(fit(c, T[t], "5x5", 92 - 13 - c.text_width(pt, "5x5") - 4), x + 13, y, font = "5x5", color = INK)
    c.rect(96, 9, 96, 31, fill = FAINT)

def waiting_page(c, f, g, mode, w):
    # the first-round teams waiting for the winners: the opponent each would
    # rather draw and its win % against that team
    T = f["teams"]
    c.text("WAITING FOR THEM", w + 3, 1, font = "4x5", color = AMBER)
    st = stale_tag(f)
    right_text(c, st if st != "" else "BEST DRAW + WIN %", AMBER if st != "" else DIM)
    games = or_games(f, g, mode)
    for k in range(len(games)):
        x = games[k]
        if len(x["next"]) == 0:
            continue
        o = T[x["next"][0]]
        cx = 2 if k % 2 == 0 else 97
        y = 9 + (k // 2) * 8
        pa = 100 - x["vs_next"].get(x["a"], 50)
        pb = 100 - x["vs_next"].get(x["b"], 50)
        best, bp = (x["a"], pa) if pa >= pb else (x["b"], pb)
        tag = T[best]["a"] + " " + num(bp)
        tw = c.text_width(tag, "4x5")
        c.text(tag, cx + 92 - tw, y + 1, font = "4x5", color = SKY)
        c.text(str(o["ln"]), cx + 1, y, font = "4x5", color = AMBER)
        c.text(fit(c, o, "5x5", 92 - 13 - tw - 5), cx + 13, y, font = "5x5", color = INK)
    c.rect(96, 9, 96, 31, fill = FAINT)

# ---------- pages ----------

def page_body(c, ctx, i):
    g = gender(ctx)
    w = chip(c, g)
    f = get_feed(ctx)
    if f == None:
        c.text("BRACKETEER", w + 3, 0, font = "5x7", color = AMBER)
        c.text("BRACKET UNAVAILABLE", 96, 13, font = "5x7", color = DIM, align = "center")
        c.text("CHECK BACK SOON", 96, 23, font = "4x5", color = FAINT_TXT, align = "center")
        return
    mode = or_mode(ctx)
    if mode == "":
        return first_round_page(c, f, g, region_key(ctx), i, w)
    if i < 6:
        return or_game_page(c, f, g, mode, i, w)
    if i == 6:
        return win_two_page(c, f, g, mode, w)
    waiting_page(c, f, g, mode, w)

def page(c, ctx, i):
    # each game sits in its own box: full-height sides + bottom line
    page_body(c, ctx, i)
    ec = CHIP[gender(ctx)]
    c.line(0, 0, 0, 31, color = ec)
    c.line(191, 0, 191, 31, color = ec)
    c.line(0, 31, 191, 31, color = ec)

def g1(c, ctx):
    page(c, ctx, 0)

def g2(c, ctx):
    page(c, ctx, 1)

def g3(c, ctx):
    page(c, ctx, 2)

def g4(c, ctx):
    page(c, ctx, 3)

def g5(c, ctx):
    page(c, ctx, 4)

def g6(c, ctx):
    page(c, ctx, 5)

def g7(c, ctx):
    page(c, ctx, 6)

def g8(c, ctx):
    page(c, ctx, 7)
