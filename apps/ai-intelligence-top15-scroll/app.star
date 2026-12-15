# AI Model Leaderboard -- the top 15 models on the Artificial Analysis
# Intelligence Index, drawn as cards that scroll past right to left.
#
# Artificial Analysis lists every reasoning setting of a model as its own row:
# "GPT-6.3 Astra (Max)", "GPT-6.3 Astra (Low)", ... This app keeps ONE card per
# model -- the setting with the highest score -- so the 15 cards are 15 distinct
# models rather than the same model three times.
#
# Data: the free Data API (/api/v2/language/models/free). It needs a key, allows
# 100 requests a day, and returns 200 models a page in no particular order, so
# every page is read and the ranking is done here.

API = "https://artificialanalysis.ai/api/v2/language/models/free"
TTL = 21600          # matches the manifest refresh: one fetch per refresh
MAX_PAGES = 4        # 800 models; the render budget is 8 uncached requests
TOP_N = 15

STRUCT = "darkgray"  # dividers and bar tracks
INK = "white"        # live numbers and names
DIM = "gray"         # labels
ACCENT = "amber"

# Columns of a card page: three 54px columns, 7px gutters, 8px outer padding.
COL_W = 54
COL_X = [8, 69, 130]
DIVIDERS = [65, 126]

# Podium colors for the rank; everyone else is a gray label.
RANK_COLORS = ["#FFC83D", "#C8D0DC", "#D08A4E"]

# Shown when no API key is set. A copy of the live board (Data API) on the date
# in DEMO_DATE, already reduced to one entry per model. Colors are what the live
# board draws: each creator's API color, or DIM where that is too dark (OpenAI).
DEMO_DATE = "DEC 15 2026"
DEMO = [
    ["CLAUDE FABLE 5.2", 65, "ANTHROPIC", "#CC785C"],
    ["GPT-6.3 ASTRA", 64, "OPENAI", DIM],
    ["GEMINI 4 NEON", 62, "GOOGLE", "#34A853"],
    ["GPT-6.2 ASTRA", 62, "OPENAI", DIM],
    ["GEMINI 4 CARBON", 60, "GOOGLE", "#34A853"],
    ["CLAUDE OPUS 5.5", 59, "ANTHROPIC", "#CC785C"],
    ["GPT-6 ASTRA", 57, "OPENAI", DIM],
    ["GPT-6.2 SOL", 57, "OPENAI", DIM],
    ["CLAUDE SONNET 5.5", 55, "ANTHROPIC", "#CC785C"],
    ["GPT-6.1 SOL", 55, "OPENAI", DIM],
    ["GEMINI 4 HYDROGEN", 54, "GOOGLE", "#34A853"],
    ["GPT-6.1 TERRA", 51, "OPENAI", DIM],
    ["GEMINI 4 ARGON", 51, "GOOGLE", "#34A853"],
    ["CLAUDE FABLE 5.1", 50, "ANTHROPIC", "#CC785C"],
    ["MUSE WONDER FULL", 50, "META", "#0089F4"],
]

TROPHY = """
.#########.
##.#####.##
#..#####..#
#..#####..#
.#.#####.#.
..#######..
...#####...
....###....
.....#.....
.....#.....
...#####...
..#######..
"""

# ------------------------------------------------------------------- logos
# 11x11 pixel-art marks, keyed by the creator name the API reports (upper
# case). '#' takes the entry's color; other letters are looked up in its
# legend. A lab missing here falls back to its name in gray text.
LOGO_SIZE = 11

