# Sky Watch - the next planes you can see from a ZIP code, when each one passes, which way to
# look and how high, drawn on a sky dial with its path and heading.
#
# Live positions from adsb.lol, or adsb.fi when adsb.lol is down (no key). Each plane's closest pass is predicted from its track
# and ground speed, so the pages stay useful for the whole refresh window instead of showing
# where planes were when the data was fetched. Routes (cities) come from adsbdb; airline names
# come from the table below, so route lookups are spent only where cities are shown.
#
# Requests per render: ZIP lookup + aircraft list + airport list + at most LOOKUPS route lookups = 8.

SKY = "#5CC8FF"
GOLD = "#FFC83D"
WHITE = "#FFFFFF"
SOFT = "#C8C8C8"
GRAY = "#8A8A8A"
DIM = "#333333"
GREEN = "#5CE27A"
ORANGE = "#FF8A1E"
PURPLE = "#B58CFF"
RED = "#FF5A3C"
DIAL = "#3A3F4B"
LABEL = "#8A94A8"

DEFAULT_ZIP = "27949"
RADIUS_NM = 53       # the feed takes nautical miles; 53 nm reaches just past 60 statute miles
RADIUS_MI = 60
MIN_ELEV = 15.0       # degrees above the horizon at its closest to count as "you can see it"
MAX_PASS_MI = 30.0    # and no farther away than this
NEXT_MIN = 20.0       # the next-plane page looks this far ahead
PASSES_MIN = 30.0     # the next-passes page looks this far ahead
LOOKUPS = 5

KIND_COL = {"AIRLINE": SKY, "SMALL": GREEN, "BIZJET": PURPLE, "HELI": ORANGE, "MIL": GOLD}
PASS_COLS = [GOLD, SKY, GREEN]
PASS_TRAIL = ["#7A6420", "#2A5A78", "#2A6A3A"]
COMPASS = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]

AIRLINES = {
    "AAL": "AMERICAN", "DAL": "DELTA", "UAL": "UNITED", "SWA": "SOUTHWEST", "JBU": "JETBLUE", "ASA": "ALASKA",
    "NKS": "SPIRIT", "FFT": "FRONTIER", "AAY": "ALLEGIANT", "MXY": "BREEZE", "VXP": "AVELO", "SCX": "SUN COUNTRY",
    "HAL": "HAWAIIAN", "RPA": "REPUBLIC", "ENY": "ENVOY", "EDV": "ENDEAVOR", "SKW": "SKYWEST", "PDT": "PIEDMONT",
    "JIA": "PSA", "ASH": "MESA", "GJS": "GOJET", "CPZ": "COMPASS", "QXE": "HORIZON", "AWI": "AIR WISCONSIN",
    "FDX": "FEDEX", "UPS": "UPS", "GTI": "ATLAS AIR", "ABX": "ABX AIR", "ATN": "AIR TRANSPORT", "CKS": "KALITTA",
    "PAC": "POLAR", "AJT": "AMERIJET", "SOO": "SOUTHERN AIR", "BAW": "BRITISH", "VIR": "VIRGIN ATLANTIC",
    "DLH": "LUFTHANSA", "AFR": "AIR FRANCE", "KLM": "KLM", "IBE": "IBERIA", "SWR": "SWISS", "AUA": "AUSTRIAN",
    "EIN": "AER LINGUS", "ICE": "ICELANDAIR", "TAP": "TAP PORTUGAL", "UAE": "EMIRATES", "QTR": "QATAR",
    "ETD": "ETIHAD", "THY": "TURKISH", "ACA": "AIR CANADA", "JZA": "AIR CANADA", "ROU": "AIR CANADA", "WJA": "WESTJET",
    "TSC": "AIR TRANSAT", "POE": "PORTER", "AMX": "AEROMEXICO", "VOI": "VOLARIS", "VIV": "VIVA", "CMP": "COPA",
    "AVA": "AVIANCA", "LAN": "LATAM", "BWA": "CARIBBEAN", "SAS": "SAS", "FIN": "FINNAIR", "ELY": "EL AL",
    "KAL": "KOREAN AIR", "JAL": "JAPAN AIRLINES", "ANA": "ALL NIPPON", "CPA": "CATHAY", "SIA": "SINGAPORE",
    "QFA": "QANTAS", "ANZ": "AIR NEW ZEALAND", "CCA": "AIR CHINA", "EVA": "EVA AIR", "BHS": "BAHAMASAIR",
    "EJA": "NETJETS", "LXJ": "FLEXJET", "XOJ": "XOJET", "JRE": "JETSUITE", "TWY": "SOLAIRUS", "VJA": "VISTAJET",
    "CAL": "CHINA AIRLINES", "CES": "CHINA EASTERN", "CSN": "CHINA SOUTHERN", "AAR": "ASIANA", "AIC": "AIR INDIA",
    "PAL": "PHILIPPINE", "SVA": "SAUDIA", "MSR": "EGYPTAIR", "ETH": "ETHIOPIAN", "RAM": "ROYAL AIR MAROC", "KQA": "KENYA AIRWAYS",
    "LOT": "LOT POLISH", "ITY": "ITA AIRWAYS", "EDW": "EDELWEISS", "CLX": "CARGOLUX", "BEL": "BRUSSELS", "NOZ": "NORSE",
    "DAH": "AIR ALGERIE", "SWG": "SUNWING", "FLE": "FLAIR", "WSW": "SWOOP", "VRD": "VIRGIN", "JSX": "JSX",
    "RCH": "AIR FORCE", "CNV": "NAVY", "PAT": "ARMY", "CGX": "COAST GUARD",
}
PRIVATE_FLEETS = ["EJA", "LXJ", "XOJ", "JRE", "TWY", "VJA"]
MIL_PREFIX = ["RCH", "CNV", "PAT", "CGX"]

