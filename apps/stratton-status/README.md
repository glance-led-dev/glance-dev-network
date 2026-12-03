# Stratton Mountain

A Glance app for lift and trail status at Stratton Mountain. The folder and app id stay `stratton-status`.

On the panel the identity is **STRATTON MOUNTAIN** when it fits the scroll safe zone, or **STRATTON MTN** when the page label and right-hand flags need the extra room.

## Pages

- **Lifts** — open / hold / closed counts, then lift names in status colors (hold, then open, then closed). Names page every 5 minutes when more than 8 are listed. When nothing is open (typical after hours or off-season), the hero is a readable **0/14** and the header carries an amber **MTN CLOSED** flag, rather than a dim nearly-black "0".
- **Trails** — open / total (**0/123** in the same readable ink when the mountain is closed), then open counts by difficulty (easy, blue, black, extreme, park). In `OPEN` mode the page also lists open trail names, colored by difficulty, paging through the roster the same way lifts do (the GDN panel draws still frames and cannot animate a marquee).

## Inputs

- **Data source (`mode`)** — `LIVE` (default) reads Stratton Mountain's public snow report. `DEMO` shows labelled sample data so you can preview a mixed open/hold/closed day. If LIVE is selected and the feed cannot be reached, the app draws a no-data fallback instead of silent sample data.
- **Show (`show`)** — `ALL` (default) lists every lift and every difficulty row. `OPEN` lists only open lift names, and pages through open trail names (colored by difficulty) on the trails page. When nothing is open, the panel shows a calm `NO LIFTS OPEN` / `NO TRAILS OPEN` screen rather than an empty list. ALL is the default because the mountain is often closed at night; OPEN is the "what's running" view.

## Data

Live mode fetches the public Stratton Mountain snow report, the same unauthenticated feed `cborch/resort-service` uses for resort ID 1:

`https://snowreporting.herokuapp.com/feed?resortId=1`

No API key is required. Lift status IDs: 0 open, 1 closed, 2 hold. Trail status IDs: 0 open, 6 closed. All trail rows in the feed are counted, including glades, uphill routes, and connectors.

`resort-service` also exposes `/resort/1/lifts`, `/resort/1/trails`, and `/resort/1/terrain`, but those are private (local or credentialed) and are not used here.

## Preview

```bash
gdn preview apps/stratton-status
gdn validate apps/stratton-status
gdn render apps/stratton-status --page 1 --out lifts.png
gdn render apps/stratton-status --page 2 --out trails.png
gdn render apps/stratton-status --page 1 --input mode=DEMO --out lifts-demo.png
gdn render apps/stratton-status --page 1 --input mode=DEMO --input show=OPEN --out lifts-demo-open.png
```
