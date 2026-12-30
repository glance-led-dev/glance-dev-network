# PGA Week (64x32): the 2027 PGA Tour, one week at a time.
# Six pages make two scenes of about nine seconds each, so a turn is about 18
# seconds and it shares a playlist well.
#   No tournament this week: two holes, then the next two, through every hole.
#   Tournament week: the event and one of its holes, then the live leaders and a
#   hole once play starts.
# A hole plays out over its three pages: off the tee, on the way, at the pin.
# Leaderboard: ESPN public golf feed. Everything else is built in, so the screens
# still work with no network. Hole shapes: OpenStreetMap contributors (ODbL).
FEED = "https://site.api.espn.com/apis/v2/scoreboard/header"
# each hole: picture, (tee, landing spots, pin), corner used by the hole number
EVENTS = [
    {"name": "AMEX", "key": "AMERICAN EXPRESS", "s": (2027, 1, 21), "e": (2027, 1, 24), "main": "#0123A1", "acc": "#FFFFFF", "opp": False, "holes": [("assets/amex_h1.png", [(4, 11), (26, 12), (44, 11), (57, 5)], (0, 0, 10)), ("assets/amex_h2.png", [(12, 8), (57, 10)], (0, 12, 10)), ("assets/amex_h3.png", [(5, 9), (34, 15), (56, 8)], (0, 12, 10))], "cards": ["assets/amex_c1.png", "assets/amex_c2.png", "assets/amex_c3.png"]},
    {"name": "SENTRY", "key": "SENTRY", "s": (2027, 1, 27), "e": (2027, 1, 30), "main": "#011052", "acc": "#7AD0FF", "opp": False, "holes": [("assets/sentry_h1.png", [(8, 6), (56, 11)], (0, 12, 7)), ("assets/sentry_h2.png", [(9, 7), (36, 6), (56, 8)], (0, 0, 10)), ("assets/sentry_h3.png", [(7, 10), (28, 9), (45, 9), (56, 10)], (0, 12, 10))], "cards": ["assets/sentry_c1.png", "assets/sentry_c2.png", "assets/sentry_c3.png"]},
    {"name": "PEBBLE", "key": "PEBBLE", "s": (2027, 2, 4), "e": (2027, 2, 7), "main": "#011845", "acc": "#FFE040", "opp": False, "holes": [("assets/pebble_h1.png", [(1, 8), (24, 11), (39, 11), (56, 11)], (0, 12, 7)), ("assets/pebble_h2.png", [(1, 8), (33, 6), (56, 10)], (0, 0, 7)), ("assets/pebble_h3.png", [(7, 9), (56, 9)], (0, 0, 10))], "cards": ["assets/pebble_c1.png", "assets/pebble_c2.png", "assets/pebble_c3.png"]},
    {"name": "PHOENIX", "key": "PHOENIX", "s": (2027, 2, 11), "e": (2027, 2, 14), "main": "#013F10", "acc": "#FFD23C", "opp": False, "holes": [("assets/phoenix_h1.png", [(6, 11), (29, 12), (44, 12), (56, 10)], (0, 12, 10)), ("assets/phoenix_h2.png", [(14, 11), (56, 9)], (0, 0, 10)), ("assets/phoenix_h3.png", [(8, 11), (36, 11), (56, 10)], (0, 12, 10))], "cards": ["assets/phoenix_c1.png", "assets/phoenix_c2.png", "assets/phoenix_c3.png"]},
    {"name": "GENESIS", "key": "GENESIS INVITATIONAL", "s": (2027, 2, 18), "e": (2027, 2, 21), "main": "#300F04", "acc": "#E8B87A", "opp": False, "holes": [("assets/genesis_h1.png", [(14, 10), (55, 12)], (0, 12, 7)), ("assets/genesis_h2.png", [(7, 7), (37, 2), (56, 12)], (0, 12, 10)), ("assets/genesis_h3.png", [(5, 8), (35, 6), (56, 10)], (0, 0, 10))], "cards": ["assets/genesis_c1.png", "assets/genesis_c2.png", "assets/genesis_c3.png"]},
    {"name": "COGNIZANT", "key": "COGNIZANT", "s": (2027, 2, 25), "e": (2027, 2, 28), "main": "#01083F", "acc": "#4AD0F0", "opp": False, "holes": [("assets/cognizant_h1.png", [(9, 5), (56, 11)], (0, 12, 10)), ("assets/cognizant_h2.png", [(4, 14), (36, 4), (56, 14)], (0, 0, 10)), ("assets/cognizant_h3.png", [(13, 9), (56, 11)], (0, 0, 10))], "cards": ["assets/cognizant_c1.png", "assets/cognizant_c2.png", "assets/cognizant_c3.png"]},
    {"name": "CADILLAC", "key": "CADILLAC", "s": (2027, 3, 4), "e": (2027, 3, 7), "main": "#03030F", "acc": "#D8C050", "opp": False, "holes": [("assets/cadillac_h1.png", [(3, 11), (24, 9), (44, 8), (56, 10)], (0, 12, 10)), ("assets/cadillac_h2.png", [(4, 7), (56, 7)], (0, 0, 10)), ("assets/cadillac_h3.png", [(4, 7), (35, 13), (56, 7)], (0, 0, 10))], "cards": ["assets/cadillac_c1.png", "assets/cadillac_c2.png", "assets/cadillac_c3.png"]},
    {"name": "PLAYERS", "key": "PLAYERS", "s": (2027, 3, 11), "e": (2027, 3, 14), "main": "#010823", "acc": "#FFD23C", "opp": False, "holes": [("assets/players_h1.png", [(8, 8), (28, 12), (45, 8), (56, 7)], (0, 0, 10)), ("assets/players_h2.png", [(13, 6), (52, 11)], (0, 0, 10)), ("assets/players_h3.png", [(6, 6), (35, 12), (56, 6)], (0, 12, 10))], "cards": ["assets/players_c1.png", "assets/players_c2.png", "assets/players_c3.png"]},
    {"name": "BAY HILL", "key": "ARNOLD PALMER", "s": (2027, 3, 18), "e": (2027, 3, 21), "main": "#690308", "acc": "#FFD23C", "opp": False, "holes": [("assets/bayhill_h1.png", [(13, 4), (29, 16), (43, 11), (46, 2)], (0, 0, 7)), ("assets/bayhill_h2.png", [(10, 8), (56, 10)], (0, 0, 10)), ("assets/bayhill_h3.png", [(5, 10), (35, 9), (56, 10)], (0, 0, 10))], "cards": ["assets/bayhill_c1.png", "assets/bayhill_c2.png", "assets/bayhill_c3.png"]},
    {"name": "HOUSTON", "key": "HOUSTON", "s": (2027, 3, 25), "e": (2027, 3, 28), "main": "#010F3F", "acc": "#F06A1E", "opp": False, "holes": [("assets/houston_h1.png", [(3, 9), (27, 14), (44, 12), (56, 9)], (0, 12, 10)), ("assets/houston_h2.png", [(11, 10), (54, 10)], (0, 0, 10)), ("assets/houston_h3.png", [(8, 9), (28, 7), (45, 9), (56, 12)], (0, 0, 10))], "cards": ["assets/houston_c1.png", "assets/houston_c2.png", "assets/houston_c3.png"]},
    {"name": "TEXAS", "key": "TEXAS OPEN", "s": (2027, 4, 1), "e": (2027, 4, 4), "main": "#00353F", "acc": "#FFD23C", "opp": False, "holes": [("assets/valero_h1.png", [(9, 11), (57, 7)], (0, 0, 10)), ("assets/valero_h2.png", [(8, 11), (35, 13), (56, 9)], (0, 12, 10)), ("assets/valero_h3.png", [(5, 10), (27, 9), (46, 12), (56, 9)], (0, 0, 10))], "cards": ["assets/valero_c1.png", "assets/valero_c2.png", "assets/valero_c3.png"]},
    {"name": "MASTERS", "key": "MASTERS", "s": (2027, 4, 8), "e": (2027, 4, 11), "main": "#011808", "acc": "#FFE030", "opp": False, "holes": [("assets/masters_h1.png", [(6, 13), (35, 11), (56, 13)], (0, 12, 6)), ("assets/masters_h2.png", [(5, 7), (26, 14), (44, 12), (56, 7)], (0, 0, 7)), ("assets/masters_h3.png", [(3, 13), (33, 11), (56, 11)], (0, 12, 7)), ("assets/masters_h4.png", [(5, 11), (56, 11)], (0, 0, 7)), ("assets/masters_h5.png", [(4, 3), (33, 11), (56, 6)], (0, 0, 7)), ("assets/masters_h6.png", [(7, 9), (56, 8)], (0, 12, 7)), ("assets/masters_h7.png", [(5, 10), (36, 10), (56, 9)], (0, 0, 7)), ("assets/masters_h8.png", [(1, 8), (24, 9), (42, 9), (56, 9)], (0, 12, 7)), ("assets/masters_h9.png", [(5, 13), (35, 15), (57, 7)], (0, 0, 7)), ("assets/masters_h10.png", [(4, 8), (35, 10), (57, 6)], (0, 0, 10)), ("assets/masters_h11.png", [(4, 10), (34, 8), (56, 9)], (0, 0, 9)), ("assets/masters_h12.png", [(8, 8), (54, 9)], (0, 12, 10)), ("assets/masters_h13.png", [(5, 3), (26, 14), (44, 14), (56, 2)], (0, 12, 10)), ("assets/masters_h14.png", [(5, 8), (35, 11), (56, 7)], (0, 0, 10)), ("assets/masters_h15.png", [(4, 13), (26, 10), (45, 10), (56, 9)], (0, 0, 10)), ("assets/masters_h16.png", [(9, 7), (55, 8)], (0, 0, 10)), ("assets/masters_h17.png", [(5, 9), (34, 11), (56, 8)], (0, 0, 10)), ("assets/masters_h18.png", [(1, 11), (33, 6), (56, 11)], (0, 0, 10))], "cards": ["assets/masters_c1.png", "assets/masters_c2.png", "assets/masters_c3.png", "assets/masters_c4.png", "assets/masters_c5.png", "assets/masters_c6.png"]},
    {"name": "HERITAGE", "key": "HERITAGE", "s": (2027, 4, 15), "e": (2027, 4, 18), "main": "#010F4F", "acc": "#E02430", "opp": False, "holes": [("assets/heritage_h1.png", [(8, 8), (36, 11), (56, 7)], (0, 0, 10)), ("assets/heritage_h2.png", [(13, 10), (56, 10)], (0, 12, 10)), ("assets/heritage_h3.png", [(7, 8), (36, 12), (56, 6)], (0, 0, 10))], "cards": ["assets/heritage_c1.png", "assets/heritage_c2.png", "assets/heritage_c3.png"]},
    {"name": "ZURICH", "key": "ZURICH", "s": (2027, 4, 22), "e": (2027, 4, 25), "main": "#040F62", "acc": "#FFD23C", "opp": False, "holes": [("assets/zurich_h1.png", [(8, 8), (36, 4), (56, 10)], (0, 0, 10)), ("assets/zurich_h2.png", [(8, 8), (56, 7)], (0, 12, 10)), ("assets/zurich_h3.png", [(4, 13), (26, 7), (44, 7), (56, 13)], (0, 0, 10))], "cards": ["assets/zurich_c1.png", "assets/zurich_c2.png", "assets/zurich_c3.png"]},
    {"name": "NELSON", "key": "BYRON NELSON", "s": (2027, 4, 29), "e": (2027, 5, 2), "main": "#7E0B03", "acc": "#FFD88A", "opp": False, "holes": [("assets/nelson_h1.png", [(4, 10), (27, 9), (44, 8), (56, 10)], (0, 0, 7)), ("assets/nelson_h2.png", [(7, 9), (40, 12), (56, 8)], (0, 0, 10)), ("assets/nelson_h3.png", [(8, 9), (53, 10)], (0, 0, 10))], "cards": ["assets/nelson_c1.png", "assets/nelson_c2.png", "assets/nelson_c3.png"]},
    {"name": "VALSPAR", "key": "VALSPAR", "s": (2027, 5, 6), "e": (2027, 5, 9), "main": "#012362", "acc": "#FF4A8A", "opp": False, "holes": [("assets/valspar_h1.png", [(6, 13), (35, 5), (56, 15)], (0, 0, 10)), ("assets/valspar_h2.png", [(11, 10), (56, 9)], (0, 0, 10)), ("assets/valspar_h3.png", [(10, 8), (37, 10), (56, 8)], (0, 0, 10))], "cards": ["assets/valspar_c1.png", "assets/valspar_c2.png", "assets/valspar_c3.png"]},
    {"name": "TRUIST", "key": "TRUIST", "s": (2027, 5, 13), "e": (2027, 5, 16), "main": "#18033F", "acc": "#C8A0F0", "opp": False, "holes": [("assets/truist_h1.png", [(3, 14), (34, 7), (56, 13)], (0, 0, 10)), ("assets/truist_h2.png", [(12, 8), (56, 11)], (0, 12, 10)), ("assets/truist_h3.png", [(4, 7), (34, 11), (56, 6)], (0, 0, 10))], "cards": ["assets/truist_c1.png", "assets/truist_c2.png", "assets/truist_c3.png"]},
    {"name": "MYRTLE", "key": "MYRTLE", "s": (2027, 5, 13), "e": (2027, 5, 16), "main": "#003F4F", "acc": "#FFD23C", "opp": True, "holes": [("assets/myrtle_h1.png", [(12, 11), (56, 11)], (0, 12, 7)), ("assets/myrtle_h2.png", [(4, 6), (28, 6), (43, 5), (49, 16)], (0, 0, 10)), ("assets/myrtle_h3.png", [(9, 10), (36, 13), (56, 8)], (0, 0, 10))], "cards": ["assets/myrtle_c1.png", "assets/myrtle_c2.png", "assets/myrtle_c3.png"]},
    {"name": "PGA CHAMP", "key": "PGA CHAMPIONSHIP", "s": (2027, 5, 20), "e": (2027, 5, 23), "main": "#010418", "acc": "#E8C24A", "opp": False, "holes": [("assets/pgachamp_h1.png", [(6, 5), (35, 8), (56, 6)], (0, 12, 7)), ("assets/pgachamp_h2.png", [(8, 11), (36, 8), (56, 12)], (0, 0, 7)), ("assets/pgachamp_h3.png", [(6, 7), (27, 10), (44, 11), (56, 7)], (0, 12, 10))], "cards": ["assets/pgachamp_c1.png", "assets/pgachamp_c2.png", "assets/pgachamp_c3.png"]},
    {"name": "SCHWAB", "key": "SCHWAB", "s": (2027, 5, 27), "e": (2027, 5, 30), "main": "#010823", "acc": "#E8C24A", "opp": False, "holes": [("assets/schwab_h1.png", [(9, 5), (36, 15), (56, 3)], (0, 0, 7)), ("assets/schwab_h2.png", [(9, 9), (56, 9)], (0, 0, 7)), ("assets/schwab_h3.png", [(8, 11), (36, 8), (56, 11)], (0, 0, 7))], "cards": ["assets/schwab_c1.png", "assets/schwab_c2.png", "assets/schwab_c3.png"]},
    {"name": "MEMORIAL", "key": "MEMORIAL TOURNAMENT", "s": (2027, 6, 3), "e": (2027, 6, 6), "main": "#011808", "acc": "#FFD88A", "opp": False, "holes": [("assets/memorial_h1.png", [(4, 10), (26, 10), (44, 10), (56, 11)], (0, 0, 10)), ("assets/memorial_h2.png", [(10, 10), (56, 7)], (0, 0, 10)), ("assets/memorial_h3.png", [(1, 12), (33, 6), (56, 12)], (0, 0, 10))], "cards": ["assets/memorial_c1.png", "assets/memorial_c2.png", "assets/memorial_c3.png"]},
    {"name": "CANADIAN", "key": "CANADIAN", "s": (2027, 6, 10), "e": (2027, 6, 13), "main": "#950308", "acc": "#FFFFFF", "opp": False, "holes": [("assets/canada_h1.png", [(7, 10), (27, 6), (44, 9), (56, 10)], (0, 12, 10))], "cards": ["assets/canada_c1.png", "assets/canada_c2.png", "assets/canada_c3.png"]},
    {"name": "U.S. OPEN", "key": "U.S. OPEN", "s": (2027, 6, 17), "e": (2027, 6, 20), "main": "#010830", "acc": "#E02A3A", "opp": False, "holes": [("assets/usopen_h1.png", [(16, 11), (47, 11)], (0, 0, 7)), ("assets/usopen_h2.png", [(8, 13), (36, 7), (56, 12)], (0, 0, 7)), ("assets/usopen_h3.png", [(5, 6), (26, 13), (44, 12), (56, 5)], (0, 0, 10))], "cards": ["assets/usopen_c1.png", "assets/usopen_c2.png", "assets/usopen_c3.png"]},
    {"name": "TRAVELERS", "key": "TRAVELERS", "s": (2027, 6, 24), "e": (2027, 6, 27), "main": "#7E0308", "acc": "#FFFFFF", "opp": False, "holes": [("assets/travelers_h1.png", [(8, 9), (36, 10), (56, 9)], (0, 0, 10)), ("assets/travelers_h2.png", [(11, 10), (55, 10)], (0, 12, 10)), ("assets/travelers_h3.png", [(6, 12), (39, 5), (56, 13)], (0, 0, 10))], "cards": ["assets/travelers_c1.png", "assets/travelers_c2.png", "assets/travelers_c3.png"]},
    {"name": "DEERE", "key": "DEERE", "s": (2027, 7, 1), "e": (2027, 7, 4), "main": "#033008", "acc": "#FFD820", "opp": False, "holes": [("assets/deere_h1.png", [(3, 11), (34, 9), (56, 11)], (0, 0, 10)), ("assets/deere_h2.png", [(13, 7), (42, 11)], (0, 12, 10)), ("assets/deere_h3.png", [(4, 13), (34, 9), (56, 13)], (0, 12, 10))], "cards": ["assets/deere_c1.png", "assets/deere_c2.png", "assets/deere_c3.png"]},
    {"name": "SCOTTISH", "key": "SCOTTISH", "s": (2027, 7, 8), "e": (2027, 7, 11), "main": "#010F4F", "acc": "#C8A0E0", "opp": False, "holes": [("assets/scottish_h1.png", [(10, 6), (37, 11), (56, 4)], (0, 0, 10)), ("assets/scottish_h2.png", [(10, 11), (56, 9)], (0, 12, 10)), ("assets/scottish_h3.png", [(7, 13), (35, 11), (56, 10)], (0, 0, 10))], "cards": ["assets/scottish_c1.png", "assets/scottish_c2.png", "assets/scottish_c3.png"]},
    {"name": "ISCO", "key": "ISCO", "s": (2027, 7, 8), "e": (2027, 7, 11), "main": "#01234F", "acc": "#7AE0FF", "opp": True, "holes": [("assets/isco_h1.png", [(5, 4), (23, 13), (43, 15), (56, 8)], (0, 12, 6))], "cards": ["assets/isco_c1.png", "assets/isco_c2.png", "assets/isco_c3.png"]},
    {"name": "THE OPEN", "key": "THE OPEN", "s": (2027, 7, 15), "e": (2027, 7, 18), "main": "#01040F", "acc": "#FFE040", "opp": False, "holes": [("assets/theopen_h1.png", [(6, 10), (35, 9), (56, 10)], (0, 0, 6)), ("assets/theopen_h2.png", [(4, 11), (33, 11), (56, 12)], (0, 12, 10)), ("assets/theopen_h3.png", [(5, 10), (35, 11), (56, 11)], (0, 0, 10))], "cards": ["assets/theopen_c1.png", "assets/theopen_c2.png", "assets/theopen_c3.png"]},
    {"name": "PUNTACANA", "key": "CORALES", "s": (2027, 7, 15), "e": (2027, 7, 18), "main": "#003F3D", "acc": "#FFE8A0", "opp": True, "holes": [], "cards": ["assets/corales_c1.png", "assets/corales_c2.png", "assets/corales_c3.png"]},
    {"name": "3M OPEN", "key": "3M OPEN", "s": (2027, 7, 22), "e": (2027, 7, 25), "main": "#950303", "acc": "#FFFFFF", "opp": False, "holes": [("assets/threem_h1.png", [(8, 12), (36, 11), (56, 11)], (0, 0, 7)), ("assets/threem_h2.png", [(9, 12), (56, 7)], (0, 0, 10)), ("assets/threem_h3.png", [(6, 13), (28, 14), (47, 6), (56, 14)], (0, 0, 10))], "cards": ["assets/threem_c1.png", "assets/threem_c2.png", "assets/threem_c3.png"]},
    {"name": "SOMPO", "key": "SOMPO", "s": (2027, 7, 29), "e": (2027, 8, 1), "main": "#4F030F", "acc": "#FFC890", "opp": False, "holes": [("assets/sompo_h1.png", [(4, 3), (26, 14), (45, 12), (56, 8)], (0, 12, 10))], "cards": ["assets/sompo_c1.png", "assets/sompo_c2.png", "assets/sompo_c3.png"]},
    {"name": "GO CHAMP", "key": "RAYMOND JAMES", "s": (2027, 8, 5), "e": (2027, 8, 8), "main": "#010F4F", "acc": "#FFD23C", "opp": False, "holes": [("assets/go_h1.png", [(7, 11), (31, 10), (46, 7), (56, 10)], (0, 12, 10)), ("assets/go_h2.png", [(14, 12), (56, 9)], (0, 12, 10)), ("assets/go_h3.png", [(5, 9), (35, 10), (56, 8)], (0, 0, 10))], "cards": ["assets/go_c1.png", "assets/go_c2.png", "assets/go_c3.png"]},
    {"name": "ST. JUDE", "key": "ST. JUDE", "s": (2027, 8, 12), "e": (2027, 8, 15), "main": "#7E030F", "acc": "#FFFFFF", "opp": False, "holes": [("assets/stjude_h1.png", [(12, 10), (54, 7)], (0, 12, 9)), ("assets/stjude_h2.png", [(10, 11), (56, 12)], (0, 0, 10)), ("assets/stjude_h3.png", [(8, 4), (37, 16), (56, 2)], (0, 12, 10))], "cards": ["assets/stjude_c1.png", "assets/stjude_c2.png", "assets/stjude_c3.png"]},
    {"name": "BMW", "key": "BMW", "s": (2027, 8, 19), "e": (2027, 8, 22), "main": "#042373", "acc": "#8AE0C0", "opp": False, "holes": [("assets/bmw_h1.png", [(1, 10), (22, 6), (44, 14), (56, 8)], (0, 0, 10)), ("assets/bmw_h2.png", [(14, 10), (53, 8)], (0, 0, 10)), ("assets/bmw_h3.png", [(6, 10), (35, 8), (56, 11)], (0, 12, 10))], "cards": ["assets/bmw_c1.png", "assets/bmw_c2.png", "assets/bmw_c3.png"]},
    {"name": "TOUR CH.", "key": "TOUR CHAMPIONSHIP", "s": (2027, 8, 26), "e": (2027, 8, 29), "main": "#010418", "acc": "#FFD23C", "opp": False, "holes": [("assets/tourchamp_h1.png", [(14, 9), (54, 9)], (0, 0, 10)), ("assets/tourchamp_h2.png", [(8, 6), (36, 12), (56, 5)], (0, 0, 10)), ("assets/tourchamp_h3.png", [(8, 9), (27, 13), (44, 9), (56, 8)], (0, 0, 10))], "cards": ["assets/tourchamp_c1.png", "assets/tourchamp_c2.png", "assets/tourchamp_c3.png"]},
]
HOLES = [h for e in EVENTS for h in e["holes"]]
FOLD = {"\u00c5": "A", "\u00e5": "a", "\u00f8": "o", "\u00d8": "O", "\u00f6": "o", "\u00e9": "e", "\u00e1": "a", "\u00ed": "i", "\u00f1": "n", "\u00f3": "o", "\u00fa": "u", "\u00fc": "u", "\u00e4": "a", "\u00c9": "E", "\u00c1": "A"}

