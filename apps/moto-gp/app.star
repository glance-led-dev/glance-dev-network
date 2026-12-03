# DESIGN.
#
# Three pages, one question each, in the order a fan asks them.
#
#   round   WHEN IS IT ON? A rider on a bike at full tuck identifies the app
#           without a word, then the start time of the next session fills the
#           rest of the panel at 16x20 -- because MotoGP runs at hours that
#           are hostile to half its audience, and "6:00AM" is the single fact
#           a US viewer needs. The session type is a coloured chip (RACE red,
#           SPRINT orange, qualifying amber, practice grey), so the state is
#           legible before the text is.
#   title   WHO IS WINNING? Three rows, leader in white and the chasers dim,
#           with the gap to the top in amber on the right.
#   result  WHAT HAPPENED? The podium, winner's time then gaps, with the
#           fastest lap in timing-screen purple in the header. During a
#           session weekend this page switches to live timing instead.
#
# The visual signature is the number board: black digits on a white plate,
# the way a bike carries its number. It is the only white mass on the panel,
# it is the same object on every page, and it means a clipped surname still
# identifies a rider unambiguously -- which is what lets the name column be
# narrow enough for the gap and points columns to be honest.
#
# Colour is kept scarce so it can mean something: amber = leader / P1 and the
# gap column, orange = P3 and the sprint, red = the race and the brand, purple
# = fastest lap (the convention every timing screen in motorsport uses),
# green = a session actually running now. Everything else is white or slate.
#
# Data: api.motogp.pulselive.com, motogp.com's own backend. No key, no auth,
# 1000 requests/minute. Session start times only appear once an event is
# imminent, so the hero falls back from a clock to a date when the calendar
# is all the API will give.

INK = "#F4F7FF"
DIM = "#6E7A94"        # labels only
SOFT = "#A8B2C4"       # subordinate DATA; #6E7A94 is too dark to read a
                       # points total across a room
STRUCT = "#2A2F3C"
MGP_RED = "#E4002B"
PURPLE = "#B07CFF"     # fastest-lap violet, lifted off #9B4DFF: at 4x5 on
                       # black the darker tone was barely there
GREYCHIP = "#B9C2D0"   # chips carry black text, so a chip fill has to be
                       # bright enough to take it
LIVE = "#00DC46"
OFFLINE = "#3C4043"
L = 6          # left content edge; x 0-1 is the accent rail
R = 183        # right content edge, 8 px of padding to the panel edge

API = "https://api.motogp.pulselive.com/motogp/v1/"

# The championship path, and only that path, has moved. On 2026-12-03 v1's
# results/standings began answering 410 Gone with
#   {"error":"deprecated","message":"Use /motogp/v2/results/world-standings"}
# while every sibling path under v1 - seasons, categories, events, sessions,
# classification - carried on answering 200. So the base is kept and the one
# call is pointed at v2 rather than moving the whole app over a single
# endpoint's deprecation.
API2 = "https://api.motogp.pulselive.com/motogp/v2/"

# Zone -> [standard offset seconds, DST rule]. The catalog's usual answer is
# a call to timeapi.io, but that service returned a 502 on one of three tries
# while this was being built and takes ~7 s when it does answer - and the
# local start time is the whole point of this app, so falling back to UTC a
# third of the time is not acceptable. These rules were checked against the
# IANA database for all 21 zones at two instants a day across 2026 and 2027:
# 30660 comparisons, no mismatches. It also saves an HTTP call per render.
TZ_TABLE = {
    "America/New_York": [-18000, "US"],
    "America/Chicago": [-21600, "US"],
    "America/Denver": [-25200, "US"],
    "America/Phoenix": [-25200, ""],
    "America/Los_Angeles": [-28800, "US"],
    "America/Anchorage": [-32400, "US"],
    "Pacific/Honolulu": [-36000, ""],
    "America/Sao_Paulo": [-10800, ""],
    "America/Mexico_City": [-21600, ""],
    "Europe/London": [0, "EU"],
    "Europe/Madrid": [3600, "EU"],
    "Europe/Paris": [3600, "EU"],
    "Europe/Rome": [3600, "EU"],
    "Africa/Johannesburg": [7200, ""],
    "Asia/Dubai": [14400, ""],
    "Asia/Kolkata": [19800, ""],
    "Asia/Bangkok": [25200, ""],
    "Asia/Shanghai": [28800, ""],
    "Asia/Tokyo": [32400, ""],
    "Australia/Sydney": [36000, "AU"],
    "Pacific/Auckland": [43200, "NZ"],
}
MDAYS = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

DAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
          "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

# Rider tucked on a sportbike, nose right, 40x20. Drawn from coordinates
# rather than by hand: the earlier hand-counted 34x18 version filled the space
# between the wheels and read as a car. The air gap at rows 14-19 between the
# two rims is the whole difference.
BIKE = [
    "...........................WWW................",
    "..........................WWSWW...............",
    "........................R.WWSSSS..............",
    "......................RRRRWWSSSBS.............",
    ".....................RWRRRRWWWBBSSS...........",
    "YYYYYY.UUUUURRRRRBBRRWWWRRRRRRBBSSS...........",
    ".......UUUUURRRBBBRWWWWRBBRRRRRB..Y...........",
    "........RRRRRRRBRRWWWRRBRBBBRRRRRBYRR.........",
    "................BBRRRRRRRBRBBBRRRBRYRRRRR.....",
    "RRRRRRR...G.....RBBBRRRRRBBRRBBBBBWYGWWWW.....",
    ".......GGGGGGG....RBRRRRRRBR.RRWWGGGGGGGW.....",
    "......GGG.M.GGG...RBBRRRRRBR....GGG.M.GGG.....",
    "......GGMM.MMGG.MMMRBBBBBBBR....GGMMYMMGG.....",
    "YYYYY.G.M...MMGMM..RRRRRRGGGG...G.M...M.G.....",
    ".....GGM...MMMGG.....GGGG......GGM.....MGG....",
    "......G.M...M.G.................G.M...M.G.....",
    "......GGMM.MMGG.................GGMM.MMGG.....",
    "......GGG.M.GGG.................GGG.M.GGG.....",
    ".......GGGGGGG...................GGGGGGG......",
    "..........G.........................G.........",
]
BIKE_LEGEND = {"R": "#E4002B", "D": "#96001D", "U": "#1F4BD8",
               "Y": "#FFC400", "W": INK, "S": "#1A1F2B",
               "M": "#6B7484", "G": "#202530", "B": "#000000"}

