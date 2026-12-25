# DESIGN. A dark Wraeclast exchange board gives each currency its own scrolling
# page: one bold rate, a small orb icon, and a seven-day price line.

LEAGUES_URL = "https://www.pathofexile.com/api/trade2/data/leagues"
EXCHANGE_URL = "https://poe.ninja/poe2/api/economy/exchange/current/overview"
HEADERS = {"User-Agent": "Glance PoE2 Exchange (glance-led.dev)"}

INK = "#F2EAD6"
DIM = "#8D887B"
FAINT = "#45443F"
GOLD = "#D7A84A"
GREEN = "#55D68B"
RED = "#E66A5C"
FLAT = "#A7A18F"

DIVINE_MARK = [
    [0, 0, 1, 1, 1, 0, 0],
    [0, 1, 1, 1, 1, 1, 0],
    [1, 1, 0, 1, 0, 1, 1],
    [1, 1, 1, 1, 1, 1, 1],
    [1, 1, 0, 1, 0, 1, 1],
    [0, 1, 1, 1, 1, 1, 0],
    [0, 0, 1, 1, 1, 0, 0],
]

EXALTED_ORB = """
....KKKK....
..KKGGGGKK..
.KGGYYYYGGK.
KGYYYYYYYYGK
KGYYWWWWYYGK
KGYYWKKWYYGK
KGYYWKKWYYGK
KGYYWWWWYYGK
KGYYYYYYYYGK
.KGGYYYYGGK.
..KKGGGGKK..
....KKKK....
"""
EXALTED_LEGEND = {
    "K": "#181713",
    "G": "#976B28",
    "Y": "#E7B947",
    "W": "#FFF0B5",
}

CHAOS_ORB = """
....KKKK....
..KKPPPPKK..
.KPPVVVVPPK.
KPPVVVVVVPPK
KPVVCCCCVVPK
KPVVCCKKVVPK
KPVVCCKKVVPK
KPVVCCCCVVPK
KPPVVVVVVPPK
.KPPVVVVPPK.
..KKPPPPKK..
....KKKK....
"""
CHAOS_LEGEND = {
    "K": "#17131F",
    "P": "#593A91",
    "V": "#A988DD",
    "C": "#48C9B7",
}


def is_num(value):
    return type(value) == "int" or type(value) == "float"