ANTHROPIC = """
.....#.....
.#...#...#.
..#..#..#..
...#.#.#...
....###....
###########
....###....
...#.#.#...
..#..#..#..
.#...#...#.
.....#.....
"""
OPENAI = """
....###....
..##...##..
.#....#..#.
.##.###..#.
#..#...####
#..#...#..#
####...#..#
.#..###.##.
.#..#....#.
..##...##..
....###....
"""
GEMINI = """
.....B.....
.....B.....
.....B.....
....BPB....
...BPPPB...
BBBPPLPPBBB
...BPPPB...
....BPB....
.....B.....
.....B.....
.....B.....
"""
META = """
...........
...........
...........
.###...###.
#...#.#...#
#....#....#
#...#.#...#
.###...###.
...........
...........
...........
"""
MINIMAX = """
...........
.....#.....
...#.#.....
...#.#...#.
.#.#.#.#.#.
.#.#.#.#.#.
.#.#.#.#.#.
.#...#.#.#.
.....#.#...
.......#...
...........
"""
KIMI = """
...........
##...##.BB.
##..##..BB.
##.##......
####.......
###........
####.......
##.##......
##..##.....
##...##....
...........
"""
ALIBABA = """
...........
...........
###.....###
#.........#
#.........#
#..#####..#
#.........#
#.........#
###.....###
...........
...........
"""
ZAI = """
.BBBBBBBBB.
BBBBBBBBBBB
BBWWWWWWWBB
BBBBBBBWWBB
BBBBBBWWBBB
BBBBBWWBBBB
BBBBWWBBBBB
BBBWWBBBBBB
BBWWWWWWWBB
BBBBBBBBBBB
.BBBBBBBBB.
"""
XAI = """
#.........#
.#.......#.
..#.....#..
...#...#...
....#.#....
.....#.....
....#.#....
...#...#...
..#.....#..
.#.......#.
#.........#
"""
DEEPSEEK = """
...........
...........
..........#
...####..##
.#######.#.
##.#######.
#########..
.#######...
...####....
...........
...........
"""
AMAZON = """
...........
...........
...........
...........
#.......###
.#.......##
..##....#.#
....####...
...........
...........
...........
"""
MISTRAL = """
...........
...........
.YY.....YY.
.YYY...YYY.
.OOOO.OOOO.
.OO.OOO.OO.
.RR..R..RR.
.RR.....RR.
.DD.....DD.
.EE.....EE.
...........
"""

GEMINI_LEGEND = {"B": "#4285F4", "P": "#9B72CB", "L": "#E8D8FF"}
ZAI_LEGEND = {"B": "#1C7FF8", "W": "white"}
KIMI_LEGEND = {"#": "white", "B": "#1783FF"}
MISTRAL_LEGEND = {"Y": "#FFD800", "O": "#FFAF00", "R": "#FF8205",
                  "D": "#FA500F", "E": "#E10500"}

# creator name -> [art, color, legend]
LOGOS = {
    "ANTHROPIC": [ANTHROPIC, "#D97757", None],
    "OPENAI": [OPENAI, "white", None],
    "GOOGLE": [GEMINI, "#4285F4", GEMINI_LEGEND],
    "META": [META, "#0866FF", None],
    "MINIMAX": [MINIMAX, "#F23F5D", None],
    "KIMI": [KIMI, "white", KIMI_LEGEND],
    "MOONSHOT AI": [KIMI, "white", KIMI_LEGEND],
    "ALIBABA": [ALIBABA, "#FF6A00", None],
    "Z AI": [ZAI, "#1C7FF8", ZAI_LEGEND],
    "SPACEXAI": [XAI, "white", None],
    "XAI": [XAI, "white", None],
    "DEEPSEEK": [DEEPSEEK, "#4D6BFE", None],
    "AMAZON": [AMAZON, "#FF9900", None],
    "MISTRAL": [MISTRAL, "#FF8205", MISTRAL_LEGEND],
}

# ------------------------------------------------------------------ helpers
def get(obj, key, fallback = None):
    """dict.get that survives a null parent, which JSON feeds hand back often."""
    if obj == None or type(obj) != "dict":
        return fallback
    v = obj.get(key, fallback)
    return fallback if v == None else v

def dig(obj, path, fallback = None):
    cur = obj
    for k in path:
        if cur == None or type(cur) != "dict":
            return fallback
        cur = cur.get(k, None)
    return fallback if cur == None else cur

def clip(c, text, font, maxw):
    """Longest prefix of `text` that fits `maxw` -- nothing on the panel clips
    for you, so a long name would otherwise run into the next card."""
    t = str(text)
    if c.text_width(t, font) <= maxw:
        return t
    for k in range(len(t), 0, -1):
        if c.text_width(t[:k], font) <= maxw:
            return t[:k].strip()
    return ""

def wrap(c, text, font, maxw, max_lines):
    """Split `text` into at most `max_lines` lines of whole words that fit
    `maxw`. A word too long for a line on its own is cut at the edge, and
    whatever is left after the last line is clipped. Empty lines are dropped."""
    lines = []
    rest = text.strip()
    for n in range(max_lines):
        if rest == "":
            break
        if n == max_lines - 1:
            lines.append(clip(c, rest, font, maxw))
            break
        words = rest.split(" ")
        line = ""
        used = 0
        for w in words:
            cand = w if line == "" else line + " " + w
            if c.text_width(cand, font) > maxw:
                break
            line = cand
            used += 1
        if used == 0:
            line = clip(c, words[0], font, maxw)
            rest = rest[len(line):].strip()
        else:
            rest = " ".join(words[used:])
        lines.append(line)
    return lines

