# Walt Disney World wait ticker. Data: api.themeparks.wiki
# ALL PARKS: pages 1-8 are two screens per park (top 6 rides each).
# One park: pages 1-8 walk down that park's list.
# Three rides a screen on Scroll, two on the 64 panel.
# Past the last screen, the last page rotates through the rest on each refresh.

API = "https://api.themeparks.wiki/v1/entity/"
ROWS = 3

PARKS = [
    {"name": "MAGIC KINGDOM", "id": "75ea578a-adc8-4116-a54d-dccb60765ef9",
     "title": "MAGIC KINGDOM", "small": "MAGIC KGDM", "art": "castle",
     "color": "#7FD4FF", "sky": ["#05061E", "#1B1B5A"]},
    {"name": "EPCOT", "id": "47f90d2c-e191-4239-a466-5892ef59a88b",
     "title": "EPCOT", "small": "EPCOT", "art": "sphere",
     "color": "#C58BFF", "sky": ["#0A0420", "#2E0F55"]},
    {"name": "HOLLYWOOD STUDIOS", "id": "288747d1-8b4f-4a64-867e-ea7c9b27bad8",
     "title": "HOLLYWOOD STUDIOS", "small": "HOLLYWOOD", "art": "tower",
     "color": "#FFC94A", "sky": ["#14030A", "#4A0E1E"]},
    {"name": "ANIMAL KINGDOM", "id": "1c84a229-8862-4648-9c71-378ddd2c7693",
     "title": "ANIMAL KINGDOM", "small": "ANIMAL KGDM", "art": "tree",
     "color": "#6FE06A", "sky": ["#02140C", "#0D3B28"]},
]

# Matched against the cleaned, uppercase ride name. First hit wins.
NICKNAMES = [
    ["SHORT FILM FESTIVAL", "PIXAR SHORTS"],
    ["BEAUTY AND THE BEAST", "BEAUTY & BEAST"],
    ["EXPEDITION EVEREST", "EVEREST"],
    ["RISE OF", "RISE OF RESIST."],
    ["DISNEY PRESENTS", "WALT PRESENTS"],
    ["RAILROAD - FRONTIER", "RR FRONTIERLAND"],
    ["HALL OF PRESIDENTS", "HALL OF PRESIDENTS"],
    ["TIKI ROOM", "TIKI ROOM"],
    ["MAIN STREET VEHICLES", "MAIN ST VEHICLES"],
    ["PIRATE'S ADVENTURE", "PIRATE QUEST"],
    ["RAILROAD - FANTASY", "RR FANTASYLAND"],
    ["TRON", "TRON"],
    ["RUNAWAY RAILWAY", "RUNAWAY RAILWAY"],
    ["ROCK 'N' ROLLER", "ROCK 'N' ROLLER"],
    ["ENCHANTED TALES", "BELLE'S TALES"],
    ["SPEEDWAY", "SPEEDWAY"],
    ["COUNTRY BEAR", "COUNTRY BEARS"],
    ["REGAL CARROUSEL", "CARROUSEL"],
    ["TREEHOUSE", "TREEHOUSE"],
    ["TIANA", "TIANA'S BAYOU"],
    ["TURTLE TALK", "TURTLE TALK"],
    ["WILDLIFE EXPRESS", "WILDLIFE EXPRESS"],
    ["KILIMANJARO", "KILIMANJARO SAFARI"],
    ["NA'VI", "NA'VI RIVER"],
    ["MAGIC CARPETS", "ALADDIN CARPETS"],
    ["MONSTERS INC", "LAUGH FLOOR"],
    ["DUMBO", "DUMBO"],
    ["PHILHARMAGIC", "PHILHARMAGIC"],
    ["CAROUSEL OF PROGRESS", "CAROUSEL/PROGRESS"],
    ["DINOSAUR", "DINOSAUR"],
    ["UNDER THE SEA", "LITTLE MERMAID"],
    ["JOURNEY OF WATER", "MOANA WATER WALK"],
    ["REFLECTIONS OF CHINA", "CHINA FILM"],
    ["IMPRESSIONS DE FRANCE", "FRANCE FILM"],
    ["SEVEN DWARFS", "7 DWARFS TRAIN"],
    ["BUZZ LIGHTYEAR", "BUZZ LIGHTYEAR"],
    ["WINNIE THE POOH", "WINNIE THE POOH"],
    ["LITTLE MERMAID", "LITTLE MERMAID"],
    ["PIRATES", "PIRATES"],
    ["BIG THUNDER", "BIG THUNDER MTN"],
    ["RAILROAD - MAIN", "RAILROAD MAIN ST"],
    ["PEOPLEMOVER", "PEOPLEMOVER"],
    ["COSMIC REWIND", "COSMIC REWIND"],
    ["REMY", "REMY'S RATATOUILLE"],
    ["SEAS WITH NEMO", "SEAS WITH NEMO"],
    ["LIVING WITH THE LAND", "LIVING W/ THE LAND"],
    ["FIGMENT", "FIGMENT"],
    ["GRAN FIESTA", "GRAN FIESTA TOUR"],
    ["CANADA FAR", "CANADA FILM"],
    ["TOWER OF TERROR", "TOWER OF TERROR"],
    ["SMUGGLERS RUN", "SMUGGLERS RUN"],
    ["STAR TOURS", "STAR TOURS"],
    ["VACATION FUN", "VACATION FUN"],
    ["FLIGHT OF PASSAGE", "FLIGHT OF PASSAGE"],
    ["ZOOTOPIA", "ZOOTOPIA"],
    ["BLUEY", "BLUEY'S WILD WORLD"],
    ["GORILLA FALLS", "GORILLA FALLS"],
    ["SOARIN", "SOARIN'"],
    ["ALIEN SWIRLING", "ALIEN SAUCERS"],
    ["MAHARAJAH", "MAHARAJAH TREK"],
]

