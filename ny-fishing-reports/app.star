# New York Fishing Report - Glance 128x32 App

WATERS = {
    "LOWER NIAGARA RIVER": {
        "name": "LWR NIAGARA", "kind": "RIVER", "group": "NIAGARA",
        "lat": 43.25, "lon": -79.06, "site": "", "region": "WESTERN NY",
        "ideal_cfs": None, "high_cfs": None
    },
    "UPPER NIAGARA RIVER": {
        "name": "UPR NIAGARA", "kind": "RIVER", "group": "UPPER_NIAGARA",
        "lat": 42.95, "lon": -78.91, "site": "USGS-04216000", "region": "WESTERN NY",
        "ideal_cfs": (180000.0, 225000.0), "high_cfs": 250000.0
    },
    "LAKE ONTARIO WEST": {
        "name": "ONTARIO WEST", "kind": "LAKE", "group": "ONTARIO",
        "lat": 43.35, "lon": -78.72, "site": "", "region": "GREAT LAKES",
        "ideal_cfs": None, "high_cfs": None
    },
    "LAKE ONTARIO CENTER": {
        "name": "ONTARIO CNTR", "kind": "LAKE", "group": "ONTARIO",
        "lat": 43.30, "lon": -77.60, "site": "", "region": "GREAT LAKES",
        "ideal_cfs": None, "high_cfs": None
    },
    "LAKE ONTARIO EAST": {
        "name": "ONTARIO EAST", "kind": "LAKE", "group": "ONTARIO",
        "lat": 43.55, "lon": -76.25, "site": "", "region": "GREAT LAKES",
        "ideal_cfs": None, "high_cfs": None
    },
    "ST. LAWRENCE RIVER": {
        "name": "ST LAWRENCE", "kind": "RIVER", "group": "ST_LAWRENCE",
        "lat": 44.34, "lon": -75.91, "site": "USGS-04264331", "region": "THOUSAND ISLANDS",
        "ideal_cfs": (200000.0, 270000.0), "high_cfs": 310000.0
    },
    "SENECA RIVER": {
        "name": "SENECA RIVER", "kind": "RIVER", "group": "INLAND_WARM",
        "lat": 43.16, "lon": -76.33, "site": "USGS-04237496", "region": "CENTRAL NY",
        "ideal_cfs": (800.0, 3200.0), "high_cfs": 6000.0
    },
    "OSWEGO RIVER": {
        "name": "OSWEGO RIVER", "kind": "RIVER", "group": "ONTARIO_TRIB",
        "lat": 43.45, "lon": -76.51, "site": "USGS-04249000", "region": "OSWEGO COUNTY",
        "ideal_cfs": (1800.0, 6500.0), "high_cfs": 10000.0
    },
    "OSWEGO RIVER (INLAND)": {
        "name": "OSWEGO INLND", "kind": "RIVER", "group": "INLAND_WARM",
        "lat": 43.32, "lon": -76.42, "site": "USGS-04247500", "region": "OSWEGO COUNTY",
        "ideal_cfs": (1500.0, 6000.0), "high_cfs": 9500.0
    },
    "ERIE CANAL": {
        "name": "ERIE CANAL", "kind": "RIVER", "group": "INLAND_WARM",
        "lat": 43.09, "lon": -76.45, "site": "", "region": "CENTRAL NY",
        "ideal_cfs": None, "high_cfs": None
    },
    "LOWER GENESEE RIVER": {
        "name": "LWR GENESEE", "kind": "RIVER", "group": "ONTARIO_TRIB",
        "lat": 43.25, "lon": -77.61, "site": "", "region": "ROCHESTER",
        "ideal_cfs": None, "high_cfs": None
    },
    "UPPER GENESEE RIVER": {
        "name": "UPR GENESEE", "kind": "RIVER", "group": "TROUT_STREAM",
        "lat": 43.15, "lon": -77.62, "site": "USGS-04232000", "region": "ROCHESTER",
        "ideal_cfs": (500.0, 2200.0), "high_cfs": 4500.0
    },
    "HUDSON RIVER (TROY DAM-KINGSTON)": {
        "name": "UPPER HUDSON", "kind": "RIVER", "group": "HUDSON_UPPER",
        "lat": 42.45, "lon": -73.78, "site": "USGS-01358000", "region": "HUDSON VALLEY",
        "ideal_cfs": (4000.0, 14000.0), "high_cfs": 25000.0
    },
    "HUDSON RIVER (RHINECLIFF-NYC BATTERY)": {
        "name": "LOWER HUDSON", "kind": "RIVER", "group": "HUDSON_LOWER",
        "lat": 41.50, "lon": -73.98, "site": "USGS-01372043", "region": "HUDSON VALLEY",
        "ideal_cfs": None, "high_cfs": None
    },
    "ATLANTIC OCEAN (NYC)": {
        "name": "ATLANTIC NYC", "kind": "OCEAN", "group": "OCEAN",
        "lat": 40.55, "lon": -73.95, "site": "", "region": "NYC",
        "ideal_cfs": None, "high_cfs": None
    },
    "ATLANTIC OCEAN (LONG ISLAND)": {
        "name": "ATLANTIC LI", "kind": "OCEAN", "group": "OCEAN",
        "lat": 40.65, "lon": -73.10, "site": "", "region": "LONG ISLAND",
        "ideal_cfs": None, "high_cfs": None
    },
    "ONEIDA LAKE": {
        "name": "ONEIDA LAKE", "kind": "LAKE", "group": "ONEIDA",
        "lat": 43.20, "lon": -75.90, "site": "", "region": "CENTRAL NY",
        "ideal_cfs": None, "high_cfs": None
    },
    "SKANEATELES LAKE": {
        "name": "SKANEATELES", "kind": "LAKE", "group": "FINGER_LAKES",
        "lat": 42.90, "lon": -76.41, "site": "", "region": "FINGER LAKES",
        "ideal_cfs": None, "high_cfs": None
    },
    "CANANDAIGUA LAKE": {
        "name": "CANANDAIGUA", "kind": "LAKE", "group": "FINGER_LAKES",
        "lat": 42.80, "lon": -77.28, "site": "", "region": "FINGER LAKES",
        "ideal_cfs": None, "high_cfs": None
    },
    "SENECA LAKE": {
        "name": "SENECA LAKE", "kind": "LAKE", "group": "FINGER_LAKES",
        "lat": 42.60, "lon": -76.98, "site": "", "region": "FINGER LAKES",
        "ideal_cfs": None, "high_cfs": None
    },
    "CAYUGA LAKE": {
        "name": "CAYUGA LAKE", "kind": "LAKE", "group": "FINGER_LAKES",
        "lat": 42.70, "lon": -76.70, "site": "", "region": "FINGER LAKES",
        "ideal_cfs": None, "high_cfs": None
    },
    "OWASCO LAKE": {
        "name": "OWASCO LAKE", "kind": "LAKE", "group": "FINGER_LAKES",
        "lat": 42.85, "lon": -76.53, "site": "", "region": "FINGER LAKES",
        "ideal_cfs": None, "high_cfs": None
    },
    "KEUKA LAKE": {
        "name": "KEUKA LAKE", "kind": "LAKE", "group": "FINGER_LAKES",
        "lat": 42.55, "lon": -77.15, "site": "", "region": "FINGER LAKES",
        "ideal_cfs": None, "high_cfs": None
    },
    "LAKE ERIE (NY)": {
        "name": "LAKE ERIE NY", "kind": "LAKE", "group": "ERIE",
        "lat": 42.75, "lon": -78.95, "site": "", "region": "WESTERN NY",
        "ideal_cfs": None, "high_cfs": None
    },
    "LAKE CHAMPLAIN": {
        "name": "CHAMPLAIN", "kind": "LAKE", "group": "CHAMPLAIN",
        "lat": 44.50, "lon": -73.35, "site": "", "region": "NORTH COUNTRY",
        "ideal_cfs": None, "high_cfs": None
    },
    "LAKE CHAUTAUQUA": {
        "name": "CHAUTAUQUA", "kind": "LAKE", "group": "CHAUTAUQUA",
        "lat": 42.15, "lon": -79.40, "site": "", "region": "WESTERN NY",
        "ideal_cfs": None, "high_cfs": None
    },
    "SALMON RIVER": {
        "name": "SALMON RIVER", "kind": "RIVER", "group": "ONTARIO_TRIB",
        "lat": 43.53, "lon": -76.04, "site": "USGS-04250200", "region": "OSWEGO COUNTY",
        "ideal_cfs": (335.0, 1000.0), "high_cfs": 1800.0
    },
    "DELAWARE RIVER (NY)": {
        "name": "DELAWARE RVR", "kind": "RIVER", "group": "TROUT_STREAM",
        "lat": 41.75, "lon": -75.05, "site": "USGS-01427510", "region": "DELAWARE COUNTY",
        "ideal_cfs": (800.0, 2800.0), "high_cfs": 5000.0
    },
    "LAKE GEORGE": {
        "name": "LAKE GEORGE", "kind": "LAKE", "group": "CHAMPLAIN",
        "lat": 43.55, "lon": -73.65, "site": "", "region": "ADIRONDACKS",
        "ideal_cfs": None, "high_cfs": None
    },
    "ADIRONDACK LAKES": {
        "name": "ADK LAKES", "kind": "LAKE", "group": "ADK",
        "lat": 44.15, "lon": -74.45, "site": "", "region": "ADIRONDACKS",
        "ideal_cfs": None, "high_cfs": None
    },
    "CATSKILL STREAMS": {
        "name": "CATSKILLS", "kind": "CREEK", "group": "TROUT_STREAM",
        "lat": 42.05, "lon": -74.35, "site": "USGS-01362500", "region": "CATSKILLS",
        "ideal_cfs": (150.0, 750.0), "high_cfs": 1500.0
    },
}

