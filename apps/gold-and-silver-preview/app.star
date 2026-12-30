URL = "https://alyawmgold.com/api/v1/spot/latest?country=USD"

def money(value):
    n = int(value * 100 + 0.5)
    return "$" + str(n // 100) + "." + fmt.pad(n % 100, 2)

def draw_metal(c, metal, title, accent):
    c.clear()
    resp = http.get(URL, ttl_seconds=120)
    data = resp["json"]
    if resp["status_code"] != 200 or data == None:
        c.text(title + "  NO DATA", 8, 11, font="6x8", color="red")
        return
    item = data.get("metals", {}).get(metal)
    if item == None:
        c.text(title + "  NO DATA", 8, 11, font="6x8", color="red")
        return
    oz = item["units"]["troyOunce"]
    gram = item["units"]["gram"]
    status = "STALE" if item["isQuoteStale"] else "GLOBAL REF"
    hi = "#FFE494" if metal == "gold" else "#E5F3FF"
    shadow = "#805209" if metal == "gold" else "#52697A"
    c.rect(10, 21, 23, 28, fill=shadow)
    c.rect(24, 21, 37, 28, fill=shadow)
    c.rect(17, 12, 30, 19, fill=shadow)
    c.rect(11, 21, 22, 25, fill=accent)
    c.rect(25, 21, 36, 25, fill=accent)
    c.rect(18, 12, 29, 16, fill=accent)
    c.line(11, 21, 22, 21, hi)
    c.line(25, 21, 36, 21, hi)
    c.line(18, 12, 29, 12, hi)
    c.line(12, 24, 21, 24, hi)
    c.line(26, 24, 35, 24, hi)
    c.line(19, 15, 28, 15, hi)
    c.text(title + " USD/OZ", 41, 2, font="5x7", color=accent)
    c.text(money(oz), 41, 10, font="7x14", color="white")
    c.text(status, 41, 27, font="4x5", color=accent)
    c.text(item["quoteRecordedAtUtc"][11:16] + "Z", 94, 27, font="4x5", color="gray")
    c.text("G " + money(gram), 125, 2, font="5x7", color="white")
    c.text("DWT " + money(oz / 20.0), 125, 12, font="5x7", color="white")
    c.text("OPEN --", 125, 22, font="5x7", color="gray")

def main(c, ctx):
    draw_metal(c, "gold", "GOLD", "#E8B94A")

def silver(c, ctx):
    draw_metal(c, "silver", "SILVER", "#A9D0E4")