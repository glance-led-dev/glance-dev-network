# Office Day Board - business board for your office.
#
# Three pages, one hero each:
#   today    - appointments today (hero), callbacks waiting (sub)
#   next     - next appointment time (hero), callbacks waiting (sub)
#   deadline - days to the tax deadline (hero, color warms as it nears)
#
# Data, in priority order:
#   1. Live JSON feed, when the `feed` setting is filled in. The app
#      fetches https://<feed> every render (cached 240s, refresh 300s),
#      so the board is at most ~5 minutes stale. Expected JSON:
#        {"appointments_today": 12, "next_appointment": "9-30 AM",
#         "callbacks": 3}
#      Any field may be omitted; omitted fields fall back to settings.
#      Note the dash in the time: Glance settings are colon-separated,
#      so a colon in a setting value truncates it. JSON from the feed
#      may use a real colon; it is displayed as-is.
#   2. Manual settings (appts / nextappt / callbacks) when no feed is
#      configured or the feed is unreachable. A feed outage shows an
#      amber dot in the eyebrow instead of going blank.
#
# Layout: 64x32 base (LED V2). On wider SCROLL panels the content block
# is capped at 128 wide and centered, per the safe-zone guideline.
# Eyebrow row: firm name left, date right. Hairline under it. Hero in
# the middle, labelled sub-line at the bottom. Every number is labelled.

MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
          "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
MDAYS = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

COLOR_BRAND = "skyblue"    # firm identity
COLOR_HERO = "white"       # the number that matters
COLOR_OK = "green"         # nothing waiting
COLOR_WAIT = "amber"       # callbacks waiting / feed stale
COLOR_HOT = "red"          # deadline close / many callbacks
COLOR_QUIET = "gray"       # labels, dates
COLOR_TRACK = "#20262E"    # hairline

# ---- small helpers -------------------------------------------------------

def _s(ctx, key, fallback):
    v = ctx.inputs.get(key, fallback)
    if v == None:
        return fallback
    return str(v).strip()

def _int(v, fallback):
    if v == None:
        return fallback
    if type(v) == "int":
        return v
    s = str(v).strip()
    neg = s.startswith("-")
    if neg:
        s = s[1:]
    if s == "":
        return fallback
    for i in range(len(s)):
        if s[i] < "0" or s[i] > "9":
            return fallback
    n = int(s)
    return -n if neg else n

def _digits(s):
    out = ""
    for i in range(len(s)):
        ch = s[i]
        if ch >= "0" and ch <= "9":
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

# ---- dates ---------------------------------------------------------------

def _is_leap(y):
    return y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)

def _mdays(y, m):
    if m == 2 and _is_leap(y):
        return 29
    return MDAYS[m - 1]

