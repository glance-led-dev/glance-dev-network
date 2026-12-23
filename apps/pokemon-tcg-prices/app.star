# DESIGN. A 64x32 watchlist for a collector. One card per screen; the price is
# the hero, the 24-hour and 7-day changes are the only colored things besides
# the card's energy rail (green up, red down, gray while there is no history),
# so a glance from across the room answers "did my cards go up?". Two more
# pages: the watchlist's top movers, and the whole market's trending and falling cards.
#
# DATA. Prices come from our Worker (GET /v1/watchlist?cards=...), which holds
# a small summary built once a day by a GitHub Action from Cardmarket's free
# price guide (EUR, ungraded "trend" price). The app does one cached http.get
# per render. The watchlist is the "Cards" setting, typed on the phone:
# "UMBREON V TG22; CHARIZARD 4 BASE SET" (semicolons: the phone app cuts
# a free-text value at the first comma). A card typed for the first time
# shows "ADDING CARD" until the job has looked it up (a few minutes when the
# Worker can start the job, else the next morning).

API = "https://glance-tcg-watchlist.mainiventures.workers.dev/v1/watchlist"

# Prices change once a day; a newly typed card should appear within minutes,
# so the cached fetch lives 15 minutes.
TTL = 900

# Five card pages. A longer watchlist moves on to the next five cards every
# ROTATE seconds (the manifest refresh), so all of them come round in turn.
SLOTS = 5
ROTATE = 300

UP = "green"
DOWN = "red"
FLAT = "gray"
LABEL = "#6E7A94"
NODATA_BG = "#0B0C12"
NODATA_TITLE = "#E8B04A"
NODATA_SUB = "#6A7090"

# No bundled font has a euro glyph, so prices get this 5x7 sprite instead.
EURO = """
..###
.#...
####.
.#...
####.
.#...
..###
"""

FONTH = {"10x16_bold": 16, "9x12_bold": 12, "6x8": 8, "5x7": 7, "4x5": 5}

# ---------------------------------------------------------------- data

def cards_setting(ctx):
    v = ctx.inputs.get("cards", "")
    return v.strip() if type(v) == "string" else ""

def fetch(ctx):
    """The summary dict, or None when the Worker can't be reached."""
    q = cards_setting(ctx)
    if q:
        r = http.get(API, params = {"cards": q}, ttl_seconds = TTL)
    else:
        r = http.get(API, ttl_seconds = TTL)
    if r["status_code"] != 200:
        return None
    d = r["json"]
    if type(d) != "dict" or type(d.get("cards", None)) != "list":
        return None
    return d

def num(v):
    """A positive number from the feed, else None."""
    if type(v) == "int" or type(v) == "float":
        if v > 0:
            return float(v)
    return None

