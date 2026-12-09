# GameTime by GameTime with Jordan (128x32)
#
# Follow up to 3 teams across the NFL, NBA, NHL and college football.
#   Page 1 GAME:     the most important game right now - live first, then today's,
#                    then the next one. Live: score, clock, down & distance, possession
#                    and a win-probability bar in both team colors. Before the game:
#                    records, rankings, betting line, kickoff time and network.
#   Page 2 MY TEAMS: every team you follow on one screen - live score, tonight's
#                    game, or last result + next game.
#   Page 3 PICKS:    the next game to pick on the gametimewithjordan.com board (any sport)
#                    + Jordan's pick for it; your own teams' game if the site can't be reached.
#
# Data and team colors come live from ESPN's public scoreboard feed.

BASE = "https://site.api.espn.com/apis/site/v2/sports/"

LEAGUE_PATH = {
    "NFL": "football/nfl",
    "NBA": "basketball/nba",
    "NHL": "hockey/nhl",
    "CFB": "football/college-football",
}

# Optional: your own logo files (PNG, transparent, about 16x14), named
# logos/<league>-<abbr>.png in lowercase, listed under assets: in manifest.yaml
# AND here. Teams without a file get a stripe in their team color.
LOGOS = [
    # "logos/nfl-min.png",
]

# ---------------------------------------------------------------- settings

