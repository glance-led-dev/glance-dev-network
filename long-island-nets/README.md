# Long Island Nets (Glance Developer Network App)

Displays **Long Island Nets** NBA G League live scores, latest final score, next upcoming tip-off, season W-L record, Eastern Conference standing, and Last-5 form on **Glance Scroll** (`192x32`).

## Pages

1. **`game` (Live / Next Up)** — Shows the live score, quarter, and game clock whenever the Long Island Nets are playing; between games, shows the next matchup, location, and local tip-off time.
2. **`last` (Last Final)** — Shows the most recent completed game score with a `WIN` / `LOSS` chip, final/OT indicator, and date.
3. **`season` (Record & Form)** — Shows the current W-L record, conference standing, and Last-5 game form tiles.

## Setup

No API key is required. Data is pulled from ESPN's public NBA G League endpoints (`nba-development`).

- **Tip-off time zone (`timezone`)**: Choose `US EASTERN` (default), `US CENTRAL`, `US MOUNTAIN`, or `US PACIFIC` to convert upcoming tip-off times into your local time (including US Daylight Saving Time).

## Preview & Publish on Your Glance Scroll

1. Launch Glance Dev Studio locally:
   ```bash
   gdn studio apps/long-island-nets
   ```
2. Validate before publishing:
   ```bash
   gdn check apps/long-island-nets
   gdn validate apps/long-island-nets
   ```
3. Publish to the Glance Developer Network so it appears in the Glance app catalog for your Glance Scroll:
   - Fork [`glance-led-dev/glance-dev-network`](https://github.com/glance-led-dev/glance-dev-network), copy `apps/long-island-nets/` into `apps/`, and run `gdn submit apps/long-island-nets` (or open a Pull Request on GitHub).
