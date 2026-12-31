# Game Lock - your team, and only your team, on a 64x32 GLANCE panel.
#
# LOCK mode pins one NFL game; ROTATE cycles up to three picked teams, one
# game per page (g1-g3). The party page watches every tracked game: when a
# tracked team scores, it flashes a celebration naming the scorer; otherwise
# it shows the last score, the next kickoff, or a splash.
#
# Data: ESPN's public scoreboard + summary feeds (no key). Every page makes
# the same scoreboard request (ttl 45s), so one render fetches once and the
# pages agree. Summary feeds are fetched only for games that are live or
# final, one per tracked game at most.
#
# Team logos are bundled PNG assets (ESPN scoreboard art, pre-sized):
# assets/logos/<abbr>.png (16x12) for game rows and
# assets/logos-big/<abbr>.png (22x16) for the pregame face-off and the
# victory screen. The runtime hands http.get bodies back as text, so a
# fetched image can never be drawn; bundled assets are the only route.
# If either team in a game has no bundled logo, that game page falls
# back to the original text-only layout, pixel for pixel.
#
# Playoff lines on final screens come only from ESPN's standings feed:
# the published playoffSeed stat and the clincher marker, never from
# any math of our own. When ESPN publishes nothing, no line appears.
#
# More published-data-only features, all from the same feeds:
# - Timeouts remaining ride the scoreboard situation object
#   (homeTimeouts / awayTimeouts) and draw as pips beside each row;
#   no situation, no pips.
# - Safeties are detected from the scoring play's published
#   scoringType ("safety") and get a referee celebration.
# - The next-game line on finals is read from ESPN's following-week
#   scoreboard; a TBD or unpublished opponent simply yields no line.
# - Pregame records come from the scoreboard's own records field;
#   the injury line and the stats pages come from the summary
#   payload's injuries and boxscore sections. Challenges remaining
#   are NOT shown: no ESPN payload publishes a per-team challenge
#   count (only play-by-play text mentions them), and this app does
#   not infer counts from prose.
#
# DEMO / DEMO TD screens use embedded sample data and never touch the
# network; every demo page is tagged DEMO in the corner.

SB_URL = "https://site.api.espn.com/apis/site/v2/sports/football/nfl/scoreboard"
SUM_URL = "https://site.api.espn.com/apis/site/v2/sports/football/nfl/summary?event="
STD_URL = "https://site.api.espn.com/apis/v2/sports/football/nfl/standings"
TTL = 45

TEAMS = ["ARI", "ATL", "BAL", "BUF", "CAR", "CHI", "CIN", "CLE", "DAL", "DEN",
         "DET", "GB", "HOU", "IND", "JAX", "KC", "LAC", "LAR", "LV", "MIA",
         "MIN", "NE", "NO", "NYG", "NYJ", "PHI", "PIT", "SEA", "SF", "TB",
         "TEN", "WSH"]

LOGOS = {
    "ARI": "assets/logos/ari.png", "ATL": "assets/logos/atl.png",
    "BAL": "assets/logos/bal.png", "BUF": "assets/logos/buf.png",
    "CAR": "assets/logos/car.png", "CHI": "assets/logos/chi.png",
    "CIN": "assets/logos/cin.png", "CLE": "assets/logos/cle.png",
    "DAL": "assets/logos/dal.png", "DEN": "assets/logos/den.png",
    "DET": "assets/logos/det.png", "GB": "assets/logos/gb.png",
    "HOU": "assets/logos/hou.png", "IND": "assets/logos/ind.png",
    "JAX": "assets/logos/jax.png", "KC": "assets/logos/kc.png",
    "LAC": "assets/logos/lac.png", "LAR": "assets/logos/lar.png",
    "LV": "assets/logos/lv.png", "MIA": "assets/logos/mia.png",
    "MIN": "assets/logos/min.png", "NE": "assets/logos/ne.png",
    "NO": "assets/logos/no.png", "NYG": "assets/logos/nyg.png",
    "NYJ": "assets/logos/nyj.png", "PHI": "assets/logos/phi.png",
    "PIT": "assets/logos/pit.png", "SEA": "assets/logos/sea.png",
    "SF": "assets/logos/sf.png", "TB": "assets/logos/tb.png",
    "TEN": "assets/logos/ten.png", "WSH": "assets/logos/wsh.png",
}

LOGOS_BIG = {
    "ARI": "assets/logos-big/ari.png", "ATL": "assets/logos-big/atl.png",
    "BAL": "assets/logos-big/bal.png", "BUF": "assets/logos-big/buf.png",
    "CAR": "assets/logos-big/car.png", "CHI": "assets/logos-big/chi.png",
    "CIN": "assets/logos-big/cin.png", "CLE": "assets/logos-big/cle.png",
    "DAL": "assets/logos-big/dal.png", "DEN": "assets/logos-big/den.png",
    "DET": "assets/logos-big/det.png", "GB": "assets/logos-big/gb.png",
    "HOU": "assets/logos-big/hou.png", "IND": "assets/logos-big/ind.png",
    "JAX": "assets/logos-big/jax.png", "KC": "assets/logos-big/kc.png",
    "LAC": "assets/logos-big/lac.png", "LAR": "assets/logos-big/lar.png",
    "LV": "assets/logos-big/lv.png", "MIA": "assets/logos-big/mia.png",
    "MIN": "assets/logos-big/min.png", "NE": "assets/logos-big/ne.png",
    "NO": "assets/logos-big/no.png", "NYG": "assets/logos-big/nyg.png",
    "NYJ": "assets/logos-big/nyj.png", "PHI": "assets/logos-big/phi.png",
    "PIT": "assets/logos-big/pit.png", "SEA": "assets/logos-big/sea.png",
    "SF": "assets/logos-big/sf.png", "TB": "assets/logos-big/tb.png",
    "TEN": "assets/logos-big/ten.png", "WSH": "assets/logos-big/wsh.png",
}

WHITE = "#FFFFFF"
DIM = "#7A7A7A"
FAINT = "#3A3A3A"
GOLD = "#FFC72C"
RED = "#FF4040"

# Layout (64x32). Team rows are 6x8 at y=2 (away) and y=13 (home); the
# score ends at x=38, the possession dot sits at x=40-42, and the status
# block lives right of the divider at x=43; bottom line is 4x5 y=25.
ABBR_X = 2
SCORE_R = 39
DOT_X = 40
DIV_X = 43
STAT_X = 45
RIGHT = 63
BOT_Y = 25
BOT_W = 62

SAFE = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:/-+#()"

# Kickoff timezone conversion: ESPN publishes kickoffs in Eastern
# time. The panel owner picks a US zone in the settings and pregame
# times are converted from the event's UTC date into that zone.
# [standard offset hours, standard abbr, daylight abbr]; HT never
# observes DST, so its two abbreviations match.
ZONES = {
    "ET": [-5, "EST", "EDT"],
    "CT": [-6, "CST", "CDT"],
    "MT": [-7, "MST", "MDT"],
    "PT": [-8, "PST", "PDT"],
    "AKT": [-9, "AKST", "AKDT"],
    "HT": [-10, "HST", "HST"],
}
DAY_NAMES = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]

# ================================================================ demo data
# ESPN-shaped, minimal. DEMO: live GB @ CHI, Q3 4:12, GB's last TD is stale
# (9:32 of Q3, >5 min of game clock ago) so the party page shows LAST SCORE.
# DEMO TD: GB scores with 2:16 left in Q4, panel time 1:16 - a fresh
# celebration, about a minute old on the game clock.

def demo_event(id, period, clock, detail, a_score, h_score, sit, poss):
    return {
        "id": id, "state": "in", "period": period, "clock": clock,
        "detail": detail, "halftime": False, "week": 17, "stype": 2,
        "away": {"abbr": "GB", "id": "9", "score": a_score, "color": "204e32",
                 "record": "8-6", "winner": False},
        "home": {"abbr": "CHI", "id": "3", "score": h_score, "color": "0b162a",
                 "record": "11-3", "winner": False},
        "sit": sit, "poss": poss, "to": None,
    }

DEMO_EVENTS = {
    "DEMO": demo_event("demo1", 3, "4:12", "4:12 - 3RD", "19", "21",
                       "2ND AND 7 AT CHI 35", "GB"),
    "DEMO TD": demo_event("demo2", 4, "1:16", "1:16 - 4TH", "26", "21",
                          "", ""),
}

DEMO_PLAYS = {
    "demo1": [{"kind": "TD", "team": "GB", "period": 3, "secs": 572,
               "away": 19, "home": 21, "surname": "WILLIAMS", "yards": "14",
               "how": "PASS"}],
    "demo2": [{"kind": "TD", "team": "GB", "period": 4, "secs": 136,
               "away": 26, "home": 21, "surname": "WILLIAMS", "yards": "14",
               "how": "PASS"}],
}

# ================================================================ inputs