# 64 panel: ten characters or fewer. Matched against the scroll name.
TINY = [
    ["7 DWARFS", "7 DWARFS"], ["PETER PAN", "PETER PAN"],
    ["SPACE MOUNTAIN", "SPACE MTN"], ["BUZZ", "BUZZ"], ["JINGLE", "JINGLE"],
    ["WINNIE", "POOH"], ["HAUNTED", "HAUNTED"], ["SMALL WORLD", "SM WORLD"],
    ["MERMAID", "MERMAID"], ["BIG THUNDER", "BIG THNDR"],
    ["RAILROAD", "RAILROAD"], ["PEOPLEMOVER", "PPL MOVER"],
    ["COSMIC", "COSMIC RW"], ["MISSION", "MSN SPACE"], ["FROZEN", "FROZEN"],
    ["REMY", "REMY"], ["SOARIN", "SOARIN'"], ["SPACESHIP", "SPCSHIP E"],
    ["SEAS WITH", "NEMO"], ["LIVING", "THE LAND"], ["SLINKY", "SLINKY DOG"],
    ["TOWER OF", "TOWER"], ["TOY STORY", "TOY STORY"],
    ["SMUGGLERS", "SMUGGLERS"], ["ALIEN", "SAUCERS"], ["STAR TOURS", "STAR TOURS"],
    ["RISE OF", "RESISTANCE"], ["RUNAWAY", "RUNAWAY RY"],
    ["FLIGHT OF", "FLIGHT"], ["NA'VI", "NA'VI"], ["BLUEY", "BLUEY"],
    ["KILIMANJARO", "SAFARI"], ["EVEREST", "EVEREST"], ["ZOOTOPIA", "ZOOTOPIA"],
]

ALLOWED = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 '&-.:!/"
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
          "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

def clean(name):
    t = str(name).upper().replace("\u2019", "'").replace("\u2013", "-")
    out = ""
    for ch in t.elems():
        if ch in ALLOWED:
            out += ch
    for pair in NICKNAMES:
        if pair[0] in out:
            return pair[1]
    return out.strip()

def clip(c, text, font, maxw):
    if c.text_width(text, font) <= maxw:
        return text
    for k in range(len(text), 0, -1):
        if c.text_width(text[:k], font) <= maxw:
            return text[:k].rstrip(" -:&.'")
    return ""

def get_json(park, path):
    r = http.get(API + park["id"] + path, ttl_seconds = 300)
    if r["status_code"] != 200 or type(r["json"]) != "dict":
        return None
    return r["json"]

def wait_color(w):
    if w < 30:
        return "green"
    if w < 60:
        return "amber"
    if w < 90:
        return "orange"
    return "red"

