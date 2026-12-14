# Setlist Ticker

Your artist's most recent concert setlist, from
[setlist.fm](https://www.setlist.fm): a header page with the artist,
venue, city and date, then the songs in order — numbered, with encore
songs marked `*`. Four songs per page, up to 20 songs; longer setlists
note how many more are on setlist.fm. Intro/tape tracks are skipped.

## Settings

- **Artist name** — exactly as listed on setlist.fm, e.g. `AC/DC` or
  `The Rolling Stones`. An exact name match wins; otherwise the top
  search result is used, so check the header page shows the artist you
  meant (tribute bands share names with the real thing).
- **setlist.fm API key** — required. The panel shows setup help until
  one is entered. To get a free key:
  1. Create a free account at <https://www.setlist.fm/signup>
     (or log in).
  2. Go to <https://www.setlist.fm/settings/api> and apply for an
     API key — it is free for non-commercial use.
  3. Paste the key into this app's settings. It is sent only to
     api.setlist.fm, as the `x-api-key` header.

## Refresh and limits

The app refreshes every 30 minutes and caches API responses, so one
panel makes at most ~96 setlist.fm calls a day — far under the free
tier (~1,440/day). A new setlist therefore appears within about half
an hour of being posted on setlist.fm. Future shows with no songs yet
are skipped in favor of the most recent show that actually happened.

Data comes from setlist.fm's community database; if a show is missing
or wrong there, it will be missing or wrong here. Corrections belong
on setlist.fm.
