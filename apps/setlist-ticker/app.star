# Setlist Ticker - your artist's most recent concert setlist.
#
# Pages:
#   show     - artist (hero), venue, city + date, song count
#   songs_1..5 - the setlist in order, 4 songs per page (20 max),
#                numbered; encore songs carry a trailing *
#
# Data: setlist.fm REST API with the user's own free API key.
#   GET /search/artists?artistName=...  -> pick exact name match, else
#                                          the top relevance result
#   GET /artist/{mbid}/setlists?p=1     -> most recent show that
#                                          actually has songs
# Both calls are cached, and refresh is 1800s, so a panel makes at
# most ~96 API calls a day - far under the free tier (~1440/day).
#
# No key / unknown artist / no setlists / API down each get a plain
# help page instead of a blank panel. Tape/intro tracks are skipped.
#
# Layout: 64x32 base (LED V2); content block capped at 128 wide and
# centered on wider SCROLL panels, so titles truncate less there.

MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
          "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

COLOR_BRAND = "skyblue"    # eyebrow identity
COLOR_HERO = "white"       # artist / song titles
COLOR_ACCENT = "amber"     # numbers, encore marks
COLOR_OK = "green"
COLOR_HOT = "red"          # setup problems
COLOR_QUIET = "gray"       # labels, venue, date
COLOR_TRACK = "#20262E"    # hairline

PER_PAGE = 4
MAX_SONGS = 20

# ---- small helpers -------------------------------------------------------

def _s(ctx, key, fallback):
    v = ctx.inputs.get(key, fallback)
    if v == None:
        return fallback
    return str(v).strip()

def _clean(text):
    # Panel fonts are uppercase ASCII. Uppercase, fold a few common
    # accents, drop anything else the font cannot draw.
    folds = {"À": "A", "Á": "A", "Â": "A", "Ä": "A", "È": "E",
             "É": "E", "Ê": "E", "Ë": "E", "Ì": "I", "Í": "I",
             "Î": "I", "Ï": "I", "Ò": "O", "Ó": "O", "Ô": "O",
             "Ö": "O", "Ù": "U", "Ú": "U", "Û": "U", "Ü": "U",
             "Ñ": "N", "Ç": "C", "ß": "SS", "Æ": "AE", "Œ": "OE"}
    keep = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -'.,!?&/()+*"
    out = ""
    up = str(text).upper()
    for i in range(len(up)):
        ch = up[i]
        if ch in folds:
            out = out + folds[ch]
        elif ch in keep:
            out = out + ch
        elif ch == "’":
            out = out + "'"
        elif ch == "–" or ch == "—":
            out = out + "-"
    # Collapse runs of spaces left by dropped characters.
    res = ""
    prev_space = True
    for i in range(len(out)):
        ch = out[i]
        if ch == " ":
            if not prev_space:
                res = res + ch
            prev_space = True
        else:
            res = res + ch
            prev_space = False
    return res.strip()

def _url_encode(text):
    # Percent-encode the punctuation artist names actually contain.
    # Anything else (including accented letters) passes through and
    # the HTTP layer encodes it.
    enc = {" ": "+", "&": "%26", "/": "%2F", "?": "%3F", "#": "%23",
           "+": "%2B", "=": "%3D", "'": "%27", "!": "%21",
           "(": "%28", ")": "%29", ",": "%2C", ":": "%3A"}
    out = ""
    for i in range(len(text)):
        ch = text[i]
        if ch in enc:
            out = out + enc[ch]
        else:
            out = out + ch
    return out

def fit_font(c, text, options, maxw):
    for f in options:
        if c.text_width(text, f) <= maxw:
            return f
    return options[len(options) - 1]

def fit_clip(c, text, fonts, maxw):
    pick = fit_font(c, text, fonts, maxw)
    t = text
    if c.text_width(t, pick) > maxw:
        for k in range(len(t), 0, -1):
            cut = t[:k].rstrip() + ".."
            if c.text_width(cut, pick) <= maxw:
                t = cut
                break
    return [pick, t]

def _int(v, fallback):
    if v == None:
        return fallback
    if type(v) == "int":
        return v
    s = str(v).strip()
    if s == "":
        return fallback
    for i in range(len(s)):
        if s[i] < "0" or s[i] > "9":
            return fallback
    return int(s)

def _ymd_le(a, b):
    if a[0] != b[0]:
        return a[0] < b[0]
    if a[1] != b[1]:
        return a[1] < b[1]
    return a[2] <= b[2]

# ---- data ----------------------------------------------------------------
# Returns a dict. On success: ok=True, artist, venue, city, date label,
# tour, songs = [[title, is_encore], ...], total = full song count.
# On failure: ok=False, error = short code for the help page.

def _api_get(url, key):
    headers = {"x-api-key": key, "Accept": "application/json"}
    resp = http.get(url, headers = headers, ttl_seconds = 1500)
    if resp["status_code"] != 200 or not resp["json"]:
        return None
    j = resp["json"]
    if type(j) != "dict":
        return None
    return j