def ride_rows(data, shortest):
    """[minutes or None if broken down, name], operating rides first."""
    up = []
    down = []
    for e in data.get("liveData") or []:
        if e.get("entityType") != "ATTRACTION":
            continue
        standby = (e.get("queue") or {}).get("STANDBY") or {}
        wait = standby.get("waitTime")
        if e.get("status") == "DOWN":
            down.append([None, clean(e.get("name"))])
        elif e.get("status") == "OPERATING" and wait != None:
            up.append([int(wait), clean(e.get("name"))])
    up = sorted(up, key = lambda r: r[0], reverse = not shortest)
    if len(up) == 0:
        return []
    return up + down

def unix_from_iso(s):
    """'2026-12-25T07:30:00-05:00' to seconds since 1970."""
    y, m, d = int(s[0:4]), int(s[5:7]), int(s[8:10])
    y = y - 1 if m <= 2 else y
    era = y // 400
    yoe = y - era * 400
    doy = (153 * ((m + 9) % 12) + 2) // 5 + d - 1
    days = era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468
    offset = int(s[20:22]) * 3600 + int(s[23:25]) * 60
    if s[19] == "-":
        offset = -offset
    return days * 86400 + int(s[11:13]) * 3600 + int(s[14:16]) * 60 - offset

def next_opening(park, now):
    """['OPENS DEC 26', '9:00 AM'] from the park schedule, or None."""
    data = get_json(park, "/schedule")
    if data == None:
        return None
    best = None
    for e in data.get("schedule") or []:
        if e.get("type") != "OPERATING":
            continue
        s = e.get("openingTime") or ""
        if len(s) < 25 or unix_from_iso(s) <= now:
            continue
        if best == None or unix_from_iso(s) < unix_from_iso(best):
            best = s
    if best == None:
        return None
    hour = int(best[11:13])
    clock = str(hour % 12 or 12) + ":" + best[14:16] + (" AM" if hour < 12 else " PM")
    return ["OPENS " + MONTHS[int(best[5:7]) - 1] + " " + str(int(best[8:10])), clock]

def tiny(name):
    for pair in TINY:
        if pair[0] in name:
            return pair[1]
    return name

# ---- landmarks, drawn in a box 36 wide whose left edge is x ----

def stars(c, x, spots):
    for sx, sy in spots:
        c.pixel(x + sx, sy, "#9FB4FF")

def burst(c, cx, cy, tint):
    c.pixel(cx, cy, "white")
    for dx, dy in [[2, 0], [-2, 0], [0, 2], [0, -2], [1, 1], [-1, -1], [1, -1], [-1, 1]]:
        c.pixel(cx + dx, cy + dy, tint)

def spire(c, x, tip, base, half, roof, wall):
    """One castle turret: pointed roof over a stone shaft down to the ground."""
    c.fill_triangle(x, tip, x - half, base, x + half, base, roof)
    c.rect(x - half + 1, base + 1, x + half - 1, 29, fill = wall)
    c.pixel(x, tip - 1, "#FFD45A")

def castle(c, x):
    stars(c, x, [[3, 12], [33, 11], [12, 3], [25, 14]])
    burst(c, x + 5, 5, "#FF6FB5")
    burst(c, x + 30, 4, "#FFD45A")
    spire(c, x + 7, 15, 20, 2, "#3A6BE0", "#B9A7C9")
    spire(c, x + 29, 15, 20, 2, "#3A6BE0", "#B9A7C9")
    spire(c, x + 13, 10, 17, 3, "#3A6BE0", "#D8C6DE")
    spire(c, x + 23, 10, 17, 3, "#3A6BE0", "#D8C6DE")
    c.rect(x + 9, 22, x + 27, 29, fill = "#D8C6DE")
    spire(c, x + 18, 3, 13, 4, "#4F86FF", "#F2E3EE")
    for wx, wy in [[13, 21], [23, 21], [18, 17], [7, 24], [29, 24]]:
        c.pixel(x + wx, wy, "#FFD45A")
    c.rect(x + 16, 25, x + 20, 29, fill = "#2A1740")
    c.hline(x + 17, 24, 3, "#2A1740")
    c.hline(x + 2, 30, 33, "#2E6B4A")

