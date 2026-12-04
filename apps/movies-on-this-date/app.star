# Movies On This Date (192x32)
#
# The five biggest US wide releases (600+ theaters) that opened on today's
# date, ranked by domestic box office, each with its poster, year, opening
# theater count and total gross. Films that opened limited count on the day
# they went wide. Dates with fewer than five wide releases are filled with
# that day's biggest limited openings, marked LIMITED.
#
# Data: a feed built weekly from Box Office Mojo
# (github.com/cdav23/movies-on-this-date-data), one small file per date.
# Posters are IMDb's, shrunk to 22x32 by images.weserv.nl.
#
# GDN's ctx.now is UTC, so "today" is worked out on Eastern time.

USER_AGENT = "GDN-MoviesOnThisDate (glance-led-panel)"
FEED = "https://raw.githubusercontent.com/cdav23/movies-on-this-date-data/feed/"
MONTHS = ["JANUARY", "FEBRUARY", "MARCH", "APRIL", "MAY", "JUNE", "JULY",
          "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER", "DECEMBER"]
GOLD = "#FFC83D"
DIMGOLD = "#6A4A08"
WHITE = "#FFFFFF"
GRAY = "#8A8A8A"
GREEN = "#5CE27A"
ORANGE = "#FF9A3C"
PW = 22
PH = 32
B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
B64_VAL = {B64[i]: i for i in range(64)}

REEL = ["000000001100000000", "000001111111100000", "000111110011111000", "001111100001111100", "001111100001111100", "011111110011111110", "011000111111000110", "010000100001000010", "111000101101000111", "111111101101111111", "011111100001111110", "011110011110011110", "011100001100001110", "001100001100001100", "001110011110011100", "000111111111111000", "000001111111100000", "000000001100000000"]

# ---------- Eastern date ----------

