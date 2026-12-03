# DESIGN.
#
# MotoAmerica championship standings, in the same grammar as the MotoGP app
# so the two read as a pair on a wall: an accent rail, a class chip, and six
# riders in two columns of three - position, a racing number board, surname,
# points.
#
# WHY STANDINGS AND NOT RACE RESULTS. MotoAmerica publishes everything as
# PDF. The points PDF lays its table out row by row, so extracted text comes
# back as "1 2 Josh Herrin 61 0 0 25 11 25" and parses exactly. The race
# result PDF is laid out column by column: extraction returns the whole Pos
# column mashed into "12345678910 11 12", then the whole Name column as
# "Bobby Fong JD Beach Mathew Scholtz ..." with no separator between riders.
# There is no way to tell where one name ends and the next begins without a
# rider dictionary, so this app does not pretend to show race results.
#
# The PDF is turned into text by r.jina.ai. That is a third party in the hot
# path and the honest weak point of this app - see the README.

INK = "#F4F7FF"
DIM = "#6E7A94"
SOFT = "#A8B2C4"
STRUCT = "#2A2F3C"
MA_RED = "#C8102E"
OFFLINE = "#3C4043"
L = 6
R = 183

RESULTS = "https://results.motoamerica.com/results/"
READER = "https://r.jina.ai/"

# Each season's rounds, newest first, with the event index that appears in
# every filename. That index counts non-championship events too, which is
# why the opening round is 4 and not 1: Daytona, the COTA tire test and the
# Talent Cup round at MotoGP take 1 to 3.
#
# THIS TABLE NEEDS ONE EDIT A YEAR, and there is no way around it. The round
# codes are venue abbreviations that change with the calendar - 2027 adds
# West Desert and Las Vegas - and MotoAmerica publishes no endpoint that
# lists them. The only source is the results site's own selector page, which
# is 1.19 MB of application HTML: too much to pull onto a panel, and far too
# much to parse in Starlark. Checked for a lighter route and there is none.
#
# When a season is missing the app does NOT pretend. It falls back to the
# newest season it knows, puts that year in the header and marks it FINAL,
# so a panel in March 2027 reads "SUPERBIKE 2026 FINAL" rather than passing
# last year's champion off as the current leader.
SEASONS = {
    2026: [
        [12, "NJMP"], [11, "TEX"], [10, "VIR"], [9, "MIDOHIO"], [8, "LAGUNA"],
        [7, "RIDGE"], [6, "RDAMER"], [5, "BARBER"], [4, "RDATL"],
    ],
}

CLASSES = {
    "SUPERBIKE": ["SBK", "SUPERBIKE", MA_RED],
    "SUPERSPORT": ["SSP", "SUPERSPORT", "#0098D8"],
    "TWINS CUP": ["TWN", "TWINS CUP", "#00DC46"],
    "BAGGERS": ["KTB", "BAGGERS", "#FF8C00"],
    "SUPER HOOLIGANS": ["MSH", "HOOLIGANS", "#9B4DFF"],
}

NODATA_FONTS = ["10x16", "6x8", "5x7", "4x5"]


def num(s, dflt):
    t = str(s).strip()
    if t == "":
        return dflt
    for ch in t.elems():
        if ch < "0" or ch > "9":
            return dflt
    return int(t)


def clip(c, text, font, maxw):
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


def rail(c, color):
    c.rect(0, 0, 1, 31, fill = color)


def vrule(c, x):
    c.rect(x, 9, x, 31, fill = STRUCT)


def ink_on(bg):
    """Black or white, whichever the fill can carry."""
    h = str(bg)
    if not h.startswith("#") or len(h) != 7:
        return "black"
    v = (hexv(h[1:3]) * 299 + hexv(h[3:5]) * 587 + hexv(h[5:7]) * 114) // 1000
    return "black" if v >= 140 else "white"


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


def plate(c, number, x, y, bg = "white"):
    """A racing number board. MotoAmerica publishes no rider-to-manufacturer
    mapping in anything machine-readable - not the standings PDF, not the
    grid, not the race result's sponsor column (which is laid out by column
    and whose team names do not all name a make), and not either WordPress
    type - so these cannot carry a real team livery the way the MotoGP app's
    do. They take the championship's own colour instead, which is true and
    beats a page of flat white."""
    n = str(number)
    w = c.text_width(n, "4x5") + 4
    c.round_rect(x, y - 1, x + w - 1, y + 6, 1, fill = bg)
    # The digit is centred on the box's true middle. `x + w // 2 + 1` put it
    # one pixel right of centre on every board in the app - 3px of pill on
    # the left and 1px on the right - which is invisible on a three-digit
    # board and makes a single-digit one look cut off, the number hard
    # against its own edge. w is text + 4, so the centre that gives 2px of
    # pill on each side is x + 2 + half the text.
    c.text(n, x + 2 + c.text_width(n, "4x5") // 2, y + 1, font = "4x5",
           color = ink_on(bg),
           align = "center")
    return w