def sphere(c, x):
    stars(c, x, [[2, 5], [33, 7], [5, 17], [32, 19], [8, 2]])
    c.fill_circle(x + 18, 13, 11, "#AEB8CC")
    # facets: a diamond grid, lit from the upper left
    for dy in range(-10, 11):
        for dx in range(-10, 11):
            if dx * dx + dy * dy > 108:
                continue
            if (dx + dy) % 4 == 0 or (dx - dy) % 4 == 0:
                shade = "#EEF3FF" if dx + dy < -5 else ("#7F88A6" if dx + dy < 7 else "#545C7C")
                c.pixel(x + 18 + dx, 13 + dy, shade)
    for lx in [11, 18, 25]:
        c.line(x + lx, 23 if lx == 18 else 21, x + lx, 29, "#8C95AE")
    c.hline(x + 4, 30, 29, "#7521F9")
    for gx in [6, 14, 22, 30]:
        c.pixel(x + gx, 29, "#FF6FB5")

def tower(c, x):
    # searchlights behind the hotel
    c.line(x + 1, 29, x + 9, 2, "#6B2A3A")
    c.line(x + 35, 29, x + 27, 2, "#6B2A3A")
    stars(c, x, [[3, 6], [32, 9], [5, 14]])
    c.rect(x + 10, 9, x + 26, 29, fill = "#C98A5A")
    c.rect(x + 13, 6, x + 23, 9, fill = "#C98A5A")
    c.fill_triangle(x + 13, 6, x + 18, 2, x + 23, 6, "#7E4A36")
    for tx in [11, 25]:
        c.rect(x + tx - 1, 6, x + tx + 1, 9, fill = "#E0A876")
        c.fill_triangle(x + tx - 2, 5, x + tx, 2, x + tx + 2, 5, "#5E8C7A")
    c.fill_triangle(x + 14, 2, x + 18, 0, x + 22, 2, "#5E8C7A")
    c.rect(x + 7, 17, x + 9, 29, fill = "#A56E48")
    c.rect(x + 27, 17, x + 29, 29, fill = "#A56E48")
    for wy in [12, 16, 20]:
        for wx in [12, 15, 21, 24]:
            c.pixel(x + wx, wy, "#FFE08A")
    c.rect(x + 16, 11, x + 20, 22, fill = "#3A1A14")
    # lightning strike
    c.line(x + 21, 0, x + 17, 7, "#FFF27A")
    c.line(x + 17, 7, x + 20, 7, "#FFF27A")
    c.line(x + 20, 7, x + 16, 15, "#FFF27A")
    c.rect(x + 15, 25, x + 21, 29, fill = "#3A1A14")
    c.hline(x + 14, 24, 9, "#FF4A4A")
    c.hline(x + 2, 30, 33, "#FFC94A")

def tree(c, x):
    stars(c, x, [[2, 4], [34, 6], [31, 2], [3, 20]])
    for cx, cy, r, tint in [[10, 13, 6, "#1F7A3A"], [26, 13, 6, "#1F7A3A"],
                            [18, 9, 8, "#2FA14A"], [13, 8, 4, "#46C25A"],
                            [25, 9, 4, "#2FA14A"], [18, 15, 6, "#2FA14A"]]:
        c.fill_circle(x + cx, cy, r, tint)
    for lx, ly in [[12, 6], [20, 4], [24, 10], [8, 14], [29, 14], [16, 11]]:
        c.pixel(x + lx, ly, "#A8F07A")
    c.rect(x + 15, 17, x + 21, 29, fill = "#8A5A30")
    c.line(x + 15, 20, x + 9, 16, "#8A5A30")
    c.line(x + 21, 20, x + 27, 16, "#8A5A30")
    c.fill_triangle(x + 15, 22, x + 9, 30, x + 15, 30, "#8A5A30")
    c.fill_triangle(x + 21, 22, x + 27, 30, x + 21, 30, "#8A5A30")
    c.vline(x + 18, 20, 9, "#5C3A1C")
    c.hline(x + 3, 30, 31, "#C9A04A")

def icon(c, art, x):
    """7x7 version of each landmark for the 64 panel header."""
    pics = {
        "castle": "...G...\n...B...\n.B.B.B.\n.BBBBB.\n.WWWWW.\n.WWDWW.\n.WWDWW.",
        "sphere": "..SSS..\n.SWSSS.\n.WSSDS.\n.SSDSD.\n..SDS..\n...P...\n..P.P..",
        "tower": "....Y..\n..OY...\n..OOYO.\n..OYOO.\n..OOOO.\n.OODOO.\n.OODOO.",
        "tree": "..GGG..\n.GLGGG.\nGGGGLGG\n.GGGGG.\n...T...\n..TTT..\n.TTTTT.",
    }
    c.sprite(pics[art], x, 1, legend = {
        "G": "#FFD45A" if art == "castle" else "#2FA14A", "L": "#A8F07A",
        "B": "#4F86FF", "W": "#F2E3EE", "D": "#2A1740", "S": "#AEB8CC",
        "P": "#7521F9", "O": "#C98A5A", "Y": "#FFF27A", "T": "#8A5A30",
    })

