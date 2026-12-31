# Strava Running Log

A continuous 8-page Glance Scroll running showcase (`1,536×32` total ribbon) pairing two color-coded sections:

- **Page 1 (`splash`)**: Runner title, color-coded visual legend (cyan calendar = 4 Recent Runs, orange crown = Top 3 Ranked Runs + time window cue), and Strava chevron art.
- **Pages 2–5 (`recent1`–`recent4`)**: Cyan calendar date tile, hero distance, 2px cyan rail, moving time + pace, `NEW` badge on the latest run, and a privacy-trimmed GPS route map.
- **Pages 6–8 (`top1`–`top3`)**: Gold `#1` (+ crown), silver `#2`, and bronze `#3` podium cards ranked by your choice of **Distance**, **Fastest Pace**, **Duration**, or **Elevation** over your selected time window (**Last Week**, **Last Month**, **3 Months**, **6 Months**, or **Last Year**), with rank-colored GPS route maps.

## Privacy

The first and last ~350 meters (~0.22 mi) of every GPS polyline are automatically trimmed before rendering so home start/finish addresses are never exposed on a wall display.

## Getting a Strava Access Token

1. Create a free API application at [strava.com/settings/api](https://www.strava.com/settings/api).
2. Authorize your account with `read,activity:read_all` scope and copy your **Access Token** (Bearer token).
3. Paste it into the **Strava access token** field in the Glance app (stored encrypted).
4. Leave the token blank to preview the app in **DEMO** mode.

> **Note on Strava token expiration:** Strava access tokens expire every 6 hours and refreshing them requires `HTTP POST /oauth/token`, whereas GDN Starlark currently supports `http.get`. If a token expires, the app displays `TOKEN EXPIRED / REFRESH API KEY` until updated.
