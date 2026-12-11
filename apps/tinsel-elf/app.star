def tangled(c, ctx):
    c.image("Elf-on-the-shelf.png", 0, 0) 
def stuck(c, ctx):
    c.fill("black")

    # Holly corners
    c.rect(1, 1, 3, 3, fill="green")
    c.rect(60, 1, 62, 3, fill="green")
    c.rect(1, 28, 3, 30, fill="green")
    c.rect(60, 28, 62, 30, fill="green")

    c.pixel(2, 2, "red")
    c.pixel(61, 2, "red")
    c.pixel(2, 29, "red")
    c.pixel(61, 29, "red")

    c.text(
        "IM A".upper(),
        32,
        2,
        font="6x8",
        color="white",
        align="center"
    )

    c.text(
        "LITTLE STUCK".upper(),
        32,
        13,
        font="4x5",
        color="red",
        align="center"
    )

    c.text(
        "RIGHT NOW".upper(),
        32,
        20,
        font="4x5",
        color="white",
        align="center"
    )

    c.text(
        "-----------".upper(),
        32,
        26,
        font="4x5",
        color="green",
        align="center"
    )
def back(c, ctx):
    c.fill("black")

    # Holly corners
    c.rect(1, 28, 3, 30, fill="green")
    c.rect(60, 28, 62, 30, fill="green")

    c.pixel(2, 29, "red")
    c.pixel(61, 29, "red")

    c.text(
        "BUT I WILL".upper(),
        32,
        2,
        font="6x8",
        color="white",
        align="center"
    )

    c.text(
        "FIND MY".upper(),
        32,
        13,
        font="4x5",
        color="red",
        align="center"
    )

    c.text(
        "WAY OUT".upper(),
        32,
        20,
        font="4x5",
        color="white",
        align="center"
    )

    c.text(
        "TOMORROW".upper(),
        32,
        26,
        font="4x5",
        color="green",
        align="center"
    )

def kids(c, ctx):
    c.fill("black")

    # Holly corners
    c.rect(1, 1, 3, 3, fill="green")
    c.rect(60, 1, 62, 3, fill="green")
    c.rect(1, 28, 3, 30, fill="green")
    c.rect(60, 28, 62, 30, fill="green")

    c.pixel(2, 2, "red")
    c.pixel(61, 2, "red")
    c.pixel(2, 29, "red")
    c.pixel(61, 29, "red")

    c.text(
        "HELLO!".upper(),
        32,
        2,
        font="6x8",
        color="white",
        align="center"
    )

    c.text(
        "LIAM".upper(),
        32,
        13,
        font="4x5",
        color="red",
        align="center"
    )

    c.text(
        "ISLA".upper(),
        32,
        20,
        font="4x5",
        color="white",
        align="center"
    )

    c.text(
        "& RAE".upper(),
        32,
        26,
        font="4x5",
        color="green",
        align="center"
    )
  

def merry(c, ctx):
    c.fill("black")

    # Holly corners
    c.rect(1, 1, 3, 3, fill="green")
    c.rect(60, 1, 62, 3, fill="green")
    c.rect(1, 28, 3, 30, fill="green")
    c.rect(60, 28, 62, 30, fill="green")

    c.pixel(2, 2, "red")
    c.pixel(61, 2, "red")
    c.pixel(2, 29, "red")
    c.pixel(61, 29, "red")

    c.text(
        "MERRY".upper(),
        32,
        2,
        font="6x8",
        color="white",
        align="center"
    )

    c.text(
        "CHRISTMAS".upper(),
        32,
        11,
        font="5x7",
        color="red",
        align="center"
    )

    c.text(
        "LOVE".upper(),
        32,
        20,
        font="4x5",
        color="white",
        align="center"
    )

    c.text(
        "TINSEL".upper(),
        32,
        26,
        font="4x5",
        color="green",
        align="center"
    )