# Dropdown label -> (league, field to match, value)
TEAMS = {
    "Arizona Cardinals (NFL)": ("NFL", "name", "Cardinals"),
    "Atlanta Falcons (NFL)": ("NFL", "name", "Falcons"),
    "Baltimore Ravens (NFL)": ("NFL", "name", "Ravens"),
    "Buffalo Bills (NFL)": ("NFL", "name", "Bills"),
    "Carolina Panthers (NFL)": ("NFL", "name", "Panthers"),
    "Chicago Bears (NFL)": ("NFL", "name", "Bears"),
    "Cincinnati Bengals (NFL)": ("NFL", "name", "Bengals"),
    "Cleveland Browns (NFL)": ("NFL", "name", "Browns"),
    "Dallas Cowboys (NFL)": ("NFL", "name", "Cowboys"),
    "Denver Broncos (NFL)": ("NFL", "name", "Broncos"),
    "Detroit Lions (NFL)": ("NFL", "name", "Lions"),
    "Green Bay Packers (NFL)": ("NFL", "name", "Packers"),
    "Houston Texans (NFL)": ("NFL", "name", "Texans"),
    "Indianapolis Colts (NFL)": ("NFL", "name", "Colts"),
    "Jacksonville Jaguars (NFL)": ("NFL", "name", "Jaguars"),
    "Kansas City Chiefs (NFL)": ("NFL", "name", "Chiefs"),
    "Las Vegas Raiders (NFL)": ("NFL", "name", "Raiders"),
    "Los Angeles Chargers (NFL)": ("NFL", "name", "Chargers"),
    "Los Angeles Rams (NFL)": ("NFL", "name", "Rams"),
    "Miami Dolphins (NFL)": ("NFL", "name", "Dolphins"),
    "Minnesota Vikings (NFL)": ("NFL", "name", "Vikings"),
    "New England Patriots (NFL)": ("NFL", "name", "Patriots"),
    "New Orleans Saints (NFL)": ("NFL", "name", "Saints"),
    "New York Giants (NFL)": ("NFL", "name", "Giants"),
    "New York Jets (NFL)": ("NFL", "name", "Jets"),
    "Philadelphia Eagles (NFL)": ("NFL", "name", "Eagles"),
    "Pittsburgh Steelers (NFL)": ("NFL", "name", "Steelers"),
    "San Francisco 49ers (NFL)": ("NFL", "name", "49ers"),
    "Seattle Seahawks (NFL)": ("NFL", "name", "Seahawks"),
    "Tampa Bay Buccaneers (NFL)": ("NFL", "name", "Buccaneers"),
    "Tennessee Titans (NFL)": ("NFL", "name", "Titans"),
    "Washington Commanders (NFL)": ("NFL", "name", "Commanders"),
    "Atlanta Hawks (NBA)": ("NBA", "name", "Hawks"),
    "Boston Celtics (NBA)": ("NBA", "name", "Celtics"),
    "Brooklyn Nets (NBA)": ("NBA", "name", "Nets"),
    "Charlotte Hornets (NBA)": ("NBA", "name", "Hornets"),
    "Chicago Bulls (NBA)": ("NBA", "name", "Bulls"),
    "Cleveland Cavaliers (NBA)": ("NBA", "name", "Cavaliers"),
    "Dallas Mavericks (NBA)": ("NBA", "name", "Mavericks"),
    "Denver Nuggets (NBA)": ("NBA", "name", "Nuggets"),
    "Detroit Pistons (NBA)": ("NBA", "name", "Pistons"),
    "Golden State Warriors (NBA)": ("NBA", "name", "Warriors"),
    "Houston Rockets (NBA)": ("NBA", "name", "Rockets"),
    "Indiana Pacers (NBA)": ("NBA", "name", "Pacers"),
    "LA Clippers (NBA)": ("NBA", "name", "Clippers"),
    "Los Angeles Lakers (NBA)": ("NBA", "name", "Lakers"),
    "Memphis Grizzlies (NBA)": ("NBA", "name", "Grizzlies"),
    "Miami Heat (NBA)": ("NBA", "name", "Heat"),
    "Milwaukee Bucks (NBA)": ("NBA", "name", "Bucks"),
    "Minnesota Timberwolves (NBA)": ("NBA", "name", "Timberwolves"),
    "New Orleans Pelicans (NBA)": ("NBA", "name", "Pelicans"),
    "New York Knicks (NBA)": ("NBA", "name", "Knicks"),
    "Oklahoma City Thunder (NBA)": ("NBA", "name", "Thunder"),
    "Orlando Magic (NBA)": ("NBA", "name", "Magic"),
    "Philadelphia 76ers (NBA)": ("NBA", "name", "76ers"),
    "Phoenix Suns (NBA)": ("NBA", "name", "Suns"),
    "Portland Trail Blazers (NBA)": ("NBA", "name", "Trail Blazers"),
    "Sacramento Kings (NBA)": ("NBA", "name", "Kings"),
    "San Antonio Spurs (NBA)": ("NBA", "name", "Spurs"),
    "Toronto Raptors (NBA)": ("NBA", "name", "Raptors"),
    "Utah Jazz (NBA)": ("NBA", "name", "Jazz"),
    "Washington Wizards (NBA)": ("NBA", "name", "Wizards"),
    "Anaheim Ducks (NHL)": ("NHL", "name", "Ducks"),
    "Boston Bruins (NHL)": ("NHL", "name", "Bruins"),
    "Buffalo Sabres (NHL)": ("NHL", "name", "Sabres"),
    "Calgary Flames (NHL)": ("NHL", "name", "Flames"),
    "Carolina Hurricanes (NHL)": ("NHL", "name", "Hurricanes"),
    "Chicago Blackhawks (NHL)": ("NHL", "name", "Blackhawks"),
    "Colorado Avalanche (NHL)": ("NHL", "name", "Avalanche"),
    "Columbus Blue Jackets (NHL)": ("NHL", "name", "Blue Jackets"),
    "Dallas Stars (NHL)": ("NHL", "name", "Stars"),
    "Detroit Red Wings (NHL)": ("NHL", "name", "Red Wings"),
    "Edmonton Oilers (NHL)": ("NHL", "name", "Oilers"),
    "Florida Panthers (NHL)": ("NHL", "name", "Panthers"),
    "Los Angeles Kings (NHL)": ("NHL", "name", "Kings"),
    "Minnesota Wild (NHL)": ("NHL", "name", "Wild"),
    "Montreal Canadiens (NHL)": ("NHL", "name", "Canadiens"),
    "Nashville Predators (NHL)": ("NHL", "name", "Predators"),
    "New Jersey Devils (NHL)": ("NHL", "name", "Devils"),
    "New York Islanders (NHL)": ("NHL", "name", "Islanders"),
    "New York Rangers (NHL)": ("NHL", "name", "Rangers"),
    "Ottawa Senators (NHL)": ("NHL", "name", "Senators"),
    "Philadelphia Flyers (NHL)": ("NHL", "name", "Flyers"),
    "Pittsburgh Penguins (NHL)": ("NHL", "name", "Penguins"),
    "San Jose Sharks (NHL)": ("NHL", "name", "Sharks"),
    "Seattle Kraken (NHL)": ("NHL", "name", "Kraken"),
    "St. Louis Blues (NHL)": ("NHL", "name", "Blues"),
    "Tampa Bay Lightning (NHL)": ("NHL", "name", "Lightning"),
    "Toronto Maple Leafs (NHL)": ("NHL", "name", "Maple Leafs"),
    "Utah Mammoth (NHL)": ("NHL", "name", "Mammoth"),
    "Vancouver Canucks (NHL)": ("NHL", "name", "Canucks"),
    "Vegas Golden Knights (NHL)": ("NHL", "name", "Golden Knights"),
    "Washington Capitals (NHL)": ("NHL", "name", "Capitals"),
    "Winnipeg Jets (NHL)": ("NHL", "name", "Jets"),
    "Alabama (CFB)": ("CFB", "location", "Alabama"),
    "Arizona (CFB)": ("CFB", "location", "Arizona"),
    "Arizona State (CFB)": ("CFB", "location", "Arizona State"),
    "Arkansas (CFB)": ("CFB", "location", "Arkansas"),
    "Auburn (CFB)": ("CFB", "location", "Auburn"),
    "BYU (CFB)": ("CFB", "location", "BYU"),
    "Baylor (CFB)": ("CFB", "location", "Baylor"),
    "Boston College (CFB)": ("CFB", "location", "Boston College"),
    "California (CFB)": ("CFB", "location", "California"),
    "Cincinnati (CFB)": ("CFB", "location", "Cincinnati"),
    "Clemson (CFB)": ("CFB", "location", "Clemson"),
    "Colorado (CFB)": ("CFB", "location", "Colorado"),
    "Duke (CFB)": ("CFB", "location", "Duke"),
    "Florida (CFB)": ("CFB", "location", "Florida"),
    "Florida State (CFB)": ("CFB", "location", "Florida State"),
    "Georgia (CFB)": ("CFB", "location", "Georgia"),
    "Georgia Tech (CFB)": ("CFB", "location", "Georgia Tech"),
    "Houston (CFB)": ("CFB", "location", "Houston"),
    "Illinois (CFB)": ("CFB", "location", "Illinois"),
    "Indiana (CFB)": ("CFB", "location", "Indiana"),
    "Iowa (CFB)": ("CFB", "location", "Iowa"),
    "Iowa State (CFB)": ("CFB", "location", "Iowa State"),
    "Kansas (CFB)": ("CFB", "location", "Kansas"),
    "Kansas State (CFB)": ("CFB", "location", "Kansas State"),
    "Kentucky (CFB)": ("CFB", "location", "Kentucky"),
    "LSU (CFB)": ("CFB", "location", "LSU"),
    "Louisville (CFB)": ("CFB", "location", "Louisville"),
    "Maryland (CFB)": ("CFB", "location", "Maryland"),
    "Miami (CFB)": ("CFB", "location", "Miami"),
    "Michigan (CFB)": ("CFB", "location", "Michigan"),
    "Michigan State (CFB)": ("CFB", "location", "Michigan State"),
    "Minnesota (CFB)": ("CFB", "location", "Minnesota"),
    "Mississippi State (CFB)": ("CFB", "location", "Mississippi State"),
    "Missouri (CFB)": ("CFB", "location", "Missouri"),
    "NC State (CFB)": ("CFB", "location", "NC State"),
    "Nebraska (CFB)": ("CFB", "location", "Nebraska"),
    "North Carolina (CFB)": ("CFB", "location", "North Carolina"),
    "Northwestern (CFB)": ("CFB", "location", "Northwestern"),
    "Notre Dame (CFB)": ("CFB", "location", "Notre Dame"),
    "Ohio State (CFB)": ("CFB", "location", "Ohio State"),
    "Oklahoma (CFB)": ("CFB", "location", "Oklahoma"),
    "Oklahoma State (CFB)": ("CFB", "location", "Oklahoma State"),
    "Ole Miss (CFB)": ("CFB", "location", "Ole Miss"),
    "Oregon (CFB)": ("CFB", "location", "Oregon"),
    "Penn State (CFB)": ("CFB", "location", "Penn State"),
    "Pittsburgh (CFB)": ("CFB", "location", "Pittsburgh"),
    "Purdue (CFB)": ("CFB", "location", "Purdue"),
    "Rutgers (CFB)": ("CFB", "location", "Rutgers"),
    "SMU (CFB)": ("CFB", "location", "SMU"),
    "South Carolina (CFB)": ("CFB", "location", "South Carolina"),
    "Stanford (CFB)": ("CFB", "location", "Stanford"),
    "Syracuse (CFB)": ("CFB", "location", "Syracuse"),
    "TCU (CFB)": ("CFB", "location", "TCU"),
    "Tennessee (CFB)": ("CFB", "location", "Tennessee"),
    "Texas (CFB)": ("CFB", "location", "Texas"),
    "Texas A&M (CFB)": ("CFB", "location", "Texas A&M"),
    "Texas Tech (CFB)": ("CFB", "location", "Texas Tech"),
    "UCF (CFB)": ("CFB", "location", "UCF"),
    "UCLA (CFB)": ("CFB", "location", "UCLA"),
    "USC (CFB)": ("CFB", "location", "USC"),
    "Utah (CFB)": ("CFB", "location", "Utah"),
    "Vanderbilt (CFB)": ("CFB", "location", "Vanderbilt"),
    "Virginia (CFB)": ("CFB", "location", "Virginia"),
    "Virginia Tech (CFB)": ("CFB", "location", "Virginia Tech"),
    "Wake Forest (CFB)": ("CFB", "location", "Wake Forest"),
    "Washington (CFB)": ("CFB", "location", "Washington"),
    "West Virginia (CFB)": ("CFB", "location", "West Virginia"),
    "Wisconsin (CFB)": ("CFB", "location", "Wisconsin"),
}


