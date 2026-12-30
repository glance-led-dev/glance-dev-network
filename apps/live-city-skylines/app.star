# City Sky - one city's skyline under its real sky.
#
# Pick a city. The sun crosses from sunrise at the left to sunset at the right,
# and the moon, in its real phase, does the same by night: read them like the
# hand of a clock. Clouds, rain, snow, fog, storms and wind follow the forecast
# for this hour, and the city lights up after dark. No text at all.
#
# DATA: MET Norway (api.met.no, CC BY 4.0), no key. One download covers the days
# ahead hour by hour, so it is fetched at most every 3 hours, as they ask.
# Open-Meteo is the backup. With neither, the time of day still shows. Sunrise,
# sunset and the moon are worked out here from the date and place.
#
# Skylines are simplified and drawn by hand, not surveyed. In each entry:
# "fill" is ordinary buildings [lowest, tallest, first column, last column] in
# the "mix" colors, "ridge" the hills behind, "blocks" towers as [column, width,
# height, color, roof], and "art" landmarks as [name, column, rows above street].
 
CITIES = {
    "New York": {"lat": 40.758, "lon": -73.9855, "ground": "river", "fill": [3, 6, 0, 57], "mix": "gsp", "ridge": [], "blocks": [[0, 3, 8, "g", ""], [4, 3, 11, "p", ""], [8, 1, 21, "b", ""], [10, 3, 9, "s", ""], [13, 1, 20, "s", ""], [15, 2, 17, "w", ""], [18, 3, 13, "g", ""], [26, 3, 17, "b", "s"], [29, 3, 11, "k", ""], [37, 3, 17, "b", "r"], [41, 2, 15, "b", "l"], [43, 3, 9, "g", ""], [46, 3, 6, "p", ""], [49, 3, 11, "k", "t"]], "art": [["chrysler", 21, 0], ["empire", 31, 0], ["wtc", 53, 0], ["liberty", 59, -1]], "seed": 40, "snowy": 0, "hills": "green", "place": ["40.7580", "-73.9855"]},
    "Chicago": {"lat": 41.8826, "lon": -87.6226, "ground": "lake", "fill": [4, 9, 0, 63], "mix": "gskb", "ridge": [], "blocks": [[0, 3, 7, "p", ""], [6, 3, 10, "g", ""], [9, 3, 12, "s", ""], [12, 3, 14, "p", "t"], [22, 3, 13, "k", ""], [25, 3, 11, "g", ""], [28, 3, 15, "b", "s"], [31, 3, 18, "w", ""], [35, 3, 13, "k", "r"], [38, 3, 19, "b", ""], [42, 3, 17, "b", "s"], [46, 3, 12, "g", ""], [49, 3, 10, "k", ""], [58, 3, 13, "s", ""], [61, 3, 8, "g", ""]], "art": [["willis", 16, 0], ["hancock", 52, 0], ["smallwheel", 58, 0]], "seed": 71, "snowy": 0, "hills": "green", "place": ["41.8826", "-87.6226"]},
    "San Francisco": {"lat": 37.7936, "lon": -122.3965, "ground": "bay", "fill": [2, 6, 14, 50], "mix": "wsg", "ridge": [[0, 20], [14, 19], [40, 20], [46, 17], [52, 16], [63, 17]], "blocks": [[17, 3, 9, "g", ""], [20, 2, 12, "b", ""], [31, 3, 13, "k", ""], [34, 2, 9, "s", ""], [42, 3, 8, "w", ""]], "art": [["baybridge", 0, 0], ["salesforce", 25, 0], ["transamerica", 36, 0], ["coit", 46, 3], ["ggate", 50, 0]], "seed": 102, "snowy": 0, "hills": "green", "place": ["37.7936", "-122.3965"]},
    "Los Angeles": {"lat": 34.0522, "lon": -118.2437, "ground": "palms", "fill": [1, 3, 0, 63], "mix": "wsgp", "ridge": [[0, 17], [6, 14], [12, 12], [18, 13], [26, 10], [33, 12], [40, 9], [48, 12], [55, 11], [63, 14]], "blocks": [[18, 3, 9, "g", ""], [21, 3, 12, "s", ""], [24, 3, 16, "b", "s"], [28, 3, 13, "k", ""], [31, 4, 15, "w", "t"], [36, 3, 12, "p", ""], [39, 3, 13, "g", ""], [42, 3, 10, "b", ""], [45, 3, 8, "s", ""], [8, 3, 5, "g", ""], [52, 3, 5, "b", ""]], "art": [["palm", 3, 0], ["palm", 13, 0], ["palm", 50, 0], ["palm", 58, 0]], "seed": 133, "snowy": 1, "hills": "brown", "place": ["34.0522", "-118.2437"]},
    "Seattle": {"lat": 47.6062, "lon": -122.3321, "ground": "bay", "fill": [2, 5, 0, 63], "mix": "gsb", "ridge": [[0, 21], [20, 20], [34, 18], [40, 13], [44, 8], [47, 6], [50, 6], [53, 9], [57, 14], [63, 19]], "blocks": [[17, 3, 7, "g", ""], [20, 3, 9, "s", ""], [23, 2, 11, "b", ""], [26, 3, 13, "g", ""], [29, 3, 18, "k", ""], [32, 2, 13, "b", ""], [34, 3, 11, "g", ""], [37, 3, 9, "s", ""], [40, 3, 7, "b", ""]], "art": [["needle", 8, 0], ["boat", 54, -3]], "seed": 164, "snowy": 5, "hills": "green", "place": ["47.6062", "-122.3321"]},
    "Denver": {"lat": 39.7392, "lon": -104.9903, "ground": "park", "fill": [2, 4, 6, 58], "mix": "pgs", "ridge": [[0, 16], [6, 13], [11, 14], [17, 10], [22, 12], [28, 9], [34, 12], [41, 10], [46, 13], [52, 11], [58, 14], [63, 13]], "blocks": [[14, 3, 8, "g", ""], [17, 2, 12, "b", "s"], [20, 3, 9, "s", ""], [29, 3, 13, "k", ""], [32, 3, 15, "s", ""], [35, 2, 11, "g", ""], [37, 3, 12, "b", ""], [41, 3, 9, "p", ""], [45, 3, 6, "g", ""]], "art": [["cashreg", 23, 0], ["cityhall", 50, 0]], "seed": 195, "snowy": 3, "hills": "green", "place": ["39.7392", "-104.9903"]},
    "Dallas": {"lat": 32.7767, "lon": -96.797, "ground": "park", "fill": [2, 4, 14, 60], "mix": "gsb", "ridge": [], "blocks": [[18, 3, 8, "g", ""], [21, 3, 14, "b", "l"], [25, 3, 17, "k", "s"], [28, 3, 11, "s", ""], [31, 3, 20, "e", ""], [35, 3, 13, "g", ""], [38, 3, 16, "p", "d"], [42, 3, 10, "b", ""], [45, 3, 12, "w", ""], [49, 3, 7, "s", ""]], "art": [["reunion", 8, 0]], "seed": 226, "snowy": 0, "hills": "green", "place": ["32.7767", "-96.7970"]},
    "Houston": {"lat": 29.7604, "lon": -95.3698, "ground": "park", "fill": [2, 5, 4, 60], "mix": "gsb", "ridge": [], "blocks": [[10, 3, 9, "s", ""], [14, 3, 12, "b", ""], [18, 3, 14, "g", ""], [21, 4, 18, "b", ""], [26, 3, 13, "k", ""], [29, 4, 20, "g", ""], [34, 4, 17, "p", "t"], [39, 3, 14, "b", ""], [42, 3, 11, "s", ""], [46, 3, 13, "k", ""], [50, 3, 8, "g", ""]], "art": [], "seed": 257, "snowy": 0, "hills": "green", "place": ["29.7604", "-95.3698"]},
    "Miami": {"lat": 25.7617, "lon": -80.1918, "ground": "bay", "fill": [2, 7, 0, 63], "mix": "wb", "ridge": [], "blocks": [[2, 2, 8, "w", ""], [5, 3, 11, "b", ""], [9, 2, 13, "w", ""], [12, 3, 16, "b", ""], [16, 3, 12, "w", ""], [19, 3, 18, "w", ""], [23, 2, 14, "b", ""], [26, 3, 11, "g", ""], [29, 3, 13, "s", "t"], [33, 3, 15, "b", ""], [37, 3, 10, "w", ""], [41, 3, 13, "w", ""], [45, 3, 16, "b", ""], [49, 2, 12, "w", ""], [52, 3, 15, "w", "d"], [56, 3, 9, "b", ""]], "art": [["palm", 0, 0], ["palm", 40, 0], ["palm", 60, 0], ["boat", 30, -3]], "seed": 288, "snowy": 0, "hills": "green", "place": ["25.7617", "-80.1918"]},
    "Las Vegas": {"lat": 36.1147, "lon": -115.1728, "ground": "desert", "fill": [1, 3, 0, 63], "mix": "swp", "ridge": [[0, 20], [8, 17], [16, 18], [24, 15], [32, 18], [40, 14], [48, 16], [56, 13], [63, 17]], "blocks": [[11, 5, 7, "y", ""], [17, 3, 6, "r", ""], [30, 4, 9, "b", ""], [47, 3, 10, "y", ""], [51, 3, 6, "w", ""]], "art": [["luxor", 1, 0], ["smalleiffel", 22, 0], ["wheel", 35, 0], ["sphere", 44, 0], ["strat", 56, 0]], "seed": 319, "snowy": 0, "hills": "brown", "place": ["36.1147", "-115.1728"]},
    "Washington DC": {"lat": 38.8895, "lon": -77.0353, "ground": "pool", "fill": [1, 2, 0, 63], "mix": "sw", "ridge": [], "blocks": [], "art": [["lincoln", 2, 0], ["obelisk", 29, 0], ["capitol", 48, 0], ["pine", 14, 0], ["pine", 21, 0], ["pine", 40, 0]], "seed": 350, "snowy": 0, "hills": "green", "place": ["38.8895", "-77.0353"]},
    "Boston": {"lat": 42.3601, "lon": -71.0589, "ground": "bay", "fill": [2, 5, 0, 63], "mix": "pgs", "ridge": [], "blocks": [[4, 3, 13, "s", "s"], [18, 3, 7, "p", ""], [24, 3, 9, "g", ""], [28, 3, 13, "b", ""], [38, 3, 12, "k", ""], [41, 3, 10, "s", ""], [44, 3, 14, "b", ""], [48, 3, 11, "g", ""], [51, 3, 9, "p", ""], [55, 3, 7, "s", ""]], "art": [["customhouse", 33, 0], ["boat", 20, -3]], "seed": 381, "snowy": 0, "hills": "green", "place": ["42.3601", "-71.0589"]},
    "Philadelphia": {"lat": 39.9526, "lon": -75.1652, "ground": "river", "fill": [2, 5, 2, 62], "mix": "pgs", "ridge": [], "blocks": [[8, 3, 8, "p", ""], [12, 3, 11, "g", ""], [16, 3, 14, "b", ""], [20, 4, 21, "b", "s"], [26, 4, 19, "b", "t"], [32, 4, 16, "b", "s"], [37, 4, 15, "b", "p"], [48, 3, 10, "k", ""], [52, 3, 8, "s", ""], [56, 3, 6, "g", ""]], "art": [["cityhall", 43, 0]], "seed": 412, "snowy": 0, "hills": "green", "place": ["39.9526", "-75.1652"]},
    "Atlanta": {"lat": 33.749, "lon": -84.388, "ground": "park", "fill": [2, 4, 4, 62], "mix": "gsb", "ridge": [], "blocks": [[6, 3, 8, "g", ""], [10, 3, 11, "w", ""], [15, 3, 16, "p", "p"], [19, 3, 10, "b", ""], [23, 4, 20, "p", "s"], [28, 3, 12, "g", ""], [32, 3, 14, "b", ""], [40, 3, 16, "k", ""], [44, 3, 11, "s", ""], [48, 3, 13, "p", "p"], [53, 3, 9, "w", ""]], "art": [], "seed": 443, "snowy": 0, "hills": "green", "place": ["33.7490", "-84.3880"]},
    "St Louis": {"lat": 38.6247, "lon": -90.1848, "ground": "river", "fill": [2, 4, 0, 63], "mix": "psg", "ridge": [], "blocks": [[6, 3, 8, "p", ""], [22, 3, 10, "s", ""], [26, 3, 13, "b", "t"], [30, 3, 9, "g", ""], [44, 3, 8, "g", ""], [48, 3, 11, "k", ""], [52, 3, 7, "p", ""]], "art": [["courthouse", 33, 0], ["arch", 24, 0]], "seed": 474, "snowy": 0, "hills": "green", "place": ["38.6247", "-90.1848"]},
    "Toronto": {"lat": 43.6426, "lon": -79.3871, "ground": "lake", "fill": [3, 7, 0, 63], "mix": "bgw", "ridge": [], "blocks": [[3, 3, 9, "b", ""], [24, 2, 12, "b", ""], [27, 3, 14, "g", ""], [30, 3, 16, "k", ""], [33, 3, 19, "w", "s"], [36, 3, 15, "r", ""], [39, 3, 17, "y", ""], [42, 3, 14, "b", ""], [46, 3, 16, "b", ""], [50, 3, 11, "g", ""], [54, 3, 13, "b", ""], [58, 3, 8, "w", ""]], "art": [["stadium", 8, 0], ["cntower", 17, 0], ["boat", 44, -3]], "seed": 505, "snowy": 0, "hills": "green", "place": ["43.6426", "-79.3871"]},
    "Vancouver": {"lat": 49.2827, "lon": -123.1207, "ground": "bay", "fill": [3, 7, 2, 62], "mix": "bwg", "ridge": [[0, 12], [6, 9], [12, 11], [18, 7], [24, 9], [30, 6], [36, 8], [42, 6], [48, 9], [55, 7], [63, 11]], "blocks": [[10, 3, 9, "b", ""], [14, 3, 11, "w", ""], [18, 3, 15, "b", ""], [30, 3, 12, "g", ""], [34, 3, 14, "b", ""], [38, 3, 10, "w", ""], [42, 3, 8, "b", ""]], "art": [["saucer", 23, 0], ["sails", 40, -1]], "seed": 536, "snowy": 3, "hills": "green", "place": ["49.2827", "-123.1207"]},
    "Mexico City": {"lat": 19.4326, "lon": -99.1332, "ground": "park", "fill": [2, 4, 0, 63], "mix": "psgw", "ridge": [[0, 19], [8, 17], [14, 15], [20, 17], [30, 18], [42, 14], [48, 9], [53, 13], [58, 17], [63, 18]], "blocks": [[24, 3, 12, "b", ""], [28, 3, 16, "b", "l"], [32, 3, 18, "g", ""], [36, 3, 15, "b", "r"], [40, 3, 11, "s", ""], [46, 3, 8, "w", ""], [54, 3, 7, "g", ""]], "art": [["latino", 12, 0], ["angel", 50, 0]], "seed": 567, "snowy": 1, "hills": "green", "place": ["19.4326", "-99.1332"]},
    "Rio de Janeiro": {"lat": -22.9519, "lon": -43.2105, "ground": "beach", "fill": [2, 5, 14, 50], "mix": "wsp", "ridge": [[0, 21], [4, 17], [7, 10], [9, 8], [11, 9], [13, 14], [16, 19], [24, 20], [32, 17], [38, 12], [43, 8], [46, 6], [49, 9], [54, 14], [63, 18]], "blocks": [[18, 3, 7, "w", ""], [24, 3, 6, "s", ""], [34, 3, 6, "w", ""], [52, 3, 5, "w", ""]], "art": [["christ", 43, 20], ["boat", 6, -2], ["palm", 58, 0]], "seed": 598, "snowy": 0, "hills": "green", "place": ["-22.9519", "-43.2105"]},
    "Sao Paulo": {"lat": -23.5505, "lon": -46.6333, "ground": "park", "fill": [5, 11, 0, 63], "mix": "wgsp", "ridge": [], "blocks": [[6, 3, 13, "g", ""], [13, 3, 11, "w", ""], [20, 4, 16, "w", "t"], [27, 4, 17, "k", ""], [35, 3, 14, "s", ""], [41, 3, 12, "b", ""], [47, 3, 15, "g", ""], [55, 3, 11, "w", ""]], "art": [], "seed": 629, "snowy": 0, "hills": "green", "place": ["-23.5505", "-46.6333"]},
    "Buenos Aires": {"lat": -34.6037, "lon": -58.3816, "ground": "river", "fill": [2, 6, 0, 63], "mix": "wsp", "ridge": [], "blocks": [[4, 3, 9, "g", ""], [40, 3, 13, "b", ""], [44, 3, 16, "b", "s"], [48, 3, 14, "g", ""], [52, 3, 11, "b", ""], [56, 3, 9, "w", ""]], "art": [["obelisk", 24, 0], ["puente", 8, -1]], "seed": 660, "snowy": 0, "hills": "green", "place": ["-34.6037", "-58.3816"]},
    "London": {"lat": 51.5074, "lon": -0.1278, "ground": "river", "fill": [2, 4, 0, 63], "mix": "spg", "ridge": [], "blocks": [[37, 3, 9, "g", ""], [40, 3, 14, "b", ""], [50, 3, 13, "b", "r"]], "art": [["bigben", 1, 0], ["parliament", 6, 0], ["wheel", 18, 0], ["stpauls", 28, 0], ["walkie", 43, 0], ["gherkin", 54, 0], ["shard", 57, 0]], "seed": 691, "snowy": 0, "hills": "green", "place": ["51.5074", "-0.1278"]},
    "Paris": {"lat": 48.8584, "lon": 2.2945, "ground": "river", "fill": [2, 4, 0, 63], "mix": "sw", "ridge": [[0, 24], [44, 24], [49, 21], [55, 20], [60, 22], [63, 23]], "blocks": [[41, 3, 11, "k", ""], [36, 2, 5, "s", ""]], "art": [["eiffel", 7, 0], ["invalides", 26, 0], ["sacrecoeur", 51, 5], ["boat", 34, -2]], "seed": 722, "snowy": 0, "hills": "green", "place": ["48.8584", "2.2945"]},
    "Rome": {"lat": 41.9028, "lon": 12.4964, "ground": "park", "fill": [2, 3, 0, 63], "mix": "dps", "ridge": [], "blocks": [], "art": [["colosseum", 2, 0], ["vittoriano", 20, 0], ["stpeters", 40, 0], ["pine", 16, 0], ["pine", 34, 0], ["pine", 54, 0], ["pine", 58, 0]], "seed": 753, "snowy": 0, "hills": "green", "place": ["41.9028", "12.4964"]},
    "Berlin": {"lat": 52.52, "lon": 13.405, "ground": "river", "fill": [2, 4, 0, 63], "mix": "sgp", "ridge": [], "blocks": [[26, 3, 8, "g", ""], [50, 3, 9, "b", ""], [58, 3, 7, "g", ""]], "art": [["brandenburg", 1, 0], ["reichstag", 14, 0], ["fernsehturm", 32, 0], ["berlindom", 42, 0]], "seed": 784, "snowy": 0, "hills": "green", "place": ["52.5200", "13.4050"]},
    "Frankfurt": {"lat": 50.1109, "lon": 8.6821, "ground": "river", "fill": [2, 4, 0, 63], "mix": "psg", "ridge": [], "blocks": [[12, 3, 12, "g", ""], [16, 3, 14, "b", "s"], [24, 3, 11, "k", ""], [28, 2, 15, "b", ""], [30, 2, 14, "b", ""], [41, 3, 13, "w", ""], [45, 3, 10, "g", ""], [50, 3, 8, "b", ""]], "art": [["messeturm", 7, 0], ["commerz", 34, 0]], "seed": 815, "snowy": 0, "hills": "green", "place": ["50.1109", "8.6821"]},
    "Barcelona": {"lat": 41.4036, "lon": 2.1744, "ground": "bay", "fill": [2, 4, 0, 63], "mix": "dsp", "ridge": [[0, 19], [10, 16], [20, 14], [28, 12], [36, 15], [46, 17], [56, 19], [63, 20]], "blocks": [[44, 2, 12, "b", ""], [47, 2, 12, "g", ""]], "art": [["sagrada", 14, 0], ["glories", 34, 0], ["wsail", 55, 0], ["palm", 6, 0], ["palm", 51, 0]], "seed": 846, "snowy": 0, "hills": "green", "place": ["41.4036", "2.1744"]},
    "Madrid": {"lat": 40.4168, "lon": -3.7038, "ground": "park", "fill": [2, 4, 0, 63], "mix": "dps", "ridge": [[0, 20], [12, 17], [24, 18], [36, 15], [48, 17], [63, 19]], "blocks": [[34, 3, 16, "b", ""], [39, 3, 18, "g", ""], [44, 3, 17, "b", "l"], [49, 3, 18, "b", "d"], [25, 3, 7, "w", ""]], "art": [["metropolis", 8, 0]], "seed": 877, "snowy": 0, "hills": "brown", "place": ["40.4168", "-3.7038"]},
    "Amsterdam": {"lat": 52.3676, "lon": 4.9041, "ground": "canal", "fill": [2, 3, 0, 63], "mix": "pd", "ridge": [], "blocks": [[0, 3, 6, "p", "p"], [3, 3, 7, "d", "p"], [6, 3, 6, "k", "p"], [9, 3, 8, "p", "t"], [12, 3, 6, "s", "p"], [15, 3, 7, "r", "p"], [18, 3, 8, "k", "t"], [21, 3, 6, "p", "p"], [24, 3, 7, "d", "p"], [35, 3, 7, "p", "t"], [38, 3, 6, "k", "p"], [41, 3, 8, "d", "p"], [44, 3, 7, "s", "p"], [47, 3, 6, "r", "t"]], "art": [["westerkerk", 29, 0], ["windmill", 54, 0], ["boat", 12, -2]], "seed": 908, "snowy": 0, "hills": "green", "place": ["52.3676", "4.9041"]},
    "Moscow": {"lat": 55.7558, "lon": 37.6173, "ground": "river", "fill": [2, 4, 0, 63], "mix": "syp", "ridge": [], "blocks": [[46, 3, 14, "b", ""], [49, 3, 18, "b", ""], [52, 3, 20, "b", "l"], [55, 3, 17, "y", ""], [58, 3, 21, "b", "s"], [61, 3, 13, "g", ""]], "art": [["kremlinwall", 13, 0], ["stbasil", 0, 0], ["spasskaya", 15, 0], ["msu", 29, 0]], "seed": 939, "snowy": 0, "hills": "green", "place": ["55.7558", "37.6173"]},
    "Istanbul": {"lat": 41.0082, "lon": 28.9784, "ground": "bay", "fill": [2, 3, 0, 63], "mix": "dps", "ridge": [[0, 23], [14, 21], [30, 20], [42, 22], [56, 20], [63, 21]], "blocks": [], "art": [["hagia", 3, 1], ["bluemosque", 21, 1], ["galata", 50, 3], ["boat", 40, -2], ["boat", 14, -3]], "seed": 970, "snowy": 0, "hills": "green", "place": ["41.0082", "28.9784"]},
    "Athens": {"lat": 37.9715, "lon": 23.7267, "ground": "park", "fill": [2, 3, 0, 63], "mix": "ws", "ridge": [[0, 20], [10, 17], [18, 19], [23, 17], [26, 15], [42, 15], [46, 18], [52, 15], [58, 17], [63, 19]], "blocks": [], "art": [["parthenon", 27, 12], ["pine", 6, 0], ["pine", 52, 0]], "seed": 1001, "snowy": 0, "hills": "brown", "place": ["37.9715", "23.7267"]},
    "Prague": {"lat": 50.0755, "lon": 14.4378, "ground": "river", "fill": [2, 3, 0, 63], "mix": "dps", "ridge": [[0, 24], [8, 20], [16, 18], [28, 18], [36, 21], [63, 23]], "blocks": [], "art": [["vitus", 14, 8], ["tyn", 48, 0], ["charles", 24, -2]], "seed": 1032, "snowy": 0, "hills": "green", "place": ["50.0755", "14.4378"]},
    "Reykjavik": {"lat": 64.1466, "lon": -21.9426, "ground": "bay", "fill": [1, 2, 0, 63], "mix": "rwbyt", "ridge": [[0, 18], [10, 14], [20, 16], [32, 12], [44, 15], [54, 13], [63, 17]], "blocks": [], "art": [["hallgrims", 27, 0], ["boat", 52, -3]], "seed": 1063, "snowy": 3, "hills": "rock", "place": ["64.1466", "-21.9426"]},
    "Dubai": {"lat": 25.1972, "lon": 55.2744, "ground": "bay", "fill": [3, 7, 12, 63], "mix": "bgw", "ridge": [], "blocks": [[16, 3, 11, "b", "p"], [20, 3, 13, "b", "p"], [24, 2, 9, "g", ""], [36, 3, 12, "b", ""], [40, 3, 15, "b", "s"], [47, 3, 10, "g", ""], [58, 3, 12, "b", "l"]], "art": [["alarab", 2, 0], ["burj", 28, 0], ["frame", 50, 0], ["palm", 11, 0]], "seed": 1094, "snowy": 0, "hills": "green", "place": ["25.1972", "55.2744"]},
    "Riyadh": {"lat": 24.7136, "lon": 46.6753, "ground": "desert", "fill": [1, 3, 0, 63], "mix": "ws", "ridge": [], "blocks": [[8, 3, 9, "b", ""], [14, 3, 12, "g", ""], [40, 3, 14, "b", ""], [44, 3, 16, "b", "l"], [48, 3, 13, "g", ""], [52, 3, 10, "b", ""]], "art": [["kingdom", 20, 0], ["faisaliah", 32, 0], ["palm", 4, 0], ["palm", 58, 0]], "seed": 1125, "snowy": 0, "hills": "green", "place": ["24.7136", "46.6753"]},
    "Cairo": {"lat": 30.0444, "lon": 31.2357, "ground": "desert", "fill": [2, 4, 0, 33], "mix": "sp", "ridge": [], "blocks": [[13, 3, 7, "s", ""], [18, 3, 6, "w", ""]], "art": [["cairotower", 4, 0], ["minaret", 22, 0], ["minaret", 28, 0], ["pyramids", 33, 0], ["palm", 12, 0]], "seed": 1156, "snowy": 0, "hills": "green", "place": ["30.0444", "31.2357"]},
    "Nairobi": {"lat": -1.2921, "lon": 36.8219, "ground": "savanna", "fill": [2, 4, 10, 54], "mix": "wsg", "ridge": [], "blocks": [[16, 3, 9, "g", ""], [20, 3, 14, "b", "s"], [32, 3, 12, "b", ""], [36, 3, 16, "b", "t"], [40, 3, 10, "s", ""], [45, 3, 8, "w", ""]], "art": [["kicc", 24, 0], ["acacia", 2, 0], ["acacia", 54, 0]], "seed": 1187, "snowy": 0, "hills": "green", "place": ["-1.2921", "36.8219"]},
    "Johannesburg": {"lat": -26.2041, "lon": 28.0473, "ground": "park", "fill": [3, 6, 2, 62], "mix": "psg", "ridge": [], "blocks": [[24, 4, 13, "s", ""], [30, 3, 11, "g", ""], [34, 4, 17, "g", ""], [39, 3, 12, "k", ""], [44, 3, 10, "p", ""], [50, 3, 8, "w", ""]], "art": [["hillbrow", 13, 0]], "seed": 1218, "snowy": 0, "hills": "green", "place": ["-26.2041", "28.0473"]},
    "Cape Town": {"lat": -33.9249, "lon": 18.4241, "ground": "bay", "fill": [1, 3, 4, 60], "mix": "ws", "ridge": [[0, 22], [4, 17], [7, 11], [9, 9], [11, 11], [14, 13], [16, 11], [18, 7], [24, 6], [44, 6], [47, 8], [49, 13], [53, 18], [56, 14], [58, 11], [60, 13], [63, 18]], "blocks": [[18, 3, 7, "g", ""], [22, 2, 9, "b", ""], [25, 3, 8, "s", ""], [28, 2, 10, "g", ""], [31, 3, 7, "w", ""]], "art": [["stadium", 42, 0], ["boat", 12, -3]], "seed": 1249, "snowy": 0, "hills": "rock", "place": ["-33.9249", "18.4241"]},
    "Tokyo": {"lat": 35.6762, "lon": 139.6503, "ground": "bay", "fill": [3, 7, 0, 63], "mix": "gwsb", "ridge": [[0, 21], [14, 20], [20, 16], [24, 11], [27, 8], [30, 8], [33, 11], [38, 16], [44, 20], [63, 21]], "blocks": [[2, 3, 10, "g", ""], [18, 3, 9, "b", ""], [21, 3, 11, "g", ""], [36, 3, 12, "k", ""], [40, 3, 10, "b", ""], [52, 3, 9, "w", ""], [56, 3, 11, "g", ""]], "art": [["tokyotower", 8, 0], ["metrogov", 26, 0], ["skytree", 46, 0], ["boat", 30, -3]], "seed": 1280, "snowy": 4, "hills": "green", "place": ["35.6762", "139.6503"]},
    "Seoul": {"lat": 37.5665, "lon": 126.978, "ground": "river", "fill": [3, 6, 0, 63], "mix": "wgs", "ridge": [[0, 17], [6, 14], [10, 16], [16, 12], [22, 14], [30, 16], [40, 13], [50, 16], [63, 18]], "blocks": [[4, 3, 10, "g", ""], [26, 3, 12, "b", ""], [30, 3, 10, "k", ""], [34, 3, 15, "y", ""], [38, 3, 13, "b", ""], [42, 3, 9, "w", ""], [57, 3, 10, "g", ""]], "art": [["namsan", 13, 11], ["lotte", 48, 0]], "seed": 1311, "snowy": 0, "hills": "green", "place": ["37.5665", "126.9780"]},
    "Beijing": {"lat": 39.9042, "lon": 116.4074, "ground": "park", "fill": [2, 5, 0, 63], "mix": "gsw", "ridge": [], "blocks": [[24, 3, 11, "k", ""], [28, 3, 13, "b", ""], [39, 3, 15, "g", ""], [49, 3, 14, "b", "s"], [53, 3, 10, "g", ""], [57, 3, 8, "s", ""]], "art": [["heaven", 4, 0], ["cctv", 30, 0], ["zun", 43, 0]], "seed": 1342, "snowy": 0, "hills": "green", "place": ["39.9042", "116.4074"]},
    "Shanghai": {"lat": 31.2304, "lon": 121.4737, "ground": "river", "fill": [3, 7, 0, 63], "mix": "bgw", "ridge": [], "blocks": [[2, 3, 9, "g", ""], [5, 3, 11, "b", ""], [20, 3, 12, "b", ""], [24, 3, 10, "g", ""], [49, 3, 13, "b", ""], [53, 3, 11, "g", ""], [57, 3, 14, "b", "s"], [60, 3, 9, "w", ""]], "art": [["pearl", 10, 0], ["jinmao", 28, 0], ["swfc", 35, 0], ["shtower", 42, 0], ["boat", 24, -3]], "seed": 1373, "snowy": 0, "hills": "green", "place": ["31.2304", "121.4737"]},
    "Hong Kong": {"lat": 22.3193, "lon": 114.1694, "ground": "bay", "fill": [5, 9, 0, 63], "mix": "wgs", "ridge": [[0, 15], [8, 11], [14, 8], [20, 6], [27, 7], [34, 10], [42, 8], [50, 11], [57, 13], [63, 15]], "blocks": [[0, 3, 10, "w", ""], [4, 3, 13, "g", ""], [8, 3, 11, "b", ""], [22, 3, 12, "g", ""], [33, 3, 13, "b", ""], [36, 3, 11, "y", ""], [39, 3, 15, "k", ""], [52, 3, 13, "b", ""], [56, 3, 11, "w", ""], [60, 3, 12, "g", ""]], "art": [["ifc", 14, 0], ["boc", 27, 0], ["centralplaza", 44, 0], ["junk", 6, -3]], "seed": 1404, "snowy": 0, "hills": "green", "place": ["22.3193", "114.1694"]},
    "Singapore": {"lat": 1.2834, "lon": 103.8607, "ground": "bay", "fill": [2, 5, 0, 30], "mix": "gwb", "ridge": [], "blocks": [[5, 3, 15, "g", ""], [8, 3, 17, "w", ""], [11, 3, 14, "b", ""], [14, 3, 18, "b", ""], [17, 3, 13, "s", ""], [20, 3, 16, "g", ""], [24, 3, 10, "b", ""]], "art": [["artsci", 30, 0], ["mbs", 38, 0], ["merlion", 28, -2], ["smallwheel", 58, 0]], "seed": 1435, "snowy": 0, "hills": "green", "place": ["1.2834", "103.8607"]},
    "Kuala Lumpur": {"lat": 3.1579, "lon": 101.7116, "ground": "park", "fill": [2, 5, 0, 63], "mix": "gwb", "ridge": [[0, 20], [14, 18], [26, 19], [40, 17], [52, 19], [63, 20]], "blocks": [[2, 3, 10, "b", ""], [16, 3, 12, "g", ""], [34, 3, 11, "b", ""], [38, 3, 15, "b", ""], [42, 3, 13, "w", ""], [54, 3, 10, "g", ""], [58, 3, 8, "s", ""]], "art": [["kltower", 8, 0], ["petronas", 21, 0], ["merdeka", 46, 0], ["palm", 14, 0]], "seed": 1466, "snowy": 0, "hills": "green", "place": ["3.1579", "101.7116"]},
    "Bangkok": {"lat": 13.7563, "lon": 100.5018, "ground": "river", "fill": [2, 6, 0, 63], "mix": "wgs", "ridge": [], "blocks": [[16, 3, 10, "g", ""], [27, 3, 13, "b", ""], [31, 3, 11, "w", ""], [34, 3, 15, "g", ""], [44, 3, 12, "b", ""], [48, 3, 14, "b", "s"], [52, 3, 10, "s", ""], [56, 3, 11, "g", ""]], "art": [["watarun", 1, 0], ["baiyoke", 20, 0], ["mahanakhon", 38, 0], ["boat", 18, -2]], "seed": 1497, "snowy": 0, "hills": "green", "place": ["13.7563", "100.5018"]},
    "Taipei": {"lat": 25.033, "lon": 121.5654, "ground": "park", "fill": [2, 5, 0, 63], "mix": "gws", "ridge": [[0, 17], [8, 14], [16, 16], [24, 13], [34, 16], [44, 12], [52, 14], [58, 11], [63, 15]], "blocks": [[12, 3, 8, "w", ""], [18, 3, 10, "g", ""], [36, 3, 12, "b", ""], [40, 3, 10, "s", ""], [44, 3, 9, "b", ""], [50, 3, 7, "w", ""]], "art": [["taipei", 26, 0]], "seed": 1528, "snowy": 0, "hills": "green", "place": ["25.0330", "121.5654"]},
    "Mumbai": {"lat": 19.076, "lon": 72.8777, "ground": "bay", "fill": [3, 6, 18, 63], "mix": "wsp", "ridge": [], "blocks": [[26, 3, 12, "w", ""], [30, 3, 15, "b", ""], [34, 2, 17, "g", ""], [37, 3, 13, "w", ""], [41, 3, 16, "b", ""], [45, 3, 11, "s", ""], [49, 3, 14, "w", "t"], [54, 3, 10, "g", ""]], "art": [["sealink", 0, -1], ["gateway", 17, 0]], "seed": 1559, "snowy": 0, "hills": "green", "place": ["19.0760", "72.8777"]},
    "Delhi": {"lat": 28.6129, "lon": 77.2295, "ground": "park", "fill": [1, 3, 0, 63], "mix": "psd", "ridge": [], "blocks": [[12, 3, 7, "w", ""], [44, 3, 8, "s", ""], [48, 3, 6, "w", ""]], "art": [["qutub", 4, 0], ["indiagate", 25, 0], ["lotus", 50, 0], ["palm", 20, 0], ["palm", 38, 0]], "seed": 1590, "snowy": 0, "hills": "green", "place": ["28.6129", "77.2295"]},
    "Jakarta": {"lat": -6.1754, "lon": 106.8272, "ground": "park", "fill": [3, 6, 0, 63], "mix": "wgb", "ridge": [], "blocks": [[2, 3, 11, "b", ""], [6, 3, 14, "g", ""], [10, 3, 12, "w", ""], [14, 3, 16, "b", "s"], [18, 3, 13, "b", ""], [36, 3, 15, "g", ""], [40, 3, 18, "b", "s"], [44, 3, 13, "k", ""], [48, 3, 16, "b", ""], [53, 3, 11, "w", ""], [58, 3, 9, "g", ""]], "art": [["monas", 26, 0], ["palm", 23, 0], ["palm", 32, 0]], "seed": 1621, "snowy": 0, "hills": "green", "place": ["-6.1754", "106.8272"]},
    "Sydney": {"lat": -33.8568, "lon": 151.2153, "ground": "bay", "fill": [3, 6, 0, 20], "mix": "gsb", "ridge": [], "blocks": [[0, 3, 10, "g", ""], [3, 3, 13, "b", ""], [6, 2, 11, "s", ""], [13, 3, 15, "b", ""], [16, 3, 12, "g", ""], [19, 2, 9, "w", ""]], "art": [["sydtower", 9, 3], ["harbridge", 36, 0], ["opera", 18, -1], ["boat", 48, -3]], "seed": 1652, "snowy": 0, "hills": "green", "place": ["-33.8568", "151.2153"]},
    "Melbourne": {"lat": -37.8136, "lon": 144.9631, "ground": "river", "fill": [3, 6, 0, 63], "mix": "gsb", "ridge": [], "blocks": [[8, 3, 11, "k", ""], [12, 3, 14, "b", ""], [18, 3, 19, "b", "s"], [28, 3, 13, "g", ""], [32, 3, 16, "b", "l"], [36, 3, 12, "b", ""], [40, 3, 15, "k", "s"], [44, 3, 10, "s", ""], [56, 3, 8, "g", ""]], "art": [["eureka", 22, 0], ["artspire", 48, 0]], "seed": 1683, "snowy": 0, "hills": "green", "place": ["-37.8136", "144.9631"]},
    "Auckland": {"lat": -36.8485, "lon": 174.7633, "ground": "bay", "fill": [2, 5, 6, 58], "mix": "gwb", "ridge": [[0, 23], [8, 22], [12, 18], [15, 17], [18, 18], [22, 22], [48, 22], [56, 19], [63, 21]], "blocks": [[14, 3, 9, "b", ""], [18, 3, 12, "g", ""], [30, 3, 13, "b", ""], [34, 3, 11, "s", ""], [38, 3, 9, "w", ""], [43, 3, 7, "b", ""]], "art": [["skytower", 23, 0], ["boat", 8, -3], ["boat", 50, -2]], "seed": 1714, "snowy": 0, "hills": "green", "place": ["-36.8485", "174.7633"]},
}
 
