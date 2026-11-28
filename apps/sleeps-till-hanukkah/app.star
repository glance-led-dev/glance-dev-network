# Sleeps Till Hanukkah for a Glance SCROLL panel (192x32).
#
# DESIGN. One composition, three jobs. On the left a big nine-branch menorah
# stands waiting: before Hanukkah its candles are cream and unlit, and the
# moment the first night arrives they are genuinely lit, one more every night,
# right to left, with the shamash always burning. In the middle the hero is the
# number (16x20), a unit word beside it and "TIL HANUKKAH" under it. On the
# right a Star of David drawn as two interlaced outline triangles keeps watch
# over a few dim stars. Black ground throughout, one gold and one blue.
#
# During the eight nights the middle reads "3RD NIGHT" over
# "HAPPY HANUKKAH", and the star turns gold.
#
# Hanukkah has no fixed Gregorian date (it is 25 Kislev on a lunisolar
# calendar), so HANUKKAH below is a table of published first-night dates for
# 2025-2050, the same approach as the catalog's chinese-holidays app. Past 2050
# the 19-year Metonic cycle repeats the Gregorian date to within a day, so old
# entries are reused. The date is worked out in the reader's own time zone so
# the count rolls at their midnight. No network, no error screen.

# ---- geometry ---------------------------------------------------------------
EDGEL = 8            # the app's outer edges keep 8 px clear
EDGER = 183

MEN_X = 8            # menorah art is 34 wide, x 8..41
MEN_Y = 1            # and runs y 1..30
DIV_X = 47           # hairline between menorah and the text zone
ZONEL = 53           # text zone is x 53..149 (97 px)
ZONER = 149
ZONEC = (ZONEL + ZONER) // 2
STAR_CX = 167        # star is 25 px wide: x 155..179
STAR_CY = 15

# ---- palette -----------------------------------------------------------------
GOLD = "#FFD23F"
DGOLD = "#B8860B"
CREAM = "#E9DDB5"    # unlit candle wax
CREAMSH = "#A89C74"  # unlit wax shadow
FLAME = "#FF9A3C"
FLAMECORE = "#FFF1A8"
BLUE = "#3A7BFF"
DBLUE = "#1B3C8C"
LABEL = "#9CB4D8"
WHITE = "white"

# ---- menorah (drawn from a profile so it is symmetric by construction) -------
# Candle k runs -4..4; k = 0 is the shamash in the middle, standing higher.
# Each candle is 2 px wide on a 4 px pitch, so the art is 34 px wide.
PITCH = 4
CX = MEN_X + 16      # x of the stem's left pixel (stem is 2 px wide: CX, CX+1)
ARMY = 24            # y of the bowl's lowest point
HOLDY = 15           # y of the cup under every side candle
SHAMY = 11           # y of the cup under the shamash

# Night n lights these side candles; k is signed so the right side lights first.
NIGHT_ORDER = [4, 3, 2, 1, -1, -2, -3, -4]

def menorah(c, night):
    lit = NIGHT_ORDER[:night]
    # the bowl: a parabola from the stem out to the outermost cup, 2 px thick
    for dx in range(-16, 18):
        y = ARMY - (dx * dx * 9 + 128) // 256
        c.pixel(CX + dx, y, GOLD)
        c.pixel(CX + dx, y + 1, DGOLD)
        c.pixel(CX + 1 + dx, y, GOLD)
        c.pixel(CX + 1 + dx, y + 1, DGOLD)
    # stem and foot
    c.rect(CX, ARMY, CX + 1, 28, fill = GOLD)
    c.rect(CX - 4, 29, CX + 5, 29, fill = GOLD)
    c.rect(CX - 6, 30, CX + 7, 30, fill = DGOLD)
    # the nine uprights, cups and candles
    for k in range(-4, 5):
        x = CX + 1 + k * PITCH - 1 if k >= 0 else CX + k * PITCH
        hy = SHAMY if k == 0 else HOLDY
        arm_dx = x - CX
        ay = ARMY - (arm_dx * arm_dx * 9 + 128) // 256
        # upright from the bowl up to the cup
        for y in range(hy, ay + 1):
            c.pixel(x, y, GOLD)
            c.pixel(x + 1, y, GOLD)
        c.rect(x - 1, hy, x + 2, hy, fill = GOLD)      # the cup, a little wider
        # the candle: 6 tall, cream, shaded on its right column
        top = hy - 6
        is_lit = night > 0 and (k == 0 or (k in lit))
        c.rect(x, top, x, hy - 1, fill = CREAM)
        c.rect(x + 1, top, x + 1, hy - 1, fill = CREAMSH)
        if is_lit:
            c.pixel(x, top - 1, FLAMECORE)
            c.pixel(x + 1, top - 1, FLAME)
            c.pixel(x, top - 2, FLAME)
            c.pixel(x + 1, top - 2, FLAME)
        else:
            c.pixel(x, top - 1, "#5A5A66")              # a cold wick