def followed(ctx):
    out = []
    seen = {}
    for key in ["team1", "team2", "team3"]:
        label = ctx.inputs.get(key, "None") or "None"
        if label in TEAMS and label not in seen:
            seen[label] = True
            out.append(TEAMS[label])
    if len(out) == 0:
        out.append(TEAMS["Minnesota Vikings (NFL)"])
    return out

# ---------------------------------------------------------------- helpers

def get_json(url, params, ttl):
    resp = http.get(url, params = params, ttl_seconds = ttl)
    if resp["status_code"] != 200:
        return None
    return resp["json"]


def clean_hex(h):
    h = (h or "").strip().lstrip("#").lower()
    if len(h) != 6:
        return ""
    for ch in h.elems():
        if ch not in "0123456789abcdef":
            return ""
    return h


def brightness(h):
    r = int(h[0:2], 16)
    g = int(h[2:4], 16)
    b = int(h[4:6], 16)
    return (r * 299 + g * 587 + b * 114) // 1000


def team_color(team):
    # A team color that shows up on a black LED panel.
    main = clean_hex(team.get("color"))
    alt = clean_hex(team.get("alternateColor"))
    if main != "" and brightness(main) >= 40:
        return "#" + main
    if alt != "" and brightness(alt) >= 40:
        return "#" + alt
    return "gray"


