# NCAA All-Time Wins (192x32)
#
# The 14 winningest programs in NCAA Division I men's or women's basketball:
# an intro page, then two schools per page - the top 10, then four more
# "knocking on the door" of the top 10. Totals are the NCAA record book's
# (vacated and forfeited games removed) plus this season's wins, built every
# morning at 4 AM Eastern into a feed; markers show each move since the
# morning before.

FEED = "https://raw.githubusercontent.com/cdav23/ncaa-all-time-wins-data/feed/latest.json"
MIRROR = "https://cdn.jsdelivr.net/gh/cdav23/ncaa-all-time-wins-data@feed/latest.json"

SPORTS = {
    "Men's Basketball": ("men", "NCAA MEN'S BASKETBALL"),
    "Women's Basketball": ("women", "NCAA WOMEN'S BASKETBALL"),
}
DEFAULT_SPORT = "Men's Basketball"
TOP = 10
SHOW = 14

ORANGE = "#FF8A1E"
GOLD = "#FFC83D"
GREEN = "#5CE27A"
RED = "#FF4A4A"
GRAY = "#8A8A8A"
SOFT = "#C8C8C8"
WHITE = "#FFFFFF"
LINE = "#2A2A2A"

NAME_X = 45

def sport(ctx):
    s = ctx.inputs.get("sport", DEFAULT_SPORT)
    return SPORTS.get(s, SPORTS[DEFAULT_SPORT])

def get_feed():
    for url in (FEED, MIRROR):
        resp = http.get(url, ttl_seconds = 900)
        if resp["status_code"] == 200 and type(resp["json"]) == "dict":
            return resp["json"]
    return None

def get_rows(ctx):
    feed = get_feed()
    if feed == None:
        return None, None
    rows = feed.get(sport(ctx)[0])
    if type(rows) != "list" or len(rows) == 0:
        return None, feed
    return rows, feed

def comma(n):
    s = str(n)
    if len(s) > 3:
        s = s[:-3] + "," + s[-3:]
    return s

def name_fit(c, r, maxw):
    # Full name on its chip; the abbreviation if the name would run into the total.
    if c.text_width(r["name"], "5x7") + 4 <= maxw:
        return r["name"]
    return r["abbr"]

def chip(c, x, y, text, bg, fg):
    w = c.text_width(text, "5x7") + 4
    c.rect(x, y, x + w - 1, y + 6, fill = bg)
    c.text(text, x + 2, y, font = "5x7", color = fg)
    return w

def up_arrow(c, x, y, color):
    for i in range(4):
        c.rect(x + 3 - i, y + i, x + 3 + i, y + i, fill = color)

def down_arrow(c, x, y, color):
    for i in range(4):
        c.rect(x + i, y + i, x + 6 - i, y + i, fill = color)

def marker(c, x, y, r):
    # Moves since the morning before; nothing when a school held its place.
    if r.get("new"):
        c.text("NEW", x, y, font = "4x5", color = GOLD)
        return
    m = r.get("move", 0)
    if m > 0:
        up_arrow(c, x, y, GREEN)
        c.text(str(m), x + 9, y, font = "4x5", color = GREEN)
    elif m < 0:
        down_arrow(c, x, y + 1, RED)
        c.text(str(-m), x + 9, y, font = "4x5", color = RED)

def note(rows, i):
    r = rows[i]
    if r["rank"] > TOP:
        cut = [x for x in rows if x["rank"] <= TOP]
        if len(cut) > 0:
            return str(cut[-1]["total"] - r["total"]) + " FROM TOP 10", GOLD
    if i == 0:
        if len(rows) > 1:
            return "LEADS " + rows[1]["abbr"] + " BY " + str(r["total"] - rows[1]["total"]), GREEN
        return "", GRAY
    mates = [x["abbr"] for x in rows if x["total"] == r["total"] and x["abbr"] != r["abbr"]]
    if len(mates) > 0:
        return "TIED WITH " + mates[0], GOLD
    above = [x for x in rows if x["total"] > r["total"]]
    return str(above[-1]["total"] - r["total"]) + " BACK OF " + above[-1]["abbr"], SOFT

