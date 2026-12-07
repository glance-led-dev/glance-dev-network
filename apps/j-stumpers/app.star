# J! Stumpers: a Final Jeopardy! clue that stumped all three players, a new one each day.

FEED = "https://raw.githubusercontent.com/cdav23/j-stumpers-data/feed/today.json"
MIRROR = "https://cdn.jsdelivr.net/gh/cdav23/j-stumpers-data@feed/today.json"

BLUE = "#060CE9"
DEEP = "#000060"
GOLD = "#FFCC00"
WHITE = "#FFFFFF"
RED = "#FF4040"
SOFT = "#AFC3FF"
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

LOGO = [[4, 0, 9, "H"], [13, 0, 14, "H"], [25, 0, 29, "H"], [31, 0, 36, "H"], [39, 0, 40, "H"], [44, 0, 45, "H"], [47, 0, 47, "H"], [53, 0, 53, "H"], [55, 0, 60, "H"], [63, 0, 69, "H"], [71, 0, 75, "H"], [81, 0, 85, "H"], [3, 1, 3, "H"], [4, 1, 8, "F"], [9, 1, 10, "S"], [12, 1, 12, "H"], [13, 1, 13, "F"], [14, 1, 15, "S"], [23, 1, 24, "H"], [25, 1, 28, "F"], [29, 1, 29, "S"], [30, 1, 30, "H"], [31, 1, 35, "F"], [36, 1, 37, "S"], [38, 1, 38, "H"], [39, 1, 39, "F"], [40, 1, 41, "S"], [43, 1, 43, "H"], [44, 1, 44, "F"], [45, 1, 45, "S"], [46, 1, 46, "H"], [47, 1, 47, "F"], [48, 1, 48, "S"], [51, 1, 52, "H"], [54, 1, 54, "H"], [55, 1, 60, "F"], [61, 1, 61, "S"], [62, 1, 62, "H"], [63, 1, 68, "F"], [69, 1, 69, "S"], [70, 1, 70, "H"], [71, 1, 75, "F"], [76, 1, 76, "S"], [79, 1, 80, "H"], [81, 1, 84, "F"], [85, 1, 86, "S"], [4, 2, 4, "S"], [5, 2, 6, "F"], [7, 2, 11, "S"], [12, 2, 13, "F"], [14, 2, 16, "S"], [22, 2, 22, "H"], [23, 2, 23, "F"], [24, 2, 31, "S"], [32, 2, 33, "F"], [34, 2, 37, "S"], [38, 2, 39, "F"], [40, 2, 42, "S"], [43, 2, 44, "F"], [45, 2, 45, "S"], [46, 2, 47, "F"], [48, 2, 48, "H"], [49, 2, 49, "S"], [50, 2, 50, "H"], [51, 2, 52, "F"], [53, 2, 53, "S"], [54, 2, 55, "F"], [56, 2, 58, "S"], [59, 2, 60, "F"], [61, 2, 61, "S"], [62, 2, 63, "F"], [64, 2, 69, "S"], [70, 2, 71, "F"], [72, 2, 74, "S"], [75, 2, 75, "F"], [76, 2, 76, "H"], [77, 2, 77, "S"], [78, 2, 78, "H"], [79, 2, 79, "F"], [80, 2, 87, "S"], [5, 3, 6, "F"], [7, 3, 10, "S"], [12, 3, 13, "F"], [14, 3, 15, "S"], [22, 3, 23, "F"], [24, 3, 30, "S"], [32, 3, 33, "F"], [34, 3, 37, "S"], [38, 3, 39, "F"], [40, 3, 41, "S"], [43, 3, 44, "F"], [45, 3, 45, "S"], [46, 3, 48, "F"], [49, 3, 49, "H"], [50, 3, 52, "F"], [53, 3, 53, "S"], [54, 3, 55, "F"], [56, 3, 58, "S"], [59, 3, 60, "F"], [61, 3, 61, "S"], [62, 3, 63, "F"], [64, 3, 69, "S"], [70, 3, 71, "F"], [72, 3, 74, "S"], [75, 3, 76, "F"], [77, 3, 77, "S"], [78, 3, 79, "F"], [80, 3, 86, "S"], [4, 4, 4, "H"], [5, 4, 5, "F"], [6, 4, 8, "S"], [11, 4, 11, "H"], [12, 4, 12, "F"], [13, 4, 15, "S"], [21, 4, 21, "H"], [22, 4, 23, "F"], [24, 4, 26, "H"], [31, 4, 31, "H"], [32, 4, 32, "F"], [33, 4, 35, "S"], [37, 4, 37, "H"], [38, 4, 38, "F"], [39, 4, 41, "S"], [42, 4, 42, "H"], [43, 4, 43, "F"], [44, 4, 44, "S"], [45, 4, 45, "H"], [46, 4, 46, "F"], [47, 4, 47, "S"], [48, 4, 48, "F"], [49, 4, 49, "S"], [50, 4, 51, "F"], [52, 4, 52, "S"], [53, 4, 53, "H"], [54, 4, 55, "F"], [56, 4, 58, "H"], [59, 4, 59, "F"], [60, 4, 60, "S"], [61, 4, 61, "H"], [62, 4, 63, "F"], [64, 4, 65, "H"], [69, 4, 69, "H"], [70, 4, 70, "F"], [71, 4, 73, "S"], [74, 4, 74, "H"], [75, 4, 75, "F"], [76, 4, 76, "S"], [77, 4, 77, "H"], [78, 4, 79, "F"], [80, 4, 82, "H"], [4, 5, 5, "F"], [6, 5, 8, "S"], [11, 5, 12, "F"], [13, 5, 15, "S"], [22, 5, 26, "F"], [27, 5, 27, "H"], [31, 5, 32, "F"], [33, 5, 35, "S"], [37, 5, 38, "F"], [39, 5, 41, "S"], [42, 5, 43, "F"], [44, 5, 44, "S"], [45, 5, 46, "F"], [47, 5, 49, "S"], [50, 5, 51, "F"], [52, 5, 52, "S"], [53, 5, 58, "F"], [59, 5, 60, "S"], [61, 5, 65, "F"], [66, 5, 66, "S"], [69, 5, 70, "F"], [71, 5, 73, "H"], [74, 5, 74, "F"], [75, 5, 77, "S"], [78, 5, 82, "F"], [83, 5, 83, "H"], [1, 6, 2, "H"], [4, 6, 5, "F"], [6, 6, 7, "S"], [11, 6, 12, "F"], [13, 6, 14, "S"], [23, 6, 25, "S"], [26, 6, 27, "F"], [28, 6, 28, "S"], [31, 6, 32, "F"], [33, 6, 34, "S"], [37, 6, 38, "F"], [39, 6, 40, "S"], [42, 6, 43, "F"], [44, 6, 44, "S"], [45, 6, 46, "F"], [47, 6, 48, "S"], [50, 6, 51, "F"], [52, 6, 52, "S"], [53, 6, 54, "F"], [55, 6, 60, "S"], [61, 6, 62, "F"], [63, 6, 67, "S"], [69, 6, 73, "F"], [74, 6, 77, "S"], [79, 6, 81, "S"], [82, 6, 83, "F"], [84, 6, 84, "S"], [0, 7, 0, "H"], [1, 7, 1, "F"], [2, 7, 2, "S"], [3, 7, 3, "H"], [4, 7, 4, "F"], [5, 7, 7, "S"], [12, 7, 14, "S"], [24, 7, 24, "S"], [25, 7, 25, "H"], [26, 7, 26, "F"], [27, 7, 29, "S"], [30, 7, 30, "H"], [31, 7, 31, "F"], [32, 7, 34, "S"], [36, 7, 36, "H"], [37, 7, 37, "F"], [38, 7, 40, "S"], [41, 7, 41, "H"], [42, 7, 42, "F"], [43, 7, 43, "S"], [44, 7, 44, "H"], [45, 7, 45, "F"], [46, 7, 48, "S"], [49, 7, 49, "H"], [50, 7, 50, "F"], [51, 7, 51, "S"], [52, 7, 52, "H"], [53, 7, 53, "F"], [54, 7, 59, "S"], [60, 7, 60, "H"], [61, 7, 61, "F"], [62, 7, 67, "S"], [68, 7, 68, "H"], [69, 7, 69, "F"], [70, 7, 71, "S"], [72, 7, 73, "F"], [74, 7, 76, "S"], [80, 7, 80, "S"], [81, 7, 81, "H"], [82, 7, 82, "F"], [83, 7, 85, "S"], [1, 8, 1, "F"], [2, 8, 2, "H"], [3, 8, 4, "F"], [5, 8, 7, "S"], [10, 8, 11, "H"], [13, 8, 14, "S"], [20, 8, 24, "H"], [25, 8, 25, "F"], [26, 8, 29, "S"], [30, 8, 31, "F"], [32, 8, 34, "S"], [37, 8, 37, "F"], [38, 8, 40, "H"], [41, 8, 41, "F"], [42, 8, 43, "S"], [44, 8, 45, "F"], [46, 8, 48, "S"], [49, 8, 50, "F"], [51, 8, 51, "S"], [52, 8, 53, "F"], [54, 8, 56, "S"], [60, 8, 61, "F"], [62, 8, 66, "H"], [68, 8, 69, "F"], [70, 8, 72, "S"], [73, 8, 73, "F"], [74, 8, 74, "H"], [75, 8, 75, "S"], [76, 8, 80, "H"], [81, 8, 81, "F"], [82, 8, 85, "S"], [2, 9, 3, "F"], [4, 9, 6, "S"], [10, 9, 11, "F"], [12, 9, 12, "S"], [20, 9, 24, "F"], [25, 9, 28, "S"], [30, 9, 31, "F"], [32, 9, 33, "S"], [38, 9, 40, "F"], [41, 9, 43, "S"], [44, 9, 45, "F"], [46, 9, 47, "S"], [49, 9, 50, "F"], [51, 9, 51, "S"], [52, 9, 53, "F"], [54, 9, 55, "S"], [60, 9, 66, "F"], [67, 9, 67, "S"], [68, 9, 69, "F"], [70, 9, 71, "S"], [73, 9, 74, "F"], [75, 9, 75, "S"], [76, 9, 80, "F"], [81, 9, 84, "S"], [3, 10, 6, "S"], [11, 10, 13, "S"], [21, 10, 27, "S"], [31, 10, 33, "S"], [39, 10, 43, "S"], [45, 10, 47, "S"], [50, 10, 55, "S"], [61, 10, 71, "S"], [74, 10, 83, "S"], [4, 11, 5, "S"], [12, 11, 13, "S"], [22, 11, 26, "S"], [32, 11, 33, "S"], [40, 11, 42, "S"], [46, 11, 47, "S"], [51, 11, 52, "S"], [54, 11, 55, "S"], [62, 11, 68, "S"], [70, 11, 71, "S"], [75, 11, 76, "S"], [78, 11, 82, "S"]]
LOGO_COLORS = {"F": GOLD, "S": DEEP, "H": "#FFF2B0"}

