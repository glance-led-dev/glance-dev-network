# One Stock at a Time (64x32) - your tickers, coins and weather, one per screen.
#
# Order: stock1-4, coin1-2, weather, then loop. Each ticker screen has the
# name and day move on top, the price in the middle, and today's price line
# glowing along the bottom (green day or red day). DATA: Yahoo Finance spark, Zippopotam, Open-Meteo. No keys.

TTL = 240

LABEL = "#8A8F99"
GOLD = "#FFC83D"
AMBER = "#E8B04A"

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

# ---------------------------------------------------------------- stocks and coins

def two_places(v):
    n = int(v * 100 + 0.5)
    return commas(n // 100) + "." + fmt.pad(n % 100)

def quotes(symbols):
    # -> {symbol: (price, percent on the day, [today's prices])} or None
    r = http.get("https://query1.finance.yahoo.com/v7/finance/spark",
        params = {"symbols": ",".join(symbols), "range": "1d", "interval": "15m"},
        headers = {"User-Agent": "glance-board (glance-led.dev)"}, ttl_seconds = TTL)
    if r["status_code"] != 200 or type(r["json"]) != "dict":
        return None
    out = {}
    for res in ((r["json"].get("spark", None) or {}).get("result", None) or []):
        resp = res.get("response", None) or []
        if len(resp) == 0:
            continue
        m = resp[0].get("meta", None) or {}
        price = m.get("regularMarketPrice", None)
        prev = m.get("chartPreviousClose", None)
        if type(price) not in ["int", "float"]:
            continue
        pct = 0.0
        if type(prev) in ["int", "float"] and prev > 0:
            pct = (price - prev) * 100.0 / prev
        q = ((resp[0].get("indicators", None) or {}).get("quote", None) or [{}])[0] or {}
        line = [v for v in (q.get("close", None) or []) if type(v) in ["int", "float"]]
        out[str(res.get("symbol", ""))] = (price, pct, line)
    return out

def tickers(text):
    out = []
    for part in text.upper().replace(" ", ",").split(","):
        if part != "" and part not in out and len(out) < 8:
            out.append(part)
    return out

def quote_screen(c, ctx, field, suffix, k):
    # One ticker, big: name and day move on top, price in the middle, and a
    # bar growing from the center line (right and green up, left and red down).
    c.clear()
    names = tickers(str(ctx.inputs.get(field, "")).upper().replace("-USD", "") if suffix != "" else str(ctx.inputs.get(field, "")))
    if len(names) == 0:
        center(c, "NO TICKER", 8, "5x7", AMBER)
        center(c, "ADD ONE", 21, "4x5", LABEL)
        return
    sym = names[k % len(names)]   # fewer tickers than screens: go round again
    got = quotes([n + suffix for n in names])
    q = got.get(sym + suffix, None) if got != None else None
    if q == None:
        s, f = fit(c, sym, ["5x7", "4x7"], 62)
        center(c, s, 3, f, "white")
        center(c, "OFFLINE" if got == None else "NOT FOUND", 13, "6x8" if got == None else "5x7", AMBER)
        center(c, "RETRYING SOON" if got == None else "CHECK SETUP", 25, "4x5", LABEL)
        return
    price, pct, line = q
    up = pct >= 0
    coin = suffix != ""
    tone = COINS.get(sym, "#FFC83D") if coin else CHIPS[k % len(CHIPS)]
    sky(c, [mix("#000000", tone, 1, 10), mix("#000000", tone, 1, 5), "#03130B" if up else "#17040A"])
    glow(c, line, pct, up)

    move = ("+" if up else "-") + two_places(abs(pct)) + "%"
    mw = c.text_width(move, "4x7")
    right(c, move, 1, "4x7", "#4DFF9A" if up else "#FF6B7A")
    if coin:
        c.fill_circle(5, 5, 5, tone)
        c.fill_circle(5, 5, 4, mix("#000000", tone, 2, 5))
        c.text(sym[:1], 4, 3, font = "4x5", color = "white")
        s, f = fit(c, sym, ["5x7", "4x7"], 63 - mw - 14)
        c.text(s, 13, 1, font = f, color = "white")
    else:
        # a color tab, then the name in the same color
        c.rect(0, 1, 1, 7, fill = tone)
        s, f = fit(c, sym, ["5x7", "4x7"], 63 - mw - 7)
        c.text(s, 4, 1, font = f, color = tone)
    val = commas(int(price + 0.5)) if price >= 10000 else two_places(price)
    big(c, "$" + val, 10, 12, ["#FFFFFF", mix("#FFFFFF", tone, 1, 2), tone], ["S"], "#000000")

CHIPS = ["#19D3FF", "#FF5CC8", "#FFD21F", "#A3FF3D"]
COINS = {"BTC": "#FF9A1F", "SOL": "#B06BFF", "ETH": "#8FA8FF", "DOGE": "#FFD86B", "XRP": "#5CC8FF"}

def glow(c, line, pct, up):
    # Today's real prices as a filled line in rows 23-31. With no intraday
    # data it is a bar from the center, where a 5% day reaches the edge.
    hot = "#2BFF88" if up else "#FF3D5A"
    if len(line) < 3:
        n = min(32, int(abs(pct) * 32 / 5.0 + 0.5))
        c.hline(0, 28, 64, mix("#000000", hot, 1, 4))
        if n > 0:
            c.rect(32 if up else 32 - n, 27, 31 + n if up else 31, 29, fill = hot)
        return
    lo = min(line)
    span = max(line) - lo
    fades = [mix("#000000", hot, 5 - i // 2, 10) for i in range(10)]
    last = None
    for x in range(64):
        v = line[x * (len(line) - 1) // 63]
        y = 30 - int((v - lo) * 7 / span + 0.5) if span > 0 else 27
        for j in range(y + 1, 32):
            c.pixel(x, j, fades[min(9, j - y)])
        if last != None and abs(last - y) > 1:
            c.vline(x, min(last, y), abs(last - y) + 1, hot)
        c.pixel(x, y, hot)
        last = y
    c.pixel(63, last, "white")

def stock1(c, ctx):
    quote_screen(c, ctx, "symbols", "", 0)

def stock2(c, ctx):
    quote_screen(c, ctx, "symbols", "", 1)

def stock3(c, ctx):
    quote_screen(c, ctx, "symbols", "", 2)

def stock4(c, ctx):
    quote_screen(c, ctx, "symbols", "", 3)

def coin1(c, ctx):
    quote_screen(c, ctx, "coins", "-USD", 0)

def coin2(c, ctx):
    quote_screen(c, ctx, "coins", "-USD", 1)

# ---------------------------------------------------------------- weather

SKY = "#78DCFF"
CLOUD = "#C9D2E3"
SUN = [".......Y........", "..Y....Y....Y...", "...Y.......Y....", ".....YYYYY......",
       "....YYYYYYY.....", "...YYYYYYYYY....", "...YYYYYYYYY....", "YY.YYYYYYYYY.YY.",
       "...YYYYYYYYY....", "...YYYYYYYYY....", "....YYYYYYY.....", ".....YYYYY......",
       "...Y.......Y....", "..Y....Y....Y...", ".......Y........", "................"]
MOON = ["................", ".....MMMM.......", "...MMMM.........", "..MMMM..........",
        "..MMM...........", ".MMMM...........", ".MMMM...........", ".MMMM...........",
        ".MMMMM..........", "..MMMMM.....M...", "..MMMMMMM.MMM...", "...MMMMMMMMM....",
        "....MMMMMMM.....", "......MMM.......", "................", "................"]
PUFF = ["......CCCC......", ".....CCCCCC.....", "..CCCCCCCCCC....", ".CCCCCCCCCCCCC..",
        "CCCCCCCCCCCCCCC.", "CCCCCCCCCCCCCCC.", ".CCCCCCCCCCCCC.."]

def rows_at(c, rows, x, y, colors):
    for j in range(len(rows)):
        for i in range(len(rows[j])):
            if rows[j][i] != ".":
                c.pixel(x + i, y + j, colors[rows[j][i]])

def sky_icon(c, code, day, x, y):
    # WMO codes: 0-1 clear, 2 partly, 3 cloudy, 45-48 fog, 71-77/85-86 snow,
    # 95+ storm, every other code is some kind of rain.
    clear = SUN if day else MOON
    tint = {"Y": GOLD, "M": "#E8ECF8"}
    if code <= 1:
        rows_at(c, clear, x, y, tint)
        return
    if code == 2:
        rows_at(c, clear[:9], x, y, tint)
        rows_at(c, PUFF, x, y + 8, {"C": CLOUD})
        return
    if code == 3:
        rows_at(c, PUFF, x, y + 4, {"C": CLOUD})
        return
    if code == 45 or code == 48:
        for k in range(4):
            c.rect(x + k % 2, y + 2 + k * 4, x + 13 + k % 2, y + 3 + k * 4, fill = LABEL)
        return
    rows_at(c, PUFF, x, y, {"C": CLOUD})
    if code >= 95:
        rows_at(c, ["...LL", "..LL.", ".LLLL", "..LL.", ".LL..", ".L..."], x + 5, y + 8, {"L": GOLD})
    elif (code >= 71 and code <= 77) or code in [85, 86]:
        for px, py in [(2, 9), (7, 9), (12, 9), (4, 12), (9, 12), (2, 15), (7, 15), (12, 15)]:
            c.pixel(x + px, y + py, "white")
    else:
        for px, py in [(3, 9), (8, 9), (13, 9), (1, 13), (6, 13), (11, 13)]:
            c.line(x + px, y + py, x + px - 1, y + py + 1, SKY)

def rounded(v):
    return int(v + 0.5) if v >= 0 else -int(-v + 0.5)

def forecast(zipcode):
    # Two hops, both keyless: ZIP to coordinates (kept a day), then Open-Meteo.
    z = http.get("https://api.zippopotam.us/us/" + zipcode, ttl_seconds = 86400)
    if z["status_code"] == 404:
        return None, "BAD ZIP"
    if z["status_code"] != 200 or type(z["json"]) != "dict" or len(z["json"].get("places", [])) == 0:
        return None, "OFFLINE"
    p = z["json"]["places"][0]
    r = http.get("https://api.open-meteo.com/v1/forecast", params = {
        "latitude": p["latitude"], "longitude": p["longitude"],
        "current": "temperature_2m,weather_code,is_day",
        "daily": "temperature_2m_max,temperature_2m_min,precipitation_probability_max",
        "temperature_unit": "fahrenheit", "timezone": "auto", "forecast_days": "1",
    }, ttl_seconds = 600)
    if r["status_code"] != 200 or type(r["json"]) != "dict":
        return None, "OFFLINE"
    now = r["json"].get("current", None) or {}
    day = r["json"].get("daily", None) or {}
    vals = [now.get("temperature_2m", None), now.get("weather_code", None)]
    for k in ["temperature_2m_max", "temperature_2m_min"]:
        vals.append((day.get(k, None) or [None])[0])
    if None in vals:
        return None, "OFFLINE"
    return {"temp": rounded(vals[0]), "code": int(vals[1]), "hi": rounded(vals[2]), "lo": rounded(vals[3]),
            "day": now.get("is_day", 1) == 1,
            "rain": (day.get("precipitation_probability_max", None) or [None])[0],
            "place": str(p.get("place name", zipcode)).upper()}, ""

def weather(c, ctx):
    c.clear()
    zipcode = str(ctx.inputs.get("zip", "")).strip()[:5]
    if len(zipcode) != 5 or not zipcode.isdigit():
        w, err = None, "BAD ZIP"
    else:
        w, err = forecast(zipcode)
    if w == None:
        center(c, "WEATHER", 3, "5x7", "white")
        center(c, err, 13, "6x8", AMBER)
        center(c, "CHECK SETUP" if err == "BAD ZIP" else "RETRYING SOON", 25, "4x5", LABEL)
        return
    code = w["code"]
    if code >= 95:
        ground = ["#0A0418", "#2A1052", "#43206B"]
    elif code >= 51 or code in [45, 48]:
        ground = ["#060C18", "#16283F", "#2A4460"]
    elif not w["day"]:
        ground = ["#02021A", "#120E46", "#34186A"]
    elif code == 3:
        ground = ["#0A1626", "#1E3A58", "#3A5F80"]
    else:
        ground = ["#021B52", "#063C86", "#0B5AA8"]
    sky(c, ground, 24)
    if not w["day"] and code <= 2:
        dots(c, [(2, 3), (8, 12), (60, 4), (55, 14), (47, 2), (62, 20), (4, 21), (30, 1)], "#DDE4FF")
        dots(c, [(58, 9), (6, 7), (34, 23)], "#FFD8F0")
    # rolling ground, white over when it snows
    snow = (code >= 71 and code <= 77) or code in [85, 86]
    lawn = ["#F2F8FF", "#2A3E66"] if snow else (["#1E9A4A", "#0B5A2C"] if w["day"] else ["#0E5240", "#062A26"])
    c.rect(0, 25, 63, 31, fill = lawn[1])
    for x in range(64):
        c.pixel(x, 24 if x % 22 > 5 and x % 22 < 16 else 25, lawn[0])

    temp = w["temp"]
    warm = ["#FFFFFF", "#8FE3FF", "#3FA0FF"]
    if temp >= 85:
        warm = ["#FFF07A", "#FF8A2A", "#FF3D3D"]
    elif temp >= 65:
        warm = ["#FFFFFF", "#FFE36B", "#FFA62A"]
    elif temp >= 45:
        warm = ["#FFFFFF", "#D8FFE0", "#7CF0B0"]
    t = str(temp)
    tw = big_width(t, "M")
    x = max(0, (64 - (16 + 4 + tw + 4)) // 2)      # icon + gap + number + degree ring
    sky_icon(c, code, w["day"], x, 0)
    big(c, t, 1, 14, warm, ["M"], "#000000", x + 20, x + 19 + tw)
    c.rect(x + 21 + tw, 2, x + 23 + tw, 4, outline = warm[0])

    hi = "H" + str(w["hi"])
    row = 18
    c.text(hi, 1, row, font = "4x5", color = "#FFC04D")
    c.text("L" + str(w["lo"]), 1 + c.text_width(hi, "4x5") + 4, row, font = "4x5", color = "#9BE8FF")
    if w["rain"] != None:
        s = str(rounded(w["rain"])) + "%"
        right(c, s, row, "4x5", "white")
        used = 5 + c.text_width(hi + "L" + str(w["lo"]), "4x5")
        if used + c.text_width(s, "4x5") <= 53:      # "H104 L-11" + "100%" leaves no room for the drop
            rows_at(c, ["..D..", ".DDD.", "DDDDD", "DDDDD", ".DDD."], 63 - c.text_width(s, "4x5") - 7, row, {"D": "#6BD8FF"})
    s, f = fit(c, w["place"], ["4x5", "picopixel"], 62)
    center(c, s, 26, f, "white")
