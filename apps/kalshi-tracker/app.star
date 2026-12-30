API = "https://api.elections.kalshi.com/trade-api/v2/markets"

# Hours from UTC, used to decide what "today" is. -6 = Central standard time.
UTC_OFFSET = -6

# (Kalshi series, label on the panel, months in season, choice in manifest.yaml)
LEAGUES = [
    ("KXNFLGAME", "NFL", [1, 2, 8, 9, 10, 11, 12], "NFL"),
    ("KXNBAGAME", "NBA", [1, 2, 3, 4, 5, 6, 10, 11, 12], "NBA"),
    ("KXMLBGAME", "MLB", [3, 4, 5, 6, 7, 8, 9, 10, 11], "MLB"),
    ("KXNCAAFGAME", "CFB", [1, 8, 9, 10, 11, 12], "College football"),
    ("KXNCAAMBGAME", "CBB", [1, 2, 3, 4, 11, 12], "Mens college basketball"),
    ("KXNCAAWBGAME", "WCBB", [1, 2, 3, 4, 11, 12], "Womens college basketball"),
    ("KXNCAABBGAME", "CBASE", [2, 3, 4, 5, 6], "College baseball"),
]

ALL_SPORTS = "All sports"

MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

WEEKDAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]

# Team colors are brightened where needed so they show up on LEDs.
# Each entry is (main color, accent color).
NFL = {
    "ARI": ("#B0063A", "#FFFFFF"), "ATL": ("#E31837", "#A5ACAF"), "BAL": ("#5B3FD0", "#D0A020"),
    "BUF": ("#1D5BD6", "#E01030"), "CAR": ("#0095E0", "#BFC0BF"), "CHI": ("#E8611A", "#2A4A8A"),
    "CIN": ("#FB4F14", "#FFFFFF"), "CLE": ("#FF5A10", "#8A4A20"), "DAL": ("#2A5ACB", "#B0B7BC"),
    "DEN": ("#FB4F14", "#2450A0"), "DET": ("#0090E0", "#B0B7BC"), "GB": ("#2E8B57", "#FFB612"),
    "HOU": ("#C8102E", "#2A4A8A"), "IND": ("#1F60D0", "#FFFFFF"), "JAC": ("#00A5B5", "#D7A22A"),
    "JAX": ("#00A5B5", "#D7A22A"), "KC": ("#E31837", "#FFB81C"), "LV": ("#C4C8CB", "#808080"),
    "LAC": ("#0090E0", "#FFC20E"), "LA": ("#2060E0", "#FFD100"), "LAR": ("#2060E0", "#FFD100"),
    "MIA": ("#00B0B8", "#FC4C02"), "MIN": ("#7B3FC0", "#FFC62F"), "NE": ("#C60C30", "#2A4A9A"),
    "NO": ("#D3BC8D", "#FFFFFF"), "NYG": ("#1F55D0", "#C8102E"), "NYJ": ("#1E9A60", "#FFFFFF"),
    "PHI": ("#00897B", "#A5ACAF"), "PIT": ("#FFB612", "#C0C0C0"), "SF": ("#C8102E", "#B3995D"),
    "SEA": ("#69BE28", "#2A5AA0"), "TB": ("#D50A0A", "#FF7900"), "TEN": ("#4B92DB", "#C8102E"),
    "WAS": ("#A0253C", "#FFB612"), "WSH": ("#A0253C", "#FFB612"),
}