def entry(c, x, w, pos, number, name, bg, y, pos_col, name_col, value,
          value_col):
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
    pw = plate(c, number, px, y, bg)
    nx = px + pw + 3
    vw = c.text_width(value, "4x5") + 4
    avail = x + w - nx - vw
    if avail > 0:
        c.text(clip(c, name, "4x7", avail), nx, y, font = "4x7",
               color = name_col)
    c.text(value, x + w - 1, y, font = "4x5", color = value_col,
           align = "right")


def title_line(c, cls, year, rnd, current):
    """Titles for the header band, widest first; header() takes the first
    that fits, because header() is the only place that knows how much room
    there is. Returning a measured string from here would mean copying that
    arithmetic, which is how the band ended up guarding against a typed
    108px when it actually has 96.

    The band holds 96px beside the MOTOAMERICA chip, and class + year +
    round does not fit in it for any class once the round code is a real one
    - MotoAmerica's own list runs to MIDOHIO, LAGUNA, RDAMER and BARBER, not
    the four letters an earlier guess assumed. So rather than one format that
    is clipped whenever the data is long, this offers the facts in order of
    what a viewer most needs and takes the first that measures.

    During a running season the year is the obvious one to drop: a panel
    showing a round that happened last week is self-evidently this year.
    Once the season is over the year becomes the point, and FINAL with it,
    so the class name shortens to its paddock code instead.
    """
    if current:
        want = [cls[1] + " " + str(year) + " " + rnd if rnd != "" else "",
                cls[1] + " " + rnd if rnd != "" else "",
                cls[0] + " " + str(year) + " " + rnd if rnd != "" else "",
                cls[1] + " " + str(year),
                cls[1]]
    else:
        want = [cls[1] + " " + str(year) + " FINAL",
                cls[0] + " " + str(year) + " FINAL",
                cls[1] + " " + str(year),
                cls[1]]
    return want + [cls[0]]


def header(c, accent, chip_word, left, right):
    """The chip takes whichever ink its own fill can carry. Hard-coding black
    here was wrong for four of the five classes: only the Baggers orange is
    bright enough to read black type, and Superbike red (74/255), Hooligans
    purple (120), Supersport blue (113) and the Twins green (137) all turned
    the word MOTOAMERICA into a dark smudge on a dark chip. The MotoGP app
    already asks ink_on() this question; this one had the helper and did not
    call it."""
    rail(c, accent)
    x = L + c.badge(chip_word, L, 0, color = ink_on(accent), bg = accent,
                    font = "4x5") + 4
    rw = c.text_width(right, "4x5") if right != "" else 0
    avail = R - rw - 6 - x
    # `left` may be a single string or a list of candidates, widest first.
    want = left if type(left) == "list" else [left]
    pick = ""
    for s in want:
        if s != "" and c.text_width(s, "4x5") <= avail:
            pick = s
            break
    if pick == "" and len(want) > 0:
        pick = clip(c, str(want[len(want) - 1]), "4x5", avail)
    if pick != "":
        c.text(pick, x, 1, font = "4x5", color = INK)
    if right != "":
        c.text(right, R, 1, font = "4x5", color = DIM, align = "right")
    c.hline(L, 7, R - L + 1, STRUCT)


def card(c, head, sub, accent = OFFLINE, head_color = "#E8B04A"):
    c.rect(0, 0, c.width - 1, c.height - 1, fill = "#0B0C12")
    rail(c, accent)
    f = fit(c, head.upper(), NODATA_FONTS, R - L - 4)
    c.text(f[1], (L + R) // 2, 7 if f[0] == "10x16" else 10, font = f[0],
           color = head_color, align = "center")
    if sub != "":
        c.text(clip(c, sub.upper(), "4x5", R - L - 4), (L + R) // 2, 25,
               font = "4x5", color = "#6A7090", align = "center")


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

STAR = [
    "..W..",
    "..W..",
    "WWWWW",
    ".WWW.",
    ".W.W.",
]

CHEV = [
    "W..",
    "WW.",
    "WWW",
    "WW.",
    "W..",
]


def kerb(c, y0, y1):
    """Red-and-white kerbing, the one piece of circuit furniture that reads
    at this size. 4 px blocks: 3 px and the checks fuse into a dotted line
    at a distance, 6 px and only five of them fit across the panel."""
    x = 2
    for i in range(48):
        if x > 189:
            break
        c.rect(x, y0, x + 3, y1, fill = MA_RED if i % 2 == 0 else "#F4F7FF")
        x += 4