# MotoGP's own timing graphics carry a colour and a text colour per team.
# These are those exact values, read off timing-gateway/livetiming-lite on
# 2026-12-01 rather than guessed from memory of a livery - which is why
# Ducati Lenovo is #AD0000 and Honda HRC is #E50000 instead of both being
# "red", and why LCR is near-white. Matching is on the stable token in the
# team name, because the sponsor prefix changes most seasons
# ("BK8 Gresini Racing" / "Gresini Racing").
TEAM_COLORS = [
    ["DUCATI LENOVO", "#AD0000", "white"],
    ["VR46", "#E1FF00", "black"],
    ["TRACKHOUSE", "#0086D6", "white"],
    ["GRESINI", "#9BAEE4", "black"],
    ["LCR", "#FAFAFA", "black"],
    ["APRILIA RACING", "#5F259F", "white"],
    ["KTM FACTORY", "#FF7E27", "black"],
    ["TECH3", "#FF6600", "white"],
    ["YAMAHA FACTORY", "#0A2D82", "white"],
    ["PRAMAC", "#0046D3", "white"],
    ["HONDA HRC", "#E50000", "white"],
    ["CFMOTO", "#0098D8", "white"],
]

# Fallback when a team is new or renamed: the manufacturer's own colour, so a
# 2027 satellite team nobody has mapped yet still shows up as a Ducati or a
# KTM instead of a blank white board.
BIKE_COLORS = [
    ["DUCATI", "#AD0000"],
    ["APRILIA", "#5F259F"],
    ["KTM", "#FF7E27"],
    ["HONDA", "#E50000"],
    ["YAMAHA", "#0A2D82"],
    ["BMW", "#0066B1"],
    ["GASGAS", "#D6001C"],
    ["HUSQVARNA", "#FFCD00"],
    ["CFMOTO", "#0098D8"],
]
# Moto2 runs two chassis makers across the whole grid, so colouring by
# constructor there would paint almost every board the same. Those fall
# through to a white board, which is what a privateer plate looks like
# anyway - and white on black is the highest contrast the panel has.

NODATA_FONTS = ["10x16", "6x8", "5x7", "4x5"]


# ------------------------------------------------------------ safe scalars
def num(s, dflt):
    """int() raises on anything non-numeric and a raised host error kills the
    whole render, so every number out of a feed comes through here."""
    t = str(s).strip()
    neg = t.startswith("-")
    if neg or t.startswith("+"):
        t = t[1:]
    d = ""
    for ch in t.elems():
        if ch >= "0" and ch <= "9":
            d += ch
    if d == "" or len(d) != len(t):
        return dflt
    v = int(d)
    return -v if neg else v


def dget(d, key, dflt):
    if d == None or type(d) != "dict":
        return dflt
    v = d.get(key, dflt)
    return dflt if v == None else v


def pts_str(v):
    """Points as text, keeping a half point.

    MotoGP awards HALF POINTS when a race is stopped before two-thirds
    distance, so this field is an int most of the time and a float like
    302.5 the rest. num() rejects the decimal point and returns its
    fallback, which is how Manuel Gonzalez's 2026 Moto2 title came out as
    "0" on the panel while the riders either side of him were fine."""
    if v == None:
        return "0"
    t = type(v)
    if t == "float":
        out = str(v)
        return out[:len(out) - 2] if out.endswith(".0") else out
    if t == "int":
        return str(v)
    return str(v)


def pad2(n):
    return ("0" + str(n)) if n < 10 else str(n)


def ymd_key(iso):
    t = str(iso)
    if len(t) < 10:
        return 0
    return num(t[0:4], 0) * 10000 + num(t[5:7], 0) * 100 + num(t[8:10], 0)