NBA = {
    "ATL": ("#E03A3E", "#C1D32F"), "BOS": ("#009A50", "#BA9653"), "BKN": ("#FFFFFF", "#808080"),
    "CHA": ("#00A0B0", "#5A3FA0"), "CHI": ("#CE1141", "#FFFFFF"), "CLE": ("#A0204A", "#FDBB30"),
    "DAL": ("#0070D0", "#B8C4CA"), "DEN": ("#FEC524", "#2A5AA0"), "DET": ("#E0183C", "#2060D0"),
    "GSW": ("#FFC72C", "#2060D0"), "HOU": ("#E0143C", "#C4CED4"), "IND": ("#FDBB30", "#2A4A9A"),
    "LAC": ("#E0183C", "#2060D0"), "LAL": ("#FDB927", "#6A3AB0"), "MEM": ("#7090D0", "#F5B112"),
    "MIA": ("#D01048", "#F9A01B"), "MIL": ("#1E9A50", "#EEE1C6"), "MIN": ("#30A0E0", "#78BE20"),
    "NOP": ("#C8A060", "#C8102E"), "NYK": ("#F58426", "#2070D0"), "OKC": ("#0090E0", "#EF3B24"),
    "ORL": ("#0080E0", "#C4CED4"), "PHI": ("#2070E0", "#ED174C"), "PHX": ("#E56020", "#5A3FA0"),
    "POR": ("#E03A3E", "#FFFFFF"), "SAC": ("#7A4AC0", "#A0A8B0"), "SAS": ("#C4CED4", "#707070"),
    "TOR": ("#CE1141", "#A1A1A4"), "UTA": ("#7A50D0", "#FFC72C"), "WAS": ("#E31837", "#2A5AA0"),
}

MLB = {
    "ARI": ("#B5203C", "#30CED8"), "AZ": ("#B5203C", "#30CED8"), "ATH": ("#1E9A50", "#EFB21E"),
    "ATL": ("#CE1141", "#2A4A9A"), "BAL": ("#DF4601", "#FFFFFF"), "BOS": ("#BD3039", "#2A4A8A"),
    "CHC": ("#1F60D0", "#CC3433"), "CWS": ("#C4CED4", "#808080"), "CIN": ("#E0102A", "#FFFFFF"),
    "CLE": ("#E31937", "#2A4A8A"), "COL": ("#7A4AC0", "#C4CED4"), "DET": ("#2A60B0", "#FA4616"),
    "HOU": ("#EB6E1F", "#2A4A8A"), "KC": ("#1F70D0", "#BD9B60"), "LAA": ("#D0103A", "#C4CED4"),
    "LAD": ("#1A70D0", "#FFFFFF"), "MIA": ("#00A3E0", "#EF3340"), "MIL": ("#FFC52F", "#2A4A8A"),
    "MIN": ("#D31145", "#2A4A8A"), "NYM": ("#FF5910", "#2060D0"), "NYY": ("#3A6AD0", "#FFFFFF"),
    "PHI": ("#E81828", "#2A50A0"), "PIT": ("#FDB827", "#808080"), "SD": ("#C89030", "#8A5A30"),
    "SF": ("#FD5A1E", "#EFD19F"), "SEA": ("#009090", "#C4CED4"), "STL": ("#C41E3A", "#FEDB00"),
    "TB": ("#8FBCE6", "#F5D130"), "TEX": ("#2060D0", "#C0111F"), "TOR": ("#1F70D0", "#FFFFFF"),
    "WSH": ("#C8102E", "#2A4A8A"), "WAS": ("#C8102E", "#2A4A8A"),
}

PRO = {"NFL": NFL, "NBA": NBA, "MLB": MLB}

# College colors, looked up by school name. "STATE" is written as "ST".
CRIMSON = "#B01840"
RED = "#E0102A"
ORANGE = "#FF6A10"
GOLD = "#FFC82E"
ROYAL = "#2060E0"
NAVY = "#3A5AB0"
SKY = "#70B8F0"
GREEN = "#1E9A50"
PURPLE = "#7A40C0"
MAROON = "#A02848"
WHITE = "#FFFFFF"
SILVER = "#B0B7BC"

