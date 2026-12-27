# Reading Challenge
#
# Books read so far against a yearly Goodreads goal. Based on the Tidbyt app
# "Reading Challenge" by panderson54 (Apache-2.0); new code and new art.
#
# DATA. Goodreads closed its API to new keys in 2020, but it still serves a
# public "reading challenge widget" for people to embed on their blogs. That
# widget is one small script, needs no key or login, and is addressed by USER
# id. With no challenge_id in the address it answers for the current year, so
# the same setting keeps working every January. (The Tidbyt app used the
# challenge page's own id, which is different every year and hard to find.)
#
# DESIGN. Two things: a stack of five books on the left and one big number on
# the right. The stack is the progress bar. Each book is about a fifth of the
# goal and fills from its spine edge, bottom book first, over a dim ghost of itself,
# so the target is always visible. The trophy on top is dark until the goal is
# met, then lights gold and the number turns green. Going past the goal changes
# nothing but the number, so the art can never outgrow its space.
#
# 64 x 32 budget: art x 0-18, gap, numbers x 21-63 (43 px).
#   READ   4x5  y 0-4
#   hero        y 6-25   16x20 for 1-2 digits, 10x16 for 3, 7x16 for 4 and 5
#                        ("1024" = 31; its zero has no slash, unlike 9x12's, which
#                        made 2027 read as 2N27)
#   GOAL   4x5  y 27-31  "GOAL 1000" = 41

WIDGET = "https://www.goodreads.com/user_challenges/widget/"
HEADERS = {"User-Agent": "Mozilla/5.0 (compatible; GlanceLED/1.0)"}
SPARE = {"User-Agent": HEADERS["User-Agent"], "Accept": "text/javascript, */*"}
TTL = 3600           # matches refresh in manifest.yaml
SPARE_TTL = 21600    # refresh the spare copy every 6 hours
STALE = 259200       # if a fetch fails, a count up to 3 days old still stands

INK = "white"
LABEL = "#8E9AB4"
MET = "green"
GOLD = "#FFC400"
NEW = "skyblue"
GHOST = "#243050"
GHOST_BAND = "#3C4A74"
AMBER = "#E8B04A"
SLATE = "#8088A8"

ZX0 = 21             # number zone, left edge
ZW = 43              # ...and width, to x = 63
HEROW = 41           # the hero keeps a pixel clear at both ends, so "1024" at
                     # 10x16_bold (43) steps down instead of touching the edge

HERO = [["16x20_bold", 20], ["10x16_bold", 16], ["7x16", 16], ["6x8", 8], ["4x5", 5]]
GOAL_FONTS = ["4x5", "picopixel"]

# ------------------------------------------------------------------ pixel art
# Bottom book first: [x, width, cover, band]. Each is 4 px tall on a 5 px pitch.
BOOKS = [
    [0, 18, "#2F7BFF", "#A9CBFF"],
    [2, 15, "#FF7A1A", "#FFD0A0"],
    [1, 18, "#B14CFF", "#E3BDFF"],
    [0, 16, "#00C2A8", "#B0FFF0"],
    [2, 17, "#FF5FA2", "#FFD0E4"],
]

# A trophy, not a star: a star on a stack this shape reads as a Christmas tree.
TROPHY = """
#########
#.#####.#
#.#####.#
.#######.
...###...
....#....
..#####..
"""