# Unique 18x8 pixel sprites per species
# Legend keys: B=body/main, S=stripe/spot/accent, L=belly/light, F=fin/tail, E=eye, W=whisker/barbel
FISH_SPRITES = {
    "BROWN": {
        "rows": [
            ".......FFFF.......",
            "....BBBBBBBBBB....",
            "F..BBSBBBSBSBEBB..",
            "FFBBBBBSBBBBBSBBBB",
            "FFBBBBBSBBBSBBBBBB",
            "F..BBLBBBBBBBBBB..",
            "....LLLLLLLLLL....",
            ".......F..F.......",
        ],
        "legend": {"B": "#B88A44", "S": "#5C2A14", "L": "#F3D999", "F": "#A07030", "E": "#111111"}
    },
    "LAKER": {
        "rows": [
            ".......FFF........",
            "F...BBBBBBBBBBB...",
            "FF.BBSBSBSBSBEBB..",
            "F.BBBBBSBSBSBBBBBB",
            "FF.BBSBSBSBBBBBBB.",
            "F...LLLLLLLLLLL...",
            "......F...FF......",
            "..................",
        ],
        "legend": {"B": "#5E7364", "S": "#D8E6D9", "L": "#DCE4DC", "F": "#46584B", "E": "#111111"}
    },
    "RNBW": {
        "rows": [
            ".......FFFF.......",
            "....BBBBBBBBBB....",
            "F..BBSBSBSBSBEBB..",
            "FFBBBBSSSSSSSBBBBB",
            "FFBBBBSSSSSSSBBBBB",
            "F..BBLLLLLLLLBBB..",
            "....LLLLLLLLLL....",
            ".......F..F.......",
        ],
        "legend": {"B": "#6C9A7B", "S": "#F07898", "L": "#F5F7F5", "F": "#7FA88C", "E": "#111111"}
    },
    "BROOK": {
        "rows": [
            ".......FFFF.......",
            "....BBBBBBBBBB....",
            "F..BBSBSBSBSBEBB..",
            "FFBBBSBBSBSBSBBBBB",
            "FFBBBBBBBBBBBBBBBB",
            "F..BBLLLLLLLLLBB..",
            "....FFFF..FFFF....",
            "..................",
        ],
        "legend": {"B": "#3E6B48", "S": "#F5B841", "L": "#E86F38", "F": "#D94E28", "E": "#111111"}
    },
    "KING S": {
        "rows": [
            ".......FFFF.......",
            "....BBBBBBBBBB....",
            "F..BBSBSBSBSBEBB..",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLLLBB",
            "F..BBLLLLLLLLLLB..",
            "....FFFF..FF......",
            "..................",
        ],
        "legend": {"B": "#5C7D8A", "S": "#1F2D36", "L": "#D8E2E8", "F": "#46636F", "E": "#111111"}
    },
    "COHO": {
        "rows": [
            ".......FFFF.......",
            "....BBBBBBBBBB....",
            "F..BBBBBBBBBBBEBB.",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLLLLB",
            "F..BBLLLLLLLLLLB..",
            "....FFF...FF......",
            "..................",
        ],
        "legend": {"B": "#7892A0", "S": "#223038", "L": "#F0F4F8", "F": "#5D7684", "E": "#111111"}
    },
    "ATL S": {
        "rows": [
            ".......FFFF.......",
            "....BBBBBBBBBB....",
            "F..BBSBBSBSBBEBB..",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLLLB.",
            "F...LLLLLLLLLLL...",
            "......F...FF......",
            "..................",
        ],
        "legend": {"B": "#8EA0AB", "S": "#1D2B33", "L": "#FFFFFF", "F": "#708490", "E": "#111111"}
    },
    "PERCH": {
        "rows": [
            ".....FFFFFFF......",
            "...BBSBSBSBSBBB...",
            "F..BBSBSBSBSBEBB..",
            "FFBBBSBSBSBSBBBBBB",
            "FFBBBSBSBSBSBBLBB.",
            "F...FF.LLLLLLFF...",
            ".......FF..FF.....",
            "..................",
        ],
        "legend": {"B": "#D9B838", "S": "#2C4222", "L": "#F7E99E", "F": "#E86A28", "E": "#111111"}
    },
    "WALLY": {
        "rows": [
            "....FFFF..FFF.....",
            "..BBBBBBBBBBBBB...",
            "F.BBSBBSBSBSBEBB..",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLBBB.",
            "F..BLLLLLLLLLLBB..",
            "....F..F...F..F...",
            "..................",
        ],
        "legend": {"B": "#A89448", "S": "#4A4420", "L": "#F2EDD0", "F": "#8A7A3A", "E": "#F5FFFA"}
    },
    "PIKE": {
        "rows": [
            "...FFF............",
            "..BBBBBBBBBBBBBB..",
            "FFBBBBBSBSBSBBEBBB",
            "FFBBBBBSBSBSBBBBBB",
            "F..BBLLLLLLLLLLBB.",
            "...F..F......F....",
            "..................",
            "..................",
        ],
        "legend": {"B": "#4F7343", "S": "#E6D97A", "L": "#EDF2E4", "F": "#B87A40", "E": "#111111"}
    },
    "MUSKY": {
        "rows": [
            "...FFF............",
            "..BBBBBBBBBBBBBB..",
            "FFBBSBSBSBSBSBEBBB",
            "FFBBSBSBSBSBSBBBBB",
            "F..BBLLLLLLLLLLBB.",
            "...F..F......F....",
            "..................",
            "..................",
        ],
        "legend": {"B": "#8A9464", "S": "#3A4224", "L": "#F0F2E4", "F": "#A85C3A", "E": "#111111"}
    },
    "BASS": {
        "rows": [
            ".....FFFF.FFF.....",
            "...BBBBBBBBBBBB...",
            "F..BBSSSSSSSBEBB..",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLBBB.",
            "F...FF.LLLLLLFF...",
            ".......F...F......",
            "..................",
        ],
        "legend": {"B": "#5E7A44", "S": "#2E401E", "L": "#E8EDD8", "F": "#4A6136", "E": "#CC3311"}
    },
    "STBASS": {
        "rows": [
            ".....FFFF.FFF.....",
            "...BBBBBBBBBBBB...",
            "F..BBSSSSSSSSBEBB.",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBSSSSSSSSSBBBB.",
            "F...FF.LLLLLLFF...",
            ".......F...F......",
            "..................",
        ],
        "legend": {"B": "#B8C4CC", "S": "#1D2B36", "L": "#FFFFFF", "F": "#8A9BA6", "E": "#111111"}
    },
    "CATFSH": {
        "rows": [
            "......FF..........",
            "...BBBBBBBBBB.....",
            "F..BBBBBBBBBBBEBW.",
            "FFBBBBBBBBBBBBBBWW",
            "FFBBLLLLLLLLLLLBBW",
            "F...FF.LLLLLL.F...",
            "..................",
            "..................",
        ],
        "legend": {"B": "#606B73", "S": "#454E54", "L": "#D4DADF", "F": "#4E5860", "E": "#111111", "W": "#E8E2C8"}
    },
    "CARP": {
        "rows": [
            ".....FFFFFFF......",
            "...BBBBBBBBBBB....",
            "F..BBSBSBSBSBEBB..",
            "FFBBBSBSBSBSBBBBBB",
            "FFBBLLLLLLLLLLLB..",
            "F...FF.LLLLLL.F...",
            "..................",
            "..................",
        ],
        "legend": {"B": "#C49338", "S": "#8C621C", "L": "#F2DC94", "F": "#A66A24", "E": "#111111"}
    },
    "DRUM": {
        "rows": [
            ".....FFFFFFF......",
            "....BBBBBBBBBB....",
            "F..BBBBBBBBBBBEBB.",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLLB..",
            "F...FF.LLLLLL.F...",
            "..................",
            "..................",
        ],
        "legend": {"B": "#A8B0B8", "S": "#7D858E", "L": "#FFFFFF", "F": "#8A929A", "E": "#111111"}
    },
    "BLUFSH": {
        "rows": [
            ".....FFF..FFF.....",
            "...BBBBBBBBBBBB...",
            "F..BBBBBBBBBBBEBB.",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLLBB.",
            "F...FF.LLLLLL.F...",
            ".......F...F......",
            "..................",
        ],
        "legend": {"B": "#4F7E9C", "S": "#2D526B", "L": "#EBF4FA", "F": "#3D657E", "E": "#F5D742"}
    },
    "FLUKE": {
        "rows": [
            "......FFFFFF......",
            "...FFBBBBBBBBF....",
            "F..BBBBBSBSBBEBB..",
            "FFBBBBBSBSBSBBBBBB",
            "F..BBBBBBBBBBBBBB.",
            "...FFBBBBBBBBF....",
            "......FFFFFF......",
            "..................",
        ],
        "legend": {"B": "#9E7A50", "S": "#E6D2B5", "L": "#D4B895", "F": "#7D5E3A", "E": "#111111"}
    },
    "COD": {
        "rows": [
            "....FFF.FFF.FF....",
            "..BBBBBBBBBBBBBB..",
            "F.BBSBBSBSBSBBEBW.",
            "FFBBLLLLLLLLLLBBBB",
            "F..BBLLLLLLLLLLBB.",
            "....F..F...F..F...",
            "..................",
            "..................",
        ],
        "legend": {"B": "#7B8258", "S": "#4D5234", "L": "#EAECE0", "F": "#646B46", "E": "#111111", "W": "#E8E2C8"}
    },
    "TAUTOG": {
        "rows": [
            ".....FFFFFFF......",
            "...BBSBSBSBSBBB...",
            "F..BBSBSBSBSBEBB..",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLBB..",
            "F...FF.LLLLLL.F...",
            "..................",
            "..................",
        ],
        "legend": {"B": "#5E5B56", "S": "#33312E", "L": "#D9D6D0", "F": "#4A4743", "E": "#111111"}
    },
    "BLBASS": {
        "rows": [
            ".....FFFFFFF......",
            "...BBSBSBSBSBBB...",
            "F..BBBBBBBBBBBEBB.",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLBB..",
            "F...FF.LLLLLL.F...",
            "..................",
            "..................",
        ],
        "legend": {"B": "#445463", "S": "#8FA6BA", "L": "#D4DEE6", "F": "#2D3B47", "E": "#111111"}
    },
    "PORGY": {
        "rows": [
            ".....FFFFFF.......",
            "...BBBBBBBBBB.....",
            "..BBBBBBBBBBBEBB..",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLLB..",
            "..BBLLLLLLLLLLB...",
            ".....FFFFFF.......",
            "..................",
        ],
        "legend": {"B": "#C9B8A8", "S": "#9E8C7C", "L": "#F7F2EC", "F": "#B09A84", "E": "#111111"}
    },
    "WKFISH": {
        "rows": [
            "....FFF..FFF......",
            "..BBSBSBSBSBBBB...",
            "F.BBSBSBSBSBBEBB..",
            "FFBBBBBBBBBBBBBBBB",
            "FFBBLLLLLLLLLLLB..",
            "F...FF.LLLLLL.F...",
            "..................",
            "..................",
        ],
        "legend": {"B": "#8A94A6", "S": "#4D5566", "L": "#E8EDF5", "F": "#D9A852", "E": "#111111"}
    },
}

