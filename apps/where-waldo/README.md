# Where Waldo

**Version 2.1.0**

Find the striped hero — and each scene's hidden **Bonus Prop** — in a busy pixel-art scene, then flip to the reveal page to see if you spotted both.

Built for a 384 x 32 display (six 64 px modules) in Glance Developer Network.

## Pages

The app has two pages that stay in sync using a daily puzzle seed (rolling over at **3:00 AM** local time):

1. **`hunt`** — hero mug shot, `WHERE / WALDO?`, a preview and callout of that scene's **Bonus Prop** (`FIND THE ...`), and the busy scene.
2. **`found`** — the exact same scene with a **green box** around Waldo, a **bright cyan box with a black outer border** around the bonus prop, and `FOUND / WALDO!` + `FOUND <PROP>!` on the left.

## Settings

| Setting | Choices | Default | What it does |
|---------|---------|---------|--------------|
| **Difficulty** | `EASY`, `MEDIUM`, `HARD`, `EXTREME` | `MEDIUM` | Controls how crowded and bright the scene is |
| **Scenes** | `RANDOM`, `BEACH`, `CITY`, `FAIR`, `SKI SLOPES`, `GROCERY STORE`, `MOVIE THEATER`, `MUSIC CONCERT`, `SPORTS STADIUM`, `CAMPSITE`, `HOLLYWOOD`, `HOLIDAY` | `RANDOM` | Picks the setting, the seasonal Holiday auto-scene, or a different year-round scene each day |

### Difficulty levels

| Level | Things in scene | Background brightness | Overlap |
|-------|-----------------|-----------------------|---------|
| **EASY** | 22 | 30% (dim, hero pops) | No |
| **MEDIUM** | 44 | 60% | No |
| **HARD** | 70 | 100% | No |
| **EXTREME** | 120 | 100% | Yes (Waldo and the bonus prop are always drawn last, never covered) |

### Year-round scenes

- **BEACH** — sky, sea, and sand: gulls, kites, sailboats, surfers, swimmers, sandcastles, crabs, starfish, beach balls, umbrellas, towels.
- **CITY** — skyline, sidewalk, and road: pigeons, taxis, buses, dogs, cats, fire hydrants, lamps, mailboxes, benches.
- **FAIR** — striped carnival tent and grass: balloons, booths, carts, ducks, bears, ponies.
- **SKI SLOPES** — snow peaks, chairlift, and slope: skiers, snowboarders, sledders, snowmen, cabins, huskies, pines.
- **GROCERY STORE** — hanging aisle signs and tiled floor: shoppers with carts, produce bins, boxes, wet floor signs, buckets, mice.
- **MOVIE THEATER** — poster wall and lobby: popcorn eaters, popcorn machine, arcade cabinets, velvet ropes, film reels, ticket booths.
- **MUSIC CONCERT** — stage, air, and crowd: singers, guitarists, drummers, keyboardists, speakers, crowd surfers, cheering fans, glowsticks.
- **SPORTS STADIUM** — stands and turf field: fans, players kicking and throwing, refs, mascots, goals, soccer balls, cones.
- **CAMPSITE** — night sky and forest clearing: bats, fireflies, tents, campfires, hikers, bears, deer, squirrels, lanterns, canoes.
- **HOLLYWOOD** — Hollywood sign hill, Walk of Fame, and boulevard: helicopters, limos, directors, photographers, clappers, palm trees, red carpets.

### Seasonal Holiday scene (`HOLIDAY`)

Selecting **`HOLIDAY`** automatically picks a festive scene based on your local calendar date:

| Window | Scene | Highlights |
|--------|-------|------------|
| **Oct 25 – Oct 31** | **HALLOWEEN** | Moonlit haunted houses, picket fence, trick-or-treaters, witches, ghosts, skeletons, jack-o'-lanterns, black cats, tombstones, cauldrons |
| **Dec 1 – Dec 26** | **CHRISTMAS** | Snowy night cottages, fairy lights, carolers, Santa, elves, reindeer, sleigh, decorated trees, snowmen, candy canes, gift boxes |
| **Dec 29 – Jan 2** | **NEW YEARS** | Midnight skyline with fireworks & countdown ball-drop tower, confetti plaza, partygoers toasting, champagne, sparklers, party balloons |

Outside those date windows (such as Dec 27–28 or Jan 3–Oct 24), both pages display `THIS SCENE IS NOT AVAILABLE / SELECT A DIFFERENT SCENE`.

### Daily random scene (`RANDOM` — default)

Selecting **`RANDOM`** picks one of the 10 year-round scenes for the day using the same daily seed. Both pages show the same scene, and a new choice is made at **3:00 AM** local time. Each 10-day cycle shows all 10 scenes once in a shuffled order, and the same scene never appears two days in a row. Holiday scenes are only shown when **`HOLIDAY`** is selected.

### Bonus Prop Hunt