COLLEGE = {
    "ALABAMA": (CRIMSON, WHITE), "ARIZONA": (RED, NAVY), "ARIZONA ST": (MAROON, GOLD),
    "ARKANSAS": (CRIMSON, WHITE), "ARMY": (GOLD, SILVER), "AUBURN": (ORANGE, NAVY),
    "BAYLOR": (GREEN, GOLD), "BOISE ST": (ROYAL, ORANGE), "BOSTON COLLEGE": (MAROON, GOLD),
    "BUTLER": (NAVY, WHITE), "BYU": (ROYAL, WHITE), "CALIFORNIA": (NAVY, GOLD),
    "CINCINNATI": (RED, WHITE), "CLEMSON": (ORANGE, PURPLE), "COLORADO": (GOLD, SILVER),
    "CONNECTICUT": (NAVY, WHITE), "UCONN": (NAVY, WHITE), "CREIGHTON": (ROYAL, WHITE),
    "DAYTON": (RED, NAVY), "DEPAUL": (ROYAL, RED), "DUKE": (ROYAL, WHITE),
    "FLORIDA": (ROYAL, ORANGE), "FLORIDA ST": (MAROON, GOLD), "GEORGETOWN": (NAVY, SILVER),
    "GEORGIA": (RED, SILVER), "GEORGIA TECH": (GOLD, NAVY), "GONZAGA": (NAVY, RED),
    "HOUSTON": (RED, WHITE), "ILLINOIS": (ORANGE, NAVY), "INDIANA": (CRIMSON, WHITE),
    "IOWA": (GOLD, SILVER), "IOWA ST": (CRIMSON, GOLD), "KANSAS": (ROYAL, RED),
    "KANSAS ST": (PURPLE, SILVER), "KENTUCKY": (ROYAL, WHITE), "LOUISVILLE": (RED, WHITE),
    "LSU": (PURPLE, GOLD), "MARQUETTE": (NAVY, GOLD), "MARYLAND": (RED, GOLD),
    "MEMPHIS": (ROYAL, SILVER), "MIAMI (FL)": (ORANGE, GREEN), "MIAMI": (ORANGE, GREEN),
    "MICHIGAN": (GOLD, NAVY), "MICHIGAN ST": (GREEN, WHITE), "MINNESOTA": (MAROON, GOLD),
    "MISSISSIPPI": (RED, NAVY), "OLE MISS": (RED, NAVY), "MISSISSIPPI ST": (MAROON, WHITE),
    "MISSOURI": (GOLD, SILVER), "NAVY": (NAVY, GOLD), "NEBRASKA": (RED, WHITE),
    "NORTH CAROLINA": (SKY, WHITE), "NC ST": (RED, WHITE), "NORTHWESTERN": (PURPLE, WHITE),
    "NOTRE DAME": (GOLD, NAVY), "OHIO ST": (RED, SILVER), "OKLAHOMA": (CRIMSON, WHITE),
    "OKLAHOMA ST": (ORANGE, WHITE), "OREGON": (GREEN, GOLD), "OREGON ST": (ORANGE, WHITE),
    "PENN ST": (NAVY, WHITE), "PITTSBURGH": (ROYAL, GOLD), "PURDUE": (GOLD, SILVER),
    "PROVIDENCE": (SILVER, WHITE), "RUTGERS": (RED, WHITE), "SAN DIEGO ST": (RED, SILVER),
    "SETON HALL": (ROYAL, WHITE), "SMU": (RED, ROYAL), "SOUTH CAROLINA": (MAROON, WHITE),
    "ST JOHN'S": (RED, WHITE), "STANFORD": (CRIMSON, WHITE), "SYRACUSE": (ORANGE, NAVY),
    "TCU": (PURPLE, WHITE), "TENNESSEE": (ORANGE, WHITE), "TEXAS": ("#C86000", WHITE),
    "TEXAS A&M": (MAROON, WHITE), "TEXAS TECH": (RED, SILVER), "TULANE": (GREEN, SKY),
    "UCF": (GOLD, SILVER), "UCLA": (SKY, GOLD), "UNLV": (RED, SILVER),
    "USC": (CRIMSON, GOLD), "UTAH": (RED, WHITE), "VANDERBILT": (GOLD, SILVER),
    "VILLANOVA": (NAVY, SKY), "VIRGINIA": (ORANGE, NAVY), "VIRGINIA TECH": (MAROON, ORANGE),
    "WAKE FOREST": (GOLD, SILVER), "WASHINGTON": (PURPLE, GOLD), "WASHINGTON ST": (CRIMSON, SILVER),
    "WEST VIRGINIA": (GOLD, NAVY), "WISCONSIN": (RED, WHITE), "XAVIER": (NAVY, SILVER),
}