NOTE1 = [".....X..", ".....XX.", ".....X.X", ".....X..", ".....X..", "..XXXX..", ".XXXXX..", "..XXX..."]
NOTE2 = ["..XXXXXXXX", "..XXXXXXXX", "..X......X", "..X......X", "..X......X", "XXX....XXX", "XXX....XXX", ".X......X."]

def clean(s):
    s = s.upper()
    for a, b in [("?", ""), ("\"", "'"), (";", ","), ("[", "("), ("]", ")"), ("*", ""), ("_", " "), ("=", "-"), ("<", ""), (">", ""), ("@", "AT"), ("#", "NO. ")]:
        s = s.replace(a, b)
    out = ""
    for ch in s.elems():
        if ch.isalnum() and ord(ch) < 128:
            out += ch
        elif ch in " !$%&'()+,-./:|":
            out += ch
    return " ".join(out.split())

def fit_text(c, text, font, maxw):
    if c.text_width(text, font) <= maxw:
        return text
    for i in range(len(text), 0, -1):
        cand = text[:i].rstrip(" ,") + ".."
        if c.text_width(cand, font) <= maxw:
            return cand
    return ""

def wrap(c, text, font, maxw):
    lines = []
    cur = ""
    for w in text.split(" "):
        cand = w if cur == "" else cur + " " + w
        if c.text_width(cand, font) <= maxw:
            cur = cand
        else:
            if cur != "":
                lines.append(cur)
            cur = fit_text(c, w, font, maxw)
    if cur != "":
        lines.append(cur)
    return lines