DEFAULT_FISH_SPRITE = {
    "rows": [
        ".......FFFF.......",
        "....BBBBBBBBBB....",
        "FF.BBBBBBBBBBBEBB.",
        "FFFBBBBBBBBBBBBBBB",
        "FFFBBBBBBBBBBBBBBB",
        "FF.BBBBBBBBBBBBBB.",
        "....BBBBBBBBBB....",
        ".......FFFF.......",
    ],
    "legend": {"B": "#FFFFFF", "F": "#A7F3D0", "E": "#064E3B"}
}

REGIONS = {
    "REGION: FINGER LAKES": [
        "SKANEATELES LAKE", "CANANDAIGUA LAKE", "SENECA LAKE",
        "CAYUGA LAKE", "OWASCO LAKE", "KEUKA LAKE"
    ],
    "REGION: LAKE ONTARIO & TRIBS": [
        "LAKE ONTARIO WEST", "LAKE ONTARIO CENTER", "LAKE ONTARIO EAST",
        "OSWEGO RIVER", "LOWER GENESEE RIVER", "SALMON RIVER"
    ],
    "REGION: NIAGARA & ERIE": [
        "LOWER NIAGARA RIVER", "UPPER NIAGARA RIVER",
        "LAKE ERIE (NY)", "LAKE CHAUTAUQUA"
    ],
    "REGION: CENTRAL NY": [
        "ONEIDA LAKE", "SENECA RIVER", "OSWEGO RIVER (INLAND)",
        "ERIE CANAL", "UPPER GENESEE RIVER"
    ],
    "REGION: ST. LAWRENCE & CHAMPLAIN": [
        "ST. LAWRENCE RIVER", "LAKE CHAMPLAIN", "LAKE GEORGE"
    ],
    "REGION: ADIRONDACKS": [
        "ADIRONDACK LAKES", "LAKE GEORGE", "LAKE CHAMPLAIN"
    ],
    "REGION: CATSKILLS & DELAWARE": [
        "DELAWARE RIVER (NY)", "CATSKILL STREAMS"
    ],
    "REGION: HUDSON & ATLANTIC": [
        "HUDSON RIVER (TROY DAM-KINGSTON)", "HUDSON RIVER (RHINECLIFF-NYC BATTERY)",
        "ATLANTIC OCEAN (NYC)", "ATLANTIC OCEAN (LONG ISLAND)"
    ],
}

def _selected_from_inputs(inputs):
    raw_slots = [
        inputs.get("water1", "NONE"),
        inputs.get("water2", "NONE"),
        inputs.get("water3", "NONE"),
        inputs.get("water4", "NONE"),
    ]
    result = []
    seen = {}
    for val in raw_slots:
        name = str(val).strip().upper()
        if name == "" or name == "NONE":
            continue
        if name == "ALL WATERWAYS":
            for k in WATERS.keys():
                if not seen.get(k, False):
                    seen[k] = True
                    result.append(k)
        elif name in REGIONS:
            for k in REGIONS[name]:
                if k in WATERS and not seen.get(k, False):
                    seen[k] = True
                    result.append(k)
        elif name in WATERS:
            if not seen.get(name, False):
                seen[name] = True
                result.append(name)
    return result

