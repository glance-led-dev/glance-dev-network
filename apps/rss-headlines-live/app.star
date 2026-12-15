# RSS Headlines Live: one headline per page from any RSS or Atom feed,
# refreshed every 5 minutes.
# Pages story1..story5 each show the matching item from the feed.
# The feed is fetched once per refresh (cached), so all five pages
# share a single request.

FEEDS = {
    "NPR News": ("https://feeds.npr.org/1001/rss.xml", "NPR NEWS"),
    "NPR Health": ("https://feeds.npr.org/1128/rss.xml", "NPR HEALTH"),
    "NYT Top Stories": ("https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml", "NYT"),
    "NYT New York": ("https://rss.nytimes.com/services/xml/rss/nyt/NYRegion.xml", "NYT NEW YORK"),
    "NYT World": ("https://rss.nytimes.com/services/xml/rss/nyt/World.xml", "NYT WORLD"),
    "NYT U.S.": ("https://rss.nytimes.com/services/xml/rss/nyt/US.xml", "NYT U.S."),
    "NYT Politics": ("https://rss.nytimes.com/services/xml/rss/nyt/Politics.xml", "NYT POLITICS"),
    "NYT Business": ("https://rss.nytimes.com/services/xml/rss/nyt/Business.xml", "NYT BUSINESS"),
    "NYT Technology": ("https://rss.nytimes.com/services/xml/rss/nyt/Technology.xml", "NYT TECH"),
    "NYT Science": ("https://rss.nytimes.com/services/xml/rss/nyt/Science.xml", "NYT SCIENCE"),
    "NYT Health": ("https://rss.nytimes.com/services/xml/rss/nyt/Health.xml", "NYT HEALTH"),
    "NYT Climate": ("https://rss.nytimes.com/services/xml/rss/nyt/Climate.xml", "NYT CLIMATE"),
    "NYT Arts": ("https://rss.nytimes.com/services/xml/rss/nyt/Arts.xml", "NYT ARTS"),
    "BBC World": ("https://feeds.bbci.co.uk/news/world/rss.xml", "BBC WORLD"),
}

PAGES = 5
CACHE_SECONDS = 300

# Headline fonts, biggest first. The app uses the biggest one that fits
# the whole headline in three lines.
HEADLINE_FONTS = ["5x7", "4x7", "3x7"]
LINE_H = 7
MAX_LINES = 3
SMALL = "4x5"

# Characters the panel fonts don't have, swapped for ones they do.
SWAPS = [
    ("’", "'"), ("‘", "'"), ("‚", "'"), ("′", "'"),
    ("“", "\""), ("”", "\""), ("„", "\""), ("″", "\""),
    ("–", "-"), ("—", "-"), ("‐", "-"), ("‑", "-"), ("−", "-"),
    ("…", "..."), ("•", "-"), (" ", " "), (" ", " "), (" ", " "),
    ("À", "A"), ("Á", "A"), ("Â", "A"), ("Ã", "A"), ("Ä", "A"), ("Å", "A"),
    ("à", "A"), ("á", "A"), ("â", "A"), ("ã", "A"), ("ä", "A"), ("å", "A"),
    ("Ç", "C"), ("ç", "C"),
    ("È", "E"), ("É", "E"), ("Ê", "E"), ("Ë", "E"),
    ("è", "E"), ("é", "E"), ("ê", "E"), ("ë", "E"),
    ("Ì", "I"), ("Í", "I"), ("Î", "I"), ("Ï", "I"),
    ("ì", "I"), ("í", "I"), ("î", "I"), ("ï", "I"),
    ("Ñ", "N"), ("ñ", "N"),
    ("Ò", "O"), ("Ó", "O"), ("Ô", "O"), ("Õ", "O"), ("Ö", "O"), ("Ø", "O"),
    ("ò", "O"), ("ó", "O"), ("ô", "O"), ("õ", "O"), ("ö", "O"), ("ø", "O"),
    ("Ù", "U"), ("Ú", "U"), ("Û", "U"), ("Ü", "U"),
    ("ù", "U"), ("ú", "U"), ("û", "U"), ("ü", "U"),
    ("Ý", "Y"), ("ý", "Y"), ("ÿ", "Y"), ("ß", "SS"),
]

NAMED_ENTITIES = [
    ("&quot;", "\""), ("&apos;", "'"), ("&#39;", "'"), ("&lt;", "<"),
    ("&gt;", ">"), ("&nbsp;", " "), ("&rsquo;", "'"), ("&lsquo;", "'"),
    ("&rdquo;", "\""), ("&ldquo;", "\""), ("&ndash;", "-"), ("&mdash;", "-"),
    ("&hellip;", "..."), ("&eacute;", "E"), ("&ntilde;", "N"),
]

