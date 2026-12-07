# DESIGN. This is a mountain-operations board, not a snow-depth readout.
# Identity is STRATTON MOUNTAIN (or STRATTON MTN when the header is tight)
# plus a small peak glyph in icy blue, so the app is recognizable when it
# rotates in after a neighbor. Each page has one
# hero: open lifts, or trails open over the mountain total. Status color is
# catalog semantics — green open, amber hold, pale slate closed — so a normal
# night close does not shout in alarm red, but the closed-day hero (0/14,
# 0/123) and MTN CLOSED flag stay bright enough to read on the panel. Trails
# break down by the familiar difficulty glyphs. Content stays inside the
# scroll safe zone (x 10..182).

SAFE_L = 10
SAFE_R = 182

BG = "#05070E"
INK = "#F4F7FF"
DIM = "#6E7A94"
ICE = "#7EC8E3"
OPEN_C = "#00DC46"
HOLD_C = "#FFB020"
CLOSED_C = "#B4BCC8"
UNKNOWN_C = "#C5CAD6"
# 0-open heroes and totals. DIM (#6E7A94) on BG (#05070E) is almost
# unreadable on a physical Scroll when the mountain is closed (the
# default LIVE+ALL winter view: a dim "0" and slate names).
ZERO_C = "#C5CAD6"
AMBER = "#E8B04A"
OFFLINE = "#3C4043"

EASY_C = "#22C55E"
BLUE_C = "#4C8DFF"
BLACK_C = "#E8E8E8"
PARK_C = "#F0C040"

FONTH = {"16x20": 20, "10x16": 16, "10x15_outline": 15, "8x12": 12,
         "6x8": 8, "5x7": 7, "4x5": 5}

NODATA_FONTS = ["10x16", "6x8", "5x7", "4x5"]

# 7x7 peak used as the app's identity mark.
PEAK = """
...#...
..###..
.#.#.#.
#######
..#.#..
.##.##.
#.....#
"""

# Public Stratton snow report. Same unauthenticated feed resort-service
# polls for internal resort ID 1.
# The panel refresh in manifest.yaml is 120s. PAGE_STEP is that same
# interval: name frames use the GDN Frames pattern
# (frame = ctx.now.unix // PAGE_STEP), so each render the panel shows
# advances exactly one frame. A 60s step with a 120s refresh would skip
# every other chunk. The feed's own Cache-Control is max-age=180, so
# http.get ttl stays 180s — guidelines say keep ttl with how fast the
# hop moves, and not to drop to 60 unless the source is genuinely live.
# Refresh and ttl are therefore intentionally different.
FEED_URL = "https://snowreporting.herokuapp.com/feed?resortId=1"
FEED_TTL = 180
# Must match manifest.yaml `refresh: 120`.
PAGE_STEP = 120

# Open-trail name grid: 4x5, 3 columns x 4 rows (5px glyph + 1px gap,
# y 8/14/20/26, ending at y 31). Three trail pages x 12 names = 36 names
# per panel rotation, then the frame advances. A 5th row would start at y 32.
TRAIL_COLS = 3
TRAIL_ROWS = 4
TRAIL_CELLS = 12

# Labelled sample day for DEMO mode only — a mixed morning so hold/open
# colors can be previewed when the live mountain is closed for the night.
DEMO_LIFTS = [
    ["GONDOLA", "open"],
    ["URSA EXPRESS", "open"],
    ["AMERICAN EXPRESS", "hold"],
    ["SUNRISE EXPRESS", "open"],
    ["SNOW BOWL EXPRESS", "open"],
    ["SOLSTICE", "open"],
    ["SHOOTING STAR", "open"],
    ["SOUTH AMERICAN", "open"],
    ["VILLAGER", "open"],
    ["TAMARACK", "closed"],
    ["CUB CARPET", "closed"],
    ["THEODORE CARPET", "closed"],
    ["TYRO TUBE", "closed"],
    ["OSO CARPET", "closed"],
]

# Open/total by difficulty, matching the feed's current roster size (123).
DEMO_DIFF = [
    ["easy", 28, 41],
    ["intermediate", 22, 41],
    ["expert", 10, 23],
    ["extreme terrain", 4, 16],
    ["terrain park", 2, 2],
]