TYPES = {
    "BCS1": "A220-100", "BCS3": "A220-300", "A318": "A318", "A319": "A319", "A320": "A320", "A321": "A321",
    "A19N": "A319NEO", "A20N": "A320NEO", "A21N": "A321NEO", "A332": "A330-200", "A333": "A330-300",
    "A339": "A330-900", "A343": "A340-300", "A359": "A350-900", "A35K": "A350-1000", "A388": "A380",
    "B712": "717", "B737": "737-700", "B738": "737-800", "B739": "737-900", "B38M": "737 MAX 8",
    "B39M": "737 MAX 9", "B752": "757-200", "B753": "757-300", "B762": "767-200", "B763": "767-300",
    "B764": "767-400", "B772": "777-200", "B77L": "777-200LR", "B77W": "777-300ER", "B778": "777-8",
    "B788": "787-8", "B789": "787-9", "B78X": "787-10", "B744": "747-400", "B748": "747-8", "MD11": "MD-11",
    "CRJ2": "CRJ-200", "CRJ7": "CRJ-700", "CRJ9": "CRJ-900", "E135": "ERJ-135", "E145": "ERJ-145",
    "E170": "E170", "E75L": "E175", "E75S": "E175", "E190": "E190", "E195": "E195", "E290": "E190-E2",
    "DH8D": "DASH 8", "AT76": "ATR 72",
    "GLF4": "GULFSTREAM IV", "GLF5": "GULFSTREAM V", "GLF6": "GULFSTREAM G650", "G450": "GULFSTREAM G450",
    "G280": "GULFSTREAM G280", "GA7C": "GULFSTREAM G700", "GL7T": "GLOBAL 7500", "GLEX": "GLOBAL EXPRESS",
    "GL5T": "GLOBAL 5000", "CL30": "CHALLENGER 300", "CL35": "CHALLENGER 350", "CL60": "CHALLENGER 600",
    "C68A": "CITATION LATITUDE", "C700": "CITATION LONGITUDE", "C56X": "CITATION EXCEL", "C560": "CITATION V",
    "C525": "CITATIONJET", "C25A": "CITATIONJET 2", "C25B": "CITATIONJET 3", "E55P": "PHENOM 300",
    "E50P": "PHENOM 100", "LJ45": "LEARJET 45", "LJ75": "LEARJET 75", "F2TH": "FALCON 2000", "FA7X": "FALCON 7X",
    "FA50": "FALCON 50", "H25B": "HAWKER 800", "PC24": "PILATUS PC-24", "HDJT": "HONDAJET", "SF50": "CIRRUS VISION JET",
    "PC12": "PILATUS PC-12", "TBM9": "TBM 900", "TBM7": "TBM 700", "BE20": "KING AIR 200", "BE9L": "KING AIR 90",
    "B350": "KING AIR 350", "C208": "CESSNA CARAVAN", "C172": "CESSNA 172", "C182": "CESSNA 182",
    "C152": "CESSNA 152", "C150": "CESSNA 150", "C206": "CESSNA 206", "C210": "CESSNA 210", "C310": "CESSNA 310",
    "C340": "CESSNA 340", "P28A": "PIPER CHEROKEE", "P28R": "PIPER ARROW", "P28B": "PIPER DAKOTA",
    "PA32": "PIPER SARATOGA", "PA34": "PIPER SENECA", "PA44": "PIPER SEMINOLE", "PA46": "PIPER MALIBU",
    "P32R": "PIPER LANCE", "BE24": "BEECH SIERRA", "BE33": "BEECH DEBONAIR", "BE35": "BEECH BONANZA",
    "BE36": "BEECH BONANZA", "BE58": "BEECH BARON", "BE55": "BEECH BARON", "M20P": "MOONEY M20",
    "M20T": "MOONEY M20", "SR22": "CIRRUS SR22", "SR20": "CIRRUS SR20", "S22T": "CIRRUS SR22T", "AA5": "GRUMMAN TIGER",
    "P06T": "TECNAM TWIN", "RV14": "VANS RV-14", "RV7": "VANS RV-7", "RV8": "VANS RV-8", "RV10": "VANS RV-10",
    "DA40": "DIAMOND DA40", "DA42": "DIAMOND DA42", "DA62": "DIAMOND DA62", "C77R": "CESSNA CARDINAL",
    "R44": "ROBINSON R44", "R22": "ROBINSON R22", "R66": "ROBINSON R66", "EC35": "EC135 HELICOPTER",
    "EC45": "EC145 HELICOPTER", "A109": "AW109 HELICOPTER", "A139": "AW139 HELICOPTER", "B407": "BELL 407",
    "B412": "BELL 412", "S76": "SIKORSKY S-76", "H60": "BLACK HAWK", "H47": "CHINOOK", "V22": "OSPREY",
    "C17": "C-17 GLOBEMASTER", "C130": "C-130 HERCULES", "C30J": "C-130J HERCULES", "C5M": "C-5 GALAXY",
    "K35R": "KC-135 TANKER", "KC46": "KC-46 TANKER", "E3TF": "E-3 AWACS", "P8": "P-8 POSEIDON",
    "F16": "F-16", "F18S": "F/A-18", "F35": "F-35", "T38": "T-38", "T6": "T-6 TEXAN", "C12": "C-12 HURON",
    "C40": "C-40 CLIPPER", "C32": "C-32", "E6": "E-6 MERCURY",
    "NAVI": "NAVION", "C72R": "CESSNA CUTLASS", "AS50": "AS350 HELICOPTER", "RV12": "VANS RV-12", "T206": "CESSNA 206",
    "PIAT": "PIPISTREL ALPHA", "PISI": "PIPISTREL SINUS", "C82T": "CESSNA 182", "C82R": "CESSNA 182", "C82S": "CESSNA 182",
    "H500": "MD 500 HELICOPTER", "SLG2": "SLING 2", "SLG4": "SLING 4", "P46T": "PIPER MERIDIAN", "GLID": "GLIDER",
    "GLIM": "MOTOR GLIDER", "C680": "CITATION SOVEREIGN", "C750": "CITATION X", "C550": "CITATION II",
    "C510": "CITATION MUSTANG", "C501": "CITATION I", "C25C": "CITATIONJET 4", "E545": "PRAETOR 500",
    "E550": "PRAETOR 600", "E35L": "LEGACY 600", "E45X": "ERJ-145", "E295": "E195-E2", "DHC6": "TWIN OTTER",
    "DHC2": "BEAVER", "DH8C": "DASH 8", "C162": "CESSNA SKYCATCHER", "C177": "CESSNA CARDINAL", "C120": "CESSNA 120",
    "C170": "CESSNA 170", "C175": "CESSNA 175", "C180": "CESSNA 180", "C185": "CESSNA 185", "C195": "CESSNA 195",
    "P210": "CESSNA 210", "T210": "CESSNA 210", "C421": "CESSNA 421", "C441": "CESSNA CONQUEST", "PA30": "PIPER TWIN COMANCHE",
    "PA23": "PIPER AZTEC", "PA27": "PIPER AZTEC", "PA18": "PIPER SUPER CUB", "J3": "PIPER CUB", "J5": "PIPER CUB CRUISER",
    "PA11": "PIPER CUB", "PA22": "PIPER TRI-PACER", "PA25": "PIPER PAWNEE", "GA6C": "GULFSTREAM G600",
    "GA5C": "GULFSTREAM G500", "G3": "GULFSTREAM III", "DV20": "DIAMOND DA20", "TEX2": "T-6 TEXAN", "BE76": "BEECH DUCHESS",
    "BE19": "BEECH SPORT", "BE23": "BEECH MUSKETEER", "BE40": "BEECHJET 400", "BE30": "KING AIR 300",
    "BE95": "BEECH TRAVEL AIR", "B06": "BELL 206", "EC25": "SUPER PUMA", "EC30": "EC130 HELICOPTER", "HUSK": "AVIAT HUSKY",
    "CH7A": "CHAMPION CHAMP", "CH7B": "CITABRIA", "LJ31": "LEARJET 31", "LJ35": "LEARJET 35", "F900": "FALCON 900",
    "TB20": "SOCATA TRINIDAD", "TOBA": "SOCATA TOBAGO", "A400": "A400M", "D328": "DORNIER 328", "SW4": "METROLINER",
    "T28": "T-28 TROJAN", "COL3": "CESSNA TTX", "COL4": "CESSNA TTX", "AC50": "AERO COMMANDER", "GYRO": "GYROCOPTER",
}
SHORT = {
    "GULFSTREAM IV": "G-IV", "GULFSTREAM V": "G-V", "GULFSTREAM G650": "G650", "GULFSTREAM G450": "G450",
    "GULFSTREAM G280": "G280", "GULFSTREAM G700": "G700", "GLOBAL 7500": "GLOBAL", "GLOBAL EXPRESS": "GLOBAL",
    "GLOBAL 5000": "GLOBAL", "CHALLENGER 300": "CL-300", "CHALLENGER 350": "CL-350", "CHALLENGER 600": "CL-600",
    "CITATION LATITUDE": "LATITUDE", "CITATION LONGITUDE": "LONGITUDE", "CITATION EXCEL": "CITATION",
    "CITATION V": "CITATION", "CITATIONJET": "CJ", "CITATIONJET 2": "CJ2", "CITATIONJET 3": "CJ3",
    "PHENOM 300": "PHENOM", "PHENOM 100": "PHENOM", "LEARJET 45": "LEARJET", "LEARJET 75": "LEARJET",
    "FALCON 2000": "FALCON", "FALCON 7X": "FALCON", "FALCON 50": "FALCON", "HAWKER 800": "HAWKER",
    "PILATUS PC-24": "PC-24", "PILATUS PC-12": "PC-12", "CIRRUS VISION JET": "VISION JET", "KING AIR 200": "KING AIR",
    "KING AIR 90": "KING AIR", "KING AIR 350": "KING AIR", "CESSNA CARAVAN": "CARAVAN", "CESSNA 172": "C172",
    "CESSNA 182": "C182", "CESSNA 152": "C152", "CESSNA 150": "C150", "CESSNA 206": "C206", "CESSNA 210": "C210",
    "CESSNA 310": "C310", "CESSNA 340": "C340", "CESSNA CARDINAL": "CARDINAL", "PIPER CHEROKEE": "CHEROKEE",
    "PIPER ARROW": "ARROW", "PIPER DAKOTA": "DAKOTA", "PIPER SARATOGA": "SARATOGA", "PIPER SENECA": "SENECA",
    "PIPER SEMINOLE": "SEMINOLE", "PIPER MALIBU": "MALIBU", "PIPER LANCE": "LANCE", "BEECH SIERRA": "SIERRA",
    "BEECH DEBONAIR": "DEBONAIR", "BEECH BONANZA": "BONANZA", "BEECH BARON": "BARON", "MOONEY M20": "MOONEY",
    "CIRRUS SR22": "SR22", "CIRRUS SR20": "SR20", "CIRRUS SR22T": "SR22T", "GRUMMAN TIGER": "TIGER",
    "TECNAM TWIN": "TECNAM", "VANS RV-14": "RV-14", "VANS RV-7": "RV-7", "VANS RV-8": "RV-8", "VANS RV-10": "RV-10",
    "DIAMOND DA40": "DA40", "DIAMOND DA42": "DA42", "DIAMOND DA62": "DA62", "ROBINSON R44": "R44",
    "ROBINSON R22": "R22", "ROBINSON R66": "R66", "EC135 HELICOPTER": "EC135", "EC145 HELICOPTER": "EC145",
    "AW109 HELICOPTER": "AW109", "AW139 HELICOPTER": "AW139", "SIKORSKY S-76": "S-76",
    "C-17 GLOBEMASTER": "C-17", "C-130 HERCULES": "C-130", "C-130J HERCULES": "C-130J", "C-5 GALAXY": "C-5",
    "KC-135 TANKER": "KC-135", "KC-46 TANKER": "KC-46", "E-3 AWACS": "E-3", "P-8 POSEIDON": "P-8",
    "C-40 CLIPPER": "C-40", "C-12 HURON": "C-12", "E-6 MERCURY": "E-6", "T-6 TEXAN": "T-6", "AIR CANADA EXP": "AIR CANADA",
    "CESSNA CUTLASS": "CUTLASS", "AS350 HELICOPTER": "AS350", "VANS RV-12": "RV-12", "PIPISTREL ALPHA": "PIPISTREL",
    "PIPISTREL SINUS": "PIPISTREL", "MD 500 HELICOPTER": "MD 500", "PIPER MERIDIAN": "MERIDIAN",
    "CITATION SOVEREIGN": "CITATION", "CITATION X": "CITATION", "CITATION II": "CITATION", "CITATION MUSTANG": "MUSTANG",
    "CITATION I": "CITATION", "CITATIONJET 4": "CJ4", "PRAETOR 500": "PRAETOR", "PRAETOR 600": "PRAETOR", "LEGACY 600": "LEGACY",
    "CESSNA SKYCATCHER": "SKYCATCHER", "CESSNA 120": "C120", "CESSNA 170": "C170", "CESSNA 175": "C175", "CESSNA 180": "C180",
    "CESSNA 185": "C185", "CESSNA 195": "C195", "CESSNA 421": "C421", "CESSNA CONQUEST": "CONQUEST",
    "PIPER TWIN COMANCHE": "COMANCHE", "PIPER AZTEC": "AZTEC", "PIPER SUPER CUB": "SUPER CUB", "PIPER CUB": "CUB",
    "PIPER CUB CRUISER": "CUB", "PIPER TRI-PACER": "TRI-PACER", "PIPER PAWNEE": "PAWNEE", "GULFSTREAM G600": "G600",
    "GULFSTREAM G500": "G500", "GULFSTREAM III": "G-III", "DIAMOND DA20": "DA20", "BEECH DUCHESS": "DUCHESS",
    "BEECH SPORT": "SPORT", "BEECH MUSKETEER": "MUSKETEER", "BEECHJET 400": "BEECHJET", "KING AIR 300": "KING AIR",
    "BEECH TRAVEL AIR": "TRAVEL AIR", "EC130 HELICOPTER": "EC130", "AVIAT HUSKY": "HUSKY", "CHAMPION CHAMP": "CHAMP",
    "LEARJET 31": "LEARJET", "LEARJET 35": "LEARJET", "FALCON 900": "FALCON", "SOCATA TRINIDAD": "TRINIDAD",
    "SOCATA TOBAGO": "TOBAGO", "DORNIER 328": "DO 328", "T-28 TROJAN": "T-28", "BLACK HAWK": "UH-60", "CESSNA TTX": "TTX",
    "AERO COMMANDER": "COMMANDER",
}
WIDE = ["A332", "A333", "A339", "A343", "A359", "A35K", "A388", "B762", "B763", "B764", "B772", "B77L", "B77W",
        "B778", "B788", "B789", "B78X", "B744", "B748", "MD11", "C17", "C5M", "KC46"]
