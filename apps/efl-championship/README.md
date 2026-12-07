# EFL Championship

Live **EFL Championship** (English 2nd tier) scores, **GOAL!** celebration alerts, matchday scoreboard, recent results with goalscorers, color-coded standings, and a club spotlight card — with **true-to-life pixel crests for all 24 clubs** and **unlimited team customization**.

No API key or account setup is required. All data comes from public ESPN EFL Championship (`eng.2`) feeds.

## Pages

1. **`live`** — Active match scoreboard (clock, red cards, live scorers), automatic **GOAL!** celebration banner on fresh live goals, or your next upcoming fixture in your local time zone.
2. **`scores`** — Matchday board filtered to your selected clubs (or all 24 clubs when **Show all 24 teams** is on), rotating 4 matches per refresh with a `1/N (+M)` counter.
3. **`results`** — Latest final result with a `WIN` / `DRAW` / `LOSS` chip and goalscorers + minutes (`(P)` penalty, `(OG)` own goal).
4. **`table`** — Live 24-team standings with promotion (**1–2** green), playoff (**3–6** gold), and relegation (**22–24** red) zone colors. Pins your tracked clubs or rotates all 24 clubs in 4 slices (`1/4`–`4/4`) when **Show all 24 teams** is enabled.
5. **`club`** — Spotlight card with a `26×26` club crest, rank & zone pill, `W-D-L` record, points & GD, 5-match form, and next fixture.

## Settings

- **Tracked clubs (`teams`)**: Multi-select any number of the 24 EFL Championship clubs (no cap). Defaults to `WOL` (Wolverhampton Wanderers).
- **Show all 24 teams (`showall`)**: Toggle on to track every club across the matchday board and 4-slice league table.
- **Spotlight club (`spotlight`)**: Featured club on the `club` page and priority for `live`/`GOAL!` alerts. `AUTO` (default) follows the first club in your selection.
- **Goal celebration banner (`goalalert`)**:
  - `live` *(default)*: Shows the pixel-art `GOAL!` banner during live goals (suppressed during halftime).
  - `always`: Previews the `GOAL!` banner on the most recent scoring match for your tracked clubs.
  - `off`: Always uses the standard match scoreboard.
- **Time zone (`timezone`)**: 52 IANA time zones with automatic daylight saving time.

## Club Codes (2026–27)

| Code | Club | Code | Club | Code | Club |
| --- | --- | --- | --- | --- | --- |
| `BIR` | Birmingham City | `LCN` | Lincoln City | `SOU` | Southampton |
| `BLK` | Blackburn Rovers | `MID` | Middlesbrough | `STK` | Stoke City |
| `BOL` | Bolton Wanderers | `MIL` | Millwall | `SWA` | Swansea City |
| `BRC` | Bristol City | `NOR` | Norwich City | `WAT` | Watford |
| `BUR` | Burnley | `PNE` | Preston North End | `WBA` | West Bromwich Albion |
| `CAR` | Cardiff City | `POR` | Portsmouth | `WHU` | West Ham United |
| `CHA` | Charlton Athletic | `QPR` | Queens Park Rangers | `WOL` | Wolverhampton Wanderers |
| `DER` | Derby County | `SHU` | Sheffield United | `WXM` | Wrexham |