def today_code(ctx):
    # Builds Kalshi's date code, for example 26DEC27
    z = (ctx.now.unix + UTC_OFFSET * 3600) // 86400 + 719468
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    y = yoe + era * 400 + (1 if m <= 2 else 0)
    return fmt.pad(y % 100) + MONTHS[m - 1] + fmt.pad(d), m

def day_number(code):
    # Days since 1970 for a Kalshi date code like 26DEC27, or -1 if it is not one
    if len(code) != 7 or not (code[:2] + code[5:]).isdigit() or code[2:5] not in MONTHS:
        return -1
    m = MONTHS.index(code[2:5]) + 1
    y = 2000 + int(code[:2]) - (1 if m <= 2 else 0)
    doy = (153 * (m - 3 if m > 2 else m + 9) + 2) // 5 + int(code[5:]) - 1
    return y * 365 + y // 4 - y // 100 + y // 400 + doy - 719468

def day_label(code, today):
    # "SAT" within the next 6 days, "JAN 11" after that
    day = day_number(code)
    if day - today < 7:
        return WEEKDAYS[(day + 4) % 7]
    return code[2:5] + " " + str(int(code[5:]))

def num(market, key):
    v = market.get(key)
    return float(v) if v else 0.0

def price(market):
    bid = num(market, "yes_bid_dollars")
    ask = num(market, "yes_ask_dollars")
    if bid > 0 and ask > 0 and ask - bid < 0.2:
        return (bid + ask) / 2
    return num(market, "last_price_dollars")

def fetch(series, cursor):
    params = {"series_ticker": series, "status": "open", "limit": "200"}
    if cursor:
        params["cursor"] = cursor
    return http.get(API, params = params, ttl_seconds = 300)

def add_markets(games, data, label, today):
    for m in data.get("markets") or []:
        event = m.get("event_ticker", "")
        parts = event.split("-")
        if len(parts) < 2:
            continue
        code = parts[1][:7]
        day = day_number(code)
        if day < today:
            continue
        if event not in games:
            games[event] = {
                "league": label,
                "day": day,
                "when": "" if day == today else day_label(code, today),
                "volume": 0.0,
                "teams": [],
            }
        games[event]["volume"] += num(m, "volume_fp")
        games[event]["teams"].append({
            "code": m.get("ticker", "").split("-")[-1],
            "name": m.get("yes_sub_title", ""),
            "price": price(m),
        })

def top_games(ctx):
    code, month = today_code(ctx)
    today = day_number(code)
    pick = ctx.inputs.get("league", ALL_SPORTS)
    # Ignore leftover or unknown menu values
    if pick not in [choice for _, _, _, choice in LEAGUES]:
        pick = ALL_SPORTS
    error = "OFF SEASON"
    games = {}
    more = []
    used = 0
    ok = False
    for series, label, months, choice in LEAGUES:
        if month not in months or (pick != ALL_SPORTS and pick != choice):
            continue
        resp = fetch(series, "")
        used += 1
        if resp["status_code"] != 200 or resp["json"] == None:
            # Stop here: failed requests are not cached and use up the limit
            error = "ERROR " + str(resp["status_code"])
            break
        ok = True
        add_markets(games, resp["json"], label, today)
        if resp["json"].get("cursor"):
            more.append((series, label, resp["json"]["cursor"]))

    # Glance allows 8 requests per render. All 5 screens share these requests.
    for _ in range(8):
        if error.startswith("ERROR") or not more or used >= 8:
            break
        series, label, cursor = more.pop(0)
        resp = fetch(series, cursor)
        used += 1
        if resp["status_code"] != 200 or resp["json"] == None:
            continue
        add_markets(games, resp["json"], label, today)
        if resp["json"].get("cursor"):
            more.append((series, label, resp["json"]["cursor"]))

    full = [g for g in games.values() if len(g["teams"]) == 2]

    # Today's games first, then the soonest days, most traded first within a day
    return sorted(full, key = lambda g: (g["day"], -g["volume"]))[:5], "" if ok else error

