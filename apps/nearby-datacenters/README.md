# Nearby Data Centers

US data-center projects under development near a zip code, laid out for a GLANCE V2 Medium 64×32 panel.

Pages: `count`, `stages`, `power`, `near1`, `near2`, `near3`, `credits`

## Setting it up

1. Set **Zip code** (default `32809`).
2. Set **Radius** to 10, 25, 50, 100, 250, or 500 miles (default 50).

No API key is required.

## What it shows

- A count of projects whose stored coordinates fall within the radius
- A breakdown by development stage
- Total known planned MW (projects with no MW figure are omitted from the sum)
- The nearest three projects: name, town, and distance
- Source credits, including Data Center Census (CC BY 4.0)

"Under development" means proposed, planned, approved or permitted, under construction, or an expansion of an operating site. Operating-only, cancelled, denied, paused, and suspended projects are excluded.

## Data

Project list as of 2026-12-31, 1,245 US rows, compiled from:

- FracTracker Alliance, Open U.S. Data Centers Tracker
- Data Center Census, https://datacentercensus.com/data (CC BY 4.0)
- Kadoa US Datacenter Tracker, https://www.kadoa.com/datacenter

Coverage is incomplete. About 43% of rows use approximate or centroid coordinates, so a distance can be off by a few miles. Planned MW is known for 499 of 1,245 rows, so MW totals undercount.

Zip centroids come from Zippopotam.us when the panel can reach the network, otherwise from the Census 2024 ZCTA Gazetteer internal points embedded in the app.

## Settings

| setting | what it is |
|---|---|
| **Zip code** | A US zip code. |
| **Radius** | Search radius in miles. |
