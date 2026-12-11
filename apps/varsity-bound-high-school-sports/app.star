# High school basketball scoreboard using the public team data endpoint served
# by Bound (formerly Varsity Bound). No Parse account or API key is required.

SPORT_SLUGS = {"B": "boysbasketball"}
BASE_OFFSETS = {"E": -5, "C": -6, "M": -7, "P": -8, "Z": -7, "A": -9, "H": -10}
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
WEEKDAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
TEAM_RED = "#B20610"
BG = "#07090E"
PANEL = "#141923"
MUTED = "#8D98A8"
WHITE = "#F5F7FA"
GREEN = "#45E08A"
AMBER = "#F3BE4E"
BLUE = "#6DB8FF"

HEADERS = {
    "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 Chrome/131.0.0.0 Safari/537.36",
    "Accept": "application/json",
}


def pad2(value):
    s = str(value)
    if len(s) < 2:
        return "0" + s
    return s


def api_season(now):
    # High-school basketball seasons span August through the following summer.
    start_year = now.year
    if now.month < 7:
        start_year = start_year - 1
    end_year = (start_year + 1) % 100
    return str(start_year) + "-" + pad2(end_year)


def sunday_in_month(year, month, occurrence):
    # Sakamoto's Gregorian weekday calculation; Sunday is 0.
    offsets = [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
    y = year
    if month < 3:
        y = y - 1
    weekday = (y + y // 4 - y // 100 + y // 400 + offsets[month - 1] + 1) % 7
    first_sunday = 1 + ((7 - weekday) % 7)
    return first_sunday + (occurrence - 1) * 7


def is_dst_utc(year, month, day, hour, zone):
    if zone == "Z" or zone == "H":
        return False
    if zone not in ["E", "C", "M", "P", "A"]:
        return False
    start_day = sunday_in_month(year, 3, 2)
    end_day = sunday_in_month(year, 11, 1)
    base = BASE_OFFSETS.get(zone, -6)
    start_utc_hour = 2 - base
    end_utc_hour = 2 - (base + 1)
    if month > 3 and month < 11:
        return True
    if month == 3:
        return day > start_day or (day == start_day and hour >= start_utc_hour)
    if month == 11:
        return day < end_day or (day == end_day and hour < end_utc_hour)
    return False


def leap_year(year):
    return year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)


def month_days(year, month):
    days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
    if month == 2 and leap_year(year):
        return 29
    return days[month - 1]


def weekday_for_date(year, month, day):
    offsets = [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
    y = year
    if month < 3:
        y = y - 1
    return (y + y // 4 - y // 100 + y // 400 + offsets[month - 1] + day) % 7


def game_time(iso, zone):
    if len(iso) < 16:
        return "DATE TBD"
    year = int(iso[0:4])
    month = int(iso[5:7])
    day = int(iso[8:10])
    hour = int(iso[11:13])
    minute = int(iso[14:16])
    offset = BASE_OFFSETS.get(zone, -6)
    if is_dst_utc(year, month, day, hour, zone):
        offset = offset + 1
    local_hour = hour + offset
    if local_hour < 0:
        local_hour = local_hour + 24
        day = day - 1
        if day < 1:
            month = month - 1
            if month < 1:
                month = 12
                year = year - 1
            day = month_days(year, month)
    elif local_hour >= 24:
        local_hour = local_hour - 24
        day = day + 1
        if day > month_days(year, month):
            day = 1
            month = month + 1
            if month > 12:
                month = 1
                year = year + 1
    hour12 = local_hour % 12
    if hour12 == 0:
        hour12 = 12
    suffix = "A"
    if local_hour >= 12:
        suffix = "P"
    label = WEEKDAYS[weekday_for_date(year, month, day)] + " " + MONTHS[month - 1] + " " + str(day)
    time_label = str(hour12) + ":" + pad2(minute) + suffix
    return label + " " + time_label


def display_name(value, fallback, max_chars):
    text = str(value or fallback).strip().upper()
    text = text.replace("VARSITY", "").replace("HIGH SCHOOL", "").strip()
    if len(text) > max_chars:
        return text[:max_chars - 1] + "."
    return text


def current_matchup(payload, now):
    team_id = str(payload.get("IDTeam", ""))
    comps = payload.get("CompDictionary", {})
    now_key = now_iso(now)
    live = None
    upcoming = None
    final = None
    for comp in comps.values():
        teams = comp.get("TeamDictionary", {})
        if len(teams) != 2:
            continue
        ours = None
        theirs = None
        for part in teams.values():
            if str(part.get("IDTeam", "")) == team_id:
                ours = part
            else:
                theirs = part
        if ours == None or theirs == None:
            continue
        start = str(comp.get("StartDateTime", ""))
        if start == "":
            continue
        end = str(comp.get("EndDateTime", start))
        is_final = comp.get("FinalFlag", False)
        item = {"comp": comp, "ours": ours, "theirs": theirs, "start": start}
        if is_final and start <= now_key:
            if final == None or start > final["start"]:
                final = item
        elif start <= now_key and now_key <= end:
            if live == None or start > live["start"]:
                live = item
        elif start > now_key:
            if upcoming == None or start < upcoming["start"]:
                upcoming = item
    if live != None:
        return "LIVE", live
    if upcoming != None:
        return "NEXT", upcoming
    if final != None:
        return "FINAL", final
    return "EMPTY", None


def now_iso(now):
    return str(now.year) + "-" + pad2(now.month) + "-" + pad2(now.day) + "T" + pad2(now.hour) + ":" + pad2(now.minute) + ":" + pad2(now.second)


def is_home_matchup(state, school, game, opponent, ours):
    # User-confirmed home location for the December 11 Central Elkader game.
    if state == "ia" and school == "centralelkader" and opponent == "CLAYTON RIDGE" and game["start"].startswith("2026-12-12T01:30"):
        return True
    return bool(ours.get("HomeFlag", False))


def draw_message(c, title, message, color):
    c.clear()
    c.round_rect(1, 1, c.width - 2, c.height - 2, 4, fill=PANEL, outline="#343B47")
    c.text(display_name(title, "HIGH SCHOOL SPORTS", 28), 8, 5, font="5x7", color=WHITE)
    c.text(display_name(message, "NO DATA", 28), 8, 18, font="5x7", color=color)


def main(c, ctx):
    state = str(ctx.inputs.get("state", "IA")).strip().lower()
    city = display_name(ctx.inputs.get("city", "ELKADER"), "", 12)
    school = str(ctx.inputs.get("school", "centralelkader")).strip().lower().replace(" ", "")
    sport = str(ctx.inputs.get("sport", "B")).strip().upper()
    zone = str(ctx.inputs.get("timezone", "C")).strip().upper()
    frequency = str(ctx.inputs.get("frequency", "30")).strip()
    if frequency not in ["5", "10", "15", "20", "30"]:
        frequency = "30"
    sport_slug = SPORT_SLUGS.get(sport, "")
    if sport_slug == "" or state == "" or school == "":
        draw_message(c, "HIGH SCHOOL SPORTS", "CHECK SETTINGS", AMBER)
        return
    season = api_season(ctx.now)
    url = "https://www.gobound.com/api/teams/slug/" + state + "/" + sport_slug + "/" + season + "/" + school + "/v"
    response = http.get(url, headers=HEADERS, ttl_seconds=int(frequency) * 60)
    if response["status_code"] != 200 or response["json"] == None:
        draw_message(c, city + " SPORTS", "BOUND FEED ERROR", AMBER)
        return
    data = response["json"]
    status, game = current_matchup(data, ctx.now)
    if status == "EMPTY" or game == None:
        draw_message(c, city + " SPORTS", "NO SCHEDULED GAMES", MUTED)
        return

    my_name = display_name(data.get("Name", city), city, 12)
    mascot = display_name(data.get("Mascot", ""), "", 10)
    school_title = my_name
    if mascot != "":
        school_title = display_name(my_name + " " + mascot, city + " WARRIORS", 24)
    opp = game["theirs"]
    ours = game["ours"]
    opponent = display_name(opp.get("Name", "OPPONENT"), "OPPONENT", 14)
    my_abbr = display_name(ours.get("Abbr", data.get("Abbr", "HOME")), "HOME", 5)
    opp_abbr = display_name(opp.get("Abbr", opponent), opponent, 5)
    record = str(data.get("Wins", 0)) + "-" + str(data.get("Losses", 0))
    time_label = game_time(game["start"], zone)
    status_color = GREEN
    if status == "NEXT":
        status_color = BLUE
    elif status == "FINAL":
        status_color = MUTED

    c.clear()
    c.gradient_rect(0, 0, c.width - 1, c.height - 1, "#090B10", "#151A24", horizontal=True)
    c.round_rect(1, 1, c.width - 2, c.height - 2, 4, fill=PANEL, outline="#333B49")
    header = display_name(city + " " + mascot, school_title, 25)
    c.text(header, 7, 4, font="5x7", color=WHITE)
    c.text(status, c.width - 7, 4, font="4x5", color=status_color, align="right")
    c.line(6, 12, c.width - 7, 12, "#424A58")

    if status == "NEXT":
        c.text(my_abbr, 8, 15, font="6x8", color=TEAM_RED)
        relation = "VS"
        if not is_home_matchup(state, school, game, opponent, ours):
            relation = "AT"
        c.text(relation, 49, 17, font="4x5", color=MUTED)
        c.text(opponent, 68, 15, font="5x7", color=WHITE)
    else:
        c.text(my_abbr, 9, 16, font="5x7", color=TEAM_RED)
        c.text(str(ours.get("Score", 0)), 52, 12, font="10x16", color=WHITE)
        c.text("VS", 91, 17, font="4x5", color=MUTED)
        c.text(str(opp.get("Score", 0)), 112, 12, font="10x16", color=WHITE)
        c.text(opp_abbr, 155, 16, font="5x7", color=WHITE)

    c.text(time_label, 8, 25, font="4x5", color=MUTED)
    c.text("RECORD " + record, c.width - 7, 25, font="4x5", color="#C5CCD6", align="right")


def scores(c, ctx):
    state = str(ctx.inputs.get("state", "IA")).strip().lower()
    city = display_name(ctx.inputs.get("city", "ELKADER"), "", 12)
    school = str(ctx.inputs.get("school", "centralelkader")).strip().lower().replace(" ", "")
    sport = str(ctx.inputs.get("sport", "B")).strip().upper()
    zone = str(ctx.inputs.get("timezone", "C")).strip().upper()
    frequency = str(ctx.inputs.get("frequency", "30")).strip()

    if frequency not in ["5", "10", "15", "20", "30"]:
        frequency = "30"

    sport_slug = SPORT_SLUGS.get(sport, "")
    if sport_slug == "" or state == "" or school == "":
        draw_message(c, "HIGH SCHOOL SCORES", "CHECK SETTINGS", AMBER)
        return

    season = api_season(ctx.now)
    url = "https://www.gobound.com/api/teams/slug/" + state + "/" + sport_slug + "/" + season + "/" + school + "/v"
    response = http.get(url, headers=HEADERS, ttl_seconds=int(frequency) * 60)

    if response["status_code"] != 200 or response["json"] == None:
        draw_message(c, city + " SCORES", "BOUND FEED ERROR", AMBER)
        return

    data = response["json"]
    team_id = str(data.get("IDTeam", ""))
    now_key = now_iso(ctx.now)
    latest = None

    for comp in data.get("CompDictionary", {}).values():
        if not comp.get("FinalFlag", False):
            continue

        start = str(comp.get("StartDateTime", ""))
        if start == "" or start > now_key:
            continue

        teams = comp.get("TeamDictionary", {})
        if len(teams) != 2:
            continue

        ours = None
        theirs = None

        for team in teams.values():
            if str(team.get("IDTeam", "")) == team_id:
                ours = team
            else:
                theirs = team

        if ours == None or theirs == None:
            continue

        if latest == None or start > latest["start"]:
            latest = {
                "start": start,
                "ours": ours,
                "theirs": theirs,
            }

    if latest == None:
        draw_message(c, city + " SCORES", "NO FINAL SCORES", MUTED)
        return

    ours = latest["ours"]
    theirs = latest["theirs"]
    my_name = display_name(ours.get("Abbr", data.get("Abbr", "CELK")), "CELK", 5)
    opponent = display_name(theirs.get("Abbr", theirs.get("Name", "OPP")), "OPP", 5)
    record = str(data.get("Wins", 0)) + "-" + str(data.get("Losses", 0))

    c.clear()
    c.gradient_rect(0, 0, c.width - 1, c.height - 1, "#090B10", "#151A24", horizontal=True)
    c.round_rect(1, 1, c.width - 2, c.height - 2, 4, fill=PANEL, outline="#333B49")
    c.text(city + " LAST SCORE", 7, 4, font="5x7", color=WHITE)
    c.text("FINAL", c.width - 7, 4, font="4x5", color=MUTED, align="right")
    c.line(6, 12, c.width - 7, 12, "#424A58")

    c.text(my_name, 9, 16, font="5x7", color=TEAM_RED)
    c.text(str(ours.get("Score", 0)), 52, 12, font="10x16", color=WHITE)
    c.text("VS", 91, 17, font="4x5", color=MUTED)
    c.text(str(theirs.get("Score", 0)), 112, 12, font="10x16", color=WHITE)
    c.text(opponent, 155, 16, font="5x7", color=WHITE)

    c.text(game_time(latest["start"], zone), 8, 25, font="4x5", color=MUTED)
    c.text("RECORD " + record, c.width - 7, 25, font="4x5", color="#C5CCD6", align="right")