def days_from_civil(y, m, d):
    yy = (y - 1) if m <= 2 else y
    era = (yy // 400) if yy >= 0 else ((yy - 399) // 400)
    yoe = yy - era * 400
    mm = (m + 9) if m <= 2 else (m - 3)
    doy = (153 * mm + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def civil_from_days(z):
    z += 719468
    era = (z if z >= 0 else z - 146096) // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    return (y + 1 if m <= 2 else y), m, d

def weekday(days):
    return (days + 4) % 7

def nth_sunday(y, m, n):
    first = days_from_civil(y, m, 1)
    return first + (7 - weekday(first)) % 7 + 7 * (n - 1)

def eastern_today(unix):
    # US rules since 2007: EDT from 2 AM the second Sunday of March (07:00
    # UTC) to 2 AM the first Sunday of November (06:00 UTC).
    y, _, _ = civil_from_days(unix // 86400)
    start = nth_sunday(y, 3, 2) * 86400 + 7 * 3600
    end = nth_sunday(y, 11, 1) * 86400 + 6 * 3600
    offset = 4 if (unix >= start and unix < end) else 5
    days = (unix - offset * 3600) // 86400
    ly, lm, ld = civil_from_days(days)
    return ly, lm, ld, weekday(days)


FOLD = {
    "á": "A", "à": "A", "â": "A", "ä": "A", "ã": "A", "å": "A", "Á": "A", "À": "A", "Ä": "A",
    "é": "E", "è": "E", "ê": "E", "ë": "E", "É": "E", "È": "E",
    "í": "I", "ì": "I", "î": "I", "ï": "I", "Í": "I",
    "ó": "O", "ò": "O", "ô": "O", "ö": "O", "õ": "O", "ø": "O", "Ó": "O", "Ö": "O",
    "ú": "U", "ù": "U", "û": "U", "ü": "U", "Ú": "U", "Ü": "U",
    "ñ": "N", "Ñ": "N", "ç": "C", "Ç": "C", "ß": "SS", "ş": "S", "ğ": "G", "ı": "I", "ō": "O",
    "’": "'", "‘": "'", "“": "\"", "”": "\"", "–": "-", "—": "-", "…": "...",
}

def clean(text):
    out = ""
    for ch in text.elems():
        if FOLD.get(ch) != None:
            out += FOLD[ch]
        elif ord(ch) < 128:
            out += ch
    return " ".join(out.upper().split())

def died_year(text):
    # "... (died 2023)" -> 2023, else None
    i = text.find("(died ")
    if i < 0:
        return None
    y = text[i + 6:].split(")")[0].strip()
    return int(y) if y.isdigit() else None

def strip_died(text):
    i = text.find(" (died")
    return text[:i] if i >= 0 else text

def fit_text(c, text, font, maxw):
    if c.text_width(text, font) <= maxw:
        return text
    for i in range(len(text), 0, -1):
        cand = text[:i].rstrip(" ,") + ".."
        if c.text_width(cand, font) <= maxw:
            return cand
    return ""


def _hex2(n):
    s = "0123456789ABCDEF"
    return s[n // 16] + s[n % 16]

def b64_bytes(text):
    out = []
    acc = 0
    bits = 0
    for ch in text.elems():
        v = B64_VAL.get(ch)
        if v == None:
            continue
        acc = (acc << 6 | v) & 0xFFFFFF
        bits += 6
        if bits >= 8:
            bits -= 8
            out.append((acc >> bits) & 0xFF)
    return out

def _u32(b, i):
    return (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3]

def abs(n):
    return -n if n < 0 else n

def png_pixels(b):
    if len(b) < 33 or b[1] != 80 or b[2] != 78 or b[3] != 71:
        return None
    w = _u32(b, 16)
    h = _u32(b, 20)
    if b[24] != 8 or (b[25] != 2 and b[25] != 6) or b[28] != 0:
        return None
    bpp = 3 if b[25] == 2 else 4
    z = []
    i = 8
    for _ in range(64):
        if i + 8 > len(b):
            break
        n = _u32(b, i)
        if b[i + 4] == 73 and b[i + 5] == 68 and b[i + 6] == 65 and b[i + 7] == 84:
            z += b[i + 8:i + 8 + n]
        i += 12 + n
    raw = []
    j = 2
    for _ in range(4096):
        if j + 5 > len(z):
            break
        hdr = z[j]
        if (hdr >> 1) & 3 != 0:
            return None
        ln = z[j + 1] | (z[j + 2] << 8)
        raw += z[j + 5:j + 5 + ln]
        j += 5 + ln
        if hdr & 1:
            break
    stride = w * bpp
    if len(raw) < h * (stride + 1):
        return None
    rows = []
    prev = [0] * stride
    for y in range(h):
        f = raw[y * (stride + 1)]
        line = raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)]
        cur = []
        for k in range(stride):
            a = cur[k - bpp] if k >= bpp else 0
            up = prev[k]
            if f == 0:
                v = line[k]
            elif f == 1:
                v = line[k] + a
            elif f == 2:
                v = line[k] + up
            elif f == 3:
                v = line[k] + (a + up) // 2
            else:
                ul = prev[k - bpp] if k >= bpp else 0
                pp = a + up - ul
                pa = abs(pp - a)
                pb = abs(pp - up)
                pc = abs(pp - ul)
                v = line[k] + (a if pa <= pb and pa <= pc else (up if pb <= pc else ul))
            cur.append(v & 0xFF)
        rows.append(["#" + _hex2(cur[x * bpp]) + _hex2(cur[x * bpp + 1]) + _hex2(cur[x * bpp + 2]) for x in range(w)])
        prev = cur
    return rows

def draw_photo(c, rows, x0, y0):
    for y in range(len(rows)):
        row = rows[y]
        x = 0
        for _ in range(len(row)):
            if x >= len(row):
                break
            e = x
            for _ in range(len(row)):
                if e + 1 < len(row) and row[e + 1] == row[x]:
                    e += 1
                else:
                    break
            c.rect(x0 + x, y0 + y, x0 + e, y0 + y, fill = row[x])
            x = e + 1


def fetch_poster(url):
    if url == None or not url.startswith("https://"):
        return None
    resp = http.get(
        "https://images.weserv.nl/",
        headers = {"User-Agent": USER_AGENT},
        params = {"url": url + "._V1_SX150.jpg", "w": str(PW), "h": str(PH), "fit": "cover", "sharp": "1", "output": "png", "l": "0", "encoding": "base64"},
        ttl_seconds = 604800,
    )
    body = resp.get("body", "")
    if resp["status_code"] != 200 or not body.startswith("data:image/png;base64,"):
        return None
    return png_pixels(b64_bytes(body[22:]))

def commas(n):
    s = str(n)
    out = ""
    for k in range(len(s)):
        if k > 0 and (len(s) - k) % 3 == 0:
            out += ","
        out += s[k]
    return out

def money(g):
    if g >= 1000000000:
        return "$" + str((g + 50000000) // 100000000 / 10.0) + "B"
    if g >= 1000000:
        return "$" + str((g + 50000) // 100000 / 10.0) + "M"
    return "$" + str(g // 1000) + "K"

def clean(text):
    out = ""
    for ch in text.elems():
        if FOLD.get(ch) != None:
            out += FOLD[ch]
        elif ord(ch) < 128:
            out += ch
    return " ".join(out.upper().split())

def today(ctx):
    y, m, d, wd = eastern_today(ctx.now.unix)
    key = ("0" if m < 10 else "") + str(m) + "-" + ("0" if d < 10 else "") + str(d)
    resp = http.get(FEED + key + ".json", headers = {"User-Agent": USER_AGENT}, ttl_seconds = 21600)
    films = None
    if resp["status_code"] == 200 and resp["json"] != None:
        films = resp["json"].get("films", None)
    return m, d, films

def bulbs(c, phase):
    # marquee chase lights around the edge
    i = 0
    for x in range(1, 191, 4):
        on = (i + phase) % 2 == 0
        col = GOLD if on else DIMGOLD
        c.rect(x, 0, x + 1, 1, fill = col)
        c.rect(189 - x + 1, 30, 189 - x + 2, 31, fill = GOLD if not on else DIMGOLD)
        i += 1
    i = 0
    for y in range(5, 27, 4):
        on = (i + phase) % 2 == 0
        c.rect(0, y, 1, y + 1, fill = DIMGOLD if on else GOLD)
        c.rect(190, y, 191, y + 1, fill = GOLD if on else DIMGOLD)
        i += 1

def no_data(c, m, d, msg):
    c.fill("#000000")
    c.bitmap(REEL, 4, 7, "#6A6A7A")
    c.text(MONTHS[m - 1] + " " + str(d), 106, 7, font = "7x10", color = GOLD, align = "center")
    c.text(msg, 106, 21, font = "4x5", color = GRAY, align = "center")

def intro(c, ctx):
    m, d, films = today(ctx)
    c.fill("#000000")
    bulbs(c, 0)
    c.gradient_rect(3, 3, 188, 28, "#6A0C10", "#25040A", horizontal = False)
    c.rect(3, 3, 188, 28, outline = "#B8862B")
    c.bitmap(REEL, 7, 7, "#C9C9D2")
    c.bitmap(REEL, 167, 7, "#C9C9D2")
    c.text("OPENED ON THIS DATE", 96, 5, font = "5x7", color = GOLD, align = "center")
    c.text(MONTHS[m - 1] + " " + str(d), 96, 13, font = "10x14", color = WHITE, align = "center")

def title_lines(c, t, maxw):
    if c.text_width(t, "7x10") <= maxw:
        return "7x10", [t]
    words = t.split(" ")
    for i in range(len(words) - 1, 0, -1):
        a = " ".join(words[:i])
        b = " ".join(words[i:])
        if c.text_width(a, "5x7") <= maxw and c.text_width(b, "5x7") <= maxw:
            return "5x7", [a, b]
    return "5x7", [fit_text(c, t, "5x7", maxw)]

def draw_money(c, f):
    # actual gross (gray), then the same gross in today's ticket prices (green)
    adj = money(f.get("a", f["g"]))
    c.text(adj, 189, 23, font = "5x7", color = GREEN, align = "right")
    x = 189 - c.text_width(adj, "5x7") - 3
    c.text("ADJ", x, 24, font = "4x5", color = GRAY, align = "right")
    x -= c.text_width("ADJ", "4x5") + 4
    c.text(money(f["g"]), x, 23, font = "5x7", color = "#B8B8B8", align = "right")

def film(c, ctx, i):
    m, d, films = today(ctx)
    c.fill("#000000")
    if films == None:
        no_data(c, m, d, "MOVIE LIST UNAVAILABLE")
        return
    if i >= len(films):
        no_data(c, m, d, "NO MORE RELEASES ON THIS DATE")
        return
    f = films[i]
    rows = fetch_poster(f.get("p", ""))
    if rows != None:
        draw_photo(c, rows, 0, 0)
    else:
        c.gradient_rect(0, 0, PW - 1, 31, "#3A2A4A", "#120A18", horizontal = False)
        c.bitmap(REEL, 2, 7, "#6A6A7A")
    x0 = PW + 5
    maxw = 189 - x0
    font, lines = title_lines(c, clean(f["t"]), maxw)
    if font == "7x10":
        c.text(lines[0], x0, 1, font = font, color = WHITE)
    else:
        for k in range(len(lines)):
            c.text(lines[k], x0, 1 + k * 8, font = font, color = WHITE)
    c.line(x0, 16, 189, 16, "#2A2A2A")
    c.text(str(f["y"]), x0, 18, font = "8x12", color = GOLD)
    # theater count is missing for some late-1970s films
    th = ""
    if f.get("th", 0) > 0:
        th = commas(f["th"]) + (" THEATER" if f["th"] == 1 else " THEATERS")
        c.text(th, 189, 17, font = "4x5", color = GRAY, align = "right")
    tag = "LIMITED" if f.get("lim", 0) else "#" + str(i + 1)
    tx = 189 - (c.text_width(th, "4x5") + 6 if th != "" else 0)
    c.text(tag, tx, 17, font = "4x5", color = ORANGE if f.get("lim", 0) else GRAY, align = "right")
    draw_money(c, f)

def film_1(c, ctx):
    film(c, ctx, 0)

def film_2(c, ctx):
    film(c, ctx, 1)

def film_3(c, ctx):
    film(c, ctx, 2)

def film_4(c, ctx):
    film(c, ctx, 3)

def film_5(c, ctx):
    film(c, ctx, 4)