def row(c, rows, i, y):
    r = rows[i]
    knock = r["rank"] > TOP
    col = GRAY if knock else GOLD
    rk = str(r["rank"])
    rx = 25 - c.text_width(rk, "8x10")
    c.text(rk, rx, y + 3, font = "8x10", color = col)
    if r.get("tied"):
        c.text("T", rx - 6, y + 3, font = "4x5", color = col)
    marker(c, 29, y + 5, r)

    total = comma(r["total"])
    tx = 190 - c.text_width(total, "8x10")
    c.text(total, tx, y + 3, font = "8x10", color = WHITE)

    chip(c, NAME_X, y + 1, name_fit(c, r, tx - 6 - NAME_X), r["bg"], r["fg"])
    rec = r.get("rec", "")
    c.text(rec, NAME_X, y + 10, font = "4x5", color = GRAY)
    txt, tcol = note(rows, i)
    nx = NAME_X + c.text_width(rec, "4x5") + 6
    if nx + c.text_width(txt, "4x5") > tx - 6:
        txt = txt.replace(" FROM TOP 10", " TO TOP 10").replace("TIED WITH ", "TIED ").replace(" BACK OF ", " BACK ")
    c.text(txt, nx, y + 10, font = "4x5", color = tcol)

def message(c, line1, line2):
    c.fill("#000000")
    c.text(line1, 96 - c.text_width(line1, "5x7") // 2, 8, font = "5x7", color = ORANGE)
    c.text(line2, 96 - c.text_width(line2, "4x5") // 2, 19, font = "4x5", color = GRAY)

def ranks_page(c, ctx, n):
    rows, feed = get_rows(ctx)
    if rows == None:
        if feed == None:
            message(c, "ALL-TIME WINS", "STANDINGS ARE ON THEIR WAY")
        else:
            message(c, "ALL-TIME WINS", "THIS SPORT IS COMING SOON")
        return
    c.fill("#000000")
    for k in range(2):
        i = n * 2 + k
        if i < len(rows) and i < SHOW:
            row(c, rows, i, 16 * k)
    c.line(NAME_X, 16, 190, 16, LINE)
    # Gold edge on the "knocking on the door" pages.
    if n * 2 < len(rows) and rows[n * 2]["rank"] > TOP:
        c.rect(0, 0, 0, 31, fill = GOLD)

def ball(c, x, y):
    # 23 px basketball.
    R = 11
    for dy in range(-R, R + 1):
        for dx in range(-R, R + 1):
            d = dx * dx + dy * dy
            if d <= R * R + 4:
                col = "#E8661A"
                if d >= (R - 1) * (R - 1) + 2:
                    col = "#A8420A"
                e = (dx - 13) * (dx - 13) + dy * dy
                f = (dx + 13) * (dx + 13) + dy * dy
                if dx == 0 or dy == 0 or (e >= 88 and e <= 108) or (f >= 88 and f <= 108):
                    col = "#2A1204"
                c.rect(x + R + dx, y + R + dy, x + R + dx, y + R + dy, fill = col)

def intro(c, ctx):
    rows, feed = get_rows(ctx)
    c.fill("#000000")
    ball(c, 3, 4)
    x0 = 32
    c.text("ALL-TIME WINS", x0, 1, font = "8x10", color = ORANGE)
    c.text(sport(ctx)[1], x0, 13, font = "4x5", color = SOFT)
    c.line(x0, 20, 190, 20, LINE)
    if rows == None:
        c.text("COMING SOON" if feed != None else "STANDINGS ON THEIR WAY", x0, 24, font = "4x5", color = GRAY)
        return
    t = feed.get("thru", "")
    c.text(t, 190 - c.text_width(t, "4x5"), 13, font = "4x5", color = GRAY)
    a = rows[0]
    x = x0 + chip(c, x0, 23, a["name"], a["bg"], a["fg"]) + 4
    c.text(comma(a["total"]), x, 23, font = "5x7", color = WHITE)
    x += c.text_width(comma(a["total"]), "5x7")
    if len(rows) < 2:
        return
    b = rows[1]
    gap = a["total"] - b["total"]
    t = b["abbr"] + (" TIED" if gap == 0 else " " + str(gap) + " BACK")
    if 190 - c.text_width(t, "5x7") >= x + 6:
        c.text(t, 190 - c.text_width(t, "5x7"), 23, font = "5x7", color = GOLD)
    else:
        c.text(t, 190 - c.text_width(t, "4x5"), 24, font = "4x5", color = GOLD)

def ranks_1(c, ctx):
    ranks_page(c, ctx, 0)

def ranks_2(c, ctx):
    ranks_page(c, ctx, 1)

def ranks_3(c, ctx):
    ranks_page(c, ctx, 2)

def ranks_4(c, ctx):
    ranks_page(c, ctx, 3)

def ranks_5(c, ctx):
    ranks_page(c, ctx, 4)

def ranks_6(c, ctx):
    ranks_page(c, ctx, 5)

def ranks_7(c, ctx):
    ranks_page(c, ctx, 6)
