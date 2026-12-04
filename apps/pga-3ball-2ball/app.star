# Official PGA TOUR groups supply course, starting tee, and tee time.
# ESPN supplies regular-round scores; IDs are not shared between the feeds.
# Player screens use score cards rather than downloaded portraits.
LEFT = 10
RIGHT = 181
WHITE = "#FFFFFF"
GRAY = "#9BA5B1"
GREEN = "#39E58C"
AMBER = "#FFBF47"
RULE = "#303841"
SB_URL = "https://site.api.espn.com/apis/site/v2/sports/golf/pga/scoreboard"
LB_URL = "https://site.web.api.espn.com/apis/site/v2/sports/golf/leaderboard"
SCHEDULE_URL = "https://data-api.pgatour.com/schedule/R/%d"
FOLD = json.decode('{"\\u00d8":"O","\\u00f8":"O","\\u00c5":"A","\\u00e5":"A","\\u00c6":"AE","\\u00e6":"AE","\\u00c4":"A","\\u00e4":"A","\\u00c1":"A","\\u00e1":"A","\\u00c0":"A","\\u00e0":"A","\\u00c9":"E","\\u00e9":"E","\\u00c8":"E","\\u00e8":"E","\\u00cd":"I","\\u00ed":"I","\\u00d3":"O","\\u00f3":"O","\\u00d6":"O","\\u00f6":"O","\\u00da":"U","\\u00fa":"U","\\u00dc":"U","\\u00fc":"U","\\u00d1":"N","\\u00f1":"N","\\u0160":"S","\\u0161":"S","\\u010c":"C","\\u010d":"C","\\u0142":"L","\\u0141":"L","\\u2019":"\\u0027","\\u2018":"\\u0027","\\u2013":"-","\\u2014":"-"}')

GROUPS = [
    {
        "course": "SOUTH",
        "start": 1,
        "tee": "10:20A",
        "thru": 8,
        "players": [
            {"name": "SCOTTIE SCHEFFLER", "score": -3},
            {"name": "RORY MCILROY", "score": -1},
            {"name": "XANDER SCHAUFFELE", "score": 1},
        ],
    },
    {
        "course": "NORTH",
        "start": 10,
        "tee": "10:30A",
        "thru": 6,
        "players": [
            {"name": "COLLIN MORIKAWA", "score": -2},
            {"name": "LUDVIG ABERG", "score": 0},
        ],
    },
]

LONG_NAMES = [
    "CHRISTIAAN BEZUIDENHOUT",
    "SANTIAGO DE LA FUENTE",
    "ALEJANDRO TOSTI",
]

def up(value):
    text = str(value or "")
    for old, new in FOLD.items():
        text = text.replace(old, new)
    return text.upper().strip()