NUMERIC_ENTITIES = {
    34: "\"", 38: "&", 39: "'", 160: " ", 8201: " ", 8203: "",
    8211: "-", 8212: "-", 8216: "'", 8217: "'", 8218: "'",
    8220: "\"", 8221: "\"", 8226: "-", 8230: "...", 8242: "'", 8243: "\"",
}

# ---------------------------------------------------------------- text cleanup

def _decode_numeric(s):
    out = s
    for _ in range(60):
        i = out.find("&#")
        if i < 0:
            break
        j = out.find(";", i)
        if j < 0 or j - i > 10:
            out = out[:i] + out[i + 2:]
            continue
        code = out[i + 2:j]
        n = -1
        if code.startswith("x") or code.startswith("X"):
            digits = code[1:]
            if digits != "" and digits.lower().strip("0123456789abcdef") == "":
                n = int(digits, 16)
        elif code != "" and code.isdigit():
            n = int(code)
        rep = ""
        if n in NUMERIC_ENTITIES:
            rep = NUMERIC_ENTITIES[n]
        elif n >= 32 and n < 127:
            rep = chr(n)
        elif n >= 192 and n < 256:
            rep = chr(n)  # accented letter, folded to plain A-Z below
        out = out[:i] + rep + out[j + 1:]
    return out

def _strip_tags(s):
    out = s
    for _ in range(40):
        i = out.find("<")
        if i < 0:
            break
        j = out.find(">", i)
        if j < 0:
            break  # a lone "<" in the headline, keep it
        out = out[:i] + " " + out[j + 1:]
    return out

def _clean(raw):
    s = raw.replace("<![CDATA[", "").replace("]]>", "")
    s = s.replace("&amp;", "&")  # first, so double-encoded text decodes too
    for pair in NAMED_ENTITIES:
        s = s.replace(pair[0], pair[1])
    s = _strip_tags(s)  # after entities, so escaped HTML like &lt;em&gt; goes too
    s = _decode_numeric(s)
    s = s.upper()
    for pair in SWAPS:
        s = s.replace(pair[0], pair[1])
    kept = []
    for ch in s.elems():
        if ord(ch) >= 32 and ord(ch) < 127:
            kept.append(ch)
        else:
            kept.append(" ")
    return " ".join("".join(kept).split())

# ---------------------------------------------------------------- feed parsing

def _find_tag(body, tag, start):
    # Finds "<tag" only when it's the whole tag name ("<item", not "<items").
    pos = start
    for _ in range(50):
        k = body.find(tag, pos)
        if k < 0:
            return -1
        nxt = body[k + len(tag):k + len(tag) + 1]
        if nxt in [">", " ", "\n", "\r", "\t", "/"]:
            return k
        pos = k + 1
    return -1

def _first_raw(block, name):
    i = _find_tag(block, "<" + name, 0)
    if i < 0:
        return ""
    gt = block.find(">", i)
    if gt < 0:
        return ""
    if block[gt - 1:gt] == "/":
        return ""  # self-closing, no text
    end = block.find("</" + name + ">", gt)
    if end < 0:
        return ""
    return block[gt + 1:end]

def _first_text(block, name):
    return _clean(_first_raw(block, name))

# ---------------------------------------------------------------- dates
# Each story's publish time is read so the panel can show how old it is.

MONTHS = {"JAN": 1, "FEB": 2, "MAR": 3, "APR": 4, "MAY": 5, "JUN": 6,
          "JUL": 7, "AUG": 8, "SEP": 9, "OCT": 10, "NOV": 11, "DEC": 12}

ZONES = {"GMT": 0, "UT": 0, "UTC": 0, "Z": 0, "EST": -5, "EDT": -4,
         "CST": -6, "CDT": -5, "MST": -7, "MDT": -6, "PST": -8, "PDT": -7}

DATE_TAGS = ["pubDate", "dc:date", "published", "updated", "a10:updated"]

def _toint(s):
    s = s.strip()
    if s == "" or not s.isdigit():
        return -1
    t = s.lstrip("0")
    return int(t) if t != "" else 0

def _unix(y, m, d, hh, mm, ss):
    # Days since 1970-01-01 for a calendar date (Howard Hinnant's method).
    if m <= 2:
        y = y - 1
    era = y // 400
    yoe = y - era * 400
    mp = m - 3 if m > 2 else m + 9
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    days = era * 146097 + doe - 719468
    return days * 86400 + hh * 3600 + mm * 60 + ss

def _offset(z):
    z = z.strip().upper()
    if z.startswith("+") or z.startswith("-"):
        digits = z[1:].replace(":", "")
        if len(digits) < 4:
            return 0
        hh = _toint(digits[0:2])
        mm = _toint(digits[2:4])
        if hh < 0 or mm < 0:
            return 0
        secs = hh * 3600 + mm * 60
        return -secs if z.startswith("-") else secs
    return ZONES.get(z, 0) * 3600

