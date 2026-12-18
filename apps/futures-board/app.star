# Futures Board - two futures contracts, one per page. (64x32, adapts to 128+)
#
# Prices come from Yahoo Finance's spark endpoint (no key). Both contracts go
# in one request with identical params on both pages, so the second page is
# served from the cache: one http.get per refresh for the whole app.
#
# Layout (64 wide):
#   y 0-6   symbol (left, white)          percent move (right, green/red)
#   y 9-24  price - the hero, biggest font that fits
#   y 26-30 move in points (left, colored) contract name (right, dim)
#
# Free futures quotes are delayed; the move is versus the prior settlement.

SPARK = "https://query1.finance.yahoo.com/v7/finance/spark"
HEADERS = {"User-Agent": "glance-futures-board (glance-led.dev)"}
TTL = 300   # matches refresh in manifest.yaml

# ----------------------------------------------------------------- palette
INK = "#F4F7FF"
DIM = "#6E7A94"
UP = "#2FE06F"
DOWN = "#FF4B4B"
FLAT = "#8A93A6"
NODATA_BG = "#0B0C12"
NODATA_TITLE = "#E8B04A"
NODATA_SUB = "#6A7090"

FONTH = {"16x20": 20, "10x16": 16, "9x12": 12, "8x10": 10, "7x12": 12, "6x8": 8, "5x7": 7, "4x5": 5}
HERO_NARROW = ["10x16", "9x12", "8x10", "7x12", "6x8", "5x7"]
HERO_WIDE = ["16x20", "10x16", "9x12", "6x8"]
NODATA_FONTS = ["10x16", "6x8", "5x7", "4x5"]

# key -> [yahoo symbol, short name (64), long name (128+), decimals, tiny name]
CONTRACTS = {
    "ES": ["ES=F", "S&P 500", "S&P 500 E-MINI", 2, "S&P"],
    "NQ": ["NQ=F", "NASDAQ", "NASDAQ 100 E-MINI", 2, "NDX"],
    "YM": ["YM=F", "DOW", "DOW E-MINI", 0, "DOW"],
    "RTY": ["RTY=F", "RUSSELL", "RUSSELL 2000 E-MINI", 1, "R2K"],
    "CL": ["CL=F", "CRUDE", "WTI CRUDE OIL", 2, "OIL"],
    "NG": ["NG=F", "NAT GAS", "NATURAL GAS", 3, "GAS"],
    "GC": ["GC=F", "GOLD", "GOLD", 1, "GOLD"],
    "SI": ["SI=F", "SILVER", "SILVER", 2, "SLV"],
    "HG": ["HG=F", "COPPER", "COPPER", 3, "CU"],
    "ZN": ["ZN=F", "10Y NOTE", "10-YEAR T-NOTE", 3, "10Y"],
    "ZB": ["ZB=F", "30Y BOND", "30-YEAR T-BOND", 2, "30Y"],
    "6E": ["6E=F", "EURO", "EURO FX", 4, "EUR"],
    "BTC": ["BTC=F", "BITCOIN", "CME BITCOIN", 0, "BTC"],
}

# ----------------------------------------------------------------- helpers
def get(obj, key, fallback = None):
    if obj == None or type(obj) != "dict":
        return fallback
    v = obj.get(key, fallback)
    return fallback if v == None else v

def dig(obj, path, fallback = None):
    cur = obj
    for k in path:
        if cur == None or type(cur) != "dict":
            return fallback
        cur = cur.get(k, None)
    return fallback if cur == None else cur

def is_num(v):
    return type(v) == "int" or type(v) == "float"

def pick(ctx, key, fallback):
    v = ctx.inputs.get(key, fallback)
    if v == None:
        return fallback
    v = str(v).strip().upper()
    return v if v in CONTRACTS else fallback