def _songs_of(setlist):
    songs = []
    sets = setlist.get("sets")
    if type(sets) != "dict":
        return songs
    set_list = sets.get("set")
    if type(set_list) != "list":
        return songs
    for one_set in set_list:
        if type(one_set) != "dict":
            continue
        encore = _int(one_set.get("encore"), 0) > 0
        song_list = one_set.get("song")
        if type(song_list) != "list":
            continue
        for song in song_list:
            if type(song) != "dict":
                continue
            if song.get("tape"):
                continue
            name = _clean(song.get("name", ""))
            if name != "":
                songs = songs + [[name, encore]]
    return songs

def _event_ymd(setlist):
    # eventDate arrives as dd-MM-yyyy.
    ds = str(setlist.get("eventDate", ""))
    parts = ds.split("-")
    if len(parts) != 3:
        return None
    d = _int(parts[0], 0)
    m = _int(parts[1], 0)
    y = _int(parts[2], 0)
    if y <= 0 or m < 1 or m > 12 or d < 1 or d > 31:
        return None
    return [y, m, d]

def board_data(ctx):
    artist_q = _s(ctx, "artist", "")
    key = _s(ctx, "apikey", "")
    if key == "":
        return {"ok": False, "error": "nokey", "artist": _clean(artist_q)}
    if artist_q == "":
        return {"ok": False, "error": "noartist", "artist": ""}

    search = _api_get(
        "https://api.setlist.fm/rest/1.0/search/artists?artistName=" +
        _url_encode(artist_q) + "&p=1&sort=relevance", key)
    if search == None:
        return {"ok": False, "error": "api", "artist": _clean(artist_q)}
    artists = search.get("artist")
    if type(artists) != "list" or len(artists) == 0:
        return {"ok": False, "error": "notfound", "artist": _clean(artist_q)}

    # Exact name match wins; otherwise the top relevance result.
    pick = None
    for a in artists:
        if type(a) == "dict" and str(a.get("name", "")).lower() == artist_q.lower():
            pick = a
            break
    if pick == None:
        for a in artists:
            if type(a) == "dict" and a.get("mbid"):
                pick = a
                break
    if pick == None or not pick.get("mbid"):
        return {"ok": False, "error": "notfound", "artist": _clean(artist_q)}

    result = _api_get(
        "https://api.setlist.fm/rest/1.0/artist/" + str(pick["mbid"]) +
        "/setlists?p=1", key)
    if result == None:
        return {"ok": False, "error": "api", "artist": _clean(artist_q)}
    setlists = result.get("setlist")
    if type(setlists) != "list" or len(setlists) == 0:
        return {"ok": False, "error": "nosets", "artist": _clean(pick.get("name", artist_q))}

    # Most recent show with songs. The list is newest-first but can
    # include future dates with empty sets; skip those, and prefer a
    # show that has already happened.
    today = [ctx.now.year, ctx.now.month, ctx.now.day]
    chosen = None
    chosen_songs = []
    fallback = None
    fallback_songs = []
    for sl in setlists:
        if type(sl) != "dict":
            continue
        songs = _songs_of(sl)
        if len(songs) == 0:
            continue
        if fallback == None:
            fallback = sl
            fallback_songs = songs
        ymd = _event_ymd(sl)
        if ymd != None and _ymd_le(ymd, today):
            chosen = sl
            chosen_songs = songs
            break
    if chosen == None:
        chosen = fallback
        chosen_songs = fallback_songs
    if chosen == None:
        return {"ok": False, "error": "nosets", "artist": _clean(pick.get("name", artist_q))}

    venue = ""
    city = ""
    v = chosen.get("venue")
    if type(v) == "dict":
        venue = _clean(v.get("name", ""))
        cty = v.get("city")
        if type(cty) == "dict":
            city = _clean(cty.get("name", ""))
            state = _clean(cty.get("stateCode", ""))
            if city != "" and state != "":
                city = city + " " + state
    ymd = _event_ymd(chosen)
    date_label = ""
    if ymd != None:
        date_label = MONTHS[ymd[1] - 1] + " " + str(ymd[2]) + " " + str(ymd[0])
    tour = ""
    t = chosen.get("tour")
    if type(t) == "dict":
        tour = _clean(t.get("name", ""))

    return {
        "ok": True,
        "artist": _clean(pick.get("name", artist_q)),
        "venue": venue,
        "city": city,
        "date": date_label,
        "tour": tour,
        "songs": chosen_songs[:MAX_SONGS],
        "total": len(chosen_songs),
    }

# ---- drawing -------------------------------------------------------------
# Content block: at most 128 wide, centered on wider panels.
# Eyebrow y 1..5, hairline y 7, body below.

def _block(c):
    w = c.width if c.width < 128 else 128
    x0 = (c.width - w) // 2
    return [x0, w]

def chrome(c, data, right_label):
    c.fill("black")
    x0, w = _block(c)
    left = x0 + 2
    right = x0 + w - 2
    rw = c.text_width(right_label, "4x5")
    c.text(right_label, right - rw, 1, font = "4x5", color = COLOR_QUIET)
    room = right - rw - 4 - left
    title = data["artist"] if data["artist"] != "" else "SETLIST"
    lf, lt = fit_clip(c, title, ["4x5"], room)
    c.text(lt, left, 1, font = lf, color = COLOR_BRAND)
    c.hline(left, right - 1, 7, color = COLOR_TRACK)
    return [left, right]