def to_text(v):
    if v == None:
        return ""
    if type(v) == "dict":
        v = v.get("displayValue")
        if v == None:
            return ""
    if type(v) == "int":
        return str(v)
    if type(v) == "float":
        return str(int(v))
    return str(v)


def to_int(s):
    s = to_text(s)
    if s == "" or not s.isdigit():
        return 0
    return int(s)


# ---------------------------------------------------------------- time
# ctx.now is UTC. Fans pick a US time zone; daylight saving is worked out here
# (2nd Sunday in March to 1st Sunday in November), so nobody has to change it.

ZONES = {
    "Eastern": (-5, True),
    "Central": (-6, True),
    "Mountain": (-7, True),
    "Arizona": (-7, False),
    "Pacific": (-8, True),
    "Alaska": (-9, True),
    "Hawaii": (-10, False),
}

DOW = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]


def zone(ctx):
    name = ctx.inputs.get("tz", "Eastern") or "Eastern"
    return ZONES.get(name, ZONES["Eastern"])


def days_from_civil(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = (yy if yy >= 0 else yy - 399) // 400
    yoe = yy - era * 400
    mm = m + (-3 if m > 2 else 9)
    doy = (153 * mm + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


def civil_from_days(z):
    # day number since 1970-01-01 -> (year, month, day)
    z = z + 719468
    era = (z if z >= 0 else z - 146096) // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + (3 if mp < 10 else -9)
    y = yoe + era * 400 + (1 if m <= 2 else 0)
    return y, m, d


def nth_sunday(y, m, n):
    d0 = days_from_civil(y, m, 1)
    first = d0 + (7 - (d0 + 4) % 7) % 7
    return first + 7 * (n - 1)


def to_local(unix, z):
    # UTC seconds -> local seconds (with daylight saving where it applies)
    std, uses_dst = z
    t = unix + std * 3600
    if uses_dst:
        y, m, d = civil_from_days(t // 86400)
        start = nth_sunday(y, 3, 2) * 86400 + 2 * 3600
        end = nth_sunday(y, 11, 1) * 86400 + 1 * 3600
        if t >= start and t < end:
            t = t + 3600
    return t


def iso_to_unix(d):
    # "2026-12-08T01:15Z" or "2026-12-08T01:15:00Z" -> UTC seconds
    if len(d) < 16:
        return None
    if not (d[0:4].isdigit() and d[5:7].isdigit() and d[8:10].isdigit() and d[11:13].isdigit() and d[14:16].isdigit()):
        return None
    days = days_from_civil(int(d[0:4]), int(d[5:7]), int(d[8:10]))
    return days * 86400 + int(d[11:13]) * 3600 + int(d[14:16]) * 60


def pad2(n):
    return ("0" + str(n)) if n < 10 else str(n)


def game_time(g, z):
    # "5:20P" in the fan's time zone
    if "TBD" in g["detail"].upper():
        return "TBD"
    u = iso_to_unix(g["date"])
    if u == None:
        return ""
    t = to_local(u, z) % 86400
    h = t // 3600
    m = (t % 3600) // 60
    h12 = h % 12
    if h12 == 0:
        h12 = 12
    return str(h12) + ":" + pad2(m) + ("A" if h < 12 else "P")


def game_day(g, z, now):
    # "TODAY", "TMRW", "SUN" (within a week) or "12/14"
    u = iso_to_unix(g["date"])
    if u == None:
        return ""
    gd = to_local(u, z) // 86400
    nd = to_local(now, z) // 86400
    diff = gd - nd
    if diff == 0:
        return "TODAY"
    if diff == 1:
        return "TMRW"
    if diff > 1 and diff < 7:
        return DOW[(gd + 4) % 7]
    y, m, d = civil_from_days(gd)
    return str(m) + "/" + str(d)


# ---------------------------------------------------------------- data

def league_teams(league):
    params = {"limit": "1000"}
    if league == "CFB":
        params["groups"] = "80"
    data = get_json(BASE + LEAGUE_PATH[league] + "/teams", params, 86400)
    if data == None:
        return []
    sports = data.get("sports") or []
    if len(sports) == 0:
        return []
    leagues = sports[0].get("leagues") or []
    if len(leagues) == 0:
        return []
    out = []
    for t in (leagues[0].get("teams") or []):
        tm = t.get("team")
        if tm != None:
            out.append(tm)
    return out


def colors_by_id(league):
    m = {}
    for tm in league_teams(league):
        m[str(tm.get("id"))] = team_color(tm)
    return m


def side(cpt, cmap):
    tm = cpt.get("team") or {}
    tid = str(tm.get("id") or "")
    rank = ((cpt.get("curatedRank") or {}).get("current")) or 99
    record = ""
    for r in (cpt.get("records") or cpt.get("record") or []):
        if type(r) == "dict" and r.get("summary"):
            record = r.get("summary")
            break
    col = cmap.get(tid) or team_color(tm)
    return {
        "id": tid,
        "abbr": (tm.get("abbreviation") or "").upper(),
        "score": to_text(cpt.get("score")),
        "color": col,
        "rank": rank if type(rank) == "int" and rank <= 25 else 0,
        "record": record,
    }


def parse_game(event, cmap):
    comps = event.get("competitions") or []
    if len(comps) == 0:
        return None
    comp = comps[0]
    away = None
    home = None
    for t in (comp.get("competitors") or []):
        if t.get("homeAway") == "home":
            home = t
        else:
            away = t
    if away == None or home == None:
        return None

    status = ((comp.get("status") or event.get("status") or {}).get("type")) or {}

    network = ""
    for b in (comp.get("broadcasts") or []):
        names = b.get("names") or []
        if len(names) > 0 and names[0]:
            network = names[0]
            break
        media = b.get("media") or {}
        if media.get("shortName"):
            network = media.get("shortName")
            break

    odds_line = ""
    over_under = ""
    odds = comp.get("odds") or []
    if len(odds) > 0:
        odds_line = odds[0].get("details") or ""
        if odds[0].get("overUnder") != None:
            over_under = to_text(odds[0].get("overUnder"))
            if type(odds[0].get("overUnder")) == "float":
                over_under = str(odds[0].get("overUnder"))

    sit = comp.get("situation") or {}
    wp = ((sit.get("lastPlay") or {}).get("probability") or {}).get("homeWinPercentage")

    return {
        "date": event.get("date") or "",
        "state": status.get("state") or "pre",
        "detail": status.get("shortDetail") or "",
        "network": network,
        "away": side(away, cmap),
        "home": side(home, cmap),
        "odds": odds_line,
        "ou": over_under,
        "dd": sit.get("shortDownDistanceText") or "",
        "ddlong": sit.get("downDistanceText") or "",
        "poss": str(sit.get("possession") or ""),
        "redzone": sit.get("isRedZone") == True,
        "home_wp": wp,
    }


def involves(g, tid):
    return g != None and (g["away"]["id"] == tid or g["home"]["id"] == tid)


def team_info(entry):
    league = entry[0]
    field = entry[1]
    value = entry[2].lower()
    me = None
    for tm in league_teams(league):
        if (tm.get(field) or "").lower() == value:
            me = tm
            break
    if me == None:
        return None
    tid = str(me.get("id"))
    cmap = colors_by_id(league)

    today = None
    params = {}
    if league == "CFB":
        params = {"groups": "80", "limit": "300"}
    sb = get_json(BASE + LEAGUE_PATH[league] + "/scoreboard", params, 60)
    if sb != None:
        for ev in (sb.get("events") or []):
            g = parse_game(ev, cmap)
            if involves(g, tid):
                today = g
                break

    last = None
    upcoming = None
    sched = get_json(BASE + LEAGUE_PATH[league] + "/teams/" + tid + "/schedule", {}, 1800)
    if sched != None:
        for ev in (sched.get("events") or []):
            g = parse_game(ev, cmap)
            if g == None:
                continue
            if g["state"] == "post":
                last = g
            elif g["state"] == "pre" and upcoming == None:
                upcoming = g

    if upcoming != None and today != None and upcoming["date"] == today["date"]:
        upcoming = None

    return {
        "league": league,
        "id": tid,
        "abbr": (me.get("abbreviation") or "").upper(),
        "name": (me.get("name") or me.get("location") or "").upper(),
        "color": team_color(me),
        "today": today,
        "last": last,
        "next": upcoming,
    }


def all_info(ctx):
    out = []
    for entry in followed(ctx):
        info = team_info(entry)
        if info != None:
            out.append(info)
    return out


def featured(infos):
    # (info, game, is_today) for the game that matters most right now
    best = None
    for state in ["in", "pre", "post"]:
        for info in infos:
            g = info["today"]
            if g != None and g["state"] == state:
                if best == None or (state == "pre" and g["date"] < best[1]["date"]):
                    best = (info, g, True)
        if best != None:
            return best
    for info in infos:
        g = info["next"]
        if g != None and (best == None or g["date"] < best[1]["date"]):
            best = (info, g, False)
    if best != None:
        return best
    for info in infos:
        if info["last"] != None:
            return (info, info["last"], False)
    return None


def result_text(info, g):
    # "W 30-17" from this team's point of view
    if g["away"]["id"] == info["id"]:
        us, them = g["away"], g["home"]
    else:
        us, them = g["home"], g["away"]
    a = to_int(us["score"])
    b = to_int(them["score"])
    letter = "W" if a > b else ("L" if a < b else "T")
    return letter, letter + " " + us["score"] + "-" + them["score"]


def opponent(info, g):
    if g["away"]["id"] == info["id"]:
        return "@ " + g["home"]["abbr"]
    return "VS " + g["away"]["abbr"]

# ---------------------------------------------------------------- drawing

def mark(c, league, abbr, x, y, color):
    # Logo file if you added one, else a team-color stripe. Returns where text starts.
    path = "logos/" + league.lower() + "-" + abbr.lower() + ".png"
    if path in LOGOS:
        c.image(path, x, y - 2, w = 16, h = 14)
        return x + 18
    c.progress_bar(x, y, 3, 9, 100, color = color)
    return x + 6


def bar(c, x, y, w, h, color):
    if w > 0:
        c.progress_bar(x, y, w, h, 100, color = color)


def ink(bg):
    # Black text on bright team colors, white on dark ones
    h = clean_hex(bg)
    if h != "" and brightness(h) > 140:
        return "black"
    return "white"


def no_data(c, msg):
    c.text("GAMETIME", 1, 1, font = "4x5", color = "amber")
    c.text_center(msg, 12, font = "5x7", color = "white")
    c.text_center("GAMETIMEWITHJORDAN.COM", 23, font = "4x5", color = "green")


def game(c, ctx):
    c.clear()
    z = zone(ctx)
    now = ctx.now.unix
    infos = all_info(ctx)
    pick = featured(infos)
    if pick == None:
        no_data(c, "NO GAMES FOUND" if len(infos) > 0 else "NO DATA")
        return
    info, g, is_today = pick
    league = info["league"]
    state = g["state"] if is_today else "pre"

    # Team rows: away on top, home below
    rows = [(g["away"], 2), (g["home"], 15)]
    for s, y in rows:
        tx = mark(c, league, s["abbr"], 0, y, s["color"])
        label = s["abbr"]
        if s["rank"] > 0:
            label = "#" + str(s["rank"]) + " " + label
        c.text(label, tx, y + 1, font = "6x8", color = "white")

    if state == "pre":
        # Records where the scores will go
        for s, y in rows:
            if s["record"] != "":
                c.text(s["record"], 68, y + 2, font = "4x5", color = "gray", align = "right")
    else:
        a = to_int(g["away"]["score"])
        h = to_int(g["home"]["score"])
        a_col = "white"
        h_col = "white"
        if state == "post":
            if a > h:
                h_col = "gray"
            elif h > a:
                a_col = "gray"
        c.text(g["away"]["score"], 66, 3, font = "6x8", color = a_col, align = "right")
        c.text(g["home"]["score"], 66, 16, font = "6x8", color = h_col, align = "right")
        # Possession dot (football)
        if state == "in" and g["poss"] != "":
            if g["poss"] == g["away"]["id"]:
                bar(c, 68, 6, 2, 2, "amber")
            elif g["poss"] == g["home"]["id"]:
                bar(c, 68, 19, 2, 2, "amber")

    # Right column
    lines = []
    if state == "in":
        clock = " ".join([p for p in g["detail"].upper().split(" - ") if p != ""])
        lines.append((clock, "green"))
        if g["dd"] != "":
            lines.append((g["dd"].upper(), "red" if g["redzone"] else "white"))
    elif state == "post":
        lines.append((g["detail"].upper() or "FINAL", "white"))
    elif is_today:
        lines.append(("TODAY " + game_time(g, z), "amber"))
        if g["odds"] != "":
            lines.append((g["odds"].upper(), "white"))
        if g["ou"] != "":
            lines.append(("O/U " + g["ou"], "gray"))
    else:
        lines.append(("NEXT " + game_day(g, z, now), "amber"))
        lines.append((game_time(g, z), "white"))
        if g["odds"] != "":
            lines.append((g["odds"].upper(), "gray"))
    if g["network"] != "":
        lines.append((g["network"].upper(), "amber"))

    has_bar = state == "in" and g["home_wp"] != None
    y = 2
    for text, col in lines[:(3 if has_bar else 4)]:
        c.text_fit(text, 73, y, ["4x5"], color = col, maxw = 55)
        y += 7

    # Live win chance: a bar in both team colors with the numbers written inside
    #   [ HOU 26%        |        PIT 74% WIN ]
    if has_bar:
        hp = int(100 * float(g["home_wp"]) + 0.5)
        hp = max(0, min(100, hp))
        hw = (128 * hp) // 100
        bar(c, 0, 26, 128 - hw, 6, g["away"]["color"])
        bar(c, 128 - hw, 26, hw, 6, g["home"]["color"])
        a_txt = g["away"]["abbr"] + " " + str(100 - hp) + "%"
        h_txt = g["home"]["abbr"] + " " + str(hp) + "%"
        if hp >= 50:
            h_txt = h_txt + " WIN"
        else:
            a_txt = a_txt + " WIN"
        # Each label only shows if it fits inside its own team's color;
        # the leader's label always fits, so it always shows.
        aw = 128 - hw
        if c.text_width(a_txt, "4x5") + 4 <= aw:
            c.text(a_txt, 2, 27, font = "4x5", color = ink(g["away"]["color"]))
        if c.text_width(h_txt, "4x5") + 4 <= hw:
            c.text(h_txt, 126, 27, font = "4x5", color = ink(g["home"]["color"]), align = "right")


def team_line(c, info, y, z, now):
    c.progress_bar(0, y, 2, 7, 100, color = info["color"])
    g = info["today"]
    left = info["abbr"]
    left_col = "white"
    right = ""
    right_col = "gray"
    if g != None and g["state"] == "in":
        letter, txt = result_text(info, g)
        left = info["abbr"] + " " + txt[2:]
        left_col = "green"
        right = " ".join([p for p in g["detail"].upper().split(" - ") if p != ""])
        right_col = "green"
    elif g != None and g["state"] == "pre":
        left = info["abbr"] + " " + opponent(info, g)
        right = game_time(g, z)
        right_col = "amber"
    elif g != None and g["state"] == "post":
        letter, txt = result_text(info, g)
        left = info["abbr"] + " " + txt
        left_col = "green" if letter == "W" else ("red" if letter == "L" else "white")
        right = "FINAL"
    else:
        if info["last"] != None:
            letter, txt = result_text(info, info["last"])
            left = info["abbr"] + " " + txt
            left_col = "green" if letter == "W" else ("red" if letter == "L" else "white")
        if info["next"] != None:
            right = "NXT " + game_day(info["next"], z, now)
    c.text(left, 4, y, font = "5x7", color = left_col)
    if right != "":
        c.text(right, 127, y + 1, font = "4x5", color = right_col, align = "right")


def my_teams(c, ctx):
    c.clear()
    z = zone(ctx)
    now = ctx.now.unix
    infos = all_info(ctx)
    if len(infos) == 0:
        no_data(c, "NO DATA")
        return
    if len(infos) > 1:
        y = 2
        for info in infos[:3]:
            team_line(c, info, y, z, now)
            y += 10
        return

    # Just one team: name, last result, next game
    info = infos[0]
    c.progress_bar(0, 1, 3, 7, 100, color = info["color"])
    c.text(info["name"], 5, 1, font = "5x7", color = "white")
    c.text(info["league"], 127, 2, font = "4x5", color = "gray", align = "right")
    g = info["today"]
    if g != None:
        team_line(c, info, 12, z, now)
    elif info["last"] != None:
        letter, txt = result_text(info, info["last"])
        col = "green" if letter == "W" else ("red" if letter == "L" else "white")
        c.text("LAST " + txt + " " + opponent(info, info["last"]), 1, 13, font = "4x5", color = col)
    if info["next"] != None:
        n = info["next"]
        when = game_day(n, z, now) + " " + game_time(n, z)
        c.text("NEXT " + when + " " + opponent(info, n), 1, 23, font = "4x5", color = "amber")


SITE_NEXT = "https://gametimewithjordan.com/api/glance"


def site_next():
    # The next game fans can pick on the gametimewithjordan.com board (any sport, soonest kickoff)
    # plus Jordan's pick for it. None when the site can't be reached.
    data = get_json(SITE_NEXT, {}, 120)
    if data == None or type(data) != "dict":
        return None
    g = data.get("game")
    if g == None or type(g) != "dict":
        return None
    away = g.get("away") or {}
    home = g.get("home") or {}
    if not away.get("abbr") or not home.get("abbr"):
        return None
    return {
        "league": (g.get("league") or "").upper(),
        "date": g.get("date") or "",
        "detail": "",
        "jordan": (g.get("jordan") or "").upper(),
        "away": {"abbr": away.get("abbr").upper(), "color": team_color({"color": away.get("color")})},
        "home": {"abbr": home.get("abbr").upper(), "color": team_color({"color": home.get("color")})},
    }


def matchup_row(c, league, g):
    # [stripe] AWAY  @  HOME [stripe]
    ax = mark(c, league, g["away"]["abbr"], 17, 2, g["away"]["color"])
    c.text(g["away"]["abbr"], ax, 3, font = "6x8", color = "white")
    c.text("@", 64, 4, font = "5x7", color = "gray", align = "center")
    home_logo = "logos/" + league.lower() + "-" + g["home"]["abbr"].lower() + ".png"
    if home_logo in LOGOS:
        c.image(home_logo, 98, 0, w = 16, h = 14)
        c.text(g["home"]["abbr"], 96, 3, font = "6x8", color = "white", align = "right")
    else:
        c.progress_bar(111, 2, 3, 9, 100, color = g["home"]["color"])
        c.text(g["home"]["abbr"], 108, 3, font = "6x8", color = "white", align = "right")


def picks(c, ctx):
    c.clear()
    z = zone(ctx)
    now = ctx.now.unix

    # 1) The next game to pick on the site's board - not just your teams
    nxt = site_next()
    if nxt != None:
        c.text(nxt["league"], 1, 1, font = "4x5", color = "amber")
        matchup_row(c, nxt["league"], nxt)
        when = game_day(nxt, z, now) + " " + game_time(nxt, z)
        if nxt["jordan"] != "":
            c.text_center(when + " JORDAN: " + nxt["jordan"], 15, font = "4x5", color = "white")
        else:
            c.text_center(when + " - PICK IT", 15, font = "4x5", color = "white")
        c.text_center("GAMETIMEWITHJORDAN.COM", 24, font = "4x5", color = "green")
        return

    # 2) Site unreachable: fall back to your own teams' featured game
    infos = all_info(ctx)
    pick = featured(infos)
    if pick == None:
        c.text_center("WHO YOU GOT?", 2, font = "6x8", color = "amber")
        c.text_center("MAKE YOUR PICKS AT", 13, font = "4x5", color = "white")
        c.text_center("GAMETIMEWITHJORDAN.COM", 22, font = "4x5", color = "green")
        return
    info, g, is_today = pick
    matchup_row(c, info["league"], g)

    if is_today and g["state"] == "post":
        msg = "HOW DID YOUR PICK DO?"
    elif is_today and g["state"] == "in":
        msg = "LIVE NOW - WHO YOU GOT?"
    elif is_today:
        msg = "TONIGHT - WHO YOU GOT?"
    else:
        msg = "NEXT UP " + game_day(g, z, now) + " - PICK IT"
    c.text_center(msg, 15, font = "4x5", color = "white")
    c.text_center("GAMETIMEWITHJORDAN.COM", 24, font = "4x5", color = "green")
