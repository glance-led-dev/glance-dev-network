# Happy New Year — Festive LED Display
#
# Pixel-art fireworks, twinkling confetti, and bold celebratory year lettering.
# Adapts cleanly between classic 64x32 Glance LED panels and wide 128+/192x32
# Glance SCROLL panels (respecting the scroll safe zone).

THEMES = {
    "Gold & Midnight": {
        "bg": "#000000",
        "sky": "#050A18",
        "greeting": "#FFF3C4",
        "year": "#FFD700",
        "fw1_core": "#FFFFFF",
        "fw1_mid": "#FFD700",
        "fw1_tip": "#FF8C00",
        "fw2_core": "#FFFFFF",
        "fw2_mid": "#00E5FF",
        "fw2_tip": "#3B82F6",
        "fw3_core": "#FFFFFF",
        "fw3_mid": "#FF4FA3",
        "fw3_tip": "#A855F7",
        "confetti": ["#FFD700", "#00E5FF", "#FF4FA3", "#FFF3C4"],
    },
    "Neon Party": {
        "bg": "#000000",
        "sky": "#080314",
        "greeting": "#00F5FF",
        "year": "#FFE600",
        "fw1_core": "#FFFFFF",
        "fw1_mid": "#FF2E93",
        "fw1_tip": "#A855F7",
        "fw2_core": "#FFFFFF",
        "fw2_mid": "#00FF88",
        "fw2_tip": "#00D4FF",
        "fw3_core": "#FFFFFF",
        "fw3_mid": "#FFE600",
        "fw3_tip": "#FF6B00",
        "confetti": ["#FF2E93", "#00FF88", "#00F5FF", "#FFE600"],
    },
    "Classic Red & Gold": {
        "bg": "#000000",
        "sky": "#120408",
        "greeting": "#FFFFFF",
        "year": "#FFD700",
        "fw1_core": "#FFFFFF",
        "fw1_mid": "#FF3B30",
        "fw1_tip": "#FF8C00",
        "fw2_core": "#FFFFFF",
        "fw2_mid": "#FFD700",
        "fw2_tip": "#FFAA00",
        "fw3_core": "#FFFFFF",
        "fw3_mid": "#FF5E7E",
        "fw3_tip": "#FF3B30",
        "confetti": ["#FF3B30", "#FFD700", "#FFFFFF", "#FF8C00"],
    },
}

DEFAULT_THEME = "Gold & Midnight"

# 9x9 crisp firework burst sprite (3-ring gradient: core 'c', mid 'm', tip 't')
FIREWORK_9 = [
    "t...t...t",
    ".m..m..m.",
    "..m.m.m..",
    "...mcm...",
    "tmmcccmmt",
    "...mcm...",
    "..m.m.m..",
    ".m..m..m.",
    "t...t...t",
]

# 9x9 alternate twinkle phase (expanded outer sparks)
FIREWORK_9_ALT = [
    ".t..t..t.",
    "t..m.m..t",
    "..m...m..",
    ".m..c..m.",
    "t..ccc..t",
    ".m..c..m.",
    "..m...m..",
    "t..m.m..t",
    ".t..t..t.",
]

# 7x7 medium starburst sprite
FIREWORK_7 = [
    "t..t..t",
    ".m.m.m.",
    "..mcm..",
    "tmcccmt",
    "..mcm..",
    ".m.m.m.",
    "t..t..t",
]

# 15x15 large firework burst for wide SCROLL displays
FIREWORK_15 = [
    ".......t.......",
    "..t....m....t..",
    "...m...m...m...",
    "....m..m..m....",
    ".....m.m.m.....",
    "..t...mcm...t..",
    "...mm.ccc.mm...",
    "tmmmmcccccmmmmt",
    "...mm.ccc.mm...",
    "..t...mcm...t..",
    ".....m.m.m.....",
    "....m..m..m....",
    "...m...m...m...",
    "..t....m....t..",
    ".......t.......",
]

