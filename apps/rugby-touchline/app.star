"""Rugby union on a 192x32 panel.

Four pages, one question each. A floodlit-ground splash that says which
competition is loaded, the match that matters right now, the top of the league table, and
the rows either side of that competition's own play-off line.

The table is the reason this app exists. A rugby table is not won and lost:
it is four points for a win, two for a draw, one more for scoring four tries
and one more for losing inside seven, and points difference breaks every tie.
So the four numeric columns are P / PD / BP / PTS rather than P / W / D / L -
wins come back as roughly (PTS - BP) / 4 because draws are rare, while
nothing on the panel recovers points difference. Nothing else in the catalog
draws either column.

Fourth place means something different in each of these, so page 4 is built
around the competition's own cutoff rather than a fixed 4-6: the Premiership
takes four into the play-offs, the Top 14 and Super Rugby six, the URC eight
of sixteen, and the Six Nations has none at all.

Seven competitions. Five publish a table; ESPN stopped filling Major League
Rugby's after 2024 and never filled URBA's. Rather than special-case those
two, the table pages fall back to recent results whenever the standings come
back empty - which also means the app degrades gracefully if ESPN drops
another competition's table next season instead of showing six blank rows.
"""

# ------------------------------------------------------------------ palette
INK = "#F4F7FF"
SOFT = "#A8B2C4"          # subordinate data
DIM = "#6E7A94"           # labels only
LIVE = "#4ADE80"          # reserved for a match that is actually on
STRUCT = "#2A2F3C"        # hairlines
GROUND = "#070A10"
BAND = "#141A26"          # header band

# Splash only - the broadcast identity page. These are the reference
# artwork's colours rather than the rest of the app's, which are tuned for
# reading numbers rather than for looking like a title sequence.
SKY_A = "#152E4D"         # sky at the roofline
SKY_B = "#050A15"         # sky at the stands
CROWD = "#0A1120"
CROWD_LIT = "#2E4066"
TURF_A = "#1E6B3C"
TURF_B = "#14472A"
TURF_LINE = "#7A9A86"     # pitch markings, in perspective
LAMP_HI = "#B8E6FF"
LAMP_LO = "#72BBF4"
POST = "#C3CEDD"         # dimmer than the ball: posts are background
PAD = "#AB3037"           # post protectors
WHITE = "#FFFFFF"
BLACK = "#000000"

ACCENT = "#E8B04A"        # the leader's position, the countdown

L = 6                     # left content edge; x 0-1 is the accent rail
R = 183                   # right content edge

# Competition -> [wordmark, ESPN league id, accent, play-off cutoff]. The
# wordmark is what the splash draws, so it is the short form; the dropdown
# carries the long name.
#
# The cutoff is the position the season is actually fought over, and it is
# different in every one of these: the Premiership takes four into the
# play-offs, the Top 14 and Super Rugby six, the URC eight of sixteen. Page 4
# shows the rows either side of that line rather than a fixed 4-6, because
# fourth in the URC is nobody's cliff edge while eighth is everybody's. Zero
# means there are no play-offs - the Six Nations is six teams and a title,
# so there page 4 is simply the bottom half of the table.
# [wordmark, league id, accent, cutoff, header chip]. The chip is written out
# rather than sliced off the wordmark: `SIX NATIONS`[0:6] is `SIX NA` and
# `SUPER RUGBY`[0:6] ends in a space, which left the coloured chip with a
# two-pixel dead tail.
# name -> [ESPN league id, accent, play-off cutoff, chip, light accent,
#          second sweep, badge].
#
# The three colours are the splash's, and they follow the brief for this
# app's broadcast identity rather than each union's own brand sheet: the
# Top 14 is gold and black here where its badge is red, and MLR leads on
# red where its badge leads on blue. The accent is shared with the other
# three pages' header chips, so a panel keeps one colour throughout.
#
# The badge is a separate colour from the banner because two competitions
# are otherwise the same page in a different hue: the Six Nations and the
# Top 14 are both gold, so the Top 14 takes a black badge against its gold
# banner, which is the pairing its brief asks for and the thing that tells
# the two apart at a glance. MLR gets the same treatment for red/white/blue
# and URBA for sky blue and white.
COMPS = {
    "SIX NATIONS": ["180659", "#D8A83C", 0, "6 NATIONS",
                    "#F7D785", "#8E9EB7", "#D8A83C"],
    "GALLAGHER PREM": ["267979", "#C8102E", 4, "PREM",
                       "#FF8A98", "#9AA7BC", "#C8102E"],
    "UNITED RUGBY CHAMPIONSHIP": ["270557", "#3DA5FF", 8, "URC",
                                  "#A8D8FF", "#8E9EB7", "#3DA5FF"],
    "FRENCH TOP 14": ["270559", "#E0B030", 6, "TOP 14",
                      "#FFE08A", "#7E8698", "#17171A"],
    "SUPER RUGBY PACIFIC": ["242041", "#00C9B7", 6, "SUPER",
                            "#8FF5EC", "#8E9EB7", "#00C9B7"],
    "MAJOR LEAGUE RUGBY": ["289262", "#D62828", 4, "MLR",
                           "#FFFFFF", "#4A7FD8", "#1B3A6B"],
    "URBA TOP 14": ["289279", "#6CACE4", 0, "URBA",
                    "#FFFFFF", "#C8DCF0", "#FFFFFF"],
}
DEFAULT_COMP = "UNITED RUGBY CHAMPIONSHIP"

# ESPN team id -> [abbreviation, name]. Only the entries where the feed is
# wrong or unusable, checked against each league's own site on 2026-12-03.
#
# Top 14 is the reason this table exists: ESPN returns `STA` for three
# different clubs - La Rochelle, Stade Francais and Stade Toulousain - so the
# plate, which is the identifier on every page here, named the wrong team
# two times in three. The rest of that league is no better: `RC` for Toulon,
# `SEC` for Pau, `UNI` for Bordeaux, `USA` for Perpignan. Super Rugby gives
# Australian state codes rather than clubs, so the Brumbies came out as `ACT`
# and the Waratahs as `NSW`. Major League Rugby repeats `RUG` for two clubs.
#
# The names are renames ESPN has not picked up. premrugby.com prints Bristol
# Bears and Newcastle Red Bulls where ESPN still has Bristol Rugby and
# Newcastle Falcons; unitedrugby.com prints Cardiff Rugby and Benetton where
# ESPN has Cardiff Blues and Benetton Treviso.
FIX = {
    # Top 14
    "119318": ["LRO", "LA ROCHELLE"],
    "25921": ["SFP", "STADE FRANCAIS"],
    "25922": ["TLS", "STADE TOULOUSAIN"],
    "25986": ["TLN", "TOULON"],
    "270567": ["PAU", "PAU"],
    "143737": ["UBB", "BORDEAUX BEGLES"],
    "25920": ["PER", "PERPIGNAN"],
    # Super Rugby Pacific
    "25889": ["BRU", "BRUMBIES"],
    "227": ["TAH", "WARATAHS"],
    "182": ["RED", "QUEENSLAND REDS"],
    "25893": ["FOR", "WESTERN FORCE"],
    # Major League Rugby
    "289312": ["LA", "RFCLA"],
    "289275": ["NYI", "RUGBY NEW YORK"],
    "289841": ["DC", "OLD GLORY DC"],
    # renames
    "25899": ["BRI", "BRISTOL BEARS"],
    "25906": ["NEW", "NEWCASTLE RED BULLS"],
    "25965": ["CAR", "CARDIFF RUGBY"],
    "25927": ["BEN", "BENETTON"],
}

