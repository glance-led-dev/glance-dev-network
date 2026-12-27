# DESIGN. A classroom door on the panel: the next class and its start time are
# the two big things, the room sits on a door plate under the time, and a small
# backpack says what the app is. Page two is the whole day, with classes that
# have started dimmed and the next one lit.
#
# Classes come from a calendar link (iCal / Outlook) when one is set, so a class
# dropped from the calendar drops off the panel. Otherwise they are typed in.
# Everything personal is a setting, so the same app works for any student.
# Refresh is 300s, the fastest allowed with text settings, so minutes-to-go can
# run a few minutes behind and is written as "ABOUT".
# The 4x7 font is only used for digits: its M and W both read as H.

DIM = "#6E7A94"
FAINT = "#3C4458"
WHITE = "#FFFFFF"
AMBER = "#FFB020"
RED = "#FF5048"
# Up to three people take turns, two pages each, then one shared due-dates page. Glance cannot skip a page, so
# unused turns repeat the people who are set up instead of going blank.
PEOPLE = [
    ("student", "callink", "accent", "Gold"),
    ("name2", "link2", "color2", "Blue"),
    ("name3", "link3", "color3", "Green"),
]
KEYS = [
    ("class1", "days1", "time1", "room1"),
    ("class2", "days2", "time2", "room2"),
    ("class3", "days3", "time3", "room3"),
    ("class4", "days4", "time4", "room4"),
    ("class5", "days5", "time5", "room5"),
    ("class6", "days6", "time6", "room6"),
]
GRACE = 10          # keep showing a class for its first 10 minutes

DOW = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
MON = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
       "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
ZONES = {"US Eastern": -5, "US Central": -6, "US Mountain": -7, "Arizona": -7,
         "US Pacific": -8, "Alaska": -9, "Hawaii": -10}
NO_DST = ["Arizona", "Hawaii"]
ACCENTS = {"Gold": "#FFC21A", "Blue": "#3C9BFF", "Green": "#00DC46",
           "Red": "#FF4038", "Purple": "#A060FF", "Pink": "#FF5CB8",
           "Cyan": "#20D8E8", "Orange": "#FF8020"}
FONTH = {"10x16": 16, "7x12": 12, "6x8": 8, "5x7": 7, "4x7": 7, "4x5": 5}

BACKPACK = """
.....HHHHHH.....
....HH....HH....
...BBBBBBBBBB...
..BBBBBBBBBBBB..
.BBBBBBBBBBBBBB.
.BBBBBBBBBBBBBB.
.BBBBBBBBBBBBBB.
.KKKKKKKKKKKKKK.
.BBBBBBWWBBBBBB.
.BBBBBBWWBBBBBB.
.BBBBBBBBBBBBBB.
BBB.KKKKKKKK.BBB
BBB.DDDDDDDD.BBB
BBB.DDDWWDDD.BBB
BBB.DDDDDDDD.BBB
BBB.DDDDDDDD.BBB
.BB.DDDDDDDD.BB.
.BBBBBBBBBBBBBB.
..BBBBBBBBBBBB..
"""

# ------------------------------------------------------------------ dates

def day_number(y, m, d):
    """Days since 1 Jan 1970."""
    if m <= 2:
        y = y - 1
    era = y // 400
    yoe = y - era * 400
    mp = (m + 9) % 12
    doy = (153 * mp + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468

def year_of(n):
    y = 1970 + n * 400 // 146097
    if n < day_number(y, 1, 1):
        return y - 1
    if n >= day_number(y + 1, 1, 1):
        return y + 1
    return y

def month_day(n):
    z = n + 719468
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    return ((mp + 2) % 12, doy - (153 * mp + 2) // 5 + 1)   # month is 0-based

def weekday(n):
    return (n + 3) % 7          # Monday is 0

def nth_sunday(y, m, n):
    first = day_number(y, m, 1)
    return first + (6 - weekday(first)) + 7 * (n - 1)

def to_local(ctx, unix):
    """UTC seconds -> (day number, minutes) in the chosen zone, DST included."""
    zone = str(ctx.inputs.get("timezone", "US Eastern"))
    std = ZONES.get(zone, -5)
    off = std
    if zone not in NO_DST:
        y = year_of(unix // 86400)
        start = nth_sunday(y, 3, 2) * 86400 + (2 - std) * 3600
        end = nth_sunday(y, 11, 1) * 86400 + (1 - std) * 3600
        if unix >= start and unix < end:
            off = std + 1
    t = unix + off * 3600
    return (t // 86400, (t % 86400) // 60)

def read_date(v):
    """Date pickers may arrive as 2027-01-11T05, so collect digits."""
    digits = "".join([ch for ch in str(v or "").elems() if ch.isdigit()])
    if len(digits) < 8:
        return None
    y, m, d = int(digits[:4]), int(digits[4:6]), int(digits[6:8])
    if y < 2000 or m < 1 or m > 12 or d < 1 or d > 31:
        return None
    return day_number(y, m, d)

def school_index(n):
    """Counts weekdays only, so Friday and the next Monday are neighbours.
    A weekend counts as the Monday after it."""
    k = n + 3
    wd = k % 7
    return (k // 7) * 5 + (wd if wd < 5 else 5)

# --------------------------------------------------------------- settings

def read_time(v):
    """'9.50 AM' -> minutes after midnight."""
    parts = str(v or "").upper().split(" ")
    hm = parts[0].split(".")
    if len(parts) != 2 or len(hm) != 2 or not hm[0].isdigit() or not hm[1].isdigit():
        return None
    return (int(hm[0]) % 12 + (12 if parts[1] == "PM" else 0)) * 60 + int(hm[1])

def clean(v):
    return " ".join([w for w in str(v or "").upper().split(" ") if w])

def read_days(v):
    if type(v) == "list":
        return [clean(x) for x in v]
    return [clean(x) for x in str(v or "").split(",")]

def read_classes(ctx):
    out = []
    for ck, dk, tk, rk in KEYS:
        name = clean(ctx.inputs.get(ck, ""))
        start = read_time(ctx.inputs.get(tk, "9.00 AM"))
        if name and start != None:
            out.append({"name": name, "start": start,
                        "room": clean(ctx.inputs.get(rk, "")),
                        "days": read_days(ctx.inputs.get(dk, "Mon, Wed, Fri"))})
    if out:
        return (out, False)
    week = ["MON", "TUE", "WED", "THU", "FRI"]
    return ([
        {"name": "MATH 101", "start": 9 * 60, "room": "214", "days": week},
        {"name": "HISTORY", "start": 10 * 60 + 30, "room": "108", "days": week},
        {"name": "BIO LAB", "start": 13 * 60 + 15, "room": "B12", "days": week},
        {"name": "ENGLISH", "start": 15 * 60, "room": "330", "days": week},
    ], True)

def classes_on(classes, n, day1):
    tags = [DOW[weekday(n)]]
    if day1 != None and weekday(n) < 5:
        same = (school_index(n) - school_index(day1)) % 2 == 0
        tags.append("DAY 1" if same else "DAY 2")
    found = []
    for k in classes:
        if [t for t in tags if t in k["days"]]:
            found.append(k)
    return sorted(found, key=lambda k: k["start"])

# --------------------------------------------------------------- calendar

FEED_DAYS = 45      # far enough ahead to see past a winter break
WANT = ["BEGIN", "END", "UID", "SUMMARY", "LOCATION", "STATUS", "DTSTART",
        "RRULE", "EXDATE", "RDATE", "RECURRENCE-ID"]
BYDAY = {"MO": 0, "TU": 1, "WE": 2, "TH": 3, "FR": 4, "SA": 5, "SU": 6}

def feed_lines(body):
    """Unfold: a line starting with a space or tab continues the one above."""
    body = body.replace("\r\n", "\n").replace("\r", "\n")
    return body.replace("\n ", "").replace("\n\t", "").split("\n")

def feed_time(ctx, params, v):
    """-> (day, minutes), minutes None for an all-day value. UTC is converted;
    a time with its own zone is already a wall clock and is kept as written."""
    v = v.strip()
    if len(v) < 8 or not v[:8].isdigit():
        return None
    day = day_number(int(v[:4]), int(v[4:6]), int(v[6:8]))
    if len(v) < 13 or not v[9:13].isdigit():
        return (day, None)
    mins = int(v[9:11]) * 60 + int(v[11:13])
    if v.endswith("Z") or "TZID=UTC" in params or "TZID=ETC/UTC" in params or "TZID=GMT" in params:
        return to_local(ctx, day * 86400 + mins * 60)
    return (day, mins)

def feed_events(ctx, body):
    events, ev = [], None
    for line in feed_lines(body):
        cut = line.find(":")
        if cut < 0:
            continue
        head = line[:cut].upper()
        name = head.split(";")[0]
        if name not in WANT:
            continue
        # A quoted parameter can hold a colon of its own.
        if head.count('"') % 2 == 1:
            close = line.find('":', cut)
            if close < 0:
                continue
            head, cut = line[:close + 1].upper(), close + 1
        v = line[cut + 1:]
        if name == "BEGIN":
            if v.strip().upper() == "VEVENT":
                ev = {"UID": "", "SUMMARY": "", "LOCATION": "", "STATUS": "",
                      "RRULE": "", "at": None, "ex": [], "extra": [], "rid": None}
        elif ev == None:
            continue
        elif name == "END":
            if v.strip().upper() == "VEVENT":
                if ev["at"] != None:
                    events.append(ev)
                ev = None
        elif name == "DTSTART":
            ev["at"] = feed_time(ctx, head, v)
        elif name == "RECURRENCE-ID":
            ev["rid"] = feed_time(ctx, head, v)
        elif name == "EXDATE" or name == "RDATE":
            for one in v.split(","):
                t = feed_time(ctx, head, one)
                if t != None:
                    ev["ex" if name == "EXDATE" else "extra"].append(t)
        else:
            ev[name] = v
    return events

def read_rule(ctx, text):
    rule = {}
    for part in text.strip().upper().split(";"):
        kv = part.split("=")
        if len(kv) == 2:
            rule[kv[0]] = kv[1]
    days = []
    for tok in rule.get("BYDAY", "").split(","):
        wd = BYDAY.get(tok[-2:])
        if wd != None:
            nth = tok[:-2].replace("+", "")
            days.append((int(nth) if nth.lstrip("-").isdigit() else 0, wd))
    def number(k, d):
        return int(rule[k]) if rule.get(k, "").isdigit() else d
    return {"freq": rule.get("FREQ", ""), "every": max(1, number("INTERVAL", 1)),
            "count": number("COUNT", 0), "days": days,
            "mday": number("BYMONTHDAY", 0),
            "until": feed_time(ctx, "", rule["UNTIL"]) if "UNTIL" in rule else None}

def rule_hits(rule, first, n):
    """Does a repeating event that began on day `first` fall on day `n`?"""
    freq, every = rule["freq"], rule["every"]
    if n == first:
        return True
    wd = weekday(n)
    wds = [d[1] for d in rule["days"]]
    if freq == "DAILY":
        return (n - first) % every == 0 and (not wds or wd in wds)
    if freq == "WEEKLY":
        weeks = ((n - wd) - (first - weekday(first))) // 7
        return weeks % every == 0 and wd in (wds or [weekday(first)])
    m, d = month_day(n)
    fm, fd = month_day(first)
    if freq == "YEARLY":
        return m == fm and d == fd and (year_of(n) - year_of(first)) % every == 0
    if freq == "MONTHLY":
        if ((year_of(n) - year_of(first)) * 12 + m - fm) % every != 0:
            return False
        if rule["days"]:
            left = month_day(n + 7)[0] != m     # last one of its kind this month
            return any([w == wd and (o == 0 or o == (d - 1) // 7 + 1 or (o == -1 and left))
                        for o, w in rule["days"]])
        return d == (rule["mday"] or fd)
    return False

def happens(ev, n):
    first, mins = ev["at"]
    if n in [x[0] for x in ev["extra"]]:
        return True
    rule = ev["rule"]
    if rule == None:
        return n == first
    if n < first:
        return False
    if rule["until"] != None:
        ud, um = rule["until"]
        if n > ud or (n == ud and um != None and mins > um):
            return False
    if not rule_hits(rule, first, n):
        return False
    if rule["count"]:
        # COUNT includes occurrences that were later deleted.
        seen = 0
        for k in range(first, n + 1):
            if rule_hits(rule, first, k):
                seen += 1
                if seen > rule["count"]:
                    return False
    return True

def feed_text(v):
    v = v.replace("\\n", " ").replace("\\N", " ").replace("\\,", ",").replace("\\;", ";")
    return clean(v.replace("\\\\", "\\"))

def deadline(name):
    """'DUE: MATH101 HW 3' -> ('DUE', 'MATH101 HW 3'). Anything else is a class."""
    for kind in ["DUE", "EXAM"]:
        if name.startswith(kind + ":"):
            return (kind, name[len(kind) + 1:].strip())
    return ("", name)

def course_code(name):
    """'BIO101 - BIOLOGY I' or 'BIOLOGY (BIO101)' -> 'BIO101'. A title with
    no course code in it is left alone."""
    for ch in ["(", ")", "[", "]", ":", ",", "-", "/", "."]:
        name = name.replace(ch, " ")
    words = [w for w in name.split(" ") if w]
    for i in range(len(words)):
        w = words[i]
        n = 0
        for ch in w.elems():
            if not ch.isalpha():
                break
            n += 1
        num = w[n:]
        if n == len(w) and i + 1 < len(words):      # 'BIO 101' written as two words
            num = words[i + 1]
            if len(num) == 4 and num.isdigit():     # 'CLASS OF 2028' is a year
                num = ""
        if n >= 2 and n <= 4 and w[:n] not in ["RM", "ROOM", "BLDG"]:
            if len(num) >= 3 and len(num) <= 4 and num[:3].isdigit():
                return w if n < len(w) else w + " " + num
    return None

def split_drop(ev):
    """-> (dropped?, title without the marker). A dropped class stays on the
    panel, marked DROP. Outlook renames a cancelled meeting 'Canceled: ...'."""
    name = feed_text(ev["SUMMARY"])
    for mark in ["DROP:", "DROPPED:", "CANCELED:", "CANCELLED:"]:
        if name.startswith(mark):
            return (True, name[len(mark):].strip())
    if name.startswith("DROP ") and course_code(name[5:]) != None:
        return (True, name[5:].strip(" -"))         # 'DROP BIO101', colon forgotten
    return (ev["STATUS"].strip().upper() == "CANCELLED", name)

def feed_link(ctx, key):
    v = str(ctx.inputs.get(key, "") or "").strip()
    for lead in ["https://", "http://", "webcal://", "https//", "webcal//", "//"]:
        if v.lower().startswith(lead):
            v = v[len(lead):]
    # Glance also splits settings at underscores, so "*" stands in for one.
    return v.replace("*", "_")

def read_feed(ctx, link, lo):
    """-> ({day: [class, ...]}, error card or None)"""
    if "/" not in link or "." not in link:
        # Glance cuts settings at a colon, so "https://..." arrives as "https".
        return ({}, ("CHECK LINK", "LEAVE OFF THE HTTPS PART", "NO HTTPS"))
    r = http.get("https://" + link, ttl_seconds=300)
    if r["status_code"] == 0 or r["status_code"] >= 500:
        return ({}, ("OFFLINE", "CALENDAR NOT ANSWERING", "NO CALENDAR"))
    if r["status_code"] != 200 or "BEGIN:VCALENDAR" not in r["body"]:
        return ({}, ("CHECK LINK", "THAT IS NOT A CALENDAR LINK", "BAD LINK"))
    words = [w for w in [clean(x) for x in str(ctx.inputs.get("onlyshow", "") or "").split(",")] if w]
    events = feed_events(ctx, r["body"])
    # An edited or cancelled single date replaces that date in its series.
    moved = {}
    for ev in events:
        if ev["rid"] != None:
            moved.setdefault(ev["UID"], []).append(ev["rid"])
    days = {}
    for ev in events:
        day, mins = ev["at"]
        dropped, name = split_drop(ev)
        kind, name = deadline(name)
        if not name or (kind and dropped):
            continue
        # Deadlines may be all-day and are always wanted; classes need a time.
        if not kind and (mins == None or (words and not any([w in name for w in words]))):
            continue
        ev["rule"] = read_rule(ctx, ev["RRULE"]) if ev["RRULE"] and ev["rid"] == None else None
        if not kind:
            name = course_code(name) or name        # the panel only needs the code
        skip = ev["ex"] + (moved.get(ev["UID"], []) if ev["rid"] == None else [])
        if ev["rule"] == None and not ev["extra"]:
            span = [day] if day >= lo and day < lo + FEED_DAYS else []
        else:
            span = range(lo, lo + FEED_DAYS)
        k = {"name": name, "start": mins, "room": feed_text(ev["LOCATION"]), "days": [], "kind": kind,
             "drop": dropped}
        for n in span:
            if happens(ev, n) and (n, mins) not in skip and (n, None) not in skip:
                if k not in days.setdefault(n, []):
                    days[n].append(k)
    return (days, None)

def person_for(ctx, turn):
    used = [PEOPLE[0]]
    for who in PEOPLE[1:]:
        if clean(ctx.inputs.get(who[0], "")) or feed_link(ctx, who[1]):
            used.append(who)
    return (used[turn % len(used)], len(used))

def plan(ctx, turn):
    today, mins = to_local(ctx, ctx.now.unix)
    (namekey, linkkey, colorkey, tint), crowd = person_for(ctx, turn)
    link = feed_link(ctx, linkkey)
    typed = linkkey == PEOPLE[0][1] and not link     # only person 1 can type classes
    classes, demo = read_classes(ctx) if typed else ([], False)
    day1 = read_date(ctx.inputs.get("day1date", ""))
    back = None if demo else read_date(ctx.inputs.get("breakuntil", ""))
    first = back if back != None and back > today else today
    p = {"today": today, "mins": mins, "demo": demo, "next": None, "list": [],
         "day": today, "who": clean(ctx.inputs.get(namekey, "")), "crowd": crowd,
         "accent": ACCENTS.get(str(ctx.inputs.get(colorkey, tint)), "#FFC21A"),
         "h24": str(ctx.inputs.get("clock", "12 hour")) == "24 hour",
         "needday1": False, "error": None, "feed": link != ""}
    feed = {}
    if link:
        feed, p["error"] = read_feed(ctx, link, first)
    elif not typed:
        p["error"] = ("ADD LINK", "ADD A CALENDAR LINK IN SETTINGS", "ADD LINK")
    for n in range(first, first + (FEED_DAYS if link else 15)):
        if link:
            todays = sorted([k for k in feed.get(n, []) if not k["kind"]], key=lambda k: k["start"])
        else:
            todays = classes_on(classes, n, day1)
        for k in todays:
            if n > today or k["start"] + GRACE > mins:
                p["next"], p["list"], p["day"] = k, todays, n
                return p
    if day1 == None:
        for k in classes:
            if "DAY 1" in k["days"] or "DAY 2" in k["days"]:
                p["needday1"] = True
    return p

# ---------------------------------------------------------------- drawing

def fit(c, s, fonts, maxw):
    """Largest font that fits; clip in the smallest when none do."""
    for f in fonts:
        if c.text_width(s, font=f) <= maxw:
            return (s, f)
    f = fonts[-1]
    for n in range(len(s), 0, -1):
        cut = s[:n].rstrip()
        if c.text_width(cut, font=f) <= maxw:
            return (cut, f)
    return ("", f)

def clock_text(start, h24):
    h, m = start // 60, start % 60
    if h24:
        return (fmt.pad(h) + fmt.pad(m), "")
    return (str((h + 11) % 12 + 1) + ":" + fmt.pad(m), "PM" if h >= 12 else "AM")

def day_text(p):
    gap = p["day"] - p["today"]
    if gap == 0:
        return "TODAY"
    if gap == 1:
        return "TOMORROW"
    if gap < 7:
        return DOW[weekday(p["day"])]
    m, d = month_day(p["day"])
    return MON[m] + " " + str(d)

def when_text(p, short):
    if p["day"] == p["today"]:
        left = p["next"]["start"] - p["mins"]
        if left <= 0:
            return "NOW"
        if left <= 60:
            return ("" if short else "IN ABOUT ") + str(left) + " MIN"
    if short and p["day"] - p["today"] == 1:
        return DOW[weekday(p["day"])]
    return day_text(p)

def short_name(name):
    """'BIO101 - BIOLOGY I' -> 'BIO101', for when the full title is too long."""
    for mark in [" - ", ": ", " ("]:
        if name.find(mark) >= 3:
            name = name[:name.find(mark)]
    w = name.split(" ")
    if any([ch.isdigit() for ch in w[0].elems()]) and len(w[0]) >= 4:
        return w[0]
    if len(w) > 2 and w[1][:1].isdigit():
        return w[0] + " " + w[1]
    return name

def fit_name(c, name, fonts, maxw):
    s, f = fit(c, name, fonts, maxw)
    if s != name or f != fonts[0]:
        s2, f2 = fit(c, short_name(name), fonts, maxw)
        if FONTH[f2] > FONTH[f] or s != name:
            return (s2, f2)
    return (s, f)

def squeeze(c, room, font, maxw):
    """'LIBRARY3' -> 'LIBRRY3' -> 'LBRR3': lose vowels, then letters, from the
    right, but never the number, which is the part people need."""
    n = len(room)
    for i in range(len(room) - 1, -1, -1):
        if room[i].isalpha():
            break
        n = i
    word, num = room[:n], room[n:]
    if not num:
        return room
    for vowels in [True, False]:
        for i in range(len(word) - 1, 0, -1):
            if len(word) >= 3 and c.text_width(word + num, font=font) <= maxw:
                return word + num
            if not vowels or word[i] in "AEIOU":
                word = word[:i] + word[i + 1:]
    return room         # down to one letter: better left out than misread

def room_text(c, room, font, maxw):
    """A bare number gets RM in front so it is never a mystery number. Building
    codes ('B12', 'AB C-3') are never split up. Long places keep their number:
    'SCIENCE HALL, ROOM 340' -> 'SCIENCE 340' -> 'RM 340'."""
    if c.text_width(room, font=font) > maxw:
        w = [x for x in room.replace(",", " ").split(" ") if x]
        plain = w[0] in ["ROOM", "RM"]
        if len(w) > 1 and any([ch.isdigit() for ch in w[-1].elems()]):
            if plain:
                room = w[-1]
            elif len(w[0]) > 3:
                both = w[0] + " " + w[-1]
                room = both if len(w) == 2 or c.text_width(both, font=font) <= maxw else w[-1]
        if c.text_width(room, font=font) > maxw and len(room.split(" ")[0]) > 3:
            room = squeeze(c, room, font, maxw)
    if room and room[0].isdigit():
        if c.text_width("RM " + room, font=font) <= maxw:
            return "RM " + room
    return room

def message(c, p, head, sub):
    c.fill("black")
    if p["crowd"] > 1 and p["who"]:
        head = p["who"]         # say whose calendar needs attention
    s, f = fit(c, head, ["10x16", "7x12", "6x8", "5x7", "4x5"], c.width - (20 if c.width >= 128 else 2))
    y = 3 + (16 - FONTH[f]) // 2
    c.text(s, c.width // 2, y, font=f, color=p["accent"], align="center")
    s, f = fit(c, sub, ["5x7", "4x5"], c.width - (20 if c.width >= 128 else 2))
    c.text(s, c.width // 2, 22, font=f, color=WHITE, align="center")

def no_class(c, p):
    wide = c.width >= 128
    if p["error"] != None:
        head, sub, short = p["error"]
        message(c, p, head, sub if wide else short)
    elif p["needday1"]:
        message(c, p, "SET DAY 1", "ADD A DAY 1 DATE IN SETTINGS" if wide else "ADD A DATE")
    else:
        span = "6 WEEKS" if p["feed"] else "2 WEEKS"
        message(c, p, "NO CLASSES", ("NO CLASSES IN THE NEXT " if wide else "NO CLASSES") + (span if wide else ""))

def draw_next(c, ctx, turn):
    p = plan(ctx, turn)
    c.fill("black")
    k = p["next"]
    if k == None:
        no_class(c, p)
        return
    t, ap = clock_text(k["start"], p["h24"])
    soon = p["day"] == p["today"] and k["start"] - p["mins"] <= 60
    drop = k.get("drop", False)
    whencol = AMBER if soon and not drop else DIM
    who = "DEMO" if p["demo"] else p["who"]

    if c.width >= 128:
        c.sprite(BACKPACK, 10, 6, legend={
            "B": p["accent"], "H": DIM, "K": "#000000",
            "D": color.dim(p["accent"], 45), "W": WHITE})
        # Time block, right-aligned to the safe edge (x 181).
        right = c.width - 11
        apw = c.text_width(ap, font="4x5") + 2 if ap else 0
        tw = c.text_width(t, font="10x16")
        tx = right - apw - tw + 1
        c.text(t, tx, 1, font="10x16", color=WHITE)
        if ap:
            c.text(ap, tx + tw + 2, 12, font="4x5", color=DIM)
        left_end = tx - 6
        name_end = left_end
        if k["room"]:
            room = room_text(c, k["room"], "4x5", 58)
            s, f = fit(c, room, ["5x7", "4x5"], 58)
            w = c.text_width(s, font=f)
            c.rect(right - w - 6, 20, right, 30, outline=p["accent"])
            c.text(s, right - w - 2, 22 + (7 - FONTH[f]) // 2, font=f, color=WHITE)
            name_end = min(left_end, right - w - 10)    # the name must clear the plate
        x = 32
        s, f = fit(c, (who + " - NEXT CLASS") if who else "NEXT CLASS", ["4x5"], left_end - x)
        if who and c.text_width(who + " - NEXT CLASS", font="4x5") > left_end - x:
            s, f = fit(c, who, ["4x5"], left_end - x)
        c.text(s, x, 1, font=f, color=p["accent"])
        # A drop shares the name's line, as large as the space left allows.
        room_for = name_end - x - (28 if drop else 0)
        s, f = fit_name(c, k["name"], ["10x16", "7x12", "6x8", "5x7", "4x5"], room_for)
        c.text(s, x, 7 + (16 - FONTH[f]) // 2, font=f, color=WHITE)
        if drop:
            dx = x + c.text_width(s, font=f) + 5
            s, f = fit(c, "DROP", ["10x16", "7x12", "6x8", "5x7"], name_end - dx)
            c.text(s, dx, 7 + (16 - FONTH[f]) // 2, font=f, color=RED)
        c.text(when_text(p, False), x, 24, font="5x7", color=whencol)
        return

    when = when_text(p, True)
    ww = c.text_width(when, font="4x5")
    c.text(when, 63 - ww, 0, font="4x5", color=whencol)
    s, f = fit(c, who if who else "NEXT", ["4x5"], 59 - ww)
    c.text(s, 1, 0, font=f, color=p["accent"])
    s, f = fit_name(c, k["name"], ["10x16", "7x12", "6x8", "5x7", "4x5"], 62)
    c.text(s, 32, 7 + (16 - FONTH[f]) // 2, font=f, color=WHITE, align="center")
    t = t + ap[:1]
    c.text(t, 1, 25, font="4x7", color=p["accent"])
    room_w = 62 - c.text_width(t, font="4x7") - 4
    if drop:
        c.text("DROP", 63 - c.text_width("DROP", font="5x7"), 25, font="5x7", color=RED)
    elif k["room"]:
        s, f = fit(c, room_text(c, k["room"], "4x5", room_w), ["5x7", "4x5"], room_w)
        c.text(s, 63 - c.text_width(s, font=f), 25 + (7 - FONTH[f]), font=f, color=WHITE)

def row(c, p, k, x, y, w, big):
    is_today = p["day"] == p["today"]
    lit = k == p["next"]
    past = is_today and not lit and k["start"] < p["next"]["start"]
    tcol = FAINT if past else p["accent"] if lit else DIM
    ncol = FAINT if past else WHITE if lit else "#B8C0D0"
    t, _ = clock_text(k["start"], p["h24"])
    tf = "4x7" if big else "4x5"
    drop = k.get("drop", False)
    red = color.dim(RED, 45) if past else RED
    nx = x + (25 if big else 22)
    end = x + w
    if drop and not big:
        # 64 wide cannot hold time, code and DROP, so DROP takes the time's place.
        c.text("DROP", x, y, font=tf, color=red)
    else:
        c.text(t, x, y, font=tf, color=tcol)
    if drop and big:
        rw = c.text_width("DROP", font="4x5")
        c.text("DROP", end - rw, y + 1, font="4x5", color=red)
        end = end - rw - 4
    elif k["room"] and not drop:
        # Room only gets space the class name does not need.
        need = min(c.text_width(k["name"], font="4x5"), c.text_width(short_name(k["name"]), font="4x5"))
        spare = end - nx - need - 4
        rs = room_text(c, k["room"], "4x5", spare)
        rw = c.text_width(rs, font="4x5")
        if rw <= spare:
            c.text(rs, end - rw, y + (1 if big else 0), font="4x5", color=tcol)
            end = end - rw - 4
    s, f = fit_name(c, k["name"], ["5x7", "4x5"] if big else ["4x5"], end - nx)
    c.text(s, nx, y + (1 if big and f == "4x5" else 0), font=f, color=ncol)

def draw_day(c, ctx, turn):
    p = plan(ctx, turn)
    c.fill("black")
    if p["next"] == None:
        no_class(c, p)
        return
    rows = p["list"]
    who = "DEMO" if p["demo"] else p["who"]
    label = day_text(p)
    if c.width >= 128:
        head = (who + " - " + label) if who else label
        s, f = fit(c, head, ["4x5"], 110)
        c.text(s, 10, 1, font=f, color=p["accent"])
        drops = len([k for k in rows if k.get("drop", False)])
        live = len(rows) - drops
        count = str(live) + (" CLASS" if live == 1 else " CLASSES")
        if drops:
            count += " + " + str(drops) + (" DROP" if drops == 1 else " DROPS")
        c.text(count, c.width - 10 - c.text_width(count, font="4x5"), 1, font="4x5", color=DIM)
        start = max(0, min(rows.index(p["next"]), len(rows) - 6))
        rows = rows[start:start + 6]
        wide = 82 if len(rows) > 3 else 110         # one column has space to spare
        for i in range(len(rows)):
            row(c, p, rows[i], 10 + 90 * (i // 3), 8 + 8 * (i % 3), wide, True)
        return
    # 64 wide holds four rows: start from the next class when there are more.
    at = 0
    if len(rows) > 4:
        at = min(rows.index(p["next"]), len(rows) - 4)
    lw = c.text_width(label, font="4x5")
    c.text(label, 63 - lw, 0, font="4x5", color=DIM)
    s, f = fit(c, who if who else "CLASSES", ["4x5"], 59 - lw)
    c.text(s, 1, 0, font=f, color=p["accent"])
    shown = rows[at:at + 4]
    for i in range(len(shown)):
        row(c, p, shown[i], 1, 7 + 6 * i, 62, False)

# -------------------------------------------------------------- due dates

def deadlines(ctx, today, mins):
    """-> (soonest first, names whose calendar failed, any link set?)"""
    out, failed, linked = [], [], False
    for namekey, linkkey, colorkey, tint in PEOPLE:
        link = feed_link(ctx, linkkey)
        if not link:
            continue
        linked = True
        who = clean(ctx.inputs.get(namekey, ""))
        days, err = read_feed(ctx, link, today)
        if err != None:
            failed.append(who or "ONE LINK")
        for n in days:
            for k in days[n]:
                if k["kind"] and (n > today or k["start"] == None or k["start"] >= mins):
                    out.append({"day": n, "start": 1440 if k["start"] == None else k["start"],
                                "exam": k["kind"] == "EXAM", "name": k["name"], "who": who,
                                "tint": ACCENTS.get(str(ctx.inputs.get(colorkey, tint)), WHITE)})
    return (sorted(out, key=lambda d: (d["day"], d["start"])), failed, linked)

def due_day(n, today, short):
    if n == today:
        return "TODAY"
    if n - today == 1 and not short:
        return "TMRW"
    if n - today < 7:
        return DOW[weekday(n)]
    m, d = month_day(n)
    return MON[m] + " " + str(d)

def draw_due(c, ctx):
    today, mins = to_local(ctx, ctx.now.unix)
    items, failed, linked = deadlines(ctx, today, mins)
    if not linked:
        if not read_classes(ctx)[1]:
            draw_day(c, ctx, 0)     # typed classes have no deadlines to show
            return
        gold = ACCENTS["Gold"]
        items = [{"day": today + 1, "exam": False, "name": "MATH 101 HW 4", "who": "DEMO", "tint": gold},
                 {"day": today + 3, "exam": True, "name": "HISTORY MIDTERM", "who": "DEMO", "tint": gold},
                 {"day": today + 9, "exam": False, "name": "BIO LAB REPORT", "who": "DEMO", "tint": gold}]
    c.fill("black")
    wide = c.width >= 128
    left, right = (10, c.width - 10) if wide else (1, 63)
    if not items:
        head = "CHECK LINK" if failed else "ALL CLEAR"
        if wide:
            sub = ("CAN'T READ " + failed[0]) if failed else "NOTHING DUE IN THE NEXT 6 WEEKS"
        else:
            sub = failed[0] if failed else "NOTHING DUE"
        message(c, {"accent": AMBER if failed else "#00DC46", "crowd": 1, "who": ""}, head, sub)
        return
    c.text("COMING UP" if wide else "DUE", left, 1 if wide else 0, font="4x5", color=WHITE)
    rows = 3 if wide else 4
    note = ""
    if failed:
        note = ("CAN'T READ " if wide else "NO ") + failed[0]
    elif len(items) > rows:
        note = "+" + str(len(items) - rows) + " MORE"
    note, _ = fit(c, note, ["4x5"], 110 if wide else 44)
    c.text(note, right - c.text_width(note, font="4x5"), 1 if wide else 0,
           font="4x5", color=AMBER if failed else DIM)
    for i in range(min(rows, len(items))):
        d = items[i]
        when = due_day(d["day"], today, not wide)
        soon = d["day"] - today <= 1
        ww = c.text_width(when, font="4x5")
        y = 8 + 8 * i if wide else 7 + 6 * i
        dy = 1 if wide else 0
        who, _ = fit(c, d["who"] if wide else d["who"][:1], ["4x5"], 40 if wide else 5)
        c.text(who, left, y + dy, font="4x5", color=d["tint"])
        x = left + (44 if wide else 7 if who else 0)
        c.text(when, right - ww, y + dy, font="4x5", color=AMBER if soon else DIM)
        end = right - ww - 4
        if wide and d["exam"]:
            c.text("EXAM", x, y + 1, font="4x5", color="#FF5048")
            x += c.text_width("EXAM", font="4x5") + 4
        s, f = fit(c, d["name"], ["5x7", "4x5"] if wide else ["4x5"], end - x)
        if s != d["name"] and not wide:
            s, f = fit(c, short_name(d["name"]), ["4x5"], end - x)
        c.text(s, x, y + (1 if wide and f == "4x5" else 0), font=f,
               color="#FF5048" if d["exam"] and not wide else WHITE)

# ------------------------------------------------------------------ pages

def next1(c, ctx):
    draw_next(c, ctx, 0)

def day1(c, ctx):
    draw_day(c, ctx, 0)

def next2(c, ctx):
    draw_next(c, ctx, 1)

def day2(c, ctx):
    draw_day(c, ctx, 1)

def next3(c, ctx):
    draw_next(c, ctx, 2)

def day3(c, ctx):
    draw_day(c, ctx, 2)

def due(c, ctx):
    draw_due(c, ctx)