def nice_date(iso):
    p = iso.split("-")
    return MONTHS[int(p[1]) - 1] + " " + str(int(p[2])) + ", " + p[0]

def get():
    for url in (FEED, MIRROR):
        resp = http.get(url, ttl_seconds = 1800)
        if resp["status_code"] == 200 and type(resp["json"]) == "dict" and type(resp["json"].get("stumper")) == "dict":
            g = resp["json"]["stumper"]
            return {
                "date": nice_date(g["aired"]), "year": g["aired"][:4],
                "category": clean(g["category"]), "clue": clean(g["clue"]),
                "answer": clean(g["answer"]), "show": str(g["show"]),
                "season": g.get("season"), "ep": g.get("ep"),
                "players": [[clean(p["name"]), clean(p["response"]), p["wager"]] for p in g["players"]],
            }
    return None

def logo(c, x, y):
    for r in LOGO:
        c.rect(x + r[0], y + r[1], x + r[2], y + r[1], fill = LOGO_COLORS[r[3]])

def small_logo(c):
    c.text("J! STUMPERS", 191, 1, font = "4x5", color = GOLD, align = "right")

def no_feed(c):
    c.fill(BLUE)
    logo(c, 4, 2)
    c.text("TODAY'S STUMPER IS ON ITS WAY", 96, 22, font = "4x5", color = WHITE, align = "center")

