# Aircraft Flight Log

A continuous 8-page Glance Scroll flight log (`1,536×32` total ribbon) for any aircraft tail number:

- **Page 1 (`header`)**: Tail number in gold split-flap lettering, total recent flights, aircraft type, total distance, top-down aircraft sprite, and scroll chevrons.
- **Pages 2–8 (`leg1`–`leg7`)**: Taxiway sign (`#1`–`#7`), departure date, origin/destination airport codes, flight distance and duration, `LIVE` indicator when airborne, and a zoomed US state outline map with a curved route arc.

## Getting a FlightAware AeroAPI Key

1. Sign in or create a free account at [flightaware.com/aeroapi](https://www.flightaware.com/aeroapi/).
2. Create a **Personal** tier API key (includes $5/month free usage credit).
3. Paste the key into the **FlightAware AeroAPI key** field in the Glance app. Glance stores `api-key` inputs encrypted on its server.
4. Leave the key blank to preview the app in **DEMO** mode.

## Notes

- Refresh is set to 6 hours (`21600s`) so a single aircraft stays well within FlightAware's $5/month free Personal credit (~$0.60/month).
- FlightAware's Personal tier returns up to the last 14 days of flight history.