def decimal_text(value, places):
    negative = value < 0
    scaled = abs(value)
    factor = 1
    for i in range(places):
        factor = factor * 10
    rounded = int(scaled * factor + 0.5)
    whole = str(rounded // factor)
    fraction = str(rounded % factor)
    for i in range(places - len(fraction)):
        fraction = "0" + fraction
    result = whole
    if places > 0:
        result = result + "." + fraction
    return ("-" if negative else "") + result


def rate_text(value):
    if not is_num(value) or value <= 0:
        return "--"
    if value >= 10000:
        return decimal_text(value / 1000.0, 1) + "K"
    if value >= 1000:
        return decimal_text(value / 1000.0, 2) + "K"
    if value >= 100:
        return decimal_text(value, 1)
    if value >= 10:
        return decimal_text(value, 2)
    return decimal_text(value, 3)


def sparkline_data(line):
    sparkline = line.get("sparkline", {}) if type(line) == "dict" else {}
    points = sparkline.get("data", []) if type(sparkline) == "dict" else []
    if type(points) != "list" or len(points) < 2:
        return []
    for point in points:
        if not is_num(point):
            return []
    return points


def inverse_series(points):
    out = []
    for point in points:
        base = 1 + point / 100.0
        if base <= 0:
            return []
        out.append((1 / base - 1) * 100)
    return out


def ratio_series(numerator, denominator):
    if len(numerator) != len(denominator):
        return []
    out = []
    for i in range(len(numerator)):
        top = 1 + numerator[i] / 100.0
        bottom = 1 + denominator[i] / 100.0
        if top <= 0 or bottom <= 0:
            return []
        out.append((top / bottom - 1) * 100)
    return out


def trend_color(change):
    if not is_num(change):
        return FLAT
    if change > 0.05:
        return GREEN
    if change < -0.05:
        return RED
    return FLAT


def request_league():
    response = http.get(
        LEAGUES_URL,
        headers = HEADERS,
        params = {"realm": "poe2"},
        ttl_seconds = 3600,
    )
    if response["status_code"] != 200 or type(response["json"]) != "dict":
        return {"ok": False, "head": "LEAGUE LIST OFFLINE", "sub": "RETRY NEXT UPDATE"}

    leagues = response["json"].get("result", [])
    if type(leagues) != "list":
        return {"ok": False, "head": "LEAGUE LIST ERROR", "sub": "CHECK AGAIN LATER"}

    for league in leagues:
        if type(league) != "dict":
            continue
        name = league.get("id", "")
        if (league.get("realm") == "poe2" and type(name) == "string"
                and name not in ["Standard", "Hardcore"]
                and not name.startswith("HC ")
                and not name.startswith("SSF ")):
            return {"ok": True, "league": name}
    return {"ok": False, "head": "NO CURRENT LEAGUE", "sub": "TRY STANDARD IN SETTINGS"}


def market_data(ctx):
    choice = str(ctx.inputs.get("league", "CURRENT")).strip().upper()
    if choice == "STANDARD":
        league = "Standard"
    elif choice == "CURRENT":
        selected = request_league()
        if not selected["ok"]:
            return selected
        league = selected["league"]
    else:
        return {"ok": False, "head": "UNKNOWN LEAGUE", "sub": "CHOOSE CURRENT OR STANDARD"}

    response = http.get(
        EXCHANGE_URL,
        params = {"league": league, "type": "Currency"},
        ttl_seconds = 300,
    )
    if response["status_code"] != 200 or type(response["json"]) != "dict":
        status = response["status_code"]
        if status == 0:
            return {"ok": False, "head": "MARKET OFFLINE", "sub": "RETRY NEXT UPDATE"}
        return {
            "ok": False,
            "head": "MARKET FEED ERROR",
            "sub": "HTTP " + str(status) + " - RETRY SOON",
        }

    payload = response["json"]
    core = payload.get("core", {})
    rates = core.get("rates", {}) if type(core) == "dict" else {}
    if type(rates) != "dict":
        return {"ok": False, "head": "MARKET DATA ERROR", "sub": "CHECK AGAIN LATER"}

    market_lines = {}
    lines = payload.get("lines", [])
    if type(lines) == "list":
        for line in lines:
            if type(line) != "dict":
                continue
            currency = line.get("id", "")
            if currency in ["exalted", "chaos", "divine"]:
                market_lines[currency] = sparkline_data(line)

    primary = core.get("primary", "") if type(core) == "dict" else ""
    if primary == "divine":
        exalted = rates.get("exalted", None)
        chaos = rates.get("chaos", None)
        exalted_series = inverse_series(market_lines.get("exalted", []))
        chaos_series = inverse_series(market_lines.get("chaos", []))
    elif primary == "exalted":
        divine_per_exalted = rates.get("divine", None)
        chaos_per_exalted = rates.get("chaos", None)
        exalted = 1.0 / divine_per_exalted if is_num(divine_per_exalted) and divine_per_exalted > 0 else None
        chaos = chaos_per_exalted / divine_per_exalted if (
            is_num(chaos_per_exalted) and is_num(divine_per_exalted) and divine_per_exalted > 0
        ) else None
        exalted_series = market_lines.get("divine", [])
        chaos_series = ratio_series(exalted_series, market_lines.get("chaos", []))
    if not is_num(exalted) or exalted <= 0 or not is_num(chaos) or chaos <= 0:
        return {"ok": False, "head": "RATES UNAVAILABLE", "sub": "TRY ANOTHER LEAGUE"}
    return {
        "ok": True,
        "league": league,
        "exalted": exalted,
        "chaos": chaos,
        "exalted_series": exalted_series,
        "chaos_series": chaos_series,
    }


def header(c, league_label):
    c.bitmap(DIVINE_MARK, 6, 0, GOLD)
    c.text("POE2", 16, 1, font = "4x5", color = DIM)
    c.text("EXCHANGE", 39, 1, font = "4x5", color = INK)
    c.text(league_label, 122, 1, font = "4x5", color = DIM, align = "right")


def show_error(c, head, sub):
    c.fill("#080908")
    header(c, "OFFLINE")
    c.hline(6, 7, 116, FAINT)
    c.text_center(head, 17, font = "5x7", color = GOLD)
    c.text_center(sub, 26, font = "4x5", color = DIM)


def market_page(c, ctx, currency):
    data = market_data(ctx)
    if not data["ok"]:
        show_error(c, data["head"], data["sub"])
        return

    c.fill("#080908")
    value_key = currency
    series_key = currency + "_series"
    if currency == "exalted":
        label = "EXALTED / DIVINE"
        art = EXALTED_ORB
        legend = EXALTED_LEGEND
    else:
        label = "CHAOS / DIVINE"
        art = CHAOS_ORB
        legend = CHAOS_LEGEND
    series = data[series_key]
    change = series[len(series) - 1] if len(series) > 0 else None
    league_label = "STANDARD" if data["league"] == "Standard" else "CURRENT"
    header(c, league_label)
    c.hline(6, 7, 116, FAINT)
    c.sprite(art, 8, 9, legend = legend)
    c.text(rate_text(data[value_key]), 26, 8, font = "8x10", color = INK)
    c.text(label, 26, 19, font = "4x5", color = DIM)
    c.text("7D", 8, 25, font = "4x5", color = DIM)
    c.hline(22, 30, 100, FAINT)
    if len(series) > 1:
        c.sparkline(series, 22, 24, 100, 7, color = trend_color(change))
    else:
        c.text("NO 7D DATA", 24, 25, font = "4x5", color = FAINT)


def exalted(c, ctx):
    market_page(c, ctx, "exalted")


def chaos(c, ctx):
    market_page(c, ctx, "chaos")