def card_at(data, slot, now):
    """Watchlist entry for page slot (1-based). More than SLOTS cards: the
    slots show the next batch every ROTATE seconds. Fewer: slots wrap, so the
    watchlist repeats rather than showing a blank screen."""
    cards = data["cards"]
    n = len(cards)
    if n == 0:
        return None
    batches = (n + SLOTS - 1) // SLOTS
    i = ((now // ROTATE) % batches) * SLOTS + slot - 1
    if i >= n:
        i = (slot - 1) % n
    c = cards[i]
    if type(c) != "dict":
        return None
    return c

def sval(c, key, default = ""):
    v = c.get(key, default)
    if type(v) != "string":
        return default
    return v.upper()

# ---------------------------------------------------------------- text

def fit(c, s, font, maxw):
    """Clip a feed string so it can never run off the panel."""
    if c.text_width(s, font) <= maxw:
        return s
    for n in range(len(s) - 1, 0, -1):
        t = s[:n].rstrip() + "."
        if c.text_width(t, font) <= maxw:
            return t
    return ""

def _commas(n):
    s = str(n)
    out = ""
    for i in range(len(s)):
        if i > 0 and (len(s) - i) % 3 == 0:
            out += ","
        out += s[i]
    return out

def fmt_price(p):
    """Whole euros from 10 up (cents are noise on a 300 card), cents below."""
    if p >= 10:
        return _commas(int(p + 0.5))
    cents = int(p * 100 + 0.5)
    return "%d.%s" % (cents // 100, str(100 + cents % 100)[1:])

def fmt_chg(chg):
    """Unsigned: the arrow and the color already say up or down."""
    if chg == None:
        return "--"
    tenths = int(abs(chg) * 10 + 0.5)
    if tenths >= 1000:
        return "%d%%" % (tenths // 10)
    return "%d.%d%%" % (tenths // 10, tenths % 10)

def chg_of(cd, key = "chg7"):
    v = cd.get(key, None)
    if type(v) == "int" or type(v) == "float":
        return float(v)
    return None

def chg_color(chg):
    if chg == None or chg == 0:
        return FLAT
    return UP if chg > 0 else DOWN

def rail_of(cd):
    v = cd.get("rail", "")
    if type(v) == "string" and len(v) == 7 and v.startswith("#"):
        return v
    return LABEL

def spark_of(cd):
    s = cd.get("spark", [])
    if type(s) != "list":
        return []
    out = [num(v) for v in s]
    out = [v for v in out if v != None]
    return out if len(out) >= 2 else []

# ---------------------------------------------------------------- pieces

def nodata(c, title, sub):
    c.fill(NODATA_BG)
    c.text(fit(c, title, "5x7", c.width - 2), c.width // 2, 8, font = "5x7", color = NODATA_TITLE, align = "center")
    c.text(fit(c, sub, "4x5", c.width - 2), c.width // 2, 19, font = "4x5", color = NODATA_SUB, align = "center")

def draw_price(c, price, x0, y, maxw, fonts, center):
    """Euro sprite + price, largest font in `fonts` that fits [x0, x0+maxw)."""
    text = fmt_price(price)
    font = fonts[len(fonts) - 1]
    for f in fonts:
        if 6 + c.text_width(text, f) <= maxw:
            font = f
            break
    w = 6 + c.text_width(text, font)
    x = x0 + (maxw - w) // 2 if center else x0
    c.sprite(EURO, x, y + FONTH[font] - 7, color = "white")
    c.text(text, x + 6, y, font = font, color = "white")

def draw_change(c, chg, y):
    """'7D' label + arrow + percent, right-aligned to the panel edge.
    Returns the x where the group starts, so callers keep clear."""
    col = chg_color(chg)
    s = fmt_chg(chg)
    x = c.width - c.text_width(s, "4x5")
    c.text(s, x, y, font = "4x5", color = col)
    if chg != None and chg != 0:
        x -= 7                       # 5px arrow + 2px gap
        c.trend_arrow(x, y, chg)
    x -= 2 + c.text_width("7D", "4x5")
    c.text("7D", x, y, font = "4x5", color = LABEL)
    return x

def draw_spark(c, cd, chg, y, h, end):
    pts = spark_of(cd)
    w = min(24, end - 7)
    if pts and w >= 6:
        c.sparkline(pts, 4, y, w, h, color = chg_color(chg))

def draw_day_change(c, chg, y):
    """'1D' + arrow over the percent, right-aligned in a small column.
    Returns the column's left x."""
    col = chg_color(chg)
    s = fmt_chg(chg)
    w = c.text_width(s, "4x5")
    c.text(s, c.width - w, y + 6, font = "4x5", color = col)
    x = c.width
    if chg != None and chg != 0:
        x -= 5
        c.trend_arrow(x, y, chg)
        x -= 2
    lw = c.text_width("1D", "4x5")
    c.text("1D", x - lw, y, font = "4x5", color = LABEL)
    return min(x - lw, c.width - w)

def wrap2(c, s, font, maxw):
    """Split a long name over two rows at the last space that fits."""
    words = s.split(" ")
    for n in range(len(words) - 1, 0, -1):
        a = " ".join(words[:n])
        if c.text_width(a, font) <= maxw:
            return a, " ".join(words[n:])
    return s, ""

# ---------------------------------------------------------------- layouts

# Layout B - one name row, big price.
def layout_b(c, cd, price, chg):
    c.rect(0, 0, 1, c.height - 1, fill = rail_of(cd))
    name = sval(cd, "name")
    c.text(fit(c, name, "4x5", c.width - 4), 4, 1, font = "4x5", color = "white")
    # price y 7..22, sparkline + change y 24..30
    draw_price(c, price, 3, 7, c.width - 3, ["10x16_bold", "9x12_bold", "6x8"], True)
    start = draw_change(c, chg, 26)
    draw_spark(c, cd, chg, 24, 7, start)

# Layout C - two name rows, smaller price (client asked 2026-12-08). A name
# that doesn't fit one row wraps to row 2; a short name uses row 2 for the
# set in gray. Names start at x=3 so "TEAM ROCKET'S" (61px) fits.
def layout_c(c, cd, price, chg):
    c.rect(0, 0, 1, c.height - 1, fill = rail_of(cd))
    maxw = c.width - 3
    l1 = sval(cd, "line1", sval(cd, "name"))
    l2 = sval(cd, "line2")
    if not l2 and c.text_width(l1, "4x5") > maxw:
        l1, l2 = wrap2(c, l1, "4x5", maxw)
    c.text(fit(c, l1, "4x5", maxw), 3, 1, font = "4x5", color = "white")
    if l2:
        c.text(fit(c, l2, "4x5", maxw), 3, 7, font = "4x5", color = "white")
    else:
        subs = cd.get("subs", [])
        subs = [s.upper() for s in subs if type(s) == "string"] if type(subs) == "list" else []
        if not subs:
            subs = [sval(cd, "set")]
        sub = subs[len(subs) - 1]
        for s in subs:
            if c.text_width(s, "4x5") <= maxw:
                sub = s
                break
        c.text(fit(c, sub, "4x5", maxw), 3, 7, font = "4x5", color = LABEL)
    # price y 13..24 with the 1-day change to its right; sparkline + 7-day
    # change y 26..30
    left = draw_day_change(c, chg_of(cd, "chg1"), 14)
    draw_price(c, price, 4, 13, left - 2 - 4, ["9x12_bold", "6x8"], False)
    start = draw_change(c, chg, 26)
    draw_spark(c, cd, chg, 26, 5, start)

# ---------------------------------------------------------------- pages

def card_page(c, ctx, slot):
    data = fetch(ctx)
    if data == None:
        nodata(c, "NO PRICES", "TRY LATER")
        return
    cd = card_at(data, slot, ctx.now.unix)
    if cd == None:
        nodata(c, "NO CARDS", "ADD CARDS")
        return
    if cd.get("pending", False):
        nodata(c, sval(cd, "name", "CARD"), "ADDING CARD")
        return
    if cd.get("error", None) != None:
        nodata(c, sval(cd, "name", "CARD"), sval(cd, "error", "NOT FOUND"))
        return
    price = num(cd.get("price", None))
    if price == None:
        nodata(c, sval(cd, "name", "CARD"), "NO PRICE")
        return
    c.fill("black")
    if ctx.inputs.get("style", "C") == "B":
        layout_b(c, cd, price, chg_of(cd))
    else:
        layout_c(c, cd, price, chg_of(cd))

# One page per watchlist slot; the panel rotates through them.
def card1(c, ctx):
    card_page(c, ctx, 1)

def card2(c, ctx):
    card_page(c, ctx, 2)

def card3(c, ctx):
    card_page(c, ctx, 3)

def card4(c, ctx):
    card_page(c, ctx, 4)

def card5(c, ctx):
    card_page(c, ctx, 5)

# ---------------------------------------------------------------- movers

def list_header(c, title, label):
    c.text(title, 1, 1, font = "4x5", color = "#FFCB05")
    c.text(label, c.width - c.text_width(label, "4x5"), 1, font = "4x5", color = LABEL)

def fmt_signed(chg):
    """'+6.7%' / '-6.7%'; whole percent from 10 up, to keep the column narrow."""
    sign = "+" if chg > 0 else "-"
    tenths = int(abs(chg) * 10 + 0.5)
    if tenths >= 100:
        return sign + "%d%%" % ((tenths + 5) // 10)
    return sign + "%d.%d%%" % (tenths // 10, tenths % 10)

def list_row(c, y, name, chg):
    """Name and signed percent: one 8px row of a ranked list. The tall, narrow
    3x7 face fits a whole card name like UMBREON VMAX next to the number."""
    s = fmt_signed(chg)
    px = c.width - c.text_width(s, LIST_FONT)
    c.text(s, px, y, font = LIST_FONT, color = chg_color(chg))
    c.text(fit(c, name, LIST_FONT, px - 3), 1, y, font = LIST_FONT, color = "white")

LIST_FONT = "3x7"
ROWS_Y = [8, 16, 24]

def movers(c, ctx):
    """The watchlist's biggest risers and fallers: 7-day change once a week
    of history exists, the 1-day change until then."""
    data = fetch(ctx)
    if data == None:
        nodata(c, "NO PRICES", "TRY LATER")
        return
    seen = {}
    rows7 = []
    rows1 = []
    for cd in data["cards"]:
        if type(cd) != "dict" or seen.get(cd.get("key", ""), False):
            continue
        seen[cd.get("key", "")] = True
        name = sval(cd, "name")
        c7 = chg_of(cd, "chg7")
        c1 = chg_of(cd, "chg1")
        if c7 != None and c7 != 0:
            rows7.append((c7, name))
        if c1 != None and c1 != 0:
            rows1.append((c1, name))
    rows = rows7 if rows7 else rows1
    label = "7D" if rows7 else "1D"
    if not rows:
        nodata(c, "TOP MOVERS", "NEEDS 2 DAYS")
        return
    ups = sorted([r for r in rows if r[0] > 0], reverse = True)
    downs = sorted([r for r in rows if r[0] < 0])
    rows_n = len(ROWS_Y)
    nu = min(len(ups), max((rows_n + 1) // 2, rows_n - len(downs)))
    nd = min(len(downs), rows_n - nu)
    pick = ups[:nu] + sorted(downs[:nd], reverse = True)
    c.fill("black")
    list_header(c, "TOP MOVERS", label)
    for i in range(len(pick)):
        list_row(c, ROWS_Y[i], pick[i][1], pick[i][0])

# ---------------------------------------------------------------- trending

def market_list(c, ctx, field, title):
    """A whole-market list (not just the watchlist): Cardmarket singles whose
    recent prices sit furthest above ("trending") or below ("falling") their
    30-day average."""
    data = fetch(ctx)
    if data == None:
        nodata(c, "NO PRICES", "TRY LATER")
        return
    items = data.get(field, [])
    rows = []
    if type(items) == "list":
        for t in items:
            # pct is signed (falling is negative), so not num(), which drops <= 0.
            if type(t) != "dict" or type(t.get("name", None)) != "string":
                continue
            p = t.get("pct", None)
            if type(p) == "int" or type(p) == "float":
                rows.append((float(p), t["name"].upper()))
    if not rows:
        nodata(c, title, "NO DATA YET")
        return
    c.fill("black")
    list_header(c, title, "30D")
    for i in range(min(len(rows), len(ROWS_Y))):
        list_row(c, ROWS_Y[i], rows[i][1], rows[i][0])

def trending(c, ctx):
    market_list(c, ctx, "trending", "TRENDING")

def falling(c, ctx):
    market_list(c, ctx, "falling", "FALLING")
