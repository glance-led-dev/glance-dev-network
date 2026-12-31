# PWS Dashboard

Live readings from your own Weather Underground personal weather station, with
National Weather Service alerts for the same point on the map.

![PWS Dashboard preview](preview/preview.png)

The preview uses example readings. The 192×32 SCROLL app by reyos86 draws a mountain skyline that changes with local conditions. Everything on the board comes from your
station and your key — no shared feed, no third-party scrape.

## Requirements

A **Weather Underground PWS contributor key**, free from
[wunderground.com/member/api-keys](https://www.wunderground.com/member/api-keys).
You have to be contributing data from a station to get one. Without a key the
board shows `NO DATA / ADD WU API KEY` rather than sample numbers — this app
has no demo mode by design, because a weather board showing invented weather
is worse than one that says it has nothing.

## Settings

| Setting | What it does |
|---|---|
| **Weather Underground API key** | Required. See above. |
| **Station ID** | Your PWS ID, e.g. `KTXDALLAS123`. It's on your WU station page. |
| **Station name** | The header label. Uppercase suits the bitmap fonts. The name fits the space left by the condition and observation time. |
| **Units** | `e` for imperial (°F, inHg, mph), `m` for metric (°C, mb, km/h). |

## Station page

The top band shows the station name, sky condition and local observation time.
The time comes from the station when available, with panel time as a fallback.
It is the observation time, not a continuously updated clock.

The middle band pairs a mountain skyline with air temperature, a comfort
reading and wind direction and speed. The sky can show sun, clouds, moon,
fog, lightning, rain or snow. A missing sky report shows `SKY N/A`.
The skyline switches to daylight at the station's sunrise and to night at
sunset, on the first scheduled refresh after each change. Clear and partly
cloudy nights show the moon. Overcast skies and precipitation keep their
weather artwork over a darker landscape. The board checks the current time
against local sunrise and sunset even if the last reading is older.
If those times are missing, it uses Open-Meteo's daylight flag, then The
Weather Company's day/night flag. Only if both are missing does it estimate
night as 6 PM to 6 AM by the station clock (panel time as a last resort).

When the station reports precipitation, its measurement takes priority over
the sky feeds. The board draws snow at or below 34°F or 1°C and rain otherwise.

The comfort label switches to `HEAT INDEX` or `WIND CHILL` when the corresponding
reading differs from the air temperature by more than half a degree in the
selected units. Otherwise it reads `FEELS LIKE`.

The bottom strip shows humidity, dew point and pressure. Arrows on the
temperature, humidity and pressure readings indicate changes over roughly an
hour. A reported pressure trend takes priority. Flat or unavailable trends
have no arrow.

## Alerts page

The banner shows the highest-priority NWS alert and the strip carries the
total count and a second title when available. Warnings precede advisories,
then watches and other notices. Winter hazards use blue banners.
A successful empty response displays a green check and `ALL CLEAR`.
If the station or alert service is unavailable, the page displays an error.

## Data sources

| Source | Used for |
|---|---|
| `api.weather.com` PWS current | The live observation |
| `api.weather.com` PWS 1-day history | Temperature, pressure and humidity trends |
| The Weather Company currents | Condition icon code for the station's coordinates |
| Open-Meteo | Weather-code cross-check, local sunrise and sunset, and daylight flag |
| `api.weather.gov` | Active alerts for the station's latitude/longitude |

Five calls at most per render, each cached for 300 seconds.

## Error states

Each failure is named separately, so the screen says what to do about it:

| Screen | Meaning |
|---|---|
| `NO DATA` / `ADD WU API KEY` | No key set |
| `NO STATION` | No station ID set |
| `BAD API KEY` | WU rejected the key (401/403) |
| `BAD STATION` | Station ID not found (404) |
| `RATE LIMITED` | WU returned 429 |
| `WU ERROR` | Any other HTTP status |
| `DATA EXPIRED` / `STATION OFFLINE` | WU answered with an errors object |
| `NO OBS` | No recent reading |
| `NO LOCATION` | The station reports no latitude/longitude |

Both pages share the observation fetch, so a station failure takes both down
together.

## Running it

From the repository root:

```bash
gdn studio apps/pws-station
```

Rendering a page with your own station:

```bash
gdn render apps/pws-station --input "station=KTXDALLAS123" --input "apikey=YOUR_KEY" --page 1
```

If `gdn` is not on `PATH`, use `python -m gdn.cli` in its place.

## Known limitations

- A contributor key is required; there is no keyless or demo path.
- Sky conditions are derived from location feeds and station precipitation.
- Only the first two alert titles fit on the display.
- The board refreshes every 30 minutes. The 5-minute HTTP cache does not
  trigger a refresh. Alerts can therefore be out of date.
- Both pages are still images.

Built for the [GLANCE Developer Network](https://github.com/glance-led-dev/glance-dev-network).