def draw_theme(c, park, wide):
    """Sky, landmark and park name. Returns the x range for ride rows."""
    top, bottom = park["sky"][0], park["sky"][1]
    if wide:
        c.gradient_rect(8, 0, 43, 31, top, bottom, horizontal = False)
        art = park["art"]
        if art == "castle":
            castle(c, 8)
        elif art == "sphere":
            sphere(c, 8)
        elif art == "tower":
            tower(c, 8)
        else:
            tree(c, 8)
        x0, x1 = 49, c.width - 9
        c.text(park["title"], x0, 1, font = "4x5", color = park["color"])
        # marquee lights run from the title to the right edge
        for dot in range(x0 + c.text_width(park["title"], "4x5") + 4, x1 + 1, 4):
            c.pixel(dot, 3, "#FFD45A" if (dot // 4) % 2 == 0 else park["color"])
        return [x0, x1]
    c.gradient_rect(0, 0, c.width - 1, 8, bottom, top, horizontal = False)
    icon(c, park["art"], 1)
    c.text(park["small"], 10, 2, font = "4x5", color = park["color"])
    c.hline(0, 9, c.width, color.dim(park["color"], 55))
    return [1, c.width - 2]

def message(c, x0, x1, top, bottom, top_color):
    mid = (x0 + x1 + 1) // 2
    wide = c.width >= 128
    font = "6x8" if wide else "4x5"
    c.text(top, mid, 10 if wide else 14, font = font, color = top_color, align = "center")
    c.text(bottom, mid, 21 if wide else 23, font = font, color = "white", align = "center")

def draw(c, ctx, page):
    c.clear()
    pick = ctx.inputs.get("park", "ALL PARKS")
    park = None
    for p in PARKS:
        if p["name"] == pick:
            park = p
    chunk = page
    if park == None:
        park = PARKS[page // 2]
        chunk = page % 2
    wide = c.width >= 128
    size = 3 if wide else 2
    x0, x1 = draw_theme(c, park, wide)

    data = get_json(park, "/live")
    if data == None:
        message(c, x0, x1, "NO DATA", "TRYING AGAIN SOON" if wide else "RETRYING", "amber")
        return
    rows = ride_rows(data, ctx.inputs.get("order", "LONGEST FIRST") == "SHORTEST FIRST")
    if len(rows) == 0:
        opening = next_opening(park, ctx.now.unix)
        if opening == None:
            message(c, x0, x1, "NO WAITS", "POSTED", "gray")
        else:
            message(c, x0, x1, opening[0], opening[1], "gray")
        return

    # Short lists wrap around, so no page is ever blank.
    chunks = (len(rows) + size - 1) // size
    if pick != "ALL PARKS" and page == 7 and chunks > 8:
        chunk = 7 + (ctx.now.unix // 300) % (chunks - 7)
    start = (chunk % chunks) * size
    y = 8 if wide else 13
    for wait, name in rows[start:start + size]:
        value = "DOWN" if wait == None else str(wait)
        tint = "red" if wait == None else wait_color(wait)
        font = "5x7" if wide else "4x5"
        if not wide:
            name = tiny(name)
            value = "DN" if wait == None else value
        room = x1 - x0 - c.text_width(value, "5x7") - 3
        c.text(clip(c, name, font, room), x0, y if wide else y + 1, font = font, color = "white")
        c.text(value, x1, y, font = "5x7", color = tint, align = "right")
        y += 8 if wide else 11

def p1(c, ctx):
    draw(c, ctx, 0)

def p2(c, ctx):
    draw(c, ctx, 1)

def p3(c, ctx):
    draw(c, ctx, 2)

def p4(c, ctx):
    draw(c, ctx, 3)

def p5(c, ctx):
    draw(c, ctx, 4)

def p6(c, ctx):
    draw(c, ctx, 5)

def p7(c, ctx):
    draw(c, ctx, 6)

def p8(c, ctx):
    draw(c, ctx, 7)
