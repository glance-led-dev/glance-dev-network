# Bible Verse for the GLANCE Scroll (192x32).
#
# One verse a day from the King James Version (public domain; modern translations
# such as the NIV, ESV and NLT are copyrighted and can't be redistributed here).
#
# Layout, left to right:
#   - a glowing cross in the accent color, with the reference (book, then
#     chapter:verse) beneath it
#   - a thin divider with a small diamond at its middle
#   - the verse, centered, in the biggest font that fits (5x7, or the narrower 4x7 for the longest verses)
#
# Every verse below was checked to fit at least the 4x7 rung, so nothing is ever
# cut off. Where a verse runs long, the list holds its best-known opening clause
# rather than an ellipsised fragment.

# [book, chapter:verse, text]. Book abbreviations stay within 7 characters so they
# fit the reference column.
VERSES = [
    ["JOHN", "3:16", "FOR GOD SO LOVED THE WORLD, THAT HE GAVE HIS ONLY BEGOTTEN SON"],
    ["JER", "29:11", "FOR I KNOW THE THOUGHTS THAT I THINK TOWARD YOU, SAITH THE LORD, THOUGHTS OF PEACE, AND NOT OF EVIL"],
    ["JOSH", "1:9", "BE STRONG AND OF A GOOD COURAGE; BE NOT AFRAID, NEITHER BE THOU DISMAYED: FOR THE LORD THY GOD IS WITH THEE"],
    ["ISA", "40:31", "THEY THAT WAIT UPON THE LORD SHALL RENEW THEIR STRENGTH; THEY SHALL MOUNT UP WITH WINGS AS EAGLES"],
    ["PS", "23:1", "THE LORD IS MY SHEPHERD; I SHALL NOT WANT."],
    ["PS", "23:4", "YEA, THOUGH I WALK THROUGH THE VALLEY OF THE SHADOW OF DEATH, I WILL FEAR NO EVIL: FOR THOU ART WITH ME"],
    ["PROV", "3:5", "TRUST IN THE LORD WITH ALL THINE HEART; AND LEAN NOT UNTO THINE OWN UNDERSTANDING."],
    ["PROV", "3:6", "IN ALL THY WAYS ACKNOWLEDGE HIM, AND HE SHALL DIRECT THY PATHS."],
    ["MATT", "11:28", "COME UNTO ME, ALL YE THAT LABOUR AND ARE HEAVY LADEN, AND I WILL GIVE YOU REST."],
    ["PHIL", "4:13", "I CAN DO ALL THINGS THROUGH CHRIST WHICH STRENGTHENETH ME."],
    ["PHIL", "4:7", "AND THE PEACE OF GOD, WHICH PASSETH ALL UNDERSTANDING, SHALL KEEP YOUR HEARTS AND MINDS THROUGH CHRIST JESUS."],
    ["PHIL", "4:4", "REJOICE IN THE LORD ALWAY: AND AGAIN I SAY, REJOICE."],
    ["PHIL", "4:19", "BUT MY GOD SHALL SUPPLY ALL YOUR NEED ACCORDING TO HIS RICHES IN GLORY BY CHRIST JESUS."],
    ["ROM", "8:28", "AND WE KNOW THAT ALL THINGS WORK TOGETHER FOR GOOD TO THEM THAT LOVE GOD"],
    ["ROM", "8:31", "IF GOD BE FOR US, WHO CAN BE AGAINST US?"],
    ["ROM", "5:8", "BUT GOD COMMENDETH HIS LOVE TOWARD US, IN THAT, WHILE WE WERE YET SINNERS, CHRIST DIED FOR US."],
    ["ROM", "15:13", "NOW THE GOD OF HOPE FILL YOU WITH ALL JOY AND PEACE IN BELIEVING"],
    ["ROM", "12:12", "REJOICING IN HOPE; PATIENT IN TRIBULATION; CONTINUING INSTANT IN PRAYER"],
    ["ROM", "12:21", "BE NOT OVERCOME OF EVIL, BUT OVERCOME EVIL WITH GOOD."],
    ["PS", "46:1", "GOD IS OUR REFUGE AND STRENGTH, A VERY PRESENT HELP IN TROUBLE."],
    ["PS", "46:10", "BE STILL, AND KNOW THAT I AM GOD."],
    ["PS", "118:24", "THIS IS THE DAY WHICH THE LORD HATH MADE; WE WILL REJOICE AND BE GLAD IN IT."],
    ["PS", "119:105", "THY WORD IS A LAMP UNTO MY FEET, AND A LIGHT UNTO MY PATH."],
    ["PS", "27:1", "THE LORD IS MY LIGHT AND MY SALVATION; WHOM SHALL I FEAR?"],
    ["PS", "121:1", "I WILL LIFT UP MINE EYES UNTO THE HILLS, FROM WHENCE COMETH MY HELP."],
    ["PS", "121:2", "MY HELP COMETH FROM THE LORD, WHICH MADE HEAVEN AND EARTH."],
    ["PS", "34:8", "O TASTE AND SEE THAT THE LORD IS GOOD: BLESSED IS THE MAN THAT TRUSTETH IN HIM."],
    ["PS", "37:4", "DELIGHT THYSELF ALSO IN THE LORD; AND HE SHALL GIVE THEE THE DESIRES OF THINE HEART."],
    ["PS", "51:10", "CREATE IN ME A CLEAN HEART, O GOD; AND RENEW A RIGHT SPIRIT WITHIN ME."],
    ["PS", "19:1", "THE HEAVENS DECLARE THE GLORY OF GOD; AND THE FIRMAMENT SHEWETH HIS HANDYWORK."],
    ["PS", "30:5", "WEEPING MAY ENDURE FOR A NIGHT, BUT JOY COMETH IN THE MORNING."],
    ["PS", "55:22", "CAST THY BURDEN UPON THE LORD, AND HE SHALL SUSTAIN THEE"],
    ["PS", "91:1", "HE THAT DWELLETH IN THE SECRET PLACE OF THE MOST HIGH SHALL ABIDE UNDER THE SHADOW OF THE ALMIGHTY."],
    ["PS", "103:1", "BLESS THE LORD, O MY SOUL: AND ALL THAT IS WITHIN ME, BLESS HIS HOLY NAME."],
    ["PS", "136:1", "O GIVE THANKS UNTO THE LORD; FOR HE IS GOOD: FOR HIS MERCY ENDURETH FOR EVER."],
    ["PS", "139:14", "I WILL PRAISE THEE; FOR I AM FEARFULLY AND WONDERFULLY MADE"],
    ["PS", "147:3", "HE HEALETH THE BROKEN IN HEART, AND BINDETH UP THEIR WOUNDS."],
    ["PS", "150:6", "LET EVERY THING THAT HATH BREATH PRAISE THE LORD. PRAISE YE THE LORD."],
    ["PS", "133:1", "BEHOLD, HOW GOOD AND HOW PLEASANT IT IS FOR BRETHREN TO DWELL TOGETHER IN UNITY!"],
    ["PROV", "16:3", "COMMIT THY WORKS UNTO THE LORD, AND THY THOUGHTS SHALL BE ESTABLISHED."],
    ["PROV", "18:10", "THE NAME OF THE LORD IS A STRONG TOWER: THE RIGHTEOUS RUNNETH INTO IT, AND IS SAFE."],
    ["PROV", "17:22", "A MERRY HEART DOETH GOOD LIKE A MEDICINE"],
    ["PROV", "15:1", "A SOFT ANSWER TURNETH AWAY WRATH: BUT GRIEVOUS WORDS STIR UP ANGER."],
    ["ECCL", "3:1", "TO EVERY THING THERE IS A SEASON, AND A TIME TO EVERY PURPOSE UNDER THE HEAVEN"],
    ["ISA", "41:10", "FEAR THOU NOT; FOR I AM WITH THEE: BE NOT DISMAYED; FOR I AM THY GOD"],
    ["ISA", "26:3", "THOU WILT KEEP HIM IN PERFECT PEACE, WHOSE MIND IS STAYED ON THEE"],
    ["ISA", "40:8", "THE GRASS WITHERETH, THE FLOWER FADETH: BUT THE WORD OF OUR GOD SHALL STAND FOR EVER."],
    ["ISA", "9:6", "FOR UNTO US A CHILD IS BORN, UNTO US A SON IS GIVEN"],
    ["LAM", "3:23", "THEY ARE NEW EVERY MORNING: GREAT IS THY FAITHFULNESS."],
    ["MICAH", "6:8", "WHAT DOTH THE LORD REQUIRE OF THEE, BUT TO DO JUSTLY, AND TO LOVE MERCY, AND TO WALK HUMBLY WITH THY GOD?"],
    ["ZEPH", "3:17", "THE LORD THY GOD IN THE MIDST OF THEE IS MIGHTY"],
    ["NUM", "6:24", "THE LORD BLESS THEE, AND KEEP THEE"],
    ["DEUT", "31:6", "BE STRONG AND OF A GOOD COURAGE, FEAR NOT, NOR BE AFRAID OF THEM"],
    ["NEH", "8:10", "THE JOY OF THE LORD IS YOUR STRENGTH."],
    ["GEN", "1:1", "IN THE BEGINNING GOD CREATED THE HEAVEN AND THE EARTH."],
    ["GEN", "1:3", "AND GOD SAID, LET THERE BE LIGHT: AND THERE WAS LIGHT."],
    ["MATT", "5:14", "YE ARE THE LIGHT OF THE WORLD. A CITY THAT IS SET ON AN HILL CANNOT BE HID."],
    ["MATT", "5:16", "LET YOUR LIGHT SO SHINE BEFORE MEN, THAT THEY MAY SEE YOUR GOOD WORKS, AND GLORIFY YOUR FATHER WHICH IS IN HEAVEN."],
    ["MATT", "6:33", "BUT SEEK YE FIRST THE KINGDOM OF GOD, AND HIS RIGHTEOUSNESS; AND ALL THESE THINGS SHALL BE ADDED UNTO YOU."],
    ["MATT", "6:34", "TAKE THEREFORE NO THOUGHT FOR THE MORROW"],
    ["MATT", "7:7", "ASK, AND IT SHALL BE GIVEN YOU; SEEK, AND YE SHALL FIND; KNOCK, AND IT SHALL BE OPENED UNTO YOU"],
    ["MATT", "19:26", "WITH GOD ALL THINGS ARE POSSIBLE."],
    ["MATT", "28:20", "LO, I AM WITH YOU ALWAY, EVEN UNTO THE END OF THE WORLD."],
    ["MARK", "9:23", "ALL THINGS ARE POSSIBLE TO HIM THAT BELIEVETH."],
    ["LUKE", "1:37", "FOR WITH GOD NOTHING SHALL BE IMPOSSIBLE."],
    ["JOHN", "1:5", "AND THE LIGHT SHINETH IN DARKNESS; AND THE DARKNESS COMPREHENDED IT NOT."],
    ["JOHN", "8:12", "I AM THE LIGHT OF THE WORLD: HE THAT FOLLOWETH ME SHALL NOT WALK IN DARKNESS"],
    ["JOHN", "11:25", "I AM THE RESURRECTION, AND THE LIFE"],
    ["JOHN", "11:35", "JESUS WEPT."],
    ["JOHN", "13:34", "A NEW COMMANDMENT I GIVE UNTO YOU, THAT YE LOVE ONE ANOTHER"],
    ["JOHN", "14:6", "I AM THE WAY, THE TRUTH, AND THE LIFE: NO MAN COMETH UNTO THE FATHER, BUT BY ME."],
    ["JOHN", "14:27", "PEACE I LEAVE WITH YOU, MY PEACE I GIVE UNTO YOU"],
    ["JOHN", "15:13", "GREATER LOVE HATH NO MAN THAN THIS, THAT A MAN LAY DOWN HIS LIFE FOR HIS FRIENDS."],
    ["JOHN", "16:33", "IN THE WORLD YE SHALL HAVE TRIBULATION: BUT BE OF GOOD CHEER; I HAVE OVERCOME THE WORLD."],
    ["1 COR", "13:4", "CHARITY SUFFERETH LONG, AND IS KIND; CHARITY ENVIETH NOT"],
    ["1 COR", "13:13", "AND NOW ABIDETH FAITH, HOPE, CHARITY, THESE THREE; BUT THE GREATEST OF THESE IS CHARITY."],
    ["1 COR", "16:14", "LET ALL YOUR THINGS BE DONE WITH CHARITY."],
    ["2 COR", "5:7", "FOR WE WALK BY FAITH, NOT BY SIGHT"],
    ["2 COR", "5:17", "IF ANY MAN BE IN CHRIST, HE IS A NEW CREATURE: OLD THINGS ARE PASSED AWAY"],
    ["2 COR", "12:9", "MY GRACE IS SUFFICIENT FOR THEE: FOR MY STRENGTH IS MADE PERFECT IN WEAKNESS."],
    ["GAL", "5:22", "THE FRUIT OF THE SPIRIT IS LOVE, JOY, PEACE, LONGSUFFERING, GENTLENESS, GOODNESS, FAITH"],
    ["GAL", "6:9", "LET US NOT BE WEARY IN WELL DOING: FOR IN DUE SEASON WE SHALL REAP, IF WE FAINT NOT."],
    ["EPH", "2:8", "FOR BY GRACE ARE YE SAVED THROUGH FAITH; AND THAT NOT OF YOURSELVES: IT IS THE GIFT OF GOD"],
    ["EPH", "4:32", "AND BE YE KIND ONE TO ANOTHER, TENDERHEARTED, FORGIVING ONE ANOTHER"],
    ["EPH", "6:10", "BE STRONG IN THE LORD, AND IN THE POWER OF HIS MIGHT."],
    ["COL", "3:23", "WHATSOEVER YE DO, DO IT HEARTILY, AS TO THE LORD, AND NOT UNTO MEN"],
    ["1 THESS", "5:16-18", "REJOICE EVERMORE. PRAY WITHOUT CEASING. IN EVERY THING GIVE THANKS"],
    ["2 TIM", "1:7", "FOR GOD HATH NOT GIVEN US THE SPIRIT OF FEAR; BUT OF POWER, AND OF LOVE, AND OF A SOUND MIND."],
    ["HEB", "11:1", "NOW FAITH IS THE SUBSTANCE OF THINGS HOPED FOR, THE EVIDENCE OF THINGS NOT SEEN."],
    ["HEB", "13:5", "I WILL NEVER LEAVE THEE, NOR FORSAKE THEE."],
    ["HEB", "13:8", "JESUS CHRIST THE SAME YESTERDAY, AND TO DAY, AND FOR EVER."],
    ["JAMES", "1:17", "EVERY GOOD GIFT AND EVERY PERFECT GIFT IS FROM ABOVE"],
    ["JAMES", "4:8", "DRAW NIGH TO GOD, AND HE WILL DRAW NIGH TO YOU."],
    ["1 PET", "5:7", "CASTING ALL YOUR CARE UPON HIM; FOR HE CARETH FOR YOU."],
    ["1 JOHN", "1:9", "IF WE CONFESS OUR SINS, HE IS FAITHFUL AND JUST TO FORGIVE US OUR SINS"],
    ["1 JOHN", "4:8", "HE THAT LOVETH NOT KNOWETH NOT GOD; FOR GOD IS LOVE."],
    ["1 JOHN", "4:19", "WE LOVE HIM, BECAUSE HE FIRST LOVED US."],
    ["REV", "21:4", "AND GOD SHALL WIPE AWAY ALL TEARS FROM THEIR EYES; AND THERE SHALL BE NO MORE DEATH"],
    ["REV", "21:5", "BEHOLD, I MAKE ALL THINGS NEW."],
]

DEFAULT_ACCENT = "#F2C14E"     # warm gold
VERSE_COLOR = "#FFF3DA"        # candle-light white, softer than pure white
REF_COLOR = "#E9E1CF"

# Layout (192 wide; content stays inside the x 6..185 safe zone).
COL_X0 = 6                     # reference column: x 6..39
COL_W = 34
COL_CX = COL_X0 + COL_W // 2   # 23
DIV_X = 43                     # the divider
TEXT_X0 = 48                   # verse area: x 48..183
TEXT_W = 136

# One typeface family on every day, biggest first: [font, glyph height, line pitch,
# max lines]. Every pitch keeps at least a 1 px gap between rows.
LADDER = [
    ["5x7", 7, 9, 3],
    ["5x7", 7, 8, 4],          # 7 px glyphs on an 8 px pitch: four rows, still 1 px apart
    ["4x7", 7, 8, 4],          # same width as 4x5 but taller, so it reads from across a room
    ["4x5", 5, 7, 4],
]

# The fonts have no semicolon glyph: the verse is drawn with a comma there, and a
# dot is added above it, at these [dx, dy] offsets from the glyph's origin.
SEMI_DOT = {
    "5x7": [[2, 2]],
    "4x7": [[1, 3]],
    "4x5": [[1, 1]],
}

def hex_rgb(s):
    s = (s or "").strip().lstrip("#")
    if len(s) != 6:
        return None
    for ch in s.lower().elems():
        if ch not in "0123456789abcdef":
            return None
    return [int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16)]

def to_hex(rgb):
    out = "#"
    for v in rgb:
        v = max(0, min(255, int(v)))
        out += "0123456789ABCDEF"[v // 16] + "0123456789ABCDEF"[v % 16]
    return out

def mix(rgb, target, t):
    # t = 0 keeps rgb, t = 1 gives target.
    return [rgb[i] + (target[i] - rgb[i]) * t for i in range(3)]

def shade(rgb, t):
    return to_hex(mix(rgb, [0, 0, 0], t))

def tint(rgb, t):
    return to_hex(mix(rgb, [255, 255, 255], t))

def draw_cross(c, cx, accent):
    # A Latin cross, 11 wide and 15 tall, lit from the upper left, with a soft
    # halo and eight short rays of light around it.
    base = to_hex(accent)
    light = tint(accent, 0.55)
    dark = shade(accent, 0.35)
    halo = shade(accent, 0.82)
    ray = shade(accent, 0.6)
    ray_far = shade(accent, 0.78)

    top, bottom = 2, 16          # vertical beam, 3 px wide
    arm_y0, arm_y1 = 6, 8        # crossbeam, 3 px tall
    cy = 7                       # where the beams meet

    # Rays: 4 straight, 4 diagonal, fading outward. They start clear of the halo.
    for d in [[1, 0], [-1, 0], [0, -1]]:
        for k in range(8, 11):
            x, y = cx + d[0] * k, cy + d[1] * k
            if y >= 0:
                c.pixel(x, y, ray if k < 10 else ray_far)
    for d in [[1, 1], [-1, 1], [1, -1], [-1, -1]]:
        for k in range(5, 8):
            x, y = cx + d[0] * k, cy + d[1] * k
            if y >= 0:
                c.pixel(x, y, ray if k < 7 else ray_far)

    # Halo: a 1 px glow just outside the cross outline.
    c.rect(cx - 2, top - 1, cx + 2, bottom + 1, fill = halo)
    c.rect(cx - 6, arm_y0 - 1, cx + 6, arm_y1 + 1, fill = halo)

    # The cross itself.
    c.rect(cx - 1, top, cx + 1, bottom, fill = base)
    c.rect(cx - 5, arm_y0, cx + 5, arm_y1, fill = base)

    # Light on the top and left faces, shadow on the right and bottom.
    c.line(cx - 1, top, cx - 1, bottom, light)
    c.line(cx - 5, arm_y0, cx + 5, arm_y0, light)
    c.line(cx + 1, arm_y1 + 1, cx + 1, bottom, dark)
    c.line(cx + 2, arm_y1, cx + 5, arm_y1, dark)
    c.pixel(cx + 1, top, base)

def draw_divider(c, accent):
    line = shade(accent, 0.7)
    for y in range(3, 29):
        c.pixel(DIV_X, y, line)
    # A small diamond at the middle.
    mid = 15
    c.rect(DIV_X - 1, mid - 1, DIV_X + 1, mid + 1, fill = "#000000")
    c.pixel(DIV_X, mid - 1, to_hex(accent))
    c.pixel(DIV_X - 1, mid, to_hex(accent))
    c.pixel(DIV_X + 1, mid, to_hex(accent))
    c.pixel(DIV_X, mid + 1, to_hex(accent))
    c.pixel(DIV_X, mid, tint(accent, 0.6))

def wrap(c, text, font, maxw):
    lines = []
    cur = ""
    for w in text.split(" "):
        trial = cur + " " + w if cur else w
        if c.text_width(trial.replace(";", ","), font) <= maxw:
            cur = trial
        else:
            if cur:
                lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines

def layout(c, text):
    # The biggest rung whose wrapped lines fit; the last rung is the fallback.
    for rung in LADDER:
        lines = wrap(c, text, rung[0], TEXT_W)
        if len(lines) <= rung[3]:
            return rung, lines
    rung = LADDER[len(LADDER) - 1]
    lines = wrap(c, text, rung[0], TEXT_W)[0:rung[3]]
    return rung, lines

def draw_line(c, s, cx, y, font, color):
    drawn = s.replace(";", ",")
    w = c.text_width(drawn, font)
    x0 = max(TEXT_X0, cx - w // 2)
    c.text(drawn, x0, y, font = font, color = color)

    # Add the dot of each semicolon above its comma.
    if ";" in s:
        dot = SEMI_DOT[font]
        for i in range(len(s)):
            if s[i] == ";":
                gx = x0 + (c.text_width(drawn[0:i], font) + 1 if i > 0 else 0)
                for d in dot:
                    c.pixel(gx + d[0], y + d[1], color)

def verse(c, ctx):
    accent = hex_rgb(ctx.inputs.get("color", DEFAULT_ACCENT)) or hex_rgb(DEFAULT_ACCENT)

    # One verse per day. The prime stride jumps around the list instead of
    # walking it in order, while still reaching every entry.
    idx = (ctx.now.yday * 7919 + ctx.now.year) % len(VERSES)
    book, cv, text = VERSES[idx][0], VERSES[idx][1], VERSES[idx][2]

    c.fill("#000000")

    draw_cross(c, COL_CX, accent)
    c.text(book, COL_CX, 20, font = "4x5", color = to_hex(accent), align = "center")
    c.text(cv, COL_CX, 26, font = "4x5", color = REF_COLOR, align = "center")
    draw_divider(c, accent)

    rung, lines = layout(c, text)
    font, gh, pitch = rung[0], rung[1], rung[2]
    block = (len(lines) - 1) * pitch + gh
    y = (c.height - block) // 2
    cx = TEXT_X0 + TEXT_W // 2
    for s in lines:
        draw_line(c, s, cx, y, font, VERSE_COLOR)
        y += pitch