def hexval(h):
    v = 0
    for ch in h.lower().elems():
        d = "0123456789abcdef".find(ch)
        if d < 0:
            return -1
        v = v * 16 + d
    return v

def visible(col):
    """The creator's brand color, unless it is too dark to read on black."""
    t = str(col).strip()
    if len(t) != 7 or not t.startswith("#"):
        return DIM
    r, g, b = hexval(t[1:3]), hexval(t[3:5]), hexval(t[5:7])
    if r < 0 or g < 0 or b < 0:
        return DIM
    if max(r, g, b) < 90:
        return DIM
    return t

def score_text(s):
    return str(int(s + 0.5)) if type(s) == "float" else str(s)

# --------------------------------------------------------------------- data
def base_name(name):
    """ "GPT-6.3 Astra (Max)" -> "GPT-6.3 ASTRA". The parenthesised part is the
    reasoning setting, which is what the one-card-per-model rule folds away."""
    n = str(name).strip()
    i = n.find(" (")
    if i < 0:
        i = n.find("(")
    if i > 0:
        n = n[:i]
    return n.strip().upper()

def rank(rows):
    """Best score per model, highest first, top TOP_N."""
    best = {}
    order = []
    for m in rows:
        if type(m) != "dict":
            continue
        s = dig(m, ["evaluations", "artificial_analysis_intelligence_index"])
        if type(s) != "int" and type(s) != "float":
            continue
        name = base_name(get(m, "name", ""))
        if name == "":
            continue
        cur = best.get(name)
        if cur == None:
            order.append(name)
        if cur == None or s > cur["score"]:
            best[name] = {
                "name": name,
                "score": s,
                "lab": str(dig(m, ["model_creator", "name"], "")).strip().upper(),
                "color": visible(dig(m, ["model_creator", "color"], "")),
            }
    models = [best[n] for n in order]
    return sorted(models, key = lambda e: e["score"], reverse = True)[:TOP_N]

def fetch_board(ctx):
    """{"state": "live"|"demo"|"badkey"|"limit"|"offline"|"empty", ...}"""
    key = str(ctx.inputs.get("apikey", "")).strip()
    if key == "":
        models = [{"name": d[0], "score": d[1], "lab": d[2], "color": d[3]}
                  for d in DEMO]
        return {"state": "demo", "models": models, "version": 5}

    rows = []
    version = None
    complete = False
    for page in range(1, MAX_PAGES + 1):
        resp = http.get(API, headers = {"x-api-key": key},
                        params = {"page": str(page)}, ttl_seconds = TTL)
        code = resp["status_code"]
        if code == 401 or code == 403:
            return {"state": "badkey", "models": []}
        if code == 429:
            return {"state": "limit", "models": []}
        if code != 200 or type(resp["json"]) != "dict":
            # A partial list could be missing the leaders, so a failed page
            # fails the whole board instead of ranking what arrived.
            return {"state": "offline", "models": []}
        body = resp["json"]
        data = get(body, "data", [])
        if type(data) == "list":
            rows.extend(data)
        if version == None:
            version = get(body, "intelligence_index_version")
        if not dig(body, ["pagination", "has_more"], False):
            complete = True
            break
    if not complete:
        # More pages than MAX_PAGES: same rule as a failed page -- never rank
        # a partial list.
        return {"state": "offline", "models": []}

    models = rank(rows)
    if len(models) == 0:
        return {"state": "empty", "models": []}
    return {"state": "live", "models": models, "version": version}

# -------------------------------------------------------------------- draw
def message(c, head, sub):
    """The one screen every failure state shares: what, then what to do."""
    c.sprite(TROPHY, 12, 10, color = STRUCT)
    c.text(clip(c, head, "5x7", 150), 104, 9, font = "5x7", color = ACCENT,
           align = "center")
    c.text(clip(c, sub, "4x5", 150), 104, 21, font = "4x5", color = DIM,
           align = "center")

def failed(c, st):
    s = st["state"]
    if s == "badkey":
        message(c, "API KEY REJECTED", "CHECK THE KEY IN SETTINGS")
    elif s == "limit":
        message(c, "DAILY LIMIT REACHED", "FREE KEYS ALLOW 100 A DAY")
    elif s == "offline":
        message(c, "LEADERBOARD UNREACHABLE", "TRYING AGAIN NEXT REFRESH")
    elif s == "empty":
        message(c, "NO SCORES PUBLISHED", "CHECK BACK LATER")
    else:
        return False
    return True