def line(c, left, right, text, y, fonts, col):
    sf, st = fit_clip(c, text, fonts, right - left)
    c.text(st, left, y, font = sf, color = col)

def help_page(c, data):
    left, right = chrome(c, data, "SETLIST")
    err = data["error"]
    if err == "nokey":
        hero = "NO API KEY"
        sub1 = "ADD YOUR FREE KEY"
        sub2 = "SETLIST.FM/SETTINGS/API"
    elif err == "noartist":
        hero = "NO ARTIST"
        sub1 = "PICK AN ARTIST"
        sub2 = "IN APP SETTINGS"
    elif err == "notfound":
        hero = "NOT FOUND"
        sub1 = "CHECK ARTIST SPELLING"
        sub2 = "AS ON SETLIST.FM"
    elif err == "nosets":
        hero = "NO SETLISTS"
        sub1 = "NOTHING ON FILE YET"
        sub2 = "TRY ANOTHER ARTIST"
    else:
        hero = "API DOWN"
        sub1 = "SETLIST.FM UNREACHABLE"
        sub2 = "OR KEY NOT VALID"
    hf, ht = fit_clip(c, hero, ["10x16", "7x12", "6x8"], right - left)
    c.text(ht, left, 9, font = hf, color = COLOR_HOT)
    if hf == "10x16":
        line(c, left, right, sub2, 26, ["4x5"], COLOR_QUIET)
    else:
        line(c, left, right, sub1, 20, ["4x5"], COLOR_QUIET)
        line(c, left, right, sub2, 26, ["4x5"], COLOR_QUIET)

def show(c, ctx):
    data = board_data(ctx)
    if not data["ok"]:
        help_page(c, data)
        return
    left, right = chrome(c, data, "LATEST SHOW")
    hf, ht = fit_clip(c, data["artist"], ["10x16", "7x12", "6x8", "5x7"],
                      right - left)
    heights = {"10x16": 16, "7x12": 12, "6x8": 8, "5x7": 7}
    c.text(ht, left, 9, font = hf, color = COLOR_HERO)
    y = 9 + heights[hf] + 1
    if y > 20:
        y = 20
    place = data["venue"]
    if place == "":
        place = data["city"]
    elif data["city"] != "":
        place = place + ", " + data["city"]
    if place != "":
        line(c, left, right, place, y, ["5x7", "4x5"], COLOR_QUIET)
    bits = data["date"]
    count = str(data["total"]) + " SONGS"
    bits = bits + " - " + count if bits != "" else count
    has_encore = False
    for s in data["songs"]:
        if s[1]:
            has_encore = True
    if has_encore:
        bits = bits + " *ENCORE"
    line(c, left, right, bits, 26, ["5x7", "4x5"], COLOR_ACCENT)

def songs_page(c, ctx, page_idx):
    data = board_data(ctx)
    if not data["ok"]:
        help_page(c, data)
        return
    start = page_idx * PER_PAGE
    songs = data["songs"]
    label = "SETLIST " + str(page_idx + 1) + "/5"
    left, right = chrome(c, data, label)
    if start >= len(songs):
        line(c, left, right, "END OF SETLIST", 13, ["6x8", "5x7"], COLOR_QUIET)
        if data["date"] != "":
            line(c, left, right, data["date"], 23, ["4x5"], COLOR_QUIET)
        return
    y = 9
    for i in range(PER_PAGE):
        idx = start + i
        if idx >= len(songs):
            break
        title = songs[idx][0]
        num = str(idx + 1)
        if idx + 1 < 10:
            num = " " + num
        mark = "*" if songs[idx][1] else " "
        nw = c.text_width(num + mark, "4x5")
        c.text(num, left, y, font = "4x5", color = COLOR_ACCENT)
        if songs[idx][1]:
            c.text("*", left + c.text_width(num, "4x5"), y,
                   font = "4x5", color = COLOR_HOT)
        room = right - left - nw - 3
        tf, tt = fit_clip(c, title, ["5x7", "4x5"], room)
        ty = y - 1 if tf == "5x7" else y
        c.text(tt, left + nw + 3, ty, font = tf, color = COLOR_HERO)
        y = y + 6
    if page_idx == 4 and data["total"] > MAX_SONGS:
        more = "+" + str(data["total"] - MAX_SONGS) + " MORE ON SETLIST.FM"
        line(c, left, right, more, 27, ["4x5"], COLOR_QUIET)

def songs_1(c, ctx):
    songs_page(c, ctx, 0)

def songs_2(c, ctx):
    songs_page(c, ctx, 1)

def songs_3(c, ctx):
    songs_page(c, ctx, 2)

def songs_4(c, ctx):
    songs_page(c, ctx, 3)

def songs_5(c, ctx):
    songs_page(c, ctx, 4)
