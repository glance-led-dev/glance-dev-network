# Nebraska Sports: clean 192x32 layout with team schedules and bundled logos

TEAM_SCHEDULE_URLS = {
    "football": "https://site.api.espn.com/apis/site/v2/sports/football/college-football/teams/158/schedule",
    "men's basketball": "https://site.api.espn.com/apis/site/v2/sports/basketball/mens-college-basketball/teams/158/schedule",
    "women's basketball": "https://site.api.espn.com/apis/site/v2/sports/basketball/womens-college-basketball/teams/158/schedule",
    "baseball": "https://site.api.espn.com/apis/site/v2/sports/baseball/college-baseball/teams/158/schedule",
    "softball": "https://site.api.espn.com/apis/site/v2/sports/softball/college-softball/teams/158/schedule",
    "volleyball": "https://site.api.espn.com/apis/site/v2/sports/volleyball/womens-college-volleyball/teams/158/schedule",
}

SPORT_LABELS = {
    "football": "FOOTBALL",
    "men's basketball": "MEN'S BBALL",
    "women's basketball": "WOMEN'S BBALL",
    "baseball": "BASEBALL",
    "softball": "SOFTBALL",
    "volleyball": "VOLLEYBALL",
}

LOGOS = {
    "NEB": "neb.png",
    "FLA": "fla.png",
    # add more teams as you drop in PNGs
}

def pick_game(events, mode):
    if mode == "Live / Today":
        for ev in events:
            if ev.get("competitions", [{}])[0].get("status", {}).get("type", {}).get("state", "") == "in":
                return ev
        for ev in events:
            if ev.get("competitions", [{}])[0].get("status", {}).get("type", {}).get("state", "") == "pre":
                return ev
        return events[-1] if len(events) > 0 else None
    elif mode == "Next Game":
        for ev in events:
            if ev.get("competitions", [{}])[0].get("status", {}).get("type", {}).get("state", "") == "pre":
                return ev
        return None
    else: # Recent Results
        last_post = None
        for ev in events:
            if ev.get("competitions", [{}])[0].get("status", {}).get("type", {}).get("state", "") == "post":
                last_post = ev
        return last_post

def format_status(status_text, state):
    txt = status_text.upper().strip()
    if state == "pre":
        txt = txt.replace(" - ", " ").replace(" EST", "")
    if state == "in":
        return "LIVE " + txt
    return txt

def main(c, ctx):
    c.fill("black")

    raw_sports = ctx.inputs.get("setting1", ["football"])
    if type(raw_sports) == "list":
        sports = [str(s).strip().lower() for s in raw_sports if str(s).strip() != ""]
    else:
        sports = [s.strip().lower() for s in str(raw_sports).split(",") if s.strip() != ""]

    if len(sports) == 0:
        sports = ["football"]

    mode = ctx.inputs.get("setting2", "Live / Today")

    results = []
    for sport in sports:
        url = TEAM_SCHEDULE_URLS.get(sport)
        if not url:
            continue

        res = http.get(url)
        if res["status_code"] != 200:
            continue

        data = res["json"] if "json" in res else res.get("body", {})
        if type(data) == "string":
            data = json.decode(data)

        events = data.get("events", [])
        if len(events) == 0:
            continue

        selected = pick_game(events, mode)
        if selected:
            results.append({"sport": sport, "game": selected})

    # Empty state
    if len(results) == 0:
        c.text_center("NEBRASKA SPORTS", 4, font="6x8", color="red")
        c.text_center("NO " + mode.upper(), 19, font="5x7", color="white")
        return

    # Rotate across selected sports
    idx = 0
    if len(results) > 1:
        ts = ctx.get("time", 0) if type(ctx) == "dict" else 0
        idx = int(ts / 15) % len(results) if ts else 0

    entry = results[idx]
    sport = entry["sport"]
    selected = entry["game"]

    # Row 1: Sport header (+ page count if multiple)
    label = SPORT_LABELS.get(sport, sport.upper())
    header = label
    if len(results) > 1:
        header = header + " " + str(idx + 1) + "/" + str(len(results))
    c.text_center(header, 1, font="5x7", color="red")

    # Row 2: Matchup or score
    comp = selected.get("competitions", [{}])[0]
    competitors = comp.get("competitors", [])
    status_type = comp.get("status", {}).get("type", {})
    status_text = status_type.get("shortDetail", "")
    state = status_type.get("state", "")

    a1 = ""
    a2 = ""

    if len(competitors) >= 2:
        t1 = competitors[0]
        t2 = competitors[1]
        a1 = t1.get("team", {}).get("abbreviation", "?")
        a2 = t2.get("team", {}).get("abbreviation", "?")
        s1 = t1.get("score", {})
        s2 = t2.get("score", {})
        s1_val = s1.get("displayValue", "0") if type(s1) == "dict" else str(s1)
        s2_val = s2.get("displayValue", "0") if type(s2) == "dict" else str(s2)

        if state == "pre":
            line = a1 + " VS " + a2
        else:
            line = a1 + " " + s1_val + " - " + s2_val + " " + a2
    else:
        line = selected.get("shortName", "GAME FOUND")

    c.text_center(line, 11, font="6x8", color="white")

    # Row 3: Color-coded status
    status_color = "green" if state == "in" else ("yellow" if state == "pre" else "white")
    c.text_center(format_status(status_text, state), 23, font="5x7", color=status_color)

    # Bundled team logos on left (x=2) and right (x=166)
    if a1 in LOGOS:
        c.image(LOGOS[a1], 2, 4, 24, 24)
    if a2 in LOGOS:
        c.image(LOGOS[a2], 166, 4, 24, 24)