def intro(c, ctx):
    c.fill("black")
    st = fetch_board(ctx)
    if failed(c, st):
        return
    c.sprite(TROPHY, 10, 10, color = RANK_COLORS[0])
    c.text("TOP 15 AI MODELS", 28, 2, font = "6x8", color = INK)
    ver = st.get("version")
    label = "INTELLIGENCE INDEX"
    if type(ver) == "int" or type(ver) == "float":
        label = label + " V" + score_text(ver)
    c.text(label, 28, 14, font = "4x5", color = ACCENT)
    c.text("ARTIFICIALANALYSIS.AI", 28, 24, font = "4x5", color = DIM)

    # Right zone: who leads, or the demo stamp with its date.
    if st["state"] == "demo":
        c.badge("DEMO", 183 - 22, 2, color = "black", bg = ACCENT, font = "4x5")
        c.text(DEMO_DATE, 183, 24, font = "4x5", color = DIM, align = "right")
    else:
        top = st["models"][0]
        c.text("#1", 183, 2, font = "4x5", color = RANK_COLORS[0], align = "right")
        c.text(score_text(top["score"]), 183, 12, font = "8x10", color = INK,
               align = "right")
        c.text("1 PER MODEL", 183, 24, font = "4x5", color = DIM, align = "right")

def card(c, x, pos, m, top_score):
    """One model, top to bottom: rank and score, then the maker's logo with
    the name beside it, then the score bar."""
    rc = RANK_COLORS[pos] if pos < len(RANK_COLORS) else DIM
    c.text("#" + str(pos + 1), x, 1, font = "5x7", color = rc)
    c.text(score_text(m["score"]), x + COL_W - 1, 1, font = "5x7", color = INK,
           align = "right")
    logo = LOGOS.get(m["lab"])
    if logo != None:
        # The logo sits in a 11x11 box at y 11-21; the name (1-3 lines of 4x5,
        # 6px apart) is centered on it, but never closer than 1px to the rank.
        c.sprite(logo[0], x, 11, color = logo[1], legend = logo[2])
        tx = x + LOGO_SIZE + 2
        lines = wrap(c, m["name"], "4x5", COL_W - LOGO_SIZE - 2, 3)
        y = 16 - (len(lines) * 6 - 1) // 2
        if y < 9:
            y = 9
        for i in range(len(lines)):
            c.text(lines[i], tx, y + i * 6, font = "4x5", color = INK)
    else:
        # Unknown maker: no logo, so its name goes under the model's instead.
        lines = wrap(c, m["name"], "4x5", COL_W, 2)
        for i in range(len(lines)):
            c.text(lines[i], x, 10 + i * 6, font = "4x5", color = INK)
        c.text(clip(c, m["lab"], "4x5", COL_W), x, 22, font = "4x5", color = DIM)
    # Bar length is relative to the leader, so the gaps near the top read.
    c.rect(x, 28, x + COL_W - 1, 30, fill = STRUCT)
    n = int(COL_W * m["score"] / top_score + 0.5) if top_score > 0 else 0
    if n > COL_W:
        n = COL_W
    if n > 0:
        c.rect(x, 28, x + n - 1, 30, fill = m["color"])

def cards(c, ctx, first):
    c.fill("black")
    st = fetch_board(ctx)
    if failed(c, st):
        return
    models = st["models"]
    if first >= len(models):
        # Fewer than 15 ranked models: say so rather than scroll a black page.
        c.text("NO MORE MODELS", 96, 9, font = "5x7", color = INK,
               align = "center")
        c.text("ONLY " + str(len(models)) + " RANKED TODAY", 96, 21,
               font = "4x5", color = DIM, align = "center")
        return
    top_score = models[0]["score"]
    for i in range(3):
        pos = first + i
        if pos >= len(models):
            break
        card(c, COL_X[i], pos, models[pos], top_score)
        if i < 2 and pos + 1 < len(models):
            c.vline(DIVIDERS[i], 2, 29, STRUCT)

def ranks_1_3(c, ctx):
    cards(c, ctx, 0)

def ranks_4_6(c, ctx):
    cards(c, ctx, 3)

def ranks_7_9(c, ctx):
    cards(c, ctx, 6)

def ranks_10_12(c, ctx):
    cards(c, ctx, 9)

def ranks_13_15(c, ctx):
    cards(c, ctx, 12)
