RED = "#FF0000"
MAIZE = "#FFCB05"

# November 30, 2024, 3:30 PM EST
# November 30, 2024, 20:30 UTC
START = 1732998600

def pad(n):
    if n < 10:
        return "0" + str(n)
    return str(n)

def logo(c):
    c.rect(2, 9, 7, 11, fill=MAIZE)
    c.rect(17, 9, 22, 11, fill=MAIZE)
    c.rect(4, 11, 7, 21, fill=MAIZE)
    c.rect(17, 11, 20, 21, fill=MAIZE)
    c.rect(2, 21, 9, 23, fill=MAIZE)
    c.rect(15, 21, 22, 23, fill=MAIZE)

    for i in range(3):
        c.line(7, 9 + i, 12, 15 + i, MAIZE)
        c.line(17, 9 + i, 12, 15 + i, MAIZE)

    for i in range(-1, 2):
        c.line(2, 9 + i, 22, 23 + i, RED)
        c.line(22, 9 + i, 2, 23 + i, RED)

def main(c, ctx):
    elapsed = max(0, int(ctx.now.unix) - START)

    days = elapsed // 86400
    hours = (elapsed % 86400) // 3600
    minutes = (elapsed % 3600) // 60
    seconds = elapsed % 60

    c.fill("black")

    c.text_center("DAYS SINCE", 0, font="5x7", color=RED)

    logo(c)

    c.text(str(days) + " D", 44, 9, font="6x8", color=RED, align="center")

    detail = pad(hours) + ":" + pad(minutes) + ":" + pad(seconds)

    c.text(detail, 44, 20, font="4x5", color=RED, align="center")

    c.text_center("BEAT OHIO STATE", 27, font="4x5", color=RED)