def _parse_rfc822(s):
    # "Wed, 09 Dec 2026 14:05:00 -0500" or "... GMT"
    parts = s.replace(",", " ").split()
    if len(parts) > 0 and not parts[0].isdigit():
        parts = parts[1:]
    if len(parts) < 4:
        return -1
    d = _toint(parts[0])
    mon = MONTHS.get(parts[1].upper()[:3], 0)
    y = _toint(parts[2])
    if y >= 0 and y < 100:
        y = y + 2000
    t = parts[3].split(":")
    if len(t) < 2:
        return -1
    hh = _toint(t[0])
    mm = _toint(t[1])
    ss = _toint(t[2]) if len(t) > 2 else 0
    if d < 1 or mon == 0 or y < 1970 or hh < 0 or mm < 0 or ss < 0:
        return -1
    off = _offset(parts[4]) if len(parts) > 4 else 0
    return _unix(y, mon, d, hh, mm, ss) - off

def _parse_iso(s):
    # "2026-12-09T19:05:00Z", "2026-12-09T14:05:00.000-05:00"
    y = _toint(s[0:4])
    mo = _toint(s[5:7])
    d = _toint(s[8:10])
    if y < 1970 or mo < 1 or d < 1:
        return -1
    rest = s[11:]
    hh = 0
    mm = 0
    ss = 0
    off = 0
    if len(rest) >= 5 and rest[2:3] == ":":
        hh = _toint(rest[0:2])
        mm = _toint(rest[3:5])
        tail = rest[5:]
        if tail.startswith(":"):
            ss = _toint(tail[1:3])
            tail = tail[3:]
        if tail.startswith("."):
            tail = tail[1:].lstrip("0123456789")
        if tail != "":
            off = _offset(tail)
    if hh < 0 or mm < 0 or ss < 0:
        return -1
    return _unix(y, mo, d, hh, mm, ss) - off

def _parse_date(raw):
    s = raw.replace("<![CDATA[", "").replace("]]>", "").strip()
    if len(s) >= 10 and s[4:5] == "-" and s[7:8] == "-":
        return _parse_iso(s)
    if s != "":
        return _parse_rfc822(s)
    return -1

def _item_time(block):
    for tag in DATE_TAGS:
        raw = _first_raw(block, tag)
        if raw != "":
            ts = _parse_date(raw)
            if ts > 0:
                return ts
    return -1

