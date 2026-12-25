# PoE 2 Currency Exchange

A 128x32 Glance Scroll ticker for the current Path of Exile 2 league or
Standard. Glance Scroll cycles between two pages: Exalted per Divine, then
Chaos per Divine. Each page has pixel-art orb icons and its own seven-day line
graph.

## Settings

- **League:** `CURRENT` follows the active PoE 2 league automatically;
  `STANDARD` switches to the permanent league.

## Data and refresh

Exchange data comes from poe.ninja's PoE 2 Currency economy endpoint. The
current league name comes from the official Path of Exile 2 trade league list.
Rates refresh every five minutes and may be delayed or unavailable during
feed outages. Each graph is independently scaled to show the rate's movement
over the seven days returned by poe.ninja.