# 66 open trails — the same counts as DEMO_DIFF — using real Stratton names
# so OPEN mode can page through a realistic daytime roster.
DEMO_TRAILS = [
    ["DANIEL'S WEB", "easy"],
    ["DOWNTOWNER", "easy"],
    ["STAGE 1", "easy"],
    ["TYROLIENNE", "easy"],
    ["VILLAGE WALK", "easy"],
    ["CABOT'S RUN", "easy"],
    ["CRAIG'S RUN", "easy"],
    ["DANIEL WEBSTER", "easy"],
    ["ETHAN'S ALLEY", "easy"],
    ["FLUKEY'S RUN", "easy"],
    ["GRIZZLY ACCESS", "easy"],
    ["HEMLOCK", "easy"],
    ["LAD'S LEGACY", "easy"],
    ["LOWER TAMARACK", "easy"],
    ["MARK'S RUN", "easy"],
    ["OLD LOG ROAD", "easy"],
    ["OVERPASS", "easy"],
    ["RUNAWAY", "easy"],
    ["UNDERPASS", "easy"],
    ["YODELER EXPRESS", "easy"],
    ["91", "easy"],
    ["BIG BEN", "easy"],
    ["CHURCHILL DOWNS", "easy"],
    ["HOME RUN", "easy"],
    ["MAIN LINE", "easy"],
    ["SOLSTICE WAY", "easy"],
    ["MIKE'S WAY", "easy"],
    ["WORK ROAD", "easy"],
    ["BUCK SHOT", "intermediate"],
    ["ECLIPSE", "intermediate"],
    ["EMERALD FOREST", "intermediate"],
    ["MOONBEAM", "intermediate"],
    ["WEST PILOT", "intermediate"],
    ["BEELINE", "intermediate"],
    ["BETWIXT", "intermediate"],
    ["DUCK SOUP", "intermediate"],
    ["LOWER STANDARD", "intermediate"],
    ["OLD SMOOTHIE", "intermediate"],
    ["SNOW BOWL ALLEY", "intermediate"],
    ["SPILLWAY", "intermediate"],
    ["SUNTANNER", "intermediate"],
    ["TINK'S LINK", "intermediate"],
    ["WHITE BIRCH", "intermediate"],
    ["YODELER", "intermediate"],
    ["GENTLE BEN", "intermediate"],
    ["NUMBER 6", "intermediate"],
    ["SUNBEAM", "intermediate"],
    ["WAY HOME", "intermediate"],
    ["BEAR BOTTOM", "intermediate"],
    ["BLACK BEAR", "intermediate"],
    ["CABIN FEVER", "expert"],
    ["DANCING BEAR", "expert"],
    ["DIAMOND IN THE ROUGH", "expert"],
    ["RISING STAR", "expert"],
    ["BIG D", "expert"],
    ["POLAR BEAR", "expert"],
    ["THE CHUTE", "expert"],
    ["UPPER LIFTLINE", "expert"],
    ["UPPER STANDARD", "expert"],
    ["UPPER TAMARACK", "expert"],
    ["FREE FALL", "extreme terrain"],
    ["VERTIGO", "extreme terrain"],
    ["WHY NOT", "extreme terrain"],
    ["WORLD CUP", "extreme terrain"],
    ["EAST BYRNES SIDE", "terrain park"],
    ["TYROLIENNE PARK", "terrain park"],
]


def clip(c, text, font, maxw):
    t = str(text)
    if c.text_width(t, font) <= maxw:
        return t
    for k in range(len(t), 0, -1):
        if c.text_width(t[:k], font) <= maxw:
            return t[:k]
    return ""


def clip_words(c, text, font, maxw):
    """Like clip(), but backs up to the last whole word so a cell never
    ends mid-word ('DANCING BEA' -> 'DANCING', 'OLD SMOOTHI' -> 'OLD').
    Keeps the truncated form only when there is no space to fall back to."""
    t = clip(c, text, font, maxw)
    if t == str(text):
        return t
    sp = t.rfind(" ")
    if sp >= 3:
        return t[:sp]
    return t


def fit_clip(c, text, fonts, maxw):
    pick = fonts[len(fonts) - 1]
    for f in fonts:
        if c.text_width(text, f) <= maxw:
            pick = f
            break
    return [pick, clip(c, text, pick, maxw)]


def get(obj, key, fallback=None):
    if obj == None or type(obj) != "dict":
        return fallback
    v = obj.get(key, fallback)
    return fallback if v == None else v


def num(s, fallback=-1):
    t = str(s).strip()
    neg = t.startswith("-")
    if neg or t.startswith("+"):
        t = t[1:]
    d = ""
    for ch in t.elems():
        if ch >= "0" and ch <= "9":
            d += ch
    if d == "" or len(d) != len(t):
        return fallback
    v = int(d)
    return -v if neg else v


def safe_l(c):
    return SAFE_L if c.width >= 128 else 2


def safe_r(c):
    return SAFE_R if c.width >= 128 else (c.width - 3)


def peak(c, x, y, color):
    c.sprite(PEAK, x, y, color=color)


def mountain_name(c, maxw):
    """Pick the longest identity that fits maxw at 4x5.

    STRATTON MOUNTAIN is 78px; STRATTON MTN is 54px; STRATTON is 36px.
    The full name is used whenever the header's remaining run allows it."""
    for name in ["STRATTON MOUNTAIN", "STRATTON MTN", "STRATTON"]:
        if c.text_width(name, "4x5") <= maxw:
            return name
    return clip(c, "STRATTON MTN", "4x5", maxw)


def draw_identity(c, sl, sr, reserved=0):
    """Peak + mountain name. reserved is the right-hand run (page label and
    flags) that the name must not enter. Returns the name's right edge + 1."""
    ix = sl + 10
    name = mountain_name(c, sr - reserved - 4 - ix + 1)
    c.text(name, ix, 2, font="4x5", color=ICE)
    return ix + c.text_width(name, "4x5")