def load_env(ctx):
    screen = clean(ctx.inputs.get("screen", "LIVE"), 10).upper()
    if screen not in ["DEMO", "DEMO TD"]:
        screen = "LIVE"
    mode = clean(ctx.inputs.get("mode", "LOCK"), 10).upper()
    if mode != "ROTATE":
        mode = "LOCK"
    team = clean(ctx.inputs.get("team", "GB"), 4).upper()
    if team not in TEAMS:
        team = "GB"
    tz = clean(ctx.inputs.get("tz", "ET"), 4).upper()
    if tz not in ZONES:
        tz = "ET"
    teams = [team]
    if mode == "ROTATE":
        raw = ctx.inputs.get("teams", "")
        parts = raw if type(raw) == "list" else str(raw).split(",")
        picked = []
        for p in parts:
            t = clean(p, 4).strip().upper()
            if t in TEAMS and t not in picked:
                picked.append(t)
        if len(picked) > 0:
            teams = picked[:3]
    return {"screen": screen, "demo": screen != "LIVE", "mode": mode,
            "team": team, "teams": teams, "tz": tz}

# ================================================================ data

def fetch_json(url, ttl = TTL):
    resp = http.get(url, ttl_seconds = ttl)
    if type(resp) != "dict":
        return None
    if resp["status_code"] != 200:
        return None
    j = resp["json"]
    if type(j) != "dict":
        return None
    return j

def fetch_board(url, ttl):
    # Parse one scoreboard payload into {"events", "week", "stype"}.
    j = fetch_json(url, ttl)
    if j == None:
        return None
    raw = j.get("events")
    if type(raw) != "list":
        return None
    week = 0
    wk = j.get("week")
    if type(wk) == "dict" and type(wk.get("number")) == "int":
        week = wk["number"]
    stype = 0
    sea = j.get("season")
    if type(sea) == "dict" and type(sea.get("type")) == "int":
        stype = sea["type"]
    events = []
    for e in raw:
        ev = norm_event(e, week, stype)
        if ev != None:
            events.append(ev)
    return {"events": events, "week": week, "stype": stype}

def load_board(env):
    # Returns {"events": [...], "week": int, "stype": int} or None when
    # the feed is down.
    if env["demo"]:
        return {"events": [DEMO_EVENTS[env["screen"]]], "week": 17, "stype": 2}
    return fetch_board(SB_URL, TTL)

def norm_event(e, week, stype = 0):
    if type(e) != "dict":
        return None
    es = e.get("season")
    if type(es) == "dict" and type(es.get("type")) == "int":
        stype = es["type"]
    ew = e.get("week")
    if type(ew) == "dict" and type(ew.get("number")) == "int":
        week = ew["number"]
    comps = e.get("competitions")
    if type(comps) != "list" or len(comps) == 0:
        return None
    comp = comps[0]
    if type(comp) != "dict":
        return None
    status = comp.get("status")
    if type(status) != "dict" or type(status.get("type")) != "dict":
        status = e.get("status")
    if type(status) != "dict":
        return None
    # The status type dict gets its own name: this function also
    # carries the season type in `stype`, and rebinding it here once
    # silently turned every event's "stype" into the status dict -
    # which left the playoff next-opponent lookup comparing a dict
    # to 3 and never running.
    sty = status.get("type")
    if type(sty) != "dict":
        return None
    state = str(sty.get("state") or "")
    if state not in ["pre", "in", "post"]:
        return None
    sides = {}
    for cp in as_list(comp.get("competitors")):
        side = norm_side(cp)
        if side == None:
            continue
        ha = str(cp.get("homeAway") or "")
        if ha == "away" and "away" not in sides:
            sides["away"] = side
        elif ha == "home" and "home" not in sides:
            sides["home"] = side
        elif "home" not in sides:
            sides["home"] = side
        elif "away" not in sides:
            sides["away"] = side
    if "home" not in sides or "away" not in sides:
        return None
    period = status.get("period")
    if type(period) != "int":
        period = 0
    sit = ""
    poss = ""
    to = None
    s = comp.get("situation")
    if type(s) == "dict":
        sit = clean(str(s.get("downDistanceText") or ""), 40)
        pid = str(s.get("possession") or "")
        if pid != "":
            for k in ["away", "home"]:
                if sides[k]["id"] == pid:
                    poss = sides[k]["abbr"]
        # Timeouts remaining ride the same situation object during live
        # games (verified against ESPN's live payloads); pre and post
        # payloads carry no situation, so the pips simply never draw.
        ht = s.get("homeTimeouts")
        at = s.get("awayTimeouts")
        if type(ht) == "int" and type(at) == "int":
            to = {"home": ht, "away": at}
    detail = clean(str(sty.get("detail") or ""), 40)
    short = clean(str(sty.get("shortDetail") or ""), 40)
    return {
        "id": str(e.get("id") or ""),
        "date": str(e.get("date") or ""),
        "state": state,
        "stype": stype,
        "period": period,
        "clock": str(status.get("displayClock") or ""),
        "detail": detail if detail != "" else short,
        "halftime": "HALF" in detail.upper() or "HALF" in short.upper(),
        "week": week,
        "away": sides["away"],
        "home": sides["home"],
        "sit": sit,
        "poss": poss,
        "to": to,
    }

def norm_side(cp):
    if type(cp) != "dict":
        return None
    t = cp.get("team")
    if type(t) != "dict":
        return None
    abbr = clean(str(t.get("abbreviation") or ""), 4).upper()
    if abbr == "":
        return None
    record = ""
    recs = cp.get("records")
    if type(recs) == "list" and len(recs) > 0 and type(recs[0]) == "dict":
        record = clean(str(recs[0].get("summary") or ""), 10)
    return {
        "abbr": abbr,
        "id": str(t.get("id") or ""),
        "score": str(cp.get("score") if cp.get("score") != None else ""),
        "color": str(t.get("color") or ""),
        "record": record,
        "winner": str(cp.get("winner")).lower() == "true",
    }

def find_event(board, abbr):
    for ev in board["events"]:
        if ev["away"]["abbr"] == abbr or ev["home"]["abbr"] == abbr:
            return ev
    return None

def load_plays(env, event):
    # Scoring plays for one game, oldest first. Demo data is embedded; live
    # summaries are fetched only for games under way or final.
    if env["demo"]:
        return DEMO_PLAYS.get(event["id"], [])
    if event["state"] not in ["in", "post"] or event["id"] == "":
        return []
    j = fetch_json(SUM_URL + event["id"])
    if j == None:
        return []
    raw = j.get("scoringPlays")
    if type(raw) != "list":
        return []
    out = []
    for p in raw:
        np = norm_play(p)
        if np != None:
            out.append(np)
    return out

def norm_play(p):
    if type(p) != "dict":
        return None
    team = p.get("team")
    tabbr = ""
    if type(team) == "dict":
        tabbr = clean(str(team.get("abbreviation") or ""), 4).upper()
    # Kind comes from the play's published scoringType ("touchdown",
    # "field-goal", "safety") - it classifies every scoring play,
    # including defensive touchdowns whose play-type abbreviation is
    # not TD (a fumble recovery in the end zone arrives as "SFOP"
    # and used to be dropped entirely). The play-type abbreviation
    # and text are the fallback if scoringType is ever absent.
    sname = ""
    st = p.get("scoringType")
    if type(st) == "dict":
        sname = str(st.get("name") or "")
    ty = p.get("type")
    tk = ""
    tt = ""
    if type(ty) == "dict":
        tk = clean(str(ty.get("abbreviation") or ""), 6).upper()
        tt = clean(str(ty.get("text") or ""), 20).upper()
    kind = ""
    if sname == "touchdown" or tk == "TD":
        kind = "TD"
    elif sname == "field-goal" or tk == "FG":
        kind = "FG"
    elif sname == "safety" or tk == "SF" or tt == "SAFETY":
        kind = "SAFETY"
    if kind == "":
        return None
    period = 0
    per = p.get("period")
    if type(per) == "dict" and type(per.get("number")) == "int":
        period = per["number"]
    secs = 0
    clk = p.get("clock")
    if type(clk) == "dict" and type(clk.get("value")) in ["int", "float"]:
        secs = int(clk["value"])
    away = p.get("awayScore")
    home = p.get("homeScore")
    if kind == "SAFETY":
        sn = safety_short(str(p.get("text") or ""), tabbr)
        yd = ""
        how = ""
    else:
        sn, yd, how = play_short(str(p.get("text") or ""), kind)
    return {
        "kind": kind, "team": tabbr, "period": period, "secs": secs,
        "away": away if type(away) == "int" else 0,
        "home": home if type(home) == "int" else 0,
        "surname": sn, "yards": yd, "how": how,
    }

# Credited player for a safety, from ESPN's own scoring-play text:
# "Alex Singleton Safety" names the tackler outright, "Jared Goff
# Sacked by Za'Darius Smith in the endzone for Safety" names him
# after SACKED BY, and "Team Safety" names nobody - then the credit
# goes to the scoring team's defence. Any other shape yields "" and
# the celebration carries the headline alone; nothing is guessed.
def safety_short(text, abbr):
    t = clean(text, 80)
    toks = t.split(" ")
    if t == "TEAM SAFETY" or len(toks) == 0:
        return abbr + " DEF" if abbr != "" else ""
    if "SACKED BY" in t:
        seg = toks[toks.index("BY") + 1:]
        if "IN" in seg:
            seg = seg[:seg.index("IN")]
        if len(seg) > 0:
            return seg[len(seg) - 1]
        return ""
    if len(toks) == 3 and toks[2] == "SAFETY":
        return toks[1]
    return ""

