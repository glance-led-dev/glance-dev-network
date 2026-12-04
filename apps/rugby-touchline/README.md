# Rugby Touchline

Rugby Touchline is a GLANCE sports app by reyos86. It follows one of seven
competitions on a wide panel across four pages: which competition is loaded,
the match that matters right now, the top of the league table, and the rows
either side of that competition's play-off line. While a match is actually
being played the rail turns green and the panel carries the live score.

![Rugby Touchline preview](preview/preview.png)

## Preview

From the GLANCE Developer Network repository:

```powershell
pip install -e .
gdn studio apps/rugby-touchline
```

The browser-only preview is also available with:

```powershell
gdn preview apps/rugby-touchline
```

If the `gdn` executable is not on `PATH`, use `python -m gdn.cli` in its place.

## Configuration

No account and no API key. Two settings:

- **Competition** — Six Nations, Gallagher Prem, United Rugby Championship
  (default), French Top 14, Super Rugby Pacific, Major League Rugby or URBA
  Top 14. Changes every page.
- **Time zone** — which zone kickoffs and fixture dates are converted into.
  Defaults to `Europe/London`. See **Why the clock is the hero** below.

## Pages

| Page | Contents |
|------|----------|
| **splash** | A broadcast title card. `RUGBY` in sheared metal over `TOUCHLINE` on a raked accent banner, a tilted ball and the posts on a floodlit ground, and the competition on a badge in the corner. Makes no request and cannot fail. |
| **match** | Live first, then the next kickoff, then the last result. **Live:** the score at `10x16`, the clock green, the rail green. **Upcoming:** the local kickoff time filling the panel, with the date and a countdown under it. **Finished:** the score, and the try count underneath. The header carries the ground. |
| **table** | Top three. Position, a club plate in its own colour, the club name, then `P PD BP PTS`, and a count of the rows below. |
| **chase** | The three rows straddling the play-off line, with a hairline under the last qualifying place and that club's row in white. Where there are no play-offs, rows four to six. |

Panel size is **192×32** (Scroll). Refresh is **300 seconds** (5 minutes).

### Why `P PD BP PTS`

Four numeric columns fit beside a readable club name. Published rugby tables
carry fourteen, so the question is which four.

`P` and `PTS` pick themselves. For the other two the app follows what the
competitions' own rules say decides a season:

- **PD** — points difference is the **first tiebreak** in every one of these
  seven competitions, and it has decided Six Nations titles outright. It is
  also the only one of these columns a reader cannot reconstruct from the
  others. Set the panel to the Top 14 today and the top three read
  *identically* — played 10, four bonus points, 32 points each. PD is the
  whole difference between them.
- **BP** — bonus points are table furniture in rugby, and `PTS` without them
  is unreadable: you cannot tell a four-try win from a scrappy one, or see
  why a side with fewer wins is above one with more.

**Wins are the column that had to go**, and they are the right one to lose.
Draws are rare enough in rugby — across the Premiership, URC and Top 14
tables as this was written, 135 matches had produced four — that
`W ≈ (PTS − BP) ÷ 4` recovers them. Nothing recovers points difference.

### Why the splash is pre-rendered pixel art

The other three pages are drawn entirely from the bundled fonts and the
canvas primitives. The splash is not, and the reason is that **nothing in the
font set is condensed or italic**. A broadcast wordmark that is neither reads
as a spreadsheet heading, and no amount of colour fixes that.

So the three pieces of the lockup are rasterised ahead of time and shipped as
sprite art:

| Asset | Size | How |
|---|---|---|
| `ART_RUGBY` | 102×15 | Arial Black, sheared 12°, squeezed to 146px, tracked +5 |
| `ART_TOUCH` | 86×7 | Arial **Bold**, upright, letterspacing baked in |
| `ART_BALL` | 28×22 | 2:1 pointed spheroid, seamed, rotated 32° |

