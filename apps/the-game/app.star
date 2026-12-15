# Ohio State vs Michigan, 128 x 32.
# November kickoff uses Eastern Standard Time (UTC-5).
MONTH_DAYS = [31,28,31,30,31,30,31,31,30,31,30,31]

def leap(y):
    return y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)

def ordinal(y, m, d):
    a = y - 1
    n = 365*a + a//4 - a//100 + a//400 + d
    for i in range(m-1):
        n += MONTH_DAYS[i]
    if m > 2 and leap(y):
        n += 1
    return n

def parse_date(value):
    s = str(value)
    digits = ""
    for i in range(len(s)):
        if s[i] >= "0" and s[i] <= "9":
            digits += s[i]
    if len(digits) < 8:
        return None
    y = int(digits[:4])
    m = int(digits[4:6])
    d = int(digits[6:8])
    if y < 1 or m < 1 or m > 12:
        return None
    limit = MONTH_DAYS[m-1]
    if m == 2 and leap(y):
        limit += 1
    if d < 1 or d > limit:
        return None
    return [y,m,d]

def fit(c, text, y, fonts, color):
    for f in fonts:
        if c.text_width(text, f) <= 124:
            c.text_center(text, y, font=f, color=color)
            return
    c.text_center(text[:20], y, font="4x5", color=color)

def two(n):
    return ("0" if n < 10 else "") + str(n)

# Native pixel-art team marks; no external image files needed.
OSU = [
    "...GGGGGGGG...",
    "..GWWWWWWWWG..",
    ".GWRRRRRRRRWG.",
    "GWRRRRRRRRRRWG",
    "GWRRRWWWWRRRWG",
    "GWRRW....WRRWG",
    "GWRRW....WRRWG",
    "GWRRW....WRRWG",
    "GWRRW....WRRWG",
    "GWRRW....WRRWG",
    "GWRRW....WRRWG",
    "GWRRRWWWWRRRWG",
    "GWRRRRRRRRRRWG",
    ".GWRRRRRRRRWG.",
    "..GWWWWWWWWG..",
    "...GGGGGGGG...",
]
MICH = [
    "YYYYY....YYYYY",
    "YYYYYY..YYYYYY",
    ".YYYYYYYYYYYY.",
    ".YYYYYYYYYYYY.",
    ".YYY.YYYY.YYY.",
    ".YYY..YY..YYY.",
    ".YYY......YYY.",
    ".YYY......YYY.",
    ".YYY......YYY.",
    ".YYY......YYY.",
    "YYYYY....YYYYY",
    "YYYYY....YYYYY",
]

def logo(c, rows, x, y, palette):
    for j in range(len(rows)):
        for i in range(len(rows[j])):
            ch = rows[j][i]
            if ch in palette:
                c.pixel(x+i, y+j, palette[ch])

def red_x(c, x, y, w, h):
    for j in range(h):
        i = j * (w-1) // (h-1)
        c.pixel(x+i, y+j, "#FF0000")
        c.pixel(x+w-1-i, y+j, "#FF0000")

def rivalry_date(y):
    # Ordinal 1 is Monday; Thursday has remainder 4.
    thanksgiving = 22 + (4 - ordinal(y,11,22)%7)%7
    return [y,11,thanksgiving+2]

def main(c, ctx):
    print("The Game: render started")
    c.clear()
    scarlet = "#BB0000"
    gray = "#A7B1B7"
    color = {"scarlet":"#FF263B", "gray":gray, "white":"white"}.get((ctx.inputs.get("accent") or "scarlet"), scarlet)
    now = ctx.now
    current = ordinal(now.year,now.month,now.day)*1440 + now.hour*60 + now.minute
    kickoff = str((ctx.inputs.get("kickoff") or "1200"))
    if kickoff not in ["1200","1500","1530","1900","1930","2000"]:
        kickoff = "1200"
    date = parse_date(ctx.inputs.get("gamedate") or "2027-11-27")
    annual = (ctx.inputs.get("annual") or "on") == "on"
    if date == None:
        date = rivalry_date(now.year)
    if annual and ordinal(date[0],date[1],date[2])*1440 + 1740 <= current:
        year = max(now.year, date[0]+1)
        date = rivalry_date(year)
        if ordinal(date[0],date[1],date[2])*1440 + 1740 <= current:
            date = rivalry_date(year+1)
    target = ordinal(date[0],date[1],date[2])*1440 + (int(kickoff[:2])+5)*60 + int(kickoff[2:])
    classic = "THE GAME " + str(date[0])
    header = {"classic":classic, "rivalry":"OSU VS MICHIGAN", "crossed":"OSU VS XICHIGAN"}.get((ctx.inputs.get("header") or "classic"), classic)
    c.rect(0, 0, 127, 7, fill="#202020")
    fit(c, header, 0, ["5x7", "4x5"], "white")
    if header == classic or header == "OSU VS MICHIGAN":
        prefix = "THE GA" if header == classic else "OSU VS "
        f = "5x7" if c.text_width(header, "5x7") <= 124 else "4x5"
        suffix = header[len(prefix):]
        x = (128-c.text_width(header, f))//2 + c.text_width(header, f) - c.text_width(suffix, f) + 1
        red_x(c, x, 0, 5 if f == "5x7" else 4, 7 if f == "5x7" else 5)
        print("Header M position:", x, "font:", f)
    print("Header rendered:", header)
    print("Game date:", date, "Kickoff:", kickoff)
    left = target-current
    print("Minutes remaining:", left)
    if left <= 0:
        text = "KICKOFF!" if left > -360 else "GO BUCKS!"
    elif (ctx.inputs.get("format") or "detailed") == "days":
        text = str((left+1439)//1440) + " DAYS"
    else:
        text = str(left//1440) + "D " + two((left//60)%24) + "H " + two(left%60) + "M"
    if (ctx.inputs.get("logos") or "on") == "on":
        logo(c, OSU, 3, 10, {"G":gray, "W":"white", "R":scarlet})
        c.rect(109, 10, 125, 25, fill="#00274C")
        logo(c, MICH, 110, 12, {"Y":"#FFCB05"})
        red_x(c, 109, 10, 16, 16)
        red_x(c, 110, 10, 16, 16)
        for f in ["10x16", "7x12", "6x8", "5x7", "4x5"]:
            if c.text_width(text, f) <= 88:
                c.text_center(text, 9 if f == "10x16" else 12, font=f, color=color)
                break
    else:
        fit(c, text, 10, ["10x16","7x12","6x8"], color)
    print("Countdown rendered:", text)
    msg = str((ctx.inputs.get("message") or "GO BUCKS!")).upper()[:20]
    fit(c, msg, 26, ["4x5"], gray)

    print("The Game: render complete")
