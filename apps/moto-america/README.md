# MotoAmerica Standings

**Created by Reyos** · Sports · 192×32 SCROLL · No API key needed

The MotoAmerica championship on your Glance panel. Five championships to choose from — **Superbike, Supersport, Twins Cup, Mission King of the Baggers** and **Mission Super Hooligans** — and the panel walks **the top twelve, six at a time**, each rider with their racing number on a number board, their surname and their points. A splash page carries the series wordmark over a sunset sky. **Nothing needs updating when the season rolls over**: the app discovers each new round for itself.

![MotoAmerica Standings: the Superbike championship](preview/preview.png)

> 💬 **Comments or suggestions?** Reach out to **Reyos** on Discord.

---

## Contents

- [At a glance](#at-a-glance)
- [Page 1: The splash](#page-1-the-splash)
- [Page 2: Championship](#page-2-championship)
- [Page 3: The chase](#page-3-the-chase)
- [Reading the panel](#reading-the-panel)
- [Settings](#settings)
- [Why these three pages](#why-these-three-pages)
- [How it works](#how-it-works)
- [Screens for every situation](#screens-for-every-situation)
- [Limitations](#limitations)
- [For developers](#for-developers)

---

## At a glance

| Page | What it shows |
|---|---|
| **1 · splash** | The **series wordmark** over a sunset sky, with chequered flags, stars and red-and-white kerbing. A break page at the front of the rotation. |
| **2 · title** | The **championship leader through sixth**, in two columns of three. Leader in white, points right-aligned under a `PTS` label. |
| **3 · chase** | **Seventh through twelfth**, same grid — the riders a top-three table would hide. |

---

## Page 1: The splash

![The MotoAmerica wordmark over a sunset sky](preview/splash.png)

The only full-colour background in either moto app, and deliberately so: a splash exists to **interrupt** whatever played before it in the rotation.

- A sunset sky with a lit horizon, stars above it, and **chequered flags** at both ends.
- The **wordmark** in white over a red drop shadow.
- **Red-and-white kerbing** along the bottom, the way it is painted at the edge of a circuit.

Everything set over the sky is stroked, so contrast is restored around each glyph rather than relying on the sky being dark enough.

---

## Page 2: Championship

![The Superbike championship, leader through sixth](preview/title.png)

The championship table, **leader through sixth**, in two columns of three:

- **Rider:** a number board in the championship's colour, then the surname.
- **Points:** right-aligned under a `PTS` label, the leader in white and the rest a step quieter.
- **Header:** the class, the season, and **the round the table is current to** (`SUPERBIKE 2026 NJMP`).

---

## Page 3: The chase

![Seventh through twelfth](preview/chase.png)

Seventh through twelfth on the same grid. Twelve riders rather than six because a championship is a season-long fight through the whole field, and the gap between sixth and ninth is often the one actually in play.

---

## Reading the panel

### Number boards

![All five championships, each with its own board colour](preview/classes.png)

Number boards take the **championship's** colour rather than a team livery:

| Championship | Board |
|---|---|
| **Superbike** | 🔴 Red |
| **Supersport** | 🔵 Blue |
| **Twins Cup** | 🟢 Green |
| **Mission King of the Baggers** | 🟠 Orange |
| **Mission Super Hooligans** | 🟣 Purple |

That is a deliberate limitation, not a shortcut. MotoAmerica publishes no rider-to-manufacturer mapping in anything machine-readable — not the standings PDF, not the grid, not the race result's sponsor column (laid out by column, and its team names do not all name a make), and not either WordPress content type. Inventing liveries would look better and be wrong, so the boards say **which championship you are looking at** instead.

### The header

When the table is not from the current calendar year, the header says **FINAL**. A panel in spring 2027, before the season opens, reads `SUPERBIKE 2026 FINAL` rather than passing a year-old table off as live.

---

## Settings

| Setting | Options | What it does |
|---|---|---|
| **Class** | **Superbike** *(default)* | The premier championship |
| | **Supersport** | The middleweight championship |
| | **Twins Cup** | Twin-cylinder machines |
| | **Baggers** | Mission King of the Baggers |
| | **Super Hooligans** | Mission Super Hooligans |

Both table pages show the class you pick, and the number boards take its colour.

---

## Why these three pages

- **Standings are what MotoAmerica actually publishes well.** The points document parses exactly and is current within hours of a race finishing, so the championship is the thing this app can show honestly. (See [Limitations](#limitations) for why there is no race-results page.)
- **Twelve riders, not three.** A top three answers "who is winning" and nothing else. In a national championship the interesting fight is usually further down, so the two table pages cover the whole top twelve.
- **A splash, because the rotation needs one.** Two quiet tables in a row read as one long table. A full-colour page in front of them marks where this app begins, and gives the series its own identity on the glass.

---

## How it works

**Data:** MotoAmerica's public results system at **[`results.motoamerica.com`](https://results.motoamerica.com)** — not the main site. `motoamerica.com/standings/` redirects to a page that carries no data. The results site covers 2015 to date, every round, every class and every session, and needs no account.

**Refresh:** every **30 minutes**. A championship table only moves on a race Sunday, and the document behind it is fetched through a third-party text extractor, so there is no reason to ask for it often. The fetch itself caches for **6 hours**.

Documents sit at a predictable path:

```
https://results.motoamerica.com/results/{YYYY}/{ROUND}/{YY}_{N}_{ROUND}_{CLASS}_PTS_points.pdf
```

`N` is a season-wide event index that counts the **non-championship events first** — Daytona, the COTA tire test and the Talent Cup round at MotoGP take 1 to 3, so the opening championship round is 4.

### The round list discovers itself

`N` is simply the round's 1-based position in the results site's own round list — which is how this app finds it. Once a day it reads the selector page, slices out the `year` and `round` `<select>` blocks and takes the options in order. Verified against seven known filenames: `RDATL` is 4 and `NJMP` is 12.

That page is 1.1 MB of application HTML, which is why it is cached for a full day and why the code slices the two blocks out with `find()` rather than splitting the document. There is no lighter route — `/_server`, `/api/rounds` and `/rounds` all 404, and the text extractor returns no round list from the bare page.

The upshot is that **nothing needs updating when the season rolls over.** When MotoAmerica publishes 2027, the new rounds appear on their own. A baked-in round table survives only as an offline fallback for when the site cannot be reached at all.

Asking for a year the site does not have yet silently renders the newest one it does, so the year is read back from whichever option came back marked `selected` rather than assumed.

### The honest weak point

Everything MotoAmerica publishes is **PDF**. There is no CSV, JSON or XML sibling — every other extension 404s — and Starlark cannot read a PDF. So the document is fetched through **`r.jina.ai`**, a third-party text extractor, which turns a 225 KB PDF into about 4 KB of text in roughly a second.

That is a third party in the request path, and it is worth saying plainly: it has its own rate limits and availability, and if it goes down this app shows its no-data card. The 6-hour cache and the 30-minute refresh keep the traffic to a few requests a day per panel, but anyone forking this should know the dependency is there.

---

## Screens for every situation

The app never shows a blank or broken panel:

| Situation | What you see |
|---|---|
| The results site or the extractor can't be reached | `NO MOTOAMERICA DATA` · `RESULTS FEED UNAVAILABLE` |
| The points document won't parse | `NO MOTOAMERICA DATA` · `RESULTS FEED UNAVAILABLE` |
| Fewer than seven riders classified | `FULL FIELD SHOWN` · `ONLY SIX RIDERS CLASSIFIED` |
| Season finished, next one not published | The header says **FINAL** with the finished season's table |
| The round list can't be read | A baked-in round table takes over |

---

## Limitations

- **No race-results page.** The points PDF is laid out row by row, so extracted text arrives as `1 2 Josh Herrin 61 0 0 25 11 25` and parses exactly — position, number, a name of unknown word count, then the total. The *race result* PDF is laid out **column by column**, and extraction returns each column as one run: the position column comes back as `12345678910 11 12 13 14`, and the name column as `Bobby Fong JD Beach Mathew Scholtz Sean Dylan Kelly …` with nothing separating one rider from the next. Since MotoAmerica names run to three words, there is no way to split that without a rider dictionary — and a dictionary would silently mangle a wildcard entry. Rather than ship a page that is right most weekends and wrong the rest, this app shows standings only.
- **No team or manufacturer colours.** Nothing machine-readable maps a rider to a make. See [Number boards](#number-boards).
- **A third party in the request path.** `r.jina.ai` extracts the text from MotoAmerica's PDFs. If it is down or rate-limited, the app shows its no-data card.
- **Standings only move on race weekends.** Between rounds the panel shows the same table for days. That is the sport, not a fault, but it is worth knowing before putting it in a fast rotation.
- **Twelve riders.** The points document lists the full field; the panel shows the top twelve, which is two pages at this density.

---

## For developers

| | |
|---|---|
| **Size** | 192×32 (SCROLL) |
| **Pages** | `splash`, `title`, `chase` |
| **Refresh** | 1800 seconds |
| **Requests** | 2 per page (round list, then the points document), both cached |
| **Assets** | None. The sky, the flags, the kerbing and the wordmark are drawn in code. |

**App id** is `moto-america`; its sibling is [`moto-gp`](../moto-gp).

**Preview and check it locally:**

```powershell
gdn studio apps/moto-america
gdn render apps/moto-america --page 2 --input class=Supersport
gdn render apps/moto-america --page 3 --input "class=Super Hooligans"
gdn render apps/moto-america --page 2 --now 2027-03-01T12:00
gdn validate apps/moto-america
```

If the `gdn` executable is not on `PATH`, use `python -m gdn.cli` in its place.

`--now 2027-03-01T12:00` is the useful one: it is before the 2027 season opens, which is how the `FINAL` header was checked without waiting for spring.

---

## Related

[`apps/moto-gp`](../moto-gp) covers the MotoGP, Moto2 and Moto3 world championship and shares this app's layout grammar, so the two sit together in a rotation. They are separate apps because their data could hardly be less alike: MotoGP has a clean public JSON API with live timing, while MotoAmerica is PDFs behind a text extractor. Keeping them apart means an outage on one never blanks pages of the other.

---

**Created by Reyos** · Comments or suggestions? Reach out to **Reyos** on Discord.

Built for the [Glance Developer Network](https://github.com/glance-led-dev/glance-dev-network).
