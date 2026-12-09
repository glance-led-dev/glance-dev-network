# Who Represents You (192x32)
#
# A ZIP code (and optional street) -> every district that place sits in, from
# the Census Bureau's geocoder, then the officeholders for those districts
# from a feed rebuilt every morning (congress-legislators, OpenStates,
# Wikipedia). Pages: intro, U.S. Senate, U.S. House, governor, state senate,
# state house, attorney general / secretary of state, next election.

FEED = "https://raw.githubusercontent.com/cdav23/who-represents-you-data/feed/%s.json"
MIRROR = "https://cdn.jsdelivr.net/gh/cdav23/who-represents-you-data@feed/%s.json"
GEO = "https://geocoding.geo.census.gov/geocoder/geographies/"
DEFAULT_ZIP = "83702"

NAVY = "#071A3D"
STRIPE = "#C8102E"
WHITE = "#FFFFFF"
GOLD = "#FFC845"
SOFT = "#9FB3D9"
GREEN = "#3CDC50"
AMBER = "#FFB347"
DIVIDER = "#24375E"

PARTY = {
    "R": ("#8A1020", "#FF8080"),
    "D": ("#14306E", "#8FB4FF"),
}
OTHER_PARTY = ("#3A3A3A", "#D0D0D0")

MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
DAYS = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]

# ---------- dates (ctx.now is UTC; election countdowns run on Eastern time) ----------

def days_from_civil(y, m, d):
    y = y - 1 if m <= 2 else y
    era = (y if y >= 0 else y - 399) // 400
    yoe = y - era * 400
    mp = m - 3 if m > 2 else m + 9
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
    return (y + 1 if m <= 2 else y), m, d

def nth_sunday(y, m, n):
    first = days_from_civil(y, m, 1)
    wd = (first + 3) % 7
    return first + (6 - wd) % 7 + 7 * (n - 1)