def days(t):
    y, m, d = t[0], t[1], t[2]
    if m <= 2:
        y = y - 1
    era = y // 400
    yoe = y - era * 400
    doy = (153 * (m - 3 if m > 2 else m + 9) + 2) // 5 + d - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468

def today(ctx):
    return (ctx.now.unix - 5 * 3600) // 86400

def upcoming(ctx):
    # the next event, or the one being played; it stays up the day after it ends
    t = today(ctx)
    main = None
    for ev in EVENTS:
        if days(ev["e"]) + 1 >= t and not ev["opp"]:
            main = ev
            break
    if main != None and ctx.inputs.get("week", "Main event") == "Opposite field event":
        for ev in EVENTS:
            if ev["opp"] and ev["s"] == main["s"]:
                return ev
    return main

def in_week(ctx, ev):
    d = days(ev["s"])
    # day 0 (1970-01-01) was a Thursday, so (d + 3) % 7 is days since Monday
    return today(ctx) >= d - (d + 3) % 7

def leaders(ctx, ev):
    if ctx.inputs.get("_demo", "") == "" and today(ctx) < days(ev["s"]):
        return None
    r = http.get(FEED, params = {"sport": "golf", "league": "pga"}, ttl_seconds = 60)
    if r["status_code"] != 200 or r["json"] == None:
        return None
    for sp in r["json"].get("sports", []) or []:
        for lg in sp.get("leagues", []) or []:
            for e in lg.get("events", []) or []:
                ps = e.get("competitors", []) or []
                if ev["key"] in (e.get("name", "") or "").upper() and e.get("status", "") != "pre" and ps:
                    return {"final": e.get("status", "") == "post", "rows": ps}
    return None

