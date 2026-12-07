# MotoGP Paddock

**Created by Reyos** · Sports · 192×32 SCROLL · No API key needed

MotoGP on your Glance panel, built around the one thing a fan outside Europe actually needs: **when the next session starts in your own time zone**. A 14:00 CET race start is 08:00 in New York, 05:00 in Los Angeles and 22:00 in Sydney. Four pages cover the weekend — a **class-coloured splash**, **the next session counted down**, **the rider championship**, and **the last race** — and the whole panel turns green and goes **live** the moment a session is on track. Covers **MotoGP, Moto2 and Moto3**.

![MotoGP Paddock: the next session, counted down in your own time zone](preview/preview.png)

> 💬 **Comments or suggestions?** Reach out to **Reyos** on Discord.

---

## Contents

- [At a glance](#at-a-glance)
- [Page 1: Splash](#page-1-splash)
- [Page 2: Next session](#page-2-next-session)
- [Page 3: Championship](#page-3-championship)
- [Page 4: Last race](#page-4-last-race)
- [Reading the panel](#reading-the-panel)
- [Settings](#settings)
- [Why these four pages](#why-these-four-pages)
- [How it works](#how-it-works)
- [Screens for every situation](#screens-for-every-situation)
- [Limitations](#limitations)
- [For developers](#for-developers)

---

## At a glance

| Page | What it shows |
|---|---|
| **1 · splash** | The **class**, in its own colour, on a page that needs no network at all — so a scroll running this next to its MotoAmerica sibling never leaves you guessing which app is on. |
| **2 · round** | The **next session**, its start time converted into **your** time zone and counted down. Chips carry the class and the session type (`RACE`, `SPRINT`, `Q1`, `FP1`). **While a session is running** the page turns green and shows `LAP 12/27`. |
| **3 · title** | The **rider championship**, top six in two columns. Leader in white, the points gap to the chasers in amber, each rider's constructor alongside. |
| **4 · result** | The **last race**: winner's race time, the gaps behind, and the fastest lap. Becomes **live timing** during a session weekend. |

---

## Page 1: Splash

![The break page, in the class's own colour](preview/splash.png)

A break page with no request behind it, and it exists for a practical reason: a scroll running this app next to its [MotoAmerica sibling](../moto-america) has to say which is which without being read. That one is flat navy with a stacked two-line wordmark, a colour bike sprite at the left and a chequered flag at the right. This one deliberately shares none of it — a class-coloured gradient, a single line of `19x28`, and a speed trail.

The wordmark carries **the class** rather than the brand, so a panel set to Moto2 reads `MOTO2`. Moto2 and Moto3 are MotoGP classes, so naming the class names the championship either way — and it saves a chip:

| Class | Ground | Trail |
|---|---|---|
| **MotoGP** | deep red | `#FF4D66` |
| **Moto2** | deep cyan | `#78DCFF` |
| **Moto3** | deep orange | `#FF8C00` |

The rider-on-bike sprite from page 2 is not reused here: it is drawn mostly in `#E4002B` and would sink into the MotoGP ground.

---

## Page 2: Next session

![The next session, with the start time in your own zone](preview/round.png)

A rider-on-bike mark on the left, then the start time at `16x20` filling the rest of the panel:

- **Header:** the day and the event (`SUN 29 NOV · VALENCIA`), with the **countdown** on the right in amber (`IN 3D`, `IN 2H 14M`).
- **Chips:** the class (`MOTOGP` red, `MOTO2` blue, `MOTO3` orange), then the session — `RACE` red, `SPRINT` orange, `Q1`/`Q2` amber, `FP1`/`PRAC` grey.
- **Hero:** the start time in your zone. When an event is still weeks out MotoGP has not published session times yet, so the hero drops to the race **date** and the countdown carries the rest: `1 FEB · IN 61D`.

### On track, live

When the scheduled start has passed and the calendar has not marked the session finished, the whole page changes: the rail turns green, an **`ON TRACK`** marker appears, and the hero reads **`LAP 12/27`** during a race. Practice and qualifying are timed rather than counted, so those simply read **`LIVE`**.

---

## Page 3: Championship

![The rider championship, top six in two columns](preview/title.png)

The rider standings, **top six** in two columns of three:

- **Rider:** a number board in the team's real colours, then the surname.
- **Points:** right-aligned under a `PTS` label, the leader in white and the rest a step quieter.
- **Gap:** the points behind the leader, in amber.

Six rather than three, because a championship top three hides exactly the riders someone is checking on.

---

## Page 4: Last race

![The last race: winner's time, the gaps behind, and the fastest lap](preview/result.png)

The most recent race classification:

- **Winner:** number board, surname and the **race time** (`40:12.3`).
- **Behind:** the gaps for second through sixth (`+1.004`), without a `+` sign where the column position already says what the number is.
- **Fastest lap:** in timing-screen violet in the header.

**During a session weekend this page becomes live timing** — the top six on track with their gap to the leader, colours straight from the timing feed.

---

## Reading the panel

### Number boards

Every rider is identified by a **racing number board** in their **team's real colours** — Ducati Lenovo's dark red, VR46's yellow with dark digits, Aprilia Racing's purple, LCR's near-white — the way a bike carries its number and the way the TV timing tower draws it.

Those values are not guessed from memory of a livery. They are read off MotoGP's own timing feed, which states a background and a text colour for every team. On the live page the colours come straight from the feed, so a brand-new team is right on its first weekend. On the standings and podium pages a small table maps the same values by the **stable token** in the team name (`GRESINI`, not `BK8 Gresini Racing`, because the sponsor prefix changes most seasons), falling back to the manufacturer's colour for a team nobody has mapped yet.

The board doubles as the identifier, which is the point: a surname clipped to fit its column (`GIANNANTON`) is still unambiguous, and that is what lets the name column stay narrow enough for the gap and points columns to show real numbers rather than rounded ones.

### Colours

| Colour | Meaning |
|---|---|
| 🟢 Green | A session is **on track** right now |
| 🔴 Red | `RACE`, and the MotoGP class chip |
| 🟠 Orange | `SPRINT`, and the Moto3 class chip |
| 🟡 Amber | Qualifying, countdowns and the points gap |
| 🔵 Blue | `WARMUP`, and the Moto2 class chip |
| 🟣 Violet | The fastest lap, as a timing screen draws it |
| Grey | Practice sessions and secondary facts |

---

## Settings

| Setting | Options | What it does |
|---|---|---|
| **Time zone** | **America/New_York** *(default)*, plus 20 more | Which zone session start times are converted into. This is the setting that decides whether the app is useful: MotoGP runs rounds in Thailand, Japan, Indonesia, Australia and Qatar as well as Europe. Covers the Americas, Europe, Africa, Asia, Australia and New Zealand. |
| **Class** | **MotoGP** *(default)* | The premier class |
| | **Moto2** | The intermediate class |
| | **Moto3** | The entry class |

Changing the class changes the session times, the standings and the results on every page.

---

## Why these four pages

- **Two moto apps, one scroll.** The splash is the cheapest page in the app and the only one that cannot fail, and it buys the thing a rotation of twenty apps most needs: an unmistakable answer to “which one is this?”. Carrying the class in the ground colour means it answers a second question for free.
- **The start time, in your zone.** MotoGP is a European championship with rounds across Asia, Australia and the Americas, and almost every published start time is CET. Converting it is the single most useful thing a panel can do for a fan who is not in Europe, so it gets the hero and the biggest font in the app.
- **The championship, not just the podium.** A season is a title fight. Page 3 shows six riders and the points gap, because "who is leading" is only half the question and "by how much" is the other half.
- **What happened last time.** A fan who missed the race wants the winner, the gaps and the fastest lap — the same three things a timing screen shows — and wants them without opening anything.
- **Live, when it matters.** On about twenty weekends a year the answer to all three questions is "right now", so the pages switch themselves over to live timing rather than showing a stale schedule.

---

## How it works

**Data:** [`api.motogp.pulselive.com`](https://api.motogp.pulselive.com), the public backend behind motogp.com. No account, no key, no auth header. The service advertises a limit of 1000 requests per minute.

**Refresh:** every **5 minutes**. Each feed keeps its own cache, so a refresh only re-fetches what has actually gone stale.

**Requests:** the worst-case page makes **six** of the eight a render is allowed. The splash makes none.

Everything is on `/motogp/v1/` except the championship table, which moved: v1's `results/standings` began answering `410 Gone` on 3 December 2026 with a pointer to `/motogp/v2/results/world-standings`, so that one call is made against v2. v2 renames the parameters (`season` and `category`, not `seasonUuid` and `categoryUuid`), requires a `type`, and nests the rows under `classification.rider`.

| Request | What it's for | Cached |
|---|---|---|
| `results/seasons` | The season list | 12 h |
| `results/categories` | Class UUID for that season | 12 h |
| `results/events` | The calendar | 3 h |
| `results/sessions` | Session times and status | 15 min |
| `v2/results/world-standings` | Rider standings | 15 min |
| `results/session/{id}/classification` | Race classification and fastest lap | 15 min |
| `timing-gateway/livetiming-lite` | Live timing, and every team's colour | 60 s |

**Time zones are computed on the panel, with no network call at all.** The usual answer in this repo is a lookup against `timeapi.io`, and that is what this app did first — but while it was being built that service returned a 502 on one of three attempts and took about seven seconds when it did answer. The local start time is the entire point of this app, so falling back to UTC a third of the time was not acceptable.

Instead the twenty-one zones in the dropdown carry their standard offset and a DST rule (US, EU, Australian or New Zealand), and the offset is worked out from the date. The rules were checked against the IANA time-zone database at two instants a day across the whole of 2026 and 2027 — **30,660 comparisons, no mismatches**. The offset is resolved for *the instant being displayed* rather than for right now, which matters because in December the app is already counting down to a session in March, on the other side of a clock change.

### Two things about this feed that shape the app

**`current: true` does not mean "the season with racing in it."** The flag flips to the new season the moment the old one ends, and the new season then contains nothing but preseason tests for weeks. The app keys off the calendar year instead, and falls back to the previous season for standings and results when the current one has not raced yet — so in January the championship page still shows last year's title fight rather than an empty table.

**A session is judged live from the schedule, not the timing feed.** The feed does carry a session status, but the code it uses is undocumented — the only value observable outside a race weekend is `F` for finished. Guessing wrong would put a green `LIVE` on a session that has not started. So the test is that the scheduled start has passed and the calendar has not marked the session finished; the timing feed is used only for the lap count, which nothing else carries.

---

## Screens for every situation

The app never shows a blank or broken panel:

| Situation | What you see |
|---|---|
| The MotoGP feed can't be reached | `NO MOTOGP DATA` · `CHECK THE PANEL CONNECTION` |
| Season finished, next calendar not out | `SEASON OVER` · `NEXT CALENDAR NOT PUBLISHED YET` |
| Calendar published without dates | `NO SCHEDULE` · `MOTOGP HAS NOT PUBLISHED DATES` |
| New season hasn't raced yet | `NO STANDINGS` · `SEASON HAS NOT STARTED` |
| Before the first race of a season | `NO RESULTS YET` · `FIRST RACE STILL TO COME` |
| A race's classification is missing | `NO RESULT` · `RACE CLASSIFICATION UNAVAILABLE` |
| An event is weeks out, no session times | The hero shows the race **date** instead of a clock |

---

## Limitations

- **Constructor and team standings are not shown.** This was a limit of the old feed and is now a choice: v2 serves `type=TEAM` and `type=CONSTRUCTOR` alongside the `type=RIDER` this app asks for. A fourth table does not earn a page next to the rider title fight, so each rider's constructor is shown on the championship page instead.
- **Snapshots, not a live stream.** The panel refreshes every 5 minutes and the live page caches for 60 seconds, so during a race the lap count is current to within about a minute rather than instant.
- **Undocumented feed.** `api.motogp.pulselive.com` is public but undocumented and carries no stability promise. It has already changed once: on 3 December 2026 `results/standings` started answering `410 Gone` and the championship page went dark on every panel until the app was pointed at v2.
- **Session status codes are unknown.** Only `F` (finished) is observable outside a race weekend, which is why live state is judged from the schedule rather than from the feed's own flag.
- **Twenty-one time zones, not every zone.** The dropdown covers the regions MotoGP races in and the places its fans are. A zone with an unusual DST rule that is not in the list is not offered rather than offered wrongly.
- **MotoAmerica is a separate app.** Requested alongside MotoGP, and it exists as [`apps/moto-america`](../moto-america). The two are separate because their data could hardly be less alike — MotoGP has a clean public JSON API with live timing, while MotoAmerica publishes PDFs that have to go through a third-party text extractor. Keeping them apart means an outage on one never blanks pages of the other.

---

## For developers

| | |
|---|---|
| **Size** | 192×32 (SCROLL) |
| **Pages** | `round`, `title`, `result` |
| **Refresh** | 300 seconds |
| **Requests** | Up to 6 per page, of the 8 a render allows |
| **Assets** | None. The bike and every glyph are drawn in code. |

**Fonts.** Names are set in `4x7` — full height, but a five-pixel advance where `5x7` costs six. That is the difference between `BEZZECCHI` and `BEZZECC`. Number-board digits and points drop to `4x5`; the hero start time is `16x20`.

**Preview and check it locally:**

```powershell
gdn studio apps/moto-gp
gdn render apps/moto-gp --page 1 --input category=Moto3
gdn render apps/moto-gp --page 2 --input timezone=Asia/Tokyo
gdn render apps/moto-gp --page 3 --input category=Moto2
gdn render apps/moto-gp --page 2 --now 2027-03-01T13:00
gdn validate apps/moto-gp
```

If the `gdn` executable is not on `PATH`, use `python -m gdn.cli` in its place.

`--now` is the useful one here: it replays a chosen instant, which is how the DST rules and the "counting down across a clock change" case were checked without waiting for March.

---

**Created by Reyos** · Comments or suggestions? Reach out to **Reyos** on Discord.

Built for the [Glance Developer Network](https://github.com/glance-led-dev/glance-dev-network).
