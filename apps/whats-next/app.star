# DESIGN. What's Next? answers one question: what is the next thing on my
# calendar TODAY? One screen, one event, never tomorrow, never next week.
#
#   +-------------------------------------------------------------+
#   | SAT                                        JAN 2   (strip)  |  y 0-6
#   +-------------------------------------------------------------+
#   | 10:30 AM              (6x8, the state's color)              |  y 8-15
#   | DISTRICT              (4x5, white, two lines)               |  y 18-22
#   | CABINET MTG                                                 |  y 25-29
#   +-------------------------------------------------------------+
#
# Row budget: strip 7, gap 1, time 8, gap 2, title 5, gap 2, title 5, gap 2.
#
# The start time is the hero because its width barely changes (12:30 PM, the
# widest, is 52 px in 6x8), so it can be large every day. Titles vary from
# LUNCH to a full sentence. They are all the same size, whatever their length,
# so the screen looks the same from one event to the next.
#
# The strip and the time share one color, and the color means "how soon":
#   blue   more than an hour away      amber  within the hour
#   orange 15 minutes or less          pink   happening now
#   green  done, or nothing scheduled
# The start time is printed rather than a countdown because the panel redraws
# every 5 minutes: "10:30 AM" is always right, "IN 12 MIN" often would not be.
# Red is left out because GDN keeps it for alarms.
#
# What is shown, first match wins:
#   1. an event that started under 15 minutes ago (for anyone running late),
#      unless it is over or another one starts within 15 minutes
#   2. the next event with a start time today
#   3. an event still in progress
#   4. an all-day event, if the day had no timed events at all
#   5. ALL DONE (there were events) or NO EVENTS (there were none)
#
# ---------------------------------------------------------------- data path
# One GET of the calendar's ICS link. It is the whole calendar, unexpanded, so
# repeating events, exceptions and time zones are worked out here. Old events
# are thrown out on a string comparison before anything is parsed, which keeps
# a file near the 2 MB response limit well inside the render time limit. The
# host cuts a bigger file off at 2 MB; the app uses the events that arrived
# whole, and the README says what that can mean.
#
# refresh in manifest.yaml is 300 s, the fastest allowed with a typed-in
# setting; FEED_TTL matches. If a fetch fails (each gets 4 seconds), the app
# reads the last good copy from the response cache, up to 12 hours old. That
# second http.get never touches the network: a cache miss falls through to the
# in-render memo of the failed response.

FEED_TTL = 300
FEED_STALE_TTL = 43200

GRACE = 15              # minutes a just-started event keeps the screen
SOON = 15
HOUR = 60

C_LATER = "#4BB4FF"
C_HOUR = "#FFB41E"
C_SOON = "#FF6E1E"
C_NOW = "#FF82F0"
C_DONE = "#00DC46"
TITLE = "#FFFFFF"
NOTE = "#8C96AA"

MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
          "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
WEEKDAYS = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
ICS_DAYS = {"MO": 0, "TU": 1, "WE": 2, "TH": 3, "FR": 4, "SA": 5, "SU": 6}


