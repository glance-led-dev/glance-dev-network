# BARTENDER RECIPIES: a new Glance app. Edit me!

def main(c, ctx):
    c.fill("black")
    c.text_center("BARTENDER RECIPIES", 2, font="9x12_bold", color="green")
    msg = ctx.inputs.get("setting1", "")
    if msg:
        c.text_center(str(msg).upper(), 16, font="5x7", color="white")


def old_fashioned(c, ctx):
    c.fill("black")
    c.text_center("OLD FASHIONED", 2, font="6x8", color="green")
    c.text_wrapped("2 OZ WHISKEY, 0.5 OZ SIMPLE SYRUP, 3 DASHES OF BITTERS, STRAIN OVER ICE, ORANGE PEEL", 1, 15, 192, font="4x7", color="white")   # text, x, y, width, font, color

def manhattan(c, ctx):
    c.fill("black")
    c.text_center("MANHATTAN", 2, font="6x8", color="green")
    c.text_wrapped("2 OZ WHISKEY, 1 OZ VERMOUTH, 3 DASHES OF BITTERS, STRAIN OVER ICE, ORANGE PEEL", 1, 15, 192, font="4x7", color="white")   # text, x, y, width, font, color

def negroni(c, ctx):
    c.fill("black")
    c.text_center("NEGRONI", 2, font="6x8", color="green")
    c.text_wrapped("2 OZ GIN, 1 OZ COMPARI, 1 OZ VERMOUTH, STIR WITH ICE, STRAIN, ORANGE PEEL", 1, 15, 192, font="4x7", color="white")   # text, x, y, width, font, color


def margarita(c, ctx):
    c.fill("black")
    c.text_center("MARGARITA", 2, font="6x8", color="green")
    c.text_wrapped("2 OZ TEQUILA, 1 OZ LIME JUICE, 0.5 OZ TRIPLE SEC, 0.5 OZ SIMPLE SYRUP, SHAKE AND STRAIN", 1, 15, 192, font="4x7", color="white")   # text, x, y, width, font, color


def daiquri(c, ctx):
    c.fill("black")
    c.text_center("DAIQURI", 2, font="6x8", color="green")
    c.text_wrapped("2 OZ LIGHT/WHITE RUM, 1 OZ FRESH LIME JUICE, 0.5 OZ SIMPLE SYRUP, SHAKE AND STRAIN", 1, 15, 192, font="4x7", color="white")   # text, x, y, width, font, color


def whiskey_sour(c, ctx):
    c.fill("black")
    c.text_center("WHISKEY SOUR", 2, font="6x8", color="green")
    c.text_wrapped("2 OZ BOURBON, 1 OZ LEMON JUICE, 0.5 OZ SIMPLE SYRUP, (OPT. EGG WHITE), SHAKE AND STRAIN", 1, 15, 192, font="4x7", color="white")   # text, x, y, width, font, color
