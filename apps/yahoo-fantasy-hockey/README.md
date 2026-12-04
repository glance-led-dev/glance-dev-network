# Yahoo Fantasy Hockey

**Created by Reyos** · Sports · 192x32 SCROLL · No account, no API key

Your Yahoo fantasy hockey league on a Glance panel. Type your **League ID** and
the panel shows **where you sit**, **how far back you are**, **which categories
your roster actually carries**, **who you have on the ice tonight** with their
clubs' crests, and **who is hurt** - behind a broadcast title card. Six pages,
one request per refresh, and nothing to sign in to.

![Yahoo Fantasy Hockey: all six pages](preview/preview.png)

> 💬 **Comments or suggestions?** Reach out to **Reyos** on Discord.

---

## Contents

- [At a glance](#at-a-glance)
- [Page 1: The title card](#page-1-the-title-card)
- [Page 2: Standings](#page-2-standings)
- [Page 3: Your team](#page-3-your-team)
- [Page 4: Roster rank](#page-4-roster-rank)
- [Page 5: Tonight](#page-5-tonight)
- [Page 6: Injuries](#page-6-injuries)
- [Roto and head-to-head](#roto-and-head-to-head)
- [Settings](#settings)
- [Finding your League ID](#finding-your-league-id)
- [Making your league public](#making-your-league-public)
- [When something is wrong](#when-something-is-wrong)
- [The crests](#the-crests)
- [How it works](#how-it-works)
- [Limitations](#limitations)
- [For developers](#for-developers)

---

## At a glance

| Page | What it shows |
|---|---|
| **1 · splash** | A **broadcast title card**. Makes no request at all, so it draws even when Yahoo is down. |
| **2 · standings** | **The top three**, with **your row tinted and flagged gold**. Outside the top three, the third row becomes yours. |
| **3 · team** | **Your rank** as one number you can read across the room, your name, your total, and **the gap** to the team above or below. |
| **4 · roster rank** | **One column per category your league actually scores**, read from the league's own settings. Green is a top third, red is a bottom third. |
| **5 · tonight** | **How many of your men are on the ice right now**, games left this week, and **the crest of every club you have in a scoring slot**. |
| **6 · injuries** | **Your hurt players** with their club crest and status. **Day-to-day sorts to the top**. |

---

## Page 1: The title card

![The splash: arena, wordmark, shield, puck and net](preview/page-splash.png)

A night arena - overhead light pods, a dark stand, a sweep of light across the
back wall - with the `yahoo!` wordmark, the NHL shield and metallic NHL
lettering across the left, **FANTASY LEAGUE** in a purple lower third beneath
them, and a three-quarter puck sitting on lit ice with the net behind it.

This page **makes no request at all**. If Yahoo is unreachable, or your league
is private, or you have not set an ID yet, the panel still has something to
show on this page.

---

## Page 2: Standings

![Standings: the top three, your row flagged gold](preview/page-standings.png)

Three rows is what 32 pixels holds under a header. The leader's rank is gold,
**your own row is tinted with a gold flag on the left edge**, and when you are
outside the top three **the third row becomes yours** - a table that never
shows you your own team is a table about other people.

Three 8-pixel rows of an 8-pixel font leave no leading at all, so the rows are
told apart by **tint** rather than by white space.

---

## Page 3: Your team

![Team: rank, name, record and the gap](preview/page-team.png)

Your rank is the hero, because it is the one number you want from across a
room. Beside it your team name, your total underneath, and then **the gap**.

**The gap carries the accent, not the total.** Nobody knows what 63.5 roto
points feels like; everybody knows what ten and a half points behind feels
like. Leaders get the gap to second in green (`+10.5 AHEAD`), everyone else
gets the gap to the leader in gold (`-10.5 BEHIND`). In a head-to-head league
the same slot shows **games back**, which is the number those leagues actually
quote. Two teams genuinely level at the top read `TIED AT TOP` rather than
`+0 GAMES UP`.

A **green chip** counts your players who are in a game this minute.

---

## Page 4: Roster rank

![Roster rank: one column per scoring category](preview/page-cats.png)

One column per category, **read from your league's own settings** rather than
assumed - a league that scores hits and penalty minutes gets hits and penalty
minutes, in its own order. Each column is the category, your rank in it, and a
track with a filled portion so the row reads as a **shape** before anyone
compares eight small numbers. Green is a top third, amber the middle, red a
bottom third.

Rate stats (GAA, SV%, SH%) are **left out entirely** - a roster-wide sum of
ratios is arithmetic nonsense.

---

## Page 5: Tonight

![Tonight: men on the ice and the clubs they play for](preview/page-tonight.png)

How many of your men are **on the ice right now**, how many games you have
**left this week**, and the **crest of every NHL club you have in a scoring
slot today**. One crest per club, however many of your men play for it - the
same logo twice reads as a rendering fault.

The feed gives live games **per club**, not per player, so the page says
`LINEUP` over the crests rather than implying it knows which of those clubs
are the ones currently playing.

---

## Page 6: Injuries

![Injuries: who is hurt and how badly](preview/page-injuries.png)

Your hurt players, each with their club's crest and a status chip: `DTD` in
amber, `OUT` and `IR` in red. **Day-to-day sorts above out-for-the-season**,
because the man who might play tonight is the one whose slot you still have a
decision to make about. The header counts the lot.

Nobody hurt, and the page says so in green.

---

## Roto and head-to-head

The panel reads your league's scoring type and changes what it counts. **Roto**
leagues get points and a points gap; **head-to-head** leagues get W-L-T and
games back. The band says which you are looking at.

![Roto above, head-to-head below](preview/leagues.png)

---

## Settings

| Setting | What it is |
|---|---|
| **League ID** | The number in your league's URL. The league has to be **viewable by the public**. Default: `121310`, a real public league, so the panel shows something true before you change it. |
| **Your team** | Part of your team's name, or its number. Leave it **empty** and the panel follows the league leader. A typo falls back to the leader rather than erroring - a panel with a typo in it should still show the league. |

---

## Finding your League ID

Open your league on Yahoo. The ID is the number in the address:

```
hockey.fantasysports.yahoo.com/hockey/121310
                                      ^^^^^^
```

That is the whole setting. There is no key to generate and no account to link.

## Making your league public

The panel can only read leagues their commissioner has made publicly viewable.
In your league: **League → Settings → Edit League Settings →** turn on
*Make league publicly viewable*. If you are not the commissioner, that is a
question for whoever is.

---

## When something is wrong

The panel never goes blank. Every failure has a card that says what to do
about it.

![The three failure cards](preview/states.png)

| What happened | What you see |
|---|---|
| No League ID set yet | `SET LEAGUE ID` |
| Yahoo answered **403** - the league is not public | `LEAGUE IS PRIVATE` |
| Yahoo answered **404** - no league with that ID | `NO SUCH LEAGUE` |
| Yahoo could not be reached at all | `YAHOO UNREACHABLE`, and it retries on the next refresh |

---

## The crests

All 32 clubs ship with the app, including the Utah Mammoth.

![All 32 crests at panel size and enlarged](preview/crests.png)

They are **rasterised for an LED matrix, not resized from thumbnails**. The
first set was built by downscaling small existing rasters again, to 12px, with
LANCZOS, and three things went wrong at once: there was no detail left in the
source to keep, every edge pixel became a new in-between colour (**a 12px
Toronto crest held 111 distinct colours**), and RGBA was resized without
premultiplying, so fully transparent pixels averaged their arbitrary RGB into
every edge. Toronto's navy came out as `(36, 98, 211)` instead of `(0, 26, 92)`
- washed out, measurably.

They are now built from 500px authentic art: crop to content, **premultiplied
box downsample**, snap every pixel to a palette taken from the full-size
source, then hard alpha. There is **no saturation filter anywhere** - the
colour returns because pixels land on real brand inks instead of on blends of
them. Audited: **0 of 32** carry a single partially-transparent pixel, and
colours per crest run **1-5** (mean 4.2).

**Four clubs wear the panel's own background.** Toronto, Tampa Bay, Washington
and Vancouver use a navy so close to the panel's `#070B16` that the standard
mark scored under 3.4 on mean contrast against it - **Tampa scored 1.62 and
simply vanished**. Rather than lighten their colours, which would stop them
being their colours, the app measures both of the league's own variants per
club and takes the dark-background one where it wins by more than 12%. That
switches five: Boston, Tampa Bay, Toronto, Vancouver and Washington. **Tampa
goes from 1.62 to 11.64.**

Two sizes ship, 18x15 and 15x11, because the panel only resamples nearest and
resizing at draw time would undo the work. Team marks belong to their owners.

---

## How it works

Everything comes from `pub-api.fantasysports.yahoo.com`, the host Yahoo's own
league pages call. It answers a plain GET with **no key, no cookie and no
header** for any league that is viewable by the public.

**One request per refresh serves all five data pages.** They share a URL and a
TTL just under the refresh, so pages two to six come from the render host's
cache. Measured: **1 uncached fetch for a cold six-page render, against a limit
of 8.** Refresh is 5 minutes.

This is deliberately **not** `fantasysports.yahooapis.com`. That one is the
developer API, it speaks OAuth 2.0, and nothing on a panel can hold a token it
has to refresh with a POST every hour - which is also why this app needs **no
proxy server** sitting in front of it.

---

## Limitations

- **Roster rank is not Yahoo's roto maths.** Yahoo counts what a player
  produced *while he was on your roster*; this counts what the men on your
  roster have produced all season, wherever they were. It answers "is my roster
  built for this category", which is a question a panel can serve, and the page
  is headed `ROSTER RANK` so it cannot be read as the league standings.
- **Crests come from the players, not the fantasy teams.** Yahoo's own team
  avatars live at per-league URLs, and the panel runtime cannot fetch an image
  at render time. The NHL crests ship with the app and are keyed off the club
  each of your players actually plays for, so they resolve in every league.
- **Two crests do not survive 18x15, and nothing fixes that.** Los Angeles is
  fine silver detail with no colour to anchor it, and its dark variant is no
  better; Washington's mark is a wide wordmark, so it reads as a horizontal
  streak whatever is done to it. Both are authentic, and both read as *a* crest
  in position - neither is readable as its team on its own.
- **The splash is a still frame.** Glance pages are single images - the renderer
  draws one per refresh and there is no timeline - so there is no entrance
  animation, no lights-up and no puck slide. Everything that would have been
  staged over two seconds is composed into the one frame instead.
- **Private leagues cannot be read at all**, by this app or any other
  unauthenticated reader. That is Yahoo's rule, not a gap here.

---

## For developers

- **Names are folded to ASCII.** The panel fonts have no u-umlaut, so Stutzle
  renders as `STUTZLE` rather than silently losing a letter. Verified by render
  against `STUTZLE`, `LAFRENIERE` and `SLAFKOVSKY`.
- **Every column measures its neighbour.** Nothing that sits next to
  variable-width data is parked at a hand-picked x. One `GUT = 8` constant, and
  each name clip is computed from where the thing beside it actually starts -
  a hardcoded column is right for the data in front of you and wrong one
  character later.
- **Stat ids come from the league.** `lg["stats"]` drives the category page,
  including which are scoring and which are negative. Ids 1, 2, 4, 8, 14, 19,
  23, 26, 27 and 32 were verified against a league's own standings column
  order; the rest follow Yahoo's published order, and an unknown id prints
  `#id` rather than guessing a label.
- **The splash art is drawn, not traced.** The wordmark, NHL lettering, shield
  and puck ship as four small PNG sprites because the panel's own primitives
  cannot hold that detail; the arena, ice, net, banner and ice spray are drawn
  in code.