def eastern_day(unix):
    y, _, _ = civil_from_days(unix // 86400)
    start = nth_sunday(y, 3, 2) * 86400 + 7 * 3600
    end = nth_sunday(y, 11, 1) * 86400 + 6 * 3600
    offset = 4 if (unix >= start and unix < end) else 5
    return (unix - offset * 3600) // 86400

def parse_day(s):
    p = s.split("-")
    if len(p) != 3:
        return None
    return days_from_civil(int(p[0]), int(p[1]), int(p[2]))

def date_text(day):
    y, m, d = civil_from_days(day)
    return "%s %s %d, %d" % (DAYS[(day + 3) % 7], MONTHS[m - 1], d, y)

# ---------- text ----------

def up(s):
    return ("%s" % s).upper()

def fit(c, s, fonts, maxw):
    for f in fonts:
        if c.text_width(s, f) <= maxw:
            return f
    return None

def clip(c, s, font, maxw):
    t = s
    for _ in range(60):
        if c.text_width(t, font) <= maxw or len(t) <= 1:
            break
        t = t[:-1]
    return t

def rt(c, t, y, color = SOFT, font = "4x5", right = 189):
    c.text(t, right - c.text_width(t, font), y, font = font, color = color)

def wrap(c, words, font, maxw, sep):
    lines = []
    cur = ""
    for w in words:
        t = w if cur == "" else cur + sep + w
        if c.text_width(t, font) <= maxw:
            cur = t
        else:
            if cur != "":
                lines.append(cur)
            cur = w
    if cur != "":
        lines.append(cur)
    return lines

# ---------- data ----------

def get_json(url, params, ttl):
    resp = http.get(url, params = params, ttl_seconds = ttl)
    if resp["status_code"] != 200:
        return None
    j = resp["json"]
    return j if type(j) == "dict" else None

def zip_place(z):
    j = get_json("https://api.zippopotam.us/us/" + z, {}, 86400)
    if j == None or not j.get("places"):
        return None
    p = j["places"][0]
    return {"lat": p.get("latitude"), "lon": p.get("longitude"), "st": up(p.get("state abbreviation", "")),
            "town": up(p.get("place name", ""))}

def districts(geo):
    out = {"cd": None, "up": None, "lo": None, "county": ""}
    for k, v in geo.items():
        if type(v) != "list" or len(v) == 0:
            continue
        x = v[0]
        if "Congressional District" in k:
            code = ""
            for f in x.keys():
                if f.startswith("CD1") and type(x[f]) == "string":
                    code = x[f]
            if code != "" and code.isdigit():
                out["cd"] = "%d" % int(code)
            elif "Large" in x.get("BASENAME", ""):
                out["cd"] = "0"
        elif "Legislative Districts - Upper" in k:
            out["up"] = x.get("BASENAME")
        elif "Legislative Districts - Lower" in k:
            out["lo"] = x.get("BASENAME")
        elif k == "Counties":
            out["county"] = up(x.get("NAME", ""))
    return out

def lookup(ctx):
    """Everything the pages need, or a dict with 'err' (two short lines)."""
    z = "".join([ch for ch in ctx.inputs.get("zip", DEFAULT_ZIP).elems() if ch.isdigit()])[:5]
    if len(z) != 5:
        return {"err": ("ENTER A ZIP CODE", "IN THE APP SETTINGS")}
    street = ctx.inputs.get("street", "").strip()
    place = zip_place(z)
    if place == None:
        return {"err": ("ZIP " + z + " NOT FOUND", "CHECK THE APP SETTINGS")}
    common = {"benchmark": "Public_AR_Current", "vintage": "Current_Current", "format": "json"}
    mode = "zip"
    geo = None
    if street != "":
        p = dict(common)
        p["street"] = street
        p["zip"] = z
        j = get_json(GEO + "address", p, 86400)
        if j != None:
            m = j.get("result", {}).get("addressMatches", [])
            if len(m) > 0:
                geo = m[0].get("geographies")
                st = up(m[0].get("addressComponents", {}).get("state", ""))
                if st != "":
                    place["st"] = st
                mode = "exact"
            else:
                mode = "nomatch"
    if geo == None:
        p = dict(common)
        p["x"] = place["lon"]
        p["y"] = place["lat"]
        j = get_json(GEO + "coordinates", p, 86400)
        if j == None:
            return {"err": ("DISTRICT LOOKUP IS DOWN", "TRYING AGAIN SOON")}
        geo = j.get("result", {}).get("geographies")
    if type(geo) != "dict":
        return {"err": ("DISTRICT LOOKUP IS DOWN", "TRYING AGAIN SOON")}
    feed = None
    for u in (FEED, MIRROR):
        feed = get_json(u % place["st"], {}, 3600)
        if feed != None and feed.get("v") == 1:
            break
        feed = None
    if feed == None:
        return {"err": ("OFFICEHOLDER LIST IS DOWN", "TRYING AGAIN SOON")}
    return {"z": z, "place": place, "mode": mode, "d": districts(geo), "f": feed}

def data(ctx):
    return lookup(ctx)

# ---------- drawing ----------

def frame(c):
    c.fill(NAVY)
    c.rect(0, 0, 191, 0, fill = STRIPE)
    c.rect(0, 31, 191, 31, fill = STRIPE)

def header(c, title, info):
    frame(c)
    c.text(title, 3, 3, font = "4x5", color = GOLD)
    rt(c, info["z"], 3)

def message(c, lines):
    frame(c)
    c.text("WHO REPRESENTS YOU", 3, 3, font = "4x5", color = GOLD)
    c.text(lines[0], 3, 12, font = "5x7", color = WHITE)
    c.text(lines[1], 3, 22, font = "4x5", color = SOFT)

def chip(c, p, x, y, big):
    if p == "":
        return x
    bg, fg = PARTY.get(p, OTHER_PARTY)
    f = "5x7" if big else "4x5"
    w = c.text_width(p, f)
    h = 9 if big else 7
    c.rect(x, y, x + w + 3, y + h - 1, fill = bg)
    c.text(p, x + 2, y + 1, font = f, color = fg)
    return x + w + 4

def foot(c, info):
    m = info["mode"]
    if m == "exact":
        c.text("EXACT FOR YOUR ADDRESS", 3, 24, font = "4x5", color = GREEN)
    elif m == "nomatch":
        c.text("BY ZIP - STREET NOT FOUND", 3, 24, font = "4x5", color = AMBER)
    else:
        c.text("BY ZIP " + info["z"], 3, 24, font = "4x5", color = SOFT)

def big_person(c, info, title, rec, right):
    """One officeholder: name as large as fits, party chip, footer."""
    header(c, title, info)
    if rec == None:
        c.text("SEAT VACANT", 3, 12, font = "8x10", color = WHITE)
    else:
        n = up(rec["n"])
        f = fit(c, n, ["8x10", "6x8", "5x7"], 172)
        if f == None:
            f = "5x7"
            n = clip(c, n, f, 172)
        y = {"8x10": 11, "6x8": 12, "5x7": 13}[f]
        c.text(n, 3, y, font = f, color = WHITE)
        chip(c, rec.get("p", ""), 3 + c.text_width(n, f) + 4, 11 if f == "8x10" else y - 1, True)
    foot(c, info)
    if right != "":
        rt(c, right, 24)

def members(c, info, title, recs):
    """A district with several members (multi-member state house seats)."""
    header(c, title, info)
    names = []
    for r in recs:
        names.append(up(r["n"]) + ((" (" + r["p"] + ")") if r.get("p") else ""))
    lines = wrap(c, names, "4x5", 186, " - ")
    if len(lines) > 3:
        lines = lines[:3]
        lines[2] = clip(c, lines[2], "4x5", 150) + " +MORE"
    y = 10
    for ln in lines:
        c.text(ln, 3, y, font = "4x5", color = WHITE)
        y += 7

def two_rows(c, info, title, rows):
    """Up to two labeled officeholders (governor page, state officers page)."""
    header(c, title, info)
    # the year column shows on every row or on none, so the rows line up
    show = True
    for label, rec, right in rows:
        if rec != None and right != "":
            n = up(rec["n"])
            if 50 + c.text_width(n, "5x7") + 14 + c.text_width(right, "4x5") > 186:
                show = False
    y = 10
    for label, rec, right in rows:
        right = right if show else ""
        c.text(label, 3, y + 1, font = "4x5", color = SOFT)
        if rec == None:
            c.text("NOT ELECTED IN " + info["f"]["st"], 50, y + 1, font = "4x5", color = SOFT)
        else:
            n = up(rec["n"])
            room = 186 - 50 - 12 - ((c.text_width(right, "4x5") + 2) if right != "" else 0)
            nf = "5x7" if c.text_width(n, "5x7") <= room else "4x5"
            n = clip(c, n, nf, room)
            c.text(n, 50, y if nf == "5x7" else y + 1, font = nf, color = WHITE)
            chip(c, rec.get("p", ""), 50 + c.text_width(n, nf) + 3, y, False)
            if right != "":
                rt(c, right, y + 1)
        y += 10

def ordinal_dist(d):
    if d == "0":
        return "AT LARGE"
    return "DISTRICT " + up(d)

# ---------- pages ----------

def tally(info):
    """Party of each officeholder shown on the other pages."""
    f = info["f"]
    d = info["d"]
    ps = [s.get("p", "") for s in f["fed"].get("sen", [])]
    h = f["fed"].get("house", {}).get(d["cd"] or "")
    if h:
        ps.append(h.get("p", ""))
    for k in ("gov", "ltg", "ag", "sos"):
        r = f.get("sw", {}).get(k)
        if r:
            ps.append(r.get("p", ""))
    for key in ("up", "lo"):
        if f["st"] == "NE":
            break
        for r in seat_recs(f.get("leg", {}).get(key, {}), d[key]) or []:
            ps.append(r.get("p", ""))
    return ps

def intro(c, ctx):
    info = data(ctx)
    if "err" in info:
        message(c, info["err"])
        return
    frame(c)
    c.text("WHO REPRESENTS YOU", 3, 3, font = "4x5", color = GOLD)
    m = info["mode"]
    rt(c, info["z"], 3, GREEN if m == "exact" else WHITE)
    tag = {"exact": "EXACT -", "nomatch": "ZIP CENTER -", "zip": "BY ZIP"}[m]
    c.text(tag, 189 - c.text_width(info["z"], "4x5") - 4 - c.text_width(tag, "4x5"), 3, font = "4x5", color = GREEN if m == "exact" else SOFT)
    ps = sorted(tally(info))
    n = len(ps)
    bw = n * 6 - 1
    x0 = 189 - bw
    for i, p in enumerate(ps):
        bg, fg = PARTY.get(p, OTHER_PARTY)
        c.rect(x0 + i * 6, 11, x0 + i * 6 + 4, 15, fill = fg)
    parts = []
    for k in ("D", "R", "I"):
        cnt = len([p for p in ps if p == k])
        if cnt:
            parts.append("%d %s" % (cnt, k))
    rt(c, " - ".join(parts), 18, WHITE)
    town = info["place"]["town"] + ", " + info["place"]["st"]
    room = x0 - 3 - 6
    f = fit(c, town, ["8x10", "6x8", "5x7"], room) or "5x7"
    c.text(clip(c, town, f, room), 3, {"8x10": 11, "6x8": 12, "5x7": 13}[f], font = f, color = WHITE)
    st = info["f"]["st"]
    d = info["d"]
    cd = "AT LARGE" if d["cd"] == "0" else "%s-%s" % (st, d["cd"])
    if st == "NE":
        dl = "%s - LEGISLATURE %s" % (cd, dname(d["up"]))
    elif st == "DC":
        dl = "US HOUSE DELEGATE"
    else:
        dl = "%s - SEN %s - HOUSE %s" % (cd, dname(d["up"]), dname(d["lo"]))
    if c.text_width(dl, "4x5") > 186 - 8 - c.text_width(info["d"]["county"].replace(" COUNTY", " CO."), "4x5"):
        dl = "%s - SEN %s" % (cd, dname(d["up"]))
        if c.text_width(dl, "4x5") > 186 - 8 - c.text_width(info["d"]["county"].replace(" COUNTY", " CO."), "4x5"):
            dl = cd
    county = info["d"]["county"].replace(" COUNTY", " CO.")
    dw = c.text_width(dl, "4x5")
    if dw + 8 + c.text_width(county, "4x5") <= 186:
        c.text(county, 3, 24, font = "4x5", color = SOFT)
        rt(c, dl, 24, GOLD)
    else:
        c.text(clip(c, dl, "4x5", 186), 3, 24, font = "4x5", color = GOLD)

def us_senate(c, ctx):
    info = data(ctx)
    if "err" in info:
        message(c, info["err"])
        return
    f = info["f"]
    header(c, "U.S. SENATE - " + f["name"], info)
    sen = f["fed"].get("sen", [])
    if len(sen) == 0:
        c.text("NO U.S. SENATORS", 3, 12, font = "5x7", color = WHITE)
        c.text("D.C. HAS A NON-VOTING HOUSE DELEGATE", 3, 22, font = "4x5", color = SOFT)
        return
    y = 10
    for s in sen[:2]:
        right = "%d - %d" % (s["since"], s["to"])
        n = clip(c, up(s["n"]), "5x7", 186 - 12 - c.text_width(right, "4x5") - 8)
        c.text(n, 3, y, font = "5x7", color = WHITE)
        chip(c, s.get("p", ""), 3 + c.text_width(n, "5x7") + 3, y, False)
        rt(c, right, y + 1)
        y += 10

def us_house(c, ctx):
    info = data(ctx)
    if "err" in info:
        message(c, info["err"])
        return
    f = info["f"]
    cd = info["d"]["cd"]
    house = f["fed"].get("house", {})
    if cd == None or cd not in house:
        if cd == None and len(house) == 1:
            cd = house.keys()[0]
    title = "U.S. HOUSE - " + f["st"] + " " + (ordinal_dist(cd) if cd != None else "")
    if f["st"] == "DC":
        title = "U.S. HOUSE - D.C. DELEGATE"
    rec = house.get(cd) if cd != None else None
    big_person(c, info, title, rec, ("SINCE %d" % rec["since"]) if rec != None else "")

def governor(c, ctx):
    info = data(ctx)
    if "err" in info:
        message(c, info["err"])
        return
    f = info["f"]
    sw = f.get("sw", {})
    if f["st"] == "DC":
        header(c, "DISTRICT OF COLUMBIA", info)
        c.text("NO GOVERNOR", 3, 12, font = "5x7", color = WHITE)
        c.text("D.C. ELECTS A MAYOR AND COUNCIL", 3, 22, font = "4x5", color = SOFT)
        return
    rows = []
    for label, k in (("GOV", "gov"), ("LT GOV", "ltg")):
        r = sw.get(k)
        right = ("TO %d" % r["to"]) if r != None and r.get("to") else ""
        if r == None and k == "ltg":
            header(c, f["name"] + " STATEWIDE", info)
            continue
        rows.append((label, r, right))
    two_rows(c, info, f["name"] + " STATEWIDE", rows)
    if sw.get("ltg") == None:
        c.text("NO LIEUTENANT GOVERNOR", 3, 21, font = "4x5", color = SOFT)

def dname(d):
    """District label without leading zeros (025 -> 25)."""
    if d != None and d.isdigit():
        return "%d" % int(d)
    return up(d or "")

def seat_recs(seats, d):
    """Members for a district, including lettered seats (19A, 19B) of one district."""
    if d == None:
        return None
    recs = seats.get(d)
    if recs == None and d.isdigit():
        recs = seats.get("%d" % int(d))
    if recs == None:
        base = ("%d" % int(d)) if d.isdigit() else d
        found = []
        for k in sorted(seats.keys()):
            if len(k) == len(base) + 1 and k.startswith(base) and k[-1].isalpha():
                found.extend(seats[k])
        if found:
            recs = found
    return recs

def chamber_page(c, ctx, key):
    info = data(ctx)
    if "err" in info:
        message(c, info["err"])
        return
    f = info["f"]
    st = f["st"]
    leg = f.get("leg", {})
    if st == "NE" and key == "lo":
        header(c, "NEBRASKA LEGISLATURE", info)
        c.text("ONE CHAMBER ONLY", 3, 12, font = "5x7", color = WHITE)
        c.text("NO STATE HOUSE - SEE STATE SENATE", 3, 22, font = "4x5", color = SOFT)
        return
    if st == "DC":
        header(c, "D.C. COUNCIL", info)
        c.text("NO STATE LEGISLATURE", 3, 12, font = "5x7", color = WHITE)
        c.text("D.C. HAS A 13-MEMBER COUNCIL", 3, 22, font = "4x5", color = SOFT)
        return
    chamber = st + (" HOUSE" if key == "lo" else (" LEGISLATURE" if st == "NE" else " SENATE"))
    d = info["d"][key]
    if d == None:
        header(c, chamber, info)
        c.text("DISTRICT NOT FOUND", 3, 12, font = "5x7", color = WHITE)
        c.text("TRY ADDING YOUR STREET", 3, 22, font = "4x5", color = SOFT)
        return
    seats = leg.get(key, {})
    recs = seat_recs(seats, d)
    title = clip(c, chamber + " - " + ("DISTRICT " + dname(d) if (d.isdigit() or (d[:-1].isdigit() and d[-1].isalpha())) else up(d)), "4x5", 150)
    if st == "NE" and recs != None:
        recs = [{"n": r["n"], "p": ""} for r in recs]
    if recs == None or len(recs) == 0:
        big_person(c, info, title, None, "")
    elif len(recs) == 1:
        big_person(c, info, title, recs[0], "")
    else:
        members(c, info, title, recs)
        foot(c, info)

def state_senate(c, ctx):
    chamber_page(c, ctx, "up")

def state_house(c, ctx):
    chamber_page(c, ctx, "lo")

def state_officers(c, ctx):
    info = data(ctx)
    if "err" in info:
        message(c, info["err"])
        return
    f = info["f"]
    sw = f.get("sw", {})
    if f["st"] == "DC":
        header(c, "D.C. OFFICERS", info)
        r = sw.get("ag")
        two_rows(c, info, "D.C. OFFICERS", [("ATTY GEN", r, ("SINCE %d" % r["since"]) if r != None and r.get("since") else "")])
        return
    rows = []
    for label, k in (("ATTY GEN", "ag"), ("SEC OF ST", "sos")):
        r = sw.get(k)
        rows.append((label, r, ("SINCE %d" % r["since"]) if r != None and r.get("since") else ""))
    two_rows(c, info, f["name"] + " STATE OFFICERS", rows)

def wrap_ballot(c, names, cx):
    """Office list in two lines; the first stops short of the day count."""
    lines = []
    cur = ""
    for w in names:
        t = w if cur == "" else cur + " - " + w
        room = (cx - 8) if len(lines) == 0 else 186
        if c.text_width(t, "4x5") <= room:
            cur = t
        else:
            if cur != "":
                lines.append(cur)
            cur = w
    if cur != "":
        lines.append(cur)
    return lines

def next_ballot(c, ctx):
    info = data(ctx)
    if "err" in info:
        message(c, info["err"])
        return
    f = info["f"]
    header(c, "NEXT ON YOUR BALLOT", info)
    today = eastern_day(ctx.now.unix)
    ev = None
    for e in f.get("el", []):
        d = parse_day(e.get("d", ""))
        if d != None and d >= today:
            ev = e
            ev["day"] = d
            break
    if ev == None:
        c.text("NO ELECTION SCHEDULED", 3, 12, font = "5x7", color = WHITE)
        c.text("CHECK BACK SOON", 3, 22, font = "4x5", color = SOFT)
        return
    left = ev["day"] - today
    kind = {"primary": "PRIMARY ", "special": "SPECIAL ", "general": ""}.get(ev.get("k", ""), "")
    c.text(kind + date_text(ev["day"]), 3, 9 if kind == "" else 10, font = "5x7" if kind == "" else "4x5", color = WHITE)
    cx = 189
    if left == 0:
        rt(c, "VOTE TODAY", 10, GOLD, "5x7")
        cx = 189 - c.text_width("VOTE TODAY", "5x7")
    else:
        n = "%d" % left
        lab = "DAY" if left == 1 else "DAYS"
        lw = c.text_width(lab, "4x5")
        c.text(n, 189 - lw - 3 - c.text_width(n, "8x10"), 9, font = "8x10", color = GOLD)
        c.text(lab, 189 - lw, 14, font = "4x5", color = GOLD)
        cx = 189 - lw - 3 - c.text_width(n, "8x10")
    names = []
    for o in ev.get("o", []):
        if o == "LEGISLATURE":
            names.append(f["st"] + " LEGISLATURE")
        elif o == "STATE OFFICES" and "GOVERNOR" in names:
            names[names.index("GOVERNOR")] = "GOVERNOR + STATE OFFICES"
        else:
            names.append(o)
    lines = wrap_ballot(c, names, cx)
    if len(lines) > 2 and "US SENATE" in names and "US HOUSE" in names:
        names[names.index("US SENATE")] = "CONGRESS"
        names.remove("US HOUSE")
        lines = wrap_ballot(c, names, cx)
    if len(lines) > 2:
        lines = lines[:2]
        lines[1] = clip(c, lines[1], "4x5", 160) + " +MORE"
    y = 18
    for ln in lines:
        c.text(ln, 3, y, font = "4x5", color = SOFT)
        y += 6