def nodata(c, title, sub):
    """Offline / bad-feed screen. Identity stays so a neighbor app's failure
    cannot be mistaken for this one."""
    c.fill(BG)
    sl = safe_l(c)
    sr = safe_r(c)
    maxw = sr - sl + 1
    peak(c, sl, 1, ICE)
    # Peak is 7px; the name starts 3px past it. On a 192 panel with no
    # page label, STRATTON MOUNTAIN (78px) fits; 64px falls back to MTN.
    draw_identity(c, sl, sr)
    # Header occupies y 1-7. A 10x16 title at y 10 ran through a 5x7 sub
    # at y 24 (10+16=26). Start the title at y 8 and place the sub 2px
    # under its measured height, last-rung 4x5 if needed so it ends at y 31.
    t = fit_clip(c, title, NODATA_FONTS, maxw)
    c.text(t[1], c.width // 2, 8, font=t[0], color=AMBER, align="center")
    sy = 8 + FONTH[t[0]] + 2
    subf = "4x5" if sy + 7 > 32 else "5x7"
    if sy + FONTH[subf] > 32:
        sy = 32 - FONTH[subf]
    d = fit_clip(c, sub, [subf, "4x5"], maxw)
    c.text(d[1], c.width // 2, sy, font=d[0], color=DIM, align="center")


def empty_screen(c, title, sub):
    """Feed answered, but there was nothing to count. Not an error."""
    c.fill(BG)
    sl = safe_l(c)
    sr = safe_r(c)
    maxw = sr - sl + 1
    peak(c, sl, 1, ICE)
    draw_identity(c, sl, sr)
    t = fit_clip(c, title, NODATA_FONTS, maxw)
    c.text(t[1], c.width // 2, 8, font=t[0], color=OPEN_C, align="center")
    sy = 8 + FONTH[t[0]] + 2
    subf = "4x5" if sy + 7 > 32 else "5x7"
    if sy + FONTH[subf] > 32:
        sy = 32 - FONTH[subf]
    d = fit_clip(c, sub, [subf, "4x5"], maxw)
    c.text(d[1], c.width // 2, sy, font=d[0], color=DIM, align="center")


def calm_empty(c, data, page, title, sub):
    """Open-only, nothing running. Same chrome as a live page so DEMO /
    MTN CLOSED still show, but a green all-clear instead of an amber error."""
    c.fill(BG)
    sl = safe_l(c)
    sr = safe_r(c)
    if c.width >= 128:
        rail = AMBER if data["operating"] == "CLOSED" or data["n_open"] == 0 else OFFLINE
        c.rect(0, 0, 1, 31, fill=rail)
    header(c, data, page)
    maxw = sr - sl + 1
    # Header occupies y 1-7. Title starts at y 10; sub sits 2px under it.
    t = fit_clip(c, title, ["10x16", "6x8", "5x7", "4x5"], maxw)
    c.text(t[1], c.width // 2, 10, font=t[0], color=OPEN_C, align="center")
    sy = 10 + FONTH[t[0]] + 2
    subf = "4x5" if sy + 7 > 32 else "5x7"
    if sy + FONTH[subf] > 32:
        sy = 32 - FONTH[subf]
    d = fit_clip(c, sub, [subf, "4x5"], maxw)
    c.text(d[1], c.width // 2, sy, font=d[0], color=DIM, align="center")


def lift_status(sid):
    if sid == 0:
        return "open"
    if sid == 1:
        return "closed"
    if sid == 2:
        return "hold"
    return "unknown"


def trail_status(sid):
    if sid == 0:
        return "open"
    if sid == 6:
        return "closed"
    return "unknown"


def status_color(st):
    if st == "open":
        return OPEN_C
    if st == "hold":
        return HOLD_C
    if st == "closed":
        return CLOSED_C
    return UNKNOWN_C


def status_rank(st):
    # Hold first (attention), then open, unknown, closed.
    if st == "hold":
        return 0
    if st == "open":
        return 1
    if st == "unknown":
        return 2
    return 3


def short_lift(name):
    t = str(name).upper()
    if t == "AMERICAN EXPRESS":
        return "AMEX"
    if t == "SOUTH AMERICAN":
        return "S AMER"
    if t == "SHOOTING STAR":
        return "SHOOTING"
    if t.endswith(" EXPRESS"):
        return t[:len(t) - 8]
    if t.endswith(" CARPET"):
        return t[:len(t) - 7]
    if t.endswith(" TUBE"):
        return t[:len(t) - 5]
    return t


def short_trail(name):
    """Uppercase, first leg of comma-joined connectors, and compact
    prefixes/suffixes so names fit a 3-column 4x5 cell (~52px after the
    difficulty swatch)."""
    t = str(name).upper().strip()
    sp = t.find(",")
    if sp > 0:
        t = t[:sp].strip()
    if t.startswith("LOWER "):
        t = "L " + t[6:]
    if t.startswith("UPPER "):
        t = "U " + t[6:]
    t = t.replace("WEST MEADOW", "W MEADOW")
    if t.endswith(" JUNCTION"):
        t = t[:len(t) - 9] + " JCT"
    if t.endswith(" FALL LINE"):
        t = t[:len(t) - 10] + " FALL"
    if t.endswith(" ROAD"):
        t = t[:len(t) - 5] + " RD"
    if t.endswith(" LINK"):
        t = t[:len(t) - 5]
    if t.endswith(" FALL"):
        # 'FRANK'S FALL' (57px) overruns a 3-col cell after the swatch.
        t = t.replace("FRANK'S FALL", "FRANK FALL")
        if t.endswith(" FALL") and t.startswith("FRANK'S"):
            t = "FRANK FALL"
    if t.endswith(" EXPRESS"):
        # 'YODELER EXP' is 52px, one over a 3-col cell; keep EXP so it
        # does not collapse into the separate 'YODELER' trail.
        t = t[:len(t) - 8] + " EXP"
        if t == "YODELER EXP":
            t = "YODLR EXP"
    if t.endswith(" SMOOTHIE"):
        t = t[:len(t) - 3]  # 'OLD SMOOTH'
    if t == "TYROLIENNE PARK":
        t = "TYRO PARK"
    if t.endswith(" ACCESS"):
        t = t[:len(t) - 7]
    if t.endswith(" FOREST"):
        t = t[:len(t) - 7]
    if t.endswith(" DOWNS"):
        t = t[:len(t) - 6]
    if t.endswith(" SIDE"):
        t = t[:len(t) - 5]
    if t.endswith(" ALLEY"):
        t = t[:len(t) - 6]
    if t.endswith(" WALK"):
        t = t[:len(t) - 5]
    if t.endswith(" LEGACY"):
        t = t[:len(t) - 7].strip()
    if t == "DANIEL WEBSTER":
        t = "WEBSTER"
    if t == "DIAMOND IN THE ROUGH":
        t = "DIAMOND"
    return t


def diff_color(key):
    for meta in diff_meta():
        if meta[0] == key:
            return meta[2]
    return UNKNOWN_C


def diff_rank(key):
    i = 0
    for meta in diff_meta():
        if meta[0] == key:
            return i
        i += 1
    return 99


def open_trails(data):
    """Open trails, grouped by difficulty then by name."""
    items = []
    for row in data.get("trails", []):
        if row["status"] == "open":
            items.append(row)
    ordered = []
    for row in items:
        r = diff_rank(row["difficulty"])
        n = row["name"]
        inserted = False
        for i in range(len(ordered)):
            orow = ordered[i]
            cmp = diff_rank(orow["difficulty"])
            if r < cmp or (r == cmp and n < orow["name"]):
                ordered = ordered[:i] + [row] + ordered[i:]
                inserted = True
                break
        if not inserted:
            ordered.append(row)
    return ordered


def diff_key(raw):
    t = str(raw).strip().lower()
    if t == "easy":
        return "easy"
    if t == "intermediate":
        return "intermediate"
    if t == "advanced intermediate" or t == "expert":
        return "expert"
    if t == "extreme terrain":
        return "extreme terrain"
    if t == "terrain park":
        return "terrain park"
    return "other"


def diff_meta():
    # Order and paint for the trails breakdown. "other" is omitted unless
    # the live feed hands back an unfamiliar difficulty.
    return [
        ["easy", "EASY", EASY_C],
        ["intermediate", "BLUE", BLUE_C],
        ["expert", "BLK", BLACK_C],
        ["extreme terrain", "EXT", BLACK_C],
        ["terrain park", "PARK", PARK_C],
        ["other", "OTH", UNKNOWN_C],
    ]


def blank_data(error):
    return {
        "ok": False,
        "demo": False,
        "error": error,
        "operating": "",
        "lifts": [],
        "n_open": 0,
        "n_hold": 0,
        "n_closed": 0,
        "n_unknown": 0,
        "n_lifts": 0,
        "trails_open": 0,
        "trails_total": 0,
        "trails": [],
        "diff": [],
    }


def finish_lifts(data, lifts):
    # Insertion sort by rank so Starlark does not need a key= sort.
    ordered = []
    for row in lifts:
        inserted = False
        r = status_rank(row["status"])
        for i in range(len(ordered)):
            if r < status_rank(ordered[i]["status"]):
                ordered = ordered[:i] + [row] + ordered[i:]
                inserted = True
                break
        if not inserted:
            ordered.append(row)
    n_open = 0
    n_hold = 0
    n_closed = 0
    n_unknown = 0
    for row in ordered:
        st = row["status"]
        if st == "open":
            n_open += 1
        elif st == "hold":
            n_hold += 1
        elif st == "closed":
            n_closed += 1
        else:
            n_unknown += 1
    data["lifts"] = ordered
    data["n_open"] = n_open
    data["n_hold"] = n_hold
    data["n_closed"] = n_closed
    data["n_unknown"] = n_unknown
    data["n_lifts"] = len(ordered)
    return data


def finish_diffs(data, counts):
    rows = []
    for meta in diff_meta():
        key = meta[0]
        pair = counts.get(key, [0, 0])
        if key == "other" and pair[1] == 0:
            continue
        rows.append({
            "key": key,
            "label": meta[1],
            "color": meta[2],
            "open": pair[0],
            "total": pair[1],
        })
    data["diff"] = rows
    return data


def demo_data():
    data = blank_data("")
    data["ok"] = True
    data["demo"] = True
    data["operating"] = "OPEN"
    lifts = []
    for row in DEMO_LIFTS:
        lifts.append({"name": row[0], "status": row[1]})
    data = finish_lifts(data, lifts)
    counts = {}
    open_n = 0
    total_n = 0
    for row in DEMO_DIFF:
        counts[row[0]] = [row[1], row[2]]
        open_n += row[1]
        total_n += row[2]
    data["trails_open"] = open_n
    data["trails_total"] = total_n
    trails = []
    for row in DEMO_TRAILS:
        trails.append({"name": row[0], "status": "open", "difficulty": row[1]})
    data["trails"] = trails
    return finish_diffs(data, counts)


def parse_feed(j):
    if j == None or type(j) != "dict":
        return blank_data("offline")
    areas = get(j, "MountainAreas", None)
    if areas == None or type(areas) != "list":
        return blank_data("offline")
    data = blank_data("")
    data["ok"] = True
    op = str(get(j, "OperatingStatus", "")).upper()
    data["operating"] = op
    lifts = []
    counts = {}
    trails_open = 0
    trails_total = 0
    trails = []
    for area in areas:
        if type(area) != "dict":
            continue
        for raw in get(area, "Lifts", []) or []:
            if type(raw) != "dict":
                continue
            name = str(get(raw, "Name", "")).strip()
            if name == "":
                continue
            lifts.append({
                "name": name.upper(),
                "status": lift_status(num(get(raw, "StatusId", -1), -1)),
            })
        for raw in get(area, "Trails", []) or []:
            if type(raw) != "dict":
                continue
            name = str(get(raw, "Name", "")).strip()
            trails_total += 1
            st = trail_status(num(get(raw, "StatusId", -1), -1))
            if st == "open":
                trails_open += 1
            key = diff_key(get(raw, "Difficulty", ""))
            pair = counts.get(key, [0, 0])
            pair = [pair[0] + (1 if st == "open" else 0), pair[1] + 1]
            counts[key] = pair
            # Only keep OPEN trail names. ALL-mode trails draws difficulty
            # counts, not the 123-name roster, so storing every closed row
            # is wasted Starlark work on every render.
            if st == "open" and name != "":
                trails.append({
                    "name": name.upper(),
                    "status": st,
                    "difficulty": key,
                })
    data["trails_open"] = trails_open
    data["trails_total"] = trails_total
    data["trails"] = trails
    data = finish_lifts(data, lifts)
    data = finish_diffs(data, counts)
    if data["n_lifts"] == 0 and data["trails_total"] == 0:
        data["ok"] = False
        data["error"] = "empty"
    return data


def load_data(ctx):
    mode = str(ctx.inputs.get("mode", "LIVE")).strip().upper()
    if mode == "DEMO":
        data = demo_data()
    else:
        r = http.get(FEED_URL, ttl_seconds=FEED_TTL)
        if r["status_code"] != 200 or not r["json"]:
            data = blank_data("offline")
        else:
            data = parse_feed(r["json"])
    # show=OPEN lists only what's running. Default ALL, because a night
    # close would otherwise be an empty "NO LIFTS OPEN" screen.
    data["open_only"] = str(ctx.inputs.get("show", "ALL")).strip().upper() == "OPEN"
    return data


def rail_color(data):
    if data["n_hold"] > 0:
        return HOLD_C
    if data["n_open"] > 0:
        return OPEN_C
    # Closed or not-yet-open: amber, not OFFLINE, which disappears into BG.
    return AMBER


def page_label(c, data, page):
    """Page word in the header. Open-only is spelled out on scroll widths
    ('OPEN LIFTS') so the toggle is visible; 64px only has room for 'OPEN'.
    trails2 / trails3 list open names even in ALL mode, so they share the
    OPEN TRAILS label rather than the raw function name."""
    if page == "TRAILS2" or page == "TRAILS3" or page == "TRLS":
        page = "TRAILS"
    names_list = page == "TRAILS" and (data.get("open_only", False) or data.get("names_page", False))
    if not data.get("open_only", False) and not data.get("names_page", False):
        return page
    if c.width >= 128:
        if names_list or page == "TRAILS":
            return "OPEN TRAILS"
        return "OPEN LIFTS"
    return "OPEN"


def header(c, data, page, mark="", tally=""):
    """Identity row: peak + mountain name + page label, plus DEMO / MTN CLOSED
    and an optional '1/2' page mark or '12/123' tally. Flags are measured and
    drawn first so the name can be STRATTON MOUNTAIN when it fits, STRATTON
    MTN otherwise."""
    sl = safe_l(c)
    sr = safe_r(c)
    peak(c, sl, 1, ICE)
    # Right-side flags first. "MTN CLOSED" at 4x5 is 47px; the DEMO badge
    # is text + 2*pad (badge() has no right-align).
    rx = sr
    if data["demo"]:
        dw = c.text_width("DEMO", "4x5") + 4
        c.badge("DEMO", rx - dw + 1, 0, color=BG, bg=AMBER, font="4x5", pad=2)
        rx = rx - dw - 3
    if data["operating"] == "CLOSED":
        tag = "MTN CLOSED"
        tw = c.text_width(tag, "4x5")
        c.text(tag, rx, 2, font="4x5", color=AMBER, align="right")
        rx = rx - tw - 3
    if mark != "":
        mw = c.text_width(mark, "4x5")
        c.text(mark, rx, 2, font="4x5", color=DIM, align="right")
        rx = rx - mw - 3
    if tally != "":
        tw = c.text_width(tally, "4x5")
        tcol = OPEN_C if data["trails_open"] > 0 else ZERO_C
        c.text(tally, rx, 2, font="4x5", color=tcol, align="right")
        rx = rx - tw - 3
    label = page_label(c, data, page)
    ix = sl + 10
    # 4px gutter between the name and the page word, 4px before the flags.
    # "OPEN TRAILS" at 4x5 is 50px — the worst-case page label. When DEMO,
    # a tally, and a page mark are all present, drop down to "TRAILS" (or
    # no page word) so the identity stays at least STRATTON, never "STRATTO".
    options = [label]
    if label == "OPEN TRAILS":
        options = ["OPEN TRAILS", "TRAILS", ""]
    elif label == "OPEN LIFTS":
        options = ["OPEN LIFTS", "LIFTS", ""]
    name = ""
    pick = label
    for lab in options:
        reserved = 4
        if lab != "":
            reserved = reserved + c.text_width(lab, "4x5") + 4
        cand = mountain_name(c, rx - reserved - ix + 1)
        pick = lab
        name = cand
        if cand == "STRATTON MOUNTAIN" or cand == "STRATTON MTN" or cand == "STRATTON":
            break
    c.text(name, ix, 2, font="4x5", color=ICE)
    if pick != "":
        px = ix + c.text_width(name, "4x5") + 4
        c.text(clip(c, pick, "4x5", rx - 4 - px + 1), px, 2, font="4x5", color=INK)
    return rx


def draw_count_pair(c, x, y, n, label, color):
    """'3 HOLD' at 4x5, value in status color, label dim. Returns width."""
    ns = str(n)
    c.text(ns, x, y, font="4x5", color=color)
    lx = x + c.text_width(ns, "4x5") + 2
    c.text(label, lx, y, font="4x5", color=DIM)
    return c.text_width(ns, "4x5") + 2 + c.text_width(label, "4x5")


def lift_row(c, x, y, row, maxw):
    # 2x2 status square, then a clipped short name. 1px buffers around the
    # square so the 4x5 glyphs never touch it.
    col = status_color(row["status"])
    c.rect(x, y + 1, x + 1, y + 2, fill=col)
    name = clip(c, short_lift(row["name"]), "4x5", maxw - 4)
    c.text(name, x + 4, y, font="4x5", color=col)


def lifts(c, ctx):
    data = load_data(ctx)
    if not data["ok"]:
        if data["error"] == "empty":
            empty_screen(c, "NO LIFTS LISTED", "CHECK BACK LATER")
        else:
            nodata(c, "NO LIFT DATA", "TRY AGAIN LATER")
        return

    if data.get("open_only", False) and data["n_open"] == 0:
        # Header already carries MTN CLOSED; the sub reports the roster
        # size so the two lines are not the same fact twice.
        if data["n_lifts"] > 0:
            sub = "0 OF " + str(data["n_lifts"])
        elif data["operating"] == "CLOSED":
            sub = "MOUNTAIN CLOSED"
        else:
            sub = "CHECK BACK LATER"
        calm_empty(c, data, "LIFTS", "NO LIFTS OPEN", sub)
        return

    c.fill(BG)
    if c.width >= 128:
        c.rect(0, 0, 1, 31, fill=rail_color(data))

        # Page the name list before drawing the header so a '1/2' mark can
        # be reserved and the mountain name shortened if the run is tight.
        # 8 cells (2 columns x 4 rows) cannot hold all 14 lifts.
        items = data["lifts"]
        if data.get("open_only", False):
            open_items = []
            for row in items:
                if row["status"] == "open":
                    open_items.append(row)
            items = open_items
        cols = 2
        rows = 4
        cells = cols * rows
        pages = (len(items) + cells - 1) // cells
        if pages < 1:
            pages = 1
        frame = 0
        mark = ""
        if pages > 1:
            frame = int(ctx.now.unix // PAGE_STEP) % pages
            mark = str(frame + 1) + "/" + str(pages)
        header(c, data, "LIFTS", mark)

        # Hero open count at 16x20, y 8-27. HOLD/CLOSED sit to its right,
        # stacked, so they never run under the 20px digits. Left column is
        # measured first; the name grid takes whatever remains to SAFE_R.
        hero = str(data["n_open"])
        hx = SAFE_L
        hcol = OPEN_C if data["n_open"] > 0 else ZERO_C
        # Closed / zero-open day: 10x16 "0" plus "/14", same anatomy as
        # the trails 0/123 hero, so the name grid is not squeezed by a
        # 16x20 zero plus a trailing total.
        if data["n_open"] == 0 and data["n_lifts"] > 0:
            total = "/" + str(data["n_lifts"])
            c.text(hero, hx, 8, font="10x16", color=hcol)
            tx = hx + c.text_width(hero, "10x16") + 1
            c.text(total, tx, 15, font="6x8", color=ZERO_C)
            col_x = tx + c.text_width(total, "6x8") + 4
        else:
            c.text(hero, hx, 8, font="16x20", color=hcol)
            col_x = hx + c.text_width(hero, "16x20") + 4
        c.text("OPEN", col_x, 10, font="5x7", color=hcol)
        # "14 CLOSED" at 4x5 is 38px; that is the worst-case stacked label.
        draw_count_pair(c, col_x, 19, data["n_hold"], "HOLD", HOLD_C if data["n_hold"] > 0 else DIM)
        draw_count_pair(c, col_x, 25, data["n_closed"], "CLOSED", CLOSED_C)
        left_end = col_x + c.text_width("14 CLOSED", "4x5")

        # Name grid: 2 columns, 4 rows of 4x5 at a 5px glyph + 1px gap
        # (y 8,14,20,26, ending at y 30). 3 columns clipped mid-word
        # ("GONDOL", "TAMARA"); two columns fit the abbreviated names
        # (VILLAGER, TAMARACK, SNOW BOWL). A 5th row would start at y 32.
        gx = left_end + 6
        grid_w = SAFE_R - gx + 1
        cw = grid_w // cols
        start = frame * cells
        shown = items[start:start + cells]
        for i in range(len(shown)):
            col = i % cols
            row = i // cols
            x = gx + col * cw
            y = 8 + row * 6
            lift_row(c, x, y, shown[i], cw - 2)
    else:
        # 64px: counts only. Names will not fit next to a readable hero.
        header(c, data, "LIFTS")
        hero = str(data["n_open"])
        if data["n_open"] == 0 and data["n_lifts"] > 0:
            hero = hero + "/" + str(data["n_lifts"])
        hcol = OPEN_C if data["n_open"] > 0 else ZERO_C
        h = fit_clip(c, hero, ["10x16", "6x8"], c.width - 20)
        c.text(h[1], 2, 8, font=h[0], color=hcol)
        c.text("OPEN", 2 + c.text_width(h[1], h[0]) + 2, 16, font="4x5",
               color=hcol)
        draw_count_pair(c, 2, 26, data["n_hold"], "HOLD", HOLD_C if data["n_hold"] > 0 else DIM)
        # CLOSED is right-aligned so the two 4x5 pairs do not collide when
        # both values are two digits ("14 HOLD" is 30px, "14 CLOSED" is 38px,
        # and 2+30+2+38 already overflows 64 — so HOLD stays left, CLOSED
        # right, and they only meet on an impossible 14/14 split of 14 lifts).
        cs = str(data["n_closed"]) + " CLOSED"
        c.text(cs, c.width - 3, 26, font="4x5", color=CLOSED_C, align="right")


# Difficulty glyphs, 5x5, recolored per kind.
CIRCLE = """
.###.
#...#
#...#
#...#
.###.
"""
SQUARE = """
#####
#...#
#...#
#...#
#####
"""
DIAMOND = """
..#..
.#.#.
#...#
.#.#.
..#..
"""
DOUBLE = """
.#.#.
#.#.#
.#.#.
#.#.#
.#.#.
"""
PARK = """
#...#
#.#.#
#####
#.#.#
#...#
"""


def diff_sprite(key):
    if key == "easy":
        return CIRCLE
    if key == "intermediate":
        return SQUARE
    if key == "expert":
        return DIAMOND
    if key == "extreme terrain":
        return DOUBLE
    return PARK


def trail_row(c, x, y, row, maxw):
    """2x2 difficulty swatch (two squares for extreme) plus a clipped name
    in the difficulty color. 1px buffer between the swatch and the 4x5
    glyphs, same anatomy as lift_row."""
    col = diff_color(row["difficulty"])
    c.rect(x, y + 1, x + 1, y + 2, fill=col)
    nx = x + 4
    budget = maxw - 4
    if row["difficulty"] == "extreme terrain":
        # Second square marks a double-black so it is not read as a single
        # diamond ('THE CHUTE' and 'VERTIGO' would otherwise share a color).
        c.rect(x + 3, y + 1, x + 4, y + 2, fill=col)
        nx = x + 7
        budget = maxw - 7
    name = clip_words(c, short_trail(row["name"]), "4x5", budget)
    c.text(name, nx, y, font="4x5", color=col)


def name_slice(items, slot, slots, unix):
    """Pick this page's 12-name chunk. `slots` is how many trail pages
    share the list (3 in OPEN, 2 in ALL). When there are fewer chunks
    than slots, later slots return ok=False so the caller can draw a
    non-duplicate fallback — the GDN SDK has no way to skip a declared
    page, and an empty frame would look blank on the Scroll."""
    n = len(items)
    chunks = (n + TRAIL_CELLS - 1) // TRAIL_CELLS
    if chunks < 1:
        return [[], "", False]
    if slots > chunks:
        if slot >= chunks:
            return [[], "", False]
        chunk = slot
    else:
        frame = int(unix // PAGE_STEP)
        chunk = (frame * slots + slot) % chunks
    shown = items[chunk * TRAIL_CELLS:chunk * TRAIL_CELLS + TRAIL_CELLS]
    mark = ""
    if chunks > 1:
        mark = str(chunk + 1) + "/" + str(chunks)
    return [shown, mark, True]


def trail_tally(data):
    return str(data["trails_open"]) + "/" + str(data["trails_total"])


def begin_trail_canvas(c, data):
    c.fill(BG)
    sl = safe_l(c)
    sr = safe_r(c)
    if c.width >= 128:
        rail = OPEN_C if data["trails_open"] > 0 else AMBER
        c.rect(0, 0, 1, 31, fill=rail)
    return [sl, sr]


def draw_trail_name_grid(c, data, shown, mark):
    """Full-width 3x4 name grid. The 12/123 tally lives in the header so
    a left-side hero does not steal a column (a ~40px leftover would clip
    names like 'DRIFTER LINK')."""
    data["names_page"] = True
    sl = safe_l(c)
    sr = safe_r(c)
    header(c, data, "TRAILS", mark, trail_tally(data))
    if c.width < 128:
        # 64px cannot hold 3 columns; show the tally as the hero.
        hero = trail_tally(data)
        hcol = OPEN_C if data["trails_open"] > 0 else ZERO_C
        h = fit_clip(c, hero, ["10x16", "6x8", "5x7"], c.width - 6)
        c.text(h[1], 2, 8, font=h[0], color=hcol)
        c.text("OPEN", 2, 26, font="4x5", color=hcol)
        return
    span = sr - sl + 1
    cw = span // TRAIL_COLS
    for i in range(len(shown)):
        col = i % TRAIL_COLS
        row = i // TRAIL_COLS
        x = sl + col * cw
        y = 8 + row * 6
        # 2px reserved so a long 4x5 name cannot run into the next swatch.
        trail_row(c, x, y, shown[i], cw - 2)


def draw_trail_counts(c, data):
    """Open/total hero plus difficulty rows. Used as the ALL-mode trails
    page, and as an OPEN-mode fallback when an extra page would only
    repeat names already on screen this rotation."""
    sl = safe_l(c)
    sr = safe_r(c)
    header(c, data, "TRAILS")
    if c.width < 128:
        hero = trail_tally(data)
        hcol = OPEN_C if data["trails_open"] > 0 else ZERO_C
        h = fit_clip(c, hero, ["10x16", "6x8", "5x7"], c.width - 6)
        c.text(h[1], 2, 8, font=h[0], color=hcol)
        c.text("OPEN", 2, 26, font="4x5", color=hcol)
        return
    hero = str(data["trails_open"])
    total = "/" + str(data["trails_total"])
    hcol = OPEN_C if data["trails_open"] > 0 else ZERO_C
    tcol = DIM if data["trails_open"] > 0 else ZERO_C
    c.text(hero, sl, 8, font="10x16", color=hcol)
    tx = sl + c.text_width(hero, "10x16") + 1
    c.text(total, tx, 15, font="6x8", color=tcol)
    c.text("OPEN", tx + c.text_width(total, "6x8") + 3, 16, font="5x7",
           color=hcol)
    diffs = data["diff"]
    if data.get("open_only", False):
        open_diffs = []
        for d in diffs:
            if d["open"] > 0:
                open_diffs.append(d)
        diffs = open_diffs
    if len(diffs) > 0:
        span = sr - sl + 1
        cw = span // len(diffs)
        for i in range(len(diffs)):
            d = diffs[i]
            x = sl + i * cw
            c.sprite(diff_sprite(d["key"]), x, 25, color=d["color"])
            frac = str(d["open"]) + "/" + str(d["total"])
            c.text(clip(c, frac, "4x5", cw - 7), x + 6, 26, font="4x5",
                   color=d["color"] if d["open"] > 0 else ZERO_C)


def draw_trail_roster(c, data):
    """Last-resort extra page: lifts and trails open counts, not a
    second copy of the name list or the difficulty grid."""
    sl = safe_l(c)
    sr = safe_r(c)
    header(c, data, "TRAILS")
    # Two labelled heroes: lifts open / total, trails open / total.
    lcol = OPEN_C if data["n_open"] > 0 else ZERO_C
    tcol = OPEN_C if data["trails_open"] > 0 else ZERO_C
    c.text(str(data["n_open"]) + "/" + str(data["n_lifts"]), sl, 8, font="6x8", color=lcol)
    c.text("LIFTS OPEN", sl, 17, font="4x5", color=DIM)
    mid = sl + (sr - sl + 1) // 2
    c.text(str(data["trails_open"]) + "/" + str(data["trails_total"]), mid, 8, font="6x8", color=tcol)
    c.text("TRAILS OPEN", mid, 17, font="4x5", color=DIM)


def trail_name_page(c, ctx, slot):
    """Render one declared trail page. slot 0 is `trails`, 1 `trails2`,
    2 `trails3`. The SDK always runs every declared page — there is no
    skip — so a slot that would only duplicate names already shown in
    this rotation gets a different, useful fallback."""
    data = load_data(ctx)
    if not data["ok"]:
        if data["error"] == "empty":
            empty_screen(c, "NO TRAILS LISTED", "CHECK BACK LATER")
        else:
            nodata(c, "NO TRAIL DATA", "TRY AGAIN LATER")
        return

    open_only = data.get("open_only", False)

    # ALL mode, first page: difficulty counts, unchanged.
    if (not open_only) and slot == 0:
        begin_trail_canvas(c, data)
        draw_trail_counts(c, data)
        return

    # OPEN mode, nothing running: first page is the calm empty; extras
    # are not a second "NO TRAILS OPEN".
    if open_only and data["trails_open"] == 0:
        if slot == 0:
            if data["trails_total"] > 0:
                sub = "0 OF " + str(data["trails_total"])
            elif data["operating"] == "CLOSED":
                sub = "MOUNTAIN CLOSED"
            else:
                sub = "CHECK BACK LATER"
            calm_empty(c, data, "TRAILS", "NO TRAILS OPEN", sub)
        elif slot == 1:
            begin_trail_canvas(c, data)
            draw_trail_counts(c, data)
        else:
            begin_trail_canvas(c, data)
            draw_trail_roster(c, data)
        return

    items = open_trails(data)
    if open_only:
        name_slot = slot
        slots = 3
    else:
        name_slot = slot - 1
        slots = 2
    pack = name_slice(items, name_slot, slots, ctx.now.unix)
    shown = pack[0]
    mark = pack[1]
    ok = pack[2]
    if ok:
        begin_trail_canvas(c, data)
        draw_trail_name_grid(c, data, shown, mark)
        return

    # No unique slice this rotation. The SDK cannot skip a declared page,
    # so draw a different useful screen rather than repeating names
    # (or leaving the frame blank).
    if (not open_only) and data["trails_open"] == 0 and name_slot == 0:
        if data["trails_total"] > 0:
            sub = "0 OF " + str(data["trails_total"])
        elif data["operating"] == "CLOSED":
            sub = "MOUNTAIN CLOSED"
        else:
            sub = "CHECK BACK LATER"
        calm_empty(c, data, "TRAILS", "NO TRAILS OPEN", sub)
        return
    begin_trail_canvas(c, data)
    if open_only:
        chunks = (len(items) + TRAIL_CELLS - 1) // TRAIL_CELLS
        if chunks < 1:
            chunks = 1
        rank = name_slot - chunks
        if rank <= 0:
            draw_trail_counts(c, data)
        else:
            draw_trail_roster(c, data)
    else:
        # ALL extras already have counts on `trails`; do not repeat them.
        draw_trail_roster(c, data)


def trails(c, ctx):
    trail_name_page(c, ctx, 0)


def trails2(c, ctx):
    trail_name_page(c, ctx, 1)


def trails3(c, ctx):
    trail_name_page(c, ctx, 2)