# "Savion Williams 14 Yd pass from Jordan Love (kick)" -> WILLIAMS, 14, PASS.
# "Trey Smack 49 Yd Field Goal" -> SMACK, 49, FIELD GOAL.
def play_short(text, kind):
    t = clean(text, 80)
    toks = t.split(" ")
    for i in range(len(toks)):
        if toks[i] == "YD" and i >= 2 and toks[i - 1].isdigit():
            how = toks[i + 1] if i + 1 < len(toks) else ""
            if how == "FIELD":
                how = "FIELD GOAL"
            return toks[i - 2], toks[i - 1], how
    return "", "", kind

def clock_secs(s):
    parts = str(s).split(":")
    if len(parts) != 2 or not parts[0].isdigit() or not parts[1].isdigit():
        return None
    return int(parts[0]) * 60 + int(parts[1])

def play_elapsed(play, event):
    # Seconds of game clock between the play and now, or None if the play
    # cannot be placed (period/clock missing). Periods are 900s.
    if play["period"] <= 0 or event["period"] <= 0:
        return None
    cur = clock_secs(event["clock"])
    if cur == None:
        return None
    return (event["period"] - play["period"]) * 900 + play["secs"] - cur

# ================================================================ playoffs

def find_standing(j, abbr):
    # One team's entry in the standings payload (conferences carry a
    # "standings" block with "entries"), or None.
    for conf in as_list(j.get("children")):
        if type(conf) != "dict":
            continue
        st = conf.get("standings")
        if type(st) != "dict":
            continue
        for ent in as_list(st.get("entries")):
            if type(ent) != "dict":
                continue
            t = ent.get("team")
            if type(t) == "dict" and clean(str(t.get("abbreviation") or ""), 4).upper() == abbr:
                return ent
    return None

def stat_text(stats, name):
    s = stats.get(name)
    if s == None:
        return ""
    return str(s.get("displayValue") or "")

def load_playoff_info(env, ev, abbr):
    # Playoff picture for the tracked team after a final, sourced ONLY
    # from ESPN's published standings: the playoffSeed stat and the
    # clincher marker ("z" = division clinched, "x" = playoff berth
    # clinched, "e" = eliminated), corroborated by the clinch and
    # elimination date stats. Nothing is computed here - no tiebreaker
    # math of our own. If ESPN publishes nothing usable, this returns
    # None and the final screen keeps its usual bottom line.
    #
    # The next opponent is read only from a postseason scoreboard for
    # the following week, and only when the finished game is itself a
    # postseason game; until ESPN replaces the TBD placeholders with
    # real teams, the lookup simply finds no game for the team.
    if env["demo"] or ev["state"] != "post":
        return None
    info = {"seed": "", "status": "", "next": ""}
    j = fetch_json(STD_URL, 3600)
    if j != None:
        ent = find_standing(j, abbr)
        if ent != None:
            stats = {}
            for s in as_list(ent.get("stats")):
                if type(s) == "dict" and str(s.get("name") or "") != "":
                    stats[str(s.get("name"))] = s
            seed = stats.get("playoffSeed")
            if seed != None and type(seed.get("value")) in ["int", "float"] and seed["value"] > 0:
                info["seed"] = clean(stat_text(stats, "playoffSeed"), 4)
            cdv = stat_text(stats, "clincher")
            if cdv == "e" or stat_text(stats, "eliminatedDate") != "":
                info["status"] = "ELIMINATED"
            elif cdv == "z" or stat_text(stats, "clinchDivisionDate") != "":
                info["status"] = "DIV CHAMPS"
            elif cdv == "x" or stat_text(stats, "clinchPlayoffDate") != "":
                info["status"] = "CLINCHED"
    if ev["stype"] == 3 and ev["week"] > 0:
        nb = fetch_board(SB_URL + "?seasontype=3&week=" + str(ev["week"] + 1), 600)
        if nb != None:
            nev = find_event(nb, abbr)
            if nev != None:
                opp = nev["home"] if nev["away"]["abbr"] == abbr else nev["away"]
                if opp["abbr"] in TEAMS:
                    info["next"] = ("AT " if nev["away"]["abbr"] == abbr else "VS ") + opp["abbr"]
    if info["seed"] == "" and info["status"] == "" and info["next"] == "":
        return None
    return info

def playoff_line(c, info):
    # The richest faithful rendering of the published data that fits
    # the 62px bottom line at 4x5; degrades part by part. An eliminated
    # team's seed is meaningless, so ELIMINATED stands alone.
    if info == None:
        return ""
    if info["status"] == "ELIMINATED":
        return "ELIMINATED"
    seed = info["seed"]
    status = info["status"]
    nxt = info["next"]
    cands = []
    if status != "" and seed != "" and nxt != "":
        cands.append(status + " #" + seed + " " + nxt)
    if seed != "" and nxt != "":
        cands.append("SEED " + seed + " " + nxt)
        cands.append("#" + seed + " " + nxt)
    if status != "" and seed != "":
        cands.append(status + " #" + seed)
    if status != "":
        cands.append(status)
    if seed != "":
        cands.append("SEED " + seed)
    for s in cands:
        if c.text_width(s, "4x5") <= BOT_W:
            return s
    return ""

def pint(s):
    return int(s) if str(s).isdigit() else 0

# ================================================================ local kickoff time

def parse_utc(s):
    # "2027-01-05T01:15:00Z" -> [year, month, day, hour, minute], or
    # None when the string is not that shape. ESPN dates are UTC.
    if type(s) != "string" or len(s) < 16:
        return None
    if s[4] != "-" or s[7] != "-" or s[10] != "T" or s[13] != ":":
        return None
    digs = s[0:4] + s[5:7] + s[8:10] + s[11:13] + s[14:16]
    for ch in digs.elems():
        if ch not in "0123456789":
            return None
    return [int(s[0:4]), int(s[5:7]), int(s[8:10]), int(s[11:13]), int(s[14:16])]

def days_from_civil(y, m, d):
    # Days since 1970-01-01 (Howard Hinnant's algorithm, public
    # domain). Pure integer math - the runtime has no date library.
    yy = y - 1 if m <= 2 else y
    era = yy // 400 if yy >= 0 else (yy - 399) // 400
    yoe = yy - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def civil_from_days(z):
    # Inverse of days_from_civil: [year, month, day].
    zz = z + 719468
    era = zz // 146097 if zz >= 0 else (zz - 146096) // 146097
    doe = zz - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    if m <= 2:
        y = y + 1
    return [y, m, d]

def nth_sunday(y, m, n):
    # Day-of-month of the n-th Sunday (US DST rule anchor).
    wd = (days_from_civil(y, m, 1) + 4) % 7  # 0 = Sunday
    return 1 + ((7 - wd) % 7) + (n - 1) * 7

def is_dst(y, m, d, tz):
    # US daylight time: second Sunday of March to first Sunday of
    # November, judged by local date. Kickoffs are afternoon and
    # evening games, so the 2 AM transition hour itself never
    # changes a displayed kickoff.
    if tz == "HT":
        return False
    cur = days_from_civil(y, m, d)
    start = days_from_civil(y, 3, nth_sunday(y, 3, 2))
    end = days_from_civil(y, 11, nth_sunday(y, 11, 1))
    return cur >= start and cur < end