JUMBO = ["A388", "B744", "B748", "C5M"]
BIZ_TYPES = ["GLF4", "GLF5", "GLF6", "G450", "G280", "GA7C", "GL7T", "GLEX", "GL5T", "CL30", "CL35", "CL60", "C68A",
             "C700", "C56X", "C560", "C525", "C25A", "C25B", "E55P", "E50P", "LJ45", "LJ75", "F2TH", "FA7X", "FA50",
             "H25B", "PC24", "HDJT", "SF50", "C680", "C750", "C550", "C510", "C501", "C25C", "E545", "E550", "E35L",
             "GA6C", "GA5C", "G3", "LJ31", "LJ35", "BE40", "F900"]
HELI_TYPES = ["R44", "R22", "R66", "EC35", "EC45", "A109", "A139", "B407", "B412", "S76", "H60", "H47", "AS50", "H500",
              "B06", "EC25", "EC30"]
SQUAWKS = {"7500": "HIJACK CODE", "7600": "RADIO OUT", "7700": "EMERGENCY"}

FOLD = {"É": "E", "È": "E", "Ê": "E", "Ë": "E", "Á": "A", "À": "A", "Â": "A", "Ã": "A", "Ä": "A", "Í": "I",
        "Ï": "I", "Ó": "O", "Ô": "O", "Õ": "O", "Ö": "O", "Ú": "U", "Ü": "U", "Ñ": "N", "Ç": "C"}

# [standard offset hours, observes DST] by state, with the split states refined by longitude in zone_for()
STATE_ZONE = {
    "CT": -5, "DE": -5, "DC": -5, "FL": -5, "GA": -5, "IN": -5, "KY": -5, "ME": -5, "MD": -5, "MA": -5, "MI": -5,
    "NH": -5, "NJ": -5, "NY": -5, "NC": -5, "OH": -5, "PA": -5, "RI": -5, "SC": -5, "VT": -5, "VA": -5, "WV": -5,
    "AL": -6, "AR": -6, "IL": -6, "IA": -6, "KS": -6, "LA": -6, "MN": -6, "MS": -6, "MO": -6, "NE": -6, "ND": -6,
    "OK": -6, "SD": -6, "TN": -6, "TX": -6, "WI": -6, "CO": -7, "ID": -7, "MT": -7, "NM": -7, "UT": -7, "WY": -7,
    "AZ": -7, "CA": -8, "NV": -8, "OR": -8, "WA": -8, "AK": -9, "HI": -10, "PR": -4, "VI": -4, "GU": 10,
}
NO_DST = ["AZ", "HI", "PR", "VI", "GU"]

PLANE_ICON = [
    ".......#.......",
    "......###......",
    "......###......",
    "......###......",
    ".....#####.....",
    "...#########...",
    ".#############.",
    "###############",
    "......###......",
    "......###......",
    "......###......",
    ".....#####.....",
    "....#######....",
    "......###......",
]

# ---------- text and number helpers ----------

def upper(s):
    out = ""
    for ch in str(s).upper().elems():
        ch = FOLD.get(ch, ch)
        out += ch if ord(ch) < 128 else ""
    return out.strip()

def commas(n):
    s = str(int(n))
    out = ""
    for i, ch in enumerate(s.elems()):
        if i > 0 and (len(s) - i) % 3 == 0:
            out += ","
        out += ch
    return out

