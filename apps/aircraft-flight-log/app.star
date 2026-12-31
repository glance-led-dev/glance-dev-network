# Aircraft Flight Log — 8-page Glance Scroll flight log (1,536x32 total ribbon)
# Page 1: header (tail number, total flights & distance, top-down King Air sprite, chevrons)
# Pages 2-8: leg1..leg7 (taxiway sign, date, split-flap codes, distance/time, zoomed US state map)

SKY = "#00D2FF"
GREEN = "#00FF5A"
AMBER = "#FFAA00"
SIGN = "#FFC800"
GOLD = "#FFD440"
HINGE = "black"
ICE = "#96C8EB"
SLATE = "#788CAA"
WHITE = "#FFFFFF"
DEMO_AMBER = "#FFBE00"
MAP_BG = "#061018"
MAP_BORDER = "#1C3240"
STATE_DIM = "#225458"
STATE_HI = "#46A5A0"

MAP_X0 = 126
MAP_Y0 = 1
MAP_W = 56
MAP_H = 30

MONTHS = ["", "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
TYPES = {
    "BE9T": "KING AIR F90",
    "BE20": "KING AIR 200",
    "B350": "KING AIR 350",
    "PC12": "PILATUS PC12",
    "SR22": "CIRRUS SR22",
    "C172": "CESSNA 172",
    "C56X": "CITATION XLS",
    "GLF5": "GULFSTREAM V",
}

PLANE = [
    "......WW.....",
    "......WWWP...",
    "W.....WW.....",
    "WWWWWWWWWWWWW",
    "W.....WW.....",
    "......WWWP...",
    "......WW.....",
]

KING_AIR_TOP = [
    "................ww..................",
    "................www.................",
    "...............dwwww................",
    "...............dwwww................",
    "...............dwwwww...............",
    "...............dwwwww...............",
    "...............dwwwwww......p.......",
    ".............ddnnnnnnnnnnn..p.......",
    "............dnnnnnnnnnnnnnnnPn......",
    ".dw..........ddnnnnnnnnnnn..p.......",
    ".dww...........dwwwwwww.....p.......",
    ".dwww..........dwwwwwwww............",
    "..dwww...ddddddddddddddddddddddd....",
    "..dwwddffffffffffffffffffffffkkfff..",
    "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbkkfffff",
]
KING_AIR_LEGEND = {
    "w": "#B9C8DC",
    "d": "#556987",
    "n": "#E1E8F0",
    "f": "#FFFFFF",
    "b": "#006EEB",
    "k": "#002D50",
    "p": "#005F87",
    "P": "#00C8FF",
}

# Built-in major US & regional airports so most legs need zero extra /airports calls
AIRPORTS = {
    "KSJC": {"lat": 37.363, "lon": -121.929, "state": "CA"},
    "KLGB": {"lat": 33.818, "lon": -118.152, "state": "CA"},
    "KLAX": {"lat": 33.943, "lon": -118.408, "state": "CA"},
    "KSFO": {"lat": 37.619, "lon": -122.375, "state": "CA"},
    "KOAK": {"lat": 37.721, "lon": -122.221, "state": "CA"},
    "KSAN": {"lat": 32.734, "lon": -117.190, "state": "CA"},
    "KSMF": {"lat": 38.695, "lon": -121.591, "state": "CA"},
    "KSNA": {"lat": 33.676, "lon": -117.868, "state": "CA"},
    "KVNY": {"lat": 34.210, "lon": -118.490, "state": "CA"},
    "KMRY": {"lat": 36.587, "lon": -121.843, "state": "CA"},
    "KTRK": {"lat": 39.320, "lon": -120.140, "state": "CA"},
    "KPSP": {"lat": 33.830, "lon": -116.507, "state": "CA"},
    "KSBA": {"lat": 34.426, "lon": -119.840, "state": "CA"},
    "KASE": {"lat": 39.223, "lon": -106.869, "state": "CO"},
    "KDEN": {"lat": 39.856, "lon": -104.674, "state": "CO"},
    "KAPA": {"lat": 39.570, "lon": -104.849, "state": "CO"},
    "KEGE": {"lat": 39.643, "lon": -106.918, "state": "CO"},
    "KSLC": {"lat": 40.788, "lon": -111.978, "state": "UT"},
    "KSUN": {"lat": 43.504, "lon": -114.296, "state": "ID"},
    "KBOI": {"lat": 43.564, "lon": -116.223, "state": "ID"},
    "KSEA": {"lat": 47.450, "lon": -122.312, "state": "WA"},
    "KBFI": {"lat": 47.530, "lon": -122.302, "state": "WA"},
    "KPDX": {"lat": 45.589, "lon": -122.597, "state": "OR"},
    "KLAS": {"lat": 36.080, "lon": -115.152, "state": "NV"},
    "KRNO": {"lat": 39.499, "lon": -119.768, "state": "NV"},
    "KPHX": {"lat": 33.434, "lon": -112.012, "state": "AZ"},
    "KSDL": {"lat": 33.623, "lon": -111.911, "state": "AZ"},
    "KBZN": {"lat": 45.777, "lon": -111.153, "state": "MT"},
    "KJAC": {"lat": 43.607, "lon": -110.738, "state": "WY"},
    "KABQ": {"lat": 35.040, "lon": -106.609, "state": "NM"},
    "KDFW": {"lat": 32.897, "lon": -97.038, "state": "TX"},
    "KDAL": {"lat": 32.847, "lon": -96.852, "state": "TX"},
    "KAUS": {"lat": 30.194, "lon": -97.670, "state": "TX"},
    "KIAH": {"lat": 29.984, "lon": -95.341, "state": "TX"},
    "KHOU": {"lat": 29.645, "lon": -95.279, "state": "TX"},
    "KORD": {"lat": 41.979, "lon": -87.905, "state": "IL"},
    "KMDW": {"lat": 41.786, "lon": -87.752, "state": "IL"},
    "KMSP": {"lat": 44.882, "lon": -93.222, "state": "MN"},
    "KATL": {"lat": 33.637, "lon": -84.428, "state": "GA"},
    "KMIA": {"lat": 25.793, "lon": -80.291, "state": "FL"},
    "KOPF": {"lat": 25.907, "lon": -80.278, "state": "FL"},
    "KPBI": {"lat": 26.683, "lon": -80.096, "state": "FL"},
    "KMCO": {"lat": 28.429, "lon": -81.309, "state": "FL"},
    "KTPA": {"lat": 27.975, "lon": -82.533, "state": "FL"},
    "KTEB": {"lat": 40.850, "lon": -74.061, "state": "NJ"},
    "KEWR": {"lat": 40.692, "lon": -74.169, "state": "NJ"},
    "KJFK": {"lat": 40.640, "lon": -73.779, "state": "NY"},
    "KLGA": {"lat": 40.777, "lon": -73.873, "state": "NY"},
    "KHPN": {"lat": 41.067, "lon": -73.708, "state": "NY"},
    "KBOS": {"lat": 42.364, "lon": -71.005, "state": "MA"},
    "KDCA": {"lat": 38.852, "lon": -77.038, "state": "VA"},
    "KIAD": {"lat": 38.945, "lon": -77.456, "state": "VA"},
    "KCLT": {"lat": 35.214, "lon": -80.943, "state": "NC"},
    "KBNA": {"lat": 36.124, "lon": -86.678, "state": "TN"},
    "KDTW": {"lat": 42.212, "lon": -83.353, "state": "MI"},
    "KPHL": {"lat": 39.872, "lon": -75.241, "state": "PA"},
    "KMSY": {"lat": 29.993, "lon": -90.258, "state": "LA"},
}

STATES = {"AL":[[[-874,350],[-856,350],[-849,323],[-850,310],[-855,310],[-876,310],[-877,302],[-880,307],[-884,304],[-885,319],[-882,350],[-874,350]]],"AK":[[[-1478,702],[-1410,696],[-1410,603],[-1391,604],[-1374,589],[-1355,598],[-1318,566],[-1301,561],[-1303,549],[-1322,556],[-1327,562],[-1323,567],[-1335,572],[-1353,592],[-1351,582],[-1369,590],[-1360,584],[-1366,582],[-1398,595],[-1396,600],[-1398,598],[-1403,597],[-1458,606],[-1464,604],[-1466,602],[-1460,606],[-1468,610],[-1482,610],[-1480,600],[-1516,592],[-1520,592],[-1519,594],[-1511,597],[-1519,598],[-1514,607],[-1497,610],[-1507,613],[-1541,594],[-1533,589],[-1542,582],[-1583,565],[-1585,560],[-1616,556],[-1620,551],[-1627,553],[-1631,547],[-1648,544],[-1618,559],[-1603,558],[-1604,562],[-1586,568],[-1571,587],[-1586,589],[-1589,584],[-1603,591],[-1618,586],[-1622,601],[-1642,599],[-1661,615],[-1644,632],[-1611,635],[-1608,638],[-1608,638],[-1614,645],[-1608,647],[-1650,644],[-1681,656],[-1644,666],[-1640,666],[-1638,666],[-1638,661],[-1611,663],[-1625,667],[-1616,664],[-1617,670],[-1637,671],[-1667,683],[-1662,689],[-1640,690],[-1618,703],[-1566,714],[-1565,713],[-1556,712],[-1560,708],[-1550,712],[-1478,702]],[[-1336,564],[-1325,558],[-1320,547],[-1334,552],[-1331,554],[-1336,564]]],"AZ":[[[-1090,370],[-1090,313],[-1111,313],[-1122,317],[-1148,325],[-1141,343],[-1147,361],[-1142,360],[-1140,362],[-1140,370],[-1105,370],[-1090,370]]],"AR":[[[-945,365],[-902,365],[-904,360],[-897,360],[-898,358],[-912,330],[-936,330],[-940,330],[-945,336],[-945,365]]],"CA":[[[-1232,420],[-1200,420],[-1200,403],[-1200,390],[-1146,350],[-1141,343],[-1147,334],[-1145,328],[-1171,325],[-1186,340],[-1206,346],[-1224,372],[-1224,382],[-1229,380],[-1244,403],[-1242,420],[-1232,420]]],"CO":[[[-1079,410],[-1020,410],[-1020,400],[-1020,370],[-1090,370],[-1090,410],[-1079,410]]],"CT":[[[-730,420],[-718,420],[-718,420],[-718,414],[-737,410],[-735,420],[-730,420]]],"DE":[[[-754,398],[-750,384],[-757,385],[-758,397],[-756,398],[-754,398]]],"FL":[[[-855,310],[-822,304],[-814,307],[-800,268],[-805,252],[-817,258],[-827,274],[-824,278],[-828,279],[-827,284],[-826,289],[-836,299],[-853,297],[-863,304],[-875,303],[-876,310],[-855,310]]],"GA":[[[-831,350],[-833,348],[-833,347],[-809,320],[-820,304],[-849,307],[-850,310],[-851,313],[-856,350],[-831,350]]],"HI":[[[-1556,190],[-1559,203],[-1548,195],[-1556,190]]],"ID":[[[-1160,490],[-1157,474],[-1143,466],[-1146,456],[-1138,456],[-1129,444],[-1110,445],[-1110,420],[-1170,420],[-1172,444],[-1165,456],[-1171,463],[-1170,490],[-1160,490]]],"IL":[[[-906,425],[-888,425],[-878,425],[-875,388],[-886,371],[-893,370],[-904,382],[-901,388],[-915,400],[-910,414],[-902,418],[-906,425]]],"IN":[[[-860,418],[-848,418],[-848,388],[-860,380],[-880,378],[-875,388],[-875,417],[-860,418]]],"IA":[[[-914,435],[-901,420],[-914,404],[-958,406],[-966,427],[-964,435],[-914,435]]],"KS":[[[-1019,400],[-949,398],[-946,370],[-1001,370],[-1020,370],[-1020,400],[-1019,400]]],"KY":[[[-839,388],[-829,388],[-820,375],[-831,367],[-894,365],[-879,379],[-860,380],[-848,391],[-839,388]]],"LA":[[[-936,330],[-912,330],[-910,322],[-916,310],[-898,310],[-898,300],[-893,299],[-897,295],[-890,292],[-908,291],[-919,298],[-938,297],[-935,312],[-940,330],[-936,330]]],"ME":[[[-707,431],[-711,453],[-692,475],[-680,472],[-678,457],[-670,448],[-690,444],[-707,431]]],"MD":[[[-795,397],[-758,397],[-757,385],[-750,384],[-759,379],[-763,383],[-760,396],[-766,388],[-764,381],[-772,384],[-769,389],[-778,396],[-795,392],[-795,397]]],"MA":[[[-709,429],[-710,423],[-700,417],[-735,421],[-733,428],[-709,429]]],"MI":[[[-876,451],[-881,459],[-904,466],[-882,475],[-884,468],[-851,468],[-835,460],[-868,459],[-876,451]],[[-834,417],[-868,418],[-863,424],[-862,447],[-856,451],[-856,448],[-855,448],[-849,458],[-833,451],[-839,437],[-826,438],[-825,426],[-834,417]]],"MN":[[[-920,467],[-929,457],[-928,448],[-912,435],[-914,435],[-964,435],[-972,490],[-950,494],[-946,487],[-896,480],[-920,467]]],"MS":[[[-885,350],[-882,350],[-881,349],[-884,304],[-895,302],[-898,310],[-916,310],[-910,322],[-912,336],[-903,350],[-885,350]]],"MO":[[[-918,406],[-891,370],[-897,360],[-904,360],[-902,365],[-945,365],[-946,365],[-946,370],[-946,392],[-958,406],[-918,406]]],"MT":[[[-1040,490],[-1040,450],[-1110,450],[-1110,445],[-1129,444],[-1138,456],[-1146,456],[-1143,466],[-1160,480],[-1160,490],[-1040,490]]],"NE":[[[-1033,430],[-967,427],[-953,400],[-1019,400],[-1020,400],[-1020,410],[-1040,410],[-1040,430],[-1033,430]]],"NV":[[[-1170,420],[-1140,420],[-1140,370],[-1140,362],[-1147,361],[-1146,350],[-1200,390],[-1200,403],[-1200,420],[-1187,420],[-1170,420]]],"NH":[[[-711,453],[-707,431],[-725,427],[-720,443],[-711,453]]],"NJ":[[[-742,411],[-741,398],[-748,390],[-756,396],[-748,402],[-751,410],[-742,411]]],"NM":[[[-1074,370],[-1030,370],[-1031,320],[-1066,320],[-1090,313],[-1090,370],[-1074,370]]],"NY":[[[-733,450],[-737,411],[-721,410],[-739,405],[-754,420],[-798,420],[-788,428],[-791,433],[-767,433],[-753,448],[-733,450]]],"NC":[[[-810,366],[-759,366],[-758,362],[-767,359],[-757,357],[-765,353],[-765,347],[-785,338],[-810,352],[-843,350],[-810,366]]],"ND":[[[-972,490],[-966,459],[-1040,459],[-1040,479],[-1040,490],[-972,490]]],"OH":[[[-805,420],[-808,397],[-823,384],[-848,391],[-848,405],[-848,417],[-825,414],[-805,420]]],"OK":[[[-1001,370],[-946,370],[-945,336],[-997,344],[-1000,365],[-1018,365],[-1030,365],[-1030,370],[-1020,370],[-1001,370]]],"OR":[[[-1232,462],[-1222,456],[-1166,458],[-1172,444],[-1170,420],[-1242,420],[-1246,428],[-1240,461],[-1232,462]]],"PA":[[[-798,422],[-798,420],[-754,420],[-747,414],[-752,407],[-748,402],[-758,397],[-795,397],[-805,397],[-805,406],[-805,420],[-798,422]]],"RI":[[[-715,420],[-712,417],[-719,413],[-715,420]]],"SC":[[[-828,351],[-797,348],[-785,338],[-809,320],[-833,347],[-828,351]]],"SD":[[[-1040,459],[-966,459],[-964,425],[-985,430],[-1040,430],[-1040,459]]],"TN":[[[-880,365],[-817,366],[-843,350],[-903,350],[-895,365],[-880,365]]],"TX":[[[-1018,365],[-1000,365],[-997,344],[-940,336],[-935,312],[-938,297],[-947,298],[-954,289],[-967,287],[-964,284],[-975,272],[-972,260],[-990,264],[-1014,298],[-1023,299],[-1033,290],[-1066,319],[-1066,320],[-1031,320],[-1030,365],[-1030,365],[-1018,365]]],"UT":[[[-1122,420],[-1110,420],[-1110,410],[-1090,410],[-1090,370],[-1105,370],[-1140,370],[-1140,420],[-1122,420]]],"VT":[[[-715,450],[-725,427],[-733,428],[-733,450],[-723,450],[-715,450]]],"VA":[[[-784,395],[-771,389],[-773,383],[-762,379],[-767,371],[-759,366],[-837,366],[-820,375],[-803,375],[-784,395]]],"WA":[[[-1170,490],[-1169,460],[-1228,457],[-1241,463],[-1247,482],[-1228,481],[-1224,473],[-1228,490],[-1170,490]]],"WV":[[[-805,406],[-805,397],[-795,397],[-795,392],[-782,397],[-777,393],[-778,391],[-784,395],[-803,375],[-817,372],[-826,384],[-808,397],[-805,406]]],"WI":[[[-904,466],[-878,457],[-880,446],[-870,452],[-878,425],[-888,425],[-906,425],[-914,440],[-928,448],[-923,467],[-908,470],[-904,466]]],"WY":[[[-1091,450],[-1059,450],[-1041,450],[-1040,430],[-1040,410],[-1110,410],[-1110,450],[-1091,450]]]}

DEMO_LEGS = [
    {"origin": "KDEN", "destination": "KASE", "codes": ["DEN", "ASE"], "mon": "DEC", "day": "30", "mins": 48, "miles": 125, "type": "PC12", "live": True, "progress": 0.62},
    {"origin": "KLAX", "destination": "KLAS", "codes": ["LAX", "LAS"], "mon": "DEC", "day": "28", "mins": 64, "miles": 236, "type": "PC12", "live": False, "progress": None},
    {"origin": "KSFO", "destination": "KPDX", "codes": ["SFO", "PDX"], "mon": "DEC", "day": "26", "mins": 126, "miles": 550, "type": "PC12", "live": False, "progress": None},
    {"origin": "KORD", "destination": "KBOS", "codes": ["ORD", "BOS"], "mon": "DEC", "day": "24", "mins": 168, "miles": 867, "type": "PC12", "live": False, "progress": None},
    {"origin": "KATL", "destination": "KMIA", "codes": ["ATL", "MIA"], "mon": "DEC", "day": "22", "mins": 135, "miles": 594, "type": "PC12", "live": False, "progress": None},
    {"origin": "KDFW", "destination": "KAUS", "codes": ["DFW", "AUS"], "mon": "DEC", "day": "19", "mins": 54, "miles": 190, "type": "PC12", "live": False, "progress": None},
    {"origin": "KJFK", "destination": "KDCA", "codes": ["JFK", "DCA"], "mon": "DEC", "day": "17", "mins": 62, "miles": 213, "type": "PC12", "live": False, "progress": None},
]


def _clean_tail(raw):
    out = ""
    for ch in str(raw or "").upper().elems():
        if (ch >= "A" and ch <= "Z") or (ch >= "0" and ch <= "9"):
            out += ch
            if len(out) >= 7:
                break
    return out or "N12345"


def _safe_int(s, fallback):
    txt = str(s or "").strip()
    digits = ""
    for ch in txt.elems():
        if ch >= "0" and ch <= "9":
            digits += ch
        else:
            break
    if not digits:
        return fallback
    return int(digits)


def _iso_to_unix(s):
    # Parse YYYY-MM-DDTHH:MM:SSZ to approximate unix seconds
    txt = str(s or "")
    if len(txt) < 19:
        return 0
    yr = _safe_int(txt[0:4], 0)
    mo = _safe_int(txt[5:7], 0)
    dy = _safe_int(txt[8:10], 0)
    hr = _safe_int(txt[11:13], 0)
    mn = _safe_int(txt[14:16], 0)
    sc = _safe_int(txt[17:19], 0)
    if yr < 1970 or mo < 1 or mo > 12 or dy < 1 or dy > 31:
        return 0
    mdays = [0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
    days = 0
    for y in range(1970, yr):
        leap = (y % 4 == 0 and y % 100 != 0) or (y % 400 == 0)
        days += 366 if leap else 365
    leap_yr = (yr % 4 == 0 and yr % 100 != 0) or (yr % 400 == 0)
    for m in range(1, mo):
        days += mdays[m] + (1 if (m == 2 and leap_yr) else 0)
    days += dy - 1
    return days * 86400 + hr * 3600 + mn * 60 + sc


def _iso_month_day(s):
    txt = str(s or "")
    if len(txt) < 10:
        return ("", "")
    mo = _safe_int(txt[5:7], 0)
    dy = _safe_int(txt[8:10], 0)
    if mo < 1 or mo > 12 or dy < 1 or dy > 31:
        return ("", "")
    return (MONTHS[mo], str(dy))


def _miles_between(a, b):
    la1 = math.radians(a["lat"])
    lo1 = math.radians(a["lon"])
    la2 = math.radians(b["lat"])
    lo2 = math.radians(b["lon"])
    h = math.pow(math.sin((la2 - la1) / 2.0), 2) + math.cos(la1) * math.cos(la2) * math.pow(math.sin((lo2 - lo1) / 2.0), 2)
    if h > 1.0:
        h = 1.0
    return math.round(2.0 * 3958.8 * math.asin(math.sqrt(h)))


def _convert_dist(miles, units):
    if miles == None or miles <= 0:
        return 0
    u = str(units or "MI").upper()
    if u == "NM":
        return math.round(float(miles) * 0.868976)
    if u == "KM":
        return math.round(float(miles) * 1.609344)
    return int(miles)


def _lookup_airport(code, key, extra_airports, lookups_left):
    if not code:
        return (None, lookups_left)
    if code in AIRPORTS:
        return (AIRPORTS[code], lookups_left)
    if code in extra_airports:
        return (extra_airports[code], lookups_left)
    if code.startswith("L "):
        parts = code.split(" ")
        if len(parts) >= 3:
            ap = {"lat": float(parts[1]), "lon": float(parts[2]), "state": ""}
            extra_airports[code] = ap
            return (ap, lookups_left)
        return (None, lookups_left)
    if lookups_left <= 0 or not key:
        return (None, lookups_left)
    r = http.get(
        "https://aeroapi.flightaware.com/aeroapi/airports/" + code,
        headers={"x-apikey": key},
        ttl_seconds=86400,
    )
    if r["status_code"] == 200 and type(r["json"]) == "dict":
        a = r["json"]
        if a.get("latitude") != None and a.get("longitude") != None:
            ap = {
                "lat": float(a["latitude"]),
                "lon": float(a["longitude"]),
                "state": str(a.get("state") or "").upper(),
            }
            extra_airports[code] = ap
            return (ap, lookups_left - 1)
    return (None, lookups_left - 1)


def _load_data(ctx):
    tail = _clean_tail(ctx.inputs.get("tail", "N12345"))
    key = str(ctx.inputs.get("apikey", "") or "").strip()
    if not key:
        return {
            "status": "demo",
            "tail": tail,
            "flights": DEMO_LEGS,
            "airports": {},
        }

    # Main flight list (cached 6h to match manifest refresh & stay well under $5/mo credit)
    r = http.get(
        "https://aeroapi.flightaware.com/aeroapi/flights/" + tail,
        headers={"x-apikey": key},
        ttl_seconds=21600,
    )
    sc = r["status_code"]
    if sc == 0:
        return {"status": "offline", "tail": tail, "head": "AEROAPI OFFLINE", "sub": "RETRYING SOON"}
    if sc == 401 or sc == 403:
        return {"status": "error", "tail": tail, "head": "INVALID API KEY", "sub": "CHECK AEROAPI KEY"}
    if sc == 404:
        return {"status": "error", "tail": tail, "head": "TAIL NOT FOUND", "sub": tail}
    if sc == 429:
        return {"status": "error", "tail": tail, "head": "RATE LIMITED", "sub": "RETRYING LATER"}
    if sc != 200 or type(r["json"]) != "dict":
        return {"status": "error", "tail": tail, "head": "AEROAPI ERROR", "sub": "HTTP " + str(sc)}

    raw_flights = r["json"].get("flights")
    if type(raw_flights) != "list":
        raw_flights = []

    now_u = ctx.now.unix
    extra_airports = {}
    lookups_left = 6  # 1 flights call + up to 6 airport calls <= 8 http.get cap
    flights = []

    for f in raw_flights:
        if type(f) != "dict":
            continue
        if f.get("cancelled"):
            continue
        departed = bool(f.get("actual_off"))
        landed = bool(f.get("actual_on"))
        if not departed and not landed:
            continue
        off_s = f.get("actual_off") or f.get("estimated_off") or f.get("scheduled_off") or ""
        on_s = f.get("actual_on") or f.get("estimated_on") or f.get("scheduled_on") or ""
        off_u = _iso_to_unix(off_s)
        on_u = _iso_to_unix(on_s)
        if off_u <= 0 or on_u <= off_u:
            continue

        orig = f.get("origin") if type(f.get("origin")) == "dict" else {}
        dest = f.get("destination") if type(f.get("destination")) == "dict" else {}
        o_code = str(orig.get("code") or "")
        d_code = str(dest.get("code") or "")
        o_lbl = str(orig.get("code_iata") or orig.get("code_lid") or orig.get("code_icao") or "---").upper()[:4]
        d_lbl = str(dest.get("code_iata") or dest.get("code_lid") or dest.get("code_icao") or "---").upper()[:4]
        mon, day = _iso_month_day(off_s)

        live = departed and (not landed) and (now_u < on_u + 1800)
        prog = None
        if live:
            p = float(now_u - off_u) / float(on_u - off_u)
            if p < 0.0:
                p = 0.0
            if p > 1.0:
                p = 1.0
            prog = p

        o_ap, lookups_left = _lookup_airport(o_code, key, extra_airports, lookups_left)
        d_ap, lookups_left = _lookup_airport(d_code, key, extra_airports, lookups_left)
        miles = f.get("route_distance")
        if (miles == None or int(miles) <= 0) and o_ap != None and d_ap != None:
            miles = _miles_between(o_ap, d_ap)

        flights.append({
            "origin": o_code,
            "destination": d_code,
            "codes": [o_lbl, d_lbl],
            "mon": mon,
            "day": day,
            "off": off_u,
            "mins": (on_u - off_u) // 60,
            "miles": int(miles) if miles != None else 0,
            "type": str(f.get("aircraft_type") or "").upper(),
            "live": live,
            "progress": prog,
        })
        if len(flights) >= 7:
            break

    flights = sorted(flights, key=lambda x: -x["off"])
    if not flights:
        return {"status": "empty", "tail": tail, "flights": [], "airports": extra_airports}
    return {"status": "live", "tail": tail, "flights": flights, "airports": extra_airports}


def _draw_demo_badge(c, right_x, y):
    tw = c.text_width("DEMO", "4x5")
    bw = tw + 4
    x0 = right_x - bw + 1
    c.rect(x0, y, right_x, y + 6, fill=DEMO_AMBER)
    c.text("DEMO", x0 + 2, y + 1, font="4x5", color="black")


def _draw_flap_text(c, text, x, y, align, small):
    font = "8x10" if small else "11x14_bold"
    ty = y + (2 if small else 0)
    c.text(text, x, ty, font=font, color=GOLD, align=align)
    # Subtle split-flap horizontal hinge across the letters
    tw = c.text_width(text, font)
    if tw > 0:
        hx0 = x if align == "left" else (x - tw)
        hx1 = hx0 + tw - 1
        hy = y + 7
        if hx0 < 10:
            hx0 = 10
        if hx1 > 181:
            hx1 = 181
        c.line(hx0, hy, hx1, hy, HINGE)


def _draw_king_air(c, x0, y0):
    full = []
    for row in KING_AIR_TOP:
        full.append(row)
    for i in range(len(KING_AIR_TOP) - 2, -1, -1):
        full.append(KING_AIR_TOP[i])
    c.sprite(full, x0, y0, legend=KING_AIR_LEGEND)
    c.rect(x0 + 16, y0, x0 + 17, y0, fill="#FF2828")
    c.rect(x0 + 16, y0 + 28, x0 + 17, y0 + 28, fill=GREEN)


def _clip_line(c, x0, y0, x1, y1, col):
    # Clip endpoints into the inner map box (x=127..180, y=2..29)
    minx = MAP_X0 + 1
    maxx = MAP_X0 + MAP_W - 2
    miny = MAP_Y0 + 1
    maxy = MAP_Y0 + MAP_H - 2
    if (x0 < minx and x1 < minx) or (x0 > maxx and x1 > maxx):
        return
    if (y0 < miny and y1 < miny) or (y0 > maxy and y1 > maxy):
        return
    # Liang-Barsky parametric clip
    dx = float(x1 - x0)
    dy = float(y1 - y0)
    t0 = 0.0
    t1 = 1.0
    checks = [
        (-dx, float(x0 - minx)),
        (dx, float(maxx - x0)),
        (-dy, float(y0 - miny)),
        (dy, float(maxy - y0)),
    ]
    for p, q in checks:
        if p == 0.0:
            if q < 0.0:
                return
        else:
            r = q / p
            if p < 0.0:
                if r > t1:
                    return
                if r > t0:
                    t0 = r
            else:
                if r < t0:
                    return
                if r < t1:
                    t1 = r
    cx0 = math.round(x0 + t0 * dx)
    cy0 = math.round(y0 + t0 * dy)
    cx1 = math.round(x0 + t1 * dx)
    cy1 = math.round(y0 + t1 * dy)
    c.line(cx0, cy0, cx1, cy1, col)


def _draw_route_map(c, start, end, progress):
    c.rect(MAP_X0, MAP_Y0, MAP_X0 + MAP_W - 1, MAP_Y0 + MAP_H - 1, fill=MAP_BG, outline=MAP_BORDER)
    known = []
    if start != None:
        known.append(start)
    if end != None:
        known.append(end)
    if not known:
        c.text("NO MAP", MAP_X0 + MAP_W // 2, 13, font="4x5", color=SLATE, align="center")
        return

    lat_avg = 0.0
    for p in known:
        lat_avg += p["lat"]
    squeeze = math.cos(math.radians(lat_avg / float(len(known))))
    if squeeze < 0.15:
        squeeze = 0.15

    visited = {}
    for p in known:
        st = p.get("state") or ""
        if st in STATES:
            visited[st] = True

    ends = [(p["lon"] * squeeze, -p["lat"]) for p in known]
    min_x = ends[0][0]
    max_x = ends[0][0]
    min_y = ends[0][1]
    max_y = ends[0][1]
    for ex, ey in ends:
        if ex < min_x:
            min_x = ex
        if ex > max_x:
            max_x = ex
        if ey < min_y:
            min_y = ey
        if ey > max_y:
            max_y = ey
    for st in visited:
        for ring in STATES[st]:
            for pt in ring:
                px = (pt[0] / 10.0) * squeeze
                py = -(pt[1] / 10.0)
                if px < min_x:
                    min_x = px
                if px > max_x:
                    max_x = px
                if py < min_y:
                    min_y = py
                if py > max_y:
                    max_y = py

    fit_x = (max_x - min_x) / float(MAP_W - 6)
    fit_y = (max_y - min_y) / float(MAP_H - 6)
    fit = fit_x if fit_x > fit_y else fit_y
    route_span = 0.0
    if len(ends) == 2:
        dx_e = ends[0][0] - ends[1][0]
        dy_e = ends[0][1] - ends[1][1]
        route_span = math.sqrt(dx_e * dx_e + dy_e * dy_e)
    max_scale = route_span / 9.0
    if max_scale < 0.36:
        max_scale = 0.36
    scale = fit if fit < max_scale else max_scale
    if scale < 0.14:
        scale = 0.14

    cx_mid = (min_x + max_x) / 2.0
    cy_mid = (min_y + max_y) / 2.0
    # Ensure both endpoints stay comfortably inside the map box
    e_minx = ends[0][0] if len(ends) == 1 or ends[0][0] < ends[1][0] else ends[1][0]
    e_maxx = ends[0][0] if len(ends) == 1 or ends[0][0] > ends[1][0] else ends[1][0]
    e_miny = ends[0][1] if len(ends) == 1 or ends[0][1] < ends[1][1] else ends[1][1]
    e_maxy = ends[0][1] if len(ends) == 1 or ends[0][1] > ends[1][1] else ends[1][1]
    half_x = (MAP_W / 2.0 - 4.0) * scale
    half_y = (MAP_H / 2.0 - 4.0) * scale
    if cx_mid < e_maxx - half_x:
        cx_mid = e_maxx - half_x
    if cx_mid > e_minx + half_x:
        cx_mid = e_minx + half_x
    if cy_mid < e_maxy - half_y:
        cy_mid = e_maxy - half_y
    if cy_mid > e_miny + half_y:
        cy_mid = e_miny + half_y

    ox = cx_mid - (MAP_W / 2.0) * scale
    oy = cy_mid - (MAP_H / 2.0) * scale

    # Draw surrounding US state outlines (dim teal), then visited states (bright teal)
    for pass_hi in (False, True):
        for st_code in STATES:
            is_vis = st_code in visited
            if is_vis != pass_hi:
                continue
            col = STATE_HI if is_vis else STATE_DIM
            for ring in STATES[st_code]:
                prev = None
                for pt in ring:
                    sx = MAP_X0 + (pt[0] / 10.0 * squeeze - ox) / scale
                    sy = MAP_Y0 + (-(pt[1] / 10.0) - oy) / scale
                    if prev != None:
                        _clip_line(c, prev[0], prev[1], sx, sy, col)
                    prev = (sx, sy)

    dots = []
    for ex, ey in ends:
        dx = math.round(MAP_X0 + (ex - ox) / scale)
        dy = math.round(MAP_Y0 + (ey - oy) / scale)
        if dx < MAP_X0 + 2:
            dx = MAP_X0 + 2
        if dx > MAP_X0 + MAP_W - 3:
            dx = MAP_X0 + MAP_W - 3
        if dy < MAP_Y0 + 2:
            dy = MAP_Y0 + 2
        if dy > MAP_Y0 + MAP_H - 3:
            dy = MAP_Y0 + MAP_H - 3
        dots.append((dx, dy))

    if len(dots) == 2:
        x0, y0 = dots[0]
        x1, y1 = dots[1]
        bow = 0.24 if x1 >= x0 else -0.24
        ctrl_x = (x0 + x1) / 2.0 + (y1 - y0) * bow
        ctrl_y = (y0 + y1) / 2.0 - (x1 - x0) * bow
        steps = 12
        track = []
        for i in range(steps + 1):
            t = float(i) / float(steps)
            mt = 1.0 - t
            px = math.round(mt * mt * x0 + 2.0 * mt * t * ctrl_x + t * t * x1)
            py = math.round(mt * mt * y0 + 2.0 * mt * t * ctrl_y + t * t * y1)
            track.append((px, py))
        for i in range(len(track) - 1):
            _clip_line(c, track[i][0], track[i][1], track[i + 1][0], track[i + 1][1], SKY)

        # Origin (amber) and Destination (green)
        c.rect(x0 - 1, y0 - 1, x0 + 1, y0 + 1, fill=AMBER)
        close = (math.abs(x1 - x0) <= 2 and math.abs(y1 - y0) <= 2)
        if close:
            c.pixel(x1, y1, GREEN)
        else:
            c.rect(x1 - 1, y1 - 1, x1 + 1, y1 + 1, fill=GREEN)

        if progress != None:
            p_idx = math.round(progress * float(steps))
            if p_idx < 0:
                p_idx = 0
            if p_idx > steps:
                p_idx = steps
            px, py = track[p_idx]
            if px >= MAP_X0 + 2 and px <= MAP_X0 + MAP_W - 3 and py >= MAP_Y0 + 2 and py <= MAP_Y0 + MAP_H - 3:
                c.rect(px - 1, py - 1, px + 1, py + 1, fill=WHITE)
    else:
        x0, y0 = dots[0]
        c.rect(x0 - 1, y0 - 1, x0 + 1, y0 + 1, fill=AMBER if start != None else GREEN)


def _draw_status(c, tail, head, sub, accent):
    c.fill("black")
    c.text(tail, 10, 1, font="6x8", color=GOLD)
    c.text(head, 10, 12, font="5x7", color=accent)
    c.text(sub, 10, 23, font="4x5", color=SLATE)
    _draw_king_air(c, 134, 1)


def _draw_leg_page(c, ctx, idx):
    data = _load_data(ctx)
    st = data["status"]
    if st == "offline" or st == "error":
        _draw_status(c, data["tail"], data["head"], data["sub"], AMBER)
        return
    if st == "empty":
        _draw_status(c, data["tail"], "NO RECENT FLIGHTS", "LAST 14 DAYS", ICE)
        return

    flights = data["flights"]
    if idx >= len(flights):
        _draw_status(c, data["tail"], "END OF LOG", str(len(flights)) + " FLIGHTS SHOWN", ICE)
        return

    f = flights[idx]
    units = str(ctx.inputs.get("units", "MI") or "MI").upper()
    if units not in ("MI", "NM", "KM"):
        units = "MI"
    live = f["live"]
    accent = GREEN if live else SKY
    ap_map = data["airports"]
    start = AIRPORTS.get(f["origin"]) or ap_map.get(f["origin"])
    end = AIRPORTS.get(f["destination"]) or ap_map.get(f["destination"])

    c.fill("black")
    # Taxiway sign
    c.rect(10, 1, 24, 15, fill=GREEN if live else SIGN)
    c.text(str(idx + 1), 18, 3, font="8x12", color="black", align="center")
    if f["mon"]:
        c.text(f["mon"], 18, 18, font="4x5", color=ICE, align="center")
    if f["day"]:
        c.text(f["day"], 18, 24, font="5x7", color=WHITE, align="center")

    # Airport split-flap codes
    o_code = f["codes"][0]
    d_code = f["codes"][1]
    _draw_flap_text(c, o_code, 29, 1, "left", len(o_code) > 3)
    _draw_flap_text(c, d_code, 123, 1, "right", len(d_code) > 3)

    # Center plane & optional LIVE badge
    if live:
        c.text("LIVE", 76, 1, font="4x5", color=GREEN, align="center")
    c.sprite(PLANE, 70, 8 if live else 5, legend={"W": WHITE, "P": accent})

    # Bottom row: distance (left) and duration (right)
    dist_val = _convert_dist(f["miles"], units)
    dist_str = str(dist_val) if dist_val > 0 else "--"
    hours = f["mins"] // 60
    mins = f["mins"] % 60
    font = "8x12" if hours < 10 else "7x12"

    c.text(dist_str, 29, 18, font=font, color=WHITE)
    dw = c.text_width(dist_str, font)
    c.text(units, 29 + dw + 2, 25, font="4x5", color=SLATE)

    # Right-aligned duration (e.g. 1H 29M or 58M)
    parts = [(hours, "H"), (mins, "M")] if hours > 0 else [(mins, "M")]
    total_w = 0
    part_ws = []
    for n, u in parts:
        pw = c.text_width(str(n), font) + 2 + c.text_width(u, "4x5")
        part_ws.append(pw)
        total_w += pw
    total_w += 3 * (len(parts) - 1)
    rx = 123 - total_w
    for i in range(len(parts)):
        n, u = parts[i]
        pw = part_ws[i]
        c.text(str(n), rx, 18, font=font, color=GREEN)
        c.text(u, rx + pw - c.text_width(u, "4x5"), 25, font="4x5", color=SLATE)
        rx += pw + 3

    _draw_route_map(c, start, end, f["progress"])


def header(c, ctx):
    data = _load_data(ctx)
    st = data["status"]
    if st == "offline" or st == "error":
        _draw_status(c, data["tail"], data["head"], data["sub"], AMBER)
        return
    if st == "empty":
        _draw_status(c, data["tail"], "NO RECENT FLIGHTS", "LAST 14 DAYS", ICE)
        return

    flights = data["flights"]
    count = len(flights)
    units = str(ctx.inputs.get("units", "MI") or "MI").upper()
    if units not in ("MI", "NM", "KM"):
        units = "MI"
    total_mi = 0
    kind = ""
    for f in flights:
        total_mi += f["miles"]
        if not kind and f["type"]:
            kind = TYPES.get(f["type"], f["type"])
    total_dist = _convert_dist(total_mi, units)

    c.fill("black")
    hdr = "LAST " + str(count) + (" FLIGHT" if count == 1 else " FLIGHTS")
    c.text(hdr, 10, 0, font="6x8", color=WHITE)
    _draw_flap_text(c, data["tail"], 10, 10, "left", False)
    sub = ((kind + " ") if kind else "") + fmt.commas(total_dist) + " " + units
    # Trim subtitle if very long so it clears King Air at x=113
    if c.text_width(sub, "4x5") > 100:
        sub = fmt.commas(total_dist) + " " + units
    c.text(sub, 10, 26, font="4x5", color=ICE)

    _draw_king_air(c, 113, 1)

    if st == "demo":
        _draw_demo_badge(c, 181, 0)

    # Chevrons leading into leg 1
    chev_cols = ("#5F3A00", "#AA6C00", SIGN)
    for i in range(3):
        col = chev_cols[i]
        for row in range(-7, 8):
            x = 163 + i * 8 - math.abs(row)
            y = 15 + row
            if st == "demo" and y <= 7:
                continue
            c.rect(x - 1, y, x + 1, y, fill=col)


def leg1(c, ctx):
    _draw_leg_page(c, ctx, 0)


def leg2(c, ctx):
    _draw_leg_page(c, ctx, 1)


def leg3(c, ctx):
    _draw_leg_page(c, ctx, 2)


def leg4(c, ctx):
    _draw_leg_page(c, ctx, 3)


def leg5(c, ctx):
    _draw_leg_page(c, ctx, 4)


def leg6(c, ctx):
    _draw_leg_page(c, ctx, 5)


def leg7(c, ctx):
    _draw_leg_page(c, ctx, 6)
