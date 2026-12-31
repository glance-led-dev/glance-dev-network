BASE_API_URL = "https://ourmanna.com"
FALLBACK_VERSE = "BE STILL, AND KNOW THAT I AM GOD."
FALLBACK_REF = "PSALM 46:10"

def fetch_verse(use_random):
    order = "random" if use_random else "daily"
    resp = http.get(BASE_API_URL + order)
    if resp["status_code"] != 200 or resp.get("json") == None:
        return FALLBACK_VERSE, FALLBACK_REF

    details = resp["json"].get("verse", {}).get("details", {})
    text = details.get("text", "").strip().upper()
    ref = details.get("reference", "").strip().upper()

    if text == "" or ref == "":
        return FALLBACK_VERSE, FALLBACK_REF

    return text, ref

def wrap_lines(c, text, max_width, font, max_lines):
    words = text.split(" ")
    lines = []
    current = ""
    truncated = False

    for word in words:
        if word == "":
            continue
        candidate = word if current == "" else current + " " + word
        if c.text_width(candidate, font=font) <= max_width:
            current = candidate
        else:
            if current != "":
                lines.append(current)
            if len(lines) == max_lines:
                truncated = True
                current = ""
                break
            current = word

    if current != "":
        if len(lines) < max_lines:
            lines.append(current)
        else:
            truncated = True

    if truncated and len(lines) == max_lines:
        last = lines[max_lines - 1]
        for _ in range(len(last)):
            if c.text_width(last + "...", font=font) <= max_width:
                lines[max_lines - 1] = last + "..."
                break
            last = last[:-1]

    return lines, truncated

def pick_layout(c, text, max_width):
    tiers = [
        ("5x7", 2, 12, 9),
        ("4x6", 3, 11, 7),
        ("3x5", 3, 11, 7),
    ]

    for font, max_lines, start_y, step in tiers:
        lines, truncated = wrap_lines(c, text, max_width, font, max_lines)
        if not truncated:
            return lines, font, start_y, step

    lines, _ = wrap_lines(c, text, max_width, "3x5", 3)
    return lines, "3x5", 11, 7

def draw_cross_icon(c, x, y, color):
    c.line(x + 2, y, x + 2, y + 6, color)
    c.line(x, y + 2, x + 4, y + 2, color)

def main(c, ctx):
    c.fill("black")

    ref_color = ctx.inputs.get("refcolor", "amber")
    text_color = ctx.inputs.get("textcolor", "white")
    divider_color = ctx.inputs.get("dividercolor", "#222222")
    use_random = ctx.inputs.get("randomverse", False)

    verse_text, verse_ref = fetch_verse(use_random)

    draw_cross_icon(c, 2, 1, ref_color)
    c.text(verse_ref, 10, 1, font="5x7", color=ref_color)
    c.line(0, 9, c.width - 1, 9, divider_color)

    lines, font, y, step = pick_layout(c, verse_text, c.width - 4)
    for line in lines:
        c.text(line, 2, y, font=font, color=text_color)
        y += step