def _weather(water):
    resp = http.get(
        "https://api.open-meteo.com/v1/forecast",
        params={
            "latitude": str(water["lat"]),
            "longitude": str(water["lon"]),
            "current": "temperature_2m,precipitation,rain,showers,snowfall,weather_code,wind_speed_10m,pressure_msl",
            "hourly": "pressure_msl",
            "daily": "precipitation_sum",
            "past_days": "2",
            "forecast_days": "1",
            "temperature_unit": "fahrenheit",
            "wind_speed_unit": "mph",
            "precipitation_unit": "mm",
            "timezone": "auto"
        },
        ttl_seconds=900
    )
    if resp["status_code"] == 200 and resp["json"] != None:
        return resp["json"]
    return None

def _load(ctx, slot_idx):
    selected = _selected_from_inputs(ctx.inputs)
    if len(selected) == 0:
        return {"status": "empty"}

    base_index = (ctx.now.unix // 300) * 2
    name = selected[(base_index + slot_idx) % len(selected)]
    water = WATERS.get(name)
    if water == None:
        return {"status": "empty"}

    active = {
        "name": water["name"],
        "kind": water["kind"],
        "group": water["group"],
        "lat": water["lat"],
        "lon": water["lon"],
        "site": water["site"],
        "region": water["region"],
        "ideal_cfs": water.get("ideal_cfs", None),
        "high_cfs": water.get("high_cfs", None),
        "weather": None,
        "cfs": None,
        "water_c": None,
        "wave_ft": None,
    }
    active["weather"] = _weather(active)

    usgs_ok = False
    if active["site"] != "":
        usgs = http.get(
            "https://api.waterdata.usgs.gov/ogcapi/v1/collections/latest-continuous/items",
            params={
                "f": "json",
                "monitoring_location_id": active["site"],
                "parameter_code": "00060,00010",
                "limit": "100"
            },
            ttl_seconds=300
        )
        if usgs["status_code"] == 200 and usgs["json"] != None:
            usgs_ok = True
            features = usgs["json"].get("features", [])
            for feature in features:
                props = feature.get("properties", {})
                pcode = str(props.get("parameter_code", ""))
                value = props.get("value", None)
                if value != None:
                    if pcode == "00060":
                        active["cfs"] = float(value)
                    if pcode == "00010":
                        active["water_c"] = float(value)

    if active["kind"] == "LAKE" or active["kind"] == "OCEAN":
        marine = http.get(
            "https://marine-api.open-meteo.com/v1/marine",
            params={
                "latitude": str(active["lat"]),
                "longitude": str(active["lon"]),
                "current": "wave_height,wave_period",
                "timezone": "auto"
            },
            ttl_seconds=300
        )
        if marine["status_code"] == 200 and marine["json"] != None:
            current = marine["json"].get("current", {})
            wave = current.get("wave_height", None)
            if wave != None:
                active["wave_ft"] = float(wave) * 3.28084

    weather_ok = active["weather"] != None
    if not weather_ok and not usgs_ok:
        return {"status": "demo", "active": active}
    return {"status": "live", "active": active}

def _weather_values(water):
    weather = water["weather"]
    if weather == None:
        return {
            "air": None, "code": 3, "wind": None, "rain": None,
            "recent_rain": 0.0, "pressure": None, "pressure_trend": 0.0
        }
    current = weather.get("current", {})
    daily = weather.get("daily", {})
    hourly = weather.get("hourly", {})
    recent_rain = 0.0
    daily_values = daily.get("precipitation_sum", [])
    for val in daily_values:
        if val != None:
            recent_rain += float(val)

    pressure = current.get("pressure_msl", None)
    pressure_trend = 0.0
    p_series = hourly.get("pressure_msl", [])
    if pressure != None and len(p_series) >= 4:
        # Compare current pressure against 3 hours prior from the tail of past hourly data
        prev = p_series[-4]
        if prev != None:
            pressure_trend = float(pressure) - float(prev)

    return {
        "air": current.get("temperature_2m", None),
        "code": int(current.get("weather_code", 3)),
        "wind": current.get("wind_speed_10m", None),
        "rain": current.get("precipitation", None),
        "recent_rain": recent_rain,
        "pressure": pressure,
        "pressure_trend": pressure_trend
    }

def _estimate_clarity(water, wx):
    rain_48h = wx["recent_rain"]
    now_rain = float(wx["rain"]) if wx["rain"] != None else 0.0
    total = rain_48h + (now_rain * 2.0)

    if water["kind"] == "OCEAN":
        if total >= 25.0:
            return "CHOPPY"
        return "CLEAR"

    if water["kind"] == "LAKE":
        if total >= 30.0:
            return "STAINED"
        if total >= 12.0:
            return "SL STAIN"
        return "CLEAR"

    if total >= 25.0:
        return "MUDDY"
    if total >= 12.0:
        return "STAINED"
    if total >= 4.0:
        return "SL STAIN"
    return "CLEAR"

def _weather_name(code):
    if code == 0 or code == 1:
        return "SUNNY"
    if code == 2 or code == 3 or code == 45 or code == 48:
        return "CLOUDY"
    if code in [71, 73, 75, 77, 85, 86]:
        return "SNOWY"
    if code in [95, 96, 99]:
        return "STORMY"
    if code in [51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82]:
        return "RAINY"
    return "CLOUDY"

def _score(water):
    wx = _weather_values(water)
    score = 50.0  # Average baseline day
    code = wx["code"]
    wind = wx["wind"]
    recent_rain = wx["recent_rain"]
    kind = water["kind"]
    grp = water.get("group", "INLAND_WARM")

    # 1. River Flow (CFS) vs. waterway baseline
    if kind == "RIVER" or kind == "CREEK":
        cfs = water.get("cfs", None)
        ideal = water.get("ideal_cfs", None)
        high = water.get("high_cfs", None)
        if cfs != None and ideal != None and high != None:
            if cfs >= high:
                score -= 30  # Blown out / unsafe
            elif cfs > ideal[1]:
                score -= 12  # High, tough wading/drifting
            elif cfs >= ideal[0] and cfs <= ideal[1]:
                score += 15  # Prime flow
            else:
                score += 5   # Low & clear, stealthy
        else:
            # No gauge available: use rainfall runoff as proxy
            if recent_rain >= 25.0:
                score -= 18
            elif recent_rain >= 12.0:
                score -= 8
            elif recent_rain <= 2.0:
                score += 8

    # 2. Waves & Wind (Lakes & Ocean vs. Rivers)
    if kind == "LAKE" or kind == "OCEAN":
        wave = water.get("wave_ft", None)
        if wave != None:
            if wave >= 4.0:
                score -= 28
            elif wave >= 2.5:
                score -= 14
            elif wave <= 1.5:
                score += 8
        if wind != None:
            w = float(wind)
            if w >= 22:
                score -= 22
            elif w >= 15:
                score -= 12
            elif w <= 8:
                score += 6
    else:
        if wind != None:
            w = float(wind)
            if w >= 25:
                score -= 18
            elif w >= 18:
                score -= 10
            elif w <= 8:
                score += 4

    # 3. Clarity / recent rain
    clarity = _estimate_clarity(water, wx)
    if clarity == "MUDDY" or clarity == "CHOPPY":
        score -= 18
    elif clarity == "STAINED":
        score -= 8
    elif clarity == "SL STAIN":
        score += 6
    elif clarity == "CLEAR":
        score += 4

    # 4. Barometric pressure & 3-hour trend
    p = wx.get("pressure", None)
    trend = wx.get("pressure_trend", 0.0)
    if p != None:
        if trend <= -1.5:
            score += 8   # Falling pressure (pre-front bite)
        elif trend >= 2.0:
            score -= 8   # Rapidly rising (post-front lockjaw)
        elif float(p) >= 1012.0 and float(p) <= 1020.0:
            score += 3   # Steady normal pressure

    # 5. Severe weather
    if code in [95, 96, 99]:
        score -= 35
    elif code in [65, 82, 67]:
        score -= 18
    elif code in [61, 63, 80, 81]:
        score -= 8
    elif code in [71, 73, 75, 85, 86]:
        score -= 5
    elif code in [2, 3]:
        score += 4  # Overcast clouds often help bite

    # 6. Water temperature comfort band
    if water["water_c"] != None:
        temp_f = float(water["water_c"]) * 9.0 / 5.0 + 32.0
        cold_water = grp in ["ONTARIO", "ONTARIO_TRIB", "NIAGARA", "FINGER_LAKES", "ADK", "TROUT_STREAM"]
        if cold_water:
            if temp_f >= 38 and temp_f <= 58:
                score += 8
            elif temp_f < 33 or temp_f > 72:
                score -= 10
        else:
            if temp_f >= 50 and temp_f <= 74:
                score += 8
            elif temp_f < 34 or temp_f > 84:
                score -= 10

    if score < 0:
        score = 0
    if score > 100:
        score = 100
    return int(score)

def _score_color(score):
    if score >= 77:
        return "#17E038"
    if score >= 62:
        return "#9DD518"
    if score >= 40:
        return "#FA9C10"
    return "#E61E1E"

def _score_label(score):
    if score >= 77:
        return "GREAT"
    if score >= 62:
        return "GOOD"
    if score >= 40:
        return "TOUGH"
    return "BAD"

def _fish_likelihood(water, month):
    grp = water.get("group", "INLAND_WARM")
    winter = month in [12, 1, 2, 3]
    spring = month in [4, 5, 6]
    summer = month in [7, 8]

    if grp == "ONTARIO":
        if winter:
            return [
                ("BROWN", "HIGH"), ("LAKER", "HIGH"), ("RNBW", "LIKELY"), ("PERCH", "LIKELY"),
                ("PIKE", "LIKELY"), ("WALLY", "UNLIKELY"), ("COHO", "RARE"), ("BASS", "RARE")
            ]
        if spring:
            return [
                ("BROWN", "HIGH"), ("COHO", "HIGH"), ("LAKER", "HIGH"), ("KING S", "LIKELY"),
                ("RNBW", "LIKELY"), ("PIKE", "LIKELY"), ("PERCH", "LIKELY"), ("BASS", "UNLIKELY")
            ]
        if summer:
            return [
                ("KING S", "HIGH"), ("COHO", "HIGH"), ("RNBW", "HIGH"), ("LAKER", "LIKELY"),
                ("BASS", "LIKELY"), ("BROWN", "LIKELY"), ("PERCH", "LIKELY"), ("WALLY", "UNLIKELY")
            ]
        return [
            ("KING S", "HIGH"), ("BROWN", "HIGH"), ("COHO", "LIKELY"), ("RNBW", "LIKELY"),
            ("BASS", "LIKELY"), ("WALLY", "LIKELY"), ("PIKE", "LIKELY"), ("PERCH", "LIKELY")
        ]

    if grp == "ONTARIO_TRIB":
        if winter:
            return [
                ("RNBW", "HIGH"), ("BROWN", "HIGH"), ("LAKER", "UNLIKELY"), ("PIKE", "UNLIKELY"),
                ("WALLY", "UNLIKELY"), ("KING S", "RARE"), ("COHO", "RARE"), ("BASS", "RARE")
            ]
        if spring:
            return [
                ("RNBW", "HIGH"), ("BROWN", "HIGH"), ("WALLY", "LIKELY"), ("PIKE", "LIKELY"),
                ("CATFSH", "LIKELY"), ("CARP", "LIKELY"), ("BASS", "UNLIKELY"), ("KING S", "RARE")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("CATFSH", "HIGH"), ("CARP", "HIGH"), ("WALLY", "LIKELY"),
                ("DRUM", "LIKELY"), ("PIKE", "UNLIKELY"), ("BROWN", "RARE"), ("KING S", "RARE")
            ]
        return [
            ("KING S", "HIGH"), ("COHO", "HIGH"), ("RNBW", "HIGH"), ("BROWN", "HIGH"),
            ("ATL S", "LIKELY"), ("WALLY", "LIKELY"), ("BASS", "UNLIKELY"), ("PIKE", "UNLIKELY")
        ]

    if grp == "NIAGARA":
        if winter:
            return [
                ("RNBW", "HIGH"), ("LAKER", "HIGH"), ("BROWN", "HIGH"), ("PERCH", "LIKELY"),
                ("WALLY", "LIKELY"), ("PIKE", "UNLIKELY"), ("MUSKY", "RARE"), ("BASS", "RARE")
            ]
        if spring:
            return [
                ("RNBW", "HIGH"), ("LAKER", "HIGH"), ("BROWN", "HIGH"), ("WALLY", "LIKELY"),
                ("PERCH", "LIKELY"), ("DRUM", "LIKELY"), ("BASS", "UNLIKELY"), ("MUSKY", "RARE")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("WALLY", "HIGH"), ("DRUM", "HIGH"), ("MUSKY", "LIKELY"),
                ("PERCH", "LIKELY"), ("CATFSH", "LIKELY"), ("CARP", "LIKELY"), ("RNBW", "UNLIKELY")
            ]
        return [
            ("RNBW", "HIGH"), ("MUSKY", "HIGH"), ("BASS", "HIGH"), ("WALLY", "HIGH"),
            ("BROWN", "LIKELY"), ("LAKER", "LIKELY"), ("PERCH", "LIKELY"), ("DRUM", "LIKELY")
        ]

    if grp == "UPPER_NIAGARA":
        if winter:
            return [
                ("PERCH", "HIGH"), ("PIKE", "LIKELY"), ("WALLY", "LIKELY"), ("RNBW", "UNLIKELY"),
                ("MUSKY", "RARE"), ("BASS", "RARE"), ("DRUM", "RARE"), ("CATFSH", "RARE")
            ]
        if spring:
            return [
                ("WALLY", "HIGH"), ("PERCH", "HIGH"), ("PIKE", "LIKELY"), ("DRUM", "LIKELY"),
                ("CARP", "LIKELY"), ("CATFSH", "LIKELY"), ("BASS", "UNLIKELY"), ("MUSKY", "RARE")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("WALLY", "HIGH"), ("MUSKY", "LIKELY"), ("DRUM", "LIKELY"),
                ("PERCH", "LIKELY"), ("CATFSH", "LIKELY"), ("CARP", "LIKELY"), ("PIKE", "UNLIKELY")
            ]
        return [
            ("MUSKY", "HIGH"), ("BASS", "HIGH"), ("WALLY", "HIGH"), ("PERCH", "HIGH"),
            ("PIKE", "LIKELY"), ("DRUM", "LIKELY"), ("CATFSH", "UNLIKELY"), ("CARP", "UNLIKELY")
        ]

    if grp == "ERIE":
        if winter:
            return [
                ("PERCH", "HIGH"), ("WALLY", "LIKELY"), ("RNBW", "LIKELY"), ("PIKE", "UNLIKELY"),
                ("LAKER", "UNLIKELY"), ("BASS", "RARE"), ("DRUM", "RARE"), ("CATFSH", "RARE")
            ]
        if spring:
            return [
                ("WALLY", "HIGH"), ("PERCH", "HIGH"), ("RNBW", "LIKELY"), ("DRUM", "LIKELY"),
                ("CATFSH", "LIKELY"), ("CARP", "LIKELY"), ("BASS", "UNLIKELY"), ("PIKE", "UNLIKELY")
            ]
        if summer:
            return [
                ("WALLY", "HIGH"), ("BASS", "HIGH"), ("PERCH", "HIGH"), ("DRUM", "HIGH"),
                ("CATFSH", "LIKELY"), ("LAKER", "LIKELY"), ("RNBW", "LIKELY"), ("CARP", "LIKELY")
            ]
        return [
            ("WALLY", "HIGH"), ("PERCH", "HIGH"), ("BASS", "HIGH"), ("RNBW", "LIKELY"),
            ("DRUM", "LIKELY"), ("PIKE", "LIKELY"), ("CATFSH", "UNLIKELY"), ("CARP", "UNLIKELY")
        ]

    if grp == "ST_LAWRENCE":
        if winter:
            return [
                ("PERCH", "HIGH"), ("PIKE", "HIGH"), ("WALLY", "LIKELY"), ("BROWN", "UNLIKELY"),
                ("MUSKY", "RARE"), ("BASS", "RARE"), ("CARP", "RARE"), ("CATFSH", "RARE")
            ]
        if spring:
            return [
                ("PIKE", "HIGH"), ("WALLY", "HIGH"), ("PERCH", "HIGH"), ("CARP", "LIKELY"),
                ("CATFSH", "LIKELY"), ("DRUM", "LIKELY"), ("BASS", "UNLIKELY"), ("MUSKY", "RARE")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("PIKE", "HIGH"), ("WALLY", "LIKELY"), ("MUSKY", "LIKELY"),
                ("PERCH", "LIKELY"), ("CARP", "HIGH"), ("CATFSH", "LIKELY"), ("DRUM", "LIKELY")
            ]
        return [
            ("MUSKY", "HIGH"), ("BASS", "HIGH"), ("PIKE", "HIGH"), ("WALLY", "HIGH"),
            ("PERCH", "HIGH"), ("CARP", "LIKELY"), ("CATFSH", "UNLIKELY"), ("DRUM", "UNLIKELY")
        ]

    if grp == "ONEIDA":
        if winter:
            return [
                ("PERCH", "HIGH"), ("WALLY", "HIGH"), ("PIKE", "LIKELY"), ("CATFSH", "UNLIKELY"),
                ("BASS", "RARE"), ("CARP", "RARE"), ("DRUM", "RARE"), ("BROWN", "RARE")
            ]
        if spring:
            return [
                ("WALLY", "HIGH"), ("PERCH", "HIGH"), ("PIKE", "LIKELY"), ("CATFSH", "LIKELY"),
                ("CARP", "LIKELY"), ("DRUM", "LIKELY"), ("BASS", "UNLIKELY"), ("BROWN", "UNLIKELY")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("WALLY", "HIGH"), ("PERCH", "LIKELY"), ("DRUM", "HIGH"),
                ("CATFSH", "HIGH"), ("CARP", "HIGH"), ("PIKE", "UNLIKELY"), ("BROWN", "RARE")
            ]
        return [
            ("WALLY", "HIGH"), ("BASS", "HIGH"), ("PERCH", "HIGH"), ("PIKE", "LIKELY"),
            ("CATFSH", "LIKELY"), ("DRUM", "LIKELY"), ("CARP", "LIKELY"), ("BROWN", "UNLIKELY")
        ]

    if grp == "FINGER_LAKES":
        if winter:
            return [
                ("LAKER", "HIGH"), ("PERCH", "HIGH"), ("BROWN", "LIKELY"), ("RNBW", "LIKELY"),
                ("PIKE", "LIKELY"), ("ATL S", "UNLIKELY"), ("BASS", "RARE"), ("CARP", "RARE")
            ]
        if spring:
            return [
                ("BROWN", "HIGH"), ("RNBW", "HIGH"), ("LAKER", "HIGH"), ("ATL S", "LIKELY"),
                ("PERCH", "HIGH"), ("PIKE", "LIKELY"), ("BASS", "UNLIKELY"), ("CARP", "LIKELY")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("LAKER", "HIGH"), ("PERCH", "LIKELY"), ("RNBW", "LIKELY"),
                ("BROWN", "LIKELY"), ("CARP", "LIKELY"), ("PIKE", "UNLIKELY"), ("ATL S", "UNLIKELY")
            ]
        return [
            ("BASS", "HIGH"), ("LAKER", "HIGH"), ("PERCH", "HIGH"), ("BROWN", "LIKELY"),
            ("RNBW", "LIKELY"), ("ATL S", "LIKELY"), ("PIKE", "LIKELY"), ("CARP", "UNLIKELY")
        ]

    if grp == "CHAMPLAIN":
        if winter:
            return [
                ("PERCH", "HIGH"), ("PIKE", "HIGH"), ("LAKER", "HIGH"), ("WALLY", "LIKELY"),
                ("ATL S", "UNLIKELY"), ("BROWN", "UNLIKELY"), ("BASS", "RARE"), ("DRUM", "RARE")
            ]
        if spring:
            return [
                ("WALLY", "HIGH"), ("PIKE", "HIGH"), ("PERCH", "HIGH"), ("LAKER", "HIGH"),
                ("ATL S", "LIKELY"), ("BROWN", "LIKELY"), ("BASS", "UNLIKELY"), ("DRUM", "LIKELY")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("LAKER", "HIGH"), ("PIKE", "LIKELY"), ("WALLY", "LIKELY"),
                ("PERCH", "LIKELY"), ("DRUM", "HIGH"), ("ATL S", "UNLIKELY"), ("CARP", "LIKELY")
            ]
        return [
            ("BASS", "HIGH"), ("LAKER", "HIGH"), ("ATL S", "HIGH"), ("PIKE", "HIGH"),
            ("WALLY", "LIKELY"), ("PERCH", "HIGH"), ("BROWN", "LIKELY"), ("DRUM", "UNLIKELY")
        ]

    if grp == "CHAUTAUQUA":
        if winter:
            return [
                ("PERCH", "HIGH"), ("WALLY", "HIGH"), ("PIKE", "LIKELY"), ("CATFSH", "UNLIKELY"),
                ("MUSKY", "RARE"), ("BASS", "RARE"), ("DRUM", "RARE"), ("CARP", "RARE")
            ]
        if spring:
            return [
                ("WALLY", "HIGH"), ("PERCH", "HIGH"), ("PIKE", "LIKELY"), ("CATFSH", "LIKELY"),
                ("CARP", "LIKELY"), ("DRUM", "LIKELY"), ("BASS", "UNLIKELY"), ("MUSKY", "RARE")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("WALLY", "HIGH"), ("MUSKY", "HIGH"), ("PERCH", "LIKELY"),
                ("CATFSH", "HIGH"), ("DRUM", "LIKELY"), ("CARP", "LIKELY"), ("PIKE", "UNLIKELY")
            ]
        return [
            ("MUSKY", "HIGH"), ("WALLY", "HIGH"), ("BASS", "HIGH"), ("PERCH", "HIGH"),
            ("PIKE", "LIKELY"), ("CATFSH", "UNLIKELY"), ("DRUM", "UNLIKELY"), ("CARP", "UNLIKELY")
        ]

    if grp == "ADK":
        if winter:
            return [
                ("PERCH", "HIGH"), ("LAKER", "HIGH"), ("PIKE", "HIGH"), ("BROOK", "LIKELY"),
                ("BROWN", "LIKELY"), ("RNBW", "LIKELY"), ("ATL S", "UNLIKELY"), ("BASS", "RARE")
            ]
        if spring:
            return [
                ("BROOK", "HIGH"), ("LAKER", "HIGH"), ("RNBW", "HIGH"), ("BROWN", "HIGH"),
                ("PIKE", "LIKELY"), ("PERCH", "LIKELY"), ("ATL S", "LIKELY"), ("BASS", "UNLIKELY")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("PIKE", "HIGH"), ("LAKER", "LIKELY"), ("PERCH", "HIGH"),
                ("BROOK", "UNLIKELY"), ("BROWN", "UNLIKELY"), ("RNBW", "UNLIKELY"), ("ATL S", "UNLIKELY")
            ]
        return [
            ("BROOK", "HIGH"), ("LAKER", "HIGH"), ("BASS", "HIGH"), ("PIKE", "HIGH"),
            ("BROWN", "LIKELY"), ("RNBW", "LIKELY"), ("PERCH", "LIKELY"), ("ATL S", "LIKELY")
        ]

    if grp == "TROUT_STREAM":
        if winter:
            return [
                ("BROWN", "LIKELY"), ("RNBW", "LIKELY"), ("BROOK", "UNLIKELY"), ("WALLY", "UNLIKELY"),
                ("PIKE", "RARE"), ("BASS", "RARE"), ("CARP", "RARE"), ("CATFSH", "RARE")
            ]
        if spring:
            return [
                ("BROWN", "HIGH"), ("RNBW", "HIGH"), ("BROOK", "HIGH"), ("WALLY", "LIKELY"),
                ("PIKE", "UNLIKELY"), ("CARP", "UNLIKELY"), ("BASS", "RARE"), ("CATFSH", "RARE")
            ]
        if summer:
            return [
                ("BROWN", "HIGH"), ("RNBW", "HIGH"), ("BROOK", "LIKELY"), ("BASS", "LIKELY"),
                ("WALLY", "UNLIKELY"), ("CARP", "LIKELY"), ("CATFSH", "UNLIKELY"), ("PIKE", "RARE")
            ]
        return [
            ("BROWN", "HIGH"), ("RNBW", "HIGH"), ("BROOK", "HIGH"), ("BASS", "LIKELY"),
            ("WALLY", "LIKELY"), ("PIKE", "UNLIKELY"), ("CARP", "UNLIKELY"), ("CATFSH", "RARE")
        ]

    if grp == "HUDSON_UPPER":
        if winter:
            return [
                ("PERCH", "HIGH"), ("WALLY", "LIKELY"), ("PIKE", "LIKELY"), ("CATFSH", "UNLIKELY"),
                ("BASS", "RARE"), ("CARP", "RARE"), ("DRUM", "RARE"), ("STBASS", "RARE")
            ]
        if spring:
            return [
                ("STBASS", "HIGH"), ("WALLY", "HIGH"), ("CATFSH", "HIGH"), ("CARP", "HIGH"),
                ("PERCH", "HIGH"), ("PIKE", "LIKELY"), ("DRUM", "LIKELY"), ("BASS", "UNLIKELY")
            ]
        if summer:
            return [
                ("BASS", "HIGH"), ("CATFSH", "HIGH"), ("CARP", "HIGH"), ("DRUM", "LIKELY"),
                ("PERCH", "LIKELY"), ("WALLY", "LIKELY"), ("PIKE", "UNLIKELY"), ("STBASS", "RARE")
            ]
        return [
            ("BASS", "HIGH"), ("WALLY", "HIGH"), ("PERCH", "HIGH"), ("PIKE", "LIKELY"),
            ("CATFSH", "LIKELY"), ("CARP", "LIKELY"), ("DRUM", "UNLIKELY"), ("STBASS", "RARE")
        ]

    if grp == "HUDSON_LOWER":
        if winter:
            return [
                ("PERCH", "LIKELY"), ("CATFSH", "UNLIKELY"), ("STBASS", "RARE"), ("BASS", "RARE"),
                ("CARP", "RARE"), ("BLUFSH", "RARE"), ("FLUKE", "RARE"), ("DRUM", "RARE")
            ]
        if spring:
            return [
                ("STBASS", "HIGH"), ("CATFSH", "HIGH"), ("CARP", "HIGH"), ("PERCH", "HIGH"),
                ("BASS", "UNLIKELY"), ("DRUM", "LIKELY"), ("BLUFSH", "UNLIKELY"), ("FLUKE", "RARE")
            ]
        if summer:
            return [
                ("CATFSH", "HIGH"), ("CARP", "HIGH"), ("BASS", "HIGH"), ("BLUFSH", "LIKELY"),
                ("STBASS", "LIKELY"), ("FLUKE", "LIKELY"), ("PERCH", "LIKELY"), ("DRUM", "LIKELY")
            ]
        return [
            ("STBASS", "HIGH"), ("BLUFSH", "HIGH"), ("BASS", "HIGH"), ("CATFSH", "LIKELY"),
            ("CARP", "LIKELY"), ("PERCH", "LIKELY"), ("FLUKE", "UNLIKELY"), ("DRUM", "UNLIKELY")
        ]

    if grp == "OCEAN":
        if winter:
            return [
                ("COD", "LIKELY"), ("TAUTOG", "UNLIKELY"), ("BLBASS", "UNLIKELY"), ("STBASS", "RARE"),
                ("FLUKE", "RARE"), ("BLUFSH", "RARE"), ("PORGY", "RARE"), ("WKFISH", "RARE")
            ]
        if spring:
            return [
                ("STBASS", "HIGH"), ("FLUKE", "HIGH"), ("TAUTOG", "LIKELY"), ("BLUFSH", "LIKELY"),
                ("WKFISH", "LIKELY"), ("PORGY", "LIKELY"), ("BLBASS", "UNLIKELY"), ("COD", "UNLIKELY")
            ]
        if summer:
            return [
                ("FLUKE", "HIGH"), ("STBASS", "HIGH"), ("BLUFSH", "HIGH"), ("PORGY", "HIGH"),
                ("BLBASS", "HIGH"), ("WKFISH", "LIKELY"), ("TAUTOG", "UNLIKELY"), ("COD", "RARE")
            ]
        return [
            ("STBASS", "HIGH"), ("TAUTOG", "HIGH"), ("BLUFSH", "HIGH"), ("BLBASS", "HIGH"),
            ("PORGY", "LIKELY"), ("WKFISH", "LIKELY"), ("FLUKE", "RARE"), ("COD", "UNLIKELY")
        ]

    # Default: INLAND_WARM (Seneca River, Oswego Inland, Erie Canal)
    if winter:
        return [
            ("PERCH", "HIGH"), ("WALLY", "LIKELY"), ("PIKE", "LIKELY"), ("BROWN", "UNLIKELY"),
            ("CATFSH", "UNLIKELY"), ("BASS", "RARE"), ("CARP", "RARE"), ("DRUM", "RARE")
        ]
    if spring:
        return [
            ("WALLY", "HIGH"), ("PERCH", "HIGH"), ("PIKE", "HIGH"), ("CATFSH", "HIGH"),
            ("CARP", "HIGH"), ("DRUM", "LIKELY"), ("BROWN", "LIKELY"), ("BASS", "UNLIKELY")
        ]
    if summer:
        return [
            ("BASS", "HIGH"), ("CATFSH", "HIGH"), ("CARP", "HIGH"), ("DRUM", "HIGH"),
            ("PERCH", "LIKELY"), ("WALLY", "LIKELY"), ("PIKE", "UNLIKELY"), ("BROWN", "RARE")
        ]
    return [
        ("BASS", "HIGH"), ("WALLY", "HIGH"), ("PERCH", "HIGH"), ("PIKE", "HIGH"),
        ("CATFSH", "LIKELY"), ("CARP", "LIKELY"), ("DRUM", "LIKELY"), ("BROWN", "UNLIKELY")
    ]

def _state(c, title, subtitle, color="amber"):
    c.fill("#080D12")
    c.rect(0, 0, 4, 31, fill=color)
    c.text_stroke(title.upper(), 10, 5, font="6x8", color="white", stroke="black")
    c.text_stroke(subtitle.upper(), 10, 20, font="4x5", color="#D7DEE5", stroke="black")

def _demo_water():
    return {
        "name": "SENECA RIVER", "kind": "RIVER", "group": "INLAND_WARM",
        "lat": 43.16, "lon": -76.33, "site": "USGS-04237496", "region": "CENTRAL NY",
        "ideal_cfs": (800.0, 3200.0), "high_cfs": 6000.0,
        "weather": None, "cfs": 2420.0, "water_c": 2.2, "wave_ft": None
    }

def _draw_waterway_icon(c, kind, x, y):
    if kind == "LAKE":
        c.sprite([
            "....BBBBBBBB....",
            "..BBWWWWWWWWBB..",
            ".BWWWWWWWWWWWWB.",
            ".BWW..WWWW..WWB.",
            "..BBWWWWWWWWBB..",
            "....BBBBBBBB...."
        ], x, y, legend={"B": "#C2A36B", "W": "#4CC3F7"})
    elif kind == "CREEK":
        c.sprite([
            ".....BBBBB......",
            "....BWWWWWB.....",
            "...BWWWBWWB.....",
            "....BWWWWWB.....",
            ".....BWWBWWB....",
            "......BBBBB....."
        ], x, y, legend={"B": "#9C7A4C", "W": "#5CE1E6"})
    elif kind == "OCEAN":
        c.sprite([
            ".WW....WW....WW.",
            "WWWW..WWWW..WWWW",
            "WWWWWWWWWWWWWWWW",
            ".BB....BB....BB.",
            "BBBB..BBBB..BBBB",
            "BBBBBBBBBBBBBBBB"
        ], x, y, legend={"W": "#AEE8FF", "B": "#2B8CBE"})
    else:
        c.sprite([
            "..BBBBWWWWBBBB..",
            ".BBBBWWWWWWBBBB.",
            "BBBBWWWWWWWWBBBB",
            "BBBBWWWWWWWWBBBB",
            ".BBBBWWWWWWBBBB.",
            "..BBBBWWWWBBBB.."
        ], x, y, legend={"B": "#52B788", "W": "#4CC3F7"})

def _draw_weather_icon(c, code, x, y):
    if code == 0 or code == 1:
        c.icon("sun", x, y, color="amber")
    elif code in [95, 96, 99]:
        c.icon("cloud", x, y, color="gray")
        c.icon("bolt", x + 8, y + 2, color="yellow")
    elif code in [71, 73, 75, 77, 85, 86]:
        c.icon("cloud", x, y, color="skyblue")
        c.sprite(["..*...*..", ".*...*..."], x + 2, y + 7, color="white")
    elif code in [51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82]:
        c.icon("cloud", x, y, color="skyblue")
        c.icon("drop", x + 3, y + 7, color="skyblue")
        c.icon("drop", x + 10, y + 7, color="skyblue")
    else:
        c.icon("cloud", x, y, color="gray")

def _temp_text(value):
    if value == None:
        return "--F"
    return str(int(float(value))) + "F"

def _water_temp_text(water):
    if water["water_c"] == None:
        return "--F"
    return str(int(float(water["water_c"]) * 9.0 / 5.0 + 32.0)) + "F"

def _live_or_state(c, report):
    if report["status"] == "error":
        _state(c, report["head"], report["sub"], "red")
        return None
    if report["status"] == "empty":
        c.fill("#07140D")
        c.rect(0, 0, 4, 31, fill="green")
        c.text_stroke("NO WATERWAYS", 10, 5, font="6x8", color="#64E88A")
        c.text_stroke("SELECT IN SETTINGS", 10, 20, font="4x5", color="white")
        return None
    return report["active"]

def conditions(c, ctx, slot_idx):
    report = _load(ctx, slot_idx)
    water = _live_or_state(c, report)
    if water == None:
        return
    demo = report["status"] == "demo"
    if demo:
        water = _demo_water()
        score = 72
        wx = {"air": 35, "code": 3, "wind": 6, "rain": 0, "recent_rain": 0, "pressure": 1016, "pressure_trend": 0.0}
        bg = "#087A36"
    else:
        score = _score(water)
        wx = _weather_values(water)
        bg = _score_color(score)

    c.fill(bg)
    _draw_waterway_icon(c, water["kind"], 4, 3)
    c.text_fit(water["name"], 23, 3, ["6x8", "5x7", "4x5"], color="white", maxw=80)

    c.text_stroke("WTR: " + _water_temp_text(water), 4, 14, font="5x7", color="#AEE8FF", stroke="black")
    c.text_stroke("AIR: " + _temp_text(wx["air"]), 4, 23, font="5x7", color="white", stroke="black")

    _draw_weather_icon(c, wx["code"], 104, 5)
    c.text_stroke(_weather_name(wx["code"]), 92, 24, font="4x5", color="white", stroke="black")

    if demo:
        c.badge("DEMO", 58, 23, color="white", bg="#5B4200", font="4x5", pad=1)

def water(c, ctx, slot_idx):
    report = _load(ctx, slot_idx)
    water = _live_or_state(c, report)
    if water == None:
        return
    demo = report["status"] == "demo"
    if demo:
        water = _demo_water()
        score = 72
        wx = {"air": 35, "code": 3, "wind": 6, "rain": 0, "recent_rain": 0, "pressure": 1016, "pressure_trend": 0.0}
    else:
        score = _score(water)
        wx = _weather_values(water)

    bg = _score_color(score)
    c.fill(bg)

    c.text_fit(water["name"], 4, 2, ["5x7", "4x5"], color="white", maxw=68)

    if water["kind"] == "RIVER" or water["kind"] == "CREEK":
        flow = "-- CFS" if water["cfs"] == None else str(int(water["cfs"])) + " CFS"
        c.text_fit(flow, 4, 12, ["7x12", "6x8", "5x7"], color="white", maxw=68)
        c.text_stroke("FLOW RATE", 4, 25, font="4x5", color="#E2ECE9", stroke="black")
    else:
        wave = "-- FT" if water["wave_ft"] == None else str(int(water["wave_ft"] * 10) / 10.0) + " FT"
        c.text_fit(wave, 4, 12, ["7x12", "6x8", "5x7"], color="white", maxw=68)
        c.text_stroke("WAVE HEIGHT", 4, 25, font="4x5", color="#E2ECE9", stroke="black")

    c.rect(74, 2, 74, 29, fill="#1B4332")

    clarity = _estimate_clarity(water, wx)
    c.text_stroke("EST CLARITY", 77, 2, font="4x5", color="#F5E8C8", stroke="black")
    c.text_fit(clarity, 77, 9, ["4x5"], color="white", maxw=50)

    c.text_stroke("EST SCORE", 77, 18, font="4x5", color="#F5E8C8", stroke="black")
    score_txt = str(score) + " " + _score_label(score)
    c.text_fit(score_txt, 77, 24, ["5x7", "4x5"], color="white", maxw=50)

def _render_species_slide(c, ctx, slide_num, slot_idx):
    report = _load(ctx, slot_idx)
    water = _live_or_state(c, report)
    if water == None:
        return
    demo = report["status"] == "demo"
    if demo:
        water = _demo_water()

    c.fill("#0A0F14")
    c.text_fit(water["name"], 3, 1, ["5x7", "4x5"], color="white", maxw=86)
    c.text("FISH " + str(slide_num) + "/2", 93, 2, font="4x5", color="#9BB1C2")

    month = ctx.now.month
    all_rows = _fish_likelihood(water, month)
    start = 0 if slide_num == 1 else 4
    rows = all_rows[start:start + 4]

    bg_colors = {
        "HIGH": "#0A7E3A",
        "LIKELY": "#F2AA0D",
        "UNLIKELY": "#FA7023",
        "RARE": "#FA2525"
    }

    for i in range(4):
        x = i * 32
        tile_w = 31
        fish = rows[i]
        label = fish[0]
        level = fish[1]
        c.rect(x, 10, x + tile_w - 1, 30, fill=bg_colors[level])
        spec = FISH_SPRITES.get(label, DEFAULT_FISH_SPRITE)
        c.sprite(spec["rows"], x + 6, 12, legend=spec["legend"])
        text_w = len(label) * 5 - 1
        text_x = x + int((tile_w - text_w) / 2)
        if text_x < x:
            text_x = x
        c.text(label, text_x, 23, font="4x5", color="white")

# Slot 1
def w1_cond(c, ctx): conditions(c, ctx, 0)
def w1_water(c, ctx): water(c, ctx, 0)
def w1_fish1(c, ctx): _render_species_slide(c, ctx, 1, 0)
def w1_fish2(c, ctx): _render_species_slide(c, ctx, 2, 0)

# Slot 2
def w2_cond(c, ctx): conditions(c, ctx, 1)
def w2_water(c, ctx): water(c, ctx, 1)
def w2_fish1(c, ctx): _render_species_slide(c, ctx, 1, 1)
def w2_fish2(c, ctx): _render_species_slide(c, ctx, 2, 1)