def stack(c, read, goal):
    """The five books, lit to read/goal, and the trophy."""
    total = 0
    for b in BOOKS:
        total += b[1]
    met = goal > 0 and read >= goal
    lit = total if met else (read * total // goal if goal > 0 else 0)
    if read > 0 and lit == 0:
        lit = 1                      # the first book always shows
    if not met and lit >= total:
        lit = total - 1
    y = 28
    for b in BOOKS:
        x0, w = b[0], b[1]
        n = min(lit, w)
        lit -= n
        c.rect(x0, y, x0 + w - 1, y + 3, fill = GHOST)
        if n > 0:
            c.rect(x0, y, x0 + n - 1, y + 3, fill = b[2])
        for bx in [2, w - 4]:        # two bands across each spine
            c.rect(x0 + bx, y, x0 + bx + 1, y + 3, fill = b[3] if bx + 1 < n else GHOST_BAND)
        y -= 5
    c.sprite(TROPHY, 5, 0, color = GOLD if met else GHOST_BAND)

# ----------------------------------------------------------------- text tools
def clip(c, text, font, maxw):
    for k in range(len(text), 0, -1):
        if c.text_width(text[:k], font) <= maxw:
            return text[:k]
    return ""

def fit(c, text, fonts, maxw):
    pick = fonts[len(fonts) - 1]
    for f in fonts:
        if c.text_width(text, f) <= maxw:
            pick = f
            break
    return [pick, clip(c, text, pick, maxw)]

def mid(c, text, y, fonts, color):
    """One line centred in the number zone by its measured width."""
    f = fit(c, text, fonts, ZW)
    c.text(f[1], ZX0 + (ZW - c.text_width(f[1], f[0])) // 2, y, font = f[0], color = color)

def hero(c, text, color):
    """The biggest face that fits, centred in y 6-25."""
    pick = HERO[len(HERO) - 1]
    for h in HERO:
        if c.text_width(text, h[0]) <= HEROW:
            pick = h
            break
    mid(c, text, 6 + (20 - pick[1]) // 2, [pick[0]], color)

def nodata(c, title, sub):
    """The shared no-data card. Every line here fits at 4x5 or larger (12
    characters is 59 px), so nothing drops to picopixel."""
    c.fill("#0B0C12")
    t = fit(c, title, ["6x8", "5x7", "4x5"], 60)
    s = fit(c, sub, ["4x5", "picopixel"], 60)
    c.text(t[1], (64 - c.text_width(t[1], t[0])) // 2, 8, font = t[0], color = AMBER)
    c.text(s[1], (64 - c.text_width(s[1], s[0])) // 2, 20, font = s[0], color = SLATE)

# --------------------------------------------------------------------- input
def digits_at(s, i):
    """The run of digits starting at s[i]."""
    d = ""
    for ch in s[i:].elems():
        if ch < "0" or ch > "9":
            break
        d += ch
    return d

def user_id(raw):
    """[id, problem] from a profile link, a My Books link, or a bare number."""
    s = raw.strip().lower()
    if "user_challenges/" in s and "widget/" not in s:
        return ["", "challenge"]     # last year's habit: that id is not a person
    for mark in ["/user/show/", "/review/list/", "/widget/"]:
        i = s.find(mark)
        if i >= 0:
            d = digits_at(s, i + len(mark))
            return [d, "" if d else "bad"]
    d = digits_at(s, 0)
    rest = s[len(d):]
    if d == "" or len(d) > 12 or (rest != "" and rest[0] != "-"):
        return ["", "bad"]
    return [d, ""]

# ---------------------------------------------------------------------- feed
def number(s):
    t = s.strip().replace(",", "")
    return int(t) if t.isdigit() and len(t) < 8 else -1

def parse(body):
    """The widget prints "95 of 100 (95%)" as its last-but-one link, or
    "has not entered the 2026 Reading Challenge." Returns a dict."""
    year = ""
    i = body.find("-reading-challenge")
    if i >= 4 and body[i - 4:i].isdigit():
        year = body[i - 4:i]
    end = body.rfind("%)<")
    if end >= 0:
        part = body[:end].split(">")[-1]        # "95 of 100 (95"
        halves = part.split(" (")[0].split(" of ")
        if len(halves) == 2:
            read, goal = number(halves[0]), number(halves[1])
            if read >= 0 and goal > 0:
                return {"kind": "live", "read": read, "goal": goal}
    if "has not entered the" in body:
        return {"kind": "unset", "year": year}
    return {"kind": "odd"}

def fetch(uid, headers, ttl):
    """One request, read into parse()'s dict. "good" means a usable answer."""
    r = http.get(WIDGET + uid, headers = headers, params = {"v": "2"}, ttl_seconds = ttl)
    code, body = r["status_code"], (r["body"] or "").strip()
    if code == 0:
        d = {"kind": "timeout"}
    elif code == 404 or (code == 200 and body == ""):
        d = {"kind": "missing"}      # what Goodreads sends for an unknown id
    elif code != 200:
        d = {"kind": "offline"}      # 403, 503, or a 202 bot check
    else:
        d = parse(body)
    d["good"] = d["kind"] == "live" or d["kind"] == "unset"
    return d

def load_challenge(uid):
    """The current answer, or the last good one if Goodreads is having trouble.

    The host caches any 2xx reply, so a bot-check page served as 200 or 202
    would replace the last good count. The spare copy guards against that: it
    has its own cache entry (one extra header) and is only refreshed right
    after a good answer. With no spare saved yet, asking for it is a real
    second try, through different proxies."""
    d = fetch(uid, HEADERS, TTL)
    if d["good"]:
        if not fetch(uid, SPARE, SPARE_TTL)["good"]:
            fetch(uid, SPARE, 1)     # the spare itself was bad: replace it
        return d
    if d["kind"] == "timeout":
        d = fetch(uid, HEADERS, STALE)   # longer ttl = last good copy on disk
        if d["good"] or d["kind"] == "timeout":
            return d
    spare = fetch(uid, SPARE, STALE)
    return spare if spare["good"] else d

# ---------------------------------------------------------------------- page
def progress(c, read, goal, demo):
    c.fill("black")
    stack(c, read, goal)
    if demo:
        c.text("READ", ZX0, 0, font = "4x5", color = LABEL)
        c.text("DEMO", 64 - c.text_width("DEMO", "4x5"), 0, font = "4x5", color = AMBER)
    else:
        mid(c, "READ", 0, ["4x5"], LABEL)
    hero(c, str(read), MET if read >= goal else INK)
    mid(c, "GOAL " + str(goal), 27, GOAL_FONTS, LABEL)

def main(c, ctx):
    raw = str(ctx.inputs.get("profile", "") or "").strip()
    if raw == "":
        progress(c, 42, 60, True)
        return
    uid, problem = user_id(raw)
    if problem == "challenge":
        nodata(c, "WRONG LINK", "USE PROFILE")
        return
    if problem != "":
        nodata(c, "CHECK ID", "USE PROFILE")
        return
    d = load_challenge(uid)
    if d["kind"] == "live":
        progress(c, d["read"], d["goal"], False)
    elif d["kind"] == "unset":
        # Not an error: every reader sees this on January 1.
        c.fill("black")
        stack(c, 0, 1)
        mid(c, "SET YOUR", 0, ["4x5"], LABEL)
        hero(c, d["year"] or "NEW", NEW)
        mid(c, "GOAL", 27, ["4x5"], LABEL)
    elif d["kind"] == "missing":
        nodata(c, "NO READER", "CHECK THE ID")
    elif d["kind"] in ["offline", "timeout"]:
        nodata(c, "GOODREADS", "IS OFFLINE")
    else:
        nodata(c, "NO COUNT", "TRY LATER")