def wordmark(c, text, cx, y, font):
    """Drawn twice - red offset down-right, then white over it. One pixel of
    offset is enough to lift the letters off the ground at 32 px, and it is
    what makes the mark read as a logo rather than as a line of text."""
    c.text(text, cx + 1, y + 1, font = font, color = "#8A0019", align = "center")
    c.text(text, cx, y, font = font, color = "#F4F7FF", align = "center")


def splash(c, ctx):
    """The break page.

    Rebuilt on the shape the catalog's own brand pages use - chicago-bears-
    sign and chicago-cubs-word-sign both run a solid ground, one piece of
    art at each end and a single large piece of type, with real space
    between them. The version before this had a gradient sky, a sun, stars,
    two flag strips and a kerb all fighting inside 32 px, and it read as
    clutter rather than as a logo.

    Vertical budget: MOTO 0-13 with its shadow to 14, AMERICA 15-28 with
    its shadow to 29, the class rule at 30-31, bike 7-26, flag 4-27."""
    c.clear()
    c.rect(0, 0, 191, 31, fill = "#0B1020")
    cls = klass(ctx)

    c.sprite(BIKE, L, 7, legend = BIKE_LEGEND)

    # Stacked, left-aligned: the way the championship sets its own mark, and
    # it leaves the panel room to breathe either side.
    # y0 and y15, not y1 and y15: at y1 the MOTO shadow ran to row 15 and
    # AMERICA started on that same row, so the two lines shared a pixel.
    c.text("MOTO", 61, 1, font = "11x14", color = "#8A0019")
    c.text("MOTO", 60, 0, font = "11x14", color = "#F4F7FF")
    c.text("AMERICA", 61, 16, font = "11x14", color = "#8A0019")
    c.text("AMERICA", 60, 15, font = "11x14", color = "#F4F7FF")

    # Chequered flag, 3 px squares, as the right-hand bookend.
    for r in range(8):
        for col in range(9):
            x = 156 + col * 3
            y = 4 + r * 3
            if x > 182 or y > 27:
                continue
            on = (r + col) % 2 == 0
            c.rect(x, y, x + 2, y + 2,
                   fill = "#F4F7FF" if on else "#141A2A")

    c.rect(L, 30, 182, 31, fill = cls[2])


def klass(ctx):
    v = str(ctx.inputs.get("class", "Superbike")).upper()
    return CLASSES.get(v, CLASSES["SUPERBIKE"])


def is_number(t):
    """True for '230' and for '230.5'.

    Road racing awards HALF POINTS for a race stopped early, so a points
    total is not always an integer. Requiring all digits here would push a
    "230.5" into the name field and corrupt the whole row, which is exactly
    the bug this app's MotoGP sibling shipped with."""
    s = str(t)
    if s == "":
        return False
    digits = 0
    dots = 0
    for ch in s.elems():
        if ch >= "0" and ch <= "9":
            digits += 1
        elif ch == ".":
            dots += 1
        else:
            return False
    return digits > 0 and dots <= 1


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


def parse_rows(text):
    """Standings lines look like:

        1 2 Josh Herrin 61 0 0 25 11 25

    position, number, then a name of UNKNOWN word count, then the points
    total. Rider names run to three words ("Sean Dylan Kelly"), so the name
    is taken as everything up to the next all-digit token rather than a
    fixed number of columns."""
    out = []
    for line in text.split("\n"):
        toks = [t for t in line.strip().split(" ") if t != ""]
        if len(toks) < 4:
            continue
        pos = num(toks[0], -1)
        no = num(toks[1], -1)
        if pos < 1 or pos > 99 or no < 0:
            continue
        name = ""
        pts = ""
        for i in range(2, len(toks)):
            if is_number(toks[i]):
                if name != "":
                    pts = toks[i]
                    break
            else:
                name = toks[i] if name == "" else name + " " + toks[i]
        if pts == "" or name == "":
            continue
        out.append([pos, no, surname(name), pts])
    return out


SITE = "https://results.motoamerica.com/"


def _opts(chunk):
    """Option values in document order, and the index of the selected one."""
    out = []
    sel = -1
    pos = 0
    for _k in range(80):
        a = chunk.find("<option value=", pos)
        if a < 0:
            break
        a = chunk.find("\"", a) + 1
        e = chunk.find("\"", a)
        if a < 1 or e < 0:
            break
        tagend = chunk.find(">", e)
        if tagend > e and chunk[e:tagend].find("selected") >= 0:
            sel = len(out)
        out.append(chunk[a:e])
        pos = tagend if tagend > e else e + 1
    return [out, sel]