def _age(now, ts):
    if ts <= 0 or now <= 0:
        return ""
    secs = now - ts
    if secs < 60:
        return "NOW"
    if secs < 3600:
        return "%dM AGO" % (secs // 60)
    if secs < 86400:
        return "%dH AGO" % (secs // 3600)
    return "%dD AGO" % (secs // 86400)

# ---------------------------------------------------------------- reading the feed

def _parse(body, limit):
    tag = "<item"
    close = "</item>"
    if _find_tag(body, "<item", 0) < 0 and _find_tag(body, "<entry", 0) >= 0:
        tag = "<entry"
        close = "</entry>"
    first = _find_tag(body, tag, 0)
    channel = ""
    if first > 0:
        channel = _first_text(body[:first], "title")
    found = []
    pos = 0
    for _ in range(limit * 4):
        if len(found) >= limit:
            break
        i = _find_tag(body, tag, pos)
        if i < 0:
            break
        j = body.find(close, i)
        if j < 0:
            break
        block = body[i:j]
        title = _first_text(block, "title")
        if title != "":
            found.append({"title": title, "ts": _item_time(block)})
        pos = j + len(close)

    # Stories stay in the feed's own order (the editors' picks come first).
    items = found
    head = body[:2000]
    is_feed = first >= 0 or "<rss" in head or "<feed" in head or "<rdf:RDF" in head or "<channel" in head
    if first < 0 and is_feed:
        channel = _first_text(body, "title")
    return {"items": items, "channel": channel, "is_feed": is_feed}

def _load(ctx):
    custom = (ctx.inputs.get("customurl", "") or "").strip()  # blank = use the feed dropdown
    choice = ctx.inputs.get("feed") or "NPR News"
    url = ""
    label = ""
    if custom != "":
        url = custom
        if not (url.startswith("http://") or url.startswith("https://")):
            url = "https://" + url
    else:
        preset = FEEDS.get(choice, FEEDS["NPR News"])
        url = preset[0]
        label = preset[1]

    resp = http.get(url, headers = {"User-Agent": "Mozilla/5.0 (Glance RSS Headlines)"},
                    ttl_seconds = CACHE_SECONDS)
    if resp["status_code"] != 200:
        return {"error": "load", "label": label or "RSS", "items": []}
    parsed = _parse(resp["body"], PAGES)
    if not parsed["is_feed"]:
        return {"error": "notfeed", "label": label or "RSS", "items": []}
    if label == "":
        label = parsed["channel"] or "RSS"
    return {"error": "", "label": label, "items": parsed["items"]}

# ---------------------------------------------------------------- layout

def _clip(c, s, font, maxw):
    if c.text_width(s, font) <= maxw:
        return s
    for k in range(len(s) - 1, 0, -1):
        if c.text_width(s[:k], font) <= maxw:
            return s[:k]
    return ""

def _ellipsize(c, line, font, maxw):
    words = line.split(" ")
    for k in range(len(words), 0, -1):
        cand = " ".join(words[:k]) + "..."
        if c.text_width(cand, font) <= maxw:
            return cand
    dots = c.text_width("...", font)
    return _clip(c, line, font, maxw - dots).rstrip() + "..."

def _wrap(c, text, font, maxw):
    lines = []
    cur = ""
    for w in text.split(" "):
        if w == "":
            continue
        cand = w if cur == "" else cur + " " + w
        if c.text_width(cand, font) <= maxw:
            cur = cand
            continue
        if cur != "":
            lines.append(cur)
        cur = _clip(c, w, font, maxw)
    if cur != "":
        lines.append(cur)
    return lines

def _fit(c, text, maxw):
    for font in HEADLINE_FONTS:
        lines = _wrap(c, text, font, maxw)
        if len(lines) <= MAX_LINES:
            return (font, lines)
    font = HEADLINE_FONTS[-1]
    lines = _wrap(c, text, font, maxw)[:MAX_LINES]
    lines[-1] = _ellipsize(c, lines[-1], font, maxw)
    return (font, lines)

def _frame(c):
    # Content stays inside the safe zone so neighbors on the Scroll don't merge in.
    pad = 10 if c.width >= 128 else 1
    return (pad, c.width - 1 - pad)

def _header(c, ctx, label, counter, age = ""):
    x0, x1 = _frame(c)
    accent = ctx.inputs.get("accent") or "amber"
    cw = 0
    if counter != "":
        cw = c.text_width(counter, SMALL)
        c.text(counter, x1 - cw + 1, 1, font = SMALL, color = "gray")
    if age != "":
        aw = c.text_width(age, SMALL)
        right = x1 - cw - 6 if cw > 0 else x1
        c.text(age, right - aw + 1, 1, font = SMALL, color = "white")
        cw = cw + 6 + aw
    room = (x1 - x0 + 1) - cw - 8
    tag = _clip(c, label, SMALL, room)
    tw = c.text_width(tag, SMALL)
    c.rect(x0, 0, x0 + tw + 3, 6, fill = accent)
    c.text(tag, x0 + 2, 1, font = SMALL, color = "black")

def _message(c, top, bottom, top_color):
    x0, x1 = _frame(c)
    maxw = x1 - x0 + 1
    c.text(_clip(c, top, "5x7", maxw), x0, 11, font = "5x7", color = top_color)
    c.text(_clip(c, bottom, SMALL, maxw), x0, 21, font = SMALL, color = "gray")

def _story(c, ctx, n):
    c.clear()
    data = _load(ctx)

    if data["error"] == "load":
        _header(c, ctx, data["label"], "")
        _message(c, "FEED DIDN'T LOAD", "CHECK THE LINK OR TRY AGAIN LATER", "red")
        return
    if data["error"] == "notfeed":
        _header(c, ctx, data["label"], "")
        _message(c, "THAT'S NOT A FEED", "USE AN RSS OR ATOM LINK INSTEAD", "amber")
        return

    items = data["items"]
    if len(items) == 0:
        _header(c, ctx, data["label"], "")
        _message(c, "ALL CLEAR", "NO HEADLINES IN THE FEED YET", "green")
        return

    total = len(items)
    counter = "%d/%d" % (min(n + 1, total), total)
    if n >= total:
        _header(c, ctx, data["label"], counter)
        _message(c, "THAT'S ALL FOR NOW", "THIS FEED HAS %d STORIES" % total, "green")
        return

    _header(c, ctx, data["label"], counter, _age(ctx.now.unix, items[n]["ts"]))
    x0, x1 = _frame(c)
    font, lines = _fit(c, items[n]["title"], x1 - x0 + 1)
    block = len(lines) * LINE_H + (len(lines) - 1)
    top = 8 + (24 - block) // 2  # center inside rows 8-31
    for i in range(len(lines)):
        c.text(lines[i], x0, top + i * (LINE_H + 1), font = font, color = "white")

# ---------------------------------------------------------------- pages

def story1(c, ctx):
    _story(c, ctx, 0)

def story2(c, ctx):
    _story(c, ctx, 1)

def story3(c, ctx):
    _story(c, ctx, 2)

def story4(c, ctx):
    _story(c, ctx, 3)

def story5(c, ctx):
    _story(c, ctx, 4)