def local_detail(ev, env):
    # The kickoff line for a pre-game in the panel's timezone:
    # "MON 5:15 PM PST", built from the event's UTC date. Falls back
    # to the feed's own detail string (Eastern, as published) when
    # the date is missing or unparseable, so a feed change can never
    # blank the line.
    p = parse_utc(ev.get("date", ""))
    z = ZONES.get(env.get("tz", "ET"))
    if p == None or z == None:
        return ev["detail"]
    mins = days_from_civil(p[0], p[1], p[2]) * 1440 + p[3] * 60 + p[4]
    loc = mins + z[0] * 60
    ymd = civil_from_days(loc // 1440)
    dst = is_dst(ymd[0], ymd[1], ymd[2], env.get("tz", "ET"))
    if dst:
        loc = mins + (z[0] + 1) * 60
        ymd = civil_from_days(loc // 1440)
    lmins = loc % 1440
    hh = lmins // 60
    mm = lmins % 60
    ampm = "AM" if hh < 12 else "PM"
    h12 = hh % 12
    if h12 == 0:
        h12 = 12
    mstr = str(mm)
    if len(mstr) == 1:
        mstr = "0" + mstr
    day = DAY_NAMES[(loc // 1440 + 4) % 7]
    zone = z[2] if dst else z[1]
    return day + " " + str(h12) + ":" + mstr + " " + ampm + " " + zone

# ================================================================ next game

def time_parts(detail):
    # (time, ampm) out of a status detail like "MON, JANUARY 4TH AT
    # 8:15 PM EST" -> ("8:15", "PM"). Same token scan kickoff_line
    # does; kept separate so kickoff_line itself stays untouched.
    toks = detail.split(" ")
    for i in range(len(toks)):
        if ":" in toks[i]:
            ampm = toks[i + 1] if i + 1 < len(toks) else ""
            return toks[i], ampm
    return "", ""

def load_next_game(env, week, stype, abbr):
    # The tracked team's next game, read only from ESPN's published
    # scoreboards for the following weeks - never projected. A bye
    # week just moves the search one week further; after Week 18 the
    # wild-card board is tried, where ESPN's TBD placeholders carry
    # no real abbreviation and so can never match. Returns
    # {"prefix", "opp", "detail"} for a published pre-game, else None.
    if env["demo"] or stype != 2 or week <= 0:
        return None
    tries = []
    if week >= 18:
        tries.append(SB_URL + "?seasontype=3&week=1")
    else:
        tries.append(SB_URL + "?seasontype=2&week=" + str(week + 1))
        if week + 2 <= 18:
            tries.append(SB_URL + "?seasontype=2&week=" + str(week + 2))
    for url in tries:
        nb = fetch_board(url, 600)
        if nb == None:
            continue
        nev = find_event(nb, abbr)
        if nev == None or nev["state"] != "pre":
            continue
        opp = nev["home"] if nev["away"]["abbr"] == abbr else nev["away"]
        if opp["abbr"] not in TEAMS:
            continue
        return {"prefix": "AT" if nev["away"]["abbr"] == abbr else "VS",
                "opp": opp["abbr"], "detail": local_detail(nev, env)}
    return None

def next_line(c, nxt, seed, font, cap):
    # Richest faithful next-game string that fits: seed and the full
    # VS/AT + opponent + day + time first, degrading part by part.
    # The AM/PM is dropped in this compact line (the pregame screen
    # keeps it); day and time both survive in the common forms.
    if nxt == None:
        return ""
    day = day_abbr(nxt["detail"])
    tm, _ampm = time_parts(nxt["detail"])
    if day == "" or tm == "":
        return ""
    p = nxt["prefix"]
    o = nxt["opp"]
    cands = []
    if seed != "":
        cands.append("#" + seed + " " + p + " " + o + " " + day + " " + tm)
    cands.append(p + " " + o + " " + day + " " + tm)
    if seed != "":
        cands.append("#" + seed + " " + o + " " + day + " " + tm)
        cands.append("#" + seed + " " + o + " " + tm)
    cands.append(o + " " + day + " " + tm)
    cands.append(p + " " + o + " " + tm)
    if seed != "":
        cands.append("#" + seed + " " + o + " " + day)
    cands.append(o + " " + day)
    cands.append(p + " " + o)
    for s in cands:
        if c.text_width(s, font) <= cap:
            return s
    return ""

def post_line(c, pinfo, nxt, font, cap):
    # Bottom line for a final, before the caller's legacy fallback
    # (last play / records / FINAL). Returns [text, is_gold]; an
    # empty text means "use the legacy chain". An eliminated team's
    # line stands alone, as before; a clinch with no seed keeps the
    # playoff line (the clinch is that game's story), while a
    # published seed composes with the next game.
    if pinfo != None and pinfo["status"] == "ELIMINATED":
        return ["ELIMINATED", True]
    seed = pinfo["seed"] if pinfo != None else ""
    clinched = pinfo != None and pinfo["status"] in ["CLINCHED", "DIV CHAMPS"]
    if nxt != None and (seed != "" or not clinched):
        s = next_line(c, nxt, seed, font, cap)
        if s != "":
            return [s, True]
    pl = playoff_line(c, pinfo)
    if pl != "":
        return [pl, True]
    if nxt != None:
        s = next_line(c, nxt, seed, font, cap)
        if s != "":
            return [s, True]
    return ["", False]

# ================================================================ injuries + stats

def load_injuries(env, ev):
    # Published injury designations for this matchup, from the
    # summary payload's injuries section: per team, the Out and
    # Questionable counts and the credited surnames (ESPN's own
    # shortName, last token). Doubtful counts as Out - it is the
    # designation for a player not expected to play. Injured Reserve
    # is a roster status, not a game designation, and is not counted.
    # Returns None when the section is absent or names nobody.
    if env["demo"] or ev["id"] == "":
        return None
    j = fetch_json(SUM_URL + ev["id"])
    if j == None:
        return None
    raw = j.get("injuries")
    if type(raw) != "list":
        return None
    out = {}
    for g in raw:
        if type(g) != "dict":
            continue
        t = g.get("team")
        abbr = ""
        if type(t) == "dict":
            abbr = clean(str(t.get("abbreviation") or ""), 4).upper()
        if abbr == "":
            continue
        rec = {"out": 0, "q": 0, "outs": [], "qs": []}
        for it in as_list(g.get("injuries")):
            if type(it) != "dict":
                continue
            status = str(it.get("status") or "")
            ath = it.get("athlete")
            nm = ""
            if type(ath) == "dict":
                nm = clean(str(ath.get("shortName") or ath.get("displayName") or ""), 30)
            toks = nm.split(" ")
            surname = toks[len(toks) - 1] if len(toks) > 0 else ""
            if status in ["Out", "Doubtful"]:
                rec["out"] += 1
                if surname != "":
                    rec["outs"].append(surname)
            elif status == "Questionable":
                rec["q"] += 1
                if surname != "":
                    rec["qs"].append(surname)
        out[abbr] = rec
    if len(out) == 0:
        return None
    return out

STAT_FIELDS = [("YDS", "totalYards"), ("PEN", "totalPenaltiesYards"),
               ("SACK", "sacksYardsLost"), ("INT", "interceptions"),
               ("FUM", "fumblesLost"), ("TO", "turnovers")]

def load_stats(env, ev):
    # Published boxscore team statistics from the summary payload,
    # keyed by our compact labels, values exactly as ESPN prints
    # them (penalties and sacks keep their count-yards form). Note
    # the per-team orientation ESPN publishes: SACK is sacks the
    # team's offence gave up (sacksYardsLost) and INT is
    # interceptions the team threw - each line is that team's own
    # boxscore row, as printed. Returns None when no boxscore.
    if env["demo"] or ev["id"] == "":
        return None
    j = fetch_json(SUM_URL + ev["id"])
    if j == None:
        return None
    bs = j.get("boxscore")
    if type(bs) != "dict":
        return None
    out = {}
    for t in as_list(bs.get("teams")):
        if type(t) != "dict":
            continue
        tm = t.get("team")
        abbr = ""
        if type(tm) == "dict":
            abbr = clean(str(tm.get("abbreviation") or ""), 4).upper()
        if abbr == "":
            continue
        byname = {}
        for s in as_list(t.get("statistics")):
            if type(s) == "dict" and str(s.get("name") or "") != "":
                byname[str(s.get("name"))] = clean(str(s.get("displayValue") or ""), 12)
        rec = {}
        for pair in STAT_FIELDS:
            rec[pair[0]] = byname.get(pair[1], "")
        out[abbr] = rec
    if len(out) < 2:
        return None
    return out

# ================================================================ pages

def g1(c, ctx):
    game_page(c, ctx, 0)

def g2(c, ctx):
    game_page(c, ctx, 1)

def g3(c, ctx):
    game_page(c, ctx, 2)

def s1(c, ctx):
    stats_page(c, ctx, 0)

def s2(c, ctx):
    stats_page(c, ctx, 1)

def s3(c, ctx):
    stats_page(c, ctx, 2)

def game_page(c, ctx, idx):
    env = load_env(ctx)
    board = load_board(env)
    if board == None:
        error_page(c, env["demo"])
        return
    if idx >= len(env["teams"]):
        splash(c, env["demo"])
        return
    abbr = env["teams"][idx]
    ev = find_event(board, abbr)
    if ev == None:
        bye_page(c, abbr, env, board)
        return
    if ev["state"] == "pre":
        ev["detail"] = local_detail(ev, env)
    render_game(c, ctx, env, ev, abbr)

def render_game(c, ctx, env, ev, abbr):
    # The full game-page pipeline for one tracked game: scoring plays
    # and playoff info for finals, the next-game lookup for regular
    # season finals, injury designations for pre games, and the
    # minute-parity flip the pregame bottom line rotates on.
    plays = load_plays(env, ev) if ev["state"] == "post" else []
    pinfo = load_playoff_info(env, ev, abbr) if ev["state"] == "post" else None
    nxt = None
    if ev["state"] == "post" and ev["stype"] == 2:
        nxt = load_next_game(env, ev["week"], ev["stype"], abbr)
    inj = load_injuries(env, ev) if ev["state"] == "pre" else None
    flip = ctx.now.minute % 2 == 1
    draw_game(c, ev, plays, env["demo"], abbr, pinfo, nxt, inj, flip)

def stats_page(c, ctx, idx):
    # The stats rotation for the same tracked slot: the published
    # boxscore line for a game under way or final, the published
    # injury report before kickoff, and the plain game page whenever
    # neither exists yet (demo mode included - it never fetches).
    env = load_env(ctx)
    board = load_board(env)
    if board == None:
        error_page(c, env["demo"])
        return
    if idx >= len(env["teams"]):
        splash(c, env["demo"])
        return
    abbr = env["teams"][idx]
    ev = find_event(board, abbr)
    if ev == None:
        bye_page(c, abbr, env, board)
        return
    if ev["state"] == "pre":
        ev["detail"] = local_detail(ev, env)
        inj = load_injuries(env, ev)
        if inj != None and inj_has_news(inj):
            draw_injuries(c, ev, inj)
            return
        render_game(c, ctx, env, ev, abbr)
        return
    stats = load_stats(env, ev)
    if stats != None:
        draw_stats(c, ev, stats)
        return
    render_game(c, ctx, env, ev, abbr)

def inj_has_news(inj):
    for abbr in inj:
        if inj[abbr]["out"] + inj[abbr]["q"] > 0:
            return True
    return False

def party(c, ctx):
    env = load_env(ctx)
    board = load_board(env)
    if board == None:
        error_page(c, env["demo"])
        return
    tracked = env["teams"]
    best_fresh = None
    best_fresh_ev = None
    best_last = None
    best_last_ev = None
    next_pre = None
    for abbr in tracked:
        ev = find_event(board, abbr)
        if ev == None:
            continue
        if ev["state"] == "pre":
            if next_pre == None:
                next_pre = ev
            continue
        plays = load_plays(env, ev)
        for p in plays:
            if ev["state"] == "in" and p["team"] in tracked:
                el = play_elapsed(p, ev)
                if el != None and el >= 0 and el <= 300:
                    if best_fresh == None or el < best_fresh[0]:
                        best_fresh = [el, p]
                        best_fresh_ev = ev
            if best_last == None or later_play(p, ev, best_last, best_last_ev):
                best_last = p
                best_last_ev = ev
    if best_fresh != None:
        k = best_fresh[1]["kind"]
        headline = "TOUCHDOWN" if k == "TD" else "FIELD GOAL" if k == "FG" else "SAFETY"
        celebration(c, best_fresh[1], best_fresh_ev, headline, env["demo"])
        return
    if best_last != None:
        celebration(c, best_last, best_last_ev, "LAST SCORE", env["demo"])
        return
    if next_pre != None:
        next_pre["detail"] = local_detail(next_pre, env)
        draw_game(c, next_pre, [], env["demo"])
        return
    splash(c, env["demo"])

def later_play(p, ev, cur, cur_ev):
    # Is p a later score than cur? Live games outrank finals; within a game
    # the later period wins, then the smaller clock (less time left).
    if ev["state"] != cur_ev["state"]:
        return ev["state"] == "in"
    if p["period"] != cur["period"]:
        return p["period"] > cur["period"]
    return p["secs"] < cur["secs"]

# ================================================================ drawing

def draw_game(c, ev, plays, demo, tracked = None, pinfo = None, nxt = None,
              inj = None, flip = False):
    # A tracked team's win at a final gets the victory screen. Logo
    # layout when both teams have a bundled logo; otherwise the
    # original text-only layout, untouched.
    if ev["state"] == "post" and tracked != None and tracked in LOGOS_BIG:
        side = ev["away"] if ev["away"]["abbr"] == tracked else ev["home"]
        if side["abbr"] == tracked and side["winner"]:
            draw_victory(c, ev, plays, pinfo, side, nxt)
            return
    if ev["away"]["abbr"] in LOGOS and ev["home"]["abbr"] in LOGOS:
        draw_game_logos(c, ev, plays, demo, pinfo, nxt, inj, flip, tracked)
    else:
        draw_game_plain(c, ev, plays, demo)

# Logo layout (64x32). Game rows keep the y=2 / y=13 anchors: the
# 16x12 logo sits at x=0 (away image at y=0, home at y=13, so the two
# canvases never share a pixel row), the abbreviation follows in 5x7
# at x=18, and the score (6x8) ends at x=49. Row-logo ink is fitted
# to 15px wide and left-anchored, so it ends by x=14 and x=18 keeps
# at least 3 fully blank columns between logo ink and abbreviation
# ink on every row; the score's first digit then starts at x=36,
# one blank column clear of the widest abbreviation serif, and END
# (3x4, top right on finals) starts at x=53, clear of the score.
# The possession dot no longer fits beside the score, so possession
# becomes an underline beneath the abbreviation. The right zone
# carries only the quarter (4x5, top) in live games - the clock
# moves to the bottom line, right-aligned, with the situation line
# fitted to the space left of it. The bottom line on finals carries
# the playoff line when ESPN's standings publish one for the
# tracked team, else the usual last-play / records line. Pregame
# gets its own face-off layout (draw_pre_logos): with no score or
# clock to fit, the big 22x16 logos own the screen.
def draw_game_logos(c, ev, plays, demo, pinfo = None, nxt = None,
                    inj = None, flip = False, tracked = None):
    c.fill("black")
    if ev["state"] == "pre":
        draw_pre_logos(c, ev, demo, inj, flip)
        return
    post = ev["state"] == "post"
    away_dim = post and ev["home"]["winner"] and not ev["away"]["winner"]
    home_dim = post and ev["away"]["winner"] and not ev["home"]["winner"]
    draw_row_logos(c, ev["away"], 2, 0, ev, away_dim)
    draw_row_logos(c, ev["home"], 13, 13, ev, home_dim)
    alert = False
    if ev["state"] == "in":
        # Timeout pips ride the live rows whenever the feed published
        # them: three 2x2 pips in the dead space right of each score,
        # white while the timeout remains, faint once spent.
        if ev["to"] != None:
            draw_pips(c, 10, ev["to"]["away"])
            draw_pips(c, 22, ev["to"]["home"])
        if ev["halftime"]:
            if ev["period"] > 0:
                c.text("Q" + str(ev["period"]), RIGHT, 2, font = "4x5", color = DIM, align = "right")
            c.text(fit(c, ev["detail"], "4x5", BOT_W), ABBR_X, BOT_Y, font = "4x5", color = WHITE)
        else:
            q = "Q" + str(ev["period"]) if ev["period"] <= 4 else "OT"
            if ev["period"] > 5:
                q = "OT" + str(ev["period"] - 4)
            c.text(q, RIGHT, 2, font = "4x5", color = WHITE, align = "right")
            margin = abs(pint(ev["away"]["score"]) - pint(ev["home"]["score"]))
            alert = (tracked != None and ev["period"] >= 4 and margin <= 8
                     and ev["away"]["score"] != "" and ev["home"]["score"] != "")
            if alert:
                draw_alert_band(c, ev, tracked)
            else:
                line = sit_short(ev["sit"])
                if line == "":
                    line = ev["detail"]
                maxw = BOT_W if ev["clock"] == "" else 44
                c.text(fit(c, line, "4x5", maxw), ABBR_X, BOT_Y, font = "4x5", color = WHITE)
                if ev["clock"] != "":
                    c.text(ev["clock"], RIGHT, BOT_Y, font = "4x5", color = WHITE, align = "right")
    else:
        c.text("END", RIGHT, 4, font = "3x4", color = DIM, align = "right")
        got = post_line(c, pinfo, nxt, "4x5", BOT_W)
        line = got[0]
        lcol = GOLD if got[1] else DIM
        if line == "":
            if len(plays) > 0:
                line = play_line(plays[len(plays) - 1])
            if line == "":
                r1 = ev["away"]["record"]
                r2 = ev["home"]["record"]
                if r1 != "" and r2 != "":
                    line = r1 + " - " + r2
            if line == "":
                line = "FINAL"
        c.text(fit(c, line, "4x5", BOT_W), ABBR_X, BOT_Y, font = "4x5", color = lcol)
    if demo:
        if ev["state"] == "in" and not alert:
            # The live layout puts the clock at the bottom right, where
            # the DEMO tag normally sits; in live games the tag moves to
            # the empty mid-right zone instead, below the home score
            # (rows 21-24 share no row or column with the score ink,
            # which ends at x=47, y=20, and sit just above the clock).
            # Under the close-game alert band there is no clean spot
            # left for it - the band owns rows 24-31 and the tag's rows
            # would strike its top edge - so, like the celebration
            # screens, the alert screen carries no tag.
            c.text("DEMO", RIGHT, 21, font = "3x4", color = FAINT, align = "right")
        elif ev["state"] != "in":
            demo_tag(c)

def draw_pips(c, y, n):
    # Three timeout pips, right-aligned in the dead space beside a
    # team row: x=55, 58, 61, each 2px wide with a 1px gap.
    for i in range(3):
        x = 55 + i * 3
        c.rect(x, y, x + 1, y + 1, fill = WHITE if i < n else FAINT)

def draw_alert_band(c, ev, tracked):
    # Close-game alert: Q4 or OT, margin one score or less. The
    # bottom line becomes a full-width gold band - the app's alert
    # colour, readable across a room - carrying the alert phrase and
    # the game clock in black. The phrase and clock font step down
    # a ladder until the pair fits with a real gap: a larger clock
    # wins over a longer phrase, so the clock renders at 5x7 when
    # it can (the no-possession case), at the usual 4x5 in most
    # others, and only a five-digit clock with the ball drops it to
    # 3x4. The situation line yields to the band; the possession
    # underline still shows who has the ball.
    c.rect(0, 24, 63, 31, fill = GOLD)
    if ev["poss"] == tracked:
        full = "FINAL DRIVE"
        short = "LAST DRIVE"
    else:
        full = "ONE SCORE GAME"
        short = "ONE SCORE"
    clock = ev["clock"]
    chosen = None
    for pair in [[short, "5x7"], [full, "4x5"], [short, "4x5"],
                 [full, "3x4"], [short, "3x4"]]:
        bw = c.text_width(pair[0], "3x4")
        cw = c.text_width(clock, pair[1]) if clock != "" else 0
        need = bw + cw + (2 if cw > 0 else 0)
        if need <= 61:
            chosen = [pair[0], pair[1], cw]
            break
    if chosen == None:
        chosen = [short, "3x4", 0]
    cy = 24 if chosen[1] == "5x7" else 26
    c.text(chosen[0], 2, 26, font = "3x4", color = "black")
    if chosen[2] > 0:
        c.text(clock, 62, cy, font = chosen[1], color = "black", align = "right")

def draw_row_logos(c, side, y, img_y, ev, dimmed):
    c.image(LOGOS[side["abbr"]], 0, img_y)
    col = DIM if dimmed else team_color(side["color"])
    c.text(side["abbr"], 18, y + 1, font = "5x7", color = col)
    if ev["state"] != "pre" and side["score"] != "":
        c.text(side["score"], 49, y, font = "6x8",
               color = DIM if dimmed else WHITE, align = "right")
    if ev["state"] == "in" and ev["poss"] == side["abbr"]:
        w = c.text_width(side["abbr"], "5x7")
        c.line(18, y + 9, 17 + w, y + 9, WHITE)

# Pregame face-off: with no score or clock competing for space, the
# big 22x16 logos own the screen - away left, home right, day and
# week stacked small in the centre gap, abbreviations under the
# logos, and the usual gold kickoff line along the bottom. Big-logo
# ink is centred in its canvas: away ink ends by x=24 and home ink
# starts at x=39, so the 3x4 centre labels (x=27-37) keep at least
# one blank column on each side.
def draw_pre_logos(c, ev, demo, inj = None, flip = False):
    c.image(LOGOS_BIG[ev["away"]["abbr"]], 3, 0)
    c.image(LOGOS_BIG[ev["home"]["abbr"]], 39, 0)
    day = day_abbr(ev["detail"])
    if day != "":
        c.text(day, 32, 3, font = "3x4", color = WHITE, align = "center")
    if ev["week"] > 0:
        c.text("W" + str(ev["week"]), 32, 10, font = "3x4", color = DIM, align = "center")
    c.text(ev["away"]["abbr"], 14, 18, font = "5x7",
           color = team_color(ev["away"]["color"]), align = "center")
    c.text(ev["home"]["abbr"], 50, 18, font = "5x7",
           color = team_color(ev["home"]["color"]), align = "center")
    # The bottom line rotates on the render minute when the feed
    # published injury designations for this matchup: the injury
    # counts line (away-home, matching the face-off's sides) takes
    # the odd minutes. With no published designations there is no
    # rotation and no line - the records line simply stays.
    iline = ""
    icol = GOLD
    if flip and inj != None:
        iline = injury_line(c, ev, inj)
        if iline != "":
            oa = inj_out(inj, ev["away"]["abbr"])
            oh = inj_out(inj, ev["home"]["abbr"])
            icol = RED if oa + oh > 0 else GOLD
    if iline != "":
        c.text(iline, 32, 27, font = "3x4", color = icol, align = "center")
    elif not draw_pre_records(c, ev):
        c.text(kickoff_line(c, ev["detail"]), ABBR_X, 27, font = "4x5", color = GOLD)
    if demo:
        demo_tag(c)

def inj_out(inj, abbr):
    rec = inj.get(abbr)
    return rec["out"] if rec != None else 0

def inj_q(inj, abbr):
    rec = inj.get(abbr)
    return rec["q"] if rec != None else 0

def injury_line(c, ev, inj):
    # "OUT 4-1 Q 0-2" - published designation counts for this
    # matchup, away-home in the face-off's own order. The kickoff
    # time rides along when the counts leave room for it.
    oa = inj_out(inj, ev["away"]["abbr"])
    oh = inj_out(inj, ev["home"]["abbr"])
    qa = inj_q(inj, ev["away"]["abbr"])
    qb = inj_q(inj, ev["home"]["abbr"])
    if oa + oh + qa + qb == 0:
        return ""
    base = "OUT " + str(oa) + "-" + str(oh)
    cands = []
    if qa + qb > 0:
        cands.append(base + " Q " + str(qa) + "-" + str(qb))
    tm, _ampm = time_parts(ev["detail"])
    if tm != "":
        cands.append(base + " " + tm)
    cands.append(base)
    for s in cands:
        if c.text_width(s, "3x4") <= 60:
            return s
    return ""

def draw_pre_records(c, ev):
    # The records bookend: each team's published record under its
    # own side of the face-off, kickoff time centred between them
    # (the day already sits in the centre column, so it is not
    # repeated). The line is drawn at 4x5 whenever it fits: the 3x4
    # font's 8 is a diagonal blob, not an 8, and records and times
    # are full of 8s. At 4x5 the line rides one row higher so its
    # ink clears the bottom edge. When 4x5 collides - long records
    # on both sides - the old 3x4 layout runs instead. The time
    # keeps its AM/PM unless the records crowd it out; if even the
    # bare time collides, the caller falls back to the plain
    # kickoff line and the records are dropped rather than squeezed.
    ra = ev["away"]["record"]
    rh = ev["home"]["record"]
    if ra == "" or rh == "":
        return False
    tm, ampm = time_parts(ev["detail"])
    if tm == "":
        return False
    for font, yy in [("4x5", 26), ("3x4", 27)]:
        wa = c.text_width(ra, font)
        wh = c.text_width(rh, font)
        for tstr in [tm + " " + ampm, tm]:
            if tstr.strip() == "":
                continue
            wt = c.text_width(tstr, font)
            start = 32 - wt // 2
            if 2 + wa + 2 <= start and start + wt + 2 <= 63 - wh:
                c.text(ra, 2, yy, font = font, color = DIM)
                c.text(tstr, 32, yy, font = font, color = GOLD, align = "center")
                c.text(rh, 62, yy, font = font, color = DIM, align = "right")
                return True
    return False

# Victory screen: when a tracked team's game ends in a win, the
# plain final layout gives way to this - VICTORY in the winner's
# colour over their big logo, confetti behind, both scores at the
# right (winner first in white, loser dimmed), and the playoff line
# (or the usual last-play line) along the bottom. Demo data never
# produces a final, so this screen carries no DEMO tag, matching the
# celebration screens.
def draw_victory(c, ev, plays, pinfo, winner, nxt = None):
    c.fill("black")
    loser = ev["home"] if winner == ev["away"] else ev["away"]
    tcol = team_color(winner["color"])
    confetti(c, {"away": pint(ev["away"]["score"]), "home": pint(ev["home"]["score"]),
                 "period": 4, "secs": 0}, tcol)
    # Headline sits one row down: at y=0 its ink touched the top of
    # the frame and read as merged into it. At y=1 there is a blank
    # row above it, and the 6x8 ink (48px wide, centred) keeps 8
    # blank columns on each side.
    c.text("VICTORY", 32, 1, font = "6x8", color = tcol, align = "center")
    # Black stage behind the logo so the art reads through confetti.
    c.rect(0, 9, 24, 26, fill = "black")
    c.image(LOGOS_BIG[winner["abbr"]], 1, 9)
    c.text(winner["abbr"] + " " + winner["score"], 27, 11, font = "5x7", color = WHITE)
    c.text(loser["abbr"] + " " + loser["score"], 27, 20, font = "5x7", color = DIM)
    got = post_line(c, pinfo, nxt, "3x4", 60)
    line = got[0]
    lcol = GOLD if got[1] else DIM
    if line == "":
        if len(plays) > 0:
            line = play_line(plays[len(plays) - 1])
        if line == "":
            line = "FINAL"
    # The bottom line renders at 3x4, not the usual 4x5: at 4x5 from
    # y=27 its ink ran to row 31, the last row of the frame, and read
    # as merged into the bottom edge. At 3x4 it occupies rows 27-30
    # with row 31 blank beneath it, and the narrower text also keeps
    # wider side margins. It cannot move up to y=26 instead - the
    # loser line's bottom glyph row already owns row 26. The line's
    # content still comes from playoff_line / play_line unchanged;
    # only the rendering shrinks.
    c.text(fit(c, line, "3x4", 60), 32, 27, font = "3x4", color = lcol, align = "center")

def draw_stats(c, ev, stats):
    # The boxscore screen (stats pages, game under way or final):
    # both teams' published statistics in two columns around a
    # centre label - total yards, penalties (count-yards), sacks
    # (count-yards lost), interceptions thrown, fumbles lost,
    # turnovers, each exactly as ESPN's boxscore prints it. A field
    # ESPN has not published yet simply leaves its cell blank.
    c.fill("black")
    a = ev["away"]
    h = ev["home"]
    c.text(a["abbr"], 2, 0, font = "4x5", color = team_color(a["color"]))
    c.text("STATS", 32, 0, font = "4x5", color = DIM, align = "center")
    c.text(h["abbr"], 62, 0, font = "4x5", color = team_color(h["color"]), align = "right")
    sa = stats.get(a["abbr"])
    sh = stats.get(h["abbr"])
    if sa == None:
        sa = {}
    if sh == None:
        sh = {}
    # Five rows at pitch 5 - at pitch 4 the 3x4 glyphs touch the
    # next line with no blank row between and the table turns to
    # mush (measured on the first render of this page). Turnovers
    # is the field left off: its two published components,
    # interceptions and fumbles lost, are both rows of their own.
    y = 6
    for label in ["YDS", "PEN", "SACK", "INT", "FUM"]:
        va = sa.get(label, "")
        vh = sh.get(label, "")
        if va != "":
            c.text(va, 22, y, font = "3x4", color = WHITE, align = "right")
        c.text(label, 32, y, font = "3x4", color = DIM, align = "center")
        if vh != "":
            c.text(vh, 42, y, font = "3x4", color = WHITE)
        y += 5

def draw_injuries(c, ev, inj):
    # The pregame injury report (stats pages before kickoff): per
    # team, the published Out count with the credited surnames that
    # fit (a +N marks the rest - the count line above always carries
    # the true total), then the Questionable count and names. A team
    # with no designations gets no block; the page only renders at
    # all when at least one team has news.
    c.fill("black")
    a = ev["away"]
    h = ev["home"]
    # Title only: the blocks below open with each team's own
    # abbreviation, and abbrs in the header ran into the title with
    # no word gap (measured on the first render of this page).
    c.text("INJURIES", 32, 0, font = "4x5", color = DIM, align = "center")
    y = draw_inj_block(c, a, inj.get(a["abbr"]), 6)
    draw_inj_block(c, h, inj.get(h["abbr"]), y + 1)

def draw_inj_block(c, side, rec, y):
    # Lines at pitch 5, like the stats page - pitch 4 leaves no
    # blank row between 3x4 lines and they merge.
    if rec == None or rec["out"] + rec["q"] == 0:
        return y
    if y > 28:
        return y
    c.text(side["abbr"] + " OUT " + str(rec["out"]), 2, y, font = "3x4", color = WHITE)
    y += 5
    if y <= 28 and len(rec["outs"]) > 0:
        txt = ""
        used = 0
        for nm in rec["outs"]:
            cand = nm if txt == "" else txt + " " + nm
            if len(cand) > 15:
                break
            txt = cand
            used += 1
        left = len(rec["outs"]) - used
        if left > 0 and len(txt) + 3 <= 15:
            txt = txt + " +" + str(left)
        if txt != "":
            c.text(txt, 2, y, font = "3x4", color = DIM)
            y += 5
    if y <= 28 and rec["q"] > 0:
        txt = "Q " + str(rec["q"])
        for nm in rec["qs"]:
            cand = txt + " " + nm
            if len(cand) > 15:
                break
            txt = cand
        c.text(txt, 2, y, font = "3x4", color = DIM)
        y += 5
    return y

def draw_game_plain(c, ev, plays, demo):
    c.fill("black")
    post = ev["state"] == "post"
    away_dim = post and ev["home"]["winner"] and not ev["away"]["winner"]
    home_dim = post and ev["away"]["winner"] and not ev["home"]["winner"]
    draw_row(c, ev["away"], 2, ev, away_dim)
    draw_row(c, ev["home"], 13, ev, home_dim)
    if ev["state"] == "in":
        c.line(DIV_X, 1, DIV_X, 21, FAINT)
        if ev["poss"] == ev["away"]["abbr"]:
            c.rect(DOT_X, 5, DOT_X + 2, 7, fill = WHITE)
        if ev["poss"] == ev["home"]["abbr"]:
            c.rect(DOT_X, 16, DOT_X + 2, 18, fill = WHITE)
        if ev["halftime"]:
            c.text("HALF", STAT_X, 3, font = "4x5", color = GOLD)
            if ev["period"] > 0:
                c.text("Q" + str(ev["period"]), STAT_X, 12, font = "4x5", color = DIM)
        else:
            q = "Q" + str(ev["period"]) if ev["period"] <= 4 else "OT"
            if ev["period"] > 5:
                q = "OT" + str(ev["period"] - 4)
            c.text(q, STAT_X, 2, font = "5x7", color = WHITE)
            if ev["clock"] != "":
                c.text(ev["clock"], RIGHT, 12, font = "4x5", color = WHITE, align = "right")
        line = sit_short(ev["sit"])
        if line == "":
            line = fit(c, ev["detail"], "4x5", BOT_W)
        c.text(line, ABBR_X, BOT_Y, font = "4x5", color = WHITE)
    elif ev["state"] == "pre":
        c.line(DIV_X, 1, DIV_X, 21, FAINT)
        day = day_abbr(ev["detail"])
        if day != "":
            c.text(day, STAT_X, 2, font = "5x7", color = WHITE)
        wk = "WK" + str(ev["week"]) if ev["week"] > 0 else ""
        if wk != "" and c.text_width(wk, "4x5") > RIGHT - STAT_X:
            wk = "W" + str(ev["week"])
        if wk != "":
            c.text(wk, STAT_X, 12, font = "4x5", color = DIM)
        c.text(kickoff_line(c, ev["detail"]), ABBR_X, BOT_Y, font = "4x5", color = GOLD)
    else:
        c.text("FINAL", RIGHT, 4, font = "4x5", color = DIM, align = "right")
        line = ""
        if len(plays) > 0:
            line = play_line(plays[len(plays) - 1])
        if line == "":
            r1 = ev["away"]["record"]
            r2 = ev["home"]["record"]
            if r1 != "" and r2 != "":
                line = r1 + " - " + r2
        if line == "":
            line = "FINAL"
        c.text(fit(c, line, "4x5", BOT_W), ABBR_X, BOT_Y, font = "4x5", color = DIM)
    if demo:
        demo_tag(c)

def draw_row(c, side, y, ev, dimmed):
    col = DIM if dimmed else team_color(side["color"])
    c.text(side["abbr"], ABBR_X, y, font = "6x8", color = col)
    if ev["state"] != "pre" and side["score"] != "":
        c.text(side["score"], SCORE_R, y, font = "6x8",
               color = DIM if dimmed else WHITE, align = "right")

# Pixel-art celebration figures, 13 wide. H/J take the scoring team's
# colour (helmet and jersey), S skin, W white pants, B the ball, D dim
# hardware (facemask, cleats). TD: arms straight up, ball held overhead.
# FG: plant leg down, kicking leg swung through, ball away.
TD_SPRITE = [
    "........BBB..",
    "........BBB..",
    "...S.HHH.S...",
    "...S.HHH.S...",
    "....SHDHS....",
    "....JJJJJ....",
    ".....JJJ.....",
    ".....JJJ.....",
    ".....JJJ.....",
    "....WWWWW....",
    "....WW.WW....",
    "...WW...WW...",
    "...WW...WW...",
    "..DDD...DDD..",
]

FG_SPRITE = [
    "..HHH........",
    "..HHH........",
    "..HDH........",
    "..JJJJ...BBB.",
    ".SJJJ...WBBB.",
    ".S.JJJ.WW....",
    "...JJJWW.....",
    "...WWWW......",
    "...WW........",
    "...WW........",
    "...WW........",
    "...WW........",
    "..DDD........",
]

# Referee giving the safety signal: both arms raised overhead,
# palms together - the teepee. H is the white cap, W/K the striped
# shirt, K the trousers, S skin, D cleats. The arms slope from the
# shoulders up to the joined hands at the top centre.
REF_SPRITE = [
    ".....SSS.....",
    "....S...S....",
    "...S.....S...",
    "...S.HHH.S...",
    "...S.SSS.S...",
    "....WKWKW....",
    "....WKWKW....",
    "....WKWKW....",
    "....KKKKK....",
    "....KK.KK....",
    "....KK.KK....",
    "....KK.KK....",
    "....KK.KK....",
    "...DDD.DDD...",
]

def draw_sprite(c, rows, x, y, colors):
    for ri in range(len(rows)):
        row = rows[ri]
        for ci in range(len(row)):
            ch = row[ci]
            if ch in colors:
                c.pixel(x + ci, y + ri, colors[ch])

def celebration(c, play, ev, headline, demo):
    c.fill("black")
    scorer = ev["away"] if play["team"] == ev["away"]["abbr"] else ev["home"]
    tcol = team_color(scorer["color"])
    confetti(c, play, tcol)
    # The figure stands on a small black stage at the left (confetti is
    # cleared behind it so the silhouette reads); the name and how lines
    # centre on x=39 in the space right of the stage, capped at 48px so
    # they can never reach it. Headline and score line keep the full
    # width - the stage starts below the headline and ends above the
    # score line.
    if play["kind"] == "FG":
        sprite = FG_SPRITE
        colors = {"H": tcol, "J": tcol, "S": "#C68642",
                  "W": WHITE, "B": "#B5651D", "D": DIM}
    elif play["kind"] == "SAFETY":
        sprite = REF_SPRITE
        colors = {"H": WHITE, "S": "#C68642", "W": WHITE,
                  "K": "#1A1A1A", "D": DIM}
    else:
        sprite = TD_SPRITE
        colors = {"H": tcol, "J": tcol, "S": "#C68642",
                  "W": WHITE, "B": "#B5651D", "D": DIM}
    fy = 10 if not demo else 12
    c.rect(0, fy - 1, 14, fy + len(sprite), fill = "black")
    draw_sprite(c, sprite, 1, fy, colors)
    # Widest font that keeps a real margin on both sides: a headline may
    # span at most 58 of the 64 columns. TOUCHDOWN in 6x9 is 63px and its
    # last letter clipped at the frame edge; in 5x7 it is 53px, and FIELD
    # GOAL / LAST SCORE (57px in 5x7) keep a 3-4px margin.
    font = "4x5"
    for f in ["6x9", "6x8", "5x7", "4x5"]:
        if c.text_width(headline, f) <= 58:
            font = f
            break
    # Demo celebrations shift the grid down 2px but carry no DEMO tag:
    # every corner of this screen is owned by the headline, the figure
    # stage, or the score line, so there is no spot where a tag would
    # not touch or sit behind text. The scorer and how lines keep two
    # blank rows between them so the how line never strikes through
    # the name.
    hy = 4 if demo else 2
    ny = 12 if demo else 11
    wy = 21 if demo else 20
    c.text(headline, 32, hy, font = font, color = GOLD, align = "center")
    name = play["surname"]
    if name != "":
        nf = "5x7" if c.text_width(name, "5x7") <= 48 else "4x5"
        if c.text_width(name, nf) > 48 and "-" in name:
            name = name.split("-")[-1]
            nf = "5x7" if c.text_width(name, "5x7") <= 48 else "4x5"
        c.text(fit(c, name, nf, 48), 39, ny, font = nf, color = WHITE, align = "center")
    how = ""
    if play["yards"] != "":
        if play["kind"] == "FG":
            how = play["yards"] + " YD"
        elif play["how"] != "":
            how = play["yards"] + " YD " + play["how"]
        else:
            how = play["yards"] + " YD"
    if how != "":
        c.text(fit(c, how, "4x5", 48), 39, wy, font = "4x5", color = tcol, align = "center")
    score = ev["away"]["abbr"] + " " + str(play["away"]) + " - " + ev["home"]["abbr"] + " " + str(play["home"])
    c.text(fit(c, score, "4x5", 62), 32, 27, font = "4x5", color = WHITE, align = "center")

def confetti(c, play, tcol):
    # Deterministic scatter: same play, same confetti, every render.
    seed = play["away"] * 131 + play["home"] * 17 + play["period"] * 7 + play["secs"]
    cols = [tcol, GOLD, WHITE]
    for i in range(42):
        seed = (seed * 1103515245 + 12345) % 2147483648
        x = seed % 64
        seed = (seed * 1103515245 + 12345) % 2147483648
        y = seed % 32
        c.pixel(x, y, cols[i % 3])

def bye_page(c, abbr, env, board):
    c.fill("black")
    c.text(abbr, 32, 2, font = "10x16", color = WHITE, align = "center")
    # The next published game rides above BYE WEEK when ESPN has one
    # on a following week's board. A day countdown was considered
    # and dropped: the runtime clock is UTC, so a day count would
    # be off by one for evening kickoffs - the game's own day and
    # time, converted to the panel's timezone, are shown instead.
    # Rows: abbr 2-17, next line 19-22, BYE WEEK 24-30 - a blank row
    # between every element (the first render of this page struck
    # the line through BYE WEEK's top row).
    if board != None:
        nxt = load_next_game(env, board["week"], board["stype"], abbr)
        if nxt != None:
            s = next_line(c, nxt, "", "3x4", 62)
            if s != "":
                c.text(s, 32, 19, font = "3x4", color = GOLD, align = "center")
    c.text("BYE WEEK", 32, 24, font = "5x7", color = DIM, align = "center")
    if env["demo"]:
        # Top-left: the centred BYE WEEK owns the bottom-right corner.
        c.text("DEMO", 0, 0, font = "3x4", color = FAINT)

def splash(c, demo):
    c.fill("black")
    c.text("GAME LOCK", 32, 5, font = "6x9", color = WHITE, align = "center")
    c.text("NO GAMES", 32, 19, font = "4x5", color = DIM, align = "center")
    c.text("THIS WEEK", 32, 25, font = "4x5", color = DIM, align = "center")
    if demo:
        c.text("DEMO", 0, 0, font = "3x4", color = FAINT)

def error_page(c, demo):
    c.fill("black")
    c.text("GAME LOCK", 32, 3, font = "6x8", color = WHITE, align = "center")
    c.text("FEED DOWN", 32, 14, font = "6x8", color = RED, align = "center")
    c.text("RETRY IN 1 MIN", 32, 25, font = "4x5", color = DIM, align = "center")
    if demo:
        demo_tag(c)

def demo_tag(c):
    c.text("DEMO", RIGHT, 27, font = "3x4", color = FAINT, align = "right")

# ================================================================ text kit

def clean(v, n = 40):
    if type(v) != "string":
        return ""
    s = v.replace("&", " AND ")
    s = "".join([ch if ch in SAFE else " " for ch in s[:80].upper().elems()])
    return " ".join(s.split())[:n]

def fit(c, s, font, maxw):
    if c.text_width(s, font) <= maxw:
        return s
    for n in range(len(s) - 1, 0, -1):
        if c.text_width(s[:n] + ".", font) <= maxw:
            return s[:n] + "."
    return ""

def sit_short(sit):
    # "2ND AND 7 AT CHI 35" -> "2ND AND 7": the panel is 64px wide.
    k = sit.find(" AT ")
    if k > 0:
        return sit[:k]
    return sit

def day_abbr(detail):
    toks = detail.split(" ")
    if len(toks) == 0:
        return ""
    d = toks[0].replace(",", "")
    return d[:3]

def kickoff_line(c, detail):
    # "MON, DECEMBER 28TH AT 8:15 PM EST" -> "MON 8:15 PM" (zone dropped if
    # the full string overflows; day dropped next).
    toks = detail.split(" ")
    day = day_abbr(detail)
    time = ""
    ampm = ""
    zone = ""
    for i in range(len(toks)):
        if ":" in toks[i] and time == "":
            time = toks[i]
            if i + 1 < len(toks):
                ampm = toks[i + 1]
            if i + 2 < len(toks) and len(toks[i + 2]) <= 4:
                zone = toks[i + 2]
    if time == "":
        return fit(c, detail, "4x5", BOT_W)
    full = (day + " " + time + " " + ampm + " " + zone).strip()
    if c.text_width(full, "4x5") <= BOT_W:
        return full
    noz = (day + " " + time + " " + ampm).strip()
    if c.text_width(noz, "4x5") <= BOT_W:
        return noz
    return (time + " " + ampm).strip()

def play_line(play):
    # Compact last-play line for a final: "WILLIAMS 14YD", "SMACK 49YD FG".
    if play["kind"] == "SAFETY":
        sn = play["surname"]
        if sn != "" and not sn.endswith("DEF"):
            return sn + " SAFETY"
        return "SAFETY"
    if play["surname"] == "" or play["yards"] == "":
        return ""
    s = play["surname"] + " " + play["yards"] + "YD"
    if play["kind"] == "FG":
        s = s + " FG"
    return s

def team_color(hexs):
    # ESPN colours arrive as 6 hex digits, no '#'. Lift very dark colours so
    # the abbreviation still reads on a black LED panel.
    h = str(hexs).replace("#", "").lower()
    if len(h) != 6:
        return "#8A94A6"
    v = [hexval(h[0:2]), hexval(h[2:4]), hexval(h[4:6])]
    if v[0] < 0 or v[1] < 0 or v[2] < 0:
        return "#8A94A6"
    mx = max(v[0], v[1], v[2])
    if mx < 90:
        k = 90 - mx
        v = [min(255, x + k) for x in v]
    return "#" + hex2(v[0]) + hex2(v[1]) + hex2(v[2])

HEX = {"0": 0, "1": 1, "2": 2, "3": 3, "4": 4, "5": 5, "6": 6, "7": 7,
       "8": 8, "9": 9, "a": 10, "b": 11, "c": 12, "d": 13, "e": 14, "f": 15}

def hexval(two):
    if len(two) != 2 or two[0] not in HEX or two[1] not in HEX:
        return -1
    return HEX[two[0]] * 16 + HEX[two[1]]

def hex2(n):
    d = "0123456789ABCDEF"
    return d[n // 16] + d[n % 16]

def as_list(x):
    return x if type(x) == "list" else []
