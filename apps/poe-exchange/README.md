# PoE 2 Currency Exchange

A 192x32 Glance Scroll ticker for the current Path of Exile 2 league or
Standard. Glance Scroll cycles between three pages: Exalted per Divine, Chaos
per Divine, then the Divine Orb price of a Mirror of Kalandra. Each page pairs
its market label and league with a prominent rate, an original pixel-art orb,
and a filled seven-day trend chart with the absolute rate change.

## Settings

- **League:** `CURRENT` follows the active PoE 2 league automatically;
  `STANDARD` switches to the permanent league.

## Data and refresh

Exchange data comes from poe.ninja's PoE 2 Currency economy endpoint. The
current league name comes from the official Path of Exile 2 trade league list.
Rates refresh every five minutes and may be delayed or unavailable during
feed outages. Each graph is independently scaled to show the rate's movement
over the seven days returned by poe.ninja. Mirror prices may be unavailable in
leagues where poe.ninja does not list a Mirror rate.
