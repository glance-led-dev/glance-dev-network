# MLB Playoff Picture (192x32)
#
# The pages follow MLB's own season calendar:
#
#   page    opening day     to April 30   from May 1        postseason
#   intro   my team, or a title card, all year
#   al1     first game      AL East       AL field          AL Wild Card Series
#   al2     today's games   AL Central    AL first round    AL Division Series
#   al3     today's games   AL West       AL wild card race AL Championship Series
#   nl1     AL last year    NL East       NL field          NL Wild Card Series
#   nl2     NL last year    NL Central    NL first round    NL Division Series
#   nl3     champions       NL West       NL wild card race NL Championship Series
#   final   key dates       both fields   division races    World Series
#
# Until a round's teams are known, its page shows who can still get there.
# The bracket stays up all winter, until the next opening day.
#
# Magic numbers come from raw wins/losses (the API's own fields lag) and are
# shifted by one when the head-to-head tiebreaker is already decided.
#
# Data from MLB's own public Stats API (statsapi.mlb.com) - no key required.
#
# Each team is a tile in its color carrying its seed, with the nickname in
# white beside it. Each page has a border in its league color.

TEAM_COLORS = {
    108: ["#BA0021"],  # LAA (Red)
    109: ["#A71930"],  # AZ (Sedona Red)
    110: ["#DF4601"],  # BAL (Orange)
    111: ["#BD3039"],  # BOS (Red)
    112: ["#0E3386"],  # CHC (Cubs Blue)
    113: ["#C6011F"],  # CIN (Red)
    114: ["#E31937"],  # CLE (Red)
    115: ["#333366", "#C4CED4"],  # COL (purple, silver)
    116: ["#FA4616"],  # DET (Orange)
    117: ["#F4911E"],  # HOU (Orange)
    118: ["#004687"],  # KC (Royal Blue)
    119: ["#005A9C"],  # LAD (Dodger Blue)
    120: ["#AB0003"],  # WSH (Red)
    121: ["#FF5910"],  # NYM (Orange)
    133: ["#EFB21E"],  # ATH (Gold)
    134: ["#FDB827"],  # PIT (Gold)
    135: ["#FFC425"],  # SD (Gold)
    136: ["#005C5C"],  # SEA (Northwest Green)
    137: ["#FD5A1E"],  # SF (Orange)
    138: ["#C41E3A"],  # STL (Cardinal Red)
    139: ["#8FBCE6"],  # TB (Columbia Blue)
    140: ["#003278"],  # TEX (Blue)
    141: ["#134A8E"],  # TOR (Blue)
    142: ["#D31145"],  # MIN (Scarlet Red)
    143: ["#E81828"],  # PHI (Red)
    144: ["#CE1141"],  # ATL (Scarlet)
    145: ["#27251F"],  # CWS
    146: ["#00A3E0"],  # MIA (Miami Blue)
    147: ["#0C2340"],  # NYY (Navy)
    158: ["#12284B"],  # MIL (Navy Blue)
}

AL_ID = 103
NL_ID = 104

# division id -> [league, short label], in conventional East/Central/West order
DIVISIONS = [
    [201, "AL", "E"],
    [202, "AL", "C"],
    [200, "AL", "W"],
    [204, "NL", "E"],
    [205, "NL", "C"],
    [203, "NL", "W"],
]

SEASON_GAMES = 162
WC_SPOTS = 3

# ---------- palette & grid ----------

INK = "#F4F7FF"     # names, live numbers
DIM = "#6E7A94"     # labels, meta
STRUCT = "#282828"  # dividers
AMBER = "#E8B04A"   # attention: a tiebreaker, a series winner
GREEN = "#3FCF6E"   # magic numbers, clinched
RED = "#E5484D"     # tragic numbers, eliminated
LIVE = GREEN
NETWORK = "#B79CFF"  # TV network
LEADING = "#5FC8FF"  # series wins of the team ahead in a series still going
LEAGUE = {"AL": "#D22D3A", "NL": "#2A66D9"}

PAD = 6             # scroll safe zone, both edges
TILE_W = 9
TILE_H = 9
NAME_GAP = 2
NAME_W = 44         # GUARDIANS at 4x7
ROW_Y = [10, 21]    # two 9px rows under the 7px chip row
SMALL_Y = [8, 16, 24]  # three 7px rows, 1px apart

# One font per page for names: 5x7 when every name fits, else 4x7, then clip.
NAME_FONTS = ["5x7", "4x7"]

# Original pixel-art baseball for the intro card.
BALL = [
    ".....ssssss.....",
    "...sswwwwwwss...",
    "..srwwwwwwwwrs..",
    ".swrwwwwwwwwrws.",
    ".swwrwwwwwwrwws.",
    "swwwrwwwwwwrwwws",
    "swwwrwwwwwwrwwws",
    "swwwrwwwwwwrwwws",
    "swwwrwwwwwwrwwws",
    "swwwrwwwwwwrwwws",
    "swwwrwwwwwwrwwws",
    ".swwrwwwwwwrwws.",
    ".swrwwwwwwwwrws.",
    "..srwwwwwwwwrs..",
    "...sswwwwwwss...",
    ".....ssssss.....",
]
BALL_LEGEND = {"s": "#8C95A8", "w": INK, "r": "#E03A3E"}
BALL_W = 16

# ---------- color helpers ----------

HEX = "0123456789ABCDEF"

def brightness(hex_color):
    r = int(hex_color[1:3], 16)
    g = int(hex_color[3:5], 16)
    b = int(hex_color[5:7], 16)
    return (r * 299 + g * 587 + b * 114) // 1000