Each was built at 8× supersample and then thresholded, which is the only way
to get clean diagonals at a thirteen-pixel cap height — the `R`, the `G` and
the `Y` all fall apart if you rasterise them directly at final size.
`TOUCHLINE` uses Arial Bold rather than Black because at a five-pixel cap
height the heavier face closes up its own counters and `OUCH` becomes four
solid blocks.

The lettering carries a five-stop vertical gradient, white along the top edge
down to `#7183A1` at the baseline, inside a one-pixel `#070D18` keyline. The
keyline is not decoration: the lowest two stops are close enough to the sky
behind them that the `R`'s leg and the `Y`'s stem lose their silhouette
without it.

`RUGBY` is tracked five pixels apart rather than set solid. Arial Black at a
thirteen-pixel cap height closes its own gaps: at the default fit the `U` and
the `G` shared a single column of sky, and `RUGBY` read as one extruded
lump.

### Why the banner is darker than the badge

White lettering on a band darker than the accent, not accent-coloured
lettering on a bright one. Two reasons, and both only show up at native
size:

- **Legibility.** `TOUCHLINE` has a five-pixel cap height and one-pixel
  stems. On an LED panel a bright field blooms into strokes that thin, and
  dark-on-bright closes the counters of `O`, `U` and `C` completely. White
  on dark is the only polarity that survives.
- **Hierarchy.** With the band at full accent brightness, its total lit
  luminance came within 3% of the wordmark's across a *larger* area, so the
  eye landed on a coloured bar rather than on `RUGBY`. Darkening the band by
  24% puts the Six Nations gold at `#A47F2D` — which is the reference
  artwork's own banner value to within a shade — and restores the headline.

The badge keeps the full accent, so the two are never the same colour and
the brighter, smaller element is the one carrying the competition.

`TOUCHLINE` is 38% of `RUGBY`'s height — five cap rows against thirteen.
They are not two words of equal weight — one is the sport and one is the
programme — and a secondary line set anywhere near the primary reads as a
second headline.

### Why the ball is not the reference artwork's ball

The reference draws the ball from a bezier outline 96 long by 65 wide. That
is 1.5:1, and a 1.5:1 ellipse turned 32° has a near-square bounding box — fit
it to the panel and it loses both tips and reads as a potato. A rugby ball is
closer to 2:1 and its ends are **points**, which is the whole of what
separates it from an egg at this size.

So the ball is generated rather than traced: a spheroid whose half-width
follows `(1 − u²)` rather than `√(1 − u²)`, which takes the ends to a point
instead of rounding them. Body, seams and stripe are three separate masks,
each supersampled, rotated and resampled on its own and then composed.
Painting them into one indexed map and scaling that is what broke the seams
into dashes — a one-pixel line is exactly what nearest-neighbour cannot carry
through a fractional scale.

Two seams and one accent stripe, where the reference has three curves. At
twenty-eight pixels three full-length lines read as a striped leaf, and one
leaves the body empty.

### Why each competition is three colours, not one

![The splash in all seven competitions](preview/leagues.png)


A badge that only changes hue is the same page seven times. Each competition
carries an **accent**, a **light accent** and a **badge**, and they are
deliberately not always the same:

| Competition | Banner | Badge | Second sweep | Post pads |
|---|---|---|---|---|
| Six Nations | metallic gold | gold | silver | gold |
| Gallagher Prem | crimson | crimson | silver | crimson |
| URC | electric blue | electric blue | silver | blue |
| French Top 14 | gold | **black** | silver | gold |
| Super Rugby | electric teal | teal | silver | teal |
| MLR | red | **navy** | **blue** | red |
| URBA | sky blue | **white** | pale blue | sky blue |

The Six Nations and the Top 14 are both gold, so without a separate badge
colour they would be the same artwork twice. The Top 14 taking a black badge
against its gold banner is what tells them apart at a glance, and it is the
pairing the design calls for. MLR gets a navy badge and a blue second sweep
so that red, white and blue are all actually present, and URBA a white badge
against sky blue for the same reason.

