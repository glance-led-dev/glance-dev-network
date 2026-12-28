# Store Goal Board (64x32) - today's Shopify dollars and the goals behind them.
#
# One subject per screen: sales, store1, store2, year, bigday, then loop.
# Each has its own color world: near-black tinted ground (LEDs mostly off, so
# it reads across a room), one bright gradient number, and a little pixel art.
#
# DATA. Best: the user's own JSON feed (see README), one call, every screen.
# Or: GET-only Shopify Admin REST orders.json with a read_orders token, which
# asks for no customer fields, uses shop_money (already the store's currency),
# leaves out test and cancelled orders and does not subtract later refunds.
# ttl 240 s sits under the 300 s refresh.

API_VERSION = "2026-10"
PAGE_SIZE = 250
MAX_CALLS = 8            # GDN cap per render, shared by the stores
TTL = 240

LABEL = "#8A8F99"
AMBER = "#E8B04A"

ZONES = {
    "America/New_York": (-5, True),
    "America/Chicago": (-6, True),
    "America/Denver": (-7, True),
    "America/Phoenix": (-7, False),
    "America/Los_Angeles": (-8, True),
    "UTC": (0, False),
}

def days_from_civil(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = (yy if yy >= 0 else yy - 399) // 400
    yoe = yy - era * 400
    mm = m + (-3 if m > 2 else 9)
    doy = (153 * mm + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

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
    return (y + 1 if m <= 2 else y, m, d)

def nth_sunday(y, m, n):
    first = days_from_civil(y, m, 1)
    dow = (first + 4) % 7
    return first + (7 - dow) % 7 + 7 * (n - 1)

def utc_offset(zone, unix):
    std, dst = ZONES.get(zone, ZONES["America/Chicago"])
    if not dst:
        return std * 3600
    y = civil_from_days((unix + std * 3600) // 86400)[0]
    start = nth_sunday(y, 3, 2) * 86400 + 2 * 3600 - std * 3600
    end = nth_sunday(y, 11, 1) * 86400 + 2 * 3600 - (std + 1) * 3600
    if unix >= start and unix < end:
        return (std + 1) * 3600
    return std * 3600

def local_secs(zone, unix):
    return unix + utc_offset(zone, unix)

def iso_utc(unix):
    y, m, d = civil_from_days(unix // 86400)
    s = unix % 86400
    return (fmt.pad(y, 4) + "-" + fmt.pad(m) + "-" + fmt.pad(d) + "T" +
            fmt.pad(s // 3600) + ":" + fmt.pad((s % 3600) // 60) + ":" + fmt.pad(s % 60) + "Z")

def parse_ts(s):
    if len(s) < 19:
        return None
    day = days_from_civil(int(s[0:4]), int(s[5:7]), int(s[8:10]))
    secs = int(s[11:13]) * 3600 + int(s[14:16]) * 60 + int(s[17:19])
    rest = s[19:]
    if rest.startswith("."):
        k = 1
        for i in range(1, len(rest)):
            if rest[i] in "0123456789":
                k = i + 1
            else:
                break
        rest = rest[k:]
    off = 0
    if len(rest) >= 6 and rest[0] in "+-":
        off = int(rest[1:3]) * 3600 + int(rest[4:6]) * 60
        if rest[0] == "-":
            off = -off
    return day * 86400 + secs - off

def clean_shop(raw):
    s = raw.strip().lower()
    for p in ["https//", "http//", "https", "http", "//", "/"]:
        if s.startswith(p):
            s = s[len(p):]
    s = s.split("/")[0]
    if s.endswith(".myshopify.com"):
        s = s[:-len(".myshopify.com")]
    ok = len(s) > 0
    for ch in s.elems():
        if ch not in "abcdefghijklmnopqrstuvwxyz0123456789-":
            ok = False
    return s if ok else ""

# ---------------------------------------------------------------- color kit
#
# Big numbers are drawn from these glyph rows (traced from the kit's own
# faces) so each row can take its own color: that is the gradient.

FACES = {
    "L": {
        "$": "....##....|.#########|##########|##########|###.##....|###.##....|#########.|##########|.#########|....##.###|....##.###|##########|##########|#########.|....##....",
        "0": "..######..|.########.|##########|###...####|###...####|###..#.###|###..#.###|###.#..###|###.#..###|####...###|####...###|###....###|##########|.########.|..######..",
        "1": "...###...|..####...|.#####...|.#####...|.#####...|...###...|...###...|...###...|...###...|...###...|...###...|...###...|#########|#########|#########",
        "2": "..######..|.########.|##########|####..####|###....###|......####|.....####.|....####..|...####...|..####....|.####.....|####......|##########|##########|##########",
        "3": "..######..|.########.|##########|####..####|###....###|......####|..########|..#######.|..########|......####|###....###|####..####|##########|.########.|..######..",
        "4": ".....###..|....####..|...#####..|..######..|.#######..|####.###..|###..###..|###..###..|##########|##########|##########|.....###..|.....###..|.....###..|.....###..",
        "5": "##########|##########|##########|###.......|###.......|###.......|########..|#########.|##########|......####|.......###|......####|##########|#########.|########..",
        "6": "..######..|.#######..|########..|####......|###.......|###.......|########..|#########.|##########|####..####|###....###|####..####|##########|.########.|..######..",
        "7": "##########|##########|##########|.......###|.......###|......####|.....####.|....####..|...####...|...###....|...###....|...###....|...###....|...###....|...###....",
        "8": "..######..|.########.|##########|####..####|###....###|####..####|.########.|..######..|.########.|####..####|###....###|####..####|##########|.########.|..######..",
        "9": "..######..|.########.|##########|####..####|###....###|####...###|##########|.#########|..########|.......###|.......###|......####|.#########|.########.|.#######..",
        ",": "...|...|...|...|...|...|...|...|...|...|...|...|.##|.##|##.",
    },
    "M": {
        "$": "....#....|.#######.|#########|##..#..##|##..#....|########.|.########|....#..##|##..#..##|#########|.#######.|....#....",
        "0": ".#######.|#########|#########|###...###|####..###|#####.###|###.#####|###..####|###...###|#########|#########|.#######.",
        "1": "..###..|.####..|#####..|#####..|..###..|..###..|..###..|..###..|..###..|#######|#######|#######",
        "2": ".#######.|#########|#########|##....###|.....####|....####.|...####..|..####...|.####....|#########|#########|#########",
        "3": ".#######.|#########|#########|##....###|......###|...#####.|...#####.|......###|##....###|#########|#########|.#######.",
        "4": "###..###.|###..###.|###..###.|###..###.|###..###.|#########|#########|#########|.....###.|.....###.|.....###.|.....###.",
        "5": "#########|#########|#########|###......|########.|#########|#########|......###|......###|#########|########.|#######..",
        "6": ".#######.|#########|#########|###....##|###......|########.|#########|#########|###...###|#########|#########|.#######.",
        "7": "#########|#########|#########|......###|.....####|....####.|....###..|...###...|...###...|...###...|...###...|...###...",
        "8": ".#######.|#########|#########|###...###|#########|.#######.|.#######.|#########|###...###|#########|#########|.#######.",
        "9": ".#######.|#########|#########|###...###|#########|#########|.########|......###|##....###|#########|#########|.#######.",
        ",": "..|..|..|..|..|..|..|..|..|##|##|#.",
        ".": "..|..|..|..|..|..|..|..|..|..|##|##",
        "K": "###...###|###...###|###..####|###.####.|#######..|######...|#####....|######...|#######..|###.####.|###..####|###...###",
        "M": "###...###|###...###|####.####|#########|#########|#########|###.#.###|###.#.###|###...###|###...###|###...###|###...###",
        "+": "......|......|......|..##..|..##..|######|######|..##..|..##..|......|......|......",
        "-": ".......|.......|.......|.......|.......|#######|#######|.......|.......|.......|.......|.......",
    },
    "S": {
        "$": "..##..|.####.|#.##.#|#.##..|#.##..|.####.|..##.#|..##.#|..##.#|#.##.#|.####.|..##..",
        "0": "######|######|##..##|##..##|##..##|##..##|##..##|##..##|##..##|##..##|######|######",
        "1": "..##..|.###..|####..|####..|..##..|..##..|..##..|..##..|..##..|..##..|######|######",
        "2": "######|######|....##|....##|...###|..###.|.###..|###...|##....|##....|######|######",
        "3": "######|######|....##|....##|....##|..####|..####|....##|....##|....##|######|######",
        "4": "##..##|##..##|##..##|##..##|##..##|######|######|....##|....##|....##|....##|....##",
        "5": "######|######|##....|##....|##....|######|######|....##|....##|....##|######|######",
        "6": "######|######|##....|##....|##....|######|######|##..##|##..##|##..##|######|######",
        "7": "######|######|....##|....##|....##|...##.|...##.|..##..|..##..|..##..|..##..|..##..",
        "8": "######|######|##..##|##..##|##..##|######|######|##..##|##..##|##..##|######|######",
        "9": "######|######|##..##|##..##|##..##|######|######|....##|....##|....##|....##|....##",
        ",": "...|...|...|...|...|...|...|...|...|.##|.##|##.",
        ".": "..|..|..|..|..|..|..|..|..|..|##|##",
        "+": "......|......|......|..##..|..##..|######|######|..##..|..##..|......|......|......",
    },
}

HEX = "0123456789ABCDEF"

def rgb(h):
    h = h.upper()
    return [HEX.index(h[i]) * 16 + HEX.index(h[i + 1]) for i in [1, 3, 5]]

def mix(a, b, t, n):
    # color t/n of the way from a to b
    p, q = rgb(a), rgb(b)
    out = "#"
    for i in range(3):
        v = p[i] + (q[i] - p[i]) * t // max(1, n)
        out += HEX[v // 16] + HEX[v % 16]
    return out

def ramp(stops, n):
    # n colors running smoothly through the stops
    out = []
    span = len(stops) - 1
    for i in range(n):
        pos = i * span * 100 // max(1, n - 1)
        k = min(span - 1, pos // 100)
        out.append(mix(stops[k], stops[k + 1], pos - k * 100, 100))
    return out

def sky(c, stops, y1 = 31):
    cols = ramp(stops, y1 + 1)
    for y in range(y1 + 1):
        c.hline(0, y, 64, cols[y])

def big_width(s, face):
    w = 0
    for i in range(len(s)):
        w += len(FACES[face][s[i]].split("|")[0]) + 1
    return w - 1

def big(c, s, y, h, stops, faces, shadow, x0 = 0, x1 = 63):
    # Number s centered in x0..x1 and in the h rows from y, in the largest
    # face that fits, with a one-pixel shadow and a top-to-bottom gradient.
    face = faces[-1]
    for f in faces:
        if big_width(s, f) <= x1 - x0 + 1:
            face = f
            break
    x = x0 + max(0, (x1 - x0 + 1 - big_width(s, face)) // 2)
    fh = len(FACES[face]["0"].split("|"))
    y += (h - fh) // 2
    cols = ramp(stops, fh)
    for dx, dy, dark in [(1, 1, True), (0, 0, False)]:
        cx = x
        for i in range(len(s)):
            rows = FACES[face][s[i]].split("|")
            for j in range(fh):
                k = 0
                for run in rows[j].split("."):
                    if run != "":
                        c.hline(cx + k + dx, y + j + dy, len(run), shadow if dark else cols[j])
                    k += len(run) + 1
            cx += len(rows[0]) + 1
    return x

def dots(c, points, color):
    for x, y in points:
        c.pixel(x, y, color)

# ---------------------------------------------------------------- icons 12x12

ICONS = {
    "notebook": (["..KKKKKKKKK.", ".GGGGGGGGGG.", "KGGGGGGGGGG.", ".GWWWWWWGGG.",
                  "KGGGGGGGGGG.", ".GWWWWGGGGG.", "KGGGGGGGGGG.", ".GWWWWWGGGG.",
                  "KGGGGGGGGGG.", ".GGGGGGGGGG.", "KGGGGGGGGGG.", ".GGGGGGGGGG."],
                 {"G": "#12A150", "W": "white", "K": "#6E7A94"}),
    "incense": (["..S.........", "...S........", "..S.........", ".S..........",
                 "..S.........", "...S........", "............", "RRWWWWWWOOOO",
                 "RRWWWWWWOOOO", "............", ".DDDDDDDDDD.", "..DDDDDDDD.."],
                {"S": "#9AA3B5", "R": "#FF4A1C", "W": "white", "O": "#E08A3C", "D": "#5B6B8C"}),
    "bag": (["....BBBB....", "...B....B...", "...B....B...", ".BBBBBBBBBB.",
             ".BBBBBBBBBB.", ".BBWBBBBWBB.", ".BBWBBBBWBB.", ".BBBWWWWBBB.",
             ".BBBBBBBBBB.", ".BBBBBBBBBB.", ".BBBBBBBBBB.", "............"],
            {"B": "#5FB84A", "W": "white"}),
}

def draw_icon(c, name, x, y):
    rows, legend = ICONS.get(name, ICONS["bag"])
    for j in range(len(rows)):
        for i in range(len(rows[j])):
            ch = rows[j][i]
            if ch != ".":
                c.pixel(x + i, y + j, legend[ch])

# ---------------------------------------------------------------- data

def cents(s):
    # "1234.56" -> 123456, without float drift
    parts = str(s).split(".")
    whole = parts[0]
    frac = (parts[1] if len(parts) > 1 else "") + "00"
    if not whole.isdigit() or not frac[:2].isdigit():
        return 0
    return int(whole) * 100 + int(frac[:2])

def error_text(code):
    if code == 401:
        return "BAD TOKEN"
    if code == 403:
        return "NO ACCESS"
    if code == 404 or (code >= 300 and code < 400):
        return "BAD HANDLE"
    if code == 429:
        return "BUSY"
    return "OFFLINE"

def fetch(shop, key, zone, now, calls):
    today = local_secs(zone, now) // 86400 * 86400
    start = today - utc_offset(zone, now)
    # On the two DST days the offset at midnight differs from now.
    start = today - utc_offset(zone, start)
    url = "https://" + shop + ".myshopify.com/admin/api/" + API_VERSION + "/orders.json"
    since = "1"
    total = 0
    n = 0
    for _ in range(calls):
        r = http.get(url, headers = {"X-Shopify-Access-Token": key, "Accept": "application/json"},
            params = {
                "status": "any",
                "limit": str(PAGE_SIZE),
                "since_id": since,
                "created_at_min": iso_utc(start),
                "fields": "id,cancelled_at,test,total_price,total_price_set",
            }, ttl_seconds = TTL)
        if r["status_code"] != 200 or r["json"] == None:
            return {"err": error_text(r["status_code"])}
        orders = r["json"].get("orders", None)
        if orders == None:
            return {"err": "OFFLINE"}
        for o in orders:
            since = str(o.get("id", since))
            if o.get("test", False) or o.get("cancelled_at", None) != None:
                continue
            money = (o.get("total_price_set", None) or {}).get("shop_money", None) or {}
            total += cents(money.get("amount", o.get("total_price", "0")))
            n += 1
        if len(orders) < PAGE_SIZE:
            return {"err": "", "total": total // 100, "n": n, "more": False}
    return {"err": "", "total": total // 100, "n": n, "more": True}

def feed(ctx):
    """Totals from the user's own small JSON feed: stores, ytd, best_day.
    -> (dict or None when no feed is set, error text)"""
    addr = str(ctx.inputs.get("feed", "")).strip()
    for p in ["https://", "http://", "https//", "http//", "//"]:
        if addr.lower().startswith(p):
            addr = addr[len(p):]
    if addr == "":
        return None, ""
    r = http.get("https://" + addr, headers = {
        "Authorization": "Bearer " + str(ctx.inputs.get("feedkey", "")).strip(),
        "Accept": "application/json",
    }, ttl_seconds = TTL)
    if r["status_code"] in [401, 403]:
        return None, "BAD FEED KEY"
    j = r["json"]
    if r["status_code"] != 200 or type(j) != "dict":
        return None, "FEED OFFLINE"
    out = {"stores": []}
    for k in ["ytd", "best_day"]:
        if type(j.get(k, None)) not in ["int", "float"]:
            return None, "BAD FEED"
        out[k] = max(0, int(j[k]))
    rows = j.get("stores", None)
    if type(rows) != "list" or len(rows) == 0:
        return None, "BAD FEED"
    for d in rows:
        if type(d) != "dict" or type(d.get("sales", None)) not in ["int", "float"] or type(d.get("orders", None)) not in ["int", "float"]:
            return None, "BAD FEED"
        out["stores"].append({
            "name": str(d.get("name", "STORE")).upper().strip() or "STORE",
            "icon": str(d.get("icon", "bag")),
            # refunds can outweigh sales just after midnight
            "total": max(0, int(d["sales"])), "n": max(0, int(d["orders"])),
            "more": False, "err": "",
        })
    return out, ""

def read_stores(ctx):
    # -> (list of stores, demo?). The feed wins; Shopify tokens are the other way in.
    data, err = feed(ctx)
    if err != "":
        return [{"name": "SALES", "icon": "bag", "err": err}], False
    if data != None:
        return data["stores"], False
    zone = str(ctx.inputs.get("tz", "America/New_York"))
    if zone not in ZONES:
        zone = "America/New_York"
    slots = [
        {"name": ctx.inputs.get("name1", "STORE 1"), "icon": ctx.inputs.get("icon1", "bag"),
         "shop": ctx.inputs.get("shop1", ""), "key": ctx.inputs.get("apikey1", ""), "sample": (5240, 81)},
        {"name": ctx.inputs.get("name2", "STORE 2"), "icon": ctx.inputs.get("icon2", "bag"),
         "shop": ctx.inputs.get("shop2", ""), "key": ctx.inputs.get("apikey2", ""), "sample": (2415, 39)},
    ]
    for d in slots:
        for f in ["name", "icon", "shop", "key"]:
            d[f] = str(d[f]).strip()
        d["name"] = d["name"].upper() or "STORE"
        d["err"] = ""
    used = [d for d in slots if d["shop"] != "" or d["key"] != ""]
    if len(used) == 0:
        for d in slots:
            d["total"], d["n"] = d["sample"]
            d["more"] = False
        return slots, True
    for d in used:
        shop = clean_shop(d["shop"])
        # A half-filled store is an error, never a silently smaller total.
        if shop == "":
            d["err"] = "BAD HANDLE"
        elif d["key"] == "":
            d["err"] = "NO TOKEN"
        else:
            d.update(fetch(shop, d["key"], zone, ctx.now.unix, MAX_CALLS // len(used)))
    return used, False

# ---------------------------------------------------------------- draw

def commas(n):
    s = str(n)
    out = ""
    for i in range(len(s)):
        if i > 0 and (len(s) - i) % 3 == 0:
            out += ","
        out += s[i]
    return out

def fit(c, s, fonts, maxw):
    for f in fonts:
        if c.text_width(s, f) <= maxw:
            return s, f
    f = fonts[-1]
    for k in range(len(s), 0, -1):
        if c.text_width(s[:k], f) <= maxw:
            return s[:k].rstrip(), f
    return "", f

def right(c, s, y, font, color):
    c.text(s, 63 - c.text_width(s, font), y, font = font, color = color)

def center(c, s, y, font, color):
    c.text(s, (64 - c.text_width(s, font)) // 2, y, font = font, color = color)

RAINBOW = ["#FF2D6F", "#FF7A1A", "#FFD21F", "#38F06B", "#19D3FF", "#8A5CFF"]
GOLDS = ["#FFF6B0", "#FFD21F", "#FF8A00"]

def confetti(c):
    pts = [(3, 9), (9, 22), (15, 7), (22, 23), (31, 7), (40, 23), (47, 7), (55, 22), (61, 9), (1, 17), (62, 17)]
    for i in range(len(pts)):
        c.pixel(pts[i][0], pts[i][1], RAINBOW[i % 6])

def rainbow_bar(c, y0, y1, w, part, whole):
    cols = ramp(RAINBOW, w)
    n = min(w, part * w // whole)
    for x in range(w):
        c.vline(x, y0, y1 - y0 + 1, cols[x] if x < n else mix("#0A0A14", cols[x], 1, 6))
    if n > 0 and n < w:
        c.vline(n - 1, y0, y1 - y0 + 1, "white")

def trouble(c, name, err):
    s, f = fit(c, name, ["5x7", "4x5"], 62)
    center(c, s, 3, f, "white")
    s, f = fit(c, err, ["6x8", "5x7", "4x5"], 62)
    center(c, s, 13, f, AMBER)
    center(c, "RETRYING SOON" if err in ["OFFLINE", "BUSY", "FEED OFFLINE"] else "CHECK SETUP", 25, "4x5", LABEL)

def sales(c, ctx):
    c.clear()
    data, demo = read_stores(ctx)
    total = 0
    n = 0
    more = False
    for d in data:
        if d["err"] != "":
            # A total missing a store would read as a bad day, so say so instead.
            trouble(c, d["name"], d["err"])
            return
        total += d["total"]
        n += d["n"]
        more = more or d["more"]
    goal = int(str(ctx.inputs.get("daygoal", "10000")))
    hit = total >= goal
    sky(c, ["#1A0B00", "#3A1A00", "#120600"] if hit else ["#00101F", "#003A44", "#000A14"])
    if hit:
        confetti(c)
    orders = commas(n) + ("+" if more else "") + " ORD"
    right(c, orders, 1, "4x5", "white")
    # "1,002+ ORD" would run into TODAY, so TODAY gives way on huge days.
    if demo or c.text_width(orders, "4x5") <= 36:
        c.text("DEMO" if demo else "TODAY", 1, 1, font = "4x5", color = AMBER if demo else "#FFD21F" if hit else "#19D3FF")
    big(c, "$" + commas(total), 8, 16, GOLDS if hit else ["#E8FF5A", "#2BF08A", "#12B8FF"], ["L", "M", "S"], "#000000")
    pct = str(min(999, total * 100 // goal)) + "%"
    pw = c.text_width(pct, "4x5")
    c.text(pct, 63 - pw, 26, font = "4x5", color = "white")
    rainbow_bar(c, 26, 30, 63 - pw - 2, total, goal)

WORLDS = {
    # ground, name color, number gradient
    "notebook": (["#02150B", "#0A3D22", "#062A17"], "#B8FFD6", ["#FFFFFF", "#D6FFE6", "#5CF0A0"]),
    "incense": (["#16030E", "#4A0B26", "#2A0510"], "#FFC2D8", ["#FFE36B", "#FF8A3C", "#FF3D7F"]),
    "bag": (["#04061C", "#141B5A", "#080A28"], "#BFD0FF", ["#8FF5FF", "#4DA3FF", "#A45CFF"]),
}

def scenery(c, icon):
    if icon == "notebook":
        # wooden chalkboard rail, chalk stubs, doodles in the margins
        c.rect(0, 30, 63, 31, fill = "#9A5B26")
        c.hline(0, 30, 64, "#D08A45")
        c.hline(50, 30, 5, "white")
        c.hline(57, 30, 4, "#FF8AC2")
        c.hline(3, 30, 4, "#FFE36B")
        dots(c, [(2, 16), (1, 17), (3, 17), (2, 18), (2, 17)], "#7FD9A6")
        dots(c, [(61, 15), (60, 16), (62, 16), (61, 17)], "#7FD9A6")
    elif icon == "incense":
        # smoke drifting up both edges, embers below
        dots(c, [(2, 27), (1, 25), (2, 23), (3, 21), (2, 19), (1, 17), (2, 15)], "#B97A95")
        dots(c, [(61, 26), (62, 24), (61, 22), (60, 20), (61, 18), (62, 16), (61, 14)], "#B97A95")
        for x in range(0, 64, 3):
            c.pixel(x, 31, ["#FF4A1C", "#FFB020", "#FF2D6F"][x // 3 % 3])
    else:
        dots(c, [(2, 16), (61, 15), (4, 24), (59, 23)], "#19D3FF")
        dots(c, [(1, 21), (62, 20), (6, 30), (57, 30)], "#FF5CC8")

def one_store(c, ctx, k):
    c.clear()
    data, demo = read_stores(ctx)
    d = data[k % len(data)]       # one store set up: both screens show it
    ground, tint, numbers = WORLDS.get(d["icon"], WORLDS["bag"])
    if d["err"] != "":
        trouble(c, d["name"], d["err"])
        return
    sky(c, ground)
    scenery(c, d["icon"])
    draw_icon(c, d["icon"], 0, 0)
    # 4x7 draws "&" as "+", so names with one skip that face.
    s, f = fit(c, d["name"], ["5x7", "4x5"] if "&" in d["name"] else ["5x7", "4x7", "4x5"], 51)
    c.text(s, 13, 3 if f == "4x5" else 2, font = f, color = tint)
    big(c, "$" + commas(d["total"]) + ("+" if d["more"] else ""), 11, 12, numbers, ["M", "S"], "#000000")
    s = commas(d["n"]) + ("+" if d["more"] else "") + (" ORDER" if d["n"] == 1 else " ORDERS")
    center(c, "DEMO" if demo else s, 25 if d["icon"] != "notebook" else 24, "4x5", AMBER if demo else "white")

def store1(c, ctx):
    one_store(c, ctx, 0)

def store2(c, ctx):
    one_store(c, ctx, 1)

# ---------------------------------------------------------------- goals

def year_goal(ctx):
    return int(str(ctx.inputs.get("goal", "1000000")))

def short(n):
    # 930400 -> "$930K", 1249000 -> "$1.24M". Rounds DOWN, never flatters.
    if n >= 10000000:
        return "$" + str(n // 1000000) + "M"
    if n >= 1000000 and n % 1000000 == 0:
        return "$" + str(n // 1000000) + "M"
    if n >= 1000000:
        return "$" + str(n // 1000000) + "." + fmt.pad(n % 1000000 // 10000) + "M"
    if n >= 10000:
        return "$" + str(n // 1000) + "K"
    return "$" + commas(n)

def burst(c, x, y, r, color, core):
    # one firework: eight spokes and a bright core
    for dx, dy in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
        for k in range(2, r + 1):
            c.pixel(x + dx * k, y + dy * k, color if k < r else mix("#120426", color, 1, 2))
    for dx, dy in [(1, 1), (-1, 1), (1, -1), (-1, -1)]:
        for k in range(2, r):
            c.pixel(x + dx * k, y + dy * k, color)
    c.pixel(x, y, core)

def fireworks(c):
    burst(c, 7, 14, 5, "#FF3DA5", "white")
    burst(c, 57, 12, 5, "#19D3FF", "white")
    burst(c, 3, 5, 2, "#7CFF4D", "white")
    burst(c, 60, 4, 2, "#FFD21F", "white")
    dots(c, [(16, 9), (47, 8), (2, 21), (62, 19), (15, 20), (49, 20)], "#8A5CFF")

NIGHT = ["#05010F", "#1C0838", "#360C4E"]

def year(c, ctx):
    c.clear()
    goal = year_goal(ctx)
    yr = int(str(ctx.inputs.get("goalyear", "2027")))
    zone = str(ctx.inputs.get("tz", "America/New_York"))
    if zone not in ZONES:
        zone = "America/New_York"
    today = local_secs(zone, ctx.now.unix) // 86400
    first = days_from_civil(yr, 1, 1)
    length = days_from_civil(yr + 1, 1, 1) - first
    if today < first:
        sky(c, NIGHT)
        fireworks(c)
        center(c, str(yr) + " GOAL", 1, "4x5", "#FF8AD8")
        big(c, short(goal), 7, 15, GOLDS, ["M", "S"], "#000000")
        t, f = fit(c, "STARTS JAN 1", ["5x7", "4x7"], 62)
        center(c, t, 24, f, "#6BF3FF")
        return
    # Counts today: 365 on January 1, 1 on December 31, 0 once it is over.
    left = max(0, length - (today - first))
    data, err = feed(ctx)
    if err != "":
        trouble(c, str(yr) + " REV", err)
        return
    if data == None:
        sky(c, NIGHT)
        fireworks(c)
        center(c, str(yr) + " GOAL", 1, "4x5", "#FF8AD8")
        big(c, short(goal), 7, 15, GOLDS, ["M", "S"], "#000000")
        t, f = fit(c, str(left) + (" DAY LEFT" if left == 1 else " DAYS LEFT"), ["5x7", "4x7"], 62)
        center(c, t, 24, f, "#6BF3FF")
        return
    ytd = data["ytd"]
    # Where an even pace would be by the end of today.
    done = min(length, today - first + 1)
    due = goal * done // length
    ahead = ytd >= due
    sky(c, NIGHT)
    c.text(str(yr), 1, 1, font = "4x5", color = "#FF8AD8")
    right(c, str(left) + "D LEFT", 1, "4x5", "#6BF3FF")
    look = GOLDS if ytd >= goal else (["#E8FF5A", "#2BF08A", "#12B8FF"] if ahead else ["#FFE36B", "#FF9A3C", "#FF4D4D"])
    big(c, short(ytd), 8, 14, look, ["M", "S"], "#000000")
    rainbow_bar(c, 26, 30, 64, ytd, goal)
    # white flag: where an even pace would be today
    x = min(63, 64 * done // length)
    c.vline(x, 24, 8, "white")

MOON = [".OOOO.", "OOOoOO", "OoOOOO", "OOOOoO", "OOoOOO", ".OOOO."]
ROCKET = ["R.WWW...", "RRWWWWW.", ".RWWBWWW", "RRWWWWW.", "R.WWW..."]

def art(c, rows, x, y, legend):
    for j in range(len(rows)):
        for i in range(len(rows[j])):
            if rows[j][i] != ".":
                c.pixel(x + i, y + j, legend[rows[j][i]])

def bigday(c, ctx):
    # A rocket flies left to right toward the moon; the moon is $100K.
    c.clear()
    target = 100000
    data, err = feed(ctx)
    if err != "":
        trouble(c, "BEST DAY", err)
        return
    rows, demo = read_stores(ctx)
    amount = 0
    for d in rows:
        if d["err"] != "":
            trouble(c, d["name"], d["err"])
            return
        amount += d["total"]
    title = "TODAY"
    there = amount >= target
    sky(c, ["#01010C", "#0A0A3A", "#24104E"])
    dots(c, [(4, 9), (12, 22), (21, 8), (37, 7), (44, 22), (60, 10), (2, 18), (62, 19), (30, 23)], "#8FA0FF")
    dots(c, [(8, 14), (57, 7), (26, 22), (50, 9)], "#FF8AD8")
    c.text("DEMO" if demo else title, 1, 1, font = "4x5", color = AMBER if demo else "#C9A6FF")
    right(c, "100K", 1, "4x5", "#FFD21F")
    big(c, "$" + commas(amount), 8, 13, GOLDS if there else ["#FFFFFF", "#FF9CF0", "#8A5CFF"], ["M", "S"], "#000000")
    art(c, MOON, 57, 25, {"O": "#FFE9A8", "o": "#C9A24A"})
    x = min(48, amount * 48 // target)
    trail = ramp(["#24104E", "#FF2D6F", "#FF7A1A", "#FFD21F"], max(2, x))
    for i in range(x):
        c.pixel(i, 28, trail[i])
        if i % 2 == 0 and i > x - 14:
            c.pixel(i, 27 if i % 4 == 0 else 29, trail[i])
    if data != None and amount < data["best_day"] and data["best_day"] < target:
        # a flag on the flight path where the best day so far reached
        f = 7 + data["best_day"] * 48 // target
        c.vline(f, 25, 7, "#C9A6FF")
        c.rect(f + 1, 25, f + 2, 26, fill = "#FF5CC8")
    art(c, ROCKET, x, 26, {"R": "#FF3D5A", "W": "#F2F6FF", "B": "#19D3FF"})