# ---- Star of David: two interlaced outline triangles -------------------------
def star(c, col, glint):
    cx = STAR_CX
    cy = STAR_CY
    r = 12
    dx = 10
    h = 6
    for t in range(2):
        # t == 0: apex up; t == 1: apex down
        s = -1 if t == 0 else 1
        ax, ay = cx, cy + s * r
        bx, by = cx - dx, cy - s * h
        qx, qy = cx + dx, cy - s * h
        c.line(ax, ay, bx, by, col)
        c.line(ax, ay, qx, qy, col)
        c.line(bx, by, qx, qy, col)
        # a second pass one pixel inward so the strokes are 2 px thick
        c.line(ax, ay - s, bx + 1, by, col)
        c.line(ax, ay - s, qx - 1, qy, col)
        c.line(bx, by + (1 if s < 0 else -1), qx, qy + (1 if s < 0 else -1), col)
    c.pixel(cx, cy - r, glint)

# a few dim stars so the right zone feels like a night sky
SKY = [(151, 4), (184 - 3, 6), (153, 26), (181, 24), (186 - 3, 14), (150, 15)]

def sky(c):
    for p in SKY:
        c.pixel(p[0], p[1], "#3A4A78")

# ---- pages -------------------------------------------------------------------
def unit_word(unit, n):
    if unit == "DAYS":
        return "DAY" if n == 1 else "DAYS"
    if unit == "NIGHTS":
        return "NIGHT" if n == 1 else "NIGHTS"
    return "SLEEP" if n == 1 else "SLEEPS"

def countdown(c, ctx):
    c.fill("black")
    accent = ctx.inputs.get("accent", "#3A7BFF")
    unit = str(ctx.inputs.get("unit", "SLEEPS")).strip().upper()
    phase, val = hanukkah_nights(ctx)

    c.vline(DIV_X, 6, 20, "#1B2A52")
    sky(c)

    if phase == "during":
        menorah(c, val)
        star(c, GOLD, WHITE)
        # 4 / TH over NIGHT: the ordinal's suffix rides small beside the digit
        n = str(val)
        suf = ["ST", "ND", "RD", "TH", "TH", "TH", "TH", "TH"][val - 1]
        numw = c.text_width(n, "16x20")
        wordw = c.text_width("NIGHT", "5x7")
        x0 = ZONEC - (numw + 3 + wordw) // 2
        c.text(n, x0, 2, font = "16x20", color = "white")
        c.text(suf, x0 + numw + 3, 4, font = "5x7", color = "white")
        c.text("NIGHT", x0 + numw + 3, 13, font = "5x7", color = LABEL)
        c.text("HAPPY HANUKKAH", ZONEC, 24, font = "5x7", color = accent, align = "center")
        return

    menorah(c, 0)
    star(c, accent, WHITE)
    n = str(val)
    word = unit_word(unit, val)
    numw = c.text_width(n, "16x20")
    wordw = c.text_width(word, "5x7")
    x0 = ZONEC - (numw + 4 + wordw) // 2
    c.text(n, x0, 2, font = "16x20", color = "white")
    c.text(word, x0 + numw + 4, 8, font = "5x7", color = LABEL)
    c.text("TIL HANUKKAH", ZONEC, 24, font = "6x8", color = accent, align = "center")

# ---- date arithmetic -------------------------------------------------------
def days_from_civil(y, m, d):
    """Days since 1970-01-01 (Howard Hinnant's algorithm)."""
    yy = y - 1 if m <= 2 else y
    era = (yy if yy >= 0 else yy - 399) // 400
    yoe = yy - era * 400
    doy = (153 * (m + (-3 if m > 2 else 9)) + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def civil_from_days(z):
    zz = z + 719468
    era = (zz if zz >= 0 else zz - 146096) // 146097
    doe = zz - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + (3 if mp < 10 else -9)
    return [y + 1 if m <= 2 else y, m, d]

def weekday(z):
    """0 = Monday .. 6 = Sunday. Day 0 (1970-01-01) was a Thursday."""
    return (z + 3) % 7

# ---- time zones ------------------------------------------------------------
# ctx.now is UTC. A countdown that rolls over at 7 PM in New York is wrong for
# someone checking the panel before bed, so the reader picks their city and the
# offset (daylight saving included) is worked out here, with no network call.
# Same table and rules as the catalog's other zone-aware apps.
#
# zone -> [standard offset in minutes, DST rule]
#   0 none  1 United States  2 Europe  3 Australia (southern)
#   4 New Zealand  5 Egypt  6 Israel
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

def nth_sunday(y, m, n):
    """Day of the month of the nth Sunday, or the last one when n is -1."""
    if n == -1:
        last = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][m - 1]
        if m == 2 and y % 4 == 0 and (y % 100 != 0 or y % 400 == 0):
            last = 29
        return last - ((weekday(days_from_civil(y, m, last)) + 1) % 7)
    first = 1 + ((6 - weekday(days_from_civil(y, m, 1))) % 7)
    return first + 7 * (n - 1)

