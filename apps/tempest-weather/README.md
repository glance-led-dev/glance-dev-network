# Tempest Weather

Live readings from your own WeatherFlow Tempest station, laid out as clean text - the plain-text sibling to Tempest WX Graphic.

192x32. Every page has a colored tab and a one-line headline over a grid of readings.

| page | headline | readings |
|---|---|---|
| `current` (NOW) | station name and time | temperature, feels-like (or the last hour's change when they match), today's high and low with times |
| `conditions` (AIR) | pressure rising / falling / steady, plus a comfort word | pressure, 3 and 24 hour change, dew point, wet bulb, humidity |
| `wind` (WIND) | strongest gust expected in the next 12 hours | speed, direction, gusts, today's peak gust and time, breeze scale |
| `rainfall` (RAIN) | raining now / dry and when rain is next likely | today, last hour, yesterday, rain time, chance today, next 48 hours |
| `lightning` (LIGHTNING) | all clear / storms in the area / nearby - go inside | strikes in the last hour and 3 hours, last strike and distance |
| `uv` (SUN) | time to sunset or sunrise | UV, solar, brightness, sunrise, sunset, daylight |
| `hourly` (NEXT HOURS) | temperature range and rain timing | the next 6 hours |
| `forecast` (5 DAY) | warmest day and rainiest day | 5 days of highs, lows and rain chances |

## Setting it up

1. This reads **your** station, so you need a Tempest of your own.
2. Sign in at **<https://tempestwx.com>**.
3. Go to **Settings → Data Authorizations** and create a personal token.
4. Paste it into **Tempest API token**.
5. Optional: set **Sensor elevation above sea level (ft)** to your ground elevation plus mounting height - 14.4 ft of ground plus a 20 ft pole is `34.4`.

Type `DEMO` as the token to see sample data.

## Settings

| setting | what it is |
|---|---|
| **Tempest API token (tempestwx.com > Settings > Data Authorizations)** *(credential)* | — |
| **Sensor elevation above sea level (ft)** | Ground elevation plus mounting height. Leave 0 to use the sea-level pressure WeatherFlow computes from your station's own elevation setting. |

## Notes

- Everything comes from WeatherFlow: your station's live readings and history, plus its forecast for your station.
- Today's high and low merge what your station has measured since midnight with the forecast for the rest of the day.

---

Settings ride a colon-separated render descriptor, so **a value containing `:` is cut
at the first colon before the app sees it** — which is why URLs are entered without
their scheme, or split into parts. See [CONTRIBUTING.md](../../CONTRIBUTING.md).