def _select(body, name):
    i = body.find("name=\"" + name + "\"")
    if i < 0:
        return ""
    j = body.find("</select>", i)
    return body[i:j] if j > i else ""


def discover(ctx):
    """[year, rounds-newest-first] read off the results site itself.

    This replaces a hand-maintained table that would have gone stale every
    January. The filename index is simply the round's 1-based position in
    the site's own round list - verified against seven known files, where
    RDATL is 4 and NJMP is 12 because Daytona, the COTA test and the Talent
    Cup round take 1 to 3.

    The page is 1.1 MB of application HTML, which is why this is cached for
    a day and why it slices the two <select> blocks out with find() rather
    than splitting the whole document.

    Asking for a year the site does not have yet silently renders the newest
    one it does, so the year is read back from whichever option came back
    marked selected rather than assumed."""
    want = str(ctx.now.year)
    r = http.get(SITE, params = {"year": want[2:]}, ttl_seconds = 86400)
    if r["status_code"] != 200:
        return [0, []]
    b = str(r["body"])
    ys = _opts(_select(b, "year"))
    if len(ys[0]) == 0:
        return [0, []]
    yy = ys[0][ys[1]] if ys[1] >= 0 else ys[0][len(ys[0]) - 1]
    rs = _opts(_select(b, "round"))[0]
    if len(rs) == 0:
        return [0, []]
    rounds = []
    for i in range(len(rs)):
        rounds.append([len(rs) - i, rs[len(rs) - 1 - i]])
    return [2000 + num(yy, 0), rounds]


def pick_season(ctx):
    """Offline fallback only: the baked-in table, used when the results site
    cannot be reached at all."""
    y = ctx.now.year
    if y in SEASONS:
        return [y, SEASONS[y]]
    best = 0
    for k in SEASONS:
        if k > best:
            best = k
    return [best, SEASONS[best]]


def standings(ctx):
    """Walk back from the last round until one answers. In the off-season
    that is a single request; mid-season the rounds not yet run simply 404
    and it steps back. Capped at three so a stale season table can never
    spend the whole HTTP budget."""
    sea = discover(ctx)
    if sea[0] == 0:
        sea = pick_season(ctx)       # the site is unreachable; use the table
    if sea[0] == 0:
        return [[], "", 0, False]
    current = sea[0] == ctx.now.year
    cls = klass(ctx)[0]
    yy = str(sea[0])[2:]
    for i in range(3):
        if i >= len(sea[1]):
            break
        idx = sea[1][i][0]
        rnd = sea[1][i][1]
        name = yy + "_" + str(idx) + "_" + rnd + "_" + cls + "_PTS_points.pdf"
        url = READER + RESULTS + str(sea[0]) + "/" + rnd + "/" + name
        r = http.get(url, ttl_seconds = 21600)
        if r["status_code"] != 200:
            continue
        rows = parse_rows(str(r["body"]))
        if len(rows) >= 3:
            return [rows, rnd, sea[0], current]
    return [[], "", sea[0], current]


def draw_table(c, ctx, rows, rnd, year, current, start):
    cls = klass(ctx)
    header(c, cls[2], "MOTOAMERICA", title_line(c, cls, year, rnd, current),
           "PTS")
    CW = 87
    COLS = [L, L + CW + 4]
    vrule(c, L + CW + 2)
    for i in range(6):
        k = start + i
        if k >= len(rows):
            break
        row = rows[k]
        lead = k == 0
        entry(c, COLS[i // 3], CW, row[0], row[1], row[2], cls[2],
              9 + (i % 3) * 8,
              "amber" if lead else DIM,
              INK if lead else SOFT,
              row[3], INK if lead else SOFT)


def title(c, ctx):
    c.clear()
    s = standings(ctx)
    if len(s[0]) == 0:
        card(c, "NO MOTOAMERICA DATA", "RESULTS FEED UNAVAILABLE")
        return
    draw_table(c, ctx, s[0], s[1], s[2], s[3], 0)


def chase(c, ctx):
    c.clear()
    s = standings(ctx)
    if len(s[0]) == 0:
        # No rows at all is a failed feed, not an empty championship. The
        # two need different cards or the panel tells a comforting lie.
        card(c, "NO MOTOAMERICA DATA", "RESULTS FEED UNAVAILABLE")
        return
    if len(s[0]) <= 6:
        card(c, "FULL FIELD SHOWN", "ONLY SIX RIDERS CLASSIFIED",
             accent = "#78DCFF", head_color = "#78DCFF")
        return
    draw_table(c, ctx, s[0], s[1], s[2], s[3], 6)