# Landmarks. g gray, b blue glass, k dark, s stone, w white, p brick, d terracotta,
# t copper green, y gold, r red, e steel, v leaves, o window, n colored light
ART = {
    "empire": ["....w....", "....w....", "...sss...", "...sss...", "..sssss..", "..ssoss..", "..sosos..", "..ssoss..", "..sosos..", "..ssoss..", "..sosos..", "..ssoss..", ".ssososs.", ".sososos.", ".ssososs.", "sosososos", "ssosososs"],
    "chrysler": ["..w..", "..w..", "..w..", ".www.", ".w.w.", "wwwww", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog"],
    "wtc": ["..w..", "..w..", "..w..", "..b..", ".bbb.", ".bob.", ".bbb.", ".bob.", "bbbbb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb"],
    "liberty": ["...y", "..t.", "..t.", ".tt.", ".tt.", ".tt.", ".ss.", "ssss"],
    "willis": ["w..w..", "w..w..", "w..w..", "kkkk..", "kokk..", "kkok..", "kokk..", "kkkkk.", "kokok.", "kkokk.", "kokok.", "kkkkkk", "kokokk", "kkokok", "kokokk", "kkokok", "kokokk", "kkokok", "kokokk", "kkokok"],
    "hancock": ["w..w.", "w..w.", ".kkk.", ".kok.", ".kkk.", ".oko.", ".kkk.", ".kok.", "kkkkk", "kokok", "kkokk", "kokok", "kkokk", "kokok", "kkokk", "kokok", "kkokk"],
    "wheel": ["...eee...", ".ee.e.ee.", ".e..e..e.", "e...e...e", "eeeeweeee", "e...e...e", ".e..e..e.", ".ee.e.ee.", "...eee...", "...e.e..."],
    "smallwheel": [".eee.", "e.e.e", "eeeee", "e.e.e", ".eee.", "..e.."],
    "transamerica": ["...w...", "...w...", "...w...", "...w...", "..www..", "..www..", "..wow..", "..www..", ".wowow.", ".wwwww.", ".wowow.", ".wwwww.", "wowowow", "wwwwwww", "wowowow"],
    "salesforce": [".www.", "wwwww", "gogog", "ggggg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog"],
    "ggate": ["..r......r....", "..r......r....", ".rrr....rrr...", "r.r.r..r.r.r..", "..r..rr..r..rr", "..r......r....", "rrrrrrrrrrrrrr", "..r......r....", "..r......r...."],
    "baybridge": ["...e......e....", "..eee....eee...", ".e.e.e..e.e.e..", "e..e..ee..e..ee", "eeeeeeeeeeeeeee", "...e......e....", "...e......e...."],
    "needle": ["..w..", "..w..", ".www.", "wwwww", ".www.", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", ".www."],
    "reunion": [".www.", "wywyw", "wwyww", ".www.", "..g..", "..g..", "..g..", "..g..", "..g..", "..g.."],
    "cashreg": [".ppp..", "ppppp.", "poppop", "pppppp", "poppop", "pppppp", "poppop", "pppppp", "poppop", "pppppp", "poppop", "pppppp", "poppop", "pppppp"],
    "strat": ["..w..", "..w..", "..w..", ".rrr.", "wwwww", ".www.", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", ".w.w.", ".w.w.", ".w.w.", "w...w"],
    "sphere": ["..nnnn..", ".nnnnnn.", "nnnnnnnn", "nnnnnnnn", "nnnnnnnn", ".nnnnnn."],
    "luxor": ["....y....", "...kkk...", "...kkk...", "..kkkkk..", ".kkkkkkk.", "kkkkkkkkk"],
    "smalleiffel": ["..s..", "..s..", "..s..", ".sss.", ".s.s.", ".s.s.", "sssss", "s...s", "s...s"],
    "arch": [".......www.......", ".....ww...ww.....", "....w.......w....", "...w.........w...", "..ww.........ww..", "..w...........w..", ".ww...........ww.", ".w.............w.", ".w.............w.", "ww.............ww", "w...............w", "w...............w", "w...............w", "w...............w", "w...............w", "w...............w"],
    "capitol": [".....w.....", ".....w.....", "....www....", "...wwwww...", "...wowow...", "...wwwww...", "wwwwwwwwwww", "wowowowowow", "wwwwwwwwwww"],
    "obelisk": [".w.", ".w.", "www", "www", "www", "www", "www", "www", "www", "www", "www", "www", "www", "www", "www", "www", "www"],
    "lincoln": [".wwwwwww.", "wwwwwwwww", "w.w.w.w.w", "w.w.w.w.w", "wwwwwwwww"],
    "cntower": ["...w...", "...w...", "...w...", "...w...", "...w...", "..www..", "...w...", "...w...", ".wwwww.", "wnnnnnw", ".wwwww.", "...w...", "...w...", "...w...", "...w...", "...w...", "...w...", "...w...", "..www..", "..www..", "..www..", "..www.."],
    "stadium": ["...wwwww...", ".wwwwwwwww.", "wwwwwwwwwww", "wowowowowow"],
    "sails": ["..w...w...w...w..", ".ww..ww..ww..ww..", "www.www.www.www..", "wwwwwwwwwwwwwwwww"],
    "saucer": ["...w...", "...w...", ".wwwww.", "wwowoww", ".ggggg.", ".gogog.", ".ggggg.", ".gogog.", ".ggggg.", ".gogog.", ".ggggg."],
    "latino": ["..w..", "..w..", "..w..", ".bbb.", ".bob.", ".bbb.", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb"],
    "angel": [".y.", "yyy", ".y.", ".w.", ".w.", ".w.", ".w.", ".w.", ".w.", "www"],
    "christ": ["wwwwwww", "...w...", "...w...", "...w...", "..www.."],
    "bigben": ["..k..", "..k..", ".kkk.", "sssss", "syyys", "sywys", "syyys", "sssss", "sosos", "sssss", "sosos", "sssss", "sosos", "sssss"],
    "parliament": ["s....s....s", "s.s..s..s.s", "sssssssssss", "sososososos", "sssssssssss"],
    "stpauls": ["....y....", "....w....", "...bbb...", "..bbbbb..", "..wowow..", "w.wwwww.w", "wwwwwwwww", "wowowowow"],
    "gherkin": ["..b..", ".bbb.", ".bkb.", "bbkbb", "bkbkb", "kbkbk", "bkbkb", "kbkbk", "bkbkb", ".bkb."],
    "shard": ["...w...", "...w...", "...w...", "..ww...", "..www..", "..wow..", "..www..", "..wow..", ".wwwww.", ".wowow.", ".wwwww.", ".wowow.", ".wwwww.", "wwowoww", "wowowow", "wwowoww", "wowowow", "wwowoww", "wowowow"],
    "walkie": ["bbbbbb", "bobobb", "bbobob", ".bobo.", ".bbbb.", ".bobo.", ".bbbb.", ".bobo.", ".bbbb.", ".bobo."],
    "eiffel": ["......s......", "......s......", "......s......", "......s......", ".....sss.....", "......s......", "......s......", "......s......", ".....sss.....", ".....s.s.....", ".....sss.....", ".....s.s.....", "....sssss....", "....s...s....", "....ss.ss....", "...sssssss...", "...ss...ss...", "...s.....s...", "..sssssssss..", "..ss.....ss..", ".ss.......ss.", ".ss.......ss.", "sss.......sss"],
    "invalides": ["..y..", "..y..", ".yyy.", "yyyyy", "wowow", "wwwww", "wowow"],
    "sacrecoeur": ["....w....", "...www...", ".w.www.w.", "wwwwwwwww", "wwowowoww", "wwwwwwwww"],
    "stpeters": [".....y.....", ".....w.....", "....bbb....", "...bbbbb...", "...bbbbb...", "...wowow...", "wwwwwwwwwww", "wowowowowow", "wwwwwwwwwww"],
    "colosseum": ["..sssssss....", "sssssssssss..", "s.s.s.s.s.sss", "sssssssssssss", "s.s.s.s.s.s.s", "sssssssssssss"],
    "fernsehturm": ["...r...", "...w...", "...r...", "...w...", "...w...", "..www..", ".wewew.", ".wwwww.", "..www..", "...w...", "...w...", "...w...", "...w...", "...w...", "...w...", "...w...", "...w...", "...w...", "..www..", "..www..", "..www.."],
    "brandenburg": ["....ttt....", "sssssssssss", "sssssssssss", "s.s.s.s.s.s", "s.s.s.s.s.s", "s.s.s.s.s.s"],
    "reichstag": ["....eee....", "...eeeee...", "s..eeeee..s", "sssssssssss", "sososososos"],
    "berlindom": ["....y....", "...ttt...", ".t.ttt.t.", "ttttttttt", "sosososos", "sssssssss"],
    "commerz": ["w....", "w....", "www..", "wwww.", "wowow", "wwwww", "wowow", "wwwww", "wowow", "wwwww", "wowow", "wwwww", "wowow", "wwwww", "wowow", "wwwww"],
    "messeturm": ["..p..", "..p..", ".ppp.", "ppppp", "poppo", "ppppp", "poppo", "ppppp", "poppo", "ppppp", "poppo", "ppppp", "poppo"],
    "sagrada": ["......y......", "......s......", "......s......", "...s..s..s...", "...s.sss.s...", ".s.s.sss.s.s.", ".s.s.sos.s.s.", ".s.s.sss.s.s.", ".sss.sss.sss.", ".sos.sos.sos.", ".sssssssssss.", ".sossosossos.", "sssssssssssss", "sossssossssos", "sssssssssssss"],
    "glories": ["..n..", ".nnn.", ".nbn.", "nbnbn", "bnbnb", "nbnbn", "bnbnb", "nbnbn", "bnbnb"],
    "wsail": [".b....", ".bb...", ".bbb..", ".bobb.", ".bbob.", ".bobbb", ".bbobb", ".bobob"],
    "stbasil": ["......y......", "......s......", "..r..sss..t..", ".rwr.sss.tyt.", ".rrr.sss.ttt.", "..w.ppppp.w..", ".pp.pwpwp.pp.", ".pppppppppppp", ".pwppwpwppwpp"],
    "spasskaya": ["...r...", "...t...", "...t...", "..ttt..", "..ddd..", "..dyd..", ".ddddd.", ".dodod.", ".ddddd.", "ddddddd", "dodddod"],
    "msu": ["......y......", "......s......", ".....sss.....", ".....sos.....", "....sssss....", "....sosos....", ".s..sssss..s.", ".ss.sosos.ss.", ".ssssssssssss", ".sosososososo", "sssssssssssss"],
    "hagia": ["w.....y.....w", "w....ggg....w", "w..ggggggg..w", "w.ggggggggg.w", "wpppppppppppw", "wpopopopopopw", "wpppppppppppw"],
    "bluemosque": ["w..w....y....w..w", "w..w...ggg...w..w", "w..w.ggggggg.w..w", "w..wgggggggggw..w", "w.wwwwwwwwwwwww.w", "wwwowowowowowowww", "wwwwwwwwwwwwwwwww"],
    "galata": ["..k..", ".kkk.", "kkkkk", "sosos", ".sss.", ".sos.", ".sss.", ".sos.", ".sss."],
    "parthenon": ["......ww......", "...wwwwwwww...", "wwwwwwwwwwwwww", "w.w.w.w.w.w.ww", "w.w.w.w.w.w.ww", "wwwwwwwwwwwwww"],
    "vitus": ["......k..k...", "......k..k...", "..k...s..s...", "..s...ss.s...", "..s..sssss...", "..sssssosss..", "wwwwwwwwwwwww", "wowowowowowow", "ddddddddddddd"],
    "tyn": ["k..k", "k..k", "kkkk", "ksks", "ssss", "soos", "ssss", "soos"],
    "charles": [".k...............k", ".s...............s", ".s...............s", "ssssssssssssssssss", "ss..sss..sss..ssss", "s....s....s....sss"],
    "burj": ["...w...", "...w...", "...w...", "...w...", "...b...", "...b...", "...b...", "..bb...", "..bb...", "..bo...", "..bbb..", "..bob..", "..bbb..", "..bob..", ".bbbb..", ".bobb..", ".bbbbb.", ".bobob.", ".bbbbb.", ".bobob.", "bbbbbbb", "bobobob", "bbbbbbb", "bobobob"],
    "alarab": ["w.....", "ww....", "wwb...", "wwwb..", "wwwwb.", "wwwwb.", "wwwwwb", "wwwwwb", "wwwwwb", "wwwww."],
    "frame": ["yyyyyyy", "y.....y", "y.....y", "y.....y", "y.....y", "y.....y", "y.....y", "yyyyyyy"],
    "kingdom": ["bbbbbbb", "bb...bb", "bb...bb", "bb...bb", "bbb.bbb", "bbbbbbb", ".bobob.", ".bbbbb.", ".bobob.", ".bbbbb.", ".bobob.", ".bbbbb.", ".bobob.", ".bbbbb.", ".bobob.", ".bbbbb.", ".bobob."],
    "faisaliah": ["...w...", "...w...", "...g...", "..g.g..", "..yyy..", "..gyg..", "..ggg..", ".ggggg.", ".gogog.", ".ggggg.", ".gogog.", "ggggggg", "gogogog"],
    "pyramids": [".........s....................", "........sss...................", ".......sssss.........s........", "......sssssss.......sss.......", ".....sssssssss.....sssss......", "....sssssssssss...sssssss...s.", "...sssssssssssss.sssssssss.sss", "..ssssssssssssssssssssssssssss", ".sssssssssssssssssssssssssssss"],
    "cairotower": ["..w..", "..w..", ".www.", ".wow.", ".www.", "..w..", ".s.s.", "..s..", ".s.s.", "..s..", ".s.s.", "..s..", ".s.s."],
    "minaret": ["..y..", "..s..", "..s..", ".sss.", "..s..", "..s..", ".sss.", ".sos.", ".sss."],
    "hillbrow": ["...w...", "...w...", "...w...", "..www..", ".wwwww.", "..www..", "...w...", "...w...", "...w...", "...w...", "...w...", "...w...", "...w...", "...w...", "..www.."],
    "kicc": [".ssss.", "ssssss", ".ssss.", ".soso.", ".ssss.", ".soso.", ".ssss.", ".soso.", ".ssss.", ".soso.", ".ssss."],
    "tokyotower": ["...r...", "...w...", "...r...", "...r...", "...w...", "..rrr..", "...r...", "...w...", "..rrr..", "..r.r..", "..www..", ".rr.rr.", ".r...r.", ".r...r.", "rr...rr", "r.....r"],
    "skytree": ["..w..", "..w..", "..w..", "..w..", ".www.", ".nnn.", "..w..", "..w..", ".www.", ".wnw.", ".www.", "..w..", "..w..", "..w..", ".www.", ".w.w.", ".www.", ".w.w.", ".www.", ".w.w.", ".www.", "w.w.w", "w.w.w"],
    "metrogov": [".gg...gg.", ".gg...gg.", ".go...og.", ".gg...gg.", ".go...og.", ".ggg.ggg.", ".gogogog.", ".ggggggg.", ".gogogog.", "ggggggggg", "gogogogog", "ggggggggg", "gogogogog"],
    "namsan": ["..r..", "..w..", "..w..", ".www.", ".nnn.", ".www.", "..w..", "..w.."],
    "lotte": ["..b.b..", "..b.b..", "..bbb..", "..bob..", "..bbb..", "..bob..", "..bbb..", ".bbobb.", ".bobob.", ".bbobb.", ".bobob.", ".bbobb.", ".bobob.", "bbobobb", "bobobob", "bbobobb", "bobobob", "bbobobb", "bobobob", "bbobobb", "bobobob"],
    "cctv": ["kkkkkkkk", "kkkkkkkk", "kk....kk", "kk....kk", "kk....kk", "kk....kk", "kkkkk.kk", "kkkkkkkk", "kkkkkkkk"],
    "zun": ["bbbbb", "bbbbb", "bobob", ".bbb.", ".bob.", ".bbb.", ".bob.", ".bbb.", ".bob.", ".bbb.", ".bob.", ".bbb.", ".bob.", ".bbb.", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob"],
    "heaven": [".....y.....", "....bbb....", "...bbbbb...", "....rrr....", "..bbbbbbb..", "...rrrrr...", ".bbbbbbbbb.", "..rrororr..", "wwwwwwwwwww"],
    "pearl": ["...w...", "...w...", "...w...", "...p...", "...w...", "..ppp..", "..ppp..", "...w...", "...w...", "...w...", "...w...", "..ppp..", ".ppppp.", ".ppppp.", "..ppp..", "..w.w..", ".w.w.w.", "w..w..w"],
    "jinmao": ["..w..", "..w..", ".ggg.", ".gog.", ".ggg.", ".gog.", ".ggg.", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog"],
    "swfc": ["bbbbb", "b...b", "b...b", "bbbbb", "bobob", "bbobb", ".bob.", ".bbb.", ".bob.", ".bbb.", ".bob.", ".bbb.", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob"],
    "shtower": ["..b..", "..bb.", ".bbb.", ".bob.", ".bbb.", ".bob.", ".bbb.", ".bob.", ".bbbb", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb"],
    "boc": ["w...w", "w...w", "b...b", "bw..b", "bbw.b", "bbbwb", "bwbbb", "bbwbb", "bbbwb", "bwbbb", "bbwbb", "bbbwb", "bobob", "bbbbb", "bobob", "bbbbb"],
    "ifc": [".w.w.", "wwwww", "ggggg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog", "ggogg", "gogog"],
    "centralplaza": ["..w..", "..w..", "..w..", ".yyy.", "yyyyy", "sosos", "ssoss", "sosos", "ssoss", "sosos", "ssoss", "sosos", "ssoss", "sosos", "ssoss"],
    "junk": ["..r..r.", ".rr.rr.", "rrrrrr.", "rr.rrr.", "...k...", "ddddddd", ".ddddd."],
    "mbs": ["wwwwwwwwwwwwwwwwww", ".wwwwwwwwwwwwwwww.", "..www...www...www.", "..wow...wow...wow.", "..www...www...www.", "..wow...wow...wow.", "..www...www...www.", "..wow...wow...wow.", "..www...www...www.", "..wow...wow...wow.", ".wwww..wwww..wwww.", ".wwow..wwow..wwow.", ".wwww..wwww..wwww.", "wwwowwwwwowwwwwoww"],
    "merlion": [".ww.", "wwww", "bw..", ".ww.", ".ww.", "wwww"],
    "artsci": ["w.w.w.w", "wwwwwww", ".wwwww.", "..www.."],
    "petronas": ["..w.....w..", "..w.....w..", "..w.....w..", "..w.....w..", ".www...www.", ".wow...wow.", ".www...www.", ".wow...wow.", "wwwww.wwwww", "wowow.wowow", "wwowwwwwoww", "wowow.wowow", "wwoww.wwoww", "wowow.wowow", "wwoww.wwoww", "wowow.wowow", "wwoww.wwoww", "wowow.wowow", "wwoww.wwoww", "wowow.wowow"],
    "merdeka": ["...w..", "...w..", "...w..", "...b..", "..bb..", "..bbb.", "..bob.", ".bbbb.", ".bobb.", ".bbob.", ".bobb.", ".bbob.", "bbobb.", "bobobb", "bbobob", "bobobb", "bbobob", "bobobb", "bbobob", "bobobb", "bbobob", "bobobb", "bbobob"],
    "kltower": ["..w..", "..w..", "..w..", ".www.", "wnnnw", ".www.", "..w..", "..w..", "..w..", "..w..", "..w..", "..w.."],
    "watarun": [".....w.....", ".....w.....", ".....w.....", "....www....", ".w..www..w.", ".w..www..w.", ".w.wwwww.w.", "wwwwwwwwwww", "wwowwwwwoww"],
    "mahanakhon": ["bbbbb", "bobob", "bb.bb", "bo..b", "bbb.b", "bobob", "bbbbb", ".bobb", "..bbb", "b.bob", "bbbbb", "bobob", "bbbbb", "bobob", "bbbbb", "bobob", "bbbbb", "bobob"],
    "baiyoke": ["..w..", "..w..", ".yyy.", "ppppp", "pogop", "ppppp", "pogop", "ppppp", "pogop", "ppppp", "pogop", "ppppp", "pogop", "ppppp", "pogop", "ppppp"],
    "taipei": ["...w...", "...w...", "...w...", "..ttt..", "..tot..", "..ttt..", ".ttttt.", "..tot..", ".ttttt.", "..tot..", ".ttttt.", "..tot..", ".ttttt.", "..tot..", ".ttttt.", "..tot..", ".ttttt.", "..tot..", ".ttttt.", ".totot.", "ttttttt", "tototot"],
    "gateway": ["..s.....s..", "..sssssss..", "sssssssssss", "sss.sss.sss", "ss...s...ss", "ss...s...ss"],
    "sealink": ["....e......e......", "...ee.....ee......", "..e.ee...e.ee.....", ".e..e.e.e..e.e....", "eeeeeeeeeeeeeeeeee", "....e......e......"],
    "indiagate": ["..sssss..", ".sssssss.", ".ss...ss.", ".ss...ss.", ".ss...ss.", ".ss...ss."],
    "lotus": [".....w.....", "...w.w.w...", "..wwwwwww..", "w.wwwwwww.w", "wwwwwwwwwww"],
    "qutub": [".s.", ".s.", "sss", ".s.", ".s.", "sss", ".s.", ".s.", "sss", "sss", "sss"],
    "monas": ["..y..", ".yyy.", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "wwwww", ".www."],
    "opera": ["......ww..........", ".....www....ww....", ".ww.wwww...www....", ".wwwwwwww.wwww.ww.", "wwwwwwwwwwwwwwwww.", "wwwswwwwswwwwwswww", "wwsswwwsswwwwsswww", "ssssssssssssssssss"],
    "harbridge": ["..........eeeeeeee..........", "......eeeeeeeeeeeeeeee......", "....eeee..e..e..e..eeee.....", "..seee.e..e..e..e..e.eees...", "..see..e..e..e..e..e..ees...", "eeseeeeeeeeeeeeeeeeeeeeeseee", "..ss..................ss....", "..ss..................ss...."],
    "sydtower": ["..w..", "..w..", ".yyy.", ".yyy.", ".sss.", "..s..", "..s..", "..s..", "..s..", "..s..", "..s..", "..s.."],
    "eureka": ["yyyy.", "yyyyb", "bbbbb", "bobob", "bbrbb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob", "bbobb", "bobob"],
    "artspire": ["...w...", "...w...", "...w...", "...w...", "..w.w..", "..www..", ".w.w.w.", "wwwwwww"],
    "skytower": ["..w..", "..w..", "..w..", "..w..", ".www.", ".nnn.", "wwwww", ".www.", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", "..w..", ".www.", ".www."],
    "hallgrims": ["....w....", "....g....", "...ggg...", "...gog...", "...ggg...", "..ggggg..", "..ggogg..", ".ggggggg.", ".ggggggg.", "ggggggggg", "gogggggog"],
    "windmill": ["w...w", ".w.w.", "..k..", ".wkw.", "wkkkw", "..k..", ".kok.", ".kkk."],
    "westerkerk": ["..y..", "..b..", "..b..", ".sss.", ".sys.", ".sss.", ".ppp.", ".pop.", ".ppp.", ".pop."],
    "customhouse": ["..k..", ".kkk.", "sssss", "sysys", "sssss", "sosos", "sssss", "sosos", "sssss"],
    "cityhall": ["..k..", "..w..", ".www.", ".wyw.", ".www.", ".sss.", ".sos.", ".sss.", "sssss", "sosos", "sssss"],
    "puente": ["......w....", ".....ww....", "....w.w....", "...w..w....", "..w...w....", "wwwwwwwwwww"],
    "coit": [".w.", "www", ".w.", ".w.", ".w.", ".w."],
    "palm": ["v.v", ".v.", "vsv", ".s.", ".s."],
    "pine": [".vvv.", "vvvvv", "..s..", "..s.."],
    "acacia": [".vvvvv.", "vvvvvvv", "...s...", "..ss..."],
    "boat": [".w.", ".ww", "www"],
    "courthouse": ["...t...", "..ttt..", "..www..", "wwwwwww", "wowowow"],
    "vittoriano": ["w.........w", "wwwwwwwwwww", "w.w.w.w.w.w", "wwwwwwwwwww", "wowowowowow"],
    "metropolis": ["...y...", "...k...", "..kkk..", ".wwwww.", ".wowow.", ".wwwww.", ".wowow."],
    "kremlinwall": ["d.d.d.d.d.d.d.d", "ddddddddddddddd", "ddddddddddddddd"],
}
 
# ---- small helpers ----------------------------------------------------------
 
W = 64
H = 32
PI = 3.141592653589793
 
 
def clamp(v, a, b):
    return a if v < a else (b if v > b else v)
 
 
def mix(a, b, t):
    """Blend two colors; t = 0 gives a, t = 1 gives b."""
    if t <= 0:
        return a
    if t >= 1:
        return b
    return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t]
 
 
def scale(a, k):
    return [a[0] * k, a[1] * k, a[2] * k]
 
 
def tint(a, b):
    return [a[0] * b[0] / 255.0, a[1] * b[1] / 255.0, a[2] * b[2] / 255.0]
 
 
def smooth(a, b, v):
    t = clamp((v - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)
 
 
def rand(x, y, s):
    """A repeatable 0-1 number for a pixel."""
    h = (x * 73856 + y * 19349 + s * 83492 + 7919) % 1000003
    h = (h * h + 12345) % 1000003
    h = (h * 7213 + s * 31 + 17) % 1000003
    return ((h * h + 977) % 1000003) / 1000003.0
 
 
def noise(x, y, s):
    """Soft random texture."""
    xi = math.floor(x)
    yi = math.floor(y)
    u = x - xi
    v = y - yi
    u = u * u * (3.0 - 2.0 * u)
    v = v * v * (3.0 - 2.0 * v)
    a = rand(xi, yi, s)
    b = rand(xi + 1, yi, s)
    c = rand(xi, yi + 1, s)
    d = rand(xi + 1, yi + 1, s)
    return (a + (b - a) * u) * (1.0 - v) + (c + (d - c) * u) * v
 
 
def billow(x, y, s):
    return noise(x, y, s) * 0.65 + noise(x * 2.1, y * 2.1, s + 7) * 0.35
 
 
 
def sind(d):
    return math.sin(d * PI / 180.0)
 
 
def cosd(d):
    return math.cos(d * PI / 180.0)
 
 
def outline(pts):
    """[[column, row], ...] -> the row for each of the 64 columns."""
    out = []
    i = 0
    for x in range(W):
        if i < len(pts) - 2 and x >= pts[i + 1][0]:
            i += 1
        a = pts[i]
        b = pts[i + 1]
        out.append(a[1] + (b[1] - a[1]) * clamp((x - a[0]) / (b[0] - a[0] + 0.0), 0.0, 1.0))
    return out
 
 
# ---- the sky clock --------------------------------------------------------------
 
def sky_clock(unix, lat, lon):
    """Everything is worked out from the date, time and place: no lookups.
    part runs 0 to 1 from sunrise to sunset (up = True) or sunset to sunrise."""
    d = unix / 86400.0 - 10957.5
    g = 357.529 + 0.98560028 * d
    sun_lon = 280.459 + 0.98564736 * d + 1.915 * sind(g) + 0.02 * sind(2.0 * g)
    e = 23.439
    ra = math.atan2(sind(sun_lon) * cosd(e), cosd(sun_lon)) * 180.0 / PI
    dec = math.asin(sind(e) * sind(sun_lon)) * 180.0 / PI
    ha = (280.46062 + 360.98564737 * d + lon - ra + 180.0) % 360.0 - 180.0
    alt = math.asin(clamp(sind(lat) * sind(dec) + cosd(lat) * cosd(dec) * cosd(ha), -1.0, 1.0)) * 180.0 / PI
    # half the day's length, as an angle: sunrise is when the sun's top edge shows
    c = (sind(-0.833) - sind(lat) * sind(dec)) / (cosd(lat) * cosd(dec))
    half = math.acos(clamp(c, -0.99999, 0.99999)) * 180.0 / PI
    up = abs(ha) <= half
    if up:
        part = (ha + half) / (2.0 * half)
    else:
        part = ((ha - half) % 360.0) / (360.0 - 2.0 * half)
    # the moon's phase depends only on the date: 0 new, 90 first quarter, 180 full
    el = 297.850 + 12.190749 * d
    mm = 134.963 + 13.064993 * d
    moon_lon = (218.316 + 13.176396 * d + 6.289 * sind(mm) - 1.274 * sind(mm - 2.0 * el) +
                0.658 * sind(2.0 * el) - 0.186 * sind(g))
    return {"up": up, "part": part, "alt": alt, "morning": ha < 0, "half": half, "ha": ha,
            "phase": (moon_lon - sun_lon) % 360.0}
 
 
# ---- colors -----------------------------------------------------------------------
 
# sun height, top of sky, horizon toward the sun, horizon away from it
SKIES = [
    [-18.0, [1, 2, 10], [4, 8, 24], [4, 8, 24]],
    [-11.0, [3, 7, 32], [18, 18, 56], [14, 20, 54]],
    [-6.0, [12, 22, 72], [96, 44, 88], [52, 50, 100]],
    [-2.5, [28, 46, 120], [226, 98, 58], [140, 92, 148]],
    [1.0, [44, 78, 156], [255, 156, 72], [222, 144, 156]],
    [6.0, [44, 104, 188], [240, 194, 128], [200, 192, 208]],
    [14.0, [30, 104, 204], [144, 196, 236], [144, 196, 236]],
    [35.0, [20, 88, 200], [120, 184, 240], [120, 184, 240]],
]
 
PAINTS = {
    "g": [142, 148, 158], "b": [92, 142, 182], "k": [62, 66, 80], "s": [190, 170, 138], "w": [222, 224, 226],
    "p": [172, 112, 94], "d": [196, 108, 72], "t": [104, 160, 144], "y": [226, 180, 84], "r": [192, 56, 46],
    "e": [118, 134, 144], "v": [54, 108, 50], "n": [120, 150, 190], "o": [70, 84, 104],
}
NEON = [[255, 70, 160], [80, 200, 255], [255, 170, 60], [130, 255, 140], [190, 110, 255]]
HILLS = {"green": [84, 110, 88], "brown": [152, 124, 98], "rock": [128, 124, 116]}
GROUNDS = {
    "park": [66, 116, 54], "palms": [88, 122, 62], "desert": [196, 158, 106], "savanna": [178, 150, 80],
    "beach": [226, 204, 156], "pool": [72, 126, 58],
}
 
 
def sky_colors(alt, away):
    """[top, horizon]; away runs 0 (facing the sun) to 1 (back to it)."""
    a = SKIES[0]
    b = SKIES[0]
    for row in SKIES:
        b = row
        if alt < row[0]:
            break
        a = row
    t = 0.0 if a[0] == b[0] else (alt - a[0]) / (b[0] - a[0])
    t = clamp(t, 0.0, 1.0)
    return [mix(a[1], b[1], t), mix(mix(a[2], b[2], t), mix(a[3], b[3], t), away)]
 
 
# ---- the painting ---------------------------------------------------------------
 
def put(px, x, y, c, a):
    if a > 0.004 and x >= 0 and x < W and y >= 0 and y < H:
        px[y][x] = mix(px[y][x], c, a)
 
 
def arc(part):
    """The clock hand: rises at the left edge, peaks at the middle, sets at the right."""
    return [4.0 + 55.0 * part, 23.0 - 19.0 * math.sin(PI * part)]
 
 
def draw_moon(px, x, y, phase, south, seen, glow):
    cut = cosd(phase)
    full = (1.0 - cut) / 2.0
    lit_right = (phase < 180.0) != south
    mx = math.floor(x + 0.5)
    my = math.floor(y + 0.5)
    if glow > 0.02:
        for j in range(-5, 6):
            for i in range(-5, 6):
                r2 = i * i + j * j
                if r2 < 30:
                    put(px, mx + i, my + j, [150, 164, 210], glow * full * 0.34 * (1.0 - r2 / 30.0))
    for j in range(-3, 4):
        for i in range(-3, 4):
            if i * i + j * j < 10.5:
                edge = math.sqrt(max(0.0, 10.4 - j * j))
                across = i if lit_right else -i
                on = across >= cut * edge - 0.15 and full > 0.02
                c = [240, 238, 222] if on else [32, 38, 60]
                if on and (i + 2 * j) % 5 == 0:
                    c = [212, 210, 198]                 # a hint of craters
                put(px, mx + i, my + j, c, seen)
 
 
def block_top(shape, i, wide):
    """How many rows a building's roof line drops at column i."""
    if shape == "l":
        return i
    if shape == "r":
        return wide - 1 - i
    if shape == "p":
        return abs(2 * i - (wide - 1))
    if shape in ["d", "t"]:
        return 1 if i == 0 or i == wide - 1 else 0
    return 0
 
 
def paint(m, w, unix):
    """m: one city. w: its weather. Returns 32 rows of 64 [r, g, b]."""
    seed = m["seed"]
    t = sky_clock(unix, m["lat"], m["lon"])
    alt = t["alt"]
    ground = m["ground"]
    water = ground in ["river", "lake", "bay", "canal"]
    street = 26 if water else 28
    day = smooth(-9.0, 9.0, alt)
    dusk = smooth(-10.0, -2.0, alt) * (1.0 - smooth(3.0, 12.0, alt))
    wet = max(w["snow"], w["rain"])
    dry = 1.0 - wet
    gloom = clamp(smooth(0.6, 1.0, w["cover"]) * 0.75 + wet * 0.3, 0.0, 1.0)
    minute = unix // 60
    beat = minute % 9973
    drift = (minute % 100000) * (0.03 + w["wind"] / 160.0)
    murk = 1.0 - (0.5 if w["storm"] else w["rain"] * 0.3)
    hand = arc(t["part"])
    # the glow of dawn sits at the left, where the sun comes up, and dusk at the right
    side = 0.0 if t["morning"] else 63.0
 
    # sky
    toward = sky_colors(alt, 0.0)
    away = sky_colors(alt, 1.0)
    gray = mix(mix([14, 17, 30], scale([132, 143, 158], murk), day), [150, 96, 108], dusk * 0.35 * dry)
    px = []
    for y in range(H):
        fall = math.pow(clamp(y / 25.0, 0.0, 1.0), 1.4)
        near_c = mix(toward[0], toward[1], fall)
        far_c = mix(away[0], away[1], fall)
        row = []
        for x in range(W):
            c = mix(near_c, far_c, smooth(6.0, 60.0, abs(x - side)))
            row.append(mix(c, mix(gray, toward[0], 0.12), gloom * 1.12))
        px.append(row)
    low = px[25][32]
 
    # stars: every new picture brightens some and fades others
    dark = (1.0 - smooth(-13.0, -5.0, alt)) * (1.0 - smooth(0.45, 0.9, w["cover"])) * (1.0 - wet)
    if w["fog"]:
        dark = 0.0
    if dark > 0.02:
        for y in range(23):
            for x in range(W):
                if rand(x, y, 3) > 0.968:
                    glow = 0.2 + 0.35 * rand(x, y, 5) + 0.5 * rand(x + minute % 997, y, 6)
                    put(px, x, y, [255, 226, 190] if rand(x, y, 4) > 0.75 else [214, 226, 255], dark * glow)
 
    # the clock hand: the sun by day, the moon by night
    if t["up"]:
        low_sun = 1.0 - smooth(0.0, 24.0, alt)
        glow = mix([255, 244, 196], [255, 112, 36], low_sun)
        for y in range(29):
            for x in range(W):
                dx = x - hand[0]
                dy = y - hand[1]
                r2 = dx * dx + dy * dy
                if r2 < 400.0:
                    a = 1.0 if r2 < 9.6 else 0.62 * math.pow(2.71828, (3.1 - math.sqrt(r2)) / 4.2)
                    put(px, x, y, glow, a * (1.0 - gloom * 0.96))
    else:
        draw_moon(px, hand[0], hand[1], t["phase"], m["lat"] < 0, 1.0 - gloom * 0.88, (1.0 - gloom) * (1.0 - day))
 
    # clouds
    warm = [255, 158, 150] if t["morning"] else [255, 126, 84]
    lit = mix(mix([26, 30, 48], [244, 247, 252], day), warm, dusk * 0.8 * (1.0 - wet * 0.85))
    lit = scale(lit, 0.35 + 0.65 * murk)
    under = mix(mix([22, 26, 42], scale([150, 162, 180], murk * murk), day), [124, 62, 88], dusk * 0.7 * (1.0 - wet * 0.85))
    cloud = mix(lit, under, gloom * 0.8)
    if w["cover"] > 0.1:
        lo = 0.93 - w["cover"] * 0.84
        for y in range(20):
            lift = 0.05 - abs(y - 6) * 0.011
            for x in range(W):
                n = billow((x + drift) / 10.0, y / 4.0, 40) + lift
                a = smooth(lo, lo + 0.17, n)
                if a > 0.01:
                    n2 = noise((x + drift) / 10.0, (y - 1.5) / 4.0, 40)
                    put(px, x, y, mix(cloud, under, clamp((n2 - lo) * 2.2, 0.0, 0.75)), a * 0.93)
 
    # wind: long streaks racing across the sky
    if w["wind"] >= 9.0:
        for i in range(math.floor(3 + min(6.0, w["wind"] / 4.0))):
            sx = math.floor(rand(i, beat, 60) * 70.0) - 8
            sy = 2 + math.floor(rand(i, beat, 61) * 19.0)
            for k in range(9 + math.floor(rand(i, beat, 62) * 8.0)):
                put(px, sx + k, sy - (1 if k > 9 else 0), mix(lit, [255, 255, 255], 0.35), 0.1 + 0.03 * k)
 
    # light on the ground
    light = clamp((0.05 + 0.95 * smooth(-7.0, 16.0, alt)) * (1.0 - gloom * 0.4) * (0.6 + 0.4 * murk), 0.0, 1.0)
    shine = mix(mix([22, 26, 48], [255, 255, 255], light), [255, 190, 150], dusk * 0.4 * (1.0 - gloom))
    # walls keep a faint city glow at night so the towers stand out from the sky
    wall = mix(mix([50, 56, 92], [255, 255, 255], light), [255, 190, 150], dusk * 0.4 * (1.0 - gloom))
    air = mix(low, gray, gloom)
    lamps = max(1.0 - smooth(-6.0, 1.0, alt), 0.55 * smooth(0.7, 1.0, gloom) * (1.0 - smooth(4.0, 40.0, alt)))
    if w["storm"]:
        lamps = max(lamps, 0.5)
    # most windows are lit in the evening, and only a few before dawn
    awake = 0.62
    if not t["up"]:
        awake = 0.66 - 0.42 * smooth(0.35, 0.75, t["part"]) + 0.2 * smooth(0.88, 1.0, t["part"])
    frost = 0.85 if w["snow"] > 0 or w["icy"] else 0.0
 
    # hills or mountains behind the city
    if len(m["ridge"]) > 0:
        rows = outline(m["ridge"])
        hill = HILLS[m["hills"]]
        for x in range(W):
            for y in range(math.floor(rows[x] + 0.7), street + 1):
                c = scale(hill, 0.88 + 0.24 * noise(x / 1.8, y / 3.0, seed + 5))
                if m["snowy"] and y < rows[x] + m["snowy"] + noise(x / 1.5, y / 2.0, seed + 6) * 2.0:
                    c = [232, 238, 248]
                c = mix(c, [226, 234, 246], frost * 0.6)
                put(px, x, y, mix(tint(c, shine), air, 0.34), 1.0)
 
    # ordinary buildings: a far row in the haze, then a nearer one
    windows = []
    fill = m["fill"]
    for layer in range(2):
        x = fill[2]
        for k in range(40):
            if x > fill[3]:
                break
            wide = 2 + math.floor(rand(k, 1 + layer, seed) * 2.6)
            mid = 1.0 - abs((x - fill[2]) * 2.0 / (fill[3] - fill[2] + 1.0) - 1.0)
            reach = (fill[1] - fill[0]) * (0.45 + 0.55 * mid)
            tall = fill[0] + math.floor(rand(k, 3 + layer, seed) * (reach + 0.99))
            if layer == 1:
                tall = max(1, tall - math.floor((fill[1] - fill[0]) * 0.5) - 1)
            tone = PAINTS[m["mix"][math.floor(rand(k, 5 + layer, seed) * (len(m["mix"]) - 0.01))]]
            tone = mix(tint(scale(tone, 0.8), wall), air, 0.42 if layer == 0 else 0.14)
            for bx in range(x, min(fill[3] + 1, x + wide)):
                for y in range(street - tall + 1, street + 1):
                    c = tone
                    if y == street - tall + 1 and frost > 0:
                        c = mix(c, tint([236, 241, 250], shine), frost)
                    put(px, bx, y, c, 1.0)
                    if rand(bx, y, seed + 7) > 0.35 and y > street - tall + 1 and (y + k) % 2 == 0:
                        windows.append([bx, y, 0.6 if layer == 0 else 0.9])
            x += wide
 
    # this city's own towers
    for one in m["blocks"]:
        tone = PAINTS[one[3]]
        shape = one[4]
        for i in range(one[1]):
            drop = block_top(shape, i, one[1])
            bx = one[0] + i
            first = street - one[2] + 1 + drop
            # the side facing the sun is brighter
            face = 1.0
            if one[1] > 1:
                face = 1.0 + 0.16 * (1.0 - 2.0 * i / (one[1] - 1.0)) * (1.0 if hand[0] < bx else -1.0) * day
            for y in range(first, street + 1):
                c = tint(scale(tone, 0.94 * face), wall)
                pane = (y - first) % 2 == 1 and (bx + y // 2) % 2 == 0
                if pane:
                    c = scale(c, 0.84)
                if y == first and frost > 0:
                    c = mix(c, tint([236, 241, 250], shine), frost)
                put(px, bx, y, mix(c, air, 0.07), 1.0)
                if y > first and (street - y) % 2 == 1 and rand(bx, y, seed + 8) > 0.12:
                    windows.append([bx, y, 1.0])
        if shape == "s":
            mast = one[0] + one[1] // 2
            for k in range(1, 4):
                put(px, mast, street - one[2] + 1 - k, tint([210, 214, 220], shine), 0.95)
            put(px, mast, street - one[2] - 2, [255, 60, 50], lamps * (1.0 if rand(mast, beat, 70) > 0.4 else 0.25))
 
    # and its landmarks
    party = NEON[(minute // 3) % 5]
    floods = []
    for one in m["art"]:
        art = ART[one[0]]
        base = street - one[2]
        for j in range(len(art)):
            for i in range(len(art[j])):
                ch = art[j][i]
                if ch != ".":
                    x = one[1] + i
                    y = base - len(art) + 1 + j
                    c = tint(PAINTS[ch], wall)
                    if frost > 0 and (j == 0 or art[j - 1][i] == "."):
                        c = mix(c, tint([236, 241, 250], shine), frost * 0.8)
                    put(px, x, y, mix(c, air, 0.05), 1.0)
                    if ch == "o":
                        windows.append([x, y, 1.0])
                    elif ch == "n":
                        floods.append([x, y, party, 0.9])
                    elif ch != "v" and one[0] not in ["boat", "junk", "palm", "pine", "acacia"]:
                        glow = scale(PAINTS[ch], 0.72)
                        floods.append([x, y, [min(255.0, glow[0] + 70.0), glow[1] + 34.0, glow[2]], 0.5 if j > 2 else 0.64])
 
    # the ground
    if not water:
        g_c = GROUNDS[ground]
        for y in range(street + 1, H):
            for x in range(W):
                c = scale(g_c, 0.82 + 0.32 * noise(x / 1.7, y / 1.4, seed + 9))
                c = mix(c, [228, 235, 246], frost)
                put(px, x, y, mix(tint(c, shine), gray, wet * 0.15), 1.0)
        if ground in ["park", "palms"]:
            for k in range(13):                 # a line of trees along the street
                tx = math.floor(rand(k, 1, seed + 30) * 63.0)
                c = tint(mix([44, 92, 46], [228, 235, 246], frost * 0.7), shine)
                put(px, tx, street, c, 1.0)
                put(px, tx + 1, street, scale(c, 0.85), 1.0)
                put(px, tx, street - 1, scale(c, 1.12), 0.9)
 
    # night: windows, floodlit landmarks, street lamps
    if lamps > 0.02:
        for f in floods:
            put(px, f[0], f[1], f[2], f[3] * lamps)
        for p in windows:
            r = rand(p[0], p[1], 14)
            if rand(p[0] + minute % 991, p[1], 15) > 0.94:
                r = 1.0 - r                     # someone flips a switch
            if r < awake:
                c = [255, 196, 104]
                if r < awake * 0.24:
                    c = [255, 240, 208]
                elif r < awake * 0.34:
                    c = [170, 210, 255]
                put(px, p[0], p[1], c, lamps * p[2] * (0.55 + 0.45 * rand(p[0], p[1], 13)))
        if not water:
            for x in range(W):
                if (x + 1) % 6 == 0:
                    put(px, x, street + 1, [255, 206, 130], lamps * 0.8)
            for k in range(4):                  # a few cars
                cx = math.floor(rand(k, beat, 33) * 63.0)
                put(px, cx, street + 2, [255, 244, 214] if k % 2 == 0 else [255, 52, 40], lamps * 0.9)
 
    # water mirrors the city
    if water:
        calm = 1.0 - smooth(3.0, 16.0, w["wind"]) * 0.5
        deep = mix([6, 10, 26], [30, 88, 124] if ground != "canal" else [44, 82, 84], light)
        for y in range(street + 1, H):
            up = y - street
            src = street - math.floor(up * up * 0.35 + up * 1.7)
            for x in range(W):
                wob = math.floor(noise(x / 3.0 + minute % 500, y * 1.7, 55) * 3.0) - 1
                c = mix(deep, scale(px[max(0, src)][clamp(x + wob, 0, W - 1)], 0.9), 0.62 * calm)
                if rand(x + minute % 700, y, 56) > 0.94:
                    c = mix(c, lit, 0.2)
                px[y][x] = c
    if ground == "pool":
        for y in range(street + 2, H):          # the reflecting pool
            src = street - (y - street) * 3
            for x in range(10, 54):
                px[y][x] = mix(mix([8, 12, 28], [60, 110, 140], light), px[src][x], 0.6)
    for one in m["art"]:                        # boats and quays sit on the water
        if one[2] < 0:
            art = ART[one[0]]
            for j in range(len(art)):
                for i in range(len(art[j])):
                    ch = art[j][i]
                    if ch != ".":
                        c = mix(tint(PAINTS[ch], shine), [255, 200, 130], lamps * 0.35)
                        put(px, one[1] + i, street - one[2] - len(art) + 1 + j, c, 1.0)
 
    # fog
    if w["fog"]:
        for y in range(H):
            for x in range(W):
                n = billow((x + drift) / 12.0, y / 5.0, 99)
                put(px, x, y, mix(cloud, gray, 0.4), 0.35 + 0.5 * smooth(4.0, 24.0, y + n * 8.0))
 
    # what is falling
    lean = clamp(w["wind"] / 12.0, 0.0, 1.4)
    if w["rain"] > 0:
        c = mix([84, 110, 160], [184, 210, 244], day)
        for i in range(math.floor(12 + w["rain"] * 40)):
            x = rand(i, beat, 31) * 72.0 - 5.0
            y = math.floor(rand(i, beat, 32) * 30.0)
            for k in range(3):
                put(px, math.floor(x + k * lean), y + k, c, 0.62 - k * 0.12)
    if w["snow"] > 0:
        c = mix([170, 182, 214], [255, 255, 255], 0.25 + 0.75 * day)
        for i in range(math.floor(24 + w["snow"] * 90)):
            put(px, math.floor(rand(i, beat, 33) * W), math.floor(rand(i, beat, 34) * H), c, 0.55 + 0.45 * rand(i, beat, 35))
    if w["storm"]:
        x = 8 + math.floor(rand(beat, 1, 50) * 46.0)
        for i in range(W):
            a = 0.18 * math.pow(2.71828, -abs(i - x) / 9.0)
            for y in range(H):
                put(px, i, y, [200, 190, 255], a)
        for y in range(3, 21):
            put(px, x, y, [255, 246, 190], 1.0)
            if rand(y, beat, 51) > 0.45:
                x += 1 if rand(y, beat, 52) > 0.5 else -1
                put(px, x, y, [255, 246, 190], 1.0)
    return px
 
 
# ---- weather ------------------------------------------------------------------------
 
def num(v):
    return 0.0 if v == None else v + 0.0
 
 
def clear_sky():
    """Used until a forecast arrives: the time of day and the city still show."""
    return {"word": "no forecast yet", "cover": 0.12, "snow": 0.0, "rain": 0.0, "storm": False, "fog": False,
            "wind": 3.0, "icy": False}
 
 
def from_word(word, cover, wind, temp):
    """A plain condition such as "partlycloudy" or "heavyrain" -> what to draw."""
    w = clear_sky()
    w["word"] = word
    w["wind"] = wind
    w["cover"] = cover
    hard = 0.55
    if "light" in word:
        hard = 0.25
    elif "heavy" in word:
        hard = 1.0
    if "snow" in word:
        w["snow"] = hard
    elif "sleet" in word:
        w["snow"] = hard * 0.5
        w["rain"] = hard * 0.5
    elif "rain" in word:
        w["rain"] = hard
    w["storm"] = "thunder" in word
    w["fog"] = word == "fog"
    if word == "cloudy":
        w["cover"] = max(cover, 0.85)
    elif w["rain"] + w["snow"] > 0:
        w["cover"] = max(cover, 0.6 if "showers" in word else 0.88)
    elif word == "clearsky":
        w["cover"] = min(cover, 0.1)
    w["icy"] = w["snow"] > 0 and temp <= 0.5
    return w
 
 
def hours_from_iso(s):
    """'2026-12-28T23:00:00Z' -> hours since 1970."""
    y = int(s[0:4])
    mo = int(s[5:7])
    yy = y - 1 if mo <= 2 else y
    era = yy // 400
    yoe = yy - era * 400
    mp = mo - 3 if mo > 2 else mo + 9
    doy = (153 * mp + 2) // 5 + int(s[8:10]) - 1
    return (era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468) * 24 + int(s[11:13])
 
 
def read_met(j, unix):
    """The entry for the current hour in a MET Norway forecast, or None."""
    p = j.get("properties")
    if p == None or p.get("timeseries") == None:
        return None
    best = None
    now = unix // 3600
    for one in p["timeseries"]:
        if hours_from_iso(one["time"]) > now and best != None:
            break
        best = one["data"]
    if best == None:
        return None
    ahead = best.get("next_1_hours")
    if ahead == None:
        ahead = best.get("next_6_hours")
    if ahead == None:
        return None
    word = ahead["summary"]["symbol_code"].split("_")[0]
    d = best["instant"]["details"]
    return from_word(word, num(d.get("cloud_area_fraction")) / 100.0, num(d.get("wind_speed")), num(d.get("air_temperature")))
 
 
def met_url(m):
    return "https://api.met.no/weatherapi/locationforecast/2.0/compact?lat=" + m["place"][0] + "&lon=" + m["place"][1]
 
 
def backup_url(m):
    return ("https://api.open-meteo.com/v1/forecast?latitude=" + m["place"][0] + "&longitude=" + m["place"][1] +
            "&current=weather_code,cloud_cover,wind_speed_10m,temperature_2m&wind_speed_unit=ms&temperature_unit=celsius")
 
 
def read_backup(j):
    """Open-Meteo's number codes -> the same plain words, or None."""
    d = j.get("current")
    if d == None or d.get("weather_code") == None:
        return None
    k = d["weather_code"]
    word = "clearsky"
    if k >= 95:
        word = "heavyrainandthunder"
    elif k in [45, 48]:
        word = "fog"
    elif (k >= 71 and k <= 77) or k in [85, 86]:
        word = "heavysnow" if k in [75, 86] else ("lightsnow" if k in [71, 77] else "snow")
    elif k in [56, 57, 66, 67]:
        word = "sleet"
    elif k >= 51:
        word = "heavyrain" if k in [65, 82] else ("lightrain" if k < 62 or k == 80 else "rain")
    elif k == 3:
        word = "cloudy"
    elif k == 2:
        word = "partlycloudy"
    elif k == 1:
        word = "fair"
    return from_word(word, num(d.get("cloud_cover")) / 100.0, num(d.get("wind_speed_10m")), num(d.get("temperature_2m")))
 
 
# ---- Glance ---------------------------------------------------------------------------
 
HEX = "0123456789abcdef"
AGENT = {"User-Agent": "CitySky/0.1 github.com/glance-led-dev/glance-dev-network"}
 
 
def hex2(v):
    n = int(clamp(v + 0.5, 0, 255))
    return HEX[n // 16] + HEX[n % 16]
 
 
def forecast(m, unix):
    r = http.get(met_url(m), headers = AGENT, ttl_seconds = 10800)
    if r["status_code"] == 200 and type(r["json"]) == "dict":
        w = read_met(r["json"], unix)
        if w != None:
            return w
    r = http.get(backup_url(m), ttl_seconds = 3600)
    if r["status_code"] == 200 and type(r["json"]) == "dict":
        w = read_backup(r["json"])
        if w != None:
            return w
    return clear_sky()
 
 
def city(c, ctx):
    m = CITIES.get(str(ctx.inputs.get("city", "New York")), CITIES["New York"])
    pct = str(ctx.inputs.get("brightness", "60"))
    level = (int(pct) if pct.isdigit() else 60) / 100.0
    px = paint(m, forecast(m, ctx.now.unix), ctx.now.unix)
    # neighbors of the same color share one rectangle
    for y in range(H):
        start = 0
        last = ""
        for x in range(W + 1):
            col = "" if x == W else "#" + hex2(px[y][x][0] * level) + hex2(px[y][x][1] * level) + hex2(px[y][x][2] * level)
            if col != last:
                if last != "":
                    c.rect(start, y, x - 1, y, fill = last)
                start = x
                last = col
 
