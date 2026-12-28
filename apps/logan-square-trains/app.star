
API_URL = "https://lapi.transitchicago.com/api/1.0/ttarrivals.aspx"



def days_from_civil(y, m, d):
    yy = y - 1 if m <= 2 else y
    era = yy // 400
    yoe = yy - era * 400
    mm = m + (-3 if m > 2 else 9)
    doy = (153 * mm + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


def draw_direction(c, ctx, direction, heading):
    c.clear()

    key = ctx.inputs.get("apikey", "")

    if not key:
        c.text("LOGAN SQ", 1, 1, font="4x5", color="amber")
        c.text_center("ADD CTA KEY", 10, font="5x7", color="white")
        c.text_center("IN APP SETTINGS", 21, font="4x5", color="gray")
        return

    response = http.get(
        API_URL,
        params={
            "key": key,
            "mapid": "41020",
            "rt": "Blue",
            "max": "12",
            "outputType": "JSON"
        },
        ttl_seconds=120
    )

    if response["status_code"] != 200 or response["json"] == None:
        c.text("LOGAN SQ", 1, 1, font="4x5", color="amber")
        c.text_center("CTA API ERROR", 12, font="5x7", color="red")
        return

    data = response["json"]
    station = data.get("ctatt", {})

    if str(station.get("errCd", "0")) != "0":
        c.text_center("CTA ERROR", 12, font="5x7", color="red")
        return

    arrivals = station.get("eta", [])

    trains = [
        train for train in arrivals
        if str(train.get("rt", "")) == "Blue"
        and str(train.get("trDr", "")) == direction
    ]

    c.text("LOGAN SQ", 1, 0, font="4x5", color="amber")
    c.text(heading, 1, 6, font="4x5", color="cyan")

    if not trains:
        c.text_center("NO PREDICTIONS", 17, font="4x5", color="gray")
        return

    
    
    for i in range(3):
      if i < len(trains):
        train = trains[i]

        
        parts = str(train.get("arrT", "")).split("T")

        arrival = "--M"

        if len(parts) > 1:
         date_parts = parts[0].split("-")
         time_parts = parts[1].split(":")

         if len(date_parts) == 3 and len(time_parts) >= 2:
           arrival_unix = (
            days_from_civil(
                int(date_parts[0]),
                int(date_parts[1]),
                int(date_parts[2])
            ) * 86400
            + int(time_parts[0]) * 3600
            + int(time_parts[1]) * 60
            + (int(time_parts[2]) if len(time_parts) > 2 else 0)
        )

        # Chicago winter time: UTC-6
        chicago_now = ctx.now.unix - 6 * 3600

        remaining = arrival_unix - chicago_now
        minutes = max(0, (remaining + 59) // 60)

        arrival = str(minutes) + "M"


        status = ""
        color = "white"

        if str(train.get("isDly", "0")) == "1":
            status = "DLY"
            color = "red"
        elif str(train.get("isApp", "0")) == "1":
            status = "DUE"
            color = "green"
        elif str(train.get("isSch", "0")) == "1":
            status = "SCH"
            color = "gray"

        y = 12 + i * 7

        if i == 0:
          c.rect(0, y-1 , 40, 17, "#1677E8")

          # Centre text inside CTA blue box
          c.text(arrival, 2, y-1 , font="5x7", color="white")

          if status == "DLY":
            c.text(status, 45, y + 1, font="4x5", color="red")
          elif status:
            c.text(status, 45, y + 1, font="4x5", color="white")
        else:
            c.text(arrival, 1, y -1, font="5x7", color=color)
            if status:
              c.text(status, 45, y + 1, font="4x5", color=color)




def ohare(c, ctx):
    draw_direction(c, ctx, "1", "TO O'HARE")


def forest(c, ctx):
    draw_direction(c, ctx, "5", "TO FOREST PARK")
