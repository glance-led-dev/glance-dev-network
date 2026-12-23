# DESIGN. A cardboard box and one big number answer "is anything coming today?"
# from across the room. The rows beside it say what and when. State is a picture,
# not a word: truck = out for delivery, box = expected, check = delivered.
# White is the resting color; amber means on the truck, green means it's here.
#
# Zones (192x32): box x10-33, count x38-69, divider x74, rows x80-181.

API = "https://api.parcel.app/external/deliveries/"
TTL = 900  # same as the manifest's refresh; Parcel allows 20 reads an hour

WHITE = "white"
DIM = "#8A94A8"
AMBER = "#FFB000"
GREEN = "#00DC46"
RED = "#FF3B30"
LEFT = 80
RIGHT = 181

DELIVERED, TRANSIT, PICKUP, OUT, MISSED, PROBLEM = 0, 2, 3, 4, 6, 7

MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
FULL_MONTHS = ["JANUARY", "FEBRUARY", "MARCH", "APRIL", "MAY", "JUNE", "JULY", "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER", "DECEMBER"]
DAYS = ["THU", "FRI", "SAT", "SUN", "MON", "TUE", "WED"]  # 1970-01-01 was a Thursday
DIGITS = "0123456789"
ACCENTS = {"À Á Â Ã Ä Å": "A", "È É Ê Ë": "E", "Ì Í Î Ï": "I", "Ò Ó Ô Õ Ö Ø": "O", "Ù Ú Û Ü": "U", "Ñ": "N", "Ç": "C"}

# name: [standard UTC offset in minutes, daylight saving rule]
ZONES = {
    "US EASTERN": [-300, "US"], "US CENTRAL": [-360, "US"], "US MOUNTAIN": [-420, "US"],
    "US ARIZONA": [-420, ""], "US PACIFIC": [-480, "US"], "US ALASKA": [-540, "US"],
    "US HAWAII": [-600, ""], "UK": [0, "EU"], "CENTRAL EUROPE": [60, "EU"],
    "EASTERN EUROPE": [120, "EU"], "INDIA": [330, ""], "SINGAPORE": [480, ""],
    "JAPAN": [540, ""], "SYDNEY": [600, "AU"],
}

TRUCK = """
AAAAAAA....
AAAAAAAWWW.
AAAAAAAW.W.
AAAAAAAWWWW
AAAAAAAWWWW
.GG....GG..
.GG....GG..
"""
CHECK = """
........G
.......GG
G.....GG.
GG...GG..
.GG.GG...
..GGG....
...G.....
"""
BOX = """
LLLLTLLLL
LLLLTLLLL
BBBBTBBBB
BBBBBBBBB
BBBBBBBBB
BBBBBBBBB
BBBBBBBBB
"""
ALERT = """
...RR...
...RR...
...RR...
...RR...
........
...RR...
...RR...
"""
LEGEND = {"A": AMBER, "W": WHITE, "G": GREEN, "R": RED, "L": "#E0A860", "B": "#B07838", "T": "#FFE0A8"}
TRUCK_LEGEND = {"A": AMBER, "W": WHITE, "G": DIM}

# ---- dates ---------------------------------------------------------------

def days_from_civil(y, m, d):
    y = y - 1 if m <= 2 else y
    era = y // 400
    yoe = y - era * 400
    doy = (153 * (m + (-3 if m > 2 else 9)) + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468

def civil(days):
    z = days + 719468
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    return [yoe + era * 400 + (1 if m <= 2 else 0), m, d]

def nth_sunday(y, m, n):
    first = days_from_civil(y, m, 1)
    return first + (3 - first % 7) % 7 + 7 * (n - 1)

def last_sunday(y, m):
    # March and October both have 31 days
    last = days_from_civil(y, m, 31)
    return last - (last % 7 - 3) % 7

def local_seconds(unix, zone):
    std, rule = ZONES.get(zone, ZONES["US EASTERN"])
    loc = unix + std * 60
    y = civil(loc // 86400)[0]
    dst = False
    if rule == "US":  # 2 AM standard in March to 1 AM standard in November
        dst = nth_sunday(y, 3, 2) * 86400 + 7200 <= loc and loc < nth_sunday(y, 11, 1) * 86400 + 3600
    elif rule == "EU":  # both changes at 01:00 UTC
        dst = last_sunday(y, 3) * 86400 + 3600 <= unix and unix < last_sunday(y, 10) * 86400 + 3600
    elif rule == "AU":
        dst = loc >= nth_sunday(y, 10, 1) * 86400 + 7200 or loc < nth_sunday(y, 4, 1) * 86400 + 7200
    return loc + (3600 if dst else 0)

def number(s):
    if not s or len(s) > 9:
        return None
    for ch in s.elems():
        if ch not in DIGITS:
            return None
    return int(s)

def iso_day(s):
    # "2026-12-23 14:00:00" or "2026-12-23T14:00:00" -> day number
    if type(s) != "string" or len(s) < 10 or s[4] != "-" or s[7] != "-":
        return None
    y, m, d = number(s[:4]), number(s[5:7]), number(s[8:10])
    if y == None or m == None or d == None or m < 1 or m > 12 or d < 1 or d > 31:
        return None
    return days_from_civil(y, m, d)

def iso_minutes(s):
    # Parcel sends 00:00 when the carrier gave a day but no time
    if type(s) != "string" or len(s) < 16 or s[13] != ":":
        return None
    h, m = number(s[11:13]), number(s[14:16])
    if h == None or m == None or h > 23 or m > 59 or h + m == 0:
        return None
    return h * 60 + m

def words(s):
    return "".join([ch if ch.isalnum() else " " for ch in s.upper().elems()]).split()

def event_is_on(s, day):
    # Scan dates are free text and vary by carrier. Returns None when unreadable.
    if type(s) != "string":
        return None
    known = iso_day(s.strip())
    if known != None:
        return known == day
    y, m, d = civil(day)
    parts = words(s)
    nums = [number(p) for p in parts if number(p) != None]
    years = [n for n in nums if n >= 2000 and n < 2100]
    month = 0
    for p in parts:
        for i in range(12):
            if p == MONTHS[i] or p == FULL_MONTHS[i] or (p == "SEPT" and i == 8):
                month = i + 1
    if month:
        return bool(nums) and month == m and nums[0] == d and (not years or years[0] == y)
    if len(nums) >= 3 and years:  # 23.12.2026 or 12/23/2026
        return years[0] == y and ((nums[0] == d and nums[1] == m) or (nums[0] == m and nums[1] == d))
    return None

# ---- data ----------------------------------------------------------------

def clean(v):
    if type(v) != "string":
        return ""
    # The panel fonts have no accents and no apostrophe
    s = v[:120].upper().replace("'", "").replace("\u2019", "")
    for a, b in ACCENTS.items():
        for ch in a.split(" "):
            s = s.replace(ch, b)
    ok = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -/.,&+"
    return " ".join("".join([ch if ch in ok else " " for ch in s.elems()]).split())

def clock(mins, ampm):
    h = mins // 60
    m = mins % 60
    s = str((h + 11) % 12 + 1)
    if m:
        s += ":" + ("0" if m < 10 else "") + str(m)
    return s + (("AM" if h < 12 else "PM") if ampm else "")

def window(p):
    a = iso_minutes(p.get("date_expected"))
    b = iso_minutes(p.get("date_expected_end"))
    if a != None and b != None and b > a:
        return clock(a, (a < 720) != (b < 720)) + "-" + clock(b, True)
    if a != None:
        return clock(a, True)
    if b != None:
        return "BY " + clock(b, True)
    return ""

def expected_day(p, zone):
    day = iso_day(p.get("date_expected"))
    if day != None:
        return day
    ts = p.get("timestamp_expected")
    if type(ts) in ["int", "float"] and ts > 0:
        return local_seconds(int(ts), zone) // 86400
    return None

def delivered_on(p, day, due):
    events = p.get("events")
    if type(events) == "list" and events and type(events[0]) == "dict":
        hit = event_is_on(events[0].get("date"), day)
        if hit != None:
            return hit
    return due == day

def sort_out(items, day, zone):
    arriving = []
    coming = None
    for p in items:
        if type(p) != "dict":
            continue
        code = p.get("status_code")
        code = int(code) if type(code) in ["int", "float"] else -1
        due = expected_day(p, zone)
        row = {"name": clean(p.get("description")) or "PACKAGE", "code": code, "when": window(p) if due == day else ""}
        if code == DELIVERED:
            if delivered_on(p, day, due):
                arriving.append(row)
        elif code == OUT or due == day:
            arriving.append(row)
        elif due != None and due > day and (coming == None or due < coming["day"]):
            coming = {"name": row["name"], "day": due}

    # On the truck first, then problems, then still expected, then delivered
    def rank(r):
        if r["code"] == OUT:
            return 0
        if r["code"] in [MISSED, PROBLEM]:
            return 1
        return 3 if r["code"] == DELIVERED else 2
    return [sorted(arriving, key = rank), coming]

def demo(day):
    y, m, d = civil(day)
    iso = str(y) + "-" + ("0" if m < 10 else "") + str(m) + "-" + ("0" if d < 10 else "") + str(d)
    return [
        {"description": "Sneakers", "status_code": OUT, "date_expected": iso + " 14:00:00", "date_expected_end": iso + " 18:00:00"},
        {"description": "Coffee Beans", "status_code": TRANSIT, "date_expected": iso + " 20:00:00"},
        {"description": "Phone Case", "status_code": DELIVERED, "date_expected": iso + " 00:00:00"},
    ]

def fetch(key):
    # Returns [deliveries, error title, what to do]
    r = http.get(API, headers = {"api-key": key}, params = {"filter_mode": "recent"}, ttl_seconds = TTL)
    status = r["status_code"]
    data = r["json"] if type(r["json"]) == "dict" else {}
    if status in [401, 403]:
        return [None, "KEY REJECTED", "CHECK YOUR PARCEL API KEY"]
    if status == 429:
        return [None, "TOO MANY REQUESTS", "PARCEL WILL ALLOW MORE SOON"]
    if status != 200:
        return [None, "PARCEL OFFLINE", "WILL TRY AGAIN SOON"]
    if data.get("success") != True or type(data.get("deliveries")) != "list":
        return [None, "PARCEL SENT AN ERROR", "CHECK KEY AND PREMIUM PLAN"]
    return [data["deliveries"], "", ""]

# ---- drawing -------------------------------------------------------------

def clip(c, s, font, maxw):
    if c.text_width(s, font) <= maxw:
        return s
    for n in range(len(s) - 1, 0, -1):
        cut = s[:n].rstrip() + ".."
        if c.text_width(cut, font) <= maxw:
            return cut
    return ""

def fit(c, s, x, y, fonts, maxw, col):
    font = fonts[-1]
    for f in fonts:
        if c.text_width(s, f) <= maxw:
            font = f
            break
    c.text(clip(c, s, font, maxw), x, y, font = font, color = col)

def big_box(c):
    c.rect(10, 5, 33, 11, fill = "#E0A860")
    c.rect(11, 13, 32, 27, fill = "#B07838")
    c.rect(19, 5, 24, 11, fill = "#FFE0A8")
    c.rect(19, 13, 24, 17, fill = "#FFE0A8")
    c.rect(26, 21, 30, 25, fill = "#F4F4F4")
    c.line(27, 23, 29, 23, "#404040")

def message(c, title, sub, col):
    c.fill("black")
    big_box(c)
    fit(c, title, 42, 6, ["7x12", "6x8", "5x7"], RIGHT - 42, col)
    fit(c, sub, 42, 22, ["5x7", "4x5"], RIGHT - 42, DIM)

def icon(c, code, x, y):
    if code == OUT:
        c.sprite(TRUCK, x, y, legend = TRUCK_LEGEND)
    elif code == DELIVERED:
        c.sprite(CHECK, x + 1, y, legend = LEGEND)
    elif code in [MISSED, PROBLEM]:
        c.sprite(ALERT, x + 1, y, legend = LEGEND)
    else:
        c.sprite(BOX, x + 1, y, legend = LEGEND)

def color_of(code):
    if code == OUT:
        return AMBER
    if code == DELIVERED:
        return GREEN
    return RED if code in [MISSED, PROBLEM] else DIM

def phrase(r):
    code = r["code"]
    if code == OUT:
        return r["when"] or "OUT FOR DELIVERY"
    if code == DELIVERED:
        return "DELIVERED"
    if code == MISSED:
        return "DELIVERY MISSED"
    if code == PROBLEM:
        return "CHECK PARCEL APP"
    if code == PICKUP:
        return "READY FOR PICKUP"
    return r["when"] or "EXPECTED TODAY"

def row_line(c, r, y):
    # The right side is measured first, then the name gets what is left
    icon(c, r["code"], LEFT, y)
    end = RIGHT
    when = r["when"]
    if "-" in when and c.text_width(when, "4x5") > 36:
        when = "BY " + when.split("-")[1]  # "11:30AM-3:30PM" left the name one letter
    if when and r["code"] != DELIVERED:
        c.text(when, RIGHT, y + 1, font = "4x5", color = color_of(r["code"]), align = "right")
        end = RIGHT - c.text_width(when, "4x5") - 4
    name_col = DIM if r["code"] == DELIVERED else WHITE
    maxw = end - LEFT - 15
    small = c.text_width(r["name"], "5x7") > maxw
    fit(c, r["name"], LEFT + 15, y + (1 if small else 0), ["4x5"] if small else ["5x7"], maxw, name_col)

def today(c, ctx):
    zone = ctx.inputs.get("timezone", "US EASTERN")
    day = local_seconds(int(ctx.now.unix), zone) // 86400
    key = (ctx.inputs.get("apikey", "") or "").strip()
    items = demo(day)
    if key:
        items, title, sub = fetch(key)
        if items == None:
            message(c, title, sub, AMBER)
            return
    rows, coming = sort_out(items, day, zone)

    if not rows:
        sub = "NOTHING ON THE WAY"
        if coming:
            y, m, d = civil(coming["day"])
            when = "TOMORROW" if coming["day"] == day + 1 else DAYS[coming["day"] % 7] + " " + MONTHS[m - 1] + " " + str(d)
            # Clip the name, never the date
            room = RIGHT - 42 - c.text_width(when + "  ", "4x5")
            sub = when + "  " + clip(c, coming["name"], "4x5", room)
        message(c, "NONE TODAY", sub, GREEN)
        return

    c.fill("black")
    big_box(c)
    count = str(len(rows)) if len(rows) < 100 else "99"
    here = all([r["code"] == DELIVERED for r in rows])
    font = "16x20" if len(count) == 1 else "10x16"
    c.text(count, 54, 2 if font == "16x20" else 5, font = font, color = GREEN if here else WHITE, align = "center")
    c.text("TODAY" if key else "DEMO", 54, 25, font = "4x5", color = DIM if key else AMBER, align = "center")
    c.line(74, 4, 74, 27, "#303848")

    if len(rows) == 1:
        r = rows[0]
        fit(c, r["name"], LEFT, 4, ["7x12", "6x8", "5x7"], RIGHT - LEFT, WHITE)
        icon(c, r["code"], LEFT, 20)
        fit(c, phrase(r), LEFT + 15, 20, ["5x7", "4x5"], RIGHT - LEFT - 15, color_of(r["code"]))
    elif len(rows) == 2:
        row_line(c, rows[0], 6)
        row_line(c, rows[1], 19)
    else:
        shown = rows[:3] if len(rows) == 3 else rows[:2]
        for i in range(len(shown)):
            row_line(c, shown[i], 2 + i * 10)
        if len(rows) > 3:
            c.text("+" + str(len(rows) - 2) + " MORE", LEFT + 15, 24, font = "4x5", color = DIM)