# ----------------------------------------------------------------- the clock
def days_from_civil(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = (yy if yy >= 0 else yy - 399) // 400
    yoe = yy - era * 400
    mp = (m + 9) % 12
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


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
    return [y + 1 if m <= 2 else y, m, d]


def iso_to_unix(s):
    """'2026-11-29T14:00:00+00:00' -> unix seconds, or -1."""
    t = str(s)
    if len(t) < 16:
        return -1
    y = num(t[0:4], -1)
    mo = num(t[5:7], -1)
    d = num(t[8:10], -1)
    h = num(t[11:13], -1)
    mi = num(t[14:16], -1)
    if y < 1970 or mo < 1 or mo > 12 or d < 1 or d > 31 or h < 0 or mi < 0:
        return -1
    u = days_from_civil(y, mo, d) * 86400 + h * 3600 + mi * 60
    tail = t[19:]
    if len(tail) >= 6 and (tail[0] == "+" or tail[0] == "-"):
        off = num(tail[1:3], 0) * 3600 + num(tail[4:6], 0) * 60
        u = u - off if tail[0] == "+" else u + off
    return u


def fmt_clock(u):
    """Unix seconds (already shifted into the viewer's zone) -> '6:00AM'."""
    sod = u % 86400
    h = sod // 3600
    mi = (sod % 3600) // 60
    h12 = h % 12
    if h12 == 0:
        h12 = 12
    return str(h12) + ":" + pad2(mi) + ("AM" if h < 12 else "PM")


def fmt_daydate(u):
    ymd = civil_from_days(u // 86400)
    return (DAYS[(u // 86400 + 4) % 7] + " " + str(ymd[2]) + " " +
            MONTHS[ymd[1] - 1])


def fmt_wd(u):
    """'SUN 29'. Session times only publish within about a week, so the
    weekday plus the date is unambiguous without the month -- and the month
    is what pushed "SUN 29 NOV - VALENCIA" past the header and left the panel
    showing "VALE"."""
    return DAYS[(u // 86400 + 4) % 7] + " " + str(civil_from_days(u // 86400)[2])


def fmt_date(u):
    ymd = civil_from_days(u // 86400)
    return str(ymd[2]) + " " + MONTHS[ymd[1] - 1]


def countdown(secs):
    if secs <= 60:
        return "NOW"
    if secs >= 172800:
        return "IN " + str(secs // 86400) + "D"
    if secs >= 7200:
        return "IN " + str(secs // 3600) + "H"
    return "IN " + str(secs // 60) + "M"


# ------------------------------------------------------------------ drawing
def clip_words(c, text, font, maxw):
    """clip(), but backed up to the last whole word unless that costs more
    than 30% of what fit. "VALENCIA TEST" cut to "VALENCIA T" reads as a
    rendering bug; cut to "VALENCIA" it reads as a deliberate short name."""
    t = clip(c, text, font, maxw)
    if t == str(text):
        return t
    sp = t.rfind(" ")
    if sp > 0 and sp * 10 >= len(t) * 7:
        return t[:sp]
    return t


def clip(c, text, font, maxw):
    """Longest prefix that fits. text_fit shrinks the font instead and still
    draws when even its smallest option overflows, which is how a long name
    ends up running through whatever is beside it."""
    t = str(text)
    if c.text_width(t, font) <= maxw:
        return t
    for k in range(len(t), 0, -1):
        if c.text_width(t[:k], font) <= maxw:
            return t[:k]
    return ""


def fit(c, text, fonts, maxw):
    t = str(text)
    pick = fonts[len(fonts) - 1]
    for f in fonts:
        if c.text_width(t, f) <= maxw:
            pick = f
            break
    return [pick, clip(c, t, pick, maxw)]


def ink_on(bg):
    """Black or white, whichever the fill can carry. MotoGP red is only 73/255
    bright, so the house "black text on a chip" rule turned the brand chip
    into a smudge; anything under 140 takes white instead."""
    h = str(bg)
    if not h.startswith("#") or len(h) != 7:
        return "black"
    r = hexv(h[1:3])
    g = hexv(h[3:5])
    b = hexv(h[5:7])
    return "black" if (r * 299 + g * 587 + b * 114) // 1000 >= 140 else "white"


def hexv(two):
    v = 0
    for ch in two.upper().elems():
        d = -1
        if ch >= "0" and ch <= "9":
            d = ord(ch) - ord("0")
        elif ch >= "A" and ch <= "F":
            d = ord(ch) - ord("A") + 10
        if d < 0:
            return 0
        v = v * 16 + d
    return v


def rail(c, color):
    c.rect(0, 0, 1, 31, fill = color)


def team_plate(team, bike):
    """[background, ink] for a rider's number board, in their team's real
    colours."""
    t = str(team).upper()
    for row in TEAM_COLORS:
        if t.find(row[0]) >= 0:
            return [row[1], row[2]]
    b = str(bike).upper()
    for row in BIKE_COLORS:
        if b.find(row[0]) >= 0:
            return [row[1], ink_on(row[1])]
    return ["white", "black"]


def hex6(v):
    """The live feed hands back colours as bare 'e50000'. Anything that is not
    six hex digits is refused rather than drawn as a broken colour string."""
    t = str(v).strip().lower()
    if t.startswith("#"):
        t = t[1:]
    if len(t) != 6:
        return ""
    for ch in t.elems():
        if not ((ch >= "0" and ch <= "9") or (ch >= "a" and ch <= "f")):
            return ""
    return "#" + t


def plate(c, number, x, y, bg = "white", fg = "black", font = "5x7"):
    """A racing number board in the rider's team colours, the way a bike
    carries its number and the way the TV timing tower draws it. 8 px tall,
    so three stack inside y 8-31 without touching."""
    n = str(number)
    if n == "":
        n = "?"
    w = c.text_width(n, font) + 4
    c.round_rect(x, y - 1, x + w - 1, y + 6, 1, fill = bg)
    # The digit is centred on the box's true middle. `x + w // 2 + 1` put it
    # one pixel right of centre on every board in the app - 3px of pill on
    # the left and 1px on the right - which is invisible on a three-digit
    # board and makes a single-digit one look cut off, the number hard
    # against its own edge. w is text + 4, so the centre that gives 2px of
    # pill on each side is x + 2 + half the text.
    c.text(n, x + 2 + c.text_width(n, font) // 2, y + (1 if font == "4x5" else 0), font = font,
           color = fg, align = "center")
    return w


def vrule(c, x):
    c.rect(x, 9, x, 31, fill = STRUCT)


def entry(c, x, w, pos, number, name, bg, fg, y, pos_col, name_col,
          value = "", value_col = INK, value_font = "4x5"):
    """One rider in a grid cell: position, number board, surname, optional
    right-aligned value.

    EVERY x here is measured off the thing before it. An earlier version put
    the board at a fixed x + 6, which is correct for positions 1-9 and draws
    straight through the digits at 10, 11, 12 - a bug invisible on a top-six
    page and glaring on the one that starts at seventh. Rider numbers are
    1 to 3 digits too, so the name's start is equally un-guessable."""
    p = str(pos)
    c.text(p, x, y + 1, font = "4x5", color = pos_col)
    px = x + c.text_width(p, "4x5") + 2
    pw = plate(c, number, px, y, bg, fg, "4x5")
    nx = px + pw + 3
    vw = (c.text_width(value, value_font) + 4) if value != "" else 0
    avail = x + w - nx - vw
    if avail > 0:
        c.text(clip(c, name, "4x7", avail), nx, y, font = "4x7",
               color = name_col)
    if value != "":
        c.text(value, x + w - 1, y, font = value_font, color = value_col,
               align = "right")


def header(c, accent, chips, left, right, right_color = DIM):
    """Accent rail, one or more state chips, a clipped title, a right-hand
    meta slot, and the hairline that closes the band."""
    rail(c, accent)
    x = L
    for ch in chips:
        x += c.badge(ch[0], x, 0, color = ink_on(ch[1]), bg = ch[1],
                     font = "4x5") + 2
    x += 2
    rw = c.text_width(right, "4x5") if right != "" else 0
    if left != "":
        c.text(clip_words(c, left, "4x5", R - rw - 6 - x), x, 1,
               font = "4x5", color = INK)
    if right != "":
        c.text(right, R, 1, font = "4x5", color = right_color, align = "right")
    c.hline(L, 7, R - L + 1, STRUCT)


def card(c, head, sub, accent = OFFLINE, head_color = "#E8B04A"):
    """The one screen every failure and empty state shares."""
    c.rect(0, 0, c.width - 1, c.height - 1, fill = "#0B0C12")
    rail(c, accent)
    f = fit(c, head.upper(), NODATA_FONTS, R - L - 4)
    c.text(f[1], (L + R) // 2, 7 if f[0] == "10x16" else 10, font = f[0],
           color = head_color, align = "center")
    if sub != "":
        c.text(clip(c, sub.upper(), "4x5", R - L - 4), (L + R) // 2, 25,
               font = "4x5", color = "#6A7090", align = "center")


# --------------------------------------------------------------- the feeds
def jget(path, params, ttl, base = API):
    r = http.get(base + path, params = params, ttl_seconds = ttl)
    if r["status_code"] != 200:
        return None
    return r["json"]


def wday(y, m, d):
    return (days_from_civil(y, m, d) + 4) % 7


def first_sun(y, m):
    d = 1
    for _i in range(7):
        if wday(y, m, d) == 0:
            return d
        d += 1
    return 1


def nth_sun(y, m, n):
    return first_sun(y, m) + 7 * (n - 1)


def last_sun(y, m):
    dim = MDAYS[m - 1]
    if m == 2 and y % 4 == 0 and (y % 100 != 0 or y % 400 == 0):
        dim = 29
    d = dim
    for _i in range(7):
        if wday(y, m, d) == 0:
            return d
        d -= 1
    return dim


def utc_at(y, m, d, h):
    return days_from_civil(y, m, d) * 86400 + h * 3600


def zone_offset(ctx, t):
    """[seconds, ok] for the viewer's zone AT INSTANT t -- not at 'now'.

    The difference matters: in December this app is already counting down to
    a session in March, and taking today's offset would put that session an
    hour out for every zone that changes in between."""
    row = TZ_TABLE.get(str(ctx.inputs.get("timezone", "America/New_York")), None)
    if row == None:
        return [0, False]
    std = row[0]
    rule = row[1]
    y = civil_from_days(t // 86400)[0]
    dst = False
    if rule == "US":
        # 02:00 local standard in March, 02:00 local daylight in November.
        dst = (t >= utc_at(y, 3, nth_sun(y, 3, 2), 2) - std and
               t < utc_at(y, 11, nth_sun(y, 11, 1), 2) - std - 3600)
    elif rule == "EU":
        dst = (t >= utc_at(y, 3, last_sun(y, 3), 1) and
               t < utc_at(y, 10, last_sun(y, 10), 1))
    elif rule == "AU":
        # Southern hemisphere: DST runs across the new year, so the test is
        # "after October's switch OR before April's", not "between".
        dst = (t >= utc_at(y, 10, nth_sun(y, 10, 1), 2) - std or
               t < utc_at(y, 4, nth_sun(y, 4, 1), 3) - std - 3600)
    elif rule == "NZ":
        dst = (t >= utc_at(y, 9, last_sun(y, 9), 2) - std or
               t < utc_at(y, 4, nth_sun(y, 4, 1), 3) - std - 3600)
    return [std + 3600 if dst else std, True]


def want_category(ctx):
    v = str(ctx.inputs.get("category", "MotoGP")).upper().replace(" ", "")
    if v.startswith("MOTO2"):
        return "MOTO2"
    if v.startswith("MOTO3"):
        return "MOTO3"
    return "MOTOGP"


def get_seasons():
    j = jget("results/seasons", {}, 43200)
    if j == None or type(j) != "list" or len(j) == 0:
        return None
    return j


def season_id(seasons, year):
    for s in seasons:
        if num(dget(s, "year", 0), 0) == year:
            return str(dget(s, "id", ""))
    return ""


def cat_id(suuid, want):
    """Category UUIDs are issued per season, so this cannot be hard-coded."""
    j = jget("results/categories", {"seasonUuid": suuid}, 43200)
    if j == None or type(j) != "list" or len(j) == 0:
        return ""
    for cc in j:
        if str(dget(cc, "name", "")).upper().startswith(want):
            return str(dget(cc, "id", ""))
    return ""


def _ds(e):
    return str(dget(e, "date_start", "9999"))


def _sd(s):
    return str(dget(s, "date", "9999"))


def get_events(suuid):
    """The feed lists every grand prix and then every test, so this has to be
    sorted by date before anything can call one of them 'next'.

    None means the request failed; [] means the season really carries no
    events. Collapsing the two made every page blame the sport for an
    outage: when motogp.com's edge started refusing one of these paths,
    page one read SEASON OVER and page three read FIRST RACE STILL TO COME
    in the middle of a season that had just finished. A panel may say it
    cannot reach the feed; it may not invent a fact about the championship."""
    j = jget("results/events", {"seasonUuid": suuid}, 10800)
    if j == None:
        return None
    if type(j) != "list":
        return []
    return sorted(j, key = _ds)


def get_sessions(ev_id, cat):
    j = jget("results/sessions",
             {"eventUuid": ev_id, "categoryUuid": cat}, 900)
    if j == None or type(j) != "list":
        return []
    return sorted(j, key = _sd)


def get_standings(suuid, cat):
    """None means the request failed, [] that the table is genuinely empty.

    See get_events. SEASON HAS NOT STARTED is a claim about the sport, and
    it must not be what the panel says when the standings path is the thing
    that cannot be reached.

    v2 differs from the v1 path it replaces in three ways, and all three have
    to change together or the page draws an empty table rather than erroring:
    the parameters are `season` and `category` rather than `seasonUuid` and
    `categoryUuid`, a `type` is required (RIDER here; TEAM and CONSTRUCTOR
    are the other two it accepts), and the rows arrive under
    classification.rider rather than as classification itself."""
    j = jget("results/world-standings",
             {"season": suuid, "category": cat, "type": "RIDER"}, 900, API2)
    if j == None:
        return None
    cl = dget(dget(j, "classification", {}), "rider", [])
    return cl if type(cl) == "list" else []


def get_classification(sess_id):
    return jget("results/session/" + sess_id + "/classification",
                {"test": "false"}, 900)


def get_live(want):
    """The one feed with no parameters: whatever is on track right now, or the
    last session to run. It keeps serving a finished session for days, so the
    caller judges freshness from head.date itself."""
    r = http.get(API + "timing-gateway/livetiming-lite", ttl_seconds = 60)
    if r["status_code"] != 200 or r["json"] == None:
        return None
    j = r["json"]
    h = dget(j, "head", None)
    if h == None:
        return None
    cat = str(dget(h, "category", "")).upper().replace(" ", "")
    if not cat.startswith(want):
        return None
    return j


def live_days_old(h, ctx):
    d = str(dget(h, "date", ""))
    if len(d) != 10:
        return 999
    dd = num(d[0:2], -1)
    mm = num(d[3:5], -1)
    yy = num(d[6:10], -1)
    if dd < 1 or mm < 1 or yy < 2000:
        return 999
    today = days_from_civil(ctx.now.year, ctx.now.month, ctx.now.day)
    return today - days_from_civil(yy, mm, dd)


# ------------------------------------------------------------ feed -> words
SUFFIXES = ["JR", "JR.", "SR", "SR.", "II", "III", "IV"]


def surname(full):
    """Last word of a name, skipping a generational suffix.

    'Sean Dylan Kelly' -> 'KELLY'. The column is 60 px, so a full name clips
    to 'SEAN DYLAN' and loses the one word that identifies the rider. Taking
    the last word is right until the rider is a junior: MotoAmerica entered
    one as '... Jr' and the panel showed a number board next to the word JR,
    which names nobody. A suffix is a tail on the surname, never the surname.
    """
    t = str(full).upper().strip()
    if t == "":
        return "?"
    parts = [w for w in t.split(" ") if w != ""]
    for _ in range(3):      # Starlark has no while; a name carries at most
        if len(parts) > 1 and parts[len(parts) - 1] in SUFFIXES:
            parts = parts[:len(parts) - 1]
    return parts[len(parts) - 1] if len(parts) > 1 else parts[0]


def short_event(name):
    """'GRAND PRIX OF THE AMERICAS' -> 'AMERICAS'. The panel has room for the
    place, never for the sponsor's full title."""
    n = str(name).upper().strip()
    for p in ["GRAND PRIX OF THE ", "GRAND PRIX OF ", "GRANDE PREMIO DE ",
              "GRAN PREMIO DE LA ", "GRAN PREMIO DE ", "GRAN PREMI DE ",
              "GRAND PRIX DE ", "MOTOGP OF "]:
        if n.startswith(p):
            return n[len(p):]
    if n.endswith(" GRAND PRIX"):
        n = n[:len(n) - 11]
    if n.endswith(" TEST"):
        # The chip already says TEST; "TEST SEPANG TEST" is not a headline.
        n = n[:len(n) - 5].strip()
    return n


def session_chip(stype, number):
    """[label, colour]. Short enough for a badge, coloured so the state reads
    before the word does."""
    t = str(stype).upper()
    n = num(number, 0)
    if t == "RAC":
        return ["RACE", MGP_RED]
    if t == "SPR":
        return ["SPRINT", "#FF8C00"]
    if t == "Q":
        return ["Q" + str(n) if n > 0 else "QUAL", "amber"]
    if t == "WUP":
        return ["WARMUP", "#78DCFF"]
    if t == "PR":
        return ["PRAC", GREYCHIP]
    if t == "FP":
        return ["FP" + str(n) if n > 0 else "FP", GREYCHIP]
    if t == "":
        return ["SESSION", GREYCHIP]
    return [t[:6], GREYCHIP]


def cat_chip(want):
    if want == "MOTO2":
        return ["MOTO2", "#78DCFF"]
    if want == "MOTO3":
        return ["MOTO3", "#FF8C00"]
    return ["MOTOGP", MGP_RED]


def race_lap(j):
    """'LAP 12/27' while a race is running. Practice and qualifying are timed
    rather than counted, so they report no lap total and this returns nothing
    - the hero stays on the word LIVE instead of inventing a lap number."""
    total = num(dget(dget(j, "head", {}), "num_laps", 0), 0)
    if total <= 0:
        return ""
    rd = dget(j, "rider", {})
    best = 0
    if type(rd) == "dict":
        for k in rd:
            n = num(dget(rd[k], "num_lap", 0), 0)
            if n > best:
                best = n
    if best <= 0:
        return ""
    cur = best + 1
    return "LAP " + str(total if cur > total else cur) + "/" + str(total)


def season_plan(ctx, want):
    """Which season the calendar comes from, and that season's category id.

    The API's `current` flag flips to the new season the moment the old one
    ends, and the new season then contains nothing but preseason tests for
    weeks -- so `current` cannot be used to find either the calendar or the
    championship. The calendar year is used instead."""
    ss = get_seasons()
    if ss == None:
        return None
    yr = ctx.now.year
    sid = season_id(ss, yr)
    if sid == "":
        return None
    return {"seasons": ss, "year": yr, "sid": sid, "cat": cat_id(sid, want)}


def day_of(iso):
    """'2026-11-29...' -> days since the epoch, or -1."""
    k = ymd_key(iso)
    if k <= 0:
        return -1
    return days_from_civil(k // 10000, (k // 100) % 100, k % 100)


def today_days(ctx):
    return days_from_civil(ctx.now.year, ctx.now.month, ctx.now.day)


def weekend_on(evs, ctx):
    """True from an event's first day to the day after its last. Outside that
    window the live feed cannot be fresh enough to draw, so it is not asked:
    the three pages share one render's budget of 8 uncached requests."""
    t = today_days(ctx)
    for e in evs:
        a = day_of(dget(e, "date_start", ""))
        b = day_of(dget(e, "date_end", ""))
        if a >= 0 and b >= 0 and a <= t and t <= b + 1:
            return True
    return False


def races_of(evs):
    return [e for e in evs if not dget(e, "test", False)]


# ---------------------------------------------------------- page 1: splash
# One ground per class, so the break page answers both "which of the two moto
# apps is this" and "which class is it set to" from across the room.
# [ground top, ground bottom, class accent, type shadow]
SPLASH_SKINS = {
    "MOTOGP": ["#D4001F", "#4E000E", "#FF4D66", "#3A000B"],
    "MOTO2": ["#0E6E8C", "#042430", "#78DCFF", "#03202B"],
    "MOTO3": ["#A85400", "#301700", "#FF8C00", "#2A1400"],
}


def splash(c, ctx):
    """The break page, and the only page here that makes no request at all.

    It exists to be told apart from moto-america's splash on a scroll that
    carries both. That one is a flat navy ground with a stacked two-line
    wordmark, a colour bike sprite at the left and a chequered flag at the
    right; this one shares none of those - a class-coloured gradient, a
    single line of 19x28, and a speed trail. The bike sprite page two uses is
    drawn mostly in MGP_RED and would sink into this ground, which is the
    second reason it is not here.

    The wordmark carries the class rather than the brand, so a panel set to
    Moto2 reads MOTO2. That costs nothing - Moto2 and Moto3 are MotoGP
    classes, so naming the class names the championship either way - and it
    saves a chip. MOTOGP measures 119 px in 19x28_bold and MOTO2/MOTO3 99, so
    the trail is right-aligned to R rather than chased off the end of the
    text, which would leave the short names looking unfinished."""
    c.clear()
    name = want_category(ctx)
    skin = SPLASH_SKINS.get(name, SPLASH_SKINS["MOTOGP"])
    c.gradient_rect(0, 0, 191, 31, skin[0], skin[1], horizontal = False)

    # Drawn twice, shadow down-right: one pixel is enough to lift the letters
    # off a ground this saturated and makes the line read as a mark.
    c.text(name, L + 1, 2, font = "19x28_bold", color = skin[3])
    c.text(name, L, 1, font = "19x28_bold", color = INK)

    # Three leaning strokes, darkest at the back: the ground's own top tone,
    # then the class accent, then white at the front.
    trail = [skin[0], skin[2], INK]
    for i in range(3):
        x = R - 28 + i * 9
        for t in range(3):
            c.line(x + t, 26, x + t + 8, 5, trail[i])


# ----------------------------------------------------- page 2: next thing
def round(c, ctx):
    c.clear()
    want = want_category(ctx)
    plan = season_plan(ctx, want)
    if plan == None:
        card(c, "NO MOTOGP DATA", "CHECK THE PANEL CONNECTION")
        return

    today = ctx.now.year * 10000 + ctx.now.month * 100 + ctx.now.day
    evs = get_events(plan["sid"])
    if evs == None:
        card(c, "NO MOTOGP DATA", "CHECK THE PANEL CONNECTION")
        return
    upcoming = [e for e in evs
                if ymd_key(dget(e, "date_end", "")) >= today]
    if len(upcoming) <= 1:
        # Late in the year the remaining calendar lives in the next season,
        # which is where the December tests are filed too.
        nid = season_id(plan["seasons"], plan["year"] + 1)
        if nid != "":
            nxt = get_events(nid)
            if nxt != None:
                upcoming = upcoming + [
                    e for e in nxt
                    if ymd_key(dget(e, "date_end", "")) >= today]
    if len(upcoming) == 0:
        card(c, "SEASON OVER", "NEXT CALENDAR NOT PUBLISHED YET",
             accent = "#78DCFF", head_color = "#78DCFF")
        return

    ev = upcoming[0]
    chip = None
    start = -1

    # Session times only exist once an event is imminent; an event six weeks
    # out returns an empty list, which is the signal to drop to day level.
    # Only asked for within three days of a race weekend: before that the
    # feed has no times to give, and the request would come out of the
    # render's budget of 8 that the other pages need.
    sess = []
    ds = day_of(dget(ev, "date_start", ""))
    if not dget(ev, "test", False) and ds >= 0 and \
       ds - today_days(ctx) <= 3:
        sess = get_sessions(str(dget(ev, "id", "")), plan["cat"])
    for s in sess:
        u = iso_to_unix(dget(s, "date", ""))
        done = str(dget(s, "status", "")).upper() == "FINISHED"
        if u > 0 and not done and u > ctx.now.unix - 5400:
            chip = session_chip(dget(s, "type", ""), dget(s, "number", 0))
            start = u
            break
    if start < 0 and len(sess) > 0 and len(upcoming) > 1:
        ev = upcoming[1]        # this one has run; the next is day level only

    name = short_event(dget(ev, "name", ""))
    if chip == None:
        chip = ["TEST", GREYCHIP] if dget(ev, "test", False) \
               else ["ROUND", "#78DCFF"]

    off = zone_offset(ctx, start if start > 0 else ctx.now.unix)
    if start > 0:
        local = start + off[0]
        hero = fmt_clock(local)
        left = fmt_wd(local) + " - " + name
        meta = countdown(start - ctx.now.unix)
    else:
        day = iso_to_unix(str(dget(ev, "date_end", "")) + "T12:00")
        if day < 0:
            card(c, "NO SCHEDULE", "MOTOGP HAS NOT PUBLISHED DATES")
            return
        off = zone_offset(ctx, day)
        hero = fmt_date(day + off[0])
        country = str(dget(dget(ev, "country", {}), "name", "")).upper()
        left = (name + " - " + country) if country != "" and country != name                else name
        meta = countdown(day - ctx.now.unix)

    # A session whose scheduled start has passed and which the calendar has
    # not marked FINISHED is on track right now. The schedule is the signal,
    # not the timing feed's status code - that code is undocumented, and
    # guessing it wrong would put a green LIVE on a session yet to start.
    # The feed is used only for the lap count, which nothing else carries.
    if start > 0 and not off[1]:
        # An unrecognised zone leaves the hero in UTC. Saying so inside the
        # hero keeps it from colliding with it, which a separate corner label
        # did at 16x20.
        hero = hero + " UTC"

    live_now = start > 0 and start <= ctx.now.unix
    hero_col = INK
    if live_now:
        hero_col = LIVE
        hero = "LIVE"
        left = name          # mid-session the day is noise; the place is not
        meta = "ON TRACK"
        lv = get_live(want)
        if lv != None and live_days_old(dget(lv, "head", {}), ctx) <= 0:
            lap = race_lap(lv)
            if lap != "":
                hero = lap

    accent = LIVE if live_now else MGP_RED
    header(c, accent, [cat_chip(want), chip], left, meta,
           LIVE if live_now else "amber")
    c.sprite(BIKE, L, 11, legend = BIKE_LEGEND)
    f = fit(c, hero, ["16x20", "10x16", "6x8"], R - 56)
    c.text(f[1], (56 + R) // 2, 10 if f[0] == "16x20" else 13, font = f[0],
           color = hero_col, align = "center")


# --------------------------------------------------------- page 3: the title
def title(c, ctx):
    c.clear()
    want = want_category(ctx)
    plan = season_plan(ctx, want)
    if plan == None:
        card(c, "NO MOTOGP DATA", "CHECK THE PANEL CONNECTION")
        return

    # Before the season's first race the table is empty, so skip asking for
    # it (the calendar is already cached by page one).
    evs = get_events(plan["sid"])
    raced = evs == None or len([
        e for e in races_of(evs)
        if str(dget(e, "status", "")).upper() == "FINISHED"]) > 0
    rows = get_standings(plan["sid"], plan["cat"]) \
        if plan["cat"] != "" and raced else []
    year = plan["year"]
    failed = rows == None
    if failed:
        rows = []
    if len(rows) == 0:
        # A season that has not raced yet has an empty table; the championship
        # people still care about in January is last year's.
        pid = season_id(plan["seasons"], year - 1)
        if pid != "":
            pcat = cat_id(pid, want)
            if pcat != "":
                prev = get_standings(pid, pcat)
                if prev == None:
                    failed = True
                elif len(prev) > 0:
                    rows = prev
                    year = year - 1
    if len(rows) == 0:
        if failed:
            card(c, "NO MOTOGP DATA", "CHECK THE PANEL CONNECTION")
        else:
            card(c, "NO STANDINGS", "SEASON HAS NOT STARTED",
                 accent = "#78DCFF", head_color = "#78DCFF")
        return

    header(c, "amber", [["CHAMPIONSHIP", "amber"]],
           str(year) + " " + cat_chip(want)[0], "PTS")

    # Two columns of three. The catalog's dense sports pages (nascar-companion,
    # nhl-west-wildcard-standings) all put six entries on a 192 rather than
    # three, and a championship top three hides exactly the riders a fan is
    # checking on.
    CW = 87
    COLS = [L, L + CW + 4]
    vrule(c, L + CW + 2)
    for i in range(6):
        if i >= len(rows):
            break
        r = rows[i]
        rider = dget(r, "rider", {})
        pts = pts_str(dget(r, "points", 0))
        # v2 gives the team as a plain string. Page 3 still reads the v1
        # classification feed, where it is a nested object - the two are not
        # interchangeable, so they are not shared.
        pc = team_plate(str(dget(r, "team_name", "")),
                        dget(dget(r, "constructor", {}), "name", ""))
        x = COLS[i // 3]
        y = 9 + (i % 3) * 8
        entry(c, x, CW, num(dget(r, "position", i + 1), i + 1),
              dget(rider, "number", "?"),
              surname(dget(rider, "full_name", "")),
              pc[0], pc[1], y,
              "amber" if i == 0 else DIM,
              INK if i == 0 else SOFT,
              pts, INK if i == 0 else SOFT)


# ----------------------------------------------------- page 4: what happened
def result(c, ctx):
    c.clear()
    want = want_category(ctx)

    plan = season_plan(ctx, want)
    if plan == None:
        card(c, "NO MOTOGP DATA", "CHECK THE PANEL CONNECTION")
        return

    cat = plan["cat"]
    evs = get_events(plan["sid"])
    if evs == None:
        card(c, "NO MOTOGP DATA", "CHECK THE PANEL CONNECTION")
        return

    if weekend_on(evs, ctx):
        live = get_live(want)
        if live != None and live_days_old(dget(live, "head", {}), ctx) <= 1:
            draw_live(c, live, cat_chip(want)[0])
            return
    done = [e for e in races_of(evs)
            if str(dget(e, "status", "")).upper() == "FINISHED"]
    if len(done) == 0:
        pid = season_id(plan["seasons"], plan["year"] - 1)
        if pid != "":
            cat = cat_id(pid, want)
            pevs = get_events(pid)
            if pevs == None:
                card(c, "NO MOTOGP DATA", "CHECK THE PANEL CONNECTION")
                return
            done = [e for e in races_of(pevs)
                    if str(dget(e, "status", "")).upper() == "FINISHED"]
    if len(done) == 0 or cat == "":
        card(c, "NO RESULTS YET", "FIRST RACE STILL TO COME",
             accent = "#78DCFF", head_color = "#78DCFF")
        return

    ev = done[len(done) - 1]
    sess = get_sessions(str(dget(ev, "id", "")), cat)
    race = None
    for s in sess:
        if str(dget(s, "type", "")).upper() == "RAC":
            race = s
    if race == None:
        for s in sess:
            if str(dget(s, "type", "")).upper() == "SPR":
                race = s
    if race == None:
        card(c, "NO RESULT", "RACE CLASSIFICATION UNAVAILABLE")
        return

    res = get_classification(str(dget(race, "id", "")))
    cl = dget(res, "classification", [])
    if type(cl) != "list" or len(cl) == 0:
        card(c, "NO RESULT", "RACE CLASSIFICATION UNAVAILABLE")
        return

    fl = ""
    recs = dget(res, "records", [])
    if type(recs) == "list":
        for rec in recs:
            if str(dget(rec, "type", "")) == "fastestLap":
                fl = str(dget(dget(rec, "bestLap", {}), "time", ""))
                break
    kind = " SPRINT" if str(dget(race, "type", "")).upper() == "SPR" else " RACE"
    label = cat_chip(want)[0] + kind
    header(c, "#78DCFF",
           [[clip_words(c, short_event(dget(ev, "name", "")), "4x5", 48),
             "#78DCFF"]],
           label, ("FL " + fl) if fl != "" else "", PURPLE)
    podium(c, cl, False)


def short_time(t):
    """'40:46.900' -> '40:46.9', but only for a race time.

    A race time carries mm:ss and a leader's reference lap carries m'ss, and
    both are wider than the column. GAPS are never touched: thousandths are
    what separate the field in this sport, and an early version rounded a
    0.125 gap to 0.1, which threw the result away."""
    v = str(t)
    dot = v.rfind(".")
    if dot < 0:
        return v
    if v.find(":") >= 0:
        return v[:dot + 2] if len(v) - dot > 2 else v      # race time: tenths
    if v.find("'") >= 0:
        return v[:dot + 3] if len(v) - dot > 3 else v      # lap time: hundredths
    return v                                               # a gap: untouched


def podium(c, cl, live_row):
    """Six finishers in three columns of two, the shape nascar-companion uses
    on this width. Shared by the finished-race page and the live page so the
    panel does not change grammar mid-weekend."""
    POD = ["amber", "white", "#FF8C00", DIM, DIM, DIM]
    CW = 87
    COLS = [L, L + CW + 4]
    vrule(c, L + CW + 2)
    for i in range(6):
        if i >= len(cl):
            break
        r = cl[i]
        if live_row:
            # The live feed states each rider's team colour itself, so no
            # lookup is needed and a brand-new team is still correct.
            bg = hex6(dget(r, "color", ""))
            fg = hex6(dget(r, "text_color", ""))
            if bg == "":
                pc = team_plate(dget(r, "team_name", ""),
                                dget(r, "bike_name", ""))
                bg = pc[0]
                fg = pc[1]
            if fg == "":
                fg = ink_on(bg)
            n = dget(r, "rider_number", "?")
            nm = str(dget(r, "rider_surname", "")).upper()
            pos = num(dget(r, "pos", i + 1), i + 1)
            val = str(dget(r, "lap_time", ""))
            if i > 0:
                g = str(dget(r, "gap_first", ""))
                val = g if g != "" else val
        else:
            rider = dget(r, "rider", {})
            pc = team_plate(dget(dget(r, "team", {}), "name", ""),
                            dget(dget(r, "constructor", {}), "name", ""))
            bg = pc[0]
            fg = pc[1]
            n = dget(rider, "number", "?")
            nm = surname(dget(rider, "full_name", ""))
            pos = num(dget(r, "position", i + 1), i + 1)
            val = str(dget(r, "time", ""))
            if i > 0:
                val = str(dget(dget(r, "gap", {}), "first", ""))
        entry(c, COLS[i // 3], CW, pos, n, nm, bg, fg,
              9 + (i % 3) * 8, POD[i], INK if i < 3 else SOFT,
              short_time(val), INK if i == 0 else SOFT)


def _pos(row):
    return num(dget(row, "pos", 99), 99)


def draw_live(c, j, cls):
    h = dget(j, "head", {})
    rd = dget(j, "rider", {})
    rows = []
    if type(rd) == "dict":
        for k in rd:
            p = num(dget(rd[k], "pos", 0), 0)
            if p >= 1 and p <= 6:
                rows.append(rd[k])
        rows = sorted(rows, key = _pos)

    running = str(dget(h, "session_status_id", "")).upper() != "F"
    accent = LIVE if running else "#78DCFF"
    sess = str(dget(h, "session_shortname", "")).upper()
    ev = clip_words(c, short_event(dget(h, "event_tv_name", "")), "4x5", 48)
    laps = num(dget(h, "num_laps", 0), 0)
    meta = "LIVE" if running else "FINISHED"
    if running and laps > 0:
        meta = "LIVE - " + str(laps) + " LAPS"
    header(c, accent, [[ev if ev != "" else "MOTOGP", accent]],
           (cls + " " + sess) if sess != "" else cls, meta,
           LIVE if running else DIM)

    if len(rows) == 0:
        c.text("NO TIMING YET", (L + R) // 2, 17, font = "6x8", color = DIM,
               align = "center")
        return
    podium(c, rows, True)