def fixed(v, dp):
    """Unsigned fixed-point text: fixed(6912.25, 2) -> '6912.25'."""
    a = v if v >= 0 else -v
    scale = 1
    for _ in range(dp):
        scale = scale * 10
    n = int(a * scale + 0.5)
    whole = str(n // scale)
    if dp == 0:
        return whole
    frac = str(n % scale)
    for _ in range(dp - len(frac)):
        frac = "0" + frac
    return whole + "." + frac

def signed(v, dp):
    return ("+" if v >= 0 else "-") + fixed(v, dp)

def move_color(v):
    if v > 0:
        return UP
    if v < 0:
        return DOWN
    return FLAT

def fit(c, text, fonts, maxw):
    for f in fonts:
        if c.text_width(text, f) <= maxw:
            return f
    return fonts[len(fonts) - 1]

def clip(c, text, font, maxw):
    """Hard clip: nothing in the API clips, so trim until it fits."""
    t = text
    for _ in range(len(text)):
        if c.text_width(t, font) <= maxw:
            return t
        t = t[:len(t) - 1].rstrip()
    return ""

# ------------------------------------------------------------------- feed
def fetch(ctx):
    """One request for both pages. Returns {"ok":..., "quotes": {yahoo: {...}}}."""
    syms = []
    for k in [pick(ctx, "contractone", "ES"), pick(ctx, "contracttwo", "CL")]:
        s = CONTRACTS[k][0]
        if s not in syms:
            syms.append(s)
    r = http.get(SPARK, params = {"symbols": ",".join(syms), "range": "1d", "interval": "1d"},
                 headers = HEADERS, ttl_seconds = TTL)
    if r["status_code"] == 0:
        return {"ok": False, "title": "OFFLINE", "sub": "RETRY SOON"}
    if r["status_code"] == 429:
        return {"ok": False, "title": "BUSY", "sub": "RATE LIMITED"}
    if r["status_code"] != 200 or type(r["json"]) != "dict":
        return {"ok": False, "title": "FEED ERROR", "sub": "HTTP " + str(r["status_code"])}
    quotes = {}
    for res in dig(r["json"], ["spark", "result"], []):
        sym = str(get(res, "symbol", ""))
        resp = get(res, "response", [])
        if type(resp) != "list" or len(resp) == 0:
            continue
        m = get(resp[0], "meta", {})
        price = get(m, "regularMarketPrice", None)
        if not is_num(price):
            continue
        prev = get(m, "chartPreviousClose", None)
        if not is_num(prev):
            prev = get(m, "previousClose", None)
        pts = (price - prev) if is_num(prev) else 0.0
        pct = (pts * 100.0 / prev) if (is_num(prev) and prev != 0) else 0.0
        quotes[sym] = {"price": price * 1.0, "pts": pts * 1.0, "pct": pct * 1.0}
    return {"ok": True, "quotes": quotes}

# ---------------------------------------------------------------- drawing
def nodata(c, title, sub):
    c.fill(NODATA_BG)
    f = fit(c, title, NODATA_FONTS, c.width - 4)
    t = clip(c, title, f, c.width - 4)
    h = FONTH.get(f, 8)
    ty = (21 - h) // 2 + 1
    c.text(t, c.width // 2, ty, font = f, color = NODATA_TITLE, align = "center")
    c.text(clip(c, sub, "4x5", c.width - 4), c.width // 2, 24, font = "4x5", color = NODATA_SUB, align = "center")

def board(c, ctx, key):
    entry = CONTRACTS[key]
    d = fetch(ctx)
    if not d["ok"]:
        nodata(c, d["title"], d["sub"])
        return
    q = d["quotes"].get(entry[0], None)
    if q == None:
        nodata(c, "NO QUOTE", key + " UNAVAILABLE")
        return

    wide = c.width >= 128
    dp = entry[3]
    col = move_color(q["pts"])
    right = c.width - 2

    c.fill("black")

    # Header: symbol left, percent right. Percent is measured first.
    ps = signed(q["pct"], 2) + "%"
    c.text(ps, right, 0, font = "5x7", color = col, align = "right")
    c.text(key, 2, 0, font = "5x7", color = INK)
    if wide:
        lx = 2 + c.text_width(key, "5x7") + 5
        room = right - c.text_width(ps, "5x7") - 5 - lx
        c.text(clip(c, entry[2], "4x5", room), lx, 1, font = "4x5", color = DIM)

    # Hero: the price, biggest font that fits, centered in y 9-24.
    pr = fixed(q["price"], dp)
    f = fit(c, pr, HERO_WIDE if wide else HERO_NARROW, c.width - 2)
    h = FONTH.get(f, 12)
    c.text(clip(c, pr, f, c.width - 2), 1, 9 + (16 - h) // 2, font = f, color = INK)

    # Footer: points move left (measured first), contract name right.
    pts = signed(q["pts"], dp)
    c.text(pts, 2, 26, font = "4x5", color = col)
    room = right - (2 + c.text_width(pts, "4x5") + 3)
    name = entry[2] if wide else entry[1]
    if c.text_width(name, "4x5") > room:
        name = entry[4]   # the tiny label: a big move needs the room
    c.text(clip(c, name, "4x5", room), right, 26, font = "4x5", color = DIM, align = "right")

# ------------------------------------------------------------------ pages
def first(c, ctx):
    board(c, ctx, pick(ctx, "contractone", "ES"))

def second(c, ctx):
    board(c, ctx, pick(ctx, "contracttwo", "CL"))