def title(c, ctx):
    g = get()
    if g == None:
        return no_feed(c)
    c.fill(BLUE)
    logo(c, 4, 2)
    c.text("AIRED " + g["date"], 189, 3, font = "4x5", color = GOLD, align = "right")
    c.text("ALL 3 MISSED", 189, 10, font = "4x5", color = RED, align = "right")
    c.line(0, 17, 191, 17, DEEP)
    f = "5x7" if c.text_width(g["category"], "5x7") <= 186 else "4x5"
    c.text(fit_text(c, g["category"], f, 186), 96, 21 if f == "5x7" else 22, font = f, color = WHITE, align = "center")

def clue(c, ctx):
    g = get()
    if g == None:
        return no_feed(c)
    c.fill(BLUE)
    lines = wrap(c, g["clue"], "4x5", 186)
    if len(lines) <= 4:
        c.text(g["date"], 3, 1, font = "4x5", color = GOLD)
        small_logo(c)
        y0 = 8 + (24 - (len(lines) * 6 - 1)) // 2
    else:
        lines = lines[:5]
        y0 = 1
    for i, ln in enumerate(lines):
        c.text(ln, 96, y0 + 6 * i, font = "4x5", color = WHITE, align = "center")

def note(c, art, x, y, color):
    for r, row in enumerate(art):
        for k in range(len(row)):
            if row[k] == "X":
                c.rect(x + k, y + r, x + k, y + r, fill = color)

def think(c, left, msg, spots):
    g = get()
    if g == None:
        return no_feed(c)
    c.fill(BLUE)
    for sp in spots:
        note(c, NOTE1 if sp[2] == 1 else NOTE2, sp[0], sp[1], GOLD if sp[3] == 1 else "#FFF2B0")
    c.text(msg, 96, 4, font = "5x7", color = WHITE, align = "center")
    c.text(fit_text(c, g["category"], "4x5", 120), 96, 15, font = "4x5", color = SOFT, align = "center")
    for i in range(30):
        x = 36 + i * 4
        c.rect(x, 26, x + 2, 29, fill = GOLD if i < left else DEEP)
    c.text(str(left), 189, 25, font = "4x5", color = GOLD, align = "right")

def think1(c, ctx):
    think(c, 30, "TIME TO THINK", [[4, 3, 1, 1], [16, 13, 2, 0], [168, 2, 2, 1], [182, 13, 1, 0]])

def think2(c, ctx):
    think(c, 15, "KEEP THINKING", [[10, 8, 1, 0], [24, 1, 2, 1], [160, 10, 2, 0], [180, 3, 1, 1]])

def think3(c, ctx):
    think(c, 0, "PENCILS DOWN", [[3, 12, 2, 1], [20, 2, 1, 0], [170, 12, 1, 1], [178, 1, 2, 0]])

def answers(c, ctx):
    g = get()
    if g == None:
        return no_feed(c)
    c.fill(BLUE)
    c.text("THEIR RESPONSES - " + g["year"], 3, 1, font = "4x5", color = GOLD)
    c.text("WAGERS", 189, 1, font = "4x5", color = GOLD, align = "right")
    nw = 0
    for p in g["players"]:
        nw = max(nw, c.text_width(p[0], "4x5"))
    nw = min(nw, 48)
    for i, p in enumerate(g["players"][:3]):
        y = 9 + 8 * i
        wager = p[2]
        ww = c.text_width(wager, "5x7")
        c.text(fit_text(c, p[0], "4x5", 48), 3, y + 1, font = "4x5", color = GOLD)
        c.text(fit_text(c, p[1], "4x5", 189 - ww - 6 - (nw + 8)), nw + 8, y + 1, font = "4x5", color = WHITE)
        c.text(wager, 189, y, font = "5x7", color = RED, align = "right")

def correct(c, ctx):
    g = get()
    if g == None:
        return no_feed(c)
    c.fill(BLUE)
    c.text("CORRECT IN " + g["year"], 3, 1, font = "4x5", color = GOLD)
    small_logo(c)
    a = g["answer"]
    if c.text_width(a, "7x10") <= 186:
        c.text(a, 96, 11, font = "7x10", color = WHITE, align = "center")
    elif c.text_width(a, "5x7") <= 186:
        c.text(a, 96, 13, font = "5x7", color = WHITE, align = "center")
    else:
        for i, ln in enumerate(wrap(c, a, "4x5", 186)[:3]):
            c.text(ln, 96, 10 + 6 * i, font = "4x5", color = WHITE, align = "center")
    if g["season"] != None and g["ep"] != None:
        foot = "SHOW " + g["show"] + " (S " + str(g["season"]) + ", EP " + str(g["ep"]) + ") - " + g["date"]
        if c.text_width(foot, "4x5") > 186:
            foot = "SHOW " + g["show"] + " (S" + str(g["season"]) + " EP" + str(g["ep"]) + ") - " + g["date"]
    else:
        foot = "SHOW " + g["show"] + " - " + g["date"]
    c.text(foot, 96, 26, font = "4x5", color = SOFT, align = "center")