SITE = "https://site.api.espn.com/apis/site/v2/sports/rugby/"
CORE = "https://sports.core.api.espn.com/v2/sports/rugby/leagues/"

# ------------------------------------------------------------- splash art
#
# The three pieces of the logo are pre-rendered pixel art, not drawn at run
# time. Nothing in the bundled font set is condensed or italic, and a
# broadcast wordmark that is neither reads as a spreadsheet heading. These
# were set in Arial Black, sheared 12 degrees, squeezed to width and
# thresholded at 8x supersample, which is the only way to get clean
# diagonals at a thirteen-pixel cap height.
#
# Tones run top to bottom, so the lettering carries a metal gradient - white
# along the top edge through to steel at the baseline - inside a one-pixel
# keyline that holds it against the sweep passing behind it.
ART_RUGBY = [
    "....oooooooooooooo.....ooooooo....oooooo.......oooooooooooo......oooooooooooooo....ooooooo....ooooooo.",
    "...oo111111111111oo....o11111o...oo1111o.....ooo1111111111oo....oo111111111111oo...o11111oo..oo11111o.",
    "...o11111111111111o....o11111o...o11111o....oo1111111111111o....o11111111111111o...o111111o.oo11111oo.",
    "...o11111111111111o...oo1111oo...o11111o...oo11111111111111o....o11111111111111o...oo11111ooo11111oo..",
    "..oo22222oooo22222o...o22222o...oo2222oo..oo22222ooooo2222oo....o22222oooo22222o....oo22222o22222oo...",
    "..o22222ooooo22222o...o22222o...o22222o...o22222oo...oooooo....oo2222oooo22222oo.....o2222222222oo....",
    "..o22222222222222oo..oo22222o...o22222o...o22222o.oooooooooo...o2222222222222oo......oo22222222oo.....",
    "..o333333333333ooo...o33333oo...o33333o..oo3333oo.o33333333o...o3333333333333oo.......o3333333oo......",
    ".oo33333333333oo.....o33333o...oo3333oo..o33333o..o3333333oo..oo33333ooo333333o.......oo33333oo.......",
    ".o44444ooo44444oo....o44444o..oo44444o...o44444oo.oooo4444o...o44444oo.oo44444o.......oo4444oo........",
    ".o44444o.o444444o....o44444oooo44444oo...o444444ooooo44444o...o44444ooooo44444o.......o44444o.........",
    "oo44444o.o444444o....o44444444444444o....oo444444444444444o...o44444444444444oo.......o44444o.........",
    "o55555oo.oo55555o....oo55555555555ooo.....oo555555555555ooo...o5555555555555oo........o55555o.........",
    "o55555o...o55555o.....oo55555555ooo........oo55555555oooo.....o5555555555oooo.........o5555oo.........",
    "ooooooo...ooooooo......oooooooooo...........oooooooooo........oooooooooooo............oooooo..........",
]
ART_RUGBY_LEGEND = {
    "1": "#FFFFFF",
    "2": "#DCE5F2",
    "3": "#B9C7DC",
    "4": "#93A5C0",
    "5": "#7183A1",
    "o": "#070D18",
}

# TOUCHLINE in Arial Bold rather than Black, and upright rather than sheared.
# At a five-pixel cap height the heavier face closes up its own counters and
# OUCH becomes four blocks, and a twelve-degree shear is 1.06px of total
# displacement - it cannot be drawn, only rounded into noise, and it was
# giving one H stem one pixel and the other two. Letterspacing is baked into
# the raster, since tracking here is a property of the art, not of a call.
ART_TOUCH = [
    "ooooooo....oooooo....ooo.oooo...ooooooo...oooooooo...ooo......ooo...oooooooo...ooooooo",
    "o11111o...oo1111oo...o1o.o11o...o11111o...o11oo11o...o1o......o1o...o11oo11o...o11111o",
    "ooo11oo...o1oooo1o...o1o.o11o..oo1ooo1o...o11oo11o...o1o......o1o...o111o11o...o1ooooo",
    "..o11o....o1oo.o1o...o1ooo11o..o11o.ooo...o111111o...o1o......o1o...o1o1111o...o1111o.",
    "..o11o....o11ooo1o...o11oo1oo..oo1ooo1o...o11oo11o...o1oooo...o1o...o1oo111o...o1ooooo",
    "..o1oo....oo1111oo...oo1111o....oo111oo...o1ooo11o...o1111o...o1o...o1ooo11o...o11111o",
    "..ooo......oooooo.....oooooo.....ooooo....ooo.oooo...oooooo...ooo...ooo.oooo...ooooooo",
]

# The ball. Not the reference artwork's outline: that one is 96 long by 65
# wide, and a 1.5:1 ellipse turned 32 degrees has a near-square bounding box,
# so fitting it to the panel cost it both tips and it read as a potato. This
# is a 2:1 spheroid with its ends taken to a point, which is the whole of
# what tells a rugby ball from an egg at this size.
#
# Body, seam and stripe are three masks, each supersampled, rotated and
# resampled on its own and then composed. Painting them into one indexed map
# and scaling that was what broke the seams into dashes - a one-pixel line is
# exactly what nearest-neighbour cannot carry through a fractional scale.
# Two seams and one stripe. One seam left the body empty and three, as in
# the reference, read as a striped leaf at twenty-eight pixels.
#
# "A" is left out of the legend below so the caller can hand the stripe
# whichever accent the competition brought.
ART_BALL = [
    "................ooooo.......",
    "............ooooAA111oooo...",
    "..........oo111AA11111111oo.",
    "........oo11111AA111n111111o",
    ".......o111111AA111nn11111o.",
    "......o111111AA111nn111111o.",
    ".....o22222AAA222nn2222n22o.",
    "....o2222AAA2222nn2222nn22o.",
    "....o22AAAA222nnn2222nn22o..",
    "...oAAAAA222nnnn222nnn222o..",
    "...oA222222nnn2222nnn2222o..",
    "..o33333nnnn33333nn33333o...",
    "..o3nnnnnn33333nnn333333o...",
    "..o3nn3333333nnnn333333o....",
    ".o333333333nnnn33333333o....",
    ".o3333333nnnn333333333o.....",
    ".o333nnnnn33333333333o......",
    ".o444nn4444444444444o.......",
    "o44444444444444444oo........",
    ".oo4444444444444oo..........",
    "...oooo44444oooo............",
    ".......ooooo................",
]