# ---------------------------------------------------------------- dates
def days_from_civil(y, m, d):
    """Days since 1970-01-01 (Howard Hinnant's method)."""
    yy = y - 1 if m <= 2 else y
    era = yy // 400
    yoe = yy - era * 400
    doy = (153 * (m + (-3 if m > 2 else 9)) + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468


def civil_from_days(z):
    zz = z + 719468
    era = zz // 146097
    doe = zz - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    m = mp + (3 if mp < 10 else -9)
    return [yoe + era * 400 + (1 if m <= 2 else 0), m, doy - (153 * mp + 2) // 5 + 1]


def weekday(z):
    """0 = Monday. Day 0 was a Thursday."""
    return (z + 3) % 7


def stamp8(z):
    """Serial day -> '20270102', for comparing with ICS dates as strings."""
    c = civil_from_days(z)
    return str(c[0]) + fmt.pad(c[1]) + fmt.pad(c[2])


# ---------------------------------------------------------------- time zones
# The shared 52-zone table and changeover rules from Glance's own apps:
# zone -> [standard offset in minutes, DST rule]. Rules: 0 none, 1 United
# States, 2 Europe, 3 Australia, 4 New Zealand, 5 Egypt, 6 Israel.
TZ = {
    "Pacific/Honolulu": [-600, 0],
    "America/Anchorage": [-540, 1],
    "America/Los_Angeles": [-480, 1],
    "America/Phoenix": [-420, 0],
    "America/Denver": [-420, 1],
    "America/Chicago": [-360, 1],
    "America/Mexico_City": [-360, 0],
    "America/New_York": [-300, 1],
    "America/Bogota": [-300, 0],
    "America/Halifax": [-240, 1],
    "America/Sao_Paulo": [-180, 0],
    "America/Argentina/Buenos_Aires": [-180, 0],
    "UTC": [0, 0],
    "Europe/Lisbon": [0, 2],
    "Europe/Dublin": [0, 2],
    "Europe/London": [0, 2],
    "Europe/Madrid": [60, 2],
    "Europe/Paris": [60, 2],
    "Europe/Amsterdam": [60, 2],
    "Europe/Berlin": [60, 2],
    "Europe/Rome": [60, 2],
    "Europe/Stockholm": [60, 2],
    "Europe/Warsaw": [60, 2],
    "Africa/Lagos": [60, 0],
    "Europe/Athens": [120, 2],
    "Europe/Helsinki": [120, 2],
    "Africa/Johannesburg": [120, 0],
    "Europe/Moscow": [180, 0],
    "Africa/Nairobi": [180, 0],
    "Asia/Dubai": [240, 0],
    "Asia/Karachi": [300, 0],
    "Asia/Kolkata": [330, 0],
    "Asia/Dhaka": [360, 0],
    "Asia/Bangkok": [420, 0],
    "Asia/Jakarta": [420, 0],
    "Asia/Shanghai": [480, 0],
    "Asia/Singapore": [480, 0],
    "Asia/Hong_Kong": [480, 0],
    "Australia/Perth": [480, 0],
    "Asia/Tokyo": [540, 0],
    "Asia/Seoul": [540, 0],
    "Australia/Adelaide": [570, 3],
    "Australia/Brisbane": [600, 0],
    "Australia/Sydney": [600, 3],
    "Australia/Melbourne": [600, 3],
    "Pacific/Auckland": [720, 4],
    "Atlantic/Reykjavik": [0, 0],
    "Europe/Kyiv": [120, 2],
    "Europe/Istanbul": [180, 0],
    "Africa/Cairo": [120, 5],
    "Asia/Jerusalem": [120, 6],
    "Asia/Manila": [480, 0],
}

# Zone names that calendars use but the dropdown does not: the rest of the US
# and Canada, and the Windows names Outlook writes.
ALIAS = {
    "US/Eastern": "America/New_York", "US/Central": "America/Chicago",
    "US/Mountain": "America/Denver", "US/Pacific": "America/Los_Angeles",
    "US/Arizona": "America/Phoenix", "US/Alaska": "America/Anchorage",
    "US/Hawaii": "Pacific/Honolulu", "America/Detroit": "America/New_York",
    "America/Toronto": "America/New_York", "America/Montreal": "America/New_York",
    "America/Indianapolis": "America/New_York",
    "America/Indiana/Indianapolis": "America/New_York",
    "America/Kentucky/Louisville": "America/New_York",
    "America/Louisville": "America/New_York",
    "America/Winnipeg": "America/Chicago", "America/Menominee": "America/Chicago",
    "America/Indiana/Knox": "America/Chicago",
    "America/Boise": "America/Denver", "America/Edmonton": "America/Denver",
    "America/Vancouver": "America/Los_Angeles", "America/Tijuana": "America/Los_Angeles",
    "America/Juneau": "America/Anchorage",
    "Etc/UTC": "UTC", "Etc/GMT": "UTC", "GMT": "UTC", "Etc/Greenwich": "UTC",
    "Europe/Brussels": "Europe/Paris", "Europe/Zurich": "Europe/Paris",
    "Europe/Vienna": "Europe/Paris", "Europe/Copenhagen": "Europe/Paris",
    "Europe/Oslo": "Europe/Paris", "Europe/Prague": "Europe/Paris",
    "Europe/Budapest": "Europe/Paris", "Europe/Kiev": "Europe/Kyiv",
    "Europe/Bucharest": "Europe/Athens", "Asia/Calcutta": "Asia/Kolkata",
    "Eastern Standard Time": "America/New_York",
    "US Eastern Standard Time": "America/New_York",
    "Central Standard Time": "America/Chicago",
    "Mountain Standard Time": "America/Denver",
    "US Mountain Standard Time": "America/Phoenix",
    "Pacific Standard Time": "America/Los_Angeles",
    "Alaskan Standard Time": "America/Anchorage",
    "Hawaiian Standard Time": "Pacific/Honolulu",
    "Atlantic Standard Time": "America/Halifax",
    "GMT Standard Time": "Europe/London",
    "Greenwich Standard Time": "Atlantic/Reykjavik",
    "W. Europe Standard Time": "Europe/Berlin",
    "Romance Standard Time": "Europe/Paris",
    "Central Europe Standard Time": "Europe/Warsaw",
    "Central European Standard Time": "Europe/Warsaw",
    "GTB Standard Time": "Europe/Athens", "FLE Standard Time": "Europe/Helsinki",
    "India Standard Time": "Asia/Kolkata", "China Standard Time": "Asia/Shanghai",
    "Tokyo Standard Time": "Asia/Tokyo", "Korea Standard Time": "Asia/Seoul",
    "Singapore Standard Time": "Asia/Singapore",
    "AUS Eastern Standard Time": "Australia/Sydney",
    "E. Australia Standard Time": "Australia/Brisbane",
    "W. Australia Standard Time": "Australia/Perth",
    "New Zealand Standard Time": "Pacific/Auckland",
}


def month_len(y, m):
    nxt = days_from_civil(y + 1, 1, 1) if m == 12 else days_from_civil(y, m + 1, 1)
    return nxt - days_from_civil(y, m, 1)


def nth_dow(y, m, n, dow):
    """Serial day of the nth `dow` in the month (-1 = last), or None."""
    first = days_from_civil(y, m, 1)
    size = month_len(y, m)
    if n > 0:
        day = first + (dow - weekday(first)) % 7 + (n - 1) * 7
    else:
        last = first + size - 1
        day = last - (weekday(last) - dow) % 7 + (n + 1) * 7
    if day < first or day >= first + size:
        return None
    return day


def offset_at(zone, t):
    """Minutes east of UTC for `zone` at UTC minute `t`."""
    std, rule = TZ[zone][0], TZ[zone][1]
    if rule == 0:
        return std
    y = civil_from_days((t + std) // 1440)[0]
    if rule == 1:
        start = nth_dow(y, 3, 2, 6) * 1440 + 120 - std
        end = nth_dow(y, 11, 1, 6) * 1440 + 60 - std
    elif rule == 2:
        start = nth_dow(y, 3, -1, 6) * 1440 + 60
        end = nth_dow(y, 10, -1, 6) * 1440 + 60
    elif rule == 5:
        start = nth_dow(y, 4, -1, 4) * 1440 - std
        end = nth_dow(y, 10, -1, 4) * 1440 - std - 60
    elif rule == 6:
        start = (nth_dow(y, 3, -1, 6) - 2) * 1440 + 120 - std
        end = nth_dow(y, 10, -1, 6) * 1440 + 60 - std
    else:
        # Southern hemisphere: standard time is the stretch April to spring.
        spring = nth_dow(y, 10, 1, 6) if rule == 3 else nth_dow(y, 9, -1, 6)
        start = spring * 1440 + 120 - std
        end = nth_dow(y, 4, 1, 6) * 1440 + 120 - std
        return std if t >= end and t < start else std + 60
    return std + 60 if t >= start and t < end else std


def to_utc(wall, zone):
    """Wall-clock minutes in `zone` -> UTC minutes. Looking up the offset from
    the daylight-time reading means the hour that happens twice each fall
    resolves to its first pass, as the ICS standard asks."""
    early = wall - TZ[zone][0] - (60 if TZ[zone][1] != 0 else 0)
    return wall - offset_at(zone, early)


def find_zone(params, home):
    """The table zone for a property's TZID, or the viewer's own zone."""
    i = params.find("TZID=")
    if i < 0:
        return home
    t = params[i + 5:]
    if t.startswith("\""):
        t = t[1:].split("\"")[0]
    else:
        t = t.split(";")[0]
    t = t.strip()
    if t in TZ:
        return t
    if t in ALIAS:
        return ALIAS[t]
    # Some programs prefix the name: /citadel.org/20210210_1/America/Chicago
    for z in TZ:
        if z != "UTC" and t.endswith("/" + z):
            return z
    return home


# ---------------------------------------------------------------- ICS values
def isnum(s):
    return len(s) > 0 and s.isdigit()


def toint(s, fallback):
    t = s.strip()
    neg = t.startswith("-")
    if neg or t.startswith("+"):
        t = t[1:]
    if not isnum(t):
        return fallback
    return -int(t) if neg else int(t)


def parse_dt(params, val, home):
    """[day, minute or None, zone] in the event's own zone, or None.
    A minute of None means an all-day value."""
    v = val.strip()
    if len(v) < 8 or not isnum(v[:8]):
        return None
    m, d = int(v[4:6]), int(v[6:8])
    if m < 1 or m > 12 or d < 1 or d > 31:
        return None
    day = days_from_civil(int(v[:4]), m, d)
    if len(v) < 13 or v[8] != "T" or not isnum(v[9:13]):
        return [day, None, home]
    return [day, int(v[9:11]) * 60 + int(v[11:13]),
            "UTC" if v.endswith("Z") else find_zone(params, home)]


def utc_of(dt):
    return to_utc(dt[0] * 1440 + dt[1], dt[2])


def parse_duration(v):
    """Minutes in PT1H30M, P1D, P1W."""
    mins, acc, clock = 0, "", False
    for ch in v.strip().upper().elems():
        if ch == "T":
            clock = True
        elif ch.isdigit():
            acc += ch
        elif isnum(acc):
            n = int(acc)
            acc = ""
            if ch == "W":
                mins += n * 10080
            elif ch == "D":
                mins += n * 1440
            elif ch == "H":
                mins += n * 60
            elif ch == "M" and clock:
                mins += n
    return mins


# ---------------------------------------------------------------- repeats
def parse_rule(text, home):
    f = {}
    for part in text.strip().upper().split(";"):
        kv = part.split("=")
        if len(kv) == 2:
            f[kv[0]] = kv[1]
    days = []
    for tok in f.get("BYDAY", "").split(","):
        tok = tok.strip()
        if tok[-2:] in ICS_DAYS:
            days.append([toint(tok[:-2], 0), ICS_DAYS[tok[-2:]]])

    def nums(k):
        return [toint(x, 0) for x in f.get(k, "").split(",") if toint(x, 0) != 0]

    return {
        "freq": f.get("FREQ", ""),
        "every": max(1, toint(f.get("INTERVAL", "1"), 1)),
        "count": max(0, toint(f.get("COUNT", "0"), 0)),
        "until": parse_dt("", f["UNTIL"], home) if "UNTIL" in f else None,
        "days": days, "mdays": nums("BYMONTHDAY"), "months": nums("BYMONTH"),
        "pos": nums("BYSETPOS"), "wkst": ICS_DAYS.get(f.get("WKST", "MO"), 0),
    }


def month_hits(r, y, m, dom):
    """Every serial day the rule picks in one month. `dom` is the series' own
    day of the month, used when the rule names no days."""
    first, size = days_from_civil(y, m, 1), month_len(y, m)
    out = []
    if r["mdays"]:
        for n in r["mdays"]:
            k = n if n > 0 else size + 1 + n
            if k >= 1 and k <= size:
                out.append(first + k - 1)
        if r["days"]:
            wds = [d[1] for d in r["days"]]
            out = [z for z in out if weekday(z) in wds]
    elif r["days"]:
        for d in r["days"]:
            if d[0] != 0:
                z = nth_dow(y, m, d[0], d[1])
                if z != None:
                    out.append(z)
            else:
                for k in range(1, 6):
                    z = nth_dow(y, m, k, d[1])
                    if z != None:
                        out.append(z)
    elif dom <= size:
        out.append(first + dom - 1)
    out = sorted(out)
    if r["pos"]:
        out = [out[p - 1 if p > 0 else len(out) + p] for p in r["pos"]
               if (p if p > 0 else -p) <= len(out)]
    return out


def rule_hit(r, first, day):
    """Does a series that began on day `first` land on `day`?"""
    if day == first:
        return True
    if day < first:
        return False
    f, every = r["freq"], r["every"]
    wds = [d[1] for d in r["days"]]
    if f == "DAILY" or f == "WEEKLY":
        if r["months"] and civil_from_days(day)[1] not in r["months"]:
            return False
    if f == "DAILY":
        return (day - first) % every == 0 and (not wds or weekday(day) in wds)
    if f == "WEEKLY":
        a = day - (weekday(day) - r["wkst"]) % 7
        b = first - (weekday(first) - r["wkst"]) % 7
        return ((a - b) // 7) % every == 0 and weekday(day) in (wds or [weekday(first)])
    a, b = civil_from_days(day), civil_from_days(first)
    if f == "MONTHLY":
        if ((a[0] - b[0]) * 12 + a[1] - b[1]) % every != 0:
            return False
        if r["months"] and a[1] not in r["months"]:
            return False
        return day in month_hits(r, a[0], a[1], b[2])
    if f == "YEARLY":
        if (a[0] - b[0]) % every != 0 or a[1] not in (r["months"] or [b[1]]):
            return False
        return day in month_hits(r, a[0], a[1], b[2])
    return False


def within_count(r, first, day):
    """COUNT includes occurrences that were later deleted."""
    if r["count"] == 0:
        return True
    seen = 0
    for d in range(first, day + 1):
        if rule_hit(r, first, d):
            seen += 1
            if seen > r["count"]:
                return False
    return True


# ---------------------------------------------------------------- the feed
def line_value(block, name):
    """The value of a property's first line in a block, without parsing it."""
    i = block.find("\n" + name)
    if i < 0:
        return ""
    line = block[i + 1:]
    j = line.find("\n")
    if j >= 0:
        line = line[:j]
    return line[line.rfind(":") + 1:]


def parse_block(block, home, me):
    """One VEVENT as a dict, or None if it is cancelled, declined or broken."""
    ev = {"uid": "", "title": "", "start": None, "end": None, "dur": None,
          "rule": None, "recid": None, "ex": {}, "drop": False}
    for ln in block.split("\n"):
        i = ln.find(":")
        if i < 0:
            continue
        head = ln[:i]
        if head.count("\"") % 2 == 1:
            # the colon is inside a quoted parameter, as in TZID="(UTC-06:00) ..."
            q = ln.find("\":", i)
            if q < 0:
                continue
            i = q + 1
            head = ln[:i]
        val = ln[i + 1:]
        semi = head.find(";")
        name = (head if semi < 0 else head[:semi]).upper()
        params = "" if semi < 0 else head[semi + 1:]
        if name == "DTSTART":
            ev["start"] = parse_dt(params, val, home)
        elif name == "DTEND":
            ev["end"] = parse_dt(params, val, home)
        elif name == "DURATION":
            ev["dur"] = parse_duration(val)
        elif name == "SUMMARY":
            ev["title"] = val
        elif name == "UID":
            ev["uid"] = val.strip()
        elif name == "RRULE":
            ev["rule"] = parse_rule(val, home)
        elif name == "RECURRENCE-ID":
            ev["recid"] = key_of(parse_dt(params, val, home))
        elif name == "EXDATE":
            for one in val.split(","):
                ev["ex"][key_of(parse_dt(params, one, home))] = True
        elif name == "STATUS" and val.strip().upper() == "CANCELLED":
            ev["drop"] = True
        elif name == "ATTENDEE" and me != "":
            if ln.find("DECLINED") > 0 and val.lower().find(me) >= 0:
                ev["drop"] = True
    return ev if ev["start"] != None else None


def key_of(dt):
    """One occurrence's identity: 'd20455' for a day, 'm29456310' for a time."""
    if dt == None:
        return ""
    return "d" + str(dt[0]) if dt[1] == None else "m" + str(utc_of(dt))


def length_of(ev):
    """Minutes long. All-day events with no end last one day."""
    s, e = ev["start"], ev["end"]
    if s[1] == None:
        if e != None:
            return max(1, e[0] - s[0]) * 1440
        return max(1440, ev["dur"] or 0)
    if e != None and e[1] != None:
        return max(0, utc_of(e) - utc_of(s))
    return ev["dur"] or 0


def todays_events(body, home, now, me):
    """[timed, allday] for the viewer's today. timed: [start, end, title] in
    UTC minutes, sorted. allday: titles."""
    today = (now + offset_at(home, now)) // 1440
    lo, hi = to_utc(today * 1440, home), to_utc((today + 1) * 1440, home)
    # An event's own date can be a day off the viewer's, so the cheap string
    # test keeps a day of slack each side.
    lo8, hi8 = stamp8(today - 2), stamp8(today + 1)

    evs = []
    for raw in body.split("\nBEGIN:VEVENT")[1:]:
        cut = raw.find("\nEND:VEVENT")
        if cut < 0:
            continue        # the response limit cut this one off partway
        block = raw[:cut]
        cut = block.find("\nBEGIN:VALARM")
        if cut >= 0:
            block = block[:cut]
        if block.find("\nRECURRENCE-ID") < 0:
            s8 = line_value(block, "DTSTART")[:8]
            if s8 > hi8:
                continue
            if block.find("\nRRULE") >= 0:
                rule = line_value(block, "RRULE")
                u = rule.find("UNTIL=")
                # a multi-day event can outlast its UNTIL, hence the month slack
                if u >= 0 and rule[u + 6:u + 14] < stamp8(today - 33):
                    continue
            elif s8 < lo8 and line_value(block, "DTEND")[:8] < lo8 and block.find("\nDURATION") < 0:
                continue
        ev = parse_block(block, home, me)
        if ev != None:
            evs.append(ev)

    # An edited occurrence replaces the one its series would have made.
    moved = {}
    for ev in evs:
        if ev["recid"]:
            moved[ev["uid"] + "|" + ev["recid"]] = True

    timed, allday = [], []
    for ev in evs:
        if ev["drop"]:
            continue
        first, mins, zone = ev["start"][0], ev["start"][1], ev["start"][2]
        size = length_of(ev)
        back = min(size // 1440 + 1, 31)
        days = [first]
        if ev["rule"] != None and not ev["recid"]:
            days = range(today - back, today + 2)
        for day in days:
            dt = [day, mins, zone]
            if ev["rule"] != None and not ev["recid"]:
                if not rule_hit(ev["rule"], first, day):
                    continue
                k = key_of(dt)
                if k in ev["ex"] or ("d" + str(day)) in ev["ex"] or (ev["uid"] + "|" + k) in moved:
                    continue
                u = ev["rule"]["until"]
                if u != None:
                    if u[1] == None or mins == None:
                        if day > u[0]:
                            continue
                    elif utc_of(dt) > utc_of(u):
                        continue
                if not within_count(ev["rule"], first, day):
                    continue
            if mins == None:
                if day <= today and today < day + size // 1440:
                    allday.append(ev["title"])
                continue
            s = utc_of(dt)
            e = s + size
            if s >= hi or (s < lo and e <= lo):
                continue
            if size >= 1440:
                allday.append(ev["title"])      # a conference, not a meeting
            else:
                timed.append([s, e, ev["title"]])
    return [sorted(timed), sorted(allday)]


def choose(timed, allday, now):
    """{mode, when, til, title, more}: the one thing to show."""
    ahead = [e for e in timed if e[0] > now]
    # an event with no length (a reminder) counts as "now" for the grace time
    live = [e for e in timed if e[0] <= now and
            (e[1] > now or (e[1] == e[0] and now - e[0] < GRACE))]
    fresh = [e for e in live if now - e[0] < GRACE]
    if fresh and not (ahead and ahead[0][0] - now <= SOON):
        e = fresh[-1]
        return {"mode": "now", "when": e[0], "til": e[1], "title": e[2], "more": len(fresh) - 1}
    if ahead:
        e = ahead[0]
        same = len([x for x in ahead if x[0] == e[0]])
        return {"mode": "next", "when": e[0], "title": e[2], "more": same - 1}
    if live:
        e = live[-1]
        return {"mode": "now", "when": e[0], "til": e[1], "title": e[2], "more": len(live) - 1}
    if timed:
        return {"mode": "done", "more": len(allday)}
    if allday:
        return {"mode": "allday", "title": allday[0], "more": len(allday) - 1}
    return {"mode": "none"}


# ---------------------------------------------------------------- the link
def read_link(ctx):
    """['ok', url, my email] or [error_title, error_sub]. ['', '', ''] = blank.

    Settings reach the app in a colon-separated string, so a pasted https://
    link arrives as just "https". The link is asked for without that part, and
    the mistake gets its own message."""
    v = str(ctx.inputs.get("link", "") or "").strip()
    if v == "":
        return ["", "", ""]
    low = v.lower()
    if low in ["http", "https", "webcal"]:
        return ["FIX LINK", "NO HTTPS://"]
    for p in ["https://", "http://", "webcal://", "//"]:
        if low.startswith(p):
            v = v[len(p):]
            break
    # An underscore may also be read as a separator; * stands in for it.
    v = v.replace("*", "_").replace("@", "%40").replace("#", "%23").replace(" ", "")
    if v.find("/") < 1 or v.split("/")[0].find(".") < 1:
        return ["BAD LINK", "COPY IT AGAIN"]
    me = ""
    g = v.find("/calendar/ical/")
    if g >= 0:
        me = v[g + 15:].split("/")[0].replace("%40", "@").lower()
        if me.find("group.") >= 0:
            me = ""
    return ["ok", "https://" + v, me]


def read_feed(url):
    """['ok', body] or [error_title, error_sub]."""
    r = http.get(url, ttl_seconds = FEED_TTL)
    code = r["status_code"]
    if code >= 300 and code < 500 and code != 408 and code != 429:
        # Google lists a Public address just above the Secret one. The public
        # one fails on a private calendar, which is what most people have.
        if url.find("/calendar/ical/") >= 0 and url.find("/public/") >= 0:
            return ["BAD LINK", "USE SECRET"]
        return ["BAD LINK", "COPY IT AGAIN"]
    if code != 200:
        r = http.get(url, ttl_seconds = FEED_STALE_TTL)
        if r["status_code"] != 200:
            return ["OFFLINE", "TRY LATER"]
    body = r["body"]
    if body[:2000].find("BEGIN:VCALENDAR") < 0:
        return ["BAD LINK", "NO CALENDAR"]
    # Unfold: a line starting with a space or tab continues the one above.
    body = body.replace("\r\n", "\n").replace("\n ", "").replace("\n\t", "")
    return ["ok", body]


# ---------------------------------------------------------------- text
GLYPHS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:;!?'\"()+-/&%$#@*=_"
SWAPS = {
    "\u2018": "'", "\u2019": "'", "\u201c": "\"", "\u201d": "\"",
    "\u2013": "-", "\u2014": "-", "\u2026": "..", "\u00a0": " ", "|": "/",
    "[": "(", "]": ")", "\u00c1": "A", "\u00c0": "A", "\u00c2": "A", "\u00c4": "A",
    "\u00c3": "A", "\u00c5": "A", "\u00c7": "C", "\u00c9": "E", "\u00c8": "E",
    "\u00ca": "E", "\u00cb": "E", "\u00cd": "I", "\u00cc": "I", "\u00ce": "I",
    "\u00cf": "I", "\u00d1": "N", "\u00d3": "O", "\u00d2": "O", "\u00d4": "O",
    "\u00d6": "O", "\u00d5": "O", "\u00d8": "O", "\u00da": "U", "\u00d9": "U",
    "\u00db": "U", "\u00dc": "U",
}


def clean(raw):
    """A title the panel can draw: capitals, no emoji, single spaces."""
    t = raw.replace("\\n", " ").replace("\\N", " ").replace("\\,", ",")
    t = t.replace("\\;", ";").replace("\\\\", "\\").upper()
    out = ""
    for ch in t[:120].elems():
        ch = SWAPS.get(ch, ch)
        out += ch if ch in GLYPHS or ch == ".." else " "
    out = " ".join([w for w in out.split(" ") if w])
    return out if out else "NO TITLE"


# The panel cannot scroll, so a name that will not fit in two lines gets the
# abbreviations people already use on paper calendars before it is cut.
SHORT = {
    "MEETING": "MTG", "MEETINGS": "MTGS", "APPOINTMENT": "APPT", "CONFERENCE": "CONF",
    "WITH": "W/", "AND": "&", "DEPARTMENT": "DEPT", "COMMITTEE": "COMM",
    "ELEMENTARY": "ELEM", "INTERVIEW": "INTVW", "PRESENTATION": "PRES",
    "ANNIVERSARY": "ANNIV", "REHEARSAL": "REHRSL", "GRADUATION": "GRAD",
}


def shorten(text):
    return " ".join([SHORT.get(w, w) for w in text.split(" ")])


def wrap(c, text, font, maxw, rows):
    """[lines, whole]. Breaks at spaces, and inside a word only when the word
    is wider than the panel."""
    lines, cur, whole = [], "", True
    for w in text.split(" "):
        t = w if cur == "" else cur + " " + w
        if c.text_width(t, font) <= maxw:
            cur = t
            continue
        if cur != "":
            lines.append(cur)
        cur = w
        for _ in range(4):
            if c.text_width(cur, font) <= maxw:
                break
            whole = False
            k = len(cur) - 1
            for n in range(len(cur) - 1, 0, -1):
                if c.text_width(cur[:n], font) <= maxw:
                    k = n
                    break
            lines.append(cur[:k])
            cur = cur[k:]
    if cur != "":
        lines.append(cur)
    if len(lines) > rows:
        # Out of room: end the last line with ".." so the cut looks deliberate.
        last = lines[rows - 1] + " " + lines[rows]
        for n in range(len(last), 0, -1):
            t = last[:n].rstrip(" ,-:;/&(") + ".."
            if c.text_width(t, font) <= maxw:
                last = t
                break
        return [lines[:rows - 1] + [last], False]
    return [lines, whole]


def clock(t, home, ampm):
    m = (t + offset_at(home, t)) % 1440
    h = (m // 60) % 12
    s = str(12 if h == 0 else h) + ":" + fmt.pad(m % 60)
    return s + (" PM" if m >= 720 else " AM") if ampm else s


# ---------------------------------------------------------------- drawing
def _fit_clip(c, text, fonts, maxw):
    """[font, text] for the largest font that fits, clipping if none do."""
    for f in fonts:
        if c.text_width(text, f) <= maxw:
            return [f, text]
    f = fonts[-1]
    for k in range(len(text), 0, -1):
        if c.text_width(text[:k], f) <= maxw:
            return [f, text[:k]]
    return [f, ""]


def nodata(c, title, sub):
    """The catalog's shared no-data card. Bands: 5-12 title, 18-22 sub."""
    c.fill("#0B0C12")
    t = _fit_clip(c, title, ["6x8", "5x7", "4x5"], c.width - 6)
    c.text(t[1], c.width // 2, 5, font = t[0], color = "#E8B04A", align = "center")
    d = _fit_clip(c, sub, ["4x5"], c.width - 6)
    c.text(d[1], c.width // 2, 18, font = d[0], color = "#6A7090", align = "center")


def strip(c, left, right, col):
    """x 0-63, y 0-6, black 4x5 text at y 1-5 so the padding is even. WED at
    x 1-15, NOV 25 (27 px) ends at x 62."""
    c.rect(0, 0, c.width - 1, 6, fill = col)
    c.text(left, 1, 1, font = "4x5", color = "black")
    c.text(right, 62, 1, font = "4x5", color = "black", align = "right")


def title_block(c, raw, more, side):
    """The event's name, always 4x5, at y 18-22 and 25-29. Abbreviations are
    used only when the full name will not fit in two lines. When other events
    share the slot, a one-line name leaves the second line for a gray
    "+1 MORE"; a longer name keeps both lines and, if `side` is free, the count
    goes beside the time (12:30 PM ends at x 52, "+1" starts at x 54)."""
    text = clean(raw)
    got = wrap(c, text, "4x5", 62, 2)
    if not got[1]:
        got = wrap(c, shorten(text), "4x5", 62, 2)
    lines = got[0]
    for i in range(len(lines)):
        c.text(lines[i], 1, 18 + i * 7, font = "4x5", color = TITLE)
    if more > 0 and len(lines) == 1:
        c.text("+" + str(more) + " MORE", 1, 25, font = "4x5", color = NOTE)
    elif more > 0 and side:
        c.text("+" + str(min(more, 9)), 62, 11, font = "4x5", color = NOTE, align = "right")


def draw(c, home, now, pick, right):
    c.fill("black")
    day = (now + offset_at(home, now)) // 1440
    mode = pick["mode"]
    col = C_DONE
    if mode == "allday" or mode == "demo":
        col = C_LATER
    elif mode == "now":
        col = C_NOW
    elif mode == "next":
        gap = pick["when"] - now
        col = C_SOON if gap <= SOON else (C_HOUR if gap <= HOUR else C_LATER)
    if right == "":
        ymd = civil_from_days(day)
        right = MONTHS[ymd[1] - 1] + " " + str(ymd[2])
    strip(c, WEEKDAYS[weekday(day)], right, col)

    if mode == "done" or mode == "none":
        # Centered: these screens have nothing to read line by line.
        c.text("ALL DONE" if mode == "done" else "NO EVENTS", c.width // 2, 11,
               font = "6x8", color = col, align = "center")
        sub = "FOR TODAY" if mode == "done" else "TODAY"
        if pick.get("more", 0) > 0:
            sub = "+" + str(pick["more"]) + " ALL DAY"
        c.text(sub, c.width // 2, 22, font = "4x5", color = NOTE, align = "center")
        return

    hero = "ALL DAY"
    if mode == "next" or mode == "demo":
        hero = clock(pick["when"], home, True)
    elif mode == "now":
        hero = "NOW"
        if pick["til"] > pick["when"]:
            c.text("TIL " + clock(pick["til"], home, False), 62, 11, font = "4x5",
                   color = NOTE, align = "right")
    c.text(hero, 1, 8, font = "6x8", color = col)
    title_block(c, pick["title"], pick["more"], mode != "now")


def main(c, ctx):
    home = str(ctx.inputs.get("timezone", "America/Chicago")).strip()
    if home not in TZ:
        home = "America/Chicago"
    now = ctx.now.unix // 60
    link = read_link(ctx)
    if link[0] == "":
        # No calendar yet: a sample, marked DEMO where the date would be.
        noon = to_utc((now + offset_at(home, now)) // 1440 * 1440 + 690, home)
        demo = {"mode": "demo", "title": "Lunch with Grandma", "more": 0, "when": noon}
        draw(c, home, now, demo, "DEMO")
        return
    if link[0] != "ok":
        nodata(c, link[0], link[1])
        return
    feed = read_feed(link[1])
    if feed[0] != "ok":
        nodata(c, feed[0], feed[1])
        return
    got = todays_events(feed[1], home, now, link[2])
    hide = str(ctx.inputs.get("allday", "SHOW")).strip().upper() == "HIDE"
    draw(c, home, now, choose(got[0], [] if hide else got[1], now), "")