# 5x5 sparkle star
SPARKLE_5 = [
    "..t..",
    "..m..",
    "tmcmt",
    "..m..",
    "..t..",
]


def _civil_year(unix_ts):
    """Return Gregorian year from Unix timestamp (Hinnant algorithm)."""
    z = (unix_ts // 86400) + 719468
    era = (z if z >= 0 else z - 146096) // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    m = mp + 3 if mp < 10 else mp - 9
    return yoe + era * 400 + (1 if m <= 2 else 0)


def _fw_legend(core, mid, tip):
    return {"c": core, "m": mid, "t": tip}


def _fit_clip(c, text, fonts, max_w):
    """Pick the largest font in `fonts` that fits `max_w`, clipping if needed."""
    s = text.strip().upper()
    for f in fonts:
        if c.text_width(s, font=f) <= max_w:
            return (s, f)
    f = fonts[-1]
    for _ in range(len(s)):
        if len(s) <= 1 or c.text_width(s, font=f) <= max_w:
            break
        s = s[:-1]
    return (s.strip(), f)


def _split_greeting(greeting):
    """Split a greeting into two balanced uppercase lines for 64px panels."""
    words = [w for w in greeting.strip().upper().split(" ") if w]
    if not words:
        return ("HAPPY", "NEW YEAR")
    if len(words) == 1:
        return ("", words[0])
    if len(words) == 2:
        return (words[0], words[1])
    # For "HAPPY NEW YEAR" -> ("HAPPY", "NEW YEAR")
    if len(words) == 3 and words[0] == "HAPPY":
        return (words[0], words[1] + " " + words[2])
    mid = len(words) // 2
    return (" ".join(words[:mid]), " ".join(words[mid:]))


def _draw_sky_band(c, sky_color):
    """Subtle dark night-sky top band that preserves high LED contrast."""
    c.rect(0, 0, c.width - 1, 13, fill=sky_color)


def _draw_narrow(c, year_text, greeting, pal, phase):
    """64x32 classic Glance LED layout."""
    _draw_sky_band(c, pal["sky"])

    # Firework palettes rotate gently each minute
    fw_sets = [
        _fw_legend(pal["fw1_core"], pal["fw1_mid"], pal["fw1_tip"]),
        _fw_legend(pal["fw2_core"], pal["fw2_mid"], pal["fw2_tip"]),
        _fw_legend(pal["fw3_core"], pal["fw3_mid"], pal["fw3_tip"]),
    ]
    fw_tl = fw_sets[phase % 3]
    fw_tr = fw_sets[(phase + 1) % 3]
    fw_bl = fw_sets[(phase + 2) % 3]
    fw_br = fw_sets[phase % 3]

    # Top-left & top-right 7x7 starbursts (x 1..7 and x 56..62, y 1..7)
    c.sprite(FIREWORK_7, 1, 1, legend=fw_tl)
    c.sprite(FIREWORK_7, c.width - 8, 1, legend=fw_tr)

    # Bottom-left & bottom-right 9x9 fireworks (x 1..9 and x 54..62, y 19..27)
    sprite_l = FIREWORK_9 if phase % 2 == 0 else FIREWORK_9_ALT
    sprite_r = FIREWORK_9_ALT if phase % 2 == 0 else FIREWORK_9
    c.sprite(sprite_l, 1, 19, legend=fw_bl)
    c.sprite(sprite_r, c.width - 10, 19, legend=fw_br)

    # Stacked top greeting (safe between x 11..52 = 42px)
    line1, line2 = _split_greeting(greeting)
    if line1:
        t1, f1 = _fit_clip(c, line1, ["4x5"], 42)
        c.text_center(t1, 2, font=f1, color=pal["greeting"])
        t2, f2 = _fit_clip(c, line2, ["4x5"], 44)
        c.text_center(t2, 9, font=f2, color=pal["greeting"])
    else:
        t2, f2 = _fit_clip(c, line2, ["5x7", "4x5"], 44)
        c.text_center(t2, 5, font=f2, color=pal["greeting"])

    # Hero year centered between bottom fireworks (x 12..51 = 40px)
    yt, yf = _fit_clip(c, year_text, ["9x12_bold", "7x12", "6x8", "5x7"], 40)
    y_hero = 16 if yf in ("9x12_bold", "7x12") else 18
    c.text_center(yt, y_hero, font=yf, color=pal["year"])

    # Scattered confetti pixels along bottom (y 30-31) & mid flanks (no text collision)
    conf = pal["confetti"]
    confetti_pts = [
        (3, 13), (7, 15), (56, 15), (60, 13),
        (5, 30), (14, 30), (22, 31), (31, 30), (40, 31), (49, 30), (58, 30),
    ]
    for i, pt in enumerate(confetti_pts):
        col = conf[(i + phase) % len(conf)]
        c.pixel(pt[0], pt[1], col)


def _draw_wide(c, year_text, greeting, pal, phase):
    """128+/192x32 Glance SCROLL layout with safe-zone padding."""
    _draw_sky_band(c, pal["sky"])

    pad = 10
    fw_sets = [
        _fw_legend(pal["fw1_core"], pal["fw1_mid"], pal["fw1_tip"]),
        _fw_legend(pal["fw2_core"], pal["fw2_mid"], pal["fw2_tip"]),
        _fw_legend(pal["fw3_core"], pal["fw3_mid"], pal["fw3_tip"]),
    ]

    # Left firework cluster (inside safe zone x >= 10)
    c.sprite(FIREWORK_15, pad + 2, 3, legend=fw_sets[phase % 3])
    c.sprite(FIREWORK_9, pad + 20, 18, legend=fw_sets[(phase + 1) % 3])
    c.sprite(SPARKLE_5, pad + 32, 5, legend=fw_sets[(phase + 2) % 3])

    # Right firework cluster (inside safe zone x <= width - 10)
    rx = c.width - pad
    c.sprite(FIREWORK_15, rx - 17, 3, legend=fw_sets[(phase + 1) % 3])
    c.sprite(FIREWORK_9, rx - 29, 18, legend=fw_sets[(phase + 2) % 3])
    c.sprite(SPARKLE_5, rx - 37, 5, legend=fw_sets[phase % 3])

    # Center text column bounded cleanly between firework clusters
    center_max_w = max(44, c.width - 2 * (pad + 40))

    gt, gf = _fit_clip(c, greeting, ["6x8", "5x7", "4x5"], center_max_w)
    c.text_center(gt, 2, font=gf, color=pal["greeting"])

    yt, yf = _fit_clip(c, year_text, ["10x16_bold", "9x12_bold", "7x12", "6x8"], center_max_w)
    y_hero = 12 if yf == "10x16_bold" else 15
    c.text_center(yt, y_hero, font=yf, color=pal["year"])

    # Festive confetti along the bottom within the safe zone
    conf = pal["confetti"]
    step = 12
    idx = 0
    for x in range(pad + 6, c.width - pad - 5, step):
        yy = 30 if idx % 2 == 0 else 31
        c.pixel(x, yy, conf[(idx + phase) % len(conf)])
        idx += 1


def main(c, ctx):
    c.fill("black")

    theme_name = str(ctx.inputs.get("theme", DEFAULT_THEME)).strip()
    pal = THEMES[theme_name] if theme_name in THEMES else THEMES[DEFAULT_THEME]

    raw_year = str(ctx.inputs.get("year", "")).strip()
    if raw_year:
        year_text = raw_year.upper()
    else:
        year_text = str(_civil_year(ctx.now.unix))

    greeting = str(ctx.inputs.get("greeting", "HAPPY NEW YEAR")).strip()
    if not greeting:
        greeting = "HAPPY NEW YEAR"

    phase = (ctx.now.unix // 60) % 3

    if c.width >= 128:
        _draw_wide(c, year_text, greeting, pal, phase)
    else:
        _draw_narrow(c, year_text, greeting, pal, phase)