The post protectors take the accent darkened 30% rather than the reference's
fixed red, which was an orphan colour on the teal and blue panels.

These accents follow the app's own broadcast identity rather than each
union's brand sheet — the Top 14 is gold here where its badge is red, and MLR
leads on red where its badge leads on blue. The accent is shared with the
other three pages' header chips, so a panel keeps one colour throughout
rather than changing identity between the splash and the table.

### Why the chase page follows the competition

Fourth place means something different in each of these. The Premiership
takes four into the play-offs, the Top 14 and Super Rugby six, the URC eight
of sixteen, and the Six Nations has no play-offs at all. A fixed "rows 4–6"
page would have been the live question in the Prem, a mid-table curiosity in
the URC, and meaningless in the Six Nations.

So the page is built around each competition's own cutoff: it shows the row
on the line, the one above and the one below, draws a hairline under the last
qualifying place, and titles itself `TOP 8 LINE`. The Six Nations, having no
line, simply gets the bottom half of its six-team table.

### Why the clock is the hero

On an upcoming match the local kickoff time fills the panel and the date
drops to the line beneath it, next to a countdown.

Rugby runs at hours that are hostile to half its audience — a Saturday
afternoon in Dublin is Sunday before dawn in Auckland, and Super Rugby kicks
off while Europe is asleep. "What time is this, *here*" is both the thing
rugby fans ask of an app most often and the thing they complain loudest about
not getting — reviewers of the official Six Nations app complain about
exactly this, that its kickoffs are shown in a zone that is not theirs. Offsets are computed on the
panel with no network call, for *the instant being displayed* rather than for
right now, so a February kickoff shown in December is still right across the
clock change.

### Why there is no form guide

An earlier draft drew each side's last five results as coloured blocks. It
was removed because it was not true. ESPN's `records[0].summary` is an
all-competitions snapshot taken *now* rather than the run into this match,
and it does not reconcile with the table beside it — Leinster come back
`WWWWL` while the standings have them won three, lost two of five. No
published rugby table carries a form column either; it is a football
convention the sport did not adopt. The countdown took the row instead.

## Data source

Everything comes from ESPN's public rugby feed. No account, no key, no auth
header. The worst-case page makes **seven** of the eight requests a render is
allowed and pulls **208 KB** of the 1 MiB it is allowed.

| What | Endpoint | Cache |
|------|----------|-------|
| Club list, colours and abbreviations | `site…/rugby/{league}/teams` | 24 h |
| Current round | `site…/rugby/{league}/scoreboard` | 2 min |
| One calendar month of fixtures and results | `site…/rugby/{league}/scoreboard?dates=YYYYMM` | 15 min |
| League table | `core…/leagues/{league}/seasons/{year}/types/1/groups/1/standings/0` | 15 min |
| Season start and end dates | `core…/leagues/{league}/seasons/{year}/types/1` | 24 h |

### Five things about this feed that shape the app

**The table gives the club only as a `$ref`.** A standings row carries its
stats inline but its team as a URL, and following sixteen of those is sixteen
requests for a page allowed eight. The club id is in the URL, so the app
parses it out and joins against the inline `/teams` list — two requests for
the whole table instead of seventeen.

**ESPN's club abbreviations are not usable as printed.** The plate is the
identifier on every page here, and in the Top 14 ESPN returns **`STA` for
three different clubs** — La Rochelle, Stade Français and Stade Toulousain —
so the plate named the wrong team two times in three. The rest of that league
is no better (`RC`, `SEC`, `UNI`, `USA`), Super Rugby gives Australian state
codes rather than clubs (`ACT` for the Brumbies, `NSW` for the Waratahs), and
Major League Rugby repeats `RUG`. A small table keyed on ESPN's own team ids
corrects those, and also four club names ESPN never picked up: premrugby.com
prints Bristol Bears and Newcastle Red Bulls where ESPN still has Bristol
Rugby and Newcastle Falcons, and unitedrugby.com prints Cardiff Rugby and
Benetton where ESPN has Cardiff Blues and Benetton Treviso. Any collision nobody has
looked at falls back to the first four letters of the club's own name, which
is what pulls URBA's three `CLU` clubs apart into `CASI`, `CUBA` and `CLUB`.

