def days_from_civil(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = (yy if yy >= 0 else yy - 399) // 400
    yoe = yy - era * 400
    mp = m + (-3 if m > 2 else 9)
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


def central_tipoff(date_string):
    year = int(date_string[:4])
    month = int(date_string[5:7])
    day = int(date_string[8:10])
    hour = int(date_string[11:13])
    minute = int(date_string[14:16])

    event_minutes = days_from_civil(year, month, day) * 1440
    event_minutes = event_minutes + hour * 60 + minute

    march_first = days_from_civil(year, 3, 1)
    march_weekday = (march_first + 4) % 7
    second_sunday = 1 + ((7 - march_weekday) % 7) + 7
    dst_start = days_from_civil(year, 3, second_sunday) * 1440 + 480

    nov_first = days_from_civil(year, 11, 1)
    nov_weekday = (nov_first + 4) % 7
    first_sunday = 1 + ((7 - nov_weekday) % 7)
    dst_end = days_from_civil(year, 11, first_sunday) * 1440 + 420

    offset = -6
    if event_minutes >= dst_start and event_minutes < dst_end:
        offset = -5

    local_minutes = event_minutes + offset * 60
    local_hour = (local_minutes // 60) % 24
    local_minute = local_minutes % 60

    suffix = "AM"
    if local_hour >= 12:
        suffix = "PM"

    display_hour = local_hour % 12
    if display_hour == 0:
        display_hour = 12

    minute_text = str(local_minute)
    if local_minute < 10:
        minute_text = "0" + minute_text

    return str(display_hour) + ":" + minute_text + " " + suffix + " CT"


def event_unix(date_string):
    year = int(date_string[:4])
    month = int(date_string[5:7])
    day = int(date_string[8:10])
    hour = int(date_string[11:13])
    minute = int(date_string[14:16])
    second = 0

    if len(date_string) >= 19:
        second = int(date_string[17:19])

    # ESPN event timestamps are UTC.
    return (days_from_civil(year, month, day) * 86400 +
            hour * 3600 + minute * 60 + second)



def basketball_opponent_label(name):
    upper_name = str(name).upper()

    # Show Vanderbilt in full; omit the nickname so the label stays concise.
    if "VANDERBILT" in upper_name or "COMMODORES" in upper_name:
        return "VANDERBILT"

    return upper_name

def fit_text(c, value, max_width, font):
    output = ""
    for i in range(len(value)):
        candidate = output + value[i]
        if c.text_width(candidate, font=font) <= max_width:
            output = candidate
        else:
            break
    return output


def fit_text_from(c, value, start, max_width, font):
    output = ""
    end = start
    for i in range(start, len(value)):
        candidate = output + value[i]
        if c.text_width(candidate, font=font) <= max_width:
            output = candidate
            end = i + 1
        else:
            break
    return (output, end)


def draw_badge(c, label, x, y, bg, fg):
    width = c.text_width(label, font="4x5") + 6
    c.rect(x, y, x + width - 1, y + 8, fill=bg)
    c.text(label, x + 3, y + 2, font="4x5", color=fg)


def wrap_text_from(c, value, start, max_width, font):
    line, end = fit_text_from(c, value, start, max_width, font)
    if end < len(value):
        last_space = -1
        for i in range(start, end):
            if value[i] == " ":
                last_space = i
        if last_space > start:
            line = value[start:last_space]
            end = last_space + 1
    return (line, end)


def countdown_label(remaining, prefix):
    if remaining < 0:
        return "STARTING"
    elif remaining < 3600:
        return prefix + " IN <1H"
    elif remaining < 172800:
        return prefix + " IN " + str(remaining // 3600) + "H"

    days_left = (remaining + 86399) // 86400
    return prefix + " IN " + str(days_left) + "D"


def rss_timestamp(date_text):
    if len(date_text) < 25:
        return 0

    day = int(date_text[5:7])
    month_text = date_text[8:11].upper()
    year = int(date_text[12:16])
    hour = int(date_text[17:19])
    minute = int(date_text[20:22])
    second = int(date_text[23:25])

    month = 0
    if month_text == "JAN":
        month = 1
    elif month_text == "FEB":
        month = 2
    elif month_text == "MAR":
        month = 3
    elif month_text == "APR":
        month = 4
    elif month_text == "MAY":
        month = 5
    elif month_text == "JUN":
        month = 6
    elif month_text == "JUL":
        month = 7
    elif month_text == "AUG":
        month = 8
    elif month_text == "SEP":
        month = 9
    elif month_text == "OCT":
        month = 10
    elif month_text == "NOV":
        month = 11
    elif month_text == "DEC":
        month = 12

    if month == 0:
        return 0

    stamp = (days_from_civil(year, month, day) * 86400 +
             hour * 3600 + minute * 60 + second)

    if len(date_text) >= 31:
        zone = date_text[26:31]
        if zone[0] == "+":
            zone_hours = int(zone[1:3])
            zone_minutes = int(zone[3:5])
            stamp = stamp - zone_hours * 3600 - zone_minutes * 60
        elif zone[0] == "-":
            zone_hours = int(zone[1:3])
            zone_minutes = int(zone[3:5])
            stamp = stamp + zone_hours * 3600 + zone_minutes * 60

    return stamp


def iso_timestamp(date_string):
    if len(date_string) < 19:
        return 0

    year = int(date_string[:4])
    month = int(date_string[5:7])
    day = int(date_string[8:10])
    hour = int(date_string[11:13])
    minute = int(date_string[14:16])
    second = int(date_string[17:19])

    stamp = (days_from_civil(year, month, day) * 86400 +
             hour * 3600 + minute * 60 + second)

    if len(date_string) >= 25:
        zone_mark = date_string[19:20]
        if zone_mark == "+":
            zone_hours = int(date_string[20:22])
            zone_minutes = int(date_string[23:25])
            stamp = stamp - zone_hours * 3600 - zone_minutes * 60
        elif zone_mark == "-":
            zone_hours = int(date_string[20:22])
            zone_minutes = int(date_string[23:25])
            stamp = stamp + zone_hours * 3600 + zone_minutes * 60

    return stamp


def stat_index(names, wanted):
    for i in range(len(names)):
        if names[i] == wanted:
            return i
    return -1


def stat_value(values, index):
    if index < 0 or index >= len(values):
        return "0"

    value = values[index]
    if value == None or value == "" or value == "-":
        return "0"

    return str(value)


def stat_number(value):
    if value == None or value == "" or value == "-":
        return 0
    return int(value)


def player_stat_lines(summary_data, team_id):
    candidates = []
    boxscore = summary_data.get("boxscore", {})
    player_groups = boxscore.get("players", [])

    for group in player_groups:
        team = group.get("team", {})
        if str(team.get("id", "")) != team_id:
            continue

        statistics = group.get("statistics", [])
        if len(statistics) == 0:
            continue

        stat_block = statistics[0]
        names = stat_block.get("names", [])
        athletes = stat_block.get("athletes", [])

        minutes_index = stat_index(names, "MIN")
        points_index = stat_index(names, "PTS")
        rebounds_index = stat_index(names, "REB")
        assists_index = stat_index(names, "AST")

        for entry in athletes:
            if entry.get("didNotPlay", False):
                continue

            athlete = entry.get("athlete", {})
            values = entry.get("stats", [])

            minutes = stat_value(values, minutes_index)
            if (minutes == "0" or minutes == "0:00" or
                minutes == "00:00" or minutes == ""):
                continue

            player_name = athlete.get("shortName", "")
            if player_name == "":
                player_name = athlete.get("displayName", "PLAYER")

            jersey = athlete.get("jersey", "")
            if jersey != "":
                player_name = "#" + str(jersey) + " " + player_name

            points = stat_value(values, points_index)
            rebounds = stat_value(values, rebounds_index)
            assists = stat_value(values, assists_index)

            candidates.append({
                "points_num": stat_number(points),
                "line": (player_name.upper() + " " + points + "P " +
                         rebounds + "R " + assists + "A")
            })

    first = None
    second = None

    for player in candidates:
        if first == None or player["points_num"] > first["points_num"]:
            second = first
            first = player
        elif second == None or player["points_num"] > second["points_num"]:
            second = player

    lines = []
    if first != None:
        lines.append(first["line"])
    if second != None:
        lines.append(second["line"])

    return lines


def rss_value(item, tag):
    opening = "<" + tag + ">"
    start = item.find(opening)

    if start < 0:
        return ""

    start = start + len(opening)
    remainder = item[start:]
    end = remainder.find("</" + tag + ">")

    if end < 0:
        return ""

    return remainder[:end]


def clean_rss_text(value):
    value = value.replace("<![CDATA[", "")
    value = value.replace("]]>", "")
    value = value.replace("&amp;", "&")
    value = value.replace("&quot;", '"')
    value = value.replace("&#39;", "'")
    value = value.replace("&apos;", "'")
    value = value.replace("&#8217;", "'")
    value = value.replace("&#8211;", "-")
    value = value.replace("&#8212;", "-")
    value = value.replace("&#038;", "&")
    value = value.replace("&#x27;", "'")
    value = value.replace("&lt;", "<")
    value = value.replace("&gt;", ">")
    return value


def is_tennessee_story(headline, description):
    story_text = (headline + " " + description).upper()

    if ("NO TENNESSEE" in story_text or
        "NOT TENNESSEE" in story_text or
        "NOT A TENNESSEE" in story_text):
        return False

    if ("TENNESSEE" in story_text or
        "VOLUNTEERS" in story_text or
        "VOLS" in story_text or
        "KNOXVILLE" in story_text or
        "HEUPEL" in story_text or
        "ROCKY TOP" in story_text):
        return True

    return False


def story_category(headline, description):
    story_text = (headline + " " + description).upper()

    if ("TRANSFER PORTAL" in story_text or
        "PORTAL" in story_text or
        "TRANSFER" in story_text):
        return "TRANSFER PORTAL"
    elif ("RECRUIT" in story_text or
          "COMMIT" in story_text or
          "OFFER" in story_text or
          "VISIT" in story_text or
          "SIGNING" in story_text or
          "PROSPECT" in story_text):
        return "RECRUITING"
    elif ("COORDINATOR" in story_text or
          "COACHING STAFF" in story_text or
          "STAFF CHANGE" in story_text or
          "STAFF HIRE" in story_text or
          "STAFF DEPART" in story_text or
          "HIRING" in story_text or
          "HIRED" in story_text or
          "FIRED" in story_text or
          "FIRING" in story_text):
        return "COACHING"
    elif ("RETURN" in story_text or
          "ROSTER" in story_text or
          "NFL DRAFT" in story_text or
          "DECLARE" in story_text or
          "ELIGIBILITY" in story_text or
          "DEPART" in story_text):
        return "ROSTER"

    return "VOL NEWS"


def story_is_blocked(headline):
    upper_headline = headline.upper()

    if ("CFP" in upper_headline or
        "PLAYOFF" in upper_headline or
        "CHAMPIONSHIP" in upper_headline or
        "NATIONAL TITLE" in upper_headline or
        "BASKETBALL" in upper_headline or
        "BASEBALL" in upper_headline or
        "POLYMARKET" in upper_headline or
        "KALSHI" in upper_headline or
        "SPORTSBOOK" in upper_headline or
        "BETTING" in upper_headline or
        "PROMO CODE" in upper_headline or
        "GAMBLING" in upper_headline):
        return True

    return False


def add_rss_stories(stories, body, default_source, now_unix):
    for item in body.split("<item>"):
        if item.find("</item>") < 0:
            continue

        headline = clean_rss_text(rss_value(item, "title"))
        description = clean_rss_text(rss_value(item, "description"))
        source = default_source
        date_text = rss_value(item, "pubDate")

        source_start = item.find("<source")

        if source_start >= 0:
            source_part = item[source_start:]
            source_open_end = source_part.find(">")
            source_close = source_part.find("</source>")

            if source_open_end >= 0 and source_close > source_open_end:
                source = clean_rss_text(
                    source_part[source_open_end + 1:source_close]
                )

        if source == "":
            source = default_source

        suffix = " - " + source
        if headline.endswith(suffix):
            end_index = len(headline) - len(suffix)
            headline = headline[:end_index]

        upper_headline = headline.upper()
        published = rss_timestamp(date_text)
        age_seconds = now_unix - published
        recent_enough = (published > 0 and
                         age_seconds >= 0 and
                         age_seconds <= 14 * 86400)

        if (headline != "" and
            recent_enough and
            is_tennessee_story(headline, description) and
            not story_is_blocked(headline)):

            duplicate = False
            for existing in stories:
                if existing["headline"] == upper_headline:
                    duplicate = True

            if not duplicate:
                date_label = ""
                if len(date_text) >= 16:
                    date_label = date_text[5:16].upper()

                is_breaking = age_seconds <= 86400
                short_source = source.upper()
                if "ROCKY TOP" in short_source:
                    short_source = "RTI"
                elif "ON3" in short_source:
                    short_source = "ON3"
                elif "TENNESSEE" in short_source or "UTSPORTS" in short_source:
                    short_source = "UT"

                stories.append({
                    "headline": upper_headline,
                    "source": short_source,
                    "date": date_label,
                    "category": story_category(headline, description),
                    "breaking": is_breaking
                })


def display_palette(ctx):
    theme = ctx.inputs.get("theme", "vol_classic")

    if theme == "neyland_night":
        return {
            "theme": theme,
            "bg": "#06080D",
            "header_bg": "#121923",
            "header_text": "#FF7A1A",
            "accent": "#FF7A1A",
            "text": "#F5F7FA",
            "muted": "#98A3B2",
            "line": "#303A46"
        }
    elif theme == "checkerboard":
        return {
            "theme": theme,
            "bg": "#050505",
            "header_bg": "#101010",
            "header_text": "#F58220",
            "accent": "#F58220",
            "text": "#FFFFFF",
            "muted": "#B7B7B7",
            "line": "#666666"
        }

    return {
        "theme": "vol_classic",
        "bg": "black",
        "header_bg": "#F58220",
        "header_text": "black",
        "accent": "#F58220",
        "text": "white",
        "muted": "#969696",
        "line": "#505050"
    }


def draw_theme_header(c, ctx, title, right_label):
    palette = display_palette(ctx)
    theme = palette["theme"]
    c.fill(palette["bg"])

    if theme == "neyland_night":
        c.rect(0, 0, 191, 8, fill=palette["header_bg"])
        c.rect(0, 0, 3, 31, fill=palette["accent"])
        c.text(title, 8, 1, font="5x7", color=palette["header_text"])
        if right_label != "":
            c.text(right_label[:18], 187, 2, font="4x5",
                   color=palette["text"], align="right")
    elif theme == "checkerboard":
        c.rect(0, 0, 191, 8, fill=palette["header_bg"])
        for i in range(24):
            x = i * 8
            if i % 2 == 0:
                c.rect(x, 0, x + 7, 1, fill=palette["accent"])
            else:
                c.rect(x, 0, x + 7, 1, fill=palette["text"])
        c.text(title, 4, 2, font="5x7", color=palette["header_text"])
        if right_label != "":
            c.text(right_label[:18], 187, 2, font="4x5",
                   color=palette["text"], align="right")
    else:
        c.rect(0, 0, 191, 8, fill=palette["header_bg"])
        c.text(title, 4, 1, font="5x7", color=palette["header_text"])
        if right_label != "":
            c.text(right_label[:18], 187, 2, font="4x5",
                   color=palette["header_text"], align="right")

    c.line(0, 9, 191, 9, color=palette["line"])


def draw_hoops_header(c, ctx, right_label):
    draw_theme_header(c, ctx, "VOL HOOPS", right_label)


def basketball(c, ctx):
    palette = display_palette(ctx)
    resp = http.get(
        "https://site.api.espn.com/apis/site/v2/sports/basketball/mens-college-basketball/teams/2633/schedule?season=2027",
        ttl_seconds=60
    )

    if resp["status_code"] != 200 or resp["json"] == None:
        draw_hoops_header(c, ctx, "DATA WAIT")
        c.text("TENNESSEE BASKETBALL", 8, 13,
               font="5x7", color=palette["accent"])
        c.text("SCORE FEED OFFLINE", 8, 23,
               font="4x5", color=palette["text"])
        return

    data = resp["json"]
    events = data.get("events", [])
    live_game = None
    upcoming = None
    last_game = None
    last_game_date = ""
    wins = 0
    losses = 0
    form = []

    for event in events:
        competition = event["competitions"][0]
        status_type = competition["status"]["type"]
        game_date = event["date"]
        state = status_type.get("state", "pre")
        completed = status_type.get("completed", False)

        if state == "in":
            live_game = event
        elif completed:
            if game_date >= last_game_date:
                last_game = event
                last_game_date = game_date

            for team in competition["competitors"]:
                if str(team["team"]["id"]) == "2633":
                    if team.get("winner", False):
                        wins = wins + 1
                        form.append("W")
                    else:
                        losses = losses + 1
                        form.append("L")
                    break
        elif upcoming == None or game_date < upcoming["date"]:
            upcoming = event

    record_text = str(wins) + "-" + str(losses)
    recent_form = ""
    if len(form) > 0:
        recent_form = " FORM " + "-".join(form[-5:])

    display_game = live_game
    display_state = "LIVE"

    if display_game == None and last_game != None:
        elapsed = ctx.now.unix - event_unix(last_game["date"])
        if elapsed >= 0 and elapsed < 6 * 3600:
            display_game = last_game
            display_state = "FINAL"

    if display_game != None:
        competition = display_game["competitions"][0]
        competitors = competition["competitors"]

        opponent_id = ""
        opponent_abbr = "OPP"
        opponent_score = "-"
        vols_score = "-"
        vols_abbr = "TENN"

        for team in competitors:
            team_id = str(team["team"]["id"])
            score = team.get("score", "-")
            if score == None:
                score = "-"

            if team_id == "2633":
                vols_score = str(score)
                vols_abbr = team["team"].get("abbreviation", "TENN").upper()
            else:
                opponent_id = team_id
                opponent_name = basketball_opponent_label(
                    team["team"].get("displayName", "OPPONENT")
                )
                if opponent_name == "VANDY":
                    opponent_abbr = "VANDY"
                else:
                    opponent_abbr = team["team"].get("abbreviation", "OPP").upper()
                opponent_score = str(score)

        draw_hoops_header(c, ctx, "")
        c.text(record_text, 142, 2, font="4x5",
               color=palette["header_text"], align="right")
        if display_state == "LIVE":
            draw_badge(c, "LIVE", 188 - c.text_width("LIVE", font="4x5") - 6, 0, "#D83232", "white")
        else:
            draw_badge(c, "FINAL", 188 - c.text_width("FINAL", font="4x5") - 6, 0, "#D5D5D5", "black")

        if display_state == "FINAL":
            status_line = "FINAL"
        else:
            status_type = competition["status"]["type"]
            status_line = status_type.get("shortDetail", "LIVE")
            if status_line == None or status_line == "":
                status_line = "LIVE"

        c.text(fit_text(c, vols_abbr[:8], 70, "4x5"), 10, 10,
               font="4x5", color=palette["accent"])
        c.text(fit_text(c, opponent_abbr[:8], 70, "4x5"), 182, 10,
               font="4x5", color=palette["accent"], align="right")
        c.text(fit_text(c, status_line.upper(), 56, "4x5"), 96, 10,
               font="4x5", color=palette["text"], align="center")

        c.text(vols_score, 10, 16,
               font="7x10", color=palette["text"])
        c.text("-", 96, 18,
               font="5x7", color=palette["accent"], align="center")
        c.text(opponent_score, 182, 16,
               font="7x10", color=palette["text"], align="right")

        summary_url = "https://site.api.espn.com/apis/site/v2/sports/basketball/mens-college-basketball/summary?event=" + str(display_game["id"])
        summary_resp = http.get(summary_url, ttl_seconds=60)

        minute_slot = ctx.now.unix // 60
        if minute_slot % 3 == 2:
            bottom_line = "SEASON " + record_text + recent_form
        elif summary_resp["status_code"] == 200 and summary_resp["json"] != None:
            selected_team_id = "2633"
            selected_team_name = "TN"

            if minute_slot % 3 == 1:
                selected_team_id = opponent_id
                selected_team_name = opponent_abbr

            lines = player_stat_lines(summary_resp["json"], selected_team_id)
            if len(lines) > 0:
                player_index = (minute_slot // 3) % len(lines)
                bottom_line = selected_team_name + " " + lines[player_index]
            else:
                bottom_line = "PLAYER STATS NOT POSTED"
        else:
            bottom_line = "BOX SCORE LOADING"

        c.line(0, 26, 191, 26, color=palette["line"])
        c.text(fit_text(c, bottom_line, 184, "4x5"), 4, 27,
               font="4x5", color=palette["text"])
        return

    if upcoming != None:
        competition = upcoming["competitions"][0]
        opponents = competition["competitors"]
        opponent = "TBD"
        home_away = "home"

        for team in opponents:
            team_id = str(team["team"]["id"])
            if team_id != "2633":
                opponent = basketball_opponent_label(
                    team["team"].get("displayName", "TBD")
                )
            else:
                home_away = team.get("homeAway", "home")

        neutral_site = competition.get("neutralSite", False)
        matchup = "VS"
        if home_away == "away" and not neutral_site:
            matchup = "AT"

        game_time = central_tipoff(upcoming["date"])
        remaining = event_unix(upcoming["date"]) - ctx.now.unix
        countdown = countdown_label(remaining, "TIP")

        channel = "TV TBD"
        broadcasts = competition.get("broadcasts", [])
        if len(broadcasts) > 0:
            for broadcast in broadcasts:
                media = broadcast.get("media", {})
                channel_name = media.get("shortName", "")
                if channel_name != "":
                    channel = channel_name.upper()
                    break

        draw_hoops_header(c, ctx, record_text)
        top_line = countdown + "  /  " + matchup
        c.text(fit_text(c, top_line, 176, "4x5"), 8, 11,
               font="4x5", color=palette["muted"])
        c.text(fit_text(c, opponent, 176, "6x8"), 8, 17,
               font="6x8", color=palette["text"])
        footer = "TIP " + game_time + "  " + channel
        c.line(0, 26, 191, 26, color=palette["line"])
        c.text(fit_text(c, footer, 184, "4x5"), 4, 27,
               font="4x5", color=palette["accent"])
        return

    draw_hoops_header(c, ctx, record_text + " OFF DAY")
    c.text("NO UPCOMING MATCHUP", 8, 13,
           font="5x7", color=palette["text"])
    if last_game != None:
        last_competition = last_game["competitions"][0]
        last_score_line = "LAST GAME"
        for team in last_competition["competitors"]:
            if str(team["team"]["id"]) == "2633":
                last_score_line = "LAST: TENN " + str(team.get("score", "-"))
            else:
                last_score_line = last_score_line + " - " + team["team"].get("abbreviation", "OPP") + " " + str(team.get("score", "-"))
        c.text(fit_text(c, last_score_line, 184, "4x5"), 4, 23,
               font="4x5", color=palette["accent"])
    else:
        c.text("SCHEDULE NOT POSTED", 8, 23,
               font="4x5", color=palette["accent"])


def vols_wire(c, ctx):
    draw_theme_header(c, ctx, "VOLS WIRE", "")

    official_url = "https://news.google.com/rss/search?q=site%3Autsports.com%2Fnews+Tennessee+football+when%3A14d&hl=en-US&gl=US&ceid=US%3Aen"
    on3_url = "https://news.google.com/rss/search?q=site%3Aon3.com%2Fteams%2Ftennessee-volunteers+football+when%3A14d&hl=en-US&gl=US&ceid=US%3Aen"
    rti_url = "https://news.google.com/rss/search?q=site%3Arockytopinsider.com+Tennessee+football+when%3A14d&hl=en-US&gl=US&ceid=US%3Aen"

    headers = {"Accept": "application/rss+xml, application/xml, text/xml"}
    stories = []
    now_unix = ctx.now.unix

    official_resp = http.get(
        official_url,
        headers=headers,
        ttl_seconds=300
    )
    if (official_resp["status_code"] == 200 and
        official_resp.get("body", "") != None):
        add_rss_stories(stories, official_resp["body"], "UT", now_unix)

    on3_resp = http.get(
        on3_url,
        headers=headers,
        ttl_seconds=300
    )
    if (on3_resp["status_code"] == 200 and
        on3_resp.get("body", "") != None):
        add_rss_stories(stories, on3_resp["body"], "ON3", now_unix)

    rti_resp = http.get(
        rti_url,
        headers=headers,
        ttl_seconds=300
    )
    if (rti_resp["status_code"] == 200 and
        rti_resp.get("body", "") != None):
        add_rss_stories(stories, rti_resp["body"], "RTI", now_unix)

    backup_status = 0

    if len(stories) == 0:
        backup_resp = http.get(
            "https://site.api.espn.com/apis/site/v2/sports/football/college-football/news?team=2633&limit=20",
            ttl_seconds=300
        )

        backup_status = backup_resp["status_code"]

        if backup_status == 200 and backup_resp["json"] != None:
            backup_data = backup_resp["json"]
            articles = backup_data.get("articles", [])

            for article in articles:
                headline = article.get("headline", "")
                description = article.get("description", "")

                if headline == None:
                    headline = ""
                if description == None:
                    description = ""

                published_text = article.get("published", "")
                if published_text == None:
                    published_text = ""
                published = iso_timestamp(published_text)
                age_seconds = now_unix - published

                if (headline != "" and
                    published > 0 and
                    age_seconds >= 0 and
                    age_seconds <= 14 * 86400 and
                    is_tennessee_story(headline, description) and
                    not story_is_blocked(headline)):
                    date_label = ""
                    if len(published_text) >= 10:
                        date_label = published_text[5:10].upper()

                    stories.append({
                        "headline": headline.upper(),
                        "source": "ESPN",
                        "date": date_label,
                        "category": story_category(headline, description),
                        "breaking": age_seconds <= 86400
                    })

    if len(stories) > 0:
        portal_stories = []
        recruiting_stories = []
        coaching_stories = []
        roster_stories = []
        general_stories = []

        for story in stories:
            if story["category"] == "TRANSFER PORTAL":
                portal_stories.append(story)
            elif story["category"] == "RECRUITING":
                recruiting_stories.append(story)
            elif story["category"] == "COACHING":
                coaching_stories.append(story)
            elif story["category"] == "ROSTER":
                roster_stories.append(story)
            else:
                general_stories.append(story)

        available_groups = []
        if len(portal_stories) > 0:
            available_groups.append(portal_stories)
        if len(recruiting_stories) > 0:
            available_groups.append(recruiting_stories)
        if len(coaching_stories) > 0:
            available_groups.append(coaching_stories)
        if len(roster_stories) > 0:
            available_groups.append(roster_stories)
        if len(general_stories) > 0:
            available_groups.append(general_stories)

        display_cycle = ctx.now.unix // 300
        category_index = display_cycle % len(available_groups)
        selected_group = available_groups[category_index]
        story_index = (display_cycle // len(available_groups)) % len(selected_group)
        story = selected_group[story_index]

        source_line = story["source"]
        if story["date"] != "":
            source_line = source_line + "  " + story["date"]

        c.text(fit_text(c, source_line, 128, "4x5"), 8, 10,
               font="4x5", color="white")

        badge_label = "LATEST"
        if story["breaking"]:
            badge_label = "BREAKING"
        badge_width = c.text_width(badge_label, font="4x5") + 6
        draw_badge(c, badge_label, 188 - badge_width, 10,
                   "#F58220", "black")

        c.text(fit_text(c, story["category"], 176, "4x5"), 8, 15,
               font="4x5", color="#F58220")

        headline = story["headline"]
        line_one, next_position = wrap_text_from(
            c, headline, 0, 148, "4x5"
        )
        line_two, end_position = wrap_text_from(
            c, headline, next_position, 176, "4x5"
        )

        if end_position < len(headline):
            line_two = fit_text(c, line_two + "...", 176, "4x5")

        c.text(line_one, 8, 21, font="4x5", color="white")
        if line_two != "":
            c.text(line_two, 8, 27, font="4x5", color="white")
    else:
        if (official_resp["status_code"] != 200 and
            on3_resp["status_code"] != 200 and
            rti_resp["status_code"] != 200 and
            backup_status != 200):
            c.text("NEWS FEED UNAVAILABLE", 8, 14,
                   font="4x5", color="white")
        else:
            c.text("NO RECENT VOLS FOOTBALL", 8, 14,
                   font="4x5", color="white")
            c.text("STORIES FOUND", 8, 22,
                   font="4x5", color="#F58220")


def baseball(c, ctx):
    palette = display_palette(ctx)
    draw_theme_header(c, ctx, "VOL BASEBALL", "")

    resp = http.get(
        "https://site.api.espn.com/apis/site/v2/sports/baseball/college-baseball/teams/2633/schedule?season=2027",
        ttl_seconds=300
    )

    # Tennessee Athletics lists the 2027 opener vs Northern Illinois on Feb. 19.
    # The listed 4:30 PM Knoxville time is 3:30 PM Central.
    opening_unix = (
        days_from_civil(2027, 2, 19) * 86400 +
        21 * 3600 + 30 * 60
    )

    if resp["status_code"] != 200 or resp["json"] == None:
        if ctx.now.unix < opening_unix:
            remaining = opening_unix - ctx.now.unix
            countdown = countdown_label(remaining, "FIRST PITCH")
            c.text(fit_text(c, countdown, 176, "4x5"), 8, 11,
                   font="4x5", color=palette["accent"])
            c.text("NORTHERN ILLINOIS", 8, 17,
                   font="6x8", color=palette["text"])
            c.line(0, 26, 191, 26, color=palette["line"])
            c.text("FEB 19  /  3:30 PM CT  /  HOME", 4, 27,
                   font="4x5", color=palette["muted"])
        else:
            c.text("BASEBALL DATA UNAVAILABLE", 8, 16,
                   font="4x5", color=palette["text"])
        return

    data = resp["json"]
    events = data.get("events", [])

    live_game = None
    upcoming = None
    last_game = None
    last_game_date = ""

    for event in events:
        competition = event["competitions"][0]
        status_type = competition["status"]["type"]
        game_date = event["date"]

        if status_type.get("state", "pre") == "in":
            live_game = event
        elif status_type.get("completed", False):
            if game_date >= last_game_date:
                last_game = event
                last_game_date = game_date
        elif upcoming == None or game_date < upcoming["date"]:
            upcoming = event

    if live_game != None:
        competition = live_game["competitions"][0]
        competitors = competition["competitors"]

        opponent = "TBD"
        vols_score = "-"
        opponent_score = "-"

        for team in competitors:
            team_id = str(team["team"]["id"])
            score = team.get("score", "-")
            if score == None:
                score = "-"

            if team_id == "2633":
                vols_score = str(score)
            else:
                opponent = team["team"].get("shortDisplayName", "OPPONENT").upper()
                opponent_score = str(score)

        draw_badge(c, "LIVE", 188 - c.text_width("LIVE", font="4x5") - 6, 0, "#D83232", "white")
        c.text("VS " + fit_text(c, opponent, 120, "4x5"), 8, 11,
               font="4x5", color=palette["accent"])
        c.text(fit_text(c, "TENN " + vols_score + " - " + opponent_score,
                        176, "6x8"), 8, 17,
               font="6x8", color=palette["text"])
        c.line(0, 26, 191, 26, color=palette["line"])
        c.text("GAME IN PROGRESS", 4, 27,
               font="4x5", color=palette["muted"])
        return

    if upcoming != None:
        competition = upcoming["competitions"][0]
        competitors = competition["competitors"]

        opponent = "TBD"
        home_away = "home"
        broadcast = "TV TBD"

        for team in competitors:
            team_id = str(team["team"]["id"])
            if team_id == "2633":
                home_away = team.get("homeAway", "home")
            else:
                opponent = team["team"].get("shortDisplayName", "OPPONENT").upper()

        neutral_site = competition.get("neutralSite", False)
        matchup = "VS"
        if home_away == "away" and not neutral_site:
            matchup = "AT"

        date_string = upcoming["date"]
        month_names = [
            "JAN", "FEB", "MAR", "APR", "MAY", "JUN",
            "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"
        ]
        month_number = int(date_string[5:7])
        day_number = int(date_string[8:10])
        date_label = month_names[month_number - 1] + " " + str(day_number)
        game_time = central_tipoff(date_string)
        remaining = event_unix(date_string) - ctx.now.unix
        countdown = countdown_label(remaining, "FIRST PITCH")

        broadcasts = competition.get("broadcasts", [])
        if len(broadcasts) > 0:
            for item in broadcasts:
                media = item.get("media", {})
                channel_name = media.get("shortName", "")
                if channel_name != "":
                    broadcast = channel_name.upper()
                    break

        c.text(fit_text(c, countdown + "  /  " + matchup, 176, "4x5"),
               8, 11, font="4x5", color=palette["accent"])
        c.text(fit_text(c, opponent, 176, "6x8"), 8, 17,
               font="6x8", color=palette["text"])
        c.line(0, 26, 191, 26, color=palette["line"])
        footer = date_label + "  " + game_time + "  " + broadcast
        c.text(fit_text(c, footer, 184, "4x5"), 4, 27,
               font="4x5", color=palette["muted"])
        return

    if len(events) == 0 and ctx.now.unix < opening_unix:
        remaining = opening_unix - ctx.now.unix
        countdown = countdown_label(remaining, "FIRST PITCH")
        c.text(fit_text(c, countdown + "  /  VS", 176, "4x5"), 8, 11,
               font="4x5", color=palette["accent"])
        c.text("NORTHERN ILLINOIS", 8, 17,
               font="6x8", color=palette["text"])
        c.line(0, 26, 191, 26, color=palette["line"])
        c.text("FEB 19  /  3:30 PM CT  /  HOME", 4, 27,
               font="4x5", color=palette["muted"])
    elif last_game != None:
        c.text("SCHEDULE COMPLETE", 8, 16,
               font="5x7", color=palette["text"])
    else:
        c.text("NO UPCOMING GAMES FOUND", 8, 16,
               font="4x5", color=palette["text"])


def main(c, ctx):
    # Rotation: three basketball slots, then one VOLS WIRE slot, then baseball.
    frame = (ctx.now.unix // 60) % 5

    if frame == 0 or frame == 1 or frame == 2:
        basketball(c, ctx)
    elif frame == 3:
        vols_wire(c, ctx)
    else:
        baseball(c, ctx)
