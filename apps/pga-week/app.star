# PGA Week (64x32): the 2027 PGA Tour, one week at a time.
# Nine pages make three scenes, and each scene fills three pages in a row, so it
# stays up about nine seconds before the next one comes on.
#   No tournament this week: three holes from around the season.
#   Tournament week: the event and two of its holes, then the live leaders
#   (top four, a hole, next four) once play starts.
# Leaderboard: ESPN public golf feed. Everything else is built in, so the screens
# still work with no network. Hole shapes: OpenStreetMap contributors (ODbL).
FEED = "https://site.api.espn.com/apis/v2/scoreboard/header"
EVENTS = [
    {"name": "AMEX", "key": "AMERICAN EXPRESS", "s": (2027, 1, 21), "e": (2027, 1, 24), "main": "#0123A1", "acc": "#FFFFFF", "opp": False, "holes": ["assets/amex_h1.png", "assets/amex_h2.png", "assets/amex_h3.png"], "cards": ["assets/amex_c1.png", "assets/amex_c2.png", "assets/amex_c3.png"]},
    {"name": "SENTRY", "key": "SENTRY", "s": (2027, 1, 27), "e": (2027, 1, 30), "main": "#011052", "acc": "#7AD0FF", "opp": False, "holes": ["assets/sentry_h1.png", "assets/sentry_h2.png", "assets/sentry_h3.png"], "cards": ["assets/sentry_c1.png", "assets/sentry_c2.png", "assets/sentry_c3.png"]},
    {"name": "PEBBLE", "key": "PEBBLE", "s": (2027, 2, 4), "e": (2027, 2, 7), "main": "#011845", "acc": "#FFE040", "opp": False, "holes": ["assets/pebble_h1.png", "assets/pebble_h2.png", "assets/pebble_h3.png"], "cards": ["assets/pebble_c1.png", "assets/pebble_c2.png", "assets/pebble_c3.png"]},
    {"name": "PHOENIX", "key": "PHOENIX", "s": (2027, 2, 11), "e": (2027, 2, 14), "main": "#013F10", "acc": "#FFD23C", "opp": False, "holes": ["assets/phoenix_h1.png", "assets/phoenix_h2.png", "assets/phoenix_h3.png"], "cards": ["assets/phoenix_c1.png", "assets/phoenix_c2.png", "assets/phoenix_c3.png"]},
    {"name": "GENESIS", "key": "GENESIS INVITATIONAL", "s": (2027, 2, 18), "e": (2027, 2, 21), "main": "#300F04", "acc": "#E8B87A", "opp": False, "holes": ["assets/genesis_h1.png", "assets/genesis_h2.png", "assets/genesis_h3.png"], "cards": ["assets/genesis_c1.png", "assets/genesis_c2.png", "assets/genesis_c3.png"]},
    {"name": "COGNIZANT", "key": "COGNIZANT", "s": (2027, 2, 25), "e": (2027, 2, 28), "main": "#01083F", "acc": "#4AD0F0", "opp": False, "holes": ["assets/cognizant_h1.png", "assets/cognizant_h2.png", "assets/cognizant_h3.png"], "cards": ["assets/cognizant_c1.png", "assets/cognizant_c2.png", "assets/cognizant_c3.png"]},
    {"name": "CADILLAC", "key": "CADILLAC", "s": (2027, 3, 4), "e": (2027, 3, 7), "main": "#03030F", "acc": "#D8C050", "opp": False, "holes": ["assets/cadillac_h1.png", "assets/cadillac_h2.png", "assets/cadillac_h3.png"], "cards": ["assets/cadillac_c1.png", "assets/cadillac_c2.png", "assets/cadillac_c3.png"]},
    {"name": "PLAYERS", "key": "PLAYERS", "s": (2027, 3, 11), "e": (2027, 3, 14), "main": "#010823", "acc": "#FFD23C", "opp": False, "holes": ["assets/players_h1.png", "assets/players_h2.png", "assets/players_h3.png"], "cards": ["assets/players_c1.png", "assets/players_c2.png", "assets/players_c3.png"]},
    {"name": "BAY HILL", "key": "ARNOLD PALMER", "s": (2027, 3, 18), "e": (2027, 3, 21), "main": "#690308", "acc": "#FFD23C", "opp": False, "holes": ["assets/bayhill_h1.png", "assets/bayhill_h2.png", "assets/bayhill_h3.png"], "cards": ["assets/bayhill_c1.png", "assets/bayhill_c2.png", "assets/bayhill_c3.png"]},
    {"name": "HOUSTON", "key": "HOUSTON", "s": (2027, 3, 25), "e": (2027, 3, 28), "main": "#010F3F", "acc": "#F06A1E", "opp": False, "holes": ["assets/houston_h1.png", "assets/houston_h2.png", "assets/houston_h3.png"], "cards": ["assets/houston_c1.png", "assets/houston_c2.png", "assets/houston_c3.png"]},
    {"name": "TEXAS", "key": "TEXAS OPEN", "s": (2027, 4, 1), "e": (2027, 4, 4), "main": "#00353F", "acc": "#FFD23C", "opp": False, "holes": ["assets/valero_h1.png", "assets/valero_h2.png", "assets/valero_h3.png"], "cards": ["assets/valero_c1.png", "assets/valero_c2.png", "assets/valero_c3.png"]},
    {"name": "MASTERS", "key": "MASTERS", "s": (2027, 4, 8), "e": (2027, 4, 11), "main": "#011808", "acc": "#FFE030", "opp": False, "holes": ["assets/masters_h1.png", "assets/masters_h2.png", "assets/masters_h3.png", "assets/masters_h4.png", "assets/masters_h5.png", "assets/masters_h6.png", "assets/masters_h7.png", "assets/masters_h8.png", "assets/masters_h9.png", "assets/masters_h10.png", "assets/masters_h11.png", "assets/masters_h12.png", "assets/masters_h13.png", "assets/masters_h14.png", "assets/masters_h15.png", "assets/masters_h16.png", "assets/masters_h17.png", "assets/masters_h18.png"], "cards": ["assets/masters_c1.png", "assets/masters_c2.png", "assets/masters_c3.png", "assets/masters_c4.png", "assets/masters_c5.png", "assets/masters_c6.png"]},
    {"name": "HERITAGE", "key": "HERITAGE", "s": (2027, 4, 15), "e": (2027, 4, 18), "main": "#010F4F", "acc": "#E02430", "opp": False, "holes": ["assets/heritage_h1.png", "assets/heritage_h2.png", "assets/heritage_h3.png"], "cards": ["assets/heritage_c1.png", "assets/heritage_c2.png", "assets/heritage_c3.png"]},
    {"name": "ZURICH", "key": "ZURICH", "s": (2027, 4, 22), "e": (2027, 4, 25), "main": "#040F62", "acc": "#FFD23C", "opp": False, "holes": ["assets/zurich_h1.png", "assets/zurich_h2.png", "assets/zurich_h3.png"], "cards": ["assets/zurich_c1.png", "assets/zurich_c2.png", "assets/zurich_c3.png"]},
    {"name": "NELSON", "key": "BYRON NELSON", "s": (2027, 4, 29), "e": (2027, 5, 2), "main": "#7E0B03", "acc": "#FFD88A", "opp": False, "holes": ["assets/nelson_h1.png", "assets/nelson_h2.png", "assets/nelson_h3.png"], "cards": ["assets/nelson_c1.png", "assets/nelson_c2.png", "assets/nelson_c3.png"]},
    {"name": "VALSPAR", "key": "VALSPAR", "s": (2027, 5, 6), "e": (2027, 5, 9), "main": "#012362", "acc": "#FF4A8A", "opp": False, "holes": ["assets/valspar_h1.png", "assets/valspar_h2.png", "assets/valspar_h3.png"], "cards": ["assets/valspar_c1.png", "assets/valspar_c2.png", "assets/valspar_c3.png"]},
    {"name": "TRUIST", "key": "TRUIST", "s": (2027, 5, 13), "e": (2027, 5, 16), "main": "#18033F", "acc": "#C8A0F0", "opp": False, "holes": ["assets/truist_h1.png", "assets/truist_h2.png", "assets/truist_h3.png"], "cards": ["assets/truist_c1.png", "assets/truist_c2.png", "assets/truist_c3.png"]},
    {"name": "MYRTLE", "key": "MYRTLE", "s": (2027, 5, 13), "e": (2027, 5, 16), "main": "#003F4F", "acc": "#FFD23C", "opp": True, "holes": ["assets/myrtle_h1.png", "assets/myrtle_h2.png", "assets/myrtle_h3.png"], "cards": ["assets/myrtle_c1.png", "assets/myrtle_c2.png", "assets/myrtle_c3.png"]},
    {"name": "PGA CHAMP", "key": "PGA CHAMPIONSHIP", "s": (2027, 5, 20), "e": (2027, 5, 23), "main": "#010418", "acc": "#E8C24A", "opp": False, "holes": ["assets/pgachamp_h1.png", "assets/pgachamp_h2.png", "assets/pgachamp_h3.png"], "cards": ["assets/pgachamp_c1.png", "assets/pgachamp_c2.png", "assets/pgachamp_c3.png"]},
    {"name": "SCHWAB", "key": "SCHWAB", "s": (2027, 5, 27), "e": (2027, 5, 30), "main": "#010823", "acc": "#E8C24A", "opp": False, "holes": ["assets/schwab_h1.png", "assets/schwab_h2.png", "assets/schwab_h3.png"], "cards": ["assets/schwab_c1.png", "assets/schwab_c2.png", "assets/schwab_c3.png"]},
    {"name": "MEMORIAL", "key": "MEMORIAL TOURNAMENT", "s": (2027, 6, 3), "e": (2027, 6, 6), "main": "#011808", "acc": "#FFD88A", "opp": False, "holes": ["assets/memorial_h1.png", "assets/memorial_h2.png", "assets/memorial_h3.png"], "cards": ["assets/memorial_c1.png", "assets/memorial_c2.png", "assets/memorial_c3.png"]},
    {"name": "CANADIAN", "key": "CANADIAN", "s": (2027, 6, 10), "e": (2027, 6, 13), "main": "#950308", "acc": "#FFFFFF", "opp": False, "holes": ["assets/canada_h1.png"], "cards": ["assets/canada_c1.png", "assets/canada_c2.png", "assets/canada_c3.png"]},
    {"name": "U.S. OPEN", "key": "U.S. OPEN", "s": (2027, 6, 17), "e": (2027, 6, 20), "main": "#010830", "acc": "#E02A3A", "opp": False, "holes": ["assets/usopen_h1.png", "assets/usopen_h2.png", "assets/usopen_h3.png"], "cards": ["assets/usopen_c1.png", "assets/usopen_c2.png", "assets/usopen_c3.png"]},
    {"name": "TRAVELERS", "key": "TRAVELERS", "s": (2027, 6, 24), "e": (2027, 6, 27), "main": "#7E0308", "acc": "#FFFFFF", "opp": False, "holes": ["assets/travelers_h1.png", "assets/travelers_h2.png", "assets/travelers_h3.png"], "cards": ["assets/travelers_c1.png", "assets/travelers_c2.png", "assets/travelers_c3.png"]},
    {"name": "DEERE", "key": "DEERE", "s": (2027, 7, 1), "e": (2027, 7, 4), "main": "#033008", "acc": "#FFD820", "opp": False, "holes": ["assets/deere_h1.png", "assets/deere_h2.png", "assets/deere_h3.png"], "cards": ["assets/deere_c1.png", "assets/deere_c2.png", "assets/deere_c3.png"]},
    {"name": "SCOTTISH", "key": "SCOTTISH", "s": (2027, 7, 8), "e": (2027, 7, 11), "main": "#010F4F", "acc": "#C8A0E0", "opp": False, "holes": ["assets/scottish_h1.png", "assets/scottish_h2.png", "assets/scottish_h3.png"], "cards": ["assets/scottish_c1.png", "assets/scottish_c2.png", "assets/scottish_c3.png"]},
    {"name": "ISCO", "key": "ISCO", "s": (2027, 7, 8), "e": (2027, 7, 11), "main": "#01234F", "acc": "#7AE0FF", "opp": True, "holes": ["assets/isco_h1.png"], "cards": ["assets/isco_c1.png", "assets/isco_c2.png", "assets/isco_c3.png"]},
    {"name": "THE OPEN", "key": "THE OPEN", "s": (2027, 7, 15), "e": (2027, 7, 18), "main": "#01040F", "acc": "#FFE040", "opp": False, "holes": ["assets/theopen_h1.png", "assets/theopen_h2.png", "assets/theopen_h3.png"], "cards": ["assets/theopen_c1.png", "assets/theopen_c2.png", "assets/theopen_c3.png"]},
    {"name": "PUNTACANA", "key": "CORALES", "s": (2027, 7, 15), "e": (2027, 7, 18), "main": "#003F3D", "acc": "#FFE8A0", "opp": True, "holes": [], "cards": ["assets/corales_c1.png", "assets/corales_c2.png", "assets/corales_c3.png"]},
    {"name": "3M OPEN", "key": "3M OPEN", "s": (2027, 7, 22), "e": (2027, 7, 25), "main": "#950303", "acc": "#FFFFFF", "opp": False, "holes": ["assets/threem_h1.png", "assets/threem_h2.png", "assets/threem_h3.png"], "cards": ["assets/threem_c1.png", "assets/threem_c2.png", "assets/threem_c3.png"]},
    {"name": "SOMPO", "key": "SOMPO", "s": (2027, 7, 29), "e": (2027, 8, 1), "main": "#4F030F", "acc": "#FFC890", "opp": False, "holes": ["assets/sompo_h1.png"], "cards": ["assets/sompo_c1.png", "assets/sompo_c2.png", "assets/sompo_c3.png"]},
    {"name": "GO CHAMP", "key": "RAYMOND JAMES", "s": (2027, 8, 5), "e": (2027, 8, 8), "main": "#010F4F", "acc": "#FFD23C", "opp": False, "holes": ["assets/go_h1.png", "assets/go_h2.png", "assets/go_h3.png"], "cards": ["assets/go_c1.png", "assets/go_c2.png", "assets/go_c3.png"]},
    {"name": "ST. JUDE", "key": "ST. JUDE", "s": (2027, 8, 12), "e": (2027, 8, 15), "main": "#7E030F", "acc": "#FFFFFF", "opp": False, "holes": ["assets/stjude_h1.png", "assets/stjude_h2.png", "assets/stjude_h3.png"], "cards": ["assets/stjude_c1.png", "assets/stjude_c2.png", "assets/stjude_c3.png"]},
    {"name": "BMW", "key": "BMW", "s": (2027, 8, 19), "e": (2027, 8, 22), "main": "#042373", "acc": "#8AE0C0", "opp": False, "holes": ["assets/bmw_h1.png", "assets/bmw_h2.png", "assets/bmw_h3.png"], "cards": ["assets/bmw_c1.png", "assets/bmw_c2.png", "assets/bmw_c3.png"]},
    {"name": "TOUR CH.", "key": "TOUR CHAMPIONSHIP", "s": (2027, 8, 26), "e": (2027, 8, 29), "main": "#010418", "acc": "#FFD23C", "opp": False, "holes": ["assets/tourchamp_h1.png", "assets/tourchamp_h2.png", "assets/tourchamp_h3.png"], "cards": ["assets/tourchamp_c1.png", "assets/tourchamp_c2.png", "assets/tourchamp_c3.png"]},
]
HOLES = [h for e in EVENTS for h in e["holes"]]
FOLD = {"\u00c5": "A", "\u00e5": "a", "\u00f8": "o", "\u00d8": "O", "\u00f6": "o", "\u00e9": "e", "\u00e1": "a", "\u00ed": "i", "\u00f1": "n", "\u00f3": "o", "\u00fa": "u", "\u00fc": "u", "\u00e4": "a", "\u00c9": "E", "\u00c1": "A"}

