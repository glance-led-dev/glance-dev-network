# Ohio Sports Live | one 384 x 32 scroll frame
# ESPN team schedule feeds; no API key required.
BASE = "https://site.api.espn.com/apis/site/v2/sports/"
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

def schedule(league, team):
    r = http.get(BASE + league + "/teams/" + team + "/schedule", ttl_seconds=120)
    if r.get("status_code") != 200 or r.get("json") == None:
        return None
    return r["json"].get("events", [])

def game_status(event):
    comps = event.get("competitions", [])
    if not comps:
        return {}
    return comps[0].get("status", event.get("status", {}))

def choose_game(events):
    upcoming = None
    last = None
    for event in events:
        state = game_status(event).get("type", {}).get("state", "")
        if state == "in":
            return event
        if state == "pre":
            if upcoming == None or event.get("date", "") < upcoming.get("date", ""):
                upcoming = event
        if state == "post":
            if last == None or event.get("date", "") > last.get("date", ""):
                last = event
    return upcoming if upcoming != None else last

def score(side):
    s = side.get("score", "-")
    if type(s) == "dict":
        return str(s.get("displayValue", s.get("value", "-")))
    return str(s)

def abbrev(side):
    return str(side.get("team", {}).get("abbreviation", "TBD")).upper()[:4]

def date_label(event):
    d = event.get("date", "")
    if len(d) >= 10:
        m = int(d[5:7])
        if m >= 1 and m <= 12:
            return MONTHS[m-1] + " " + str(int(d[8:10]))
    return "TBD"

# Each team occupies one 96-pixel section. GLANCE SCROLL firmware
# moves the complete image; app.star itself does not animate pixels.
def center(c, x, text, y, color, font="5x7"):
    text = str(text).upper()
    if c.text_width(text, font=font) > 80:
        font = "4x5"
    # Keep all text inside its own section, even with unexpected API strings.
    if c.text_width(text, font=font) > 80:
        for n in range(len(text)):
            if c.text_width(text, font=font) <= 80:
                break
            text = text[:-1]
    c.text(text, x + 48, y, font=font, color=color, align="center")

def draw(c, league, team, title, accent, secondary, x):
    c.rect(x+8, 0, x+87, 1, fill=accent)
    center(c, x, title, 3, accent)
    c.line(x+8, 11, x+87, 11, secondary)
    events = schedule(league, team)
    if events == None:
        center(c, x, "NO DATA", 14, "white", "6x8")
        center(c, x, "RETRY SOON", 25, "gray", "4x5")
        return
    event = choose_game(events)
    if event == None:
        center(c, x, "OFFSEASON", 14, "white", "6x8")
        center(c, x, "SCHEDULE TBD", 25, "gray", "4x5")
        return
    comps = event.get("competitions", [])
    own = None
    opp = None
    if comps:
        for side in comps[0].get("competitors", []):
            if str(side.get("team", {}).get("id", "")) == team:
                own = side
            else:
                opp = side
    if own == None or opp == None:
        center(c, x, "MATCHUP TBD", 14, "white")
        return
    status = game_status(event)
    kind = status.get("type", {})
    state = kind.get("state", "")
    if state == "pre":
        relation = " VS " if own.get("homeAway") == "home" else " AT "
        center(c, x, abbrev(own) + relation + abbrev(opp), 14, "white", "6x8")
        detail = str(kind.get("shortDetail", "")).upper()
        if detail and detail != "SCHEDULED" and c.text_width(detail, font="4x5") <= 80:
            center(c, x, detail, 25, "gray", "4x5")
        else:
            center(c, x, date_label(event) + " NEXT", 25, "gray", "4x5")
        return
    matchup = abbrev(own) + " " + score(own) + " - " + score(opp) + " " + abbrev(opp)
    center(c, x, matchup, 15, "white")
    if state == "post":
        result = "WIN" if own.get("winner", False) else ("LOSS" if opp.get("winner", False) else "TIE")
        color = "green" if result == "WIN" else ("red" if result == "LOSS" else "white")
        center(c, x, "FINAL " + result, 25, color, "4x5")
    elif state == "in":
        period = status.get("period", 0)
        if league == "baseball/mlb":
            label = kind.get("shortDetail", "") or ("INNING " + str(period))
        elif kind.get("name", "") == "STATUS_HALFTIME":
            label = "HALFTIME"
        else:
            quarter = "Q" + str(period) if period <= 4 else "OT" + str(period-4)
            label = quarter + " " + str(status.get("displayClock", "LIVE"))
        center(c, x, label, 25, accent, "4x5")
    else:
        center(c, x, "CHECK STATUS", 25, "gray", "4x5")

def main(c, ctx):
    c.fill("black")
    draw(c, "football/college-football", "194", "OHIO STATE", "#EE2639", "#A7A8AA", 0)
    draw(c, "football/nfl", "5", "BROWNS", "#FF5500", "#75402B", 96)
    draw(c, "baseball/mlb", "5", "GUARDIANS", "#E31937", "#204C83", 192)
    draw(c, "basketball/nba", "5", "CAVALIERS", "#FDBB30", "#860038", 288)

# Compatibility page for older manifests listing "cleveland".
# The current manifest uses only main for one continuous four-team scroll.
def cleveland(c, ctx):
    c.fill("black")
    x = max(0, (c.width - 192) // 2)
    draw(c, "baseball/mlb", "5", "GUARDIANS", "#E31937", "#204C83", x)
    draw(c, "basketball/nba", "5", "CAVALIERS", "#FDBB30", "#860038", x + 96)