def team_colors(league, team, fallback):
    if league in PRO:
        return PRO[league].get(team["code"], (fallback, WHITE))
    name = team["name"].upper().replace(".", "").replace("STATE", "ST").strip()
    return COLLEGE.get(name, (fallback, WHITE))

# Layout for 128x32. Everything stays 6px clear of the left and right edges so
# the app does not run into its neighbors on a scrolling panel.
LEFT = 6
RIGHT = 121
CHIP_W = 30    # fits a 5-letter team code at 5x7
BAR_X = 40
BAR_W = 50     # ends at x 89, clear of "100%" at 6x8
ROWS = [9, 21]  # top of each 10px team row
KALSHI = "#00D090"
DIM = "#8A94A8"
TRACK = "#20242C"

def ink(fill):
    # Black text on bright team colors, white on dark ones
    r, g, b = [int(fill[i:i + 2], 16) for i in (1, 3, 5)]
    return "black" if (r * 299 + g * 587 + b * 114) // 1000 > 120 else "white"

def draw_header(c, right_text):
    c.text("KALSHI", LEFT, 1, font = "4x5", color = KALSHI)
    c.text(right_text, RIGHT + 1, 1, font = "4x5", color = DIM, align = "right")

def draw_team(c, y, team, fill, pct, leads):
    c.rect(LEFT, y, LEFT + CHIP_W - 1, y + 9, fill = fill)
    code = team["code"].upper()[:5]
    c.text(code, LEFT + CHIP_W // 2, y + 2, font = "5x7", color = ink(fill), align = "center")

    c.rect(BAR_X, y + 2, BAR_X + BAR_W - 1, y + 7, fill = TRACK)
    if pct > 0:
        c.rect(BAR_X, y + 2, BAR_X + max(1, BAR_W * pct // 100) - 1, y + 7, fill = fill)

    text = str(pct) + "%" if pct >= 0 else "--"
    c.text(text, RIGHT + 1, y + 1, font = "6x8", color = "white" if leads else DIM, align = "right")

def draw_game(c, ctx, rank):
    c.clear()
    games, error = top_games(ctx)
    if rank >= len(games):
        draw_header(c, "TOP 5")
        if error.startswith("ERROR"):
            title, note = "NO DATA", "TRYING AGAIN SOON"
        elif error:
            title, note = "OFF SEASON", "PICK ANOTHER SPORT"
        elif games:
            title, note = "NO GAME #" + str(rank + 1), "ONLY " + str(len(games)) + " COMING UP"
        else:
            one_sport = ctx.inputs.get("league", ALL_SPORTS) != ALL_SPORTS
            title, note = "NO GAMES SOON", "PICK ANOTHER SPORT" if one_sport else "CHECK BACK LATER"
        c.text(title, c.width // 2, 11, font = "6x8", color = "white", align = "center")
        c.text(note, c.width // 2, 23, font = "4x5", color = DIM, align = "center")
        return

    game = games[rank]
    league = game["league"]
    a, b = game["teams"][0], game["teams"][1]

    # -1 means there is no price yet
    total = a["price"] + b["price"]
    a_pct = int(a["price"] * 100 / total + 0.5) if total > 0 else -1
    b_pct = 100 - a_pct if total > 0 else -1

    # Today's games show their rank, later ones show the day
    draw_header(c, league + " " + (game["when"] or "#" + str(rank + 1)))
    draw_team(c, ROWS[0], a, team_colors(league, a, SKY)[0], a_pct, a_pct >= b_pct)
    draw_team(c, ROWS[1], b, team_colors(league, b, GOLD)[0], b_pct, b_pct >= a_pct)

def game1(c, ctx):
    draw_game(c, ctx, 0)

def game2(c, ctx):
    draw_game(c, ctx, 1)

def game3(c, ctx):
    draw_game(c, ctx, 2)

def game4(c, ctx):
    draw_game(c, ctx, 3)

def game5(c, ctx):
    draw_game(c, ctx, 4)