def days(t):
    y, m, d = t[0], t[1], t[2]
    if m <= 2:
        y = y - 1
    era = y // 400
    yoe = y - era * 400
    doy = (153 * (m - 3 if m > 2 else m + 9) + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468

def today(ctx):
    return (ctx.now.unix - 5 * 3600) // 86400

def upcoming(ctx):
    # the next event, or the one being played; it stays up the day after it ends
    t = today(ctx)
    main = None
    for ev in EVENTS:
        if days(ev["e"]) + 1 >= t and not ev["opp"]:
            main = ev
            break
    if main != None and ctx.inputs.get("week", "Main event") == "Opposite field event":
        for ev in EVENTS:
            if ev["opp"] and ev["s"] == main["s"]:
                return ev
    return main

def in_week(ctx, ev):
    d = days(ev["s"])
    # day 0 (1970-01-01) was a Thursday, so (d + 3) % 7 is days since Monday
    return today(ctx) >= d - (d + 3) % 7

def leaders(ctx, ev):
    if ctx.inputs.get("_demo", "") == "" and today(ctx) < days(ev["s"]):
        return None
    r = http.get(FEED, params = {"sport": "golf", "league": "pga"}, ttl_seconds = 60)
    if r["status_code"] != 200 or r["json"] == None:
        return None
    for sp in r["json"].get("sports", []) or []:
        for lg in sp.get("leagues", []) or []:
            for e in lg.get("events", []) or []:
                ps = e.get("competitors", []) or []
                if ev["key"] in (e.get("name", "") or "").upper() and e.get("status", "") != "pre" and ps:
                    return {"final": e.get("status", "") == "post", "rows": ps}
    return None

def last(p):
    n = p.get("lastName", "") or p.get("displayName", "") or ""
    for k in FOLD:
        n = n.replace(k, FOLD[k])
    return n.upper()

def clip(c, s, w):
    for f in ("4x5", "picopixel"):
        if c.text_width(s, f) <= w:
            return s, f
    for n in range(len(s), 0, -1):
        if c.text_width(s[:n], "picopixel") <= w:
            return s[:n], "picopixel"
    return "", "picopixel"

def board(c, ev, b, start):
    masters = ev["name"] == "MASTERS"
    bg, ink, dim, red, over, lead = "#000000", "#FFFFFF", "#8C96A8", "#FF4A4A", "#5AD07A", ev["acc"]
    if masters:
        # the white scoreboard with green letters
        bg, ink, dim, red, over, lead = "#F2F2E6", "#0A4A2A", "#5A7A66", "#C8101E", "#0A4A2A", "#0A4A2A"
    c.fill(bg)
    c.rect(0, 0, 63, 6, fill = ev["main"])
    st = b["rows"][0].get("status", {}) or {}
    tag = "FINAL" if b["final"] else "R%d" % int(st.get("period", 1) or 1)
    w = c.text_width(tag, "picopixel")
    c.text(tag, 63 - w, 1, font = "picopixel", color = "#FFFFFF")
    s, f = clip(c, ev["name"], 59 - w)
    c.text(s, 2, 1, font = f, color = ev["acc"])
    y = 8
    for i, p in enumerate(b["rows"][start:start + 4]):
        st = p.get("status", {}) or {}
        thru = int(st.get("thru", 0) or 0)
        th = "F" if (b["final"] or thru >= 18 or st.get("state", "") == "post") else ("-" if thru == 0 else str(thru))
        score = str(p.get("score", "") or "E")
        pos = str(int(p.get("place", 0) or start + i + 1))
        c.text(pos, 1, y, font = "picopixel", color = lead)
        c.text(th, 63 - c.text_width(th, "picopixel"), y, font = "picopixel", color = dim)
        x = 54 - c.text_width(score, "picopixel")
        c.text(score, x, y, font = "picopixel", color = red if score.startswith("-") else (over if score.startswith("+") else ink))
        px = 3 + c.text_width(pos, "picopixel")
        s, f = clip(c, last(p), x - 2 - px)
        c.text(s, px, y, font = f, color = ink)
        y += 6

def scene(c, ctx, slot):
    m = ctx.now.unix // 60
    ev = upcoming(ctx)
    demo = ctx.inputs.get("_demo", "") != ""
    if ev == None or not (demo or in_week(ctx, ev)):
        # quiet week: a shuffled walk through every hole, and now and then the next stop
        if ev != None and slot == 2 and m % 2 == 0:
            return c.image(ev["cards"][(m // 2) % len(ev["cards"])], 0, 0)
        return c.image(HOLES[((m * 3 + slot) * 41) % len(HOLES)], 0, 0)
    pool = ev["holes"] if ev["holes"] else ev["cards"]
    b = leaders(ctx, ev)
    if b != None and slot == 0:
        return board(c, ev, b, 0)
    if b != None and slot == 2 and len(b["rows"]) > 4:
        return board(c, ev, b, 4)
    if slot == 0:
        return c.image(ev["cards"][m % len(ev["cards"])], 0, 0)
    return c.image(pool[(m * 2 + slot) % len(pool)], 0, 0)

def s1a(c, ctx):
    scene(c, ctx, 0)

def s1b(c, ctx):
    scene(c, ctx, 0)

def s1c(c, ctx):
    scene(c, ctx, 0)

def s2a(c, ctx):
    scene(c, ctx, 1)

def s2b(c, ctx):
    scene(c, ctx, 1)

def s2c(c, ctx):
    scene(c, ctx, 1)

def s3a(c, ctx):
    scene(c, ctx, 2)

def s3b(c, ctx):
    scene(c, ctx, 2)

def s3c(c, ctx):
    scene(c, ctx, 2)