# Zone -> [standard offset seconds, DST rule]. Ported from this author's
# moto-gp app, where the rules were checked against the IANA database at two
# instants a day across 2026 and 2027. The list is the rugby world rather
# than the MotoGP one: Dublin and Edinburgh for the URC, Buenos Aires for
# URBA, Suva for the Pacific. Zones with no DST carry "".
TZ_TABLE = {
    "America/Los_Angeles": [-28800, "US"],
    "America/Denver": [-25200, "US"],
    "America/Chicago": [-21600, "US"],
    "America/New_York": [-18000, "US"],
    "America/Argentina/Buenos_Aires": [-10800, ""],
    "UTC": [0, ""],
    "Europe/London": [0, "EU"],
    "Europe/Dublin": [0, "EU"],
    "Europe/Paris": [3600, "EU"],
    "Europe/Rome": [3600, "EU"],
    "Europe/Madrid": [3600, "EU"],
    "Africa/Johannesburg": [7200, ""],
    "Asia/Tokyo": [32400, ""],
    "Australia/Brisbane": [36000, ""],
    "Australia/Sydney": [36000, "AU"],
    "Pacific/Auckland": [43200, "NZ"],
    "Pacific/Fiji": [43200, ""],
}
DEFAULT_TZ = "Europe/London"

DAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
          "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]


# ----------------------------------------------------------------- plumbing
def dget(d, k, dflt):
    if type(d) != "dict":
        return dflt
    v = d.get(k, dflt)
    return dflt if v == None else v


def num(v, dflt):
    s = str(v).strip()
    if s == "":
        return dflt
    neg = False
    if s[0] == "-" or s[0] == "+":
        neg = s[0] == "-"
        s = s[1:]
    n = 0
    got = False
    for ch in s.elems():
        if ch >= "0" and ch <= "9":
            n = n * 10 + (ord(ch) - 48)
            got = True
        elif ch == ".":
            break
        else:
            return dflt
    if not got:
        return dflt
    return -n if neg else n


def clip(c, t, font, maxw):
    """Longest prefix that measures within maxw. The renderer clips silently
    at the canvas edge, so nothing errors when a name is too long - it just
    disappears into the next column."""
    s = str(t)
    if c.text_width(s, font) <= maxw:
        return s
    n = len(s)
    for _ in range(40):
        if n <= 0:
            return ""
        if c.text_width(s[:n], font) <= maxw:
            return s[:n]
        n -= 1
    return ""


def ink_on(bg):
    """Black or white, whichever the team colour can carry."""
    h = str(bg).replace("#", "")
    if len(h) < 6:
        return INK
    r = num_hex(h[0:2])
    g = num_hex(h[2:4])
    b = num_hex(h[4:6])
    return "#000000" if (r * 299 + g * 587 + b * 114) // 1000 > 140 else INK


def num_hex(two):
    out = 0
    for ch in two.elems():
        d = 0
        if ch >= "0" and ch <= "9":
            d = ord(ch) - 48
        elif ch >= "a" and ch <= "f":
            d = ord(ch) - 87
        elif ch >= "A" and ch <= "F":
            d = ord(ch) - 55
        out = out * 16 + d
    return out


# ------------------------------------------------------------ date and time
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


def utc_at(y, m, d, h):
    return days_from_civil(y, m, d) * 86400 + h * 3600


def wday(y, m, d):
    return (days_from_civil(y, m, d) + 4) % 7


def first_sun(y, m):
    d = 1
    for _ in range(7):
        if wday(y, m, d) == 0:
            return d
        d += 1
    return 1


def nth_sun(y, m, n):
    return first_sun(y, m) + 7 * (n - 1)


def last_sun(y, m):
    dim = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][m - 1]
    if m == 2 and (y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)):
        dim = 29
    d = dim
    for _ in range(7):
        if wday(y, m, d) == 0:
            return d
        d -= 1
    return dim


def iso_to_unix(s):
    """'2026-05-30T11:00Z' -> unix seconds, or -1. ESPN stamps rugby events
    in UTC with no seconds field, so only the first 16 characters matter."""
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
    return utc_at(y, mo, d, 0) + h * 3600 + mi * 60