def lighten(hex_color, pct):
    out = "#"
    for i in [1, 3, 5]:
        v = int(hex_color[i:i + 2], 16)
        v = v + (255 - v) * pct // 100
        out += HEX[v // 16] + HEX[v % 16]
    return out

def team_color(team_id):
    # Darkest of the team's colors - COL's silver would wash the tile out.
    colors = TEAM_COLORS.get(team_id, ["#3A3F4B"])
    best = colors[0]
    for col in colors:
        if brightness(col) < brightness(best):
            best = col
    return best

def ink_on(fill):
    return "black" if brightness(fill) > 150 else "white"

# ---------- dates (ET game day) ----------
# ctx.now is UTC. Night games run past midnight UTC, so the game day is taken
# at a fixed UTC-5; displayed clock times use UTC-4 (Daylight Time) until the
# clocks change in November.

ET_QUERY_OFFSET_SECONDS = 5 * 3600
ET_DISPLAY_OFFSET_SECONDS = 4 * 3600
DAY_NAMES = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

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
    if m <= 2:
        y = y + 1
    return y, m, d

def days_from_civil(y, m, d):
    y = y - 1 if m <= 2 else y
    era = (y if y >= 0 else y - 399) // 400
    yoe = y - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def pad2(n):
    return str(n) if n >= 10 else "0" + str(n)

def date_str(y, m, d):
    return str(y) + "-" + pad2(m) + "-" + pad2(d)

def today_str(ctx):
    shifted = ctx.now.unix - ET_QUERY_OFFSET_SECONDS
    return date_str(*civil_from_days(shifted // 86400))

def iso_unix(iso):
    # "2026-10-03T22:30:00Z" - fixed width, safe to slice.
    days = days_from_civil(int(iso[0:4]), int(iso[5:7]), int(iso[8:10]))
    return days * 86400 + int(iso[11:13]) * 3600 + int(iso[14:16]) * 60

def et_parts(iso):
    # [game-day date string, weekday name, "8:08P"] in ET
    t = iso_unix(iso) - ET_DISPLAY_OFFSET_SECONDS
    if iso[5:7] in ("11", "12"):
        nov1 = days_from_civil(int(iso[0:4]), 11, 1)
        # the clocks change at 2 AM daylight time on that Sunday
        if t >= (nov1 + (6 - (nov1 + 3) % 7) % 7) * 86400 + 7200:
            t -= 3600
    days = t // 86400
    sod = t % 86400
    y, m, d = civil_from_days(days)
    h = sod // 3600
    hh = h % 12
    if hh == 0:
        hh = 12
    clock = str(hh) + ":" + pad2((sod % 3600) // 60) + ("A" if h < 12 else "P")
    return [date_str(y, m, d), DAY_NAMES[(days + 3) % 7], clock, MONTHS[m - 1] + " " + str(d)]

# ---------- network (keyless) ----------

API = "https://statsapi.mlb.com/api/v1"

def get_json(path, params, ttl):
    resp = http.get(API + path, params = params, ttl_seconds = ttl)
    if resp["status_code"] != 200 or type(resp["json"]) != "dict":
        return None
    return resp["json"]

def season_dates(year):
    data = get_json("/seasons/" + str(year), {"sportId": "1"}, 86400)
    if data == None or len(data.get("seasons", [])) == 0:
        return None
    s = data["seasons"][0]
    return {
        "start": s.get("regularSeasonStartDate", ""),
        "end": s.get("regularSeasonEndDate", ""),
        "half1": s.get("lastDate1stHalf", ""),
        "asg": s.get("allStarDate", ""),
        "half2": s.get("firstDate2ndHalf", ""),
        "post_end": s.get("postSeasonEndDate", ""),
    }

STATUS_URL = "https://raw.githubusercontent.com/cdav23/mlb-playoff-picture-data/main/status.json"
STATUS_FROM = "2026-12-02"
STATUS_TO = "2027-12-01"

def season_status(today):
    # [days into the lockout (0 when there is none), games in the season]
    if today < STATUS_FROM or today > STATUS_TO:
        return [0, SEASON_GAMES]
    resp = http.get(STATUS_URL, ttl_seconds = 1800)
    if resp["status_code"] != 200 or type(resp["json"]) != "dict":
        return [0, SEASON_GAMES]
    s = resp["json"]
    games = int(s.get("games", SEASON_GAMES))
    first = s.get("day_one", "")
    if not s.get("lockout", False) or len(first) != 10 or today < first:
        return [0, games]
    return [days_of(today) - days_of(first) + 1, games]

def add_days(d, n):
    return date_str(*civil_from_days(days_of(d) + n))

def opener_games(start):
    # the first ten days of a season, time order
    if start == "":
        return []
    data = get_json("/schedule", {
        "sportId": "1",
        "gameType": "R",
        "startDate": start,
        "endDate": add_days(start, 9),
        "fields": GAME_FIELDS,
    }, 900)
    return flat_games(data)

def team_games(m, team_id):
    # one team's games from today through the next ten days
    known = [g for g in m["opener"] if g.get("officialDate", "") >= m["today"] and team_id in [side_id(g, "away"), side_id(g, "home")]]
    if len(known) > 1:
        return known
    return flat_games(get_json("/schedule", {
        "sportId": "1",
        "gameType": "R",
        "teamId": str(team_id),
        "startDate": m["today"],
        "endDate": add_days(m["today"], 10),
        "fields": GAME_FIELDS,
    }, 600))

GAME_FIELDS = "dates,games,gamePk,gameDate,officialDate,status,abstractGameState,detailedState,startTimeTBD,teams,away,home,team,id,isWinner,score"

def flat_games(data):
    games = []
    if data != None:
        for d in data.get("dates", []):
            for g in d.get("games", []):
                if g.get("status", {}).get("detailedState") != "Postponed":
                    games.append(g)
    return games

def load_mode(ctx):
    # Which stage the season is in. Stages:
    #   opening  first game through the first full day
    #   early    standings only, through April
    #   race     the playoff picture
    #   post     the bracket, until the next season starts
    today = today_str(ctx)
    year = int(today[0:4])
    dates = season_dates(year)
    if dates == None:
        return None
    m = {"season": year, "dates": dates, "end": dates["end"], "today": today, "stage": "race", "lock": 0, "winter": False, "last": None, "opener": [], "next_start": "", "last_div": {}}
    lock, m["games"] = season_status(today)
    spring = dates["start"] != "" and today < dates["start"]
    if spring or (lock > 0 and today <= dates["end"]):
        # last October's bracket stays up until opening day, or the lockout ends
        prev = season_dates(year - 1)
        if prev == None:
            return None
        m["stage"] = "post"
        m["season"] = year - 1
        m["end"] = prev["end"]
        m["winter"] = True
        m["next_start"] = dates["start"]
    elif dates["end"] != "" and today > dates["end"]:
        m["stage"] = "post"
        m["winter"] = dates["post_end"] != "" and today >= add_days(dates["post_end"], 7)
        if m["winter"]:
            nxt = season_dates(year + 1)
            m["next_start"] = nxt["start"] if nxt != None else ""
    elif dates["start"] != "" and today <= add_days(dates["start"], 9):
        m["opener"] = opener_games(dates["start"])
        m["slate_day"] = full_day(m["opener"], dates["start"])
        m["stage"] = "opening" if today <= m["slate_day"] else "early"
    elif today < str(year) + "-05-01":
        m["stage"] = "early"
    if m["stage"] == "post":
        m["lock"] = lock
        m["last"] = load_last(ctx, m["season"], m["end"])
        if m["winter"] and lock == 0:
            m["opener"] = opener_games(m["next_start"])
    elif m["stage"] in ("opening", "early"):
        prev = season_dates(year - 1)
        if prev != None and m["stage"] == "opening":
            m["last"] = load_last(ctx, year - 1, prev["end"])
        elif prev != None:
            recs = standings(year - 1, prev["end"])
            if recs != None:
                sh = shape(recs)
                m["last_div"] = {d: tid(sh["div"][d][0]) for d in sh["div"] if len(sh["div"][d]) > 0}
    return m

def full_day(games, start):
    # the first date with a real slate of games
    count = {}
    for g in games:
        d = g.get("officialDate", "")
        count[d] = count.get(d, 0) + 1
    for d in sorted(count.keys()):
        if count[d] >= 8:
            return d
    return start

def load_last(ctx, season, end):
    # Everything the postseason pages share: seeds, records, series results.
    recs = standings(season, end)
    series = postseason_series(season)
    if recs == None or series == None:
        return None
    sh = shape(recs)
    seeds = {}
    rec = {}
    league = {}
    place = {}
    for lg in ["AL", "NL"]:
        s = seeds_for(sh, lg)
        seeds[lg] = {tid(s[i]): i + 1 for i in range(len(s))}
        for t in sh["league"][lg]:
            rec[tid(t)] = record(t)
            league[tid(t)] = lg
            place[tid(t)] = ORDINAL[min(5, rank(t, "divisionRank"))] + " IN " + division_name(sh, tid(t))
    sts = []
    for r in ["F", "D", "L", "W"]:
        for s in series:
            if s.get("series", {}).get("id", "")[:1] == r:
                sts.append(series_state(s, ctx))
    results = {}
    champ = 0
    for st in sts:
        if st["winner"] == None:
            continue
        for a, b in [[st["high"]["id"], st["low"]["id"]], [st["low"]["id"], st["high"]["id"]]]:
            won = st["winner"]["id"] == a
            results[a] = results.get(a, []) + [{"round": st["round"], "opp": b, "won": won, "w": st["wins"].get(a, 0), "l": st["wins"].get(b, 0)}]
            if won and st["round"] == "W":
                champ = a
    return {"seeds": seeds, "rec": rec, "league": league, "place": place, "sts": sts, "results": results, "champ": champ, "ready": len(sts) > 0}

def team_info():
    data = get_json("/teams", {"sportId": "1"}, 2592000)
    out = {}
    if data == None:
        return out
    for t in data.get("teams", []):
        out[t.get("id")] = {
            "abbr": t.get("abbreviation", ""),
            "name": t.get("teamName", ""),
            "city": t.get("locationName", "").upper(),
        }
    return out

def standings(season, date):
    data = get_json("/standings", {
        "leagueId": "103,104",
        "season": str(season),
        "standingsTypes": "regularSeason",
        "date": date,
    }, 300)
    if data == None:
        return None
    return data.get("records", [])

def season_schedule(season, end):
    # Every regular-season game, trimmed to what head-to-head needs (~400KB).
    data = get_json("/schedule", {
        "sportId": "1",
        "gameType": "R",
        "season": str(season),
        "startDate": str(season) + "-01-01",
        "endDate": end,
        "fields": "dates,games,gameDate,officialDate,status,abstractGameState,teams,away,home,team,id,isWinner",
    }, 1800)
    if data == None:
        return None
    games = []
    for d in data.get("dates", []):
        for g in d.get("games", []):
            games.append(g)
    return games

def postseason_series(season):
    data = get_json("/schedule/postseason/series", {
        "season": str(season),
        "sportId": "1",
        "hydrate": "linescore,broadcasts(all)",
    }, 60)
    if data == None:
        return None
    return data.get("series", [])

# ---------- head-to-head ----------

def h2h_key(a, b):
    return str(min(a, b)) + "-" + str(max(a, b))

def build_h2h(games, today, now_unix):
    # won[key][team] = season-series wins so far; left[key] = meetings still to play
    won = {}
    left = {}
    for g in games:
        a = g.get("teams", {}).get("away", {})
        h = g.get("teams", {}).get("home", {})
        aid = a.get("team", {}).get("id", 0)
        hid = h.get("team", {}).get("id", 0)
        key = h2h_key(aid, hid)
        final = g.get("status", {}).get("abstractGameState") == "Final"
        started = iso_unix(g.get("gameDate", "2000-01-01T00:00:00Z")) <= now_unix
        if final and started:
            winner = hid if h.get("isWinner") else (aid if a.get("isWinner") else 0)
            if winner == 0:
                continue
            tally = won.get(key, {})
            tally[winner] = tally.get(winner, 0) + 1
            won[key] = tally
        elif g.get("officialDate", "") >= today:
            left[key] = left.get(key, 0) + 1
    return {"won": won, "left": left, "total": SEASON_GAMES}

def remaining_meetings(h2h, a, b):
    if h2h == None:
        return 0
    return h2h["left"].get(h2h_key(a, b), 0)

def tiebreak_favors(h2h, team, rival, team_extra, rival_extra):
    # True: team wins a final tie with rival; False: rival does; None: open.
    if h2h == None:
        return None
    tally = h2h["won"].get(h2h_key(team, rival), {})
    t = tally.get(team, 0) + team_extra
    r = tally.get(rival, 0) + rival_extra
    if t == r:
        return None
    return t > r

# ---------- standings shape ----------

def tid(t):
    return t.get("team", {}).get("id", -1)

def rank(t, field):
    v = t.get(field)
    if v == None or v == "" or v == "-":
        return 999
    return int(v)

def sort_by(items, field):
    out = list(items)
    n = len(out)
    for i in range(n):
        for j in range(n - 1 - i):
            if rank(out[j], field) > rank(out[j + 1], field):
                out[j], out[j + 1] = out[j + 1], out[j]
    return out

def shape(records):
    # {"div": {div_id: [teams by divisionRank]}, "league": {lg: [teams]}, "all": [...]}
    div = {}
    league = {"AL": [], "NL": []}
    all_teams = []
    for block in records:
        did = block.get("division", {}).get("id")
        lid = block.get("league", {}).get("id")
        lg = "AL" if lid == AL_ID else "NL"
        div[did] = sort_by(block.get("teamRecords", []), "divisionRank")
        for t in block.get("teamRecords", []):
            league[lg].append(t)
            all_teams.append(t)
    return {"div": div, "league": league, "all": all_teams}

def division_leaders(sh, lg):
    out = []
    for d in DIVISIONS:
        if d[1] == lg and len(sh["div"].get(d[0], [])) > 0:
            out.append(sh["div"][d[0]][0])
    return sort_by(out, "leagueRank")

def wc_teams(sh, lg):
    leader_ids = [tid(t) for t in division_leaders(sh, lg)]
    pool = [t for t in sh["league"][lg] if tid(t) not in leader_ids]
    return sort_by(pool, "wildCardRank")

def seeds_for(sh, lg):
    return division_leaders(sh, lg) + wc_teams(sh, lg)[:WC_SPOTS]

DIVISION_WORDS = {"E": "EAST", "C": "CENTRAL", "W": "WEST"}

def division_name(sh, team_id):
    for d in DIVISIONS:
        for t in sh["div"].get(d[0], []):
            if tid(t) == team_id:
                return d[1] + " " + DIVISION_WORDS[d[2]]
    return ""

def division_of(sh, team_id):
    for did in sh["div"]:
        for t in sh["div"][did]:
            if tid(t) == team_id:
                return sh["div"][did]
    return []

# ---------- magic numbers ----------
# Each returns [text, color]. Numbers are "games won by this team or lost by
# the rival" - the standard magic number - with the head-to-head shift.

def division_status(t, div_teams, h2h):
    if t.get("divisionChamp", False):
        return ["WON", GREEN, None]
    team = tid(t)
    leader = div_teams[0]
    if tid(leader) == team:
        rivals = div_teams[1:]
        if len(rivals) == 0:
            return ["-", DIM, None]
        best = rivals[0]
        for r in rivals:
            if r.get("losses", 0) < best.get("losses", 0):
                best = r
        magic = h2h["total"] + 1 - t.get("wins", 0) - best.get("losses", 0)
        if tiebreak_favors(h2h, team, tid(best), 0, remaining_meetings(h2h, team, tid(best))) == True:
            magic -= 1
        if magic <= 0:
            return ["WON", GREEN, None]
        return [str(magic), GREEN, magic]
    elim = h2h["total"] + 1 - leader.get("wins", 0) - t.get("losses", 0)
    if tiebreak_favors(h2h, team, tid(leader), remaining_meetings(h2h, team, tid(leader)), 0) == False:
        elim -= 1
    if elim <= 0:
        return ["E", RED, None]
    return [str(elim), RED, elim]

def wc_rival(t, wc):
    # The third-best other team in the pool: finishing ahead of it clinches
    # a spot, finishing behind it eliminates.
    others = [o for o in wc if tid(o) != tid(t)]
    if len(others) < WC_SPOTS:
        return None
    return others[WC_SPOTS - 1]

def wc_elim_number(t, wc, h2h):
    # Games until this team can no longer finish ahead of its rival.
    rival = wc_rival(t, wc)
    if rival == None:
        return None
    team = tid(t)
    elim = h2h["total"] + 1 - t.get("losses", 0) - rival.get("wins", 0)
    if tiebreak_favors(h2h, team, tid(rival), remaining_meetings(h2h, team, tid(rival)), 0) == False:
        elim -= 1
    return elim

def playoff_status(t, wc, div_teams, h2h):
    # The playoff-berth number, swapped for the tragic number when the team
    # is closer to elimination than to clinching.
    if t.get("clinched", False):
        return ["IN", GREEN]
    elim = wc_elim_number(t, wc, h2h)
    if elim != None and elim <= 0:
        # out of the wild card, but winning the division is its own route
        d = division_status(t, div_teams, h2h)
        if d[0] != "E" and d[0] != "-":
            return [d[0], d[1], "DIV"]
        return ["E", RED]
    rival = wc_rival(t, wc)
    if rival == None:
        return ["-", DIM]
    team = tid(t)
    magic = h2h["total"] + 1 - t.get("wins", 0) - rival.get("losses", 0)
    if tiebreak_favors(h2h, team, tid(rival), 0, remaining_meetings(h2h, team, tid(rival))) == True:
        magic -= 1
    if magic <= 0:
        return ["IN", GREEN]
    if elim != None and elim < magic:
        return [str(elim), RED]
    return [str(magic), GREEN]

def best_record_clinched(t, others, h2h):
    team = tid(t)
    for o in others:
        magic = h2h["total"] + 1 - t.get("wins", 0) - o.get("losses", 0)
        if magic <= 0:
            continue
        if magic == 1 and tiebreak_favors(h2h, team, tid(o), 0, remaining_meetings(h2h, team, tid(o))) == True:
            continue
        return False
    return True

# The small fonts have no "*", so best-in-MLB gets a drawn 5x5 asterisk.
STAR = [
    "..g..",
    "g.g.g",
    ".ggg.",
    "g.g.g",
    "..g..",
]

def draw_mark(c, mark, x, y):
    if mark == "*":
        c.sprite(STAR, x, y, legend = {"g": GREEN})
    else:
        c.text(mark, x, y, font = "4x5", color = GREEN)

def top_mark(t, sh, lg, h2h):
    # Most superior clinch mark only: * best in MLB > z best in league > y
    # division > x berth. Each implies the ones after it.
    team = tid(t)
    if t.get("sportRank") == "1":
        if best_record_clinched(t, [o for o in sh["all"] if tid(o) != team], h2h):
            return "*"
    if t.get("leagueRank") == "1":
        if best_record_clinched(t, [o for o in sh["league"][lg] if tid(o) != team], h2h):
            return "Z"
    if t.get("divisionChamp", False):
        return "Y"
    if t.get("clinched", False):
        return "X"
    return ""

def load_race(ctx, m):
    recs = standings(m["season"], m["today"])
    if recs == None:
        return None
    # magic numbers start in August; head-to-head only refines them, so the
    # pages still work without it
    numbers = m["today"] >= str(m["season"]) + "-08-01"
    games = season_schedule(m["season"], m["end"]) if numbers else None
    h2h = build_h2h(games or [], m["today"], ctx.now.unix)
    h2h["total"] = m["games"]
    return {"sh": shape(recs), "h2h": h2h, "numbers": numbers}

# ---------- text helpers ----------

def clip(c, text, font, maxw):
    t = str(text)
    if c.text_width(t, font) <= maxw:
        return t
    for k in range(len(t), 0, -1):
        if c.text_width(t[:k], font) <= maxw:
            return t[:k]
    return ""

def page_font(c, strings, maxw):
    for f in NAME_FONTS:
        fits = True
        for s in strings:
            if c.text_width(s, f) > maxw:
                fits = False
                break
        if fits:
            return f
    return NAME_FONTS[-1]

def nick_of(team_id, fallback, teams):
    info = teams.get(team_id)
    if info and info["name"]:
        return info["name"].upper()
    return fallback.split(" ")[-1].upper() if fallback else "TBD"

def abbr_of(team_id, fallback, teams):
    info = teams.get(team_id)
    if info and info["abbr"]:
        return info["abbr"].upper()
    return nick_of(team_id, fallback, teams)[:3]

def nickname(t, teams):
    return nick_of(tid(t), t.get("team", {}).get("name", "???"), teams)

# ---------- chrome ----------

def chip(c, word, bg, x, right = False):
    w = c.text_width(word, "4x5") + 4
    x0 = x - w + 1 if right else x
    c.round_rect(x0, 0, x0 + w - 1, 6, 1, fill = bg)
    c.text(word, x0 + 2, 1, font = "4x5", color = ink_on(bg))
    return x0 + w

def header(c, lg, title, meta = ""):
    x = chip(c, lg, LEAGUE.get(lg, AMBER), PAD)
    c.text(title, x + 3, 1, font = "4x5", color = INK)
    if meta != "":
        c.text(meta, c.width - PAD, 1, font = "4x5", color = DIM, align = "right")

def message(c, head, sub, head_color):
    w = c.width - 2 * PAD
    c.text(clip(c, head, "5x7", w), c.width // 2, 12, font = "5x7", color = head_color, align = "center")
    c.text(clip(c, sub, "4x5", w), c.width // 2, 23, font = "4x5", color = DIM, align = "center")

def offline(c):
    message(c, "STANDINGS OFFLINE", "TRYING AGAIN SOON", AMBER)

def not_yet(c):
    message(c, "NO STANDINGS YET", "BACK ON OPENING DAY", INK)

def tile(c, x, y, h, team_id, label):
    fill = team_color(team_id)
    # navy and near-black tiles get a rim in a lighter tint of themselves
    edge = lighten(fill, 45) if brightness(fill) < 64 else fill
    c.round_rect(x, y, x + TILE_W - 1, y + h - 1, 1, fill = fill, outline = edge)
    if label != "":
        font = "5x7" if h >= 9 else "4x5"
        ty = y + (h - 7) // 2 if h >= 9 else y + 1
        c.text(label, x + TILE_W // 2, ty, font = font, color = ink_on(fill), align = "center")

def team_cell(c, x, y, seed, team_id, text, font, color = INK, maxw = NAME_W):
    tile(c, x, y, TILE_H, team_id, str(seed) if seed > 0 else "")
    c.text(clip(c, text, font, maxw), x + TILE_W + NAME_GAP, y + 1, font = font, color = color)

# ---------- intro ----------

def intro_card(c, kicker, hero, sub, sub_color):
    hw = c.text_width(hero, "10x16")
    lockup = BALL_W + 6 + hw
    x0 = max(3, (c.width - lockup) // 2)
    hx = x0 + BALL_W + 6
    c.sprite(BALL, x0, 8, legend = BALL_LEGEND)
    c.text(kicker, hx, 1, font = "4x5", color = DIM)
    c.text(hero, hx, 8, font = "10x16", color = INK)
    c.text(sub, c.width // 2, 26, font = "4x5", color = sub_color, align = "center")

# The fonts have no "@", so the host marker is drawn: 4x5.
AT_SIGN = [
    ".gg.",
    "g.gg",
    "g.gg",
    "g...",
    ".gg.",
]

def draw_at(c, cx, y, color):
    c.sprite(AT_SIGN, cx - 1, y, legend = {"g": color})

# ---------- race pages ----------

def race_field(c, data, lg, teams):
    # Seeds 1-3 (division winners) on top, wild cards 4-6 below, three columns.
    header(c, lg, "PLAYOFF FIELD")
    sh = data["sh"]
    seeds = seeds_for(sh, lg)
    if len(seeds) < 6:
        return not_yet(c)
    col_x = [PAD, 68, 130]
    names = [nickname(t, teams) for t in seeds]
    font = page_font(c, names, NAME_W)
    for i in range(6):
        t = seeds[i]
        x = col_x[i % 3]
        y = ROW_Y[i // 3]
        team_cell(c, x, y, i + 1, tid(t), names[i], font)
        mark = top_mark(t, sh, lg, data["h2h"])
        if mark != "":
            mx = x + TILE_W + NAME_GAP + c.text_width(clip(c, names[i], font, NAME_W), font) + 2
            draw_mark(c, mark, mx, y + 1)

def race_matchups(c, data, lg, teams):
    # One bracket half per row: the wild card pair, then the bye team waiting.
    header(c, lg, "FIRST ROUND", "WINNER FACES")
    seeds = seeds_for(data["sh"], lg)
    if len(seeds) < 6:
        return not_yet(c)
    rows = [[6, 3, 2], [5, 4, 1]]   # visitor, host, bye seed
    names = []
    for r in rows:
        for s in r:
            names.append(nickname(seeds[s - 1], teams))
    font = page_font(c, names, NAME_W)
    for i in range(2):
        y = ROW_Y[i]
        r = rows[i]
        team_cell(c, PAD, y, r[0], tid(seeds[r[0] - 1]), names[i * 3], font)
        # 2px clear on both sides of the @ and the arrow
        draw_at(c, 64, y + 2, DIM)
        team_cell(c, 69, y, r[1], tid(seeds[r[1] - 1]), names[i * 3 + 1], font)
        # the fonts have no ">", so the arrow to the waiting bye team is drawn
        for k in range(3):
            c.pixel(126 + k, y + 2 + k, DIM)
            c.pixel(126 + k, y + 6 - k, DIM)
        team_cell(c, 131, y, r[2], tid(seeds[r[2] - 1]), names[i * 3 + 2], font)

def race_wildcard(c, data, lg, teams):
    # From the last team in down, up to three teams that are neither IN nor
    # E. Unused rows stay blank.
    sh = data["sh"]
    wc = wc_teams(sh, lg)
    header(c, lg, "WILD CARD RACE")
    if len(wc) < WC_SPOTS + 2:
        return not_yet(c)
    right = c.width - PAD
    early = not data["numbers"]
    col_rec = 104       # W-L, right edge
    col_gb = 130        # GB, right edge
    col_3 = 156         # STRK before August 1, DIV after
    c.text("GB", col_gb, 1, font = "4x5", color = DIM, align = "right")
    if early:
        c.text("STRK", col_3, 1, font = "4x5", color = DIM, align = "right")
        c.text("L10", right, 1, font = "4x5", color = DIM, align = "right")
    else:
        c.text("DIV", col_3, 1, font = "4x5", color = DIM, align = "right")
        c.text("M/E#", right, 1, font = "4x5", color = DIM, align = "right")
    rows = []           # [wild card rank index, team, status]
    for k in range(WC_SPOTS - 1, len(wc)):
        if len(rows) == 3:
            break
        st = playoff_status(wc[k], wc, division_of(sh, tid(wc[k])), data["h2h"])
        if st[0] != "E" and st[0] != "IN":
            rows.append([k, wc[k], st])
    names = [nickname(r[1], teams) for r in rows]
    font = page_font(c, names, 60)
    for i in range(len(rows)):
        k, t, st = rows[i]
        y = SMALL_Y[i]
        tile(c, PAD, y, 7, tid(t), "")
        holding = k < WC_SPOTS
        if holding:
            c.text(str(k + 4), PAD + TILE_W // 2, y + 1, font = "4x5", color = ink_on(team_color(tid(t))), align = "center")
        c.text(clip(c, names[i], font, 60), PAD + TILE_W + NAME_GAP, y, font = font, color = INK)
        c.text(str(t.get("wins", 0)) + "-" + str(t.get("losses", 0)), col_rec, y + 1, font = "4x5", color = DIM, align = "right")
        gb = t.get("wildCardGamesBack", "-")
        gb_text = "-" if holding else ("TIED" if gb in ("-", "", None) else str(gb))
        c.text(gb_text, col_gb, y, font = "5x7", color = AMBER if gb_text == "TIED" else INK, align = "right")
        if early:
            sk = (t.get("streak") or {}).get("streakCode", "-")
            c.text(sk, col_3, y + 1, font = "4x5", color = GREEN if sk.startswith("W") else (RED if sk.startswith("L") else DIM), align = "right")
            c.text(last_ten(t), right, y + 1, font = "4x5", color = INK, align = "right")
        else:
            # the division-title elimination number (E once it's gone)
            d = division_status(t, division_of(sh, tid(t)), data["h2h"])
            c.text(d[0], col_3, y, font = "5x7", color = RED, align = "right")
            c.text(st[0], right, y, font = "5x7", color = st[1], align = "right")

def last_ten(t):
    for r in (t.get("records") or {}).get("splitRecords", []):
        if r.get("type") == "lastTen":
            return str(r.get("wins", 0)) + "-" + str(r.get("losses", 0))
    return "-"

def division_lead(div):
    # the leader's lead in games over 2nd place
    if len(div) < 2:
        return ["-", DIM]
    gb = div[1].get("divisionGamesBack", div[1].get("gamesBack", "-"))
    if gb in ("-", "", None, "0", "0.0"):
        return ["TIED", AMBER]
    return ["+" + str(gb), INK]

def race_divisions(c, data, teams):
    # Every division leader with its magic number, AL left and NL right,
    # each column in seed order.
    sh = data["sh"]
    chip(c, "AL", LEAGUE["AL"], PAD)
    chip(c, "NL", LEAGUE["NL"], c.width - PAD, right = True)
    early = not data["numbers"]
    c.text("DIVISION LEADERS" if early else "DIVISION MAGIC NUMBERS", c.width // 2, 1, font = "4x5", color = INK, align = "center")
    leaders = []
    for lg in ["AL", "NL"]:
        group = []
        for d in DIVISIONS:
            if d[1] != lg:
                continue
            div = sh["div"].get(d[0], [])
            if len(div) == 0:
                return not_yet(c)
            group.append([d, div[0], div])
        # seed order: the same 1-2-3 as the playoff field page
        n = len(group)
        for a in range(n):
            for b in range(n - 1 - a):
                if rank(group[b][1], "leagueRank") > rank(group[b + 1][1], "leagueRank"):
                    group[b], group[b + 1] = group[b + 1], group[b]
        leaders += group
    names = [nickname(l[1], teams) for l in leaders]
    font = page_font(c, names, NAME_W)
    for i in range(6):
        d, t, div = leaders[i]
        x0 = PAD if i < 3 else 100
        x1 = 92 if i < 3 else c.width - PAD
        y = SMALL_Y[i % 3]
        c.text(d[2], x0, y + 1, font = "4x5", color = DIM)
        tile(c, x0 + 6, y, 7, tid(t), "")
        c.text(str(i % 3 + 1), x0 + 6 + TILE_W // 2, y + 1, font = "4x5", color = ink_on(team_color(tid(t))), align = "center")
        c.text(clip(c, names[i], font, NAME_W), x0 + 6 + TILE_W + NAME_GAP, y, font = font, color = INK)
        st = division_lead(div) if early else division_status(t, div, data["h2h"])
        c.text(st[0], x1, y, font = "5x7", color = st[1], align = "right")
    c.vline(96, SMALL_Y[0], 31, STRUCT)

# ---------- postseason ----------

ROUND_NAMES = {
    "F": "WILD CARD SERIES",
    "D": "DIVISION SERIES",
    "L": "CHAMPIONSHIP SERIES",
    "W": "WORLD SERIES",
}

def is_team(team_id):
    return TEAM_COLORS.get(team_id) != None

def game_done(g, ctx):
    # Final and started before ctx.now.
    if g.get("status", {}).get("abstractGameState") != "Final":
        return False
    return iso_unix(g.get("gameDate", "2000-01-01T00:00:00Z")) <= ctx.now.unix

def game_live(g, ctx):
    return g.get("status", {}).get("abstractGameState") == "Live"

def series_state(s, ctx):
    games = s.get("games", [])
    sid = s.get("series", {}).get("id", "")
    out = {
        "id": sid,
        "round": sid[:1],
        "league": "",
        "high": None,
        "low": None,
        "wins": {},
        "need": 0,
        "winner": None,
        "next": None,
        "live": None,
        "last": 0,
        "start": "",
        "played": 0,
    }
    if len(games) == 0:
        return out
    g0 = games[0]
    out["start"] = g0.get("gameDate", "")
    desc = g0.get("seriesDescription", "")
    out["league"] = "AL" if desc.startswith("AL") else ("NL" if desc.startswith("NL") else "")
    out["need"] = g0.get("gamesInSeries", len(games)) // 2 + 1
    home = g0.get("teams", {}).get("home", {}).get("team", {})
    away = g0.get("teams", {}).get("away", {}).get("team", {})
    out["high"] = {"id": home.get("id", 0), "name": home.get("name", "")}
    out["low"] = {"id": away.get("id", 0), "name": away.get("name", "")}
    wins = {out["high"]["id"]: 0, out["low"]["id"]: 0}
    for g in games:
        if game_done(g, ctx):
            # a rained-out game is also listed as Final, so count only games won
            for side in ["home", "away"]:
                tm = g.get("teams", {}).get(side, {})
                if tm.get("isWinner"):
                    wid = tm.get("team", {}).get("id", 0)
                    wins[wid] = wins.get(wid, 0) + 1
                    out["last"] = wid
                    out["played"] += 1
    out["wins"] = wins
    for side in [out["high"], out["low"]]:
        if wins.get(side["id"], 0) >= out["need"] and out["need"] > 0:
            out["winner"] = side
    if out["winner"] == None:
        for g in games:
            if game_done(g, ctx):
                continue
            if game_live(g, ctx) and iso_unix(g.get("gameDate", "2000-01-01T00:00:00Z")) <= ctx.now.unix:
                out["live"] = g
            out["next"] = g
            break
    return out

def order_series(st, seeds, lg):
    # [left, right] = [lower seed, higher seed]
    hi = st["high"]
    lo = st["low"]
    sh_ = seed_in(seeds, lg, hi["id"])
    sl = seed_in(seeds, lg, lo["id"])
    if sh_ > 0 and sl > 0 and lg != "" and sl < sh_:
        return [hi, lo]
    return [lo, hi]

def network_of(g):
    # First national English-language TV listing, trimmed to the lead
    # network: "TBS/HBO MAX" -> "TBS", "FOX / FS1" -> "FOX".
    if g == None:
        return ""
    for b in g.get("broadcasts", []):
        if b.get("type") == "TV" and b.get("language") == "en" and b.get("isNational", False):
            return b.get("name", "").split("/")[0].strip().upper()
    return ""

def status_line(st, ctx, left, right, teams, today):
    # [text, color] for the series' right-hand status column.
    if st["winner"] != None:
        w = st["winner"]
        return [abbr_of(w["id"], w["name"], teams) + " WINS", AMBER]
    g = st["live"]
    if g != None:
        return ["LIVE", LIVE]
    g = st["next"]
    if g == None:
        return ["", DIM]
    # Today: time in white. Later: day and time in gray.
    p = et_parts(g.get("gameDate", "2000-01-01T00:00:00Z"))
    tbd = g.get("status", {}).get("startTimeTBD", False) or not is_team(left["id"]) or not is_team(right["id"])
    if p[0] == today:
        return ["TODAY" if tbd else p[2], INK]
    if tbd:
        return [p[3], DIM]
    return [p[1] + " " + p[2], DIM]

def seed_in(seeds, lg, team_id):
    # lg "" (the World Series) looks the team up in both leagues
    if seeds == None:
        return 0
    if lg == "":
        return seeds["AL"].get(team_id, 0) + seeds["NL"].get(team_id, 0)
    return seeds.get(lg, {}).get(team_id, 0)

def wins_color(st, team_id, opp_id):
    # series winner green, current leader blue, trailing gray, tied white
    if st["winner"] != None:
        return GREEN if st["winner"]["id"] == team_id else DIM
    w = st["wins"].get(team_id, 0)
    o = st["wins"].get(opp_id, 0)
    if w > o:
        return LEADING
    if w < o:
        return DIM
    return INK

def series_rows(c, ctx, m, sts, lg, rnd, teams, seeds):
    # Two series on one page, one per row:
    # [tile] LOWER  w-w  [tile] HIGHER      status
    # bracket order: the half headed for the 1 seed last, like the race pages
    if rnd == "D" and len(sts) == 2:
        if seed_in(seeds, lg, sts[0]["high"]["id"]) == 1:
            sts = [sts[1], sts[0]]
    if rnd == "F" and len(sts) == 2:
        if seed_in(seeds, lg, sts[0]["high"]["id"]) == 4:
            sts = [sts[1], sts[0]]
    pairs = [order_series(st, seeds, lg) for st in sts]
    names = []
    for p in pairs:
        for side in p:
            names.append(nick_of(side["id"], side["name"], teams) if is_team(side["id"]) else "TBD")
    font = page_font(c, names, NAME_W)
    right = c.width - PAD
    for i in range(min(2, len(sts))):
        st = sts[i]
        y = ROW_Y[i]
        p = pairs[i]
        for j in range(2):
            side = p[j]
            x = PAD if j == 0 else 80
            known = is_team(side["id"])
            lost = st["winner"] != None and st["winner"]["id"] != side["id"]
            color = DIM if (lost or not known) else INK
            team_cell(c, x, y, seed_in(seeds, lg, side["id"]), side["id"], names[i * 2 + j], font, color)
            if lost:
                strike(c, x, y, names[i * 2 + j], font, NAME_W)
        if is_team(p[0]["id"]) and is_team(p[1]["id"]):
            wl = st["wins"].get(p[0]["id"], 0)
            wr = st["wins"].get(p[1]["id"], 0)
            c.text(str(wl), 65, y + 1, font = "5x7", color = wins_color(st, p[0]["id"], p[1]["id"]), align = "center")
            c.text("-", 70, y + 1, font = "5x7", color = DIM, align = "center")
            c.text(str(wr), 75, y + 1, font = "5x7", color = wins_color(st, p[1]["id"], p[0]["id"]), align = "center")
        else:
            c.text("VS", 70, y + 2, font = "4x5", color = DIM, align = "center")
        s = status_line(st, ctx, p[0], p[1], teams, m["today"])
        net = network_of(st["live"] if st["live"] != None else st["next"]) if st["winner"] == None else ""
        if net != "":
            # time over the network
            ty = 8 + 12 * i
            c.text(clip(c, s[0], "4x5", right - 138), right, ty, font = "4x5", color = s[1], align = "right")
            c.text(clip(c, net, "4x5", right - 138), right, ty + 6, font = "4x5", color = NETWORK, align = "right")
        else:
            c.text(clip(c, s[0], "4x5", right - 138), right, y + 2, font = "4x5", color = s[1], align = "right")

def series_board(c, ctx, m, st, lg, teams, seeds):
    # One series, scoreboard style: a team per row with series wins on the
    # right, and the status stacked in the right-hand column.
    p = order_series(st, seeds, lg)
    names = [nick_of(s["id"], s["name"], teams) if is_team(s["id"]) else "TBD" for s in p]
    font = page_font(c, names, 70)
    right = c.width - PAD
    for j in range(2):
        side = p[j]
        y = ROW_Y[j]
        known = is_team(side["id"])
        lost = st["winner"] != None and st["winner"]["id"] != side["id"]
        color = DIM if (lost or not known) else INK
        team_cell(c, PAD, y, seed_in(seeds, lg, side["id"]), side["id"], names[j], font, color, 70)
        if lost:
            strike(c, PAD, y, names[j], font, 70)
        if known and is_team(p[1 - j]["id"]):
            w = st["wins"].get(side["id"], 0)
            c.text(str(w), 104, y + 1, font = "5x7", color = wins_color(st, side["id"], p[1 - j]["id"]), align = "right")
    c.vline(112, ROW_Y[0], 29, STRUCT)
    cx = (116 + right) // 2
    if st["winner"] != None:
        w = st["winner"]
        top = "WORLD CHAMPS" if st["round"] == "W" else (lg + " PENNANT")
        c.text(top, cx, ROW_Y[0] + 2, font = "4x5", color = AMBER, align = "center")
        c.text(abbr_of(w["id"], w["name"], teams) + " IN " + str(st["played"]), cx, ROW_Y[1] + 2, font = "4x5", color = INK, align = "center")
        return
    g = st["live"] if st["live"] != None else st["next"]
    if g == None:
        return
    gnum = "GAME " + str(g.get("seriesGameNumber", st["played"] + 1))
    net = network_of(g)
    line = gnum + "  " + net if net != "" else gnum
    x0 = cx - c.text_width(line, "4x5") // 2
    c.text(gnum, x0, ROW_Y[0] + 2, font = "4x5", color = INK)
    if net != "":
        c.text(net, x0 + c.text_width(gnum + "  ", "4x5"), ROW_Y[0] + 2, font = "4x5", color = NETWORK)
    if st["live"] != None:
        c.text("LIVE NOW", cx, ROW_Y[1] + 2, font = "4x5", color = LIVE, align = "center")
        return
    e = et_parts(g.get("gameDate", "2000-01-01T00:00:00Z"))
    tbd = g.get("status", {}).get("startTimeTBD", False) or not is_team(p[0]["id"]) or not is_team(p[1]["id"])
    if e[0] == m["today"]:
        when = "TODAY" if tbd else "TODAY " + e[2]
    elif tbd:
        when = e[1] + " " + e[3]
    else:
        when = e[1] + " " + e[2]
    c.text(when, cx, ROW_Y[1] + 2, font = "4x5", color = DIM, align = "center")

# ---------- stage pages: drawing ----------

STRIKE = "#A9B3C9"
OUT = -1  # an unknown id draws a plain gray tile

def strike(c, x, y, text, font, maxw):
    # a line through the name of a team that is out; the seed stays clear
    x0 = x + TILE_W + NAME_GAP
    c.rect(x0 - 1, y + 4, x0 + c.text_width(clip(c, text, font, maxw), font), y + 4, fill = STRIKE)

def edges(c, lg):
    col = LEAGUE.get(lg, AMBER)
    c.rect(0, 0, 0, 31, fill = col)
    c.rect(c.width - 1, 0, c.width - 1, 31, fill = col)
    c.rect(0, 31, c.width - 1, 31, fill = col)

def top(c, lg, title, meta = "", color = DIM):
    x = chip(c, lg, LEAGUE.get(lg, AMBER), PAD)
    c.text(title, x + 3, 1, font = "4x5", color = INK)
    if meta != "" and x + 3 + c.text_width(title, "4x5") + 6 + c.text_width(meta, "4x5") <= c.width - PAD:
        c.text(meta, c.width - PAD, 1, font = "4x5", color = color, align = "right")

def bar_fill(team_id):
    fill = team_color(team_id)
    return lighten(fill, 45) if brightness(fill) < 64 else fill

def field_twelve(c, title, meta, rows):
    # rows: AL then NL, each [[seed, team id, abbreviation, still alive]]
    top(c, "MLB", title, meta)
    for j in range(2):
        for i in range(len(rows[j])):
            seed, team_id, text, alive = rows[j][i]
            x = PAD + 31 * i
            team_cell(c, x, ROW_Y[j], seed, team_id if alive else OUT, text, "4x7", INK if alive else DIM, 20)
            if not alive:
                strike(c, x, ROW_Y[j], text, "4x7", 20)

# ---------- opening day ----------

def slate_games(m):
    # the first game, then the first full day's games in time order
    games = m["opener"]
    if len(games) == 0:
        return None, []
    day = [g for g in games if g.get("officialDate", "") == m["slate_day"]]
    keyed = sorted(day, key = lambda g: (is_tbd(g), g.get("gameDate", "")))
    first = games[0]
    return first, [g for g in keyed if g.get("gamePk") != first.get("gamePk")] if first.get("officialDate") != m["slate_day"] else keyed

def is_tbd(g):
    return g.get("status", {}).get("startTimeTBD", False)

def side_id(g, side):
    return g.get("teams", {}).get(side, {}).get("team", {}).get("id", 0)

def side_score(g, side):
    return str(g.get("teams", {}).get(side, {}).get("score", 0))

def game_word(g, ctx):
    # [text, color]: final score, LIVE, or start time
    if game_done(g, ctx):
        return [side_score(g, "away") + "-" + side_score(g, "home"), INK]
    if game_live(g, ctx):
        return ["LIVE", LIVE]
    if is_tbd(g):
        return ["TBA", DIM]
    return [et_parts(g["gameDate"])[2], GREEN]

def open_first(c, ctx, m, teams):
    first, _ = slate_games(m)
    top(c, "MLB", "FIRST GAME OF " + str(m["season"]), str(m["season"] - 1) + " RECORD")
    if first == None:
        return message(c, "SCHEDULE NOT SET", "CHECK BACK SOON", INK)
    old = m["last"]["rec"]
    ids = [side_id(first, "away"), side_id(first, "home")]
    names = [nick_of(i, "", teams) for i in ids]
    font = page_font(c, names, 60)
    for j in range(2):
        team_cell(c, PAD, ROW_Y[j], 0, ids[j], names[j], font, INK, 60)
        c.text(old.get(ids[j], ""), 106, ROW_Y[j] + 2, font = "4x5", color = DIM, align = "right")
    c.vline(112, ROW_Y[0], 29, STRUCT)
    p = et_parts(first["gameDate"])
    when = "TODAY" if p[0] == m["today"] else p[1]
    w = game_word(first, ctx)
    line = "FINAL " + w[0] if game_done(first, ctx) else ("LIVE NOW" if game_live(first, ctx) else when + " " + w[0])
    c.text(line, 151, ROW_Y[0] + 2, font = "4x5", color = w[1], align = "center")
    city = teams.get(ids[1], {}).get("city", "")
    if city != "":
        line = "IN " + city if c.text_width("IN " + city, "4x5") <= 70 else city
        c.text(clip(c, line, "4x5", 70), 151, ROW_Y[1] + 2, font = "4x5", color = DIM, align = "center")

def open_slate(c, ctx, m, teams, part):
    _, games = slate_games(m)
    parts = 2 if len(games) > 8 else 1
    d = m["slate_day"]
    n = days_of(d)
    meta = DAY_NAMES[(n + 3) % 7] + " " + short_date(d)
    top(c, "MLB", "OPENING DAY", meta + "   " + str(part + 1) + " OF 2" if parts == 2 else meta)
    shown = games[part * 8:part * 8 + 8]
    if len(shown) == 0:
        return message(c, "NO MORE GAMES", "THAT IS THE FULL SCHEDULE", INK)
    for i in range(len(shown)):
        g = shown[i]
        x = PAD if i < 4 else 100
        y = 8 + 6 * (i % 4)
        for side, tx in [["away", x], ["home", x + 34]]:
            team_id = side_id(g, side)
            c.rect(tx, y, tx + 2, y + 4, fill = bar_fill(team_id))
            c.text(abbr_of(team_id, "", teams), tx + 5, y, font = "4x5", color = INK)
        draw_at(c, x + 27, y, DIM)
        w = game_word(g, ctx)
        c.text(w[0], x + 86, y, font = "4x5", color = w[1], align = "right")
    c.vline(96, 8, 30, STRUCT)

def open_last(c, m, teams, lg):
    # last year's six playoff teams and the round where each one went out
    top(c, lg, str(m["season"] - 1) + " PLAYOFF TEAMS", "WHERE IT ENDED")
    seeds = m["last"]["seeds"].get(lg, {})
    ids = by_seed(seeds)
    if len(ids) < 6:
        return message(c, "NO DATA YET", "CHECK BACK SOON", INK)
    names = [nick_of(i, "", teams) for i in ids]
    font = page_font(c, names, 46)
    for i in range(6):
        x = 3 if i < 3 else 99
        y = SMALL_Y[i % 3]
        tile(c, x, y, 7, ids[i], "")
        c.text(str(i + 1), x + 4, y + 1, font = "4x5", color = ink_on(team_color(ids[i])), align = "center")
        c.text(names[i], x + 11, y, font = font, color = INK)
        won = ids[i] == m["last"]["champ"]
        res = m["last"]["results"].get(ids[i], [])
        word = "CHAMPS" if won else ({"F": "WC", "D": lg + "DS", "L": lg + "CS", "W": "WS"}[res[-1]["round"]] if len(res) > 0 else "")
        c.text(word, x + 89, y + 1, font = "4x5", color = GREEN if won else DIM, align = "right")
    c.vline(96, SMALL_Y[0], 30, STRUCT)

def open_champ(c, ctx, m, teams):
    champ = m["last"]["champ"]
    top(c, "MLB", "DEFENDING CHAMPIONS", m["last"]["rec"].get(champ, ""))
    if champ == 0:
        return message(c, "NO DATA YET", "CHECK BACK SOON", INK)
    tile(c, PAD, 10, 9, champ, str(seed_in(m["last"]["seeds"], "", champ)))
    name = nick_of(champ, "", teams)
    c.text(name, 19, 10, font = "10x10", color = INK)
    ws = m["last"]["results"][champ][-1]
    line = "BEAT " + nick_of(ws["opp"], "", teams) + " IN " + str(ws["w"] + ws["l"])
    if 19 + c.text_width(name, "10x10") + 6 + c.text_width(line, "4x5") <= 186:
        c.text(line, 186, 13, font = "4x5", color = AMBER, align = "right")
    g = first_for(m["opener"], champ)
    if g != None:
        c.text(clip(c, "FIRST GAME: " + game_when(g, m["today"], teams, champ), "4x5", 180), PAD, 24, font = "4x5", color = DIM)

def open_dates(c, m):
    top(c, "MLB", str(m["season"]) + " SEASON", "KEY DATES")
    d = m["dates"]
    rows = [["OPENING DAY", d["start"], GREEN], ["ALL-STAR GAME", d["asg"], INK], ["SECOND HALF STARTS", d["half2"], INK], ["LAST DAY OF THE SEASON", d["end"], AMBER]]
    rows = [r for r in rows if r[1] != ""]
    for i in range(len(rows)):
        c.text(rows[i][0], 20, 8 + 6 * i, font = "4x5", color = INK)
        c.text(day_date(rows[i][1]), 172, 8 + 6 * i, font = "4x5", color = rows[i][2], align = "right")

# ---------- first weeks: division standings ----------

def early_division(c, m, sh, teams, d):
    top(c, d[1], DIVISION_WORDS[d[2]], "RECORD AND STREAK")
    div = sh["div"].get(d[0], [])
    if len(div) < 5:
        return not_yet(c)
    for i in range(5):
        t = div[i]
        x = 3 if i < 3 else 99
        y = SMALL_Y[i % 3]
        fill = bar_fill(tid(t))
        c.rect(x, y, x + 5, y + 6, fill = fill)
        c.text(str(i + 1), x + 1, y + 1, font = "4x5", color = ink_on(fill))
        c.text(clip(c, nickname(t, teams), "4x7", 46), x + 7, y, font = "4x7", color = INK)
        c.text(record(t), x + 76, y + 1, font = "4x5", color = DIM, align = "right")
        sk = streak(t)
        # the color says won or lost, so a two-digit streak drops its letter
        c.text(sk if len(sk) < 3 else sk[1:], x + 89, y + 1, font = "4x5", color = streak_color(sk), align = "right")
    champ = m["last_div"].get(d[0], 0)
    if champ != 0:
        c.text(str(m["season"] - 1) + " CHAMP", 110, SMALL_Y[2] + 1, font = "4x5", color = DIM)
        c.text(abbr_of(champ, "", teams), 188, SMALL_Y[2] + 1, font = "4x5", color = AMBER, align = "right")
    c.vline(96, SMALL_Y[0], 30, STRUCT)

def early_field(c, sh, teams):
    rows = []
    for lg in ["AL", "NL"]:
        seeds = seeds_for(sh, lg)
        if len(seeds) < 6:
            top(c, "MLB", "IF THE SEASON ENDED TODAY")
            return not_yet(c)
        rows.append([[i + 1, tid(seeds[i]), abbr_of(tid(seeds[i]), "", teams), True] for i in range(6)])
    field_twelve(c, "IF THE SEASON ENDED TODAY", "", rows)

# ---------- october: rounds that are not set yet ----------

def by_seed(seeds):
    # team ids, 1 seed first
    out = []
    for n in range(1, 7):
        for team_id in seeds:
            if seeds[team_id] == n:
                out.append(team_id)
    return out

def losers(sts):
    out = {}
    for st in sts:
        if st["winner"] != None:
            for side in [st["high"], st["low"]]:
                if side["id"] != st["winner"]["id"]:
                    out[side["id"]] = True
    return out

def round_start(sts):
    # "OCT 12" for the first game of the earliest series, or ""
    days = [st["start"] for st in sts if st["start"] != ""]
    return "STARTS " + et_parts(min(days))[3] if len(days) > 0 else ""

def both_known(sts):
    for st in sts:
        if st["high"] == None or not is_team(st["high"]["id"]) or not is_team(st["low"]["id"]):
            return False
    return len(sts) > 0

def open_spot(ids, out, a, b, teams):
    # the wild card winner headed for a division series: [seed, id] or "PHI/ATL"
    left = [s for s in [a, b] if out.get(ids[s - 1]) == None]
    if len(left) == 1:
        return [left[0], ids[left[0] - 1]]
    return abbr_of(ids[b - 1], "", teams) + "/" + abbr_of(ids[a - 1], "", teams)

def division_wait(c, m, lg, sts, ids, out, teams):
    header(c, lg, ROUND_NAMES["D"], "BEST OF 5")
    rows = [[open_spot(ids, out, 3, 6, teams), 2], [open_spot(ids, out, 4, 5, teams), 1]]
    for j in range(2):
        spot, host = rows[j]
        y = ROW_Y[j]
        if type(spot) == "string":
            c.text(spot, PAD, y + 1, font = "5x7", color = INK)
        else:
            team_cell(c, PAD, y, spot[0], spot[1], nick_of(spot[1], "", teams), "5x7" if c.text_width(nick_of(spot[1], "", teams), "5x7") <= 42 else "4x7", INK)
        c.text("VS", 62, y + 2, font = "4x5", color = DIM)
        host_id = ids[host - 1]
        team_cell(c, 80, y, host, host_id, nick_of(host_id, "", teams), "5x7", INK, 54)
        for st in sts:
            if st["next"] != None and host_id in [st["high"]["id"], st["low"]["id"]]:
                p = et_parts(st["next"]["gameDate"])
                c.text(p[3] if is_tbd(st["next"]) else p[1] + " " + p[2], 186, y + 2, font = "4x5", color = DIM, align = "right")

def pennant_wait(c, lg, ids, out, start, teams):
    # one row per half of the bracket; the series is a team from each
    header(c, lg, lg + "CS: 1 FROM EACH ROW", start)
    rows = [[1, 4, 5], [2, 3, 6]]
    for j in range(2):
        for i in range(3):
            s = rows[j][i]
            team_id = ids[s - 1]
            alive = out.get(team_id) == None
            name = nick_of(team_id, "", teams)
            x = [PAD, 68, 130][i]
            team_cell(c, x, ROW_Y[j], s, team_id if alive else OUT, name, "4x7", INK if alive else DIM, 46)
            if not alive:
                strike(c, x, ROW_Y[j], name, "4x7", 46)

def series_wait(c, seeds, out, start, teams):
    rows = []
    left = 0
    for lg in ["AL", "NL"]:
        row = []
        ids = by_seed(seeds[lg])
        for i in range(len(ids)):
            alive = out.get(ids[i]) == None
            left += 1 if alive else 0
            row.append([i + 1, ids[i], abbr_of(ids[i], "", teams), alive])
        rows.append(row)
    field_twelve(c, "WORLD SERIES: " + str(left) + " LEFT", start, rows)

# ---------- page 1: my team ----------

TEAM_IDS = {
    "Angels": 108, "Astros": 117, "Athletics": 133, "Blue Jays": 141, "Braves": 144, "Brewers": 158,
    "Cardinals": 138, "Cubs": 112, "D-backs": 109, "Dodgers": 119, "Giants": 137, "Guardians": 114,
    "Mariners": 136, "Marlins": 146, "Mets": 121, "Nationals": 120, "Orioles": 110, "Padres": 135,
    "Phillies": 143, "Pirates": 134, "Rangers": 140, "Rays": 139, "Red Sox": 111, "Reds": 113,
    "Rockies": 115, "Royals": 118, "Tigers": 116, "Twins": 142, "White Sox": 145, "Yankees": 147,
}

ORDINAL = ["", "1ST", "2ND", "3RD", "4TH", "5TH"]

def days_of(d):
    return days_from_civil(int(d[0:4]), int(d[5:7]), int(d[8:10]))

def short_date(d):
    return MONTHS[int(d[5:7]) - 1] + " " + str(int(d[8:10]))

def day_date(d):
    return DAY_NAMES[(days_of(d) + 3) % 7] + " " + short_date(d)

def record(t):
    return str(t.get("wins", 0)) + "-" + str(t.get("losses", 0))

def streak(t):
    return (t.get("streak") or {}).get("streakCode", "-")

def streak_color(sk):
    return GREEN if sk.startswith("W") else (RED if sk.startswith("L") else DIM)

def first_for(games, team_id):
    for g in games:
        if team_id in [side_id(g, "away"), side_id(g, "home")]:
            return g
    return None

def versus(g, team_id, teams):
    home = side_id(g, "home") == team_id
    return ("VS " if home else "AT ") + nick_of(side_id(g, "away" if home else "home"), "", teams)

def game_when(g, today, teams, team_id):
    # "TODAY 7:05P VS RED SOX"; a game a week or more out gives its date
    p = et_parts(g["gameDate"])
    day = "TODAY" if p[0] == today else (p[1] if days_of(p[0]) - days_of(today) < 7 else p[3])
    return day + ("" if is_tbd(g) else " " + p[2]) + " " + versus(g, team_id, teams)

def next_line(g, ctx, today, teams, team_id):
    if g == None:
        return ["", DIM]
    if game_live(g, ctx):
        return ["LIVE NOW " + versus(g, team_id, teams), LIVE]
    w = game_when(g, today, teams, team_id)
    return [w, GREEN] if w.startswith("TODAY") else ["NEXT: " + w, DIM]

def opener_in(m):
    # days until the opening day MLB still lists; 0 once it has passed
    if m["next_start"] == "":
        return 0
    return max(0, days_of(m["next_start"]) - days_of(m["today"]))

def opener_text(m, n):
    return "OPENER " + day_date(m["next_start"])[4:] + ": " + str(n) + (" DAY" if n == 1 else " DAYS")

def lockout_line(c, day):
    # one centered red line; a three-digit day still fits
    a = "LOCKOUT"
    b = "DAY " + str(day)
    w1 = c.text_width(a, "10x10")
    x0 = (c.width - w1 - 18 - c.text_width(b, "10x10")) // 2
    c.text(a, x0, 20, font = "10x10", color = RED)
    c.rect(x0 + w1 + 6, 24, x0 + w1 + 11, 25, fill = RED)
    c.text(b, x0 + w1 + 18, 20, font = "10x10", color = RED)

def team_card(c, m, lg, team_id, teams, meta, meta_color, rec, rec_color, seed, rows):
    # name and record up top, then two lines of what matters right now
    n = opener_in(m) if m["lock"] > 0 else 0
    if n > 0:
        meta, meta_color = [opener_text(m, n), GREEN]
    top(c, lg, "MY TEAM", meta, meta_color)
    tile(c, PAD, 8, 10, team_id, str(seed) if seed > 0 else "")
    c.text(nick_of(team_id, "", teams), 18, 8, font = "10x10", color = INK)
    c.text(rec, 186, 8, font = "10x10", color = rec_color, align = "right")
    if m["lock"] > 0:
        return lockout_line(c, m["lock"])
    for i in range(len(rows)):
        left, right = rows[i]
        y = 20 + 6 * i
        text = clip(c, left[0], "4x5", 180)
        c.text(text, PAD, y, font = "4x5", color = left[1])
        if right[0] != "" and c.text_width(text, "4x5") + c.text_width(right[0], "4x5") + 8 <= 180:
            c.text(right[0], 186, y, font = "4x5", color = right[1], align = "right")

def games_back(t, div):
    if tid(div[0]) == tid(t):
        lead = division_lead(div)[0]
        return "TIED FOR 1ST" if lead == "TIED" else "LEAD BY " + trim(lead[1:])
    gb = trim(str(t.get("divisionGamesBack", t.get("gamesBack", "-"))))
    if gb in ("-", "", "0"):
        return "TIED FOR 1ST"
    return gb + (" GAME BACK" if gb == "1" else " GAMES BACK")

def trim(n):
    return n[:-2] if n.endswith(".0") else n

def team_season(c, ctx, m, team_id, teams):
    # the regular season; returns False when the standings have no such team
    data = load_race(ctx, m)
    if data == None:
        return False
    sh = data["sh"]
    div = division_of(sh, team_id)
    if len(div) == 0:
        return False
    t = [x for x in div if tid(x) == team_id][0]
    lg = "AL" if team_id in [tid(x) for x in sh["league"]["AL"]] else "NL"
    seed = 0
    seeds = seeds_for(sh, lg)
    for i in range(len(seeds)):
        if tid(seeds[i]) == team_id:
            seed = i + 1
    sk = streak(t)
    gb = games_back(t, div)
    upcoming = None
    for g in team_games(m, team_id):
        if not game_done(g, ctx):
            upcoming = g
            break
    nxt = next_line(upcoming, ctx, m["today"], teams, team_id)
    row1 = [[gb, INK], ["LAST 10: " + last_ten(t) + "   " + sk, streak_color(sk)]]
    row2 = [nxt, ["", DIM]]
    rec_color = INK
    if data["numbers"]:
        status = playoff_status(t, wc_teams(sh, lg), div, data["h2h"]) if len(sh["league"][lg]) > 5 else ["-", DIM]
        ds = division_status(t, div, data["h2h"])
        row2 = [nxt, [sk, streak_color(sk)]]
        if t.get("divisionChamp", False):
            row1 = [["WON THE " + division_name(sh, team_id), GREEN], [gb, DIM]]
        elif t.get("clinched", False) or status[0] == "IN":
            row1 = [["CLINCHED A PLAYOFF SPOT", GREEN], [gb, DIM]]
        elif status[0] == "E":
            row1 = [["OUT OF THE PLAYOFF RACE", RED], ["LAST 10: " + last_ten(t), DIM]]
            rec_color = DIM
        else:
            first = tid(div[0]) == team_id
            # wc_teams leaves out division leaders, so a leader is measured by its division number
            left = ["DIVISION MAGIC # " + ds[0], GREEN] if first else (["OUT IN THE DIVISION", RED] if ds[0] == "E" else ["DIVISION E# " + ds[0], RED])
            right = [gb, INK] if first else ["PLAYOFF " + ("MAGIC # " if status[1] == GREEN else "E# ") + status[0], status[1]]
            row1 = [left, right]
    place = ORDINAL[min(5, rank(t, "divisionRank"))] + " IN " + division_name(sh, team_id)
    team_card(c, m, lg, team_id, teams, place, INK, record(t), rec_color, seed, [row1, row2])
    edges(c, lg)
    return True

def ended(res, champ, lg):
    # how last season finished, in a few words
    if champ:
        return "WON IT ALL"
    if len(res) == 0:
        return "MISSED PLAYOFFS"
    return {"F": "LOST IN WILD CARD", "D": "LOST IN THE " + lg + "DS", "L": "LOST IN THE " + lg + "CS", "W": "LOST WORLD SERIES"}[res[-1]["round"]]

def team_opening(c, ctx, m, team_id, teams):
    last = m["last"]
    if last["rec"].get(team_id) == None:
        return False
    lg = last["league"][team_id]
    w = 0
    l = 0
    upcoming = None
    done = None
    for g in m["opener"]:
        if team_id not in [side_id(g, "away"), side_id(g, "home")]:
            continue
        if game_done(g, ctx):
            done = g
            mine = "home" if side_id(g, "home") == team_id else "away"
            if g["teams"][mine].get("isWinner", False):
                w += 1
            else:
                l += 1
        elif upcoming == None:
            upcoming = g
    row1 = [next_line(upcoming, ctx, m["today"], teams, team_id), ["", DIM]]
    if done != None:
        row1[1] = ["WON THE OPENER", GREEN] if w > 0 else ["LOST THE OPENER", RED]
    row2 = [["LAST YEAR: " + last["rec"][team_id] + ", " + ended(last["results"].get(team_id, []), team_id == last["champ"], lg), DIM], ["", DIM]]
    team_card(c, m, lg, team_id, teams, "OPENING DAY", GREEN, str(w) + "-" + str(l), INK, 0, [row1, row2])
    edges(c, lg)
    return True

def series_word(r, lg):
    name = {"F": "WILD CARD SERIES", "D": lg + "DS", "L": lg + "CS", "W": "WORLD SERIES"}[r["round"]]
    if r["won"]:
        return ["WON " + name, GREEN]
    return ["LOST " + name + (" " + str(r["w"]) + "-" + str(r["l"]) if r["round"] != "F" else ""), RED]

def team_post(c, ctx, m, team_id, teams):
    last = m["last"]
    if last["rec"].get(team_id) == None:
        return False
    lg = last["league"][team_id]
    seed = seed_in(last["seeds"], lg, team_id)
    rec = last["rec"][team_id]
    res = last["results"].get(team_id, [])
    cur = None
    for st in last["sts"]:
        if st["winner"] == None and st["high"] != None and team_id in [st["high"]["id"], st["low"]["id"]]:
            cur = st
    lost = len(res) > 0 and not res[-1]["won"]
    over = lost or (seed == 0 and last["ready"]) or last["champ"] != 0
    if over:
        champ = team_id == last["champ"]
        if champ:
            ws = res[-1]
            rows = [[["BEAT " + nick_of(ws["opp"], "", teams) + " " + str(ws["w"]) + "-" + str(ws["l"]) + " IN THE WORLD SERIES", AMBER], ["", DIM]]]
            others = [nick_of(r["opp"], "", teams) + " " + str(r["w"]) + "-" + str(r["l"]) for r in res[:-1]]
            rows.append([["ALSO BEAT " + ", ".join(others), DIM], ["", DIM]])
        elif len(res) == 0:
            rows = [[["MISSED THE PLAYOFFS", RED], ["", DIM]]]
        elif len(res) == 1:
            bye = [["FIRST-ROUND BYE", GREEN], series_word(res[0], lg)] if seed < 3 else [series_word(res[0], lg), ["", DIM]]
            rows = [bye]
        else:
            rows = [[series_word(res[-2], lg), series_word(res[-1], lg)]]
        meta = ["WORLD CHAMPIONS", AMBER] if champ else ["SEASON OVER", DIM]
        opener = first_for(m["opener"], team_id) if m["winter"] else None
        if m["winter"]:
            meta = [str(m["season"]) + (" CHAMPIONS" if champ else " FINAL"), AMBER if champ else DIM]
        if opener != None:
            p = et_parts(opener["gameDate"])
            away = days_of(p[0]) - days_of(m["today"])
            line = p[3] + ("" if is_tbd(opener) else ", " + p[2]) + " " + versus(opener, team_id, teams)
            rows = [rows[0], [[line, DIM], [str(away) + (" DAY AWAY" if away == 1 else " DAYS AWAY"), GREEN]]]
        elif len(rows) == 1:
            rows.append([["FINISHED " + last["place"][team_id], DIM], [str(seed) + " SEED" if seed > 0 else "", DIM]])
        team_card(c, m, lg, team_id, teams, meta[0], meta[1], rec, INK if champ else DIM, seed, rows)
        edges(c, lg)
        return True
    if cur == None:
        # between rounds, before the next series is posted, or before the bracket is
        nxt = {"F": "DIVISION SERIES", "D": "CHAMPIONSHIP SERIES", "L": "WORLD SERIES"}.get(res[-1]["round"] if len(res) > 0 else "", "POSTSEASON")
        row = [series_word(res[-1], lg), ["", DIM]] if len(res) > 0 else [["FINISHED " + last["place"][team_id], INK], ["", DIM]]
        team_card(c, m, lg, team_id, teams, nxt, INK, rec, INK, seed, [row, [["NEXT SERIES NOT SET YET" if seed > 0 else "", DIM], ["", DIM]]])
        edges(c, lg)
        return True
    opp = cur["low"] if cur["high"]["id"] == team_id else cur["high"]
    w = cur["wins"].get(team_id, 0)
    l = cur["wins"].get(opp["id"], 0)
    need = cur["need"]
    if is_team(opp["id"]):
        vs = "VS " + nick_of(opp["id"], opp["name"], teams)
    elif cur["round"] == "D" and seed in (1, 2):
        ids = by_seed(last["seeds"][lg])
        spot = open_spot(ids, losers(last["sts"]), 4 if seed == 1 else 3, 5 if seed == 1 else 6, teams)
        vs = "VS " + (spot if type(spot) == "string" else nick_of(spot[1], "", teams))
    else:
        vs = "OPPONENT NOT SET"
    if w + l == 0:
        if len(res) > 0:
            r = res[-1]
            note = [("SWEPT " if r["l"] == 0 else "BEAT ") + nick_of(r["opp"], "", teams) + " " + str(r["w"]) + "-" + str(r["l"]), GREEN]
        else:
            note = ["FIRST-ROUND BYE", GREEN] if cur["round"] == "D" else ["", DIM]
    elif w == need - 1 and l == need - 1:
        note = ["DECIDING GAME", AMBER]
    elif l == need - 1:
        note = ["MUST WIN", RED]
    elif w == need - 1:
        note = ["1 WIN AWAY", GREEN]
    else:
        note = [("WON" if cur["last"] == team_id else "LOST") + " GAME " + str(w + l), GREEN if cur["last"] == team_id else RED]
    g = cur["next"]
    line = ["", DIM]
    if g != None:
        if cur["live"] != None:
            line = ["LIVE NOW: GAME " + str(w + l + 1), LIVE]
        elif is_team(opp["id"]):
            line = next_line(g, ctx, m["today"], teams, team_id)
        else:
            line = ["STARTS " + et_parts(g["gameDate"])[3], DIM]
    team_card(c, m, lg, team_id, teams, ROUND_NAMES[cur["round"]], INK, str(w) + "-" + str(l), LEADING if w > l else (DIM if l > w else INK), seed, [[[vs, INK], note], [line, ["BEST OF " + str(need * 2 - 1), DIM]]])
    edges(c, lg)
    return True

# ---------- page 1: no team picked ----------

def intro(c, ctx):
    c.clear()
    m = load_mode(ctx)
    if m == None:
        intro_card(c, "MLB " + str(ctx.now.year), "PLAYOFFS", "IF SEASON ENDED TODAY", DIM)
        return edges(c, "MLB")
    teams = team_info()
    team_id = TEAM_IDS.get(ctx.inputs.get("team", "None"), 0)
    if team_id != 0:
        page = {"opening": team_opening, "post": team_post}.get(m["stage"], team_season)
        if m["stage"] != "race" and m["stage"] != "early" and m["last"] == None:
            pass
        elif page(c, ctx, m, team_id, teams):
            return
    season = str(m["season"])
    if m["stage"] == "opening":
        first, _ = slate_games(m)
        sub = "THE FIRST DAY OF THE SEASON"
        if first != None and not game_done(first, ctx):
            p = et_parts(first["gameDate"])
            sub = nick_of(side_id(first, "away"), "", teams) + " AT " + nick_of(side_id(first, "home"), "", teams) + (" LIVE NOW" if game_live(first, ctx) else (" TODAY, " if p[0] == m["today"] else " " + p[1] + ", ") + p[2])
        elif first != None:
            sub = "FULL SCHEDULE TODAY" if m["slate_day"] == m["today"] else "FULL SCHEDULE " + day_date(m["slate_day"])
        intro_card(c, "MLB " + season, "OPENING DAY", sub, GREEN)
    elif m["stage"] == "early":
        intro_card(c, "MLB " + season, "STANDINGS", "THE PLAYOFF PICTURE STARTS MAY 1", DIM)
    elif m["stage"] == "race":
        d = m["dates"]
        if d["half1"] != "" and d["half1"] < m["today"] and m["today"] < d["half2"]:
            intro_card(c, "MLB " + season, "PLAYOFF PICTURE", "ALL-STAR BREAK: GAMES RESUME " + day_date(d["half2"]), GREEN)
        else:
            intro_card(c, "MLB " + season, "PLAYOFF PICTURE", "IF THE SEASON ENDED TODAY", DIM)
    elif m["lock"] > 0:
        n = opener_in(m)
        top(c, "MLB", season + " FINAL", opener_text(m, n) if n > 0 else "", GREEN)
        c.text("PLAYOFF PICTURE", 96, 8, font = "10x10", color = INK, align = "center")
        lockout_line(c, m["lock"])
    elif m["last"] != None and m["last"]["champ"] != 0:
        n = days_of(m["next_start"]) - days_of(m["today"]) if m["winter"] and m["next_start"] != "" else 0
        intro_card(c, season if n > 0 else "MLB " + season, "CHAMPIONS", nick_of(m["last"]["champ"], "", teams) + " WIN THE WORLD SERIES", AMBER)
        if n > 0:
            c.text(("OPENING DAY IN " if n < 100 else "OPENING DAY: ") + str(n) + (" DAY" if n == 1 else " DAYS"), 186, 1, font = "4x5", color = GREEN, align = "right")
    else:
        intro_card(c, "MLB " + season, "POSTSEASON", "THE ROAD TO THE WORLD SERIES", DIM)
    edges(c, "MLB")

# ---------- page dispatch ----------

def post_page(c, ctx, m, lg, rnd):
    teams = team_info()
    last = m["last"]
    if last == None:
        header(c, lg if lg != "" else "MLB", ROUND_NAMES[rnd])
        return offline(c)
    seeds = last["seeds"]
    sts = [st for st in last["sts"] if st["round"] == rnd and (lg == "" or st["league"] == lg)]
    out = losers(last["sts"])
    if rnd == "W":
        if not both_known(sts):
            return series_wait(c, seeds, out, round_start(sts), teams)
        top(c, "MLB", "WORLD SERIES", "BEST OF 7")
        return series_board(c, ctx, m, sts[0], "", teams, seeds)
    ids = by_seed(seeds[lg])
    if rnd != "F" and not both_known(sts) and len(ids) == 6:
        if rnd == "D":
            return division_wait(c, m, lg, sts, ids, out, teams)
        return pennant_wait(c, lg, ids, out, round_start(sts), teams)
    header(c, lg, ROUND_NAMES[rnd], "BEST OF " + {"F": "3", "D": "5", "L": "7"}[rnd])
    if len(sts) == 0:
        return message(c, "NOT SET YET", "BRACKET FILLS IN AS SERIES END", INK)
    if rnd == "L":
        return series_board(c, ctx, m, sts[0], lg, teams, seeds)
    series_rows(c, ctx, m, sts, lg, rnd, teams, seeds)

def slot_page(c, ctx, slot):
    # slots 0-6 are pages 2-8; returns the border color's league
    m = load_mode(ctx)
    lg = ["AL", "AL", "AL", "NL", "NL", "NL", "MLB"][slot]
    if m == None:
        header(c, "AL" if lg == "MLB" else lg, "PLAYOFFS")
        offline(c)
        return lg
    if m["stage"] == "post":
        post_page(c, ctx, m, "" if slot == 6 else lg, ["F", "D", "L", "F", "D", "L", "W"][slot])
        return lg
    teams = team_info()
    if m["stage"] == "opening":
        if m["last"] == None:
            top(c, "MLB", "OPENING DAY")
            offline(c)
            return "MLB"
        if slot == 0:
            open_first(c, ctx, m, teams)
        elif slot < 3:
            open_slate(c, ctx, m, teams, slot - 1)
        elif slot < 5:
            open_last(c, m, teams, ["AL", "NL"][slot - 3])
            return ["AL", "NL"][slot - 3]
        elif slot == 5:
            open_champ(c, ctx, m, teams)
        else:
            open_dates(c, m)
        return "MLB"
    if m["stage"] == "early":
        recs = standings(m["season"], m["today"])
        if recs == None:
            top(c, lg, "STANDINGS")
            offline(c)
            return lg
        if slot == 6:
            early_field(c, shape(recs), teams)
        else:
            early_division(c, m, shape(recs), teams, DIVISIONS[slot])
        return lg
    data = load_race(ctx, m)
    if data == None:
        top(c, lg, "PLAYOFFS")
        offline(c)
    elif slot == 6:
        race_divisions(c, data, teams)
    elif slot % 3 == 0:
        race_field(c, data, lg, teams)
    elif slot % 3 == 1:
        race_matchups(c, data, lg, teams)
    else:
        race_wildcard(c, data, lg, teams)
    return lg

def show(c, ctx, slot):
    c.clear()
    edges(c, slot_page(c, ctx, slot))

def al1(c, ctx):
    show(c, ctx, 0)

def al2(c, ctx):
    show(c, ctx, 1)

def al3(c, ctx):
    show(c, ctx, 2)

def nl1(c, ctx):
    show(c, ctx, 3)

def nl2(c, ctx):
    show(c, ctx, 4)

def nl3(c, ctx):
    show(c, ctx, 5)

def final(c, ctx):
    show(c, ctx, 6)