def name_key(value):
    text = up(value)
    if text.endswith("(A)"):
        text = text[:-3].strip()
    if any([text[i] not in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,'-&()/:" for i in range(len(text))]):
        return ""
    return "".join([text[i] for i in range(len(text)) if text[i] in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"])

def event_key(value):
    text = up(value).replace(" PRES. BY ", " PRESENTED BY ")
    key = name_key(text)
    return "THEOPENCHAMPIONSHIP" if key == "THEOPEN" else key

def result(mode, what="", action="", demo=False, groups=None, round_number=0, title="PGA TOUR PAIRINGS"):
    return {"mode": mode, "what": what, "action": action, "demo": demo, "groups": groups or [], "round": round_number, "title": title}

def fetch_json(url, params=None, ttl=300):
    response = http.get(url, params=params or {}, ttl_seconds=ttl)
    if response["status_code"] != 200:
        print("PGA PAIRINGS HTTP", response["status_code"], url)
        return None
    data = response["json"]
    if type(data) != "dict":
        print("PGA PAIRINGS INVALID JSON", url)
        return None
    return data

def days_from_civil(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = yy // 400
    yoe = yy - era * 400
    mm = m + (-3 if m > 2 else 9)
    doy = (153 * mm + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468

def iso_unix(value):
    text = str(value or "")
    if len(text) < 16 or not (text[:4].isdigit() and text[5:7].isdigit() and text[8:10].isdigit() and text[11:13].isdigit() and text[14:16].isdigit()):
        return None
    return days_from_civil(int(text[:4]), int(text[5:7]), int(text[8:10])) * 86400 + int(text[11:13]) * 3600 + int(text[14:16]) * 60

def sunday(y, m, last=False):
    if last:
        next_month = days_from_civil(y + 1, 1, 1) if m == 12 else days_from_civil(y, m + 1, 1)
        final = next_month - 1
        return final - (final + 4) % 7
    first = days_from_civil(y, m, 1)
    return first + (7 - (first + 4) % 7) % 7

def local_offset(zone, tee_unix, year):
    # Evaluate DST at the tee time, not at the current refresh.
    us = {"America/New_York": -18000, "America/Chicago": -21600, "America/Denver": -25200, "America/Los_Angeles": -28800, "America/Toronto": -18000, "America/Nassau": -18000}
    eu = {"Europe/London": 0, "Europe/Paris": 3600, "Europe/Berlin": 3600, "Europe/Rome": 3600, "Europe/Lisbon": 0}
    fixed = {"America/Phoenix": -25200, "Pacific/Honolulu": -36000, "Asia/Tokyo": 32400, "Asia/Seoul": 32400, "Asia/Dubai": 14400, "Asia/Shanghai": 28800, "Asia/Hong_Kong": 28800, "Asia/Singapore": 28800, "America/Mexico_City": -21600}
    if zone in fixed:
        return fixed[zone]
    if zone in us:
        standard = us[zone]
        start = (sunday(year, 3) + 7) * 86400 + 7200 - standard
        end = sunday(year, 11) * 86400 + 7200 - standard - 3600
        return standard + (3600 if start <= tee_unix and tee_unix < end else 0)
    if zone in eu:
        start = sunday(year, 3, last=True) * 86400 + 3600
        end = sunday(year, 10, last=True) * 86400 + 3600
        return eu[zone] + (3600 if start <= tee_unix and tee_unix < end else 0)
    if zone in ["Australia/Sydney", "Australia/Melbourne", "Pacific/Auckland"]:
        standard = 43200 if zone == "Pacific/Auckland" else 36000
        month = 9 if zone == "Pacific/Auckland" else 10
        for y in [year - 1, year]:
            start = sunday(y, month, last=month == 9) * 86400 + 7200 - standard
            end_hour = 10800
            end = sunday(y + 1, 4) * 86400 + end_hour - standard - 3600
            if start <= tee_unix and tee_unix < end:
                return standard + 3600
        return standard
    info = fetch_json("https://timeapi.io/api/TimeZone/zone", {"timeZone": zone}, ttl=3600)
    if info != None and info.get("hasDayLightSaving") == False:
        return (info.get("standardUtcOffset") or {}).get("seconds")
    print("PGA PAIRINGS UNSUPPORTED TIMEZONE", zone)
    return None

def clock(tee_unix, offset):
    minutes = ((tee_unix + offset) % 86400) // 60
    hour = minutes // 60
    return "%d:%s%s" % (hour % 12 or 12, fmt.pad(minutes % 60), "A" if hour < 12 else "P")

def choose_event(ctx, scoreboard):
    events = scoreboard.get("events") or []
    if ctx.inputs.get("event", "Current / upcoming") != "Most recent":
        for event in events:
            if ((event.get("status") or {}).get("type") or {}).get("state") == "in":
                return event, None
        return (events[0], None) if events else (None, None)
    leagues = scoreboard.get("leagues") or []
    calendar = leagues[0].get("calendar") or [] if leagues else []
    past = [e for e in calendar if iso_unix(e.get("endDate")) != None and iso_unix(e.get("endDate")) < ctx.now.unix]
    if not past:
        previous = fetch_json(SB_URL, {"dates": str(ctx.now.year - 1)}, ttl=3600)
        if previous == None:
            return None, result("error", "CALENDAR UNAVAILABLE", "RETRY NEXT REFRESH")
        leagues = previous.get("leagues") or []
        calendar = leagues[0].get("calendar") or [] if leagues else []
        past = [e for e in calendar if iso_unix(e.get("endDate")) != None and iso_unix(e.get("endDate")) < ctx.now.unix]
    for event in sorted(past, key=lambda e: e["endDate"], reverse=True)[:3]:
        data = fetch_json(LB_URL, {"league": "pga", "event": event["id"]})
        if data == None:
            return None, result("error", "ESPN UNAVAILABLE", "RETRY NEXT REFRESH")
        for entry in data.get("events") or []:
            if str(entry.get("id")) == str(event["id"]) and ((entry.get("status") or {}).get("type") or {}).get("completed"):
                return entry, data
    return None, result("empty", "ALL CLEAR", "NO RECENT RESULTS")

def official_data(event):
    if iso_unix(event.get("date")) == None:
        return None, result("error", "EVENT DATA INCOMPLETE", "RETRY NEXT REFRESH")
    year = int(event["date"][:4])
    schedule = fetch_json(SCHEDULE_URL % year, ttl=3600)
    if schedule == None:
        return None, result("error", "SCHEDULE UNAVAILABLE", "RETRY NEXT REFRESH")
    key = event_key(event.get("name"))
    candidates = [t for t in schedule.get("tournaments") or [] if key and event_key(t.get("name")) == key]
    if len(candidates) != 1:
        return None, result("error", "EVENT MATCH FAILED", "TRY CURRENT EVENT")
    tournament = candidates[0]
    tournament_id = tournament.get("tournamentId")
    if type(tournament_id) != "string" or len(tournament_id) != 8 or tournament_id[:5] != "R%d" % year or not tournament_id[5:].isdigit():
        return None, result("error", "EVENT DATA INCOMPLETE", "RETRY NEXT REFRESH")
    # The route resolves by ID; avoid guessing a tournament's marketing slug.
    url = "https://www.pgatour.com/tournaments/%d/tournament/%s/tee-times" % (year, tournament_id)
    response = http.get(url, ttl_seconds=300)
    if response["status_code"] != 200:
        print("PGA PAIRINGS PAGE HTTP", response["status_code"], url)
        return None, result("error", "PAIRINGS UNAVAILABLE", "RETRY NEXT REFRESH")
    body = response["body"]
    if type(body) != "string":
        return None, result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")
    markers = ['id="__NEXT_DATA__"', "id='__NEXT_DATA__'"]
    markers = [marker for marker in markers if marker in body]
    if len(markers) != 1 or len(body.split(markers[0])) != 2:
        return None, result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")
    tail = body.split(markers[0], 1)[1]
    if ">" not in tail or "</script>" not in tail:
        return None, result("error", "PAIRINGS INCOMPLETE", "RETRY NEXT REFRESH")
    text = tail.split(">", 1)[1].split("</script>", 1)[0].strip()
    if not text.startswith("{") or not text.endswith("}"):
        return None, result("error", "PAIRINGS INCOMPLETE", "RETRY NEXT REFRESH")
    page = json.decode(text)
    props = page.get("props")
    if type(props) != "dict":
        return None, result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")
    props = props.get("pageProps")
    if type(props) != "dict":
        return None, result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")
    state = props.get("dehydratedState")
    if type(state) != "dict" or type(state.get("queries")) != "list":
        return None, result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")
    queries = state["queries"]
    matches = []
    for query in queries:
        if type(query) != "dict":
            continue
        key = query.get("queryKey") or []
        if type(key) == "list" and key and key[0] == "teeTimes":
            state = query.get("state")
            data = state.get("data") if type(state) == "dict" else None
            if type(data) == "dict" and data.get("id") == tournament_id:
                matches.append(data)
    if len(matches) == 1:
        return matches[0], None
    return None, result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")

def round_score(value):
    text = up(value)
    if text == "E":
        return 0
    number = text[1:] if text.startswith("+") or text.startswith("-") else text
    if not number or not number.isdigit():
        return None
    score = int(number) * (-1 if text.startswith("-") else 1)
    return score if score >= -99 and score <= 99 else None

def inactive_status(status):
    state = (status.get("type") or {}).get("name", "")
    display = up(status.get("displayValue"))
    labels = {
        "STATUS_CUT": "CUT",
        "STATUS_WITHDRAWN": "WD",
        "STATUS_WITHDRAW": "WD",
        "STATUS_DISQUALIFIED": "DQ",
        "STATUS_DISQUALIFICATION": "DQ",
        "STATUS_DID_NOT_START": "DNS",
    }
    if state in labels:
        return labels[state]
    return display if display in ["CUT", "WD", "DQ", "MDF", "DNS", "NOT IN FIELD"] else ""

def espn_player(raw, player, round_number):
    status = raw.get("status") or {}
    state = (status.get("type") or {}).get("name", "")
    inactive = inactive_status(status)
    if inactive:
        athlete = raw.get("athlete") or {}
        return {"name": up(player["displayName"]), "last": up(player["lastName"]), "amateur": bool(player.get("amateur") or raw.get("amateur") or athlete.get("amateur")), "score": None, "thru": None, "label": inactive}
    lines = [line for line in raw.get("linescores") or [] if line.get("period") == round_number and not line.get("isPlayoff")]
    if len(lines) > 1:
        return None
    score = round_score(lines[0].get("displayValue")) if lines else None
    period = status.get("period") or 0
    if type(period) != "int":
        return None
    if period > round_number or (period == round_number and state == "STATUS_FINISH"):
        thru = 18
    elif period < round_number or state == "STATUS_SCHEDULED":
        thru = None
        score = None
    else:
        thru = status.get("thru")
        if thru == None:
            return None
    if thru != None and (type(thru) != "int" or thru < 0 or thru > 18 or (thru > 0 and score == None)):
        return None
    athlete = raw.get("athlete") or {}
    return {"name": up(player["displayName"]), "last": up(player["lastName"]), "amateur": bool(player.get("amateur") or raw.get("amateur") or athlete.get("amateur")), "score": score, "thru": thru, "label": ""}

def live_model(ctx, favorites):
    scoreboard = fetch_json(SB_URL)
    if scoreboard == None:
        return result("error", "ESPN UNAVAILABLE", "RETRY NEXT REFRESH")
    event, data = choose_event(ctx, scoreboard)
    if event == None:
        return data or result("empty", "ALL CLEAR", "NO TOUR EVENT")
    if data == None:
        data = fetch_json(LB_URL, {"league": "pga", "event": event["id"]})
    if data == None:
        return result("error", "ESPN UNAVAILABLE", "RETRY NEXT REFRESH")
    events = [e for e in data.get("events") or [] if str(e.get("id")) == str(event["id"])]
    if len(events) != 1:
        return result("error", "EVENT DATA MISMATCH", "RETRY NEXT REFRESH")
    event = events[0]
    tee, error = official_data(event)
    if error != None:
        return error
    competitions = event.get("competitions") or []
    if len(competitions) != 1:
        return result("error", "SCORING FORMAT CHANGED", "REPORT APP ISSUE")
    competitors = competitions[0].get("competitors")
    if type(competitors) != "list":
        return result("error", "SCORING DATA INCOMPLETE", "RETRY NEXT REFRESH")
    raw_rounds = tee.get("rounds")
    if type(raw_rounds) != "list" or any([type(r) != "dict" for r in raw_rounds]):
        return result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")
    rounds = [r for r in raw_rounds if type(r.get("roundInt")) == "int" and r["roundInt"] >= 1 and r["roundInt"] <= 4]
    if raw_rounds and not rounds:
        return result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")
    round_number = tee.get("defaultRound")
    groups = []
    if rounds:
        selected = [r for r in rounds if r["roundInt"] == round_number]
        if len(selected) != 1:
            return result("error", "ROUND DATA UNAVAILABLE", "RETRY NEXT REFRESH")
        groups = selected[0].get("groups")
        if type(groups) != "list" or any([type(g) != "dict" or type(g.get("players")) != "list" for g in groups]):
            return result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")
        if any([type(p) != "dict" for g in groups for p in g["players"]]):
            return result("error", "PAIRINGS FORMAT CHANGED", "REPORT APP ISSUE")
    if groups and not competitors:
        return result("error", "SCORING DATA INCOMPLETE", "RETRY NEXT REFRESH")
    wanted = []
    seen = {}
    seen_favorites = {}
    for name in favorites:
        key = name_key(name)
        if not key:
            return result("error", "PLAYER NAME UNSUPPORTED", "CHECK FULL NAME / EVENT")
        matches = [(g, p) for g in groups for p in g.get("players") or [] if key in [name_key(p.get("displayName")), name_key(p.get("lastName"))]]
        field_matches = [p for p in competitors if key in [name_key((p.get("athlete") or {}).get("displayName")), name_key((p.get("athlete") or {}).get("lastName"))]]
        if len(matches) > 1 or len(field_matches) > 1:
            return result("error", "AMBIGUOUS PLAYER", "CHECK FULL NAME / EVENT")
        surname_match = (matches and key != name_key(matches[0][1].get("displayName"))) or (field_matches and key != name_key((field_matches[0].get("athlete") or {}).get("displayName")))
        if surname_match and any([not (p.get("athlete") or {}).get("lastName") for p in competitors]):
            return result("error", "FULL NAME REQUIRED", "CHECK FULL NAME / EVENT")
        if not matches:
            status = inactive_status(field_matches[0].get("status") or {}) if field_matches else ""
            action = ""
            if not status:
                if not groups:
                    status = "PAIRINGS PENDING"
                elif field_matches:
                    status = "NOT PAIRED"
                else:
                    status = "NOT ON LEADERBOARD"
                    action = "CHECK NAME OR EVENT"
            athlete = (field_matches[0].get("athlete") or {}) if field_matches else {}
            amateur = bool(field_matches[0].get("amateur") or athlete.get("amateur")) if field_matches else False
            wanted.append({"kind": "status", "name": up(athlete.get("displayName") or name), "status": status, "action": action, "event": up(event.get("name")), "amateur": amateur})
            continue
        group, player = matches[0]
        player_key = name_key(player.get("displayName"))
        repeated_favorite = player_key in seen_favorites
        seen_favorites[player_key] = True
        if not group.get("courseId") or group.get("startTee") not in [1, 10] or type(group.get("teeTime")) != "int" or group["teeTime"] <= 0:
            return result("error", "GROUP DATA INCOMPLETE", "RETRY NEXT REFRESH")
        identity = (group["courseId"], group["startTee"], group["teeTime"])
        if identity not in seen:
            seen[identity] = group
            wanted.append(group)
        elif seen[identity] != group:
            return result("error", "GROUP DATA CONFLICT", "RETRY NEXT REFRESH")
        elif repeated_favorite:
            wanted.append(group)
    if len(wanted) > 4:
        return result("error", "TOO MANY SELECTIONS", "TRACK FOUR PER APP")
    if not wanted:
        return result("empty", "ALL CLEAR", "FAVORITES NOT PAIRED", title=up(event["name"]))
    output = []
    for group in wanted:
        if group.get("kind") == "status":
            output.append(group)
            continue
        courses = [c for c in tee.get("courses") or [] if c.get("id") == group["courseId"]]
        if len(courses) != 1 or len(group.get("players") or []) < 1 or len(group.get("players") or []) > 3:
            return result("error", "GROUP DATA INCOMPLETE", "RETRY NEXT REFRESH")
        course = courses[0]
        if not course.get("courseName"):
            return result("error", "COURSE DATA INCOMPLETE", "RETRY NEXT REFRESH")
        players = []
        for player in group["players"]:
            if not player.get("displayName") or not player.get("lastName"):
                return result("error", "PLAYER DATA INCOMPLETE", "RETRY NEXT REFRESH")
            key = name_key(player["displayName"])
            official_matches = [p for g in groups for p in g.get("players") or [] if key and name_key(p.get("displayName")) == key]
            matches = [c for c in competitors if key and name_key((c.get("athlete") or {}).get("displayName")) == key]
            if len(official_matches) != 1:
                return result("error", "PLAYER MATCH UNAVAILABLE", "RETRY NEXT REFRESH")
            if len(matches) != 1:
                return result("error", "SCORE MATCH UNAVAILABLE", "RETRY NEXT REFRESH")
            parsed = espn_player(matches[0], player, round_number)
            if parsed == None:
                return result("error", "ROUND SCORE UNAVAILABLE", "RETRY NEXT REFRESH")
            players.append(parsed)
        values = [p["thru"] for p in players if not p["label"]]
        same = not values or all([value == values[0] for value in values])
        thru = values[0] if values and same else None
        epoch = group["teeTime"] // 1000
        year = int(event["date"][:4])
        offset = local_offset(tee.get("timezone") or "", epoch, year)
        if offset == None:
            return result("error", "LOCAL TIME UNAVAILABLE", "REPORT APP ISSUE")
        label = up(course["courseName"]).split(" - ")[-1].replace(" COURSE", "").replace(" GOLF CLUB", "").replace(" COUNTRY CLUB", "")
        output.append({"course": label, "start": group["startTee"], "tee": clock(epoch, offset), "thru": thru, "sync": not same, "players": players})
    return result("live", groups=output, round_number=round_number)

def get_model(ctx):
    preview = ctx.inputs.get("preview", "Live")
    favorites = []
    for key in ["favorite1", "favorite2", "favorite3", "favorite4"]:
        name = ctx.inputs.get(key, "").strip()
        if name and name != "None":
            parts = name.split(", ")
            favorites.append(parts[-1] + " " + ", ".join(parts[:-1]) if len(parts) > 1 else name)
    if preview == "Live" and favorites:
        return live_model(ctx, favorites)
    scenario = "In progress" if preview == "Live" else preview
    if scenario == "Error":
        return result("error", "PAIRINGS UNAVAILABLE", "RETRY NEXT REFRESH", demo=True)
    if scenario == "Empty":
        return result("empty", "ALL CLEAR", "NO SELECTED GROUPS", demo=True)
    return result("live", demo=True, groups=[sample_group(i, scenario) for i in range(len(GROUPS))], round_number=3)

def fit(c, text, fonts, width, suffix=""):
    text = text.upper()
    suffix = suffix.upper()
    for font in fonts:
        if c.text_width(text + suffix, font) <= width:
            return text + suffix, font
    font = fonts[-1]
    for length in range(len(text), -1, -1):
        clipped = text[:length].rstrip() + ".." + suffix
        if c.text_width(clipped, font) <= width:
            return clipped, font
    return "", font

def fitted_text(c, text, x, y, width, fonts, color, suffix=""):
    label, font = fit(c, text, fonts, width, suffix)
    c.text(label, x, y, font=font, color=color)

def fitted_name(c, player, x, y, width, compact=False, color=WHITE):
    suffix = " (A)" if player.get("amateur", False) else ""
    name = player["last"] if compact else player["name"]
    fonts = ["4x5"] if compact else ["5x7", "4x5"]
    fitted_text(c, name, x, y, width, fonts, color, suffix)

def score_text(score):
    if score == None:
        return "--"
    if score == 0:
        return "E"
    if score > 0:
        return "+%d" % score
    return str(score)

def thru_text(group):
    if group.get("sync"):
        return "SYNC"
    if group["thru"] == None:
        return "--"
    if group["thru"] == 18:
        return "F"
    return str(group["thru"]) + ("*" if group["start"] >= 10 else "")

def sample_group(index, scenario):
    source = GROUPS[index]
    thru = None if scenario == "Before tee time" else (18 if scenario == "Finished" else source["thru"])
    players = []
    for i in range(len(source["players"])):
        player = source["players"][i]
        amateur = scenario == "Amateurs" and i == 1
        name = LONG_NAMES[i] if scenario == "Long names" else player["name"]
        if amateur:
            name = "ALEXANDER EXAMPLE AMATEUR PLAYER"
        players.append({
            "name": name,
            "last": "EXAMPLE" if amateur else name.split(" ")[-1],
            "amateur": amateur or player.get("amateur", False),
            "score": None if thru == None else (-2 if scenario == "Tied" else player["score"]),
            "thru": thru,
            "label": "",
        })
    return {
        "course": source["course"],
        "start": source["start"],
        "tee": source["tee"],
        "thru": thru,
        "sync": False,
        "players": players,
    }

def state_screen(c, model):
    title = "DEMO PGA PAIRINGS" if model["demo"] else model["title"]
    fitted_text(c, title, LEFT, 0, 172, ["4x5"], GRAY)
    if model["mode"] == "empty":
        fitted_text(c, model["what"], LEFT, 10, 172, ["7x12", "6x8"], GREEN)
    else:
        fitted_text(c, model["what"], LEFT, 11, 172, ["6x8", "5x7"], AMBER)
    fitted_text(c, model["action"], LEFT, 25, 172, ["4x5"], GRAY)

def page_group(c, ctx, index):
    c.fill("black")
    model = get_model(ctx)
    if model["mode"] != "live":
        state_screen(c, model)
        return None, model
    if index >= len(model["groups"]):
        state_screen(c, result("empty", "NO FAVORITE SELECTED", "FOR THIS SLOT", demo=model["demo"]))
        return None, model
    group = model["groups"][index]
    if group.get("kind") == "status":
        fitted_text(c, "PGA " + group["event"], LEFT, 0, 172, ["4x5"], GRAY)
        fitted_text(c, group["name"], LEFT, 8, 172, ["6x8", "5x7", "4x5"], WHITE, " (A)" if group["amateur"] else "")
        if group.get("action"):
            fitted_text(c, group["status"], LEFT, 19, 172, ["5x7", "4x5"], AMBER)
            fitted_text(c, group["action"], LEFT, 27, 172, ["4x5"], GRAY)
        else:
            fitted_text(c, group["status"], LEFT, 19, 172, ["7x12", "6x8", "5x7"], AMBER)
        return None, model
    return group, model

def group_heading(c, group, model, compact=False):
    prefix = ("DEMO " if model["demo"] else "") + "RD%d" % model["round"]
    progress = "THRU " + thru_text(group)
    progress_width = RIGHT - LEFT - c.text_width(progress, "4x5") - 1
    columns_width = 154 - LEFT - c.text_width("RD", "4x5") - 1
    fitted_text(c, prefix + " " + group["course"], LEFT, 0, min(progress_width, columns_width), ["4x5"], GRAY, " " + group["tee"])
    if compact:
        c.text(progress, RIGHT, 0, font="4x5", color=AMBER if group["sync"] else GRAY, align="right")

def draw_group(c, ctx, index):
    group, model = page_group(c, ctx, index)
    if group == None:
        return
    group_heading(c, group, model)
    c.text("RD", 154, 0, font="4x5", color=GRAY, align="right")
    c.text("THRU", RIGHT, 0, font="4x5", color=GRAY, align="right")
    c.line(LEFT, 6, RIGHT, 6, RULE)
    players = group["players"]
    comparable = not group["sync"] and all([player["score"] != None for player in players])
    lowest = min([player["score"] for player in players]) if comparable else None
    for i in range(len(players)):
        player = players[i]
        y = 8 + i * (8 if len(players) == 3 else 10)
        if comparable and player["score"] == lowest:
            c.line(LEFT, y + 1, LEFT, y + 5, GREEN)
            c.pixel(LEFT + 1, y + 3, GREEN)
        fitted_name(c, player, 16, y, 116, color=WHITE)
        value = ("OUT" if player["label"] == "NOT IN FIELD" else player["label"]) or score_text(player["score"])
        thru = thru_text({"start": group["start"], "thru": player["thru"]})
        value, font = fit(c, value, ["5x7", "4x5"], 20)
        c.text(value, 154, y, font=font, color=WHITE, align="right")
        c.text(thru, RIGHT, y, font="5x7", color=GRAY, align="right")
    if len(players) == 2:
        caption = "TEE TIME LOCAL" if group["thru"] == None else ("ROUND COMPLETE" if group["thru"] == 18 else "LOW ROUND = GREEN MARK")
        if group["sync"]:
            caption = "FEED UPDATING"
        elif not comparable and any([p["label"] for p in players]):
            caption = "PLAYER INACTIVE"
        elif group["thru"] != None and group["thru"] < 18 and group["start"] >= 10:
            caption = "* BACK NINE START"
        c.text(caption, 16, 27, font="4x5", color=GRAY)

def draw_players(c, ctx, index):
    group, model = page_group(c, ctx, index)
    if group == None:
        return
    group_heading(c, group, model, compact=True)
    c.line(LEFT, 6, RIGHT, 6, RULE)
    players = group["players"]
    comparable = not group["sync"] and all([player["score"] != None for player in players])
    lowest = min([player["score"] for player in players]) if comparable else None
    tile_width = 54
    tile_gap = 5
    total_width = len(players) * tile_width + (len(players) - 1) * tile_gap
    first_x = LEFT + (RIGHT - LEFT + 1 - total_width) // 2
    for i in range(len(players)):
        player = players[i]
        x = first_x + i * (tile_width + tile_gap)
        if comparable and player["score"] == lowest:
            c.line(x + 3, 10, x + 3, 21, GREEN)
        value = ("OUT" if player["label"] == "NOT IN FIELD" else player["label"]) or score_text(player["score"])
        value, font = fit(c, value, ["10x16", "7x12", "5x7", "4x5"], 44)
        c.text(value, x + 28, 8, font=font, color=WHITE, align="center")
        suffix = " (A)" if player.get("amateur", False) else ""
        label, font = fit(c, player["last"], ["4x5"], tile_width, suffix)
        c.text(label, x + 27, 27, font=font, color=GRAY, align="center")

def group_one(c, ctx):
    draw_group(c, ctx, 0)

def players_one(c, ctx):
    draw_players(c, ctx, 0)

def group_two(c, ctx):
    draw_group(c, ctx, 1)

def players_two(c, ctx):
    draw_players(c, ctx, 1)

def group_three(c, ctx):
    draw_group(c, ctx, 2)

def players_three(c, ctx):
    draw_players(c, ctx, 2)

def group_four(c, ctx):
    draw_group(c, ctx, 3)

def players_four(c, ctx):
    draw_players(c, ctx, 3)