def last_dow(y, m, dow):
    """Day of the month of the last given weekday (0 = Monday)."""
    last = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][m - 1]
    if m == 2 and y % 4 == 0 and (y % 100 != 0 or y % 400 == 0):
        last = 29
    return last - ((weekday(days_from_civil(y, m, last)) - dow) % 7)

def _utcmin(y, m, d, hh):
    return days_from_civil(y, m, d) * 1440 + hh * 60

def zone_offset_at(zone, t):
    """Minutes east of UTC for `zone` at the UTC instant `t` (minutes since
    the epoch). Every comparison is done in UTC so the local-time
    discontinuity at a changeover never has to be reasoned about."""
    z = TZ[zone] if zone in TZ else TZ["UTC"]
    std, rule = z[0], z[1]
    if rule == 0:
        return std
    y = civil_from_days(t // 1440)[0]
    if rule == 1:
        start = _utcmin(y, 3, nth_sunday(y, 3, 2), 2) - std
        end = _utcmin(y, 11, nth_sunday(y, 11, 1), 2) - std - 60
        return std + 60 if t >= start and t < end else std
    if rule == 2:
        start = _utcmin(y, 3, nth_sunday(y, 3, -1), 1)
        end = _utcmin(y, 10, nth_sunday(y, 10, -1), 1)
        return std + 60 if t >= start and t < end else std
    if rule == 5:
        start = _utcmin(y, 4, last_dow(y, 4, 4), 0) - std
        end = _utcmin(y, 10, last_dow(y, 10, 4), 0) - std - 60
        return std + 60 if t >= start and t < end else std
    if rule == 6:
        start = _utcmin(y, 3, nth_sunday(y, 3, -1) - 2, 2) - std
        end = _utcmin(y, 10, nth_sunday(y, 10, -1), 2) - std - 60
        return std + 60 if t >= start and t < end else std
    # Southern hemisphere: summer straddles New Year, so the test is inverted.
    m0 = 10 if rule == 3 else 9
    n0 = 1 if rule == 3 else -1
    start = _utcmin(y, m0, nth_sunday(y, m0, n0), 2) - std
    end = _utcmin(y, 4, nth_sunday(y, 4, 1), 3) - std - 60
    return std if t >= end and t < start else std + 60

def local_today(ctx):
    """[y, m, d] on the reader's wall clock."""
    zone = str(ctx.inputs.get("timezone", "America/New_York")).strip()
    mins = ctx.now.unix // 60 + zone_offset_at(zone, ctx.now.unix // 60)
    return civil_from_days(mins // 1440)

# ---- Hanukkah dates ---------------------------------------------------------
# year -> [month, day] of the first night (the evening 25 Kislev begins).
# Sourced from published Hebrew-calendar conversions (Hebcal/Chabad) for every
# year 2025-2050, since there is no closed-form conversion accurate to a
# single day. Beyond 2050 the table is reused 19 years at a time (see the
# comment at the top of the file).
HANUKKAH = {
    2025: [12, 14],
    2026: [12, 4],
    2027: [12, 24],
    2028: [12, 12],
    2029: [12, 2],
    2030: [12, 21],
    2031: [12, 9],
    2032: [11, 27],
    2033: [12, 16],
    2034: [12, 6],
    2035: [12, 25],
    2036: [12, 13],
    2037: [12, 2],
    2038: [12, 21],
    2039: [12, 11],
    2040: [11, 29],
    2041: [12, 17],
    2042: [12, 7],
    2043: [12, 26],
    2044: [12, 14],
    2045: [12, 3],
    2046: [12, 23],
    2047: [12, 12],
    2048: [11, 29],
    2049: [12, 19],
    2050: [12, 9],
}
HANUKKAH_MIN = 2025
HANUKKAH_MAX = 2050

def hanukkah_first(y):
    """[month, day] of the first night of Hanukkah in Gregorian year y."""
    # Starlark has no while loop; the table spans 26 years, so at most two
    # 19-year hops in either direction reaches any plausible input year.
    yy = y
    for _ in range(6):
        if yy > HANUKKAH_MAX:
            yy -= 19
        elif yy < HANUKKAH_MIN:
            yy += 19
        else:
            break
    return HANUKKAH[yy]

def hanukkah_nights(ctx):
    """["before", sleeps-left] or ["during", night-number 1-8], from the
    reader's local date. Hanukkah can start in late November, and in years
    like 2035 it runs past New Year's, so the year on either side of today is
    checked, not just today's own calendar year."""
    t = local_today(ctx)
    today = days_from_civil(t[0], t[1], t[2])
    starts = []
    for y in [t[0] - 1, t[0], t[0] + 1]:
        md = hanukkah_first(y)
        starts.append(days_from_civil(y, md[0], md[1]))
    for start in starts:
        if start <= today and today <= start + 7:
            return ["during", today - start + 1]
    nxt = starts[2]
    for start in starts:
        if start > today and start < nxt:
            nxt = start
    return ["before", nxt - today]