def zone_offset(ctx, t):
    """Offset in seconds for the viewer's zone AT INSTANT t, not at now.

    A kickoff three months out sits on the other side of a clock change, so
    taking today's offset would put it an hour wrong for every zone that
    switches in between."""
    row = TZ_TABLE.get(str(ctx.inputs.get("timezone", DEFAULT_TZ)), None)
    if row == None:
        return 0
    std = row[0]
    rule = row[1]
    y = civil_from_days(t // 86400)[0]
    dst = False
    if rule == "US":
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
    return std + 3600 if dst else std


def local_parts(ctx, t):
    lt = t + zone_offset(ctx, t)
    ymd = civil_from_days(lt // 86400)
    sod = lt % 86400
    return [ymd[0], ymd[1], ymd[2], sod // 3600, (sod % 3600) // 60,
            (lt // 86400 + 4) % 7]


def fmt_kick(ctx, t):
    p = local_parts(ctx, t)
    mi = str(p[4])
    if len(mi) < 2:
        mi = "0" + mi
    return str(p[3]) + ":" + mi


def countdown(secs):
    """'IN 2D 4H', 'IN 3H 20M', 'IN 14M', or '' once kickoff has passed.

    This is what the row under the date used to be a form guide, and the form
    guide was not real: ESPN's `records[0].summary` is an all-competitions
    snapshot taken now rather than the run into this match, and it does not
    reconcile with the table it sits beside - Leinster come back `WWWWL` while
    the standings have them won 3, lost 2 of 5. No published rugby table
    carries a form column either. A countdown is true, is the thing two
    dedicated rugby apps lead their widgets with, and costs no request."""
    if secs <= 0:
        return ""
    d = secs // 86400
    h = (secs % 86400) // 3600
    m = (secs % 3600) // 60
    if d > 0:
        return "IN " + str(d) + "D " + str(h) + "H"
    if h > 0:
        return "IN " + str(h) + "H " + str(m) + "M"
    return "IN " + str(m) + "M"


def fmt_day(ctx, t):
    p = local_parts(ctx, t)
    return DAYS[p[5]] + " " + str(p[2]) + " " + MONTHS[p[1] - 1]


# --------------------------------------------------------------- the feeds
def jget(url, ttl):
    r = http.get(url, ttl_seconds = ttl)
    if r["status_code"] != 200:
        return None
    return r["json"]


def comp_of(ctx):
    """[long name, league id, accent, cutoff, chip, light accent, second
    sweep, badge] for the chosen competition."""
    v = str(ctx.inputs.get("competition", DEFAULT_COMP)).upper().strip()
    row = COMPS.get(v, None)
    if row == None:
        v = DEFAULT_COMP
        row = COMPS[DEFAULT_COMP]
    return [v, row[0], row[1], row[2], row[3], row[4], row[5], row[6]]


def get_teams(lid):
    """id -> [abbr, display name, colour]. One call, served inline, which is
    the whole reason the table is affordable: the standings give the team only
    as a $ref, and following sixteen of those would blow the request budget
    eight times over."""
    j = jget(SITE + lid + "/teams", 86400)
    if j == None:
        return None
    out = {}
    sports = dget(j, "sports", [])
    if type(sports) != "list" or len(sports) == 0:
        return None
    leagues = dget(sports[0], "leagues", [])
    if type(leagues) != "list" or len(leagues) == 0:
        return None
    for wrap in dget(leagues[0], "teams", []):
        t = dget(wrap, "team", {})
        tid = str(dget(t, "id", ""))
        if tid == "":
            continue
        out[tid] = [team_tag(t), team_name(t), team_hex(t)]
    # An empty map means the shape changed under us. Returning it would let
    # the table draw sixteen rows of "? UNKNOWN" against grey plates, which
    # is worse on a wall than an honest error card.
    if len(out) == 0:
        return None
    return dedupe(out)


def dedupe(out):
    """Pull apart abbreviations the feed repeats inside one league.

    URBA Top 14 returns `CLU` for CASI, CUBA and Club Atletico del Rosario,
    and `SAN` for both SIC and San Luis, so three of its twelve clubs shared
    a plate and the plate is the identifier. Where that happens the plate
    falls back to the first four letters of the club's own name, which for
    those five gives CASI, CUBA, CLUB, SIC and SANL. The hand-written FIX
    table takes precedence and is checked first, so this only ever runs on
    collisions nobody has looked at."""
    seen = {}
    for tid in out:
        tag = out[tid][0]
        seen[tag] = seen.get(tag, 0) + 1
    for tid in out:
        tag = out[tid][0]
        if seen[tag] < 2:
            continue
        letters = ""
        for ch in out[tid][1].elems():
            if (ch >= "A" and ch <= "Z") and len(letters) < 4:
                letters += ch
        if len(letters) >= 3:
            out[tid][0] = letters
    return out


def get_scoreboard(lid):
    return jget(SITE + lid + "/scoreboard", 120)


def standings_rows(lid, year, teams):
    """The table for one season: [] when ESPN publishes none, None when the
    request failed.

    The two have to stay apart. An empty table is a real answer - Major
    League Rugby has not had one since 2024 - and it sends the page to the
    results fallback. A failed request is not an answer at all, and sending
    that to the fallback would put NO TABLE PUBLISHED over the United Rugby
    Championship because ESPN returned one 500."""
    j = jget(CORE + lid + "/seasons/" + str(year) +
             "/types/1/groups/1/standings/0", 900)
    if j == None:
        return None
    st = dget(j, "standings", [])
    if type(st) != "list":
        return []
    out = []
    for e in st:
        ref = str(dget(dget(e, "team", {}), "$ref", ""))
        halves = ref.split("/teams/")
        tid = halves[1].split("?")[0] if len(halves) > 1 else ""
        recs = dget(e, "records", [])
        if type(recs) != "list" or len(recs) == 0:
            continue
        stats = {}
        for s in dget(recs[0], "stats", []):
            stats[str(dget(s, "name", ""))] = str(dget(s, "displayValue", ""))
        t = teams.get(tid, ["?", "UNKNOWN", "#666666"]) if teams != None \
            else ["?", "UNKNOWN", "#666666"]
        out.append({
            "abbr": t[0],
            "name": t[1],
            "color": t[2],
            "rank": num(stats.get("rank", "99"), 99),
            "played": num(stats.get("gamesPlayed", "0"), 0),
            "won": num(stats.get("gamesWon", "0"), 0),
            "bp": num(stats.get("bonusPoints", "0"), 0),
            "pd": num(stats.get("pointsDifference", "0"), 0),
            "pts": num(stats.get("points", "0"), 0),
        })
    return sorted(out, key = lambda r: r["rank"])


def season_plan(ctx, lid, teams):
    """[rows, year, final] - which season's table to draw, or None if the
    feed failed.

    ESPN labels a straddling season by the year it ends, so in December the
    live Premiership table is "2027" while "2026" is the completed one. But
    Six Nations and Super Rugby do not start until February, and their 2027
    rows exist already with every column at zero. Taking the newer season
    blindly would draw six teams on nought points; taking the current year
    blindly would pass last season's finished table off as live. So the test
    is whether anyone has played a game yet, and when nobody has, the app
    falls back and says FINAL rather than pretending.

    Whether a table is still live is then asked of the feed rather than
    guessed. The old test was "FINAL if next season's rows exist yet", which
    is true in February and wrong every July: the Premiership finishes in
    June and ESPN does not open the next season until about September, so
    for three months a completed table was captioned as the live one."""
    y = ctx.now.year
    fresh = standings_rows(lid, y + 1, teams)
    if fresh == None:
        return None
    for r in fresh:
        if r["played"] > 0:
            return [fresh, y + 1, season_over(lid, y + 1, ctx.now.unix)]
    older = standings_rows(lid, y, teams)
    if older == None:
        return None
    for r in older:
        if r["played"] > 0:
            return [older, y, season_over(lid, y, ctx.now.unix)]
    return [[], y, False]


def season_over(lid, year, now):
    """Has this season finished? ESPN states the dates in 500 bytes."""
    j = jget(CORE + lid + "/seasons/" + str(year) + "/types/1", 86400)
    if j == None:
        return False
    end = iso_to_unix(str(dget(j, "endDate", "")))
    return end > 0 and now > end


# ------------------------------------------------------------------ drawing
def plate(c, x, y, abbr, bg, hollow = False):
    """A team's abbreviation on its own colour. Doubles as the identifier,
    the way a timing tower draws one, which is what lets the name column stay
    narrow enough for the numbers to be real.

    Hollow draws the same box as an outline. The results pages need it:
    Major League Rugby and URBA return `color: null` for every single club,
    so both plates in a row came out the same neutral slate and the row read
    as two identical grey boxes. Filled for the home side and outlined for
    the away side separates them, and says which ground it was played on -
    which the row did not carry at all before."""
    bg = lift(bg)
    w = c.text_width(abbr, "4x5") + 4
    if hollow:
        c.rect(x, y, x + w - 1, y + 6, fill = GROUND)
        c.rect(x, y, x + w - 1, y, fill = bg)
        c.rect(x, y + 6, x + w - 1, y + 6, fill = bg)
        c.rect(x, y, x, y + 6, fill = bg)
        c.rect(x + w - 1, y, x + w - 1, y + 6, fill = bg)
        c.text(abbr, x + 2, y + 1, font = "4x5", color = INK)
    else:
        c.rect(x, y, x + w - 1, y + 6, fill = bg)
        c.text(abbr, x + 2, y + 1, font = "4x5", color = ink_on(bg))
    return w


# Words a venue name can lose without losing the venue. Only ever stripped
# from a name too long to fit: `ST HELEN'S RUGBY AND CRICKET GROUND` becomes
# `ST HELEN'S`, which is what the ground is actually called, where a plain
# width clip left the header reading `ST HELEN'S RUGBY AND`.
FILLER = ["AND", "OF", "THE", "&", "RUGBY", "CRICKET", "FOOTBALL", "SPORTS",
          "SPORT", "GROUND", "STADIUM", "STADE", "ARENA", "PARK", "FIELD",
          "CENTRE", "CENTER"]


def clip_words(c, t, font, maxw):
    """Like clip(), but gives up a whole word rather than half of one, then
    drops any trailing filler the cut exposed. Falls back to the character
    clip when even the first word is too long, because half a word still
    beats an empty header."""
    s = str(t)
    if c.text_width(s, font) <= maxw:
        return s
    words = s.split(" ")
    for n in range(len(words) - 1, 0, -1):
        kept = words[:n]
        for _ in range(len(kept)):
            if len(kept) > 1 and kept[len(kept) - 1] in FILLER:
                kept = kept[:len(kept) - 1]
            else:
                break
        cand = " ".join(kept)
        if c.text_width(cand, font) <= maxw:
            return cand
    return clip(c, s, font, maxw)


NEUTRAL = "#4A5368"


def row_tag(teams, t):
    """The plate text for a competitor, preferring the league-wide map,
    where duplicate abbreviations have already been pulled apart."""
    row = teams.get(str(dget(t, "id", "")), None) if teams != None else None
    return row[0] if row != None else team_tag(t)


def row_hex(teams, t):
    row = teams.get(str(dget(t, "id", "")), None) if teams != None else None
    return row[2] if row != None else team_hex(t)


def team_tag(t):
    """A team's plate text, corrected where ESPN's is ambiguous. See FIX."""
    row = FIX.get(str(dget(t, "id", "")), None)
    if row != None:
        return row[0]
    return str(dget(t, "abbreviation", "?")).upper()


def team_name(t):
    row = FIX.get(str(dget(t, "id", "")), None)
    if row != None:
        return row[1]
    return str(dget(t, "displayName", "")).upper()


def team_hex(t):
    """A team's colour, or a neutral slate when ESPN has not given it one.

    The field is sometimes present and empty - Gallagher Prem serves that on
    at least one side of a fixture - and a `dget` default only covers a key
    that is absent, so `"#" + ""` reached the renderer and stopped the whole
    page with `unknown color '#'`. Nothing about a missing club colour should
    cost a panel its match."""
    h = str(dget(t, "color", "")).replace("#", "")
    if len(h) != 6:
        return NEUTRAL
    for ch in h.elems():
        if not ((ch >= "0" and ch <= "9") or (ch >= "a" and ch <= "f") or
                (ch >= "A" and ch <= "F")):
            return NEUTRAL
    return "#" + h


def lift(bg):
    """Raise a near-black team colour until it reads as a block against the
    ground. Sharks and Edinburgh both register around luma 20 on a ground of
    9, so their plates vanished into it. Blending toward white rather than
    scaling the channels keeps a black kit black-ish instead of turning it
    grey, and still works on a colour with a zero channel."""
    h = str(bg).replace("#", "")
    if len(h) != 6:
        return NEUTRAL
    r = num_hex(h[0:2])
    g = num_hex(h[2:4])
    b = num_hex(h[4:6])
    y = (r * 299 + g * 587 + b * 114) // 1000
    if y >= 52:
        return bg
    # mix toward white by t, chosen so the result lands on luma 64
    num_t = 64 - y
    den = 255 - y
    r = r + (255 - r) * num_t // den
    g = g + (255 - g) * num_t // den
    b = b + (255 - b) * num_t // den
    return "#" + hex2(r) + hex2(g) + hex2(b)


HEXD = "0123456789ABCDEF"


def hex2(v):
    if v < 0:
        v = 0
    if v > 255:
        v = 255
    return HEXD[v // 16] + HEXD[v % 16]


def header(c, chip, title, right, accent, rc = DIM, rail = None, rw = -1):
    """Band, chip, title, right slot - and the accent rail, which is drawn
    here so that it is drawn last.

    Every page used to paint the rail first and lay the band over the top of
    it, so a full-height rail was really 2x24 with its head cut off. That
    mattered most for the one thing the rail is for: a live match turns it
    green, and a quarter of the green was hidden under the band."""
    c.rect(0, 0, 191, 7, fill = BAND)
    c.rect(L, 7, R, 7, fill = STRUCT)
    w = c.text_width(chip, "4x5") + 4
    c.rect(L, 1, L + w - 1, 7, fill = accent)
    c.text(chip, L + 2, 2, font = "4x5", color = ink_on(accent))
    # The right slot is measured rather than assumed. A right-aligned draw
    # with no bound grows leftward into whatever is beside it the day a
    # longer string turns up.
    if rw < 0:
        rw = c.text_width(right, "4x5") if right != "" else 0
    x = L + w + 4
    c.text(clip_words(c, title, "4x5", R - rw - 6 - x), x, 2, font = "4x5",
           color = SOFT)
    c.text(right, R, 2, font = "4x5", color = rc, align = "right")
    c.rect(0, 0, 1, 31, fill = rail if rail != None else accent)


OFFLINE = "#4A5368"       # the rail when there is nothing to say
CARD_FONTS = ["10x16", "6x8", "5x7", "4x5"]


def card(c, head, sub, accent):
    """The no-data screen. The headline takes the largest font it fits in,
    because this is the one page read from across a room by someone trying
    to work out whether the panel is broken, and the rail goes grey rather
    than flying the competition's colours over a page that has no
    competition data on it - the chrome wears the state."""
    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    c.rect(0, 0, 1, 31, fill = accent if accent != None else OFFLINE)
    h = head.upper()
    font = CARD_FONTS[len(CARD_FONTS) - 1]
    for f in CARD_FONTS:
        if c.text_width(h, f) <= R - L - 4:
            font = f
            break
    c.text(h, (L + R) // 2, 6, font = font, color = ACCENT, align = "center")
    c.text(clip(c, sub.upper(), "4x5", R - L - 4), (L + R) // 2, 24,
           font = "4x5", color = DIM, align = "center")


def mix(a, b, pct):
    """Blend hex a toward hex b. Bevels need a lighter and a darker shade of
    whatever colour the competition brought, and there is no alpha here."""
    ha = str(a).replace("#", "")
    hb = str(b).replace("#", "")
    if len(ha) != 6 or len(hb) != 6:
        return a
    out = ""
    for i in (0, 2, 4):
        va = num_hex(ha[i:i + 2])
        vb = num_hex(hb[i:i + 2])
        out += hex2(va + (vb - va) * pct // 100)
    return "#" + out


# Where the crowd catches the light. Hand-placed rather than stepped: an
# even step reads as a dashed line instead of as people.
CROWD_X = [3, 9, 14, 22, 27, 35, 41, 48, 56, 61, 69, 76, 82, 90,
           97, 103, 111, 118, 124, 132, 139, 147, 152, 160, 167, 175, 183, 189]


def lamps(c, x, y, n):
    """A floodlight bank: n 2x2 lamps on a four-pixel pitch, over a dimmer
    bleed row. Single pixels one apart read as dirt on the panel at native
    size; a lamp needs to be at least two pixels square to read as a lamp.

    The gantries start on row 1, not row 0. A panel's top row is the one that
    loses pixels to a bezel or a badly seated ribbon, and a gantry that is
    sometimes three lamps and sometimes two is worse than one set a row down.
    The sweeps do start on row 0, but they are meant to run off the edge, so
    losing their first row costs them nothing.

    Three lamps on the left and four on the right. A fourth on the left would
    sit over the R's keyline."""
    for i in range(n):
        c.rect(x + i * 4, y, x + i * 4 + 1, y + 1, fill = LAMP_HI)
        c.rect(x + i * 4, y + 2, x + i * 4 + 1, y + 2, fill = LAMP_LO)


def streak(c, x0, y0, x1, y1, color, w):
    """A speed line. Both ends are deliberately buried - the tail off the top
    edge, the head inside the ball - so what shows is the middle of a longer
    stroke rather than a line with two loose ends pointing at things.

    These were a pair of long beziers sweeping the full width behind the
    wordmark, after the reference artwork. At 3x that works. At 1x the
    wordmark's counters are open, so the sweep survived inside R, G and B
    only as isolated pixels that read as a fault in the panel, and the
    shallow tail between the Y and the ball read as a cable joining them.
    What is left runs in the corridor between the Y and the ball, which is
    the one diagonal on this page that nothing else is using."""
    for k in range(w):
        c.line(x0, y0 + k, x1, y1 + k, color)


def rake(c, x0, y0, x1, y1, lean, fill, top, bottom):
    """A parallelogram leaning left, lit along the top edge and shaded along
    the bottom. Both the banner and the league badge are this shape: the
    rake is what makes a coloured bar read as broadcast furniture instead of
    as a highlighter stripe, and the two one-pixel edges are what stop it
    reading as a sticker."""
    n = y1 - y0
    for i in range(n + 1):
        sh = lean * i // n
        c.rect(x0 - sh, y0 + i, x1 - sh, y0 + i, fill = fill)
    c.rect(x0, y0, x1, y0, fill = top)
    c.rect(x0 - lean, y1, x1 - lean, y1, fill = bottom)


# ----------------------------------------------------------- page 1: splash
def splash(c, ctx):
    """The break page, and the only one here that makes no request.

    A title card rather than a label. The left two thirds carry the lockup -
    RUGBY in sheared metal over TOUCHLINE on a raked banner - and the right
    third carries the ball and the posts, with the competition on a badge in
    the top corner where it stays out of the branding. Everything sits on a
    floodlit ground: two lamp gantries, a crowd on the horizon, a strip of
    pitch with its markings running off in perspective, and two sweeps in the
    corridor between the wordmark and the ball.

    TOUCHLINE is 38% of RUGBY's height on purpose - five cap rows against
    thirteen. They are not two words of equal weight - one is the sport and
    one is the programme - and a secondary line set anywhere near the primary
    reads as a second headline.

    The posts take the right-hand edge with their crossbar a third of the way
    up: at the halfway mark they read as a ladder, and a goal carrying its
    bar near the top is an American football one."""
    comp = comp_of(ctx)
    acc = comp[2]
    c.clear()

    # Ground: sky, a crowd on the horizon, then pitch with its markings.
    c.gradient_rect(0, 0, 191, 27, SKY_A, SKY_B, horizontal = False)
    c.rect(0, 25, 191, 27, fill = CROWD)
    for i in range(len(CROWD_X)):
        x = CROWD_X[i]
        c.rect(x, 26, x + 1, 26,
               fill = CROWD_LIT if i % 3 != 0 else LAMP_LO)
    c.gradient_rect(0, 28, 191, 31, TURF_A, TURF_B, horizontal = False)
    c.line(0, 30, 191, 28, TURF_LINE)
    c.line(166, 31, 177, 28, TURF_LINE)

    # Two sweeps, behind everything in front of the sky. Both run off the
    # top edge and die inside the ball, so neither has a visible end.
    streak(c, 108, 0, 133, 18, acc, 2)
    streak(c, 116, 0, 140, 18, comp[6], 1)
    lamps(c, 2, 1, 3)
    lamps(c, 177, 1, 4)

    # Posts, then the ball in front of them and in front of the grass.
    c.rect(169, 8, 169, 29, fill = POST)
    c.rect(185, 8, 185, 29, fill = POST)
    c.rect(169, 22, 185, 22, fill = POST)
    pad = mix(acc, BLACK, 30)
    c.rect(168, 25, 170, 29, fill = pad)
    c.rect(184, 25, 186, 29, fill = pad)
    c.sprite(ART_BALL, 125, 9, legend = {
        "o": "#070D18",
        "1": "#FFFFFF",
        "2": "#DCE5F2",
        "3": "#B9C7DC",
        "4": "#93A5C0",
        "n": "#33538A",
        "A": mix(acc, BLACK, 25),
    })

    # The competition, on a badge in the corner the branding does not use.
    bw = c.text_width(comp[4], "4x5")
    bx = 174 - bw - 8
    bg = comp[7]
    rake(c, bx, 1, 174, 7, 3, bg, mix(bg, WHITE, 45), mix(bg, BLACK, 40))
    c.text(comp[4], bx + 3, 2, font = "4x5", color = ink_on(bg))

    # The lockup.
    c.sprite(ART_RUGBY, 9, 3, legend = ART_RUGBY_LEGEND)
    band = mix(acc, BLACK, 24)
    rake(c, 14, 19, 111, 27, 5, band, comp[5], mix(acc, BLACK, 58))
    c.sprite(ART_TOUCH, 19, 20, legend = {
        "1": WHITE,
        "o": mix(band, BLACK, 45),
    })





# ------------------------------------------------------------ page 2: match
def side(e, which):
    comp = dget(e, "competitions", [])
    if type(comp) != "list" or len(comp) == 0:
        return None
    for t in dget(comp[0], "competitors", []):
        if str(dget(t, "homeAway", "")) == which:
            return t
    return None


def ev_state(e):
    return str(dget(dget(dget(e, "status", {}), "type", {}), "state", ""))


def pick_match(evs, now):
    """Live first, then the next kickoff, then the last result. A panel is
    answering "what is on" before "what was on".

    A fixture is only "next" if its kickoff has not already been and gone.
    ESPN leaves events at STATUS_SCHEDULED long after the date has passed -
    nine of Major League Rugby's 2026 entries are still sitting on dates in
    March - and taking the earliest of those put a June fixture on the panel
    as the next match, in December, with no countdown under it because the
    countdown had nothing left to count."""
    if type(evs) != "list" or len(evs) == 0:
        return None
    real = [e for e in evs if playable(e)]
    live = [e for e in real if ev_state(e) == "in"]
    if len(live) > 0:
        return live[0]
    pre = sorted([e for e in real if ev_state(e) == "pre" and
                  iso_to_unix(dget(e, "date", "")) > now - 10800],
                 key = lambda e: iso_to_unix(dget(e, "date", "")))
    if len(pre) > 0:
        return pre[0]
    post = sorted([e for e in real if ev_state(e) == "post"],
                  key = lambda e: iso_to_unix(dget(e, "date", "")))
    if len(post) > 0:
        return post[len(post) - 1]
    # Anything left is in a state this app does not recognise. Returning it
    # would send a scoreless fixture to the score branch and put a confident
    # 0 - 0 on the panel, so it is treated as nothing at all.
    return None


def try_counts(e):
    """[home tries, away tries] from the scoring detail, or None.

    The competitor objects carry a `statistics` array and it is empty on every
    rugby event checked - the tries are in competitions[0].details, one entry
    per scoring play, keyed by team id."""
    comp = dget(e, "competitions", [])
    if type(comp) != "list" or len(comp) == 0:
        return None
    det = dget(comp[0], "details", [])
    if type(det) != "list" or len(det) == 0:
        return None
    h = side(e, "home")
    a = side(e, "away")
    if h == None or a == None:
        return None
    hid = str(dget(dget(h, "team", {}), "id", ""))
    aid = str(dget(dget(a, "team", {}), "id", ""))
    ht = 0
    at = 0
    for d in det:
        if str(dget(dget(d, "type", {}), "text", "")).lower() != "try":
            continue
        tid = str(dget(dget(d, "team", {}), "id", ""))
        if tid == hid:
            ht += 1
        elif tid == aid:
            at += 1
    return [ht, at]


def match(c, ctx):
    comp = comp_of(ctx)
    board = get_scoreboard(comp[1])
    if board == None:
        card(c, "RUGBY FEED DOWN", "ESPN IS NOT ANSWERING RIGHT NOW", None)
        return
    e = pick_match(dget(board, "events", []), ctx.now.unix)
    if e == None:
        card(c, "NO FIXTURES", "NOTHING SCHEDULED THIS WEEK", comp[2])
        return

    h = side(e, "home")
    a = side(e, "away")
    if h == None or a == None:
        card(c, "NO FIXTURES", "NOTHING SCHEDULED THIS WEEK", comp[2])
        return

    state = ev_state(e)
    on = state == "in"

    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    kick = iso_to_unix(dget(e, "date", ""))
    st = dget(dget(e, "status", {}), "type", {})
    right = str(dget(st, "shortDetail", "")).upper()
    if state == "pre":
        # The time is the hero now, so the right slot gives the venue the
        # rest of the band instead of repeating it.
        right = ""
    comps = dget(e, "competitions", [])
    venue = ""
    if type(comps) == "list" and len(comps) > 0:
        venue = str(dget(dget(comps[0], "venue", {}), "fullName", "")).upper()
    if venue == "" and kick > 0 and state != "pre":
        # Only worth falling back to for a finished or live match. Before
        # kickoff the date is already on the line under the clock, and a
        # header repeating it says nothing twice.
        venue = fmt_day(ctx, kick)
    # The rail is the competition's colour except while a match is actually
    # being played, when the whole point of the panel is that you can see
    # that from across the room.
    header(c, comp[4], venue, right, comp[2], LIVE if on else DIM,
           LIVE if on else comp[2])

    ht = team_tag(dget(h, "team", {}))
    at = team_tag(dget(a, "team", {}))
    hc = lift(team_hex(dget(h, "team", {})))
    ac = lift(team_hex(dget(a, "team", {})))

    hw = plate(c, L, 11, str(ht).upper(), hc)
    aw = c.text_width(str(at).upper(), "4x5") + 4
    c.rect(R - aw + 1, 11, R, 17, fill = ac)
    c.text(str(at).upper(), R - aw + 3, 12, font = "4x5", color = ink_on(ac))

    if state == "pre":
        # The local kickoff time fills the panel, and the date drops to the
        # line below it. Rugby runs at hours that are hostile to half its
        # audience - a Saturday afternoon in Dublin is Sunday before dawn in
        # Auckland - and "which time is this, here" is both the thing fans
        # ask of a rugby app most often and the thing they complain loudest
        # about not getting. The date is the qualifier, not the headline.
        hero = fmt_kick(ctx, kick) if kick > 0 else "KICKOFF TBC"
        c.text(hero, (L + R) // 2, 9, font = "10x16", color = INK,
               align = "center")
        sub = fmt_day(ctx, kick) if kick > 0 else ""
        cd = countdown(kick - ctx.now.unix) if kick > 0 else ""
        if cd != "":
            sub = sub + "   " + cd if sub != "" else cd
        if sub != "":
            c.text(sub, (L + R) // 2, 26, font = "4x5", color = ACCENT,
                   align = "center")
        return

    hs = str(dget(h, "score", "0"))
    as_ = str(dget(a, "score", "0"))
    # A level score is not a lead. Drawing it as one would use the page's
    # own grammar - the brighter number is ahead - to say something false.
    level = num(hs, 0) == num(as_, 0)
    hlead = num(hs, 0) > num(as_, 0)
    c.text(hs, L + hw + 6, 9, font = "10x16",
           color = INK if (hlead or level) else SOFT)
    c.text("-", (L + R) // 2, 13, font = "5x7", color = DIM, align = "center")
    c.text(as_, R - aw - 6, 9, font = "10x16",
           color = INK if not hlead else SOFT, align = "right")

    tries = try_counts(e)
    if tries != None:
        c.text("TRIES " + str(tries[0]) + "-" + str(tries[1]),
               (L + R) // 2, 26, font = "4x5", color = DIM, align = "center")


# ------------------------------------------------- pages 3 and 4: the table
# Right-aligned x for each numeric column, and its label. Four columns, and
# these four: played, because rugby schedules are uneven enough that ESPN
# carries a BYE column; points difference, because it is the first tiebreak
# in every one of these competitions and it is what separates the three Top
# 14 clubs who sit on 10-32 with nothing else to tell them apart; bonus
# points, because the column is table furniture in rugby and a reader seeing
# PTS without it cannot tell a 4-try win from a plain one; and points.
#
# Wins are the column that had to go, and they are the right one to lose:
# with draws as rare as they are, W is roughly (PTS - BP) / 4 and a reader
# can recover it. Nothing on the panel recovers points difference.
COLS = [[128, "P"], [152, "PD"], [166, "BP"], [183, "PTS"]]
NAME_END = 116


def signed(n):
    return "+" + str(n) if n > 0 else str(n)


def table_row(c, r, y, hi):
    """One row. `hi` is the row this page is about - the leader on page 3,
    the last qualifier on page 4 - drawn in white so the eye lands on it."""
    col = INK if hi else SOFT
    c.text(str(r["rank"]), L, y + 1, font = "4x5",
           color = ACCENT if hi else DIM)
    w = plate(c, L + 6, y, r["abbr"], r["color"])
    nx = L + 6 + w + 3
    c.text(clip(c, r["name"], "4x7", NAME_END - nx), nx, y, font = "4x7",
           color = col)
    vals = [str(r["played"]), signed(r["pd"]), str(r["bp"]), str(r["pts"])]
    for i in range(4):
        c.text(vals[i], COLS[i][0], y + 1, font = "4x5", color = col,
               align = "right")


def table_page(c, ctx, start, label):
    comp = comp_of(ctx)
    teams = get_teams(comp[1])
    if teams == None:
        card(c, "RUGBY FEED DOWN", "ESPN IS NOT ANSWERING RIGHT NOW", None)
        return
    plan = season_plan(ctx, comp[1], teams)
    if plan == None:
        card(c, "RUGBY FEED DOWN", "ESPN IS NOT ANSWERING RIGHT NOW", None)
        return
    rows = plan[0]
    if len(rows) == 0:
        results_page(c, ctx, comp, teams, start)
        return

    # The word TABLE is redundant - the page has P / PD / BP / PTS across the
    # top of it - and dropping it is what buys room for the overflow count.
    # FINAL stays, because that one is not redundant: it is the difference
    # between a table still being played for and one that has been settled.
    title = str(plan[1]) + (" FINAL" if plan[2] else "")
    cut = comp[3]
    if start > 0:
        # Page 4 straddles the play-off line where there is one, so the row
        # that just misses out is on screen next to the row that just makes
        # it. With no play-offs, or a table too short to have a line below
        # the top three, it is simply the next three rows.
        if cut >= 4 and len(rows) > cut:
            start = cut - 2
            title = "TOP " + str(cut) + " LINE"
        else:
            start = 3
            title = label

    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    if len(rows) > start + 3:
        title = title + " +" + str(len(rows) - start - 3) + " MORE"
    header(c, comp[4], title, "", comp[2], DIM, None, R - COLS[0][0] + 10)
    for col in COLS:
        c.text(col[1], col[0], 2, font = "4x5", color = DIM, align = "right")

    for i in range(3):
        if start + i >= len(rows):
            break
        r = rows[start + i]
        y = 8 + i * 8
        on_line = cut > 0 and r["rank"] == cut and start > 0
        table_row(c, r, y, (start + i) == 0 or on_line)
        # The line itself: a hairline under the last qualifying row.
        if on_line and y + 7 <= 31:
            c.rect(L, y + 7, R, y + 7, fill = comp[2])


def month_board(lid, ym):
    """One calendar month of fixtures and results, as `YYYYMM`.

    The scoreboard will not take a date range - `20260601-20261231` answers
    400 - and a bare year is capped at 100 events unless the cap is lifted.
    URBA Top 14 played 214 matches in 2026, so `dates=2026` returned March to
    June and presented it as the latest news; `limit=500` returns all 214 and
    pulls 1.6 MB through a 1 MiB budget. A month is the largest window that is
    both complete and affordable."""
    return jget(SITE + lid + "/scoreboard?dates=" + ym, 900)


def ym_of(y, m):
    return str(y) + ("0" + str(m) if m < 10 else str(m))


def ym_add(y, m, off):
    z = (m - 1) + off
    return [y + z // 12, z % 12 + 1]


def gather(lid, y, m, offsets, bag, seen):
    """Merge several months of events into bag, skipping ones already in it."""
    for off in offsets:
        pr = ym_add(y, m, off)
        j = month_board(lid, ym_of(pr[0], pr[1]))
        evs = dget(j, "events", []) if j != None else []
        for e in evs:
            if not playable(e):
                continue
            k = str(dget(e, "id", "")) + str(dget(e, "date", ""))
            if k not in seen:
                seen[k] = True
                bag.append(e)


def playable(e):
    """A board carries placeholders as well as matches. Twelve of Major League
    Rugby's 54 entries for 2026 have no date, no state and no competitors at
    all, and nine more sit at STATUS_TBD on dates that have long since passed
    - fixtures that were never resolved. Both draw as a blank row, so neither
    is an event."""
    if iso_to_unix(dget(e, "date", "")) <= 0:
        return False
    return side(e, "home") != None and side(e, "away") != None


def split_events(evs, now):
    """[finished newest first, still to come soonest first].

    Still to come is judged on the clock, not the status: a fixture ESPN left
    at STATUS_TBD in March is not upcoming in December."""
    done = sorted([e for e in evs if ev_state(e) == "post"],
                  key = lambda e: iso_to_unix(dget(e, "date", "")))
    soon = sorted([e for e in evs if ev_state(e) != "post" and
                   iso_to_unix(dget(e, "date", "")) > now - 10800],
                  key = lambda e: iso_to_unix(dget(e, "date", "")))
    return [done[::-1], soon]


def results_page(c, ctx, comp, teams, start):
    """What the table pages become when a competition has no table.

    ESPN stopped publishing Major League Rugby's standings after 2024 and has
    never published URBA's. Drawing an empty grid would be worse than useless,
    and dropping the competitions would cost American rugby its only app, so
    the pages answer the question they still can: what were the scores, and
    who plays next."""
    # The undated scoreboard is the cheapest thing the feed has and it always
    # points at the right part of the calendar: the current round in season,
    # the last round played once it is over. Its date seeds the month queries
    # that actually fill the page.
    base = get_scoreboard(comp[1])
    bag = []
    seen = {}
    for e in dget(base, "events", []) if base != None else []:
        if playable(e):
            seen[str(dget(e, "id", "")) + str(dget(e, "date", ""))] = True
            bag.append(e)
    y = ctx.now.year
    m = ctx.now.month
    newest = ""
    for e in bag:
        d = str(dget(e, "date", ""))
        if d > newest:
            newest = d
    if len(newest) >= 7:
        y = num(newest[0:4], y)
        m = num(newest[5:7], m)

    # Results read backwards from there, fixtures forwards. A round can
    # straddle a month boundary, so each direction takes the seed month too.
    gather(comp[1], y, m, [0, 1] if start > 0 else [0, -1], bag, seen)
    parts = split_events(bag, ctx.now.unix)
    if start > 0 and len(parts[1]) == 0:
        # Nothing ahead: the season is over and the next one is not published.
        # Reach back for more results rather than drawing an empty page.
        gather(comp[1], y, m, [-1], bag, seen)
        parts = split_events(bag, ctx.now.unix)
    kind = "RESULTS"
    show = parts[0]
    scores = True
    if start > 0:
        if len(parts[1]) > 0:
            kind = "FIXTURES"
            show = parts[1]
            scores = False
        else:
            # Nothing is scheduled: the season is over and the next one is
            # not out. More results beats an empty page.
            kind = "RESULTS 4-6"
            show = parts[0][3:]

    c.clear()
    c.rect(0, 0, 191, 31, fill = GROUND)
    header(c, comp[4], kind, "NO TABLE PUBLISHED", comp[2])

    if len(show) == 0:
        card(c, "NO FIXTURES YET", "NEXT SEASON IS NOT PUBLISHED", None)
        return

    for i in range(3):
        if i >= len(show):
            break
        e = show[i]
        yy = 8 + i * 8
        h = side(e, "home")
        a = side(e, "away")
        if h == None or a == None:
            continue
        ht = row_tag(teams, dget(h, "team", {}))
        at = row_tag(teams, dget(a, "team", {}))
        hc = lift(row_hex(teams, dget(h, "team", {})))
        ac = lift(row_hex(teams, dget(a, "team", {})))
        w1 = plate(c, L, yy, ht, hc)
        w2 = plate(c, L + w1 + 3, yy, at, ac, True)
        t = iso_to_unix(dget(e, "date", ""))
        if scores:
            hs = str(dget(h, "score", "0"))
            as_ = str(dget(a, "score", "0"))
            c.text(hs + " - " + as_, R, yy + 1, font = "4x7",
                   color = LIVE if ev_state(e) == "in" else INK,
                   align = "right")
            if t > 0:
                c.text(fmt_day(ctx, t), L + w1 + w2 + 8, yy + 1, font = "4x5",
                       color = DIM)
        else:
            lbl = (fmt_day(ctx, t) + "  " + fmt_kick(ctx, t)) if t > 0                   else "TBC"
            c.text(lbl, R, yy + 1, font = "4x5", color = SOFT, align = "right")


def table(c, ctx):
    table_page(c, ctx, 0, "")


def chase(c, ctx):
    table_page(c, ctx, 3, "TABLE 4-6")
