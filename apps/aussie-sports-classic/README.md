# Aussie Sports (Classic)

The 64x32 build of [Aussie Sports](../aussie-sports/), for classic panels.

AFL, NRL and cricket on one 64x32 panel, with Super Rugby as an option. Each
refresh (5 minutes) follows one of the sports you picked, across three pages:

| Page | Shows |
|------|-------|
| **scores** | The live score, otherwise a result from the last day or so, otherwise the next match with the kickoff in your time zone and a countdown (the season opener in the off-season). |
| **fixtures** | The next two matches, with times in your zone. Cricket rows are tagged TEST / ODI / T20I / BBL, and the next Australia Test, ODI or T20I always keeps a row even when daily Big Bash games would otherwise fill the list. |
| **news** | The latest ABC Grandstand headline for that sport, rotating through the top three. |

Cricket follows Australia's men's and women's internationals, the Big Bash,
and Australian domestic matches (Sheffield Shield, One-Day Cup, WNCL). When a minor
match is live but a bigger one starts within 12 hours, the bigger one wins.

## Settings

- **Sports**: AFL, NRL, Cricket, Super Rugby (default: the first three).
- **Time zone**: any Australian capital, or a US zone (Eastern, Central, Mountain, Arizona, Pacific, Alaska, Hawaii) to see when matches start where you are. Daylight saving is handled for both countries. Defaults to US Eastern (America/New_York).

No account or API key. Scores come from ESPN's public feed and news from the
ABC Grandstand Sport RSS feed.

## Preview

```bash
gdn studio apps/aussie-sports-classic
```

The hidden `_demo` input previews screens the calendar isn't showing today:
`afl-live`, `afl-ft`, `nrl-next`, `cricket-live`, `cricket-result`.