def last(p):
    n = p.get("lastName", "") or p.get("displayName", "") or ""
    for k in FOLD:
        n = n.replace(k, FOLD[k])
    return n.upper()

def clip(c, s, w):
    for f in ("4x5", "picopixel"):
        if c.text_width(s, f) <= w:
            return s, f
    for n in range(len(s), 0, -1):
        if c.text_width(s[:n], "picopixel") <= w:
            return s[:n], "picopixel"
    return "", "picopixel"

def board(c, ev, b, start):
    masters = ev["name"] == "MASTERS"
    bg, ink, dim, red, over, lead = "#000000", "#FFFFFF", "#8C96A8", "#FF4A4A", "#5AD07A", ev["acc"]
    if masters:
        # the white scoreboard with green letters
        bg, ink, dim, red, over, lead = "#F2F2E6", "#0A4A2A", "#5A7A66", "#C8101E", "#0A4A2A", "#0A4A2A"
    c.fill(bg)
    c.rect(0, 0, 63, 6, fill = ev["main"])
    st = b["rows"][0].get("status", {}) or {}
    tag = "FINAL" if b["final"] else "R%d" % int(st.get("period", 1) or 1)
    w = c.text_width(tag, "picopixel")
    c.text(tag, 63 - w, 1, font = "picopixel", color = "#FFFFFF")
    s, f = clip(c, ev["name"], 59 - w)
    c.text(s, 2, 1, font = f, color = ev["acc"])
    y = 8
    for i, p in enumerate(b["rows"][start:start + 4]):
        st = p.get("status", {}) or {}
        thru = int(st.get("thru", 0) or 0)
        th = "F" if (b["final"] or thru >= 18 or st.get("state", "") == "post") else ("-" if thru == 0 else str(thru))
        score = str(p.get("score", "") or "E")
        pos = str(int(p.get("place", 0) or start + i + 1))
        c.text(pos, 1, y, font = "picopixel", color = lead)
        c.text(th, 63 - c.text_width(th, "picopixel"), y, font = "picopixel", color = dim)
        x = 54 - c.text_width(score, "picopixel")
        c.text(score, x, y, font = "picopixel", color = red if score.startswith("-") else (over if score.startswith("+") else ink))
        px = 3 + c.text_width(pos, "picopixel")
        s, f = clip(c, last(p), x - 2 - px)
        c.text(s, px, y, font = f, color = ink)
        y += 6