def _days_from_civil(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = (yy if yy >= 0 else yy - 399) // 400
    yoe = yy - era * 400
    mm = m + (-3 if m > 2 else 9)
    doy = (153 * mm + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def _deadline_ymd(ctx):
    # Date settings can arrive as a truncated ISO stamp; the first eight
    # digits are always YYYYMMDD (same recovery the Countdown app uses).
    ds = _digits(_s(ctx, "deadline", ""))
    if len(ds) < 8:
        return None
    ty = int(ds[0:4])
    tm = int(ds[4:6])
    td = int(ds[6:8])
    if tm < 1 or tm > 12 or td < 1 or td > _mdays(ty, tm):
        return None
    return [ty, tm, td]

# ---- data ----------------------------------------------------------------
# Returns a dict: firm, appts, nextappt, callbacks, live, stale.
# live = feed returned data this render; stale = feed configured but
# unreachable, so manual settings are showing.

def board_data(ctx):
    data = {
        "firm": _s(ctx, "firm", "YOUR OFFICE").upper(),
        "appts": _int(ctx.inputs.get("appts", 0), 0),
        "nextappt": _s(ctx, "nextappt", "").upper(),
        "callbacks": _int(ctx.inputs.get("callbacks", 0), 0),
        "live": False,
        "stale": False,
    }
    feed = _s(ctx, "feed", "")
    if feed == "":
        return data
    # Settings cannot carry a colon, so the setting is host/path only.
    if feed.startswith("https//"):
        feed = feed[7:]
    if feed.startswith("http//"):
        feed = feed[6:]
    headers = {}
    key = _s(ctx, "feedkey", "")
    if key != "":
        headers = {"X-Board-Key": key}
    resp = http.get("https://" + feed, headers = headers, ttl_seconds = 240)
    if resp["status_code"] != 200 or not resp["json"]:
        data["stale"] = True
        return data
    j = resp["json"]
    if type(j) != "dict":
        data["stale"] = True
        return data
    data["live"] = True
    if j.get("appointments_today") != None:
        data["appts"] = _int(j.get("appointments_today"), data["appts"])
    if j.get("next_appointment") != None:
        data["nextappt"] = str(j.get("next_appointment")).strip().upper()
    if j.get("callbacks") != None:
        data["callbacks"] = _int(j.get("callbacks"), data["callbacks"])
    if j.get("firm") != None and str(j.get("firm")).strip() != "":
        data["firm"] = str(j.get("firm")).strip().upper()
    return data

# ---- drawing -------------------------------------------------------------
# Content block: at most 128 wide, centered on wider panels.
# Rows: eyebrow y 1..5, hairline y 7, hero y 9..22, sub-line y 25..31.
# Nothing overlaps: the hero never grows past 14px tall.

HERO_FONTS = ["11x14", "9x12", "8x10", "6x8"]
HERO_H = {"11x14": 14, "9x12": 12, "8x10": 10, "6x8": 8}

def _block(c):
    w = c.width if c.width < 128 else 128
    x0 = (c.width - w) // 2
    return [x0, w]

def chrome(c, ctx, data):
    c.fill("black")
    x0, w = _block(c)
    left = x0 + 2
    right = x0 + w - 2
    date = MONTHS[ctx.now.month - 1] + " " + str(ctx.now.day)
    dw = c.text_width(date, "4x5")
    # Amber dot: feed configured but unreachable, showing manual numbers.
    dot = 5 if data["stale"] else 0
    room = right - dw - dot - 4 - left
    ff = fit_font(c, data["firm"], ["4x5", "picopixel"], room)
    if c.text_width(data["firm"], ff) > room:
        # Firm name wins over the date when both cannot fit.
        dw = 0
        date = ""
        room = right - dot - left
    lf, lt = fit_clip(c, data["firm"], ["4x5", "picopixel"], room)
    c.text(lt, left, 1, font = lf, color = COLOR_BRAND)
    if date != "":
        c.text(date, right - dw, 1, font = "4x5", color = COLOR_QUIET)
    if data["stale"]:
        c.rect(right - dw - 5, 2, right - dw - 3, 4, fill = COLOR_WAIT)
    c.hline(left, right - 1, 7, color = COLOR_TRACK)
    return [left, right]

def hero_row(c, left, right, hero, hero_col, lines):
    # Hero left, a two-line label stacked beside it. Returns False when
    # the label could not fit, so the page can show it on the sub-line.
    hf = fit_font(c, hero, HERO_FONTS, right - left)
    hw = c.text_width(hero, hf)
    hy = 9 + (14 - HERO_H[hf]) // 2
    c.text(hero, left, hy, font = hf, color = hero_col)
    lx = left + hw + 4
    lw = right - lx
    for lf in ["5x7", "4x5"]:
        ok = True
        for ln in lines:
            if c.text_width(ln, lf) > lw:
                ok = False
        if ok:
            ys = [9, 17] if lf == "5x7" else [10, 17]
            for i in range(len(lines)):
                c.text(lines[i], lx, ys[i], font = lf, color = COLOR_QUIET)
            return True
    return False

def sub_line(c, left, right, text, col):
    sf, st = fit_clip(c, text, ["5x7", "4x5"], right - left)
    c.text(st, left, 25 if sf == "5x7" else 26, font = sf, color = col)

def callbacks_sub(data):
    n = data["callbacks"]
    if n <= 0:
        return ["NO CALLBACKS", COLOR_OK]
    if n == 1:
        return ["1 CALLBACK", COLOR_WAIT]
    col = COLOR_HOT if n >= 5 else COLOR_WAIT
    return [str(n) + " CALLBACKS", col]

def _show_time(t):
    # Settings cannot hold a colon, so times are typed 9-30 AM.
    # Show them as 9:30 AM when the dash sits between digits.
    i = t.find("-")
    if i > 0 and i < len(t) - 1 and t[i - 1].isdigit() and t[i + 1].isdigit():
        return t[:i] + ":" + t[i + 1:]
    return t

# ---- pages ---------------------------------------------------------------

def today(c, ctx):
    data = board_data(ctx)
    left, right = chrome(c, ctx, data)
    n = data["appts"]
    lines = ["APPT", "TODAY"] if n == 1 else ["APPTS", "TODAY"]
    text, col = callbacks_sub(data)
    if not hero_row(c, left, right, str(n), COLOR_HERO, lines):
        text, col = "APPTS TODAY", COLOR_QUIET
    sub_line(c, left, right, text, col)

def next(c, ctx):
    data = board_data(ctx)
    left, right = chrome(c, ctx, data)
    nxt = _show_time(data["nextappt"])
    if nxt == "":
        hero_row(c, left, right, "NONE", COLOR_QUIET, [])
    else:
        hero_row(c, left, right, nxt, COLOR_HERO, [])
    sub_line(c, left, right, "NEXT APPT", COLOR_QUIET)

def deadline(c, ctx):
    data = board_data(ctx)
    left, right = chrome(c, ctx, data)
    target = _deadline_ymd(ctx)
    if target == None:
        hero_row(c, left, right, "SET", COLOR_HOT, ["DUE", "DATE"])
        sub_line(c, left, right, "IN SETTINGS", COLOR_QUIET)
        return
    ty, tm, td = target[0], target[1], target[2]
    left_days = _days_from_civil(ty, tm, td) - _days_from_civil(
        ctx.now.year, ctx.now.month, ctx.now.day)
    when = MONTHS[tm - 1] + " " + str(td)
    if left_days < 0:
        hero_row(c, left, right, "DONE", COLOR_OK, [])
        sub_line(c, left, right, "PAST " + when, COLOR_QUIET)
        return
    if left_days == 0:
        hero_row(c, left, right, "TODAY", COLOR_HOT, [])
        sub_line(c, left, right, "TAX DEADLINE", COLOR_WAIT)
        return
    if left_days <= 7:
        col = COLOR_HOT
    elif left_days <= 30:
        col = COLOR_WAIT
    else:
        col = "yellow"
    lines = ["DAY", "LEFT"] if left_days == 1 else ["DAYS", "LEFT"]
    hero_row(c, left, right, str(left_days), col, lines)
    sub_line(c, left, right, "DUE " + when, COLOR_QUIET)