Every scene includes **one unique hidden Bonus Prop** that never appears as a decoy and never overlaps Waldo. On **`hunt`**, the left panel previews the bonus prop and names it. On **`found`**, the bonus prop is highlighted with a **bright cyan (`#00FFFF`) box** surrounded by a 1 px **black outer border**, which stays visible on both light backgrounds (snow, sand) and dark night backgrounds. The matching `FOUND / <PROP>!` text in the left panel is also bright cyan. Waldo remains highlighted in green.

| Scene | Bonus Prop |
|-------|------------|
| **BEACH** | `GOLD SHELL` |
| **CITY** | `CAMERA` |
| **FAIR** | `VIP TICKET` |
| **SKI SLOPES** | `HOT COCOA` |
| **GROCERY STORE** | `BANANA` |
| **MOVIE THEATER** | `3D GLASSES` |
| **MUSIC CONCERT** | `GUITAR` |
| **SPORTS STADIUM** | `GOLD CUP` |
| **CAMPSITE** | `COMPASS` |
| **HOLLYWOOD** | `MEGAPHONE` |
| **HALLOWEEN** | `CANDY CORN` |
| **CHRISTMAS** | `GOLD BELL` |
| **NEW YEARS** | `CLOCK` |

## How it works

- **Pure Starlark pixel art:** no external API calls or PNG assets. Every sprite is drawn pixel-by-pixel from the `SPR` table.
- **Zone-aware placement:** every sprite belongs to a backdrop zone (`sky`, `sea`, `sand`, `sidewalk`, `road`, `stage`, `plaza`, etc.) so feet and bases always sit on matching ground.
- **Near-miss decoys:** Waldo always has all three traits (striped hat, round glasses, striped shirt). Decoys can have at most two of the three.
- **Daily 3:00 AM puzzle:** `get_seed(ctx)` derives a stable daily seed from `ctx.now`, rolling over at **3:00 AM** local time (properly stepping back across month and year boundaries before 3:00 AM). The app refreshes every 30 minutes (`refresh: 1800`) so panels pick up the rollover promptly.

## What's New in 2.1.0

- **Seasonal `HOLIDAY` scene:** Added a single `HOLIDAY` choice that automatically switches between **Halloween** (Oct 25–31), **Christmas** (Dec 1–26), and **New Year's** (Dec 29–Jan 2, with year-rollover support), showing a friendly off-season message outside those dates.
- **Bonus Prop Hunt:** Every one of the 13 scenes now hides a unique Bonus Prop alongside Waldo, previewed with a `FIND THE ...` callout in the left panel on `hunt` and highlighted in a bright cyan box with a black outer border on `found`.
- **Daily `RANDOM` scene (new default):** Added `RANDOM` at the top of the Scenes list as the default choice, selecting a different one of the 10 year-round scenes each day at 3:00 AM (excluding holiday scenes).
- **Daily 3:00 AM puzzle update:** Puzzles now stay steady all day and roll over at 3:00 AM local time instead of changing every minute, with `refresh` raised to `1800` seconds.

## Customizing (in `app.star`)

| To change | Edit |
|-----------|------|
| How many things per level | `COUNTS` near the top |
| How bright each level's background is | `BRIGHT` near the top |
| Add or remove a creature or object | the `SPR` table, then add its name to a zone in `THEME` |
| Change a scene's bonus prop | `BONUS_PROP` and its sprite in `SPR` |
| Which scenes things can appear in | the `names` lists inside `THEME` |
| Scene density (tight scenes get less) | `SCALE` near the top |
| A scene's people colors | its entry in `STYLES` |
| The character | `ACTIVE_CHARACTER` (see below) |

### Alternate character

A second character, **STRIPEY** (green and white stripes), is built into the code but not offered as a setting. To use it, change `ACTIVE_CHARACTER = "WALDO"` to `"STRIPEY"` near the top of `app.star`. The labels on the panel become WHERE / STRIPEY? and FOUND / STRIPEY!. You can also re-add a `character` dropdown to the manifest with choices `[WALDO, STRIPEY]`, since the code reads a `character` input if one exists.

## Notes

- **Name:** "Waldo" is a trademarked character. The manifest `id` and `name`, and the on-panel text, use the name. The character art itself is original pixel art (a striped shirt, beanie, and glasses). Check with the Glance team before publishing; STRIPEY is the fallback.
- **Performance:** the GDN guidance recommends 192 x 32 or smaller for best performance. At 384 wide, a page draws roughly 2,400 pixels on HARD and up to about 3,900 on EXTREME. If EXTREME is slow on your hardware, lower its count in `COUNTS`.
- **Input combinations:** 4 difficulties x 12 scenes = 48 combinations, with `refresh: 1800` (30 minutes).
- **Layout:** content stays inside x 10-373, leaving 10 px of padding at both outer edges of the panel. The left panel occupies x 10-77 and the scene runs from x 80 to 373.