def flight(way):
    # one list of points per shot, each a low arc
    out = []
    for i in range(len(way) - 1):
        a, b = way[i], way[i + 1]
        dx, dy = b[0] - a[0], b[1] - a[1]
        m = max(abs(dx), abs(dy), 1)
        lift = min(5, m * 0.16)
        if lift > min(a[1], b[1]):
            lift = -lift * 0.5
        pts = []
        for j in range(1, m + 1):
            t = j / m
            pts.append((int(a[0] + dx * t + 0.5), max(0, min(19, int(a[1] + dy * t - lift * 4 * t * (1 - t) + 0.5)))))
        out.append(pts)
    return out

def play(c, hole, step):
    img, way, plate = hole
    c.image(img, 0, 0)
    shots = flight(way)
    n = len(shots)
    if n == 1:
        pts = shots[0][:max(1, len(shots[0]) * (step + 1) // 3)]
    elif n == 2:
        pts = shots[0] + [[], shots[1][:len(shots[1]) // 2], shots[1]][step]
    else:
        pts = [p for s in shots[:step + 1] for p in s]
    for p in pts:
        # keep the line behind the hole number
        if not (plate[0] <= p[0] and p[0] < plate[0] + plate[2] and plate[1] <= p[1] and p[1] < plate[1] + 7):
            c.pixel(p[0], p[1], "#FF2704")
    x, y = pts[-1]
    if step == 2:
        # holed out
        for d in ((-2, 0), (2, 0), (-1, 1), (1, 1)):
            if 0 <= x + d[0] and x + d[0] < 64 and y + d[1] < 19:
                c.pixel(x + d[0], y + d[1], "#FFE030")
    c.pixel(x, y, "#FFFFFF")

def next_hole(ctx, slot):
    # Two holes per refresh, then the next two. 41 spreads the courses out. A full
    # pass over all the holes nudges the start by one, so a playlist that always
    # lands on the same beat still gets to every hole.
    n = len(HOLES)
    turn = ctx.now.unix // 120  # same length as refresh in the manifest
    return HOLES[((turn * 2 + slot + turn // n) * 41) % n]

def scene(c, ctx, slot, step):
    m = ctx.now.unix // 60
    ev = upcoming(ctx)
    demo = ctx.inputs.get("_demo", "") != ""
    if ev == None or not (demo or in_week(ctx, ev)):
        # quiet week: tour the holes, two at a time
        return play(c, next_hole(ctx, slot), step)
    if slot == 0:
        b = leaders(ctx, ev)
        if b != None:
            # top four, then a look at the next four
            return board(c, ev, b, 4 if step == 2 and len(b["rows"]) > 4 else 0)
        return c.image(ev["cards"][m % len(ev["cards"])], 0, 0)
    if ev["holes"]:
        return play(c, ev["holes"][m % len(ev["holes"])], step)
    return c.image(ev["cards"][(m + 1) % len(ev["cards"])], 0, 0)

def s1a(c, ctx):
    scene(c, ctx, 0, 0)

def s1b(c, ctx):
    scene(c, ctx, 0, 1)

def s1c(c, ctx):
    scene(c, ctx, 0, 2)

def s2a(c, ctx):
    scene(c, ctx, 1, 0)

def s2b(c, ctx):
    scene(c, ctx, 1, 1)

def s2c(c, ctx):
    scene(c, ctx, 1, 2)