**A failed request is not an empty table.** The two are kept apart
deliberately. An empty table is a real answer — Major League Rugby has not
had one since 2024 — and it sends the page to the results fallback. A failed
request is not an answer at all, and treating it as one would put
`NO TABLE PUBLISHED` over the United Rugby Championship because ESPN returned
a single 500. The feed being down gets its own card, which says so.

**`current` is not the season with rugby in it.** ESPN labels a straddling
season by the year it ends, so in December the live Premiership table is 2027
while 2026 is the completed one. But the Six Nations and Super Rugby do not
start until February, and their 2027 rows already exist with every column at
zero. So the test is whether anyone has played yet, and whether the table is
still live is then asked of the feed — `seasons/{year}/types/1` states the
end date in 500 bytes — rather than guessed. Guessing is what the first
version did, and it would have captioned a finished Premiership table as the
live one for the three months between June and September.

**A season board carries placeholders as well as matches.** Twelve of Major
League Rugby's fifty-four 2026 entries have no date, no state and no
competitors at all, and nine more sit at `STATUS_TBD` on dates in March that
have long since passed. Both would draw as a blank row, so neither counts as
an event, and "still to come" is judged on the clock rather than on the
status.

### Competitions with no table

ESPN stopped publishing Major League Rugby's standings after 2024 and has
never published URBA's. Dropping those two would have cost the app its only
American rugby; drawing an empty grid would have been worse than useless. So
when the standings come back empty the table pages become **recent results**
and **upcoming fixtures**, and out of season — when nothing is scheduled
anywhere — the second page shows results four to six rather than an empty
page.

Finding those results is the awkward part. The undated scoreboard carries
only the current round, which is the right answer in May and two stale June
fixtures in December, and December is exactly when a competition with no
table has nothing else to show. The scoreboard will not take a date range
(`20260601-20261231` answers 400), and a bare year is **capped at 100
events**: URBA played 214 matches in 2026, so `dates=2026` returned March to
June and presented it as the latest news, while `limit=500` returns all 214
and pulls 1.6 MB through a 1 MiB budget. So the app seeds from the undated
scoreboard — the cheapest call there is, and always pointing at the right
part of the calendar — and reads one or two calendar months either side of
that date.

Neither of those two competitions publishes club colours, so both plates in a
row came out the same neutral slate and the row read as two identical grey
boxes. The home side's plate is filled and the away side's outlined, which
separates them and says which ground it was played on — something the row did
not carry at all before.

The fallback is not keyed to those two competitions by name. It triggers on
an empty table, so if ESPN drops another competition's standings next season
the app keeps working there too.

### What is not here

- **Where to watch.** The most-wanted thing after scores, times and the
  table, and the hardest: rugby rights are split across more platforms than
  ever. ESPN's rugby events return `broadcasts: []` and `geoBroadcasts: []`,
  so there is nothing to show.
- **The referee.** Rugby fans care about this more than most sports' fans do.
  ESPN's rugby events return `officials: null`.
- **Squads, team news and injuries.** Thursday team announcements are a
  fixture of the rugby week, but the feed carries no lineup for these
  competitions and a 192×32 panel has no room for fifteen names.
- **A form guide.** Deliberate; see **Why there is no form guide** above.
- **Draws and losses as their own columns.** Deliberate; see
  **Why `P PD BP PTS`** above.
- **Knockout brackets.** The standings endpoint used here is the regular
  season (`types/1`). A final is still shown as a match, but a semi-final
  draw is not drawn as a bracket.