def compass(b):
    return COMPASS[int((b + 11.25) // 22.5) % 16]

def norm360(b):
    return b - 360.0 * math.floor(b / 360.0)

def tw(c, t, f):
    return c.text_width(t, f)

def fit(c, t, fonts, w):
    # first font the whole text fits in, else the last font cut to fit
    for f in fonts:
        if tw(c, t, f) <= w:
            return t, f
    f = fonts[-1]
    for k in range(len(t), 0, -1):
        if tw(c, t[:k].rstrip(), f) <= w:
            return t[:k].rstrip(), f
    return "", f

def deg(c, x, y, col):
    c.pixel(x + 1, y, col)
    c.pixel(x, y + 1, col)
    c.pixel(x + 2, y + 1, col)
    c.pixel(x + 1, y + 2, col)

def frame(c, col):
    # side lines in the page's color so pages don't run together as they scroll
    c.line(0, 0, 0, 31, col)
    c.line(191, 0, 191, 31, col)

def header(c, title, col, right = ""):
    c.text(title, 2, 1, font = "4x5", color = col)
    if right != "":
        c.text(right, 189, 1, font = "4x5", color = GRAY, align = "right")
    c.line(1, 7, 190, 7, DIM)

# ---------- local time ----------

def days_from_civil(y, m, d):
    y = y - 1 if m <= 2 else y
    era = y // 400
    yoe = y - era * 400
    doy = (153 * (m + (-3 if m > 2 else 9)) + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def year_of(days):
    z = days + 719468
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    m = mp + 3 if mp < 10 else mp - 9
    y = yoe + era * 400
    return y + 1 if m <= 2 else y

def nth_sunday(y, m, n):
    d1 = days_from_civil(y, m, 1)
    wd = (d1 + 4) % 7
    return d1 + (7 - wd) % 7 + 7 * (n - 1)

def zone_for(state, lat, lon):
    std = STATE_ZONE.get(state, -5)
    if state == "FL" and lon < -85.0:
        std = -6
    elif state == "TN" and lon > -85.6:
        std = -5
    elif state == "KY" and lon < -86.0:
        std = -6
    elif state == "IN" and lon < -87.0:
        std = -6
    elif state == "MI" and lon < -87.6:
        std = -6
    elif state == "TX" and lon < -104.9:
        std = -7
    elif (state == "ND" and lon < -101.0) or (state == "SD" and lon < -100.5) or (state in ["NE", "KS"] and lon < -101.5):
        std = -7
    elif state == "ID" and lat > 45.6:
        std = -8
    elif state == "OR" and lon > -117.6 and lat < 44.5:
        std = -7
    return [std * 3600, state not in NO_DST]

def offset_at(zone, unix):
    std, dst = zone[0], zone[1]
    if not dst:
        return std
    y = year_of((unix + std) // 86400)
    start = nth_sunday(y, 3, 2) * 86400 + 2 * 3600 - std
    end = nth_sunday(y, 11, 1) * 86400 + 2 * 3600 - (std + 3600)
    return std + 3600 if unix >= start and unix < end else std

def clock(unix, zone, ampm = True):
    m = ((unix + offset_at(zone, unix)) // 60) % 1440
    h = m // 60
    h12 = h % 12
    t = str(12 if h12 == 0 else h12) + ":" + ("0" if m % 60 < 10 else "") + str(m % 60)
    return t + ((" AM" if h < 12 else " PM") if ampm else "")

# ---------- data ----------

def where(ctx):
    z = str(ctx.inputs.get("zip", DEFAULT_ZIP)).strip()
    if z == "":
        z = DEFAULT_ZIP
    if len(z) != 5 or not z.isdigit():
        return None
    r = http.get("https://api.zippopotam.us/us/" + z, ttl_seconds = 86400)
    if r["status_code"] != 200 or type(r["json"]) != "dict":
        return None
    places = r["json"].get("places") or []
    if len(places) == 0:
        return None
    p = places[0]
    lat = float(p["latitude"])
    lon = float(p["longitude"])
    state = upper(p.get("state abbreviation") or "")
    return {"lat": lat, "lon": lon, "town": upper(p.get("place name") or ""), "zone": zone_for(state, lat, lon)}

AIRPORT_DROP = ["RGNL", "REGIONAL", "CNTY", "COUNTY", "AIRPORT", "ARPT", "INTL", "INTERNATIONAL", "EXEC", "MUNI",
                "MUNICIPAL", "MEMORIAL", "MEML", "FLD", "AIRPARK", "ARPK", "NAS", "AAF", "AFB", "JETPORT"]

def clean_name(n):
    words = [x for x in n.split(" ") if x != "" and x not in AIRPORT_DROP]
    return " ".join(words)

def airport_name(site, shared):
    # "Manteo/Dare Cnty" -> MANTEO, "First Flight Airport" -> FIRST FLIGHT; when a city has more than one
    # airport, the airport's own name: "Phoenix/Deer Valley" -> DEER VALLEY
    parts = upper(site).split("/")
    city = clean_name(parts[0])
    if len(parts) > 1 and city in shared:
        # an airport's own name keeps FIELD: "Dallas/Love Fld" -> LOVE FIELD
        own = clean_name(parts[1].replace(" FLD", " FIELD"))
        if own != "":
            return own
    return city if city != "" else upper(site)

def airports(w):
    # airports with a weather station within reach of the 50-mile circle, from aviationweather.gov
    # the circle plus about 25 miles, so planes near its edge still find their airport
    dlon = 1.25 / max(0.3, math.cos(math.radians(w["lat"])))
    url = "https://aviationweather.gov/api/data/stationinfo?bbox=%f,%f,%f,%f&format=json" % (
        w["lat"] - 1.25, w["lon"] - dlon, w["lat"] + 1.25, w["lon"] + dlon)
    r = http.get(url, ttl_seconds = 86400)
    if r["status_code"] != 200 or type(r["json"]) != "list":
        return []
    coslat = math.cos(math.radians(w["lat"]))
    good = [a for a in r["json"] if type(a) == "dict" and a.get("faaId") and "METAR" in (a.get("siteType") or [])]
    seen = {}
    for a in good:
        city = clean_name(upper(a.get("site") or "").split("/")[0])
        seen[city] = seen.get(city, 0) + 1
    shared = [k for k, v in seen.items() if v > 1]
    out = []
    for a in good:
        out.append({
            "name": airport_name(a.get("site") or "", shared),
            "code": upper(a.get("faaId")),
            "big": "TAF" in (a.get("siteType") or []),
            "elev": float(a.get("elev") or 0) * 3.281,
            "x": (float(a["lon"]) - w["lon"]) * 69.17 * coslat,
            "y": (float(a["lat"]) - w["lat"]) * 69.17,
        })
    return out

def angle_off(track, fx, fy, tx, ty):
    # how far the bearing from (fx, fy) to (tx, ty) is from the track, 0-180
    b = norm360(math.degrees(math.atan2(tx - fx, ty - fy)))
    d = abs(b - track) % 360.0
    return 360.0 - d if d > 180.0 else d

def airport_for(p, aps):
    # landing: an airport ahead of a descending plane within gliding reach; departing: one behind
    # a climbing plane; near: low and level close to a field
    if p["alt_ft"] >= 10000 or len(aps) == 0:
        return None
    # airliners go by their own route when it's known; otherwise only on short final or just after takeoff
    rt = p.get("route")
    if p["kind"] == "AIRLINE" and rt != None and rt["from"] != "" and rt["to"] != "":
        return None
    if p["kind"] == "AIRLINE" and rt != None and ((p["rate"] <= -300 and rt["to"] != "") or (p["rate"] >= 300 and rt["from"] != "")):
        return None
    trk = heading_deg(p)
    best = None
    for a in aps:
        # airliners use airports big enough to have a terminal forecast
        if p["kind"] == "AIRLINE" and not a["big"]:
            continue
        d = math.sqrt((a["x"] - p["x"]) * (a["x"] - p["x"]) + (a["y"] - p["y"]) * (a["y"] - p["y"]))
        h = p["alt_ft"] - a["elev"]    # height above the field
        if h < -200:
            continue
        if p["rate"] <= -300:
            # close enough to glide in, and not so high it couldn't get down in time
            ok = d <= h / 250.0 + 6.0 and h <= d * 450.0 + 1500.0 and (d < 3.0 or angle_off(trk, p["x"], p["y"], a["x"], a["y"]) <= 40.0)
            how = "LANDING "
        elif p["rate"] >= 300:
            ok = d <= h / 250.0 + 6.0 and h <= d * 1000.0 + 1500.0 and (d < 3.0 or angle_off(trk, a["x"], a["y"], p["x"], p["y"]) <= 40.0)
            how = "FROM "
        else:
            ok = d <= 4.0 and h < 2500
            how = "NEAR "
        if ok and (best == None or d < best[0]):
            best = (d, how, a)
    return None if best == None else {"how": best[1], "name": best[2]["name"], "code": best[2]["code"]}

def route(call):
    r = http.get("https://api.adsbdb.com/v0/callsign/" + call, ttl_seconds = 21600)
    if r["status_code"] != 200 or type(r["json"]) != "dict":
        return None
    resp = r["json"].get("response")
    fr = resp.get("flightroute") if type(resp) == "dict" else None
    if type(fr) != "dict":
        return None
    o = fr.get("origin") or {}
    d = fr.get("destination") or {}
    return {
        "from": upper(o.get("municipality") or o.get("iata_code") or ""),
        "to": upper(d.get("municipality") or d.get("iata_code") or ""),
        "from_code": upper(o.get("iata_code") or ""),
        "to_code": upper(d.get("iata_code") or ""),
        "intl": (o.get("country_iso_name") or "US") != "US" or (d.get("country_iso_name") or "US") != "US",
        "from_abroad": (o.get("country_iso_name") or "US") != "US",
        "to_abroad": (d.get("country_iso_name") or "US") != "US",
        "to_country": upper(d.get("country_name") or ""),
        "from_ll": (float(o.get("latitude") or 0), float(o.get("longitude") or 0)),
        "to_ll": (float(d.get("latitude") or 0), float(d.get("longitude") or 0)),
    }

def is_airline_call(call):
    if len(call) < 4 or not call[:3].isalpha() or not call[3].isdigit():
        return False
    return call[3:].isalnum()

def kind_of(p):
    t = p["type"]
    pre = p["call"][:3]
    if p["mil"] or (is_airline_call(p["call"]) and pre in MIL_PREFIX):
        return "MIL"
    if p["cat"] == "A7" or t in HELI_TYPES:
        return "HELI"
    if t in BIZ_TYPES or (is_airline_call(p["call"]) and pre in PRIVATE_FLEETS):
        return "BIZJET"
    if is_airline_call(p["call"]) and (pre in AIRLINES or p["cat"] in ["A3", "A4", "A5", ""] or t in WIDE):
        return "AIRLINE"
    if p["cat"] in ["A3", "A4", "A5"] or t in WIDE:
        return "AIRLINE"
    if t in TYPES:
        return "SMALL"
    if p["cat"] == "A2":
        return "BIZJET"
    return "SMALL"

def sky(ctx):
    w = where(ctx)
    if w == None:
        return None
    r = http.get("https://api.adsb.lol/v2/point/%f/%f/%d" % (w["lat"], w["lon"], RADIUS_NM), ttl_seconds = 60)
    lookups = LOOKUPS
    ac = r["json"].get("ac") if r["status_code"] == 200 and type(r["json"]) == "dict" else None
    if ac == None:
        # adsb.lol blips now and then; adsb.fi serves the same readsb records (list under "aircraft").
        # One route lookup fewer keeps the render inside the 8-request limit.
        r = http.get("https://opendata.adsb.fi/api/v2/lat/%f/lon/%f/dist/%d" % (w["lat"], w["lon"], RADIUS_NM), ttl_seconds = 60)
        if r["status_code"] != 200 or type(r["json"]) != "dict" or r["json"].get("aircraft") == None:
            return None
        ac = r["json"]["aircraft"]
        lookups = LOOKUPS - 1
    now = ctx.now.unix
    coslat = math.cos(math.radians(w["lat"]))
    planes = []
    for a in ac:
        alt = a.get("alt_baro")
        if a.get("lat") == None or a.get("lon") == None or type(alt) not in ["int", "float"] or alt < 100:
            continue
        gs = float(a.get("gs") or 0)
        trk = float(a.get("track") or a.get("true_heading") or 0)
        x = (float(a["lon"]) - w["lon"]) * 69.17 * coslat
        y = (float(a["lat"]) - w["lat"]) * 69.17
        v = gs * 1.15078 / 60.0
        vx = v * math.sin(math.radians(trk))
        vy = v * math.cos(math.radians(trk))
        t = 0.0
        if v > 0.5:
            t = max(0.0, -(x * vx + y * vy) / (vx * vx + vy * vy))
        if math.sqrt(x * x + y * y) > RADIUS_MI:
            continue
        cx = x + vx * t
        cy = y + vy * t
        cd = math.sqrt(cx * cx + cy * cy)
        p = {
            "call": upper(a.get("flight") or ""),
            "reg": upper(a.get("r") or ""),
            "type": upper(a.get("t") or ""),
            "alt": int(alt) if alt < 10000 else int((alt + 50) // 100 * 100),
            "alt_ft": float(alt),
            "mph": int(gs * 1.15078 + 0.5),
            "cat": a.get("category") or "",
            "mil": (int(a.get("dbFlags") or 0) & 1) == 1,
            "squawk": str(a.get("squawk") or ""),
            "rate": int(a.get("baro_rate") or a.get("geom_rate") or 0),
            "x": x, "y": y, "vx": vx, "vy": vy,
            "ll": (float(a["lat"]), float(a["lon"])),
            "now_mi": math.sqrt(x * x + y * y),
            "now_dir": compass(norm360(math.degrees(math.atan2(x, y)))),
            "t": t,
            "pass_unix": now + int(t * 60.0),
            "pass_mi": cd,
            "look": compass(norm360(math.degrees(math.atan2(cx, cy)))),
            "elev": math.degrees(math.atan2(float(alt), max(cd, 0.05) * 5280.0)),
        }
        p["kind"] = kind_of(p)
        planes.append(p)

    visible = [p for p in planes if p["elev"] >= MIN_ELEV and p["pass_mi"] <= MAX_PASS_MI]
    hero = sorted([p for p in visible if p["t"] <= NEXT_MIN], key = lambda p: p["t"])
    passes = sorted([p for p in visible if p["t"] <= PASSES_MIN], key = lambda p: p["t"])
    hero = hero[0] if len(hero) > 0 else None

    over = sorted([p for p in planes if p["kind"] == "AIRLINE" and p != hero], key = lambda p: p["now_mi"])[:3]
    low = sorted([p for p in planes if p["alt_ft"] < 12000 and p["kind"] in ["AIRLINE", "BIZJET"] and
                  (p["rate"] <= -400 or p["rate"] >= 400) and is_airline_call(p["call"])], key = lambda p: p["now_mi"])[:2]

    # route lookups, in a fixed order so every page of a render asks for the same ones
    want = []
    for p in ([hero] if hero != None else []) + over + low:
        if is_airline_call(p["call"]) and p["call"] not in want:
            want.append(p["call"])
    routes = {}
    for call in want[:lookups]:
        routes[call] = route(call)
    for p in planes:
        rt = routes.get(p["call"])
        if rt != None and plausible(p, rt):
            p["route"] = rt
    aps = airports(w)
    for p in planes:
        rt = routes.get(p["call"])
        if p.get("route") == None and rt != None and p["kind"] == "AIRLINE":
            p["route"] = half_route(p, rt)
        p["airport"] = airport_for(p, aps)
        fill_route(p)
    return {"where": w, "planes": planes, "hero": hero, "passes": passes, "over": over, "low": low, "now": now}

def miles(a, b):
    la1 = math.radians(a[0])
    la2 = math.radians(b[0])
    dl = math.radians(b[1] - a[1])
    h = math.sin((la2 - la1) / 2) * math.sin((la2 - la1) / 2) + math.cos(la1) * math.cos(la2) * math.sin(dl / 2) * math.sin(dl / 2)
    return 7917.5 * math.asin(min(1.0, math.sqrt(h)))

def bearing(a, b):
    la1 = math.radians(a[0])
    la2 = math.radians(b[0])
    dl = math.radians(b[1] - a[1])
    y = math.sin(dl) * math.cos(la2)
    x = math.cos(la1) * math.sin(la2) - math.sin(la1) * math.cos(la2) * math.cos(dl)
    return norm360(math.degrees(math.atan2(y, x)))

def turn(a, b):
    d = abs(a - b) % 360.0
    return 360.0 - d if d > 180.0 else d

def half_route(p, rt):
    # flight numbers often cover several legs, so the stored first and last airports can both be
    # wrong for this leg; keep whichever end the plane's heading agrees with
    if rt["from"] == "" or rt["to"] == "" or rt["from_ll"] == (0.0, 0.0) or rt["to_ll"] == (0.0, 0.0):
        return None
    trk = heading_deg(p)
    to_ok = turn(bearing(p["ll"], rt["to_ll"]), trk) <= 25.0 and miles(p["ll"], rt["to_ll"]) > 15.0
    from_ok = turn(bearing(p["ll"], rt["from_ll"]), trk + 180.0) <= 25.0 and miles(p["ll"], rt["from_ll"]) > 15.0
    if p["alt_ft"] < 10000 and p["rate"] <= -400 and miles(p["ll"], rt["to_ll"]) > 60.0:
        to_ok = False
    if p["alt_ft"] < 10000 and p["rate"] >= 400 and miles(p["ll"], rt["from_ll"]) > 60.0:
        from_ok = False
    if not to_ok and not from_ok:
        return None
    return {
        "from": rt["from"] if from_ok else "", "from_code": rt["from_code"] if from_ok else "",
        "to": rt["to"] if to_ok else "", "to_code": rt["to_code"] if to_ok else "",
        "intl": (from_ok and rt["from_abroad"]) or (to_ok and rt["to_abroad"]),
        "from_ll": rt["from_ll"], "to_ll": rt["to_ll"], "to_country": rt["to_country"],
        "from_abroad": rt["from_abroad"], "to_abroad": rt["to_abroad"],
    }

def fill_route(p):
    # an airliner climbing out of or coming into a nearby airport supplies the missing end
    ap = p["airport"]
    if p["kind"] != "AIRLINE" or ap == None or ap["how"] == "NEAR ":
        return
    rt = p.get("route")
    if rt == None:
        rt = {"from": "", "from_code": "", "to": "", "to_code": "", "intl": False}
    rt = dict(rt)
    if ap["how"] == "FROM " and rt["from"] == "":
        rt["from"] = ap["name"]
        rt["from_code"] = ap["code"]
    elif ap["how"] == "LANDING " and rt["to"] == "":
        rt["to"] = ap["name"]
        rt["to_code"] = ap["code"]
    p["route"] = rt

def plausible(p, rt):
    # routes are looked up by callsign, and numbers get reused: keep a route only when the plane
    # is roughly on the way between its two airports, and low planes near the right end of it
    if rt["from"] == "" or rt["to"] == "" or p["kind"] not in ["AIRLINE", "MIL"]:
        return False
    if rt["from_ll"] == (0.0, 0.0) or rt["to_ll"] == (0.0, 0.0):
        return False
    a = miles(rt["from_ll"], p["ll"])
    b = miles(p["ll"], rt["to_ll"])
    if a + b > miles(rt["from_ll"], rt["to_ll"]) * 1.25 + 60.0:
        return False
    if p["alt_ft"] < 10000 and p["rate"] <= -400 and b > 60.0:
        return False
    if p["alt_ft"] < 10000 and p["rate"] >= 400 and a > 60.0:
        return False
    return True

# ---------- naming ----------

def flight_number(call):
    num = call[3:]
    for _ in range(len(num)):
        if len(num) > 1 and num[0] == "0":
            num = num[1:]
    return num

def name_of(p):
    call = p["call"]
    if is_airline_call(call) and call[:3] in AIRLINES:
        return AIRLINES[call[:3]] + " " + flight_number(call)
    if call != "":
        return call
    return p["reg"] if p["reg"] != "" else "UNKNOWN"

def type_of(p):
    # plain words when the type code isn't one we have a name for
    return TYPES.get(p["type"]) or what_of(p)

def short_type(p):
    t = type_of(p)
    return SHORT.get(t, t)

def what_of(p):
    # plain words when there's no route to show
    return {"SMALL": "PRIVATE PLANE", "BIZJET": "PRIVATE JET", "HELI": "HELICOPTER", "MIL": "MILITARY", "AIRLINE": "AIRLINER"}[p["kind"]]

# island capitals read better as the island
CITY_NAMES = {
    "CHARLOTTE AMALIE": "ST THOMAS", "CHRISTIANSTED": "ST CROIX", "PHILIPSBURG": "ST MAARTEN", "BASSETERRE": "ST KITTS",
    "VIEUX FORT": "ST LUCIA", "CASTRIES": "ST LUCIA", "ORANJESTAD": "ARUBA", "WILLEMSTAD": "CURACAO",
    "KRALENDIJK": "BONAIRE", "BRIDGETOWN": "BARBADOS", "PROVIDENCIALES": "TURKS AND CAICOS",
    "SAINT JOHN'S": "ANTIGUA", "ST. JOHN'S": "ANTIGUA",
}

def city(n):
    n = CITY_NAMES.get(n, n)
    for a, b in [("SAINT ", "ST "), ("ST. ", "ST "), ("FORT ", "FT "), ("MOUNT ", "MT ")]:
        if n.startswith(a):
            n = b + n[len(a):]
    return n

def draw_route(c, p, x, y, w, fonts, col):
    # FROM -> TO with a drawn arrow: full cities in the first font that fits, then a narrow font,
    # then airport codes; y is the top of a 7-pixel row
    rt = p["route"]
    a = city(rt["from"])
    b = city(rt["to"])
    if a == "" or b == "":
        one = ("TO " + b) if a == "" else ("FROM " + a)
        code = ("TO " + rt["to_code"]) if a == "" else ("FROM " + rt["from_code"])
        for t, f in [(one, ff) for ff in fonts + ["3x7"]] + [(code, fonts[-1])]:
            if tw(c, t, f) <= w:
                c.text(t, x, y + 1 if f == "4x5" else y, font = f, color = col)
                return
        t, f = fit(c, one, fonts, w)
        c.text(t, x, y + 1 if f == "4x5" else y, font = f, color = col)
        return
    tries = [(a, b, f) for f in fonts + ["3x7"]]
    if rt["from_code"] != "" and rt["to_code"] != "":
        tries.append((rt["from_code"], rt["to_code"], fonts[-1]))
    for ta, tb, f in tries:
        aw = 6 if f == "5x7" else 5
        if tw(c, ta, f) + 2 + aw + 2 + tw(c, tb, f) <= w:
            ty = y + 1 if f == "4x5" else y
            c.text(ta, x, ty, font = f, color = col)
            ax = x + tw(c, ta, f) + 2
            c.line(ax, y + 3, ax + aw - 1, y + 3, GRAY)
            c.line(ax + aw - 2, y + 2, ax + aw - 2, y + 4, GRAY)
            c.text(tb, ax + aw + 2, ty, font = f, color = col)
            return
    t, f = fit(c, a + " TO " + b, fonts, w)
    c.text(t, x, y + 1 if f == "4x5" else y, font = f, color = col)

def route_text(c, p, w, fonts):
    rt = p.get("route")
    if rt == None:
        if p["kind"] == "AIRLINE":
            bound = ["NORTHBOUND", "EASTBOUND", "SOUTHBOUND", "WESTBOUND"][int((heading_deg(p) + 45.0) // 90.0) % 4]
            for t in [bound + "  " + short_type(p), bound + " " + short_type(p), short_type(p) + " " + bound[:-5]]:
                if tw(c, t, fonts[0]) <= w:
                    return t, fonts[0]
            return fit(c, bound + " " + short_type(p), fonts, w)
        return fit(c, what_of(p), fonts, w)
    full = rt["from"] + " TO " + rt["to"]
    for f in fonts:
        if tw(c, full, f) <= w:
            return full, f
    if rt["from_code"] != "" and rt["to_code"] != "":
        return fit(c, rt["from_code"] + " TO " + rt["to_code"], fonts, w)
    return fit(c, full, fonts, w)

def in_min(p):
    m = int(p["t"] + 0.5)
    return "NOW" if m < 1 else "IN " + str(m) + " MIN"

def heading_deg(p):
    return norm360(math.degrees(math.atan2(p["vx"], p["vy"])))

# ---------- the sky dial ----------

def az_el(p, tau):
    px = p["x"] + p["vx"] * tau
    py = p["y"] + p["vy"] * tau
    d = math.sqrt(px * px + py * py)
    return norm360(math.degrees(math.atan2(px, py))), math.degrees(math.atan2(p["alt_ft"], max(d, 0.05) * 5280.0))

def dot_pos(cx, cy, r, az, el):
    rr = min(r - 2.5, r * max(0.0, min(1.0, 1.0 - el / 90.0)))    # keep paths and arrowheads inside the ring
    return int(cx + rr * math.sin(math.radians(az)) + 0.5), int(cy - rr * math.cos(math.radians(az)) + 0.5)

def dial(c, cx, cy, r):
    # circle = horizon, centre = straight up
    c.circle(cx, cy, r, DIAL)
    for az, letter in [(0, "N"), (90, "E"), (180, "S"), (270, "W")]:
        lx = cx + (r - 5) * math.sin(math.radians(az))
        ly = cy - (r - 5) * math.cos(math.radians(az))
        c.text(letter, int(lx + 0.5), int(ly + 0.5) - 2, font = "picopixel", color = LABEL, align = "center")
    c.pixel(cx, cy, "#5A6070")

def head(c, x, y, dx, dy, ln, col):
    for sgn in [-1.0, 1.0]:
        a = math.radians(145.0 * sgn)
        hx = dx * math.cos(a) - dy * math.sin(a)
        hy = dx * math.sin(a) + dy * math.cos(a)
        c.line(x, y, int(x + hx * ln + 0.5), int(y + hy * ln + 0.5), color = col)

def path(c, cx, cy, r, p, col, trail):
    # the plane's track across the sky: already flown dim, still to come in its trail color,
    # an arrowhead at the far end, a dot where it passes closest
    t0 = p["t"] - 6.0
    t1 = p["t"] + 5.0
    pts = []
    past = []
    for k in range(45):
        tau = t0 + (t1 - t0) * k / 44.0
        az, el = az_el(p, tau)
        if el < 3.0:
            continue
        pts.append(dot_pos(cx, cy, r, az, el))
        past.append(tau < 0.0)
    for i in range(1, len(pts)):
        c.line(pts[i - 1][0], pts[i - 1][1], pts[i][0], pts[i][1], color = "#262626" if past[i] else trail)
    if len(pts) >= 2:
        ex, ey = pts[-1]
        bx, by = pts[max(0, len(pts) - 5)]
        dx = float(ex - bx)
        dy = float(ey - by)
        d = math.sqrt(dx * dx + dy * dy)
        if d > 0.1:
            head(c, ex, ey, dx / d, dy / d, 3.0, col)
    az, el = az_el(p, 0.0)
    if el >= 3.0 and p["t"] > 0.3:
        nx, ny = dot_pos(cx, cy, r, az, el)
        c.pixel(nx, ny, WHITE)
    az, el = az_el(p, p["t"])
    x, y = dot_pos(cx, cy, r, az, el)
    c.fill_circle(x, y, 1, col)

def mini_arrow(c, x, y, p, col):
    # 7 px arrow centred on (x, y) pointing the way the plane is flying (up = north)
    b = math.radians(heading_deg(p))
    dx = math.sin(b)
    dy = -math.cos(b)
    tx = int(x + dx * 3.0 + 0.5)
    ty = int(y + dy * 3.0 + 0.5)
    c.line(int(x - dx * 3.0 + 0.5), int(y - dy * 3.0 + 0.5), tx, ty, color = col)
    head(c, tx, ty, dx, dy, 2.5, col)

def all_dots(c, cx, cy, r, planes):
    # every plane above 3 degrees, where it is now
    for p in planes:
        az, el = az_el(p, 0.0)
        if el >= 3.0:
            x, y = dot_pos(cx, cy, r, az, el)
            c.pixel(x, y, KIND_COL[p["kind"]])

# ---------- pages ----------

def unavailable(c, why):
    c.fill("#000000")
    draw_icon(c, 4, 9, SKY)
    c.text("SKY WATCH", 26, 6, font = "7x10", color = SKY)
    c.text(why, 26, 21, font = "4x5", color = GRAY)
    frame(c, SKY)

def get_sky(c, ctx):
    s = sky(ctx)
    if s == None:
        z = str(ctx.inputs.get("zip", DEFAULT_ZIP)).strip()
        unavailable(c, "CHECK THE ZIP CODE" if where(ctx) == None and z != "" else "AIRCRAFT DATA UNAVAILABLE")
    return s

def draw_icon(c, x, y, col):
    for j, row in enumerate(PLANE_ICON):
        for i, ch in enumerate(row.elems()):
            if ch == "#":
                c.pixel(x + i, y + j, col)

def intro(c, ctx):
    c.fill("#000000")
    s = get_sky(c, ctx)
    if s == None:
        return
    draw_icon(c, 4, 9, SKY)
    c.text("SKY WATCH", 26, 1, font = "7x10", color = SKY)
    c.text(s["where"]["town"], 189, 1, font = "4x5", color = GRAY, align = "right")
    n = len(s["planes"])
    c.text(str(n) + " AIRCRAFT UP WITHIN " + str(RADIUS_MI) + " MI", 26, 14, font = "4x5", color = SOFT)
    p = s["hero"]
    if p == None:
        c.text("NONE HIGH ENOUGH TO SEE IN " + str(int(NEXT_MIN)) + " MIN", 26, 23, font = "4x5", color = GRAY)
    else:
        lead = "NEXT " + clock(p["pass_unix"], s["where"]["zone"]) + "  " + p["look"] + " " + str(int(p["elev"] + 0.5))
        f = "5x7" if tw(c, lead, "5x7") + 5 + tw(c, "UP", "5x7") <= 189 - 26 else "4x5"
        y = 22 if f == "5x7" else 23
        c.text(lead, 26, y, font = f, color = GOLD)
        lw = tw(c, lead, f)
        deg(c, 26 + lw + 1, y, GOLD)
        c.text("UP", 26 + lw + 5, y, font = f, color = GOLD)
    frame(c, SKY)

def next_plane(c, ctx):
    c.fill("#000000")
    s = get_sky(c, ctx)
    if s == None:
        return
    p = s["hero"]
    dial(c, 16, 16, 15)
    if p == None:
        all_dots(c, 16, 16, 15, s["planes"])
        c.text("NEXT PLANE YOU CAN SEE", 38, 4, font = "4x5", color = GOLD)
        c.text("NONE HIGH ENOUGH IN " + str(int(NEXT_MIN)) + " MIN", 38, 13, font = "4x5", color = SOFT)
        c.text("DOTS = WHERE PLANES ARE NOW", 38, 22, font = "4x5", color = GRAY)
        frame(c, GOLD)
        return
    path(c, 16, 16, 15, p, GOLD, "#7A6420")
    # direction and height, big
    x = 36
    c.text(p["look"], x, 1, font = "10x16", color = GOLD)
    w = tw(c, p["look"], "10x16")
    e = str(int(p["elev"] + 0.5))
    c.text(e, x + w + 3, 1, font = "7x10", color = WHITE)
    ew = tw(c, e, "7x10")
    deg(c, x + w + 4 + ew, 1, WHITE)
    c.text("UP", x + w + 3, 13, font = "4x5", color = GRAY)
    x2 = x + w + 3 + max(ew + 5, 12) + 6
    c.line(x2 - 3, 1, x2 - 3, 21, DIM)
    # when, with the way it's heading
    tm = clock(p["pass_unix"], s["where"]["zone"])
    c.text(tm, x2, 1, font = "4x5", color = WHITE)
    ax = x2 + tw(c, tm, "4x5") + 6
    mini_arrow(c, ax, 3, p, KIND_COL[p["kind"]])
    c.text(in_min(p), ax + 6, 1, font = "4x5", color = GRAY)
    n, f = fit(c, name_of(p), ["5x7", "4x5"], 189 - x2)
    c.text(n, x2, 8, font = f, color = KIND_COL[p["kind"]])
    # the altitude always shows whole; the type shortens or drops to make room
    alt = commas(p["alt"]) + " FT"
    t2 = alt
    for t in [type_of(p), short_type(p)]:
        if t2 == alt and tw(c, t + "  " + alt, "4x5") <= 189 - x2:
            t2 = t + "  " + alt
    c.text(t2, x2, 16, font = "4x5", color = GRAY)
    # where it's flying, spelled out
    c.line(36, 22, 189, 22, "#1E1E1E")
    if p.get("route") != None:
        draw_route(c, p, 36, 24, 189 - 36, ["5x7", "4x5"], SOFT)
    else:
        mi = int(p["pass_mi"] + 0.5)
        near = "PASSES OVERHEAD" if mi < 1 else "PASSES " + str(mi) + " MI AWAY"
        # the type line above already says what it is when the type isn't known
        lead = "" if p["kind"] == "AIRLINE" or p["type"] not in TYPES else what_of(p) + " - "
        rt, f = fit(c, lead + near, ["5x7", "4x5"], 189 - 36)
        c.text(rt, 36, 24 if f == "5x7" else 25, font = f, color = SOFT)
    frame(c, GOLD)

def next_passes(c, ctx):
    c.fill("#000000")
    s = get_sky(c, ctx)
    if s == None:
        return
    # a plain dial (N only) with each pass as a dot where it's highest and a short contrail behind it
    c.circle(16, 16, 15, DIAL)
    c.pixel(16, 16, "#5A6070")
    ps = s["passes"][:3]
    for i in range(len(ps) - 1, -1, -1):
        p = ps[i]
        az, el = az_el(p, p["t"])
        x, y = dot_pos(16, 16, 15, az, el)
        b = math.radians(heading_deg(p))
        c.line(x, y, int(x - math.sin(b) * 5.0 + 0.5), int(y + math.cos(b) * 5.0 + 0.5), color = PASS_TRAIL[i])
        c.fill_circle(x, y, 1, PASS_COLS[i])
    c.text("N", 16, 3, font = "picopixel", color = LABEL, align = "center")
    c.text("NEXT PASSES", 38, 1, font = "4x5", color = GOLD)
    c.text("NEXT " + str(int(PASSES_MIN)) + " MIN", 189, 1, font = "4x5", color = GRAY, align = "right")
    if len(ps) == 0:
        all_dots(c, 16, 16, 15, s["planes"])
        c.text("NONE HIGH ENOUGH TO SEE", 38, 12, font = "5x7", color = SOFT)
        c.text("DOTS = WHERE PLANES ARE NOW", 38, 22, font = "4x5", color = GRAY)
        frame(c, GOLD)
        return
    for i, p in enumerate(ps):
        y = 9 + i * 8
        c.text(clock(p["pass_unix"], s["where"]["zone"], False), 38, y + 1, font = "4x5", color = WHITE)
        n, f = fit(c, name_of(p), ["4x5"], 82)
        c.text(n, 63, y + 1, font = f, color = PASS_COLS[i])
        mini_arrow(c, 151, y + 3, p, PASS_COLS[i])
        lt = p["look"] + " " + str(int(p["elev"] + 0.5))
        c.text(lt, 185, y + 1, font = "4x5", color = SOFT, align = "right")
        deg(c, 186, y + 1, SOFT)
    frame(c, GOLD)

def flying_over(c, ctx):
    # where the nearest airline flights are going
    c.fill("#000000")
    s = get_sky(c, ctx)
    if s == None:
        return
    header(c, "WHERE THEY'RE GOING", SKY, "NEAREST FLIGHTS")
    ps = s["over"]
    if len(ps) == 0:
        c.text("NO AIRLINE FLIGHTS NEARBY", 2, 16, font = "5x7", color = SOFT)
        frame(c, SKY)
        return
    for i, p in enumerate(ps):
        y = 9 + i * 8
        mini_arrow(c, 185, y + 3, p, SKY)
        col2 = min(74, 2 + max([tw(c, name_of(q), "4x5") for q in ps]) + 5)
        n, f = fit(c, name_of(p), ["4x5"], col2 - 6)
        c.text(n, 2, y + 1, font = f, color = SKY)
        rel = str(max(1, int(p["now_mi"] + 0.5))) + " " + ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][int((math.degrees(math.atan2(p["x"], p["y"])) + 382.5) // 45) % 8]
        c.text(rel, 178, y + 1, font = "4x5", color = GRAY, align = "right")
        rw = 178 - col2 - tw(c, rel, "4x5") - 6
        if p.get("route") != None:
            draw_route(c, p, col2, y, rw, ["4x5"], WHITE)
        else:
            rt, f = route_text(c, p, rw, ["4x5"])
            c.text(rt, col2, y + 1, font = f, color = WHITE)
    frame(c, SKY)

def down_low(c, ctx):
    # planes under 10,000 ft: airliners landing or climbing out, then the nearest small planes
    c.fill("#000000")
    s = get_sky(c, ctx)
    if s == None:
        return
    header(c, "DOWN LOW", GREEN, "UNDER 10,000 FT")
    # planes at an airport first, then airliners with a route, then the nearest of the rest
    low = [p for p in s["planes"] if p["alt_ft"] < 10000]
    at = sorted([p for p in low if p["airport"] != None], key = lambda p: p["now_mi"])
    rt_rows = [p for p in s["low"] if p["alt_ft"] < 10000 and p not in at]
    rest = sorted([p for p in low if p not in at and p not in rt_rows], key = lambda p: p["now_mi"])
    rows = (at + rt_rows + rest)[:3]
    if len(rows) == 0:
        c.text("NOTHING FLYING LOW NEARBY", 2, 16, font = "5x7", color = SOFT)
        frame(c, GREEN)
        return
    # the second column starts just past the widest name
    col2 = min(74, 2 + max([tw(c, name_of(p), "4x5") for p in rows]) + 6)
    for i, p in enumerate(rows):
        y = 9 + i * 8
        rt = p.get("route")
        ap = p["airport"]
        whats = []
        wc = GOLD
        if ap != None:
            whats = [ap["how"] + ap["name"], ap["how"] + ap["code"]]
        elif p["rate"] <= -400:
            if rt != None:
                whats = ["LANDING " + rt["to"], "LANDING " + rt["to_code"]] if rt["to"] != "" else ["LANDING" if p["alt_ft"] < 5000 else "DESCENDING"]
            else:
                whats = ["LANDING" if p["alt_ft"] < 5000 else "DESCENDING"]
        elif p["rate"] >= 400 and p["kind"] != "SMALL":
            if rt != None:
                whats = ["FROM " + rt["from"], "FROM " + rt["from_code"]] if rt["from"] != "" else ["CLIMBING"]
            else:
                whats = ["CLIMBING"]
        else:
            whats = [type_of(p), short_type(p)]
            wc = WHITE
        # keep the whole place name if it fits, giving up the compass direction before the name
        far = commas(p["alt"]) + " FT  " + str(int(p["now_mi"] + 0.5)) + " MI"
        rights = [far + " " + p["now_dir"], far]
        what = ""
        right = rights[0]
        done = False
        for wt in whats:
            for rg in rights:
                if not done and wt.strip() != "" and tw(c, wt, "4x5") <= 189 - tw(c, rg, "4x5") - 5 - col2:
                    what = wt
                    right = rg
                    done = True
        if not done:
            what, _ = fit(c, whats[-1], ["4x5"], 189 - tw(c, right, "4x5") - 5 - col2)
        c.text(right, 189, y + 1, font = "4x5", color = GRAY, align = "right")
        n, f = fit(c, name_of(p), ["4x5"], col2 - 6)
        c.text(n, 2, y + 1, font = f, color = KIND_COL[p["kind"]])
        c.text(what, col2, y + 1, font = "4x5", color = wc)
    frame(c, GREEN)

def why_of(p):
    if p["squawk"] in SQUAWKS:
        return 0, SQUAWKS[p["squawk"]]
    if p["kind"] == "MIL":
        return 1, "MILITARY"
    if p["type"] in JUMBO:
        return 2, "JUMBO JET"
    if p["type"] in WIDE:
        return 3, "WIDE-BODY"
    rt = p.get("route")
    if rt != None and rt["intl"]:
        return 4, "INT'L FLIGHT"
    if p["kind"] == "HELI":
        return 5, "HELICOPTER"
    if p["alt_ft"] >= 41000:
        return 6, "VERY HIGH"
    if p["mph"] >= 620:
        return 7, "VERY FAST"
    return 99, ""

def worth_a_look(c, ctx):
    c.fill("#000000")
    s = get_sky(c, ctx)
    if s == None:
        return
    header(c, "WORTH A LOOK", GOLD, "WITHIN " + str(RADIUS_MI) + " MI")
    ranked = []
    for p in s["planes"]:
        rank, why = why_of(p)
        if rank < 99:
            ranked.append((rank, p["now_mi"], p, why))
    ranked = sorted(ranked, key = lambda r: (r[0], r[1]))[:3]
    if len(ranked) == 0:
        c.text("NOTHING UNUSUAL UP RIGHT NOW", 2, 16, font = "5x7", color = SOFT)
        frame(c, GOLD)
        return
    # the second column starts just past the widest name
    col2 = min(74, 2 + max([tw(c, name_of(r[2]), "4x5") for r in ranked]) + 6)
    for i, (rank, _, p, why) in enumerate(ranked):
        y = 9 + i * 8
        right = str(int(p["now_mi"] + 0.5)) + " MI " + p["now_dir"]
        c.text(right, 189, y + 1, font = "4x5", color = GRAY, align = "right")
        rx = 141
        c.text(why, rx, y + 1, font = "4x5", color = RED if rank == 0 else GOLD, align = "right")
        wx = rx - tw(c, why, "4x5") - 5
        n, f = fit(c, name_of(p), ["4x5"], col2 - 6)
        c.text(n, 2, y + 1, font = f, color = KIND_COL[p["kind"]])
        # longest version of the type that fits whole: 777-300ER, then 777
        t2 = ""
        for t in [type_of(p), short_type(p), short_type(p).split("-")[0].split(" ")[0]]:
            if t != "" and tw(c, t, "4x5") <= wx - col2:
                t2 = t
                break
        f = "4x5"
        c.text(t2, col2, y + 1, font = f, color = WHITE)
    frame(c, GOLD)

def sky_now(c, ctx):
    c.fill("#000000")
    s = get_sky(c, ctx)
    if s == None:
        return
    ps = s["planes"]
    header(c, "IN YOUR SKY NOW", SKY, str(len(ps)) + " AIRCRAFT WITHIN " + str(RADIUS_MI) + " MI")
    # every kind in the sky gets its count: full labels if they fit, then tighter, shorter, smaller numbers
    kinds = [(k, len([p for p in ps if p["kind"] == k])) for k in ["AIRLINE", "SMALL", "BIZJET", "MIL", "HELI"]]
    kinds = [kn for kn in kinds if kn[1] > 0]
    full = {"AIRLINE": "AIRLINE", "SMALL": "SMALL", "BIZJET": "BIZ JET", "MIL": "MILITARY", "HELI": "HELI"}
    short = {"AIRLINE": "AIRLINE", "SMALL": "SMALL", "BIZJET": "BIZJET", "MIL": "MIL", "HELI": "HELI"}
    tiny = {"AIRLINE": "AIRLINE", "SMALL": "SMALL", "BIZJET": "BIZ", "MIL": "MIL", "HELI": "HELI"}
    tiers = [(full, 7, "7x10"), (full, 4, "7x10"), (short, 4, "7x10"), (tiny, 3, "7x10"), (tiny, 3, "5x7")]
    labs, gap, nf = tiers[-1]
    for lb, g, f in tiers:
        total = g * (len(kinds) - 1)
        for k, n in kinds:
            total += tw(c, str(n), f) + 2 + tw(c, lb[k], "4x5")
        if 2 + total <= 188:
            labs, gap, nf = lb, g, f
            break
    x = 2
    for k, n in kinds:
        need = tw(c, str(n), nf) + 2 + tw(c, labs[k], "4x5")
        if x + need > 188:
            break
        c.text(str(n), x, 10 if nf == "7x10" else 11, font = nf, color = KIND_COL[k])
        c.text(labs[k], x + tw(c, str(n), nf) + 2, 13, font = "4x5", color = SOFT)
        x += need + gap
    if len(ps) == 0:
        c.text("A QUIET SKY", 2, 12, font = "5x7", color = SOFT)
    # which way most of the traffic is
    sectors = {}
    for p in ps:
        d = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][int((norm360(math.degrees(math.atan2(p["x"], p["y"]))) + 22.5) // 45) % 8]
        sectors[d] = sectors.get(d, 0) + 1
    if len(sectors) > 0:
        best = sorted(sectors.items(), key = lambda kv: -kv[1])[0]
        c.text("BUSIEST TO THE " + best[0] + ": " + str(best[1]), 2, 25, font = "4x5", color = GRAY)
    up_high = len([p for p in ps if p["alt_ft"] >= 30000])
    c.text(str(up_high) + " ABOVE 30,000 FT", 189, 25, font = "4x5", color = GRAY, align = "right")
    frame(c, SKY)

def whos_flying(c, ctx):
    # airlines in the sky right now, most flights first, from the callsign prefix (no lookups)
    c.fill("#000000")
    s = get_sky(c, ctx)
    if s == None:
        return
    counts = {}
    for p in s["planes"]:
        pre = p["call"][:3]
        if p["kind"] == "AIRLINE" and is_airline_call(p["call"]) and pre in AIRLINES:
            counts[AIRLINES[pre]] = counts.get(AIRLINES[pre], 0) + 1
    top = sorted(counts.items(), key = lambda kv: (-kv[1], kv[0]))[:6]
    header(c, "WHO'S FLYING", SKY, str(len(s["planes"])) + " UP WITHIN " + str(RADIUS_MI) + " MI")
    if len(top) == 0:
        c.text("NO AIRLINE FLIGHTS NEARBY", 2, 16, font = "5x7", color = SOFT)
        frame(c, SKY)
        return
    most = top[0][1]
    for i, (name, n) in enumerate(top):
        x = 2 + (i // 3) * 95
        y = 9 + (i % 3) * 8
        nm, f = fit(c, name, ["4x5"], 52)
        c.text(nm, x, y + 1, font = f, color = WHITE)
        bw = max(2, int(24.0 * n / most + 0.5))
        for k in range(3):
            c.line(x + 55, y + 2 + k, x + 54 + bw, y + 2 + k, SKY)
        c.text(str(n), x + 55 + bw + 3, y + 1, font = "4x5", color = SKY)
    frame(c, SKY)
