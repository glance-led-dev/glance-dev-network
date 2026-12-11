# Stratton Mountain

A Glance app for lift and trail status at Stratton Mountain. The folder and app id stay `stratton-status`.

On the panel the identity is **STRATTON MOUNTAIN** when it fits the scroll safe zone, or **STRATTON MTN** when the page label and right-hand flags need the extra room.

## Pages

- **Lifts** — open / hold / closed counts, then lift names in status colors (hold, then open, then closed). Names step every 2 minutes when more than 8 are listed (GDN Frames pattern: `ctx.now.unix // 120`, matching `refresh: 120`). When nothing is open (typical after hours), the hero is a readable **0/14** and the header carries an amber **MTN CLOSED** flag.
- **Trails** — in `ALL` mode, open / total plus open counts by difficulty (easy, blue, black, extreme, park). Open trail names are listed on the extra pages (`trails2`, `trails3`). In `OPEN` mode all three trail pages list open names, 12 per page (3 columns × 4 rows of `4x5`), 36 per panel rotation, then the frame advances every 2 minutes, in step with `refresh: 120`. A full pass through every open trail then takes 2 minutes at 12 open, 4 minutes at 50, and 8 minutes at 110. `ALL` mode uses only `trails2` and `trails3` for names (24 per rotation), so the same counts take 2, 6, and 10 minutes. The GDN panel draws still frames and cannot animate a marquee. The SDK cannot skip a declared page, so a page that would only repeat names already shown this rotation falls back to the difficulty counts or a lifts/trails open roster rather than going blank or duplicating the list. When nothing is open, the first trail page is a calm **NO TRAILS OPEN** screen.

## Inputs

- **Data source (`mode`)** — `LIVE` (default) reads Stratton Mountain's public snow report. `DEMO` shows labelled sample data so you can preview a mixed open/hold/closed day. If LIVE is selected and the feed cannot be reached, the app draws a no-data fallback instead of silent sample data.
- **Show (`show`)** — `ALL` (default) lists every lift and every difficulty row. `OPEN` lists only open lift names, and pages through open trail names (colored by difficulty) on the trails page. When nothing is open, the panel shows a calm `NO LIFTS OPEN` / `NO TRAILS OPEN` screen rather than an empty list. ALL is the default because the mountain is often closed at night; OPEN is the "what's running" view.

## Data

Live mode fetches the public Stratton Mountain snow report, the same unauthenticated feed `cborch/resort-service` uses for resort ID 1:

`https://snowreporting.herokuapp.com/feed?resortId=1`

No API key is required. Lift status IDs: 0 open, 1 closed, 2 hold. Trail status IDs: 0 open, 6 closed. All trail rows in the feed are counted, including glades, uphill routes, and connectors. The panel refreshes every 120 seconds, and name frames step on that same 120-second interval so no chunk is skipped; `http.get` keeps a 180-second ttl to match the feed's own `max-age`.

`resort-service` also exposes `/resort/1/lifts`, `/resort/1/trails`, and `/resort/1/terrain`, but those are private (local or credentialed) and are not used here.

## Preview

```bash
gdn preview apps/stratton-status
gdn validate apps/stratton-status
gdn render apps/stratton-status --page 1 --out lifts.png
gdn render apps/stratton-status --page 2 --out trails.png
gdn render apps/stratton-status --page 3 --out trails2.png
gdn render apps/stratton-status --page 4 --out trails3.png
gdn render apps/stratton-status --page 1 --input mode=DEMO --out lifts-demo.png
gdn render apps/stratton-status --page 1 --input mode=DEMO --input show=OPEN --out lifts-demo-open.png
```
