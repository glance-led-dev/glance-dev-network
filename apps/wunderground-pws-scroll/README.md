 # Personal Weather Station (PWS) – Weather Underground

Display real-time weather from **your** Weather Underground personal weather station on a Glance LED panel.

**Version 2.0.0** · App ID: `wunderground-pws-scroll`  
**By** [SlaterDen](https://github.com/SlaterDen/pwswu)

---

## App Settings

| Setting | Required | Description |
|--------|----------|-------------|
| **PWS Station ID** | Yes | Your WU station ID (example: `KOKEDMON123`). Spaces are trimmed and letters are uppercased automatically |
| **Weather Underground API Key** | Yes | Your WU API key (stored encrypted by Glance). Spaces are trimmed automatically |
| **Temperature Unit** | No | **Fahrenheit** (°F, inHg, mph, in) is the default. **Celsius** gives °C, mb, km/h, mm |
| **City Label (Optional)** | No | Custom label on the Current Condition page (example: `Home`). Leave blank to use the station's city or neighborhood |
| **Page Order** | No | Controls which 3 pages are shown and in what order. **Dynamic** (default) automatically picks the most relevant pages from Current Condition, Winds, Rain, and Alerts; or choose one of 4 fixed 3-page combinations |
| **Station Pulse** | No | Controls the sensor slot on the Current Condition page. **Dynamic** (default) highlights the most noteworthy reading automatically, or pin it to **Dew Point**, **Wind Speed**, **UV**, **Pressure**, **Humidity**, **Rain Rate**, or **Today's Total** |

Until both the Station ID and API Key are filled in, the app shows a **DEMO** screen.

---

## How to Get Your API Key

1. Sign in to Weather Underground and open your API keys page:  
   <https://www.wunderground.com/member/api-keys>  
   (Account → My Devices → **API Keys** tab)
2. Click **Generate**, copy the key, and paste it into the Glance app settings as **Weather Underground API Key**.
3. Find your **Station ID** on the same account's **My Devices** page, or on your station's WU page.

You need a station that reports to Weather Underground. Personal PWS API keys are free for compatible device owners. Keep your key private and don't post it publicly.

---

## Pages

The manifest defines 3 display slots (`currentcondition`, `page2`, `page3`). **Current Condition** is always shown first, and **Page Order** decides which 2 of the remaining views (**Winds**, **Rain**, **Alerts**) fill slots 2 and 3.

| View | What's shown |
|------|----------------|
| **Current Condition** (`currentcondition`) | Location + alert badge (`ALL CLEAR` or `# ALERTS`), last report time, weather icon, hero temperature + feels-like, scaled condition text, pixel-art PWS station mark, and the **Station Pulse** slot |
| **Winds** (`page2` / `page3`) | Wind speed + direction, gusts, pressure, humidity, and dew point — the most critical reading becomes the hero, with gauge dials for pressure/humidity and `pressure-high`/`pressure-low` icons when pressure is the hero |
| **Rain** (`page2` / `page3`) | When wet: hero rain rate (colored by intensity) or today's total, sparkline, and clock-time storm summary. When dry (`NO RAIN TODAY`): 7-day daily rain sparkline + rotating 7-day stats on the left, and `LAST 7 DAYS`, `THIS MONTH`, and `PEAK DAY` on the right |
| **Alerts** (`page2` / `page3`) | Active NWS alerts for the station's lat/lon (U.S.), up to 3. A tornado or severe thunderstorm warning takes over the whole page. "All clear" when none |

In **Dynamic** Page Order:
- **Slot 1:** Current Condition (always)
- **Slot 2:** Rain if precipitation is active (raining now or within the last 15 minutes), otherwise Winds
- **Slot 3:** Alerts if any NWS alerts are active, otherwise the remaining view between Rain and Winds

---

## Data Sources

| Source | Used for |
|--------|----------|
| **Weather Underground PWS API** (`api.weather.com`) | Current observations, 1-day history (pressure trend, storm events, rain-rate sparklines), 7-day and monthly daily rain history |
| **National Weather Service** (`api.weather.gov`) | Active alerts near the station coordinates; office/city lookup |

This app is **not** affiliated with Weather Underground, The Weather Company, or the NWS. All weather data remains the property of those providers. Use of the WU API is subject to their terms and rate limits.

---

## Errors & Troubleshooting

| What you see | Likely cause | What to try |
|--------------|--------------|-------------|
| **DEMO – SAMPLE DATA** | Station ID or API Key is blank | Enter both in the app settings |
| **PWS ERROR** / BAD API KEY | WU rejected the key | Check the key on the WU API Keys page; regenerate it if needed |
| **PWS ERROR** / NO DATA FOR STATION | WU has no data for that station ID | Check the Station ID spelling and that the station is online on WU |
| **PWS ERROR** / WU UNAVAILABLE | Weather Underground is down or slow | Wait for the next refresh |
| **STATION CHECK** / `<SENSOR> READING INVALID` | Station reported an impossible value (e.g. `-40` temp fault, >200 mph wind, dew point above temp, out-of-range humidity or pressure) | Check your station's sensor battery/connection on WU |
| **ALERTS ERROR** / NWS UNAVAILABLE | The NWS alerts service didn't respond | Wait for the next refresh. The other pages keep working |
| **OFFLINE** in the header | The newest station report is over 1 hour old | Confirm the station is still uploading to WU |
| **NO RAIN TODAY** | No precipitation total or rate today | Normal when dry — shows 7-day sparkline, rotating stats, and monthly totals |
| **Alerts: all clear** | The NWS reports no active alerts at that point | Normal, not an error |
| Alerts empty or limited outside the U.S. | NWS coverage is U.S.-only | Expected for non-U.S. stations |
| Wrong unit (F vs C) | Temperature Unit setting | Set **Fahrenheit** or **Celsius** in settings |

If a nearby station looks "stuck" (same values for hours) while others update, the feed may be stale even though WU still returns data. Check the report time on the Current Condition page, try another Station ID, or wait for OFFLINE to appear.

---

## Conditions Engine (summary)

The Current Condition page picks a short label and icon from station sensors and, when relevant, NWS **warnings** (not watches). It covers severe thunderstorm and tornado warnings, rain, wind, fog, and clear/cloudy sky. UV and solar readings are used only when the station reports real sensor values. If the NWS can't be reached, the Current Condition page still works and simply skips the alert-based conditions.

A single PWS is a point measurement. Always use official NWS sources for life-threatening weather.

---

## What's New in 2.0.0

*(Includes all improvements from the unreleased v1.6 work-in-progress.)*

- **Page Order setting (3-page display):** Choose **Dynamic** (automatically shows Current Condition, then Rain during active precipitation or Winds otherwise, then Alerts when active or the remaining Rain/Winds page) or pick from 4 fixed 3-page combinations. Manifest pages were renamed to `currentcondition`, `page2`, and `page3`.
- **Station Pulse setting & dynamic sensor slot:** New **Station Pulse** dropdown on the Current Condition page. In **Dynamic** mode it prioritizes **Rain Rate → Wind Speed → UV → Pressure → Humidity → Today's Total → Dew Point**, or you can pin any single sensor. Includes icons for Dew Point, Wind Speed, and UV, gauge dials for Pressure and Humidity, and a sparkline for Rain Rate.
- **Redesigned Current Condition page:** Larger hero temperature, location + pixel-art alert badge (`ALL CLEAR` or `# ALERTS`), condition text that scales up for single-word conditions and wraps to 2 lines for multi-word conditions, and a subtle pixel-art PWS weather-station mark.
- **Expanded Winds page:** Pressure, humidity, and dew point moved here alongside wind speed, gusts, and compass direction. The most critical reading automatically becomes the hero, with gauge dials for pressure/humidity and `pressure-high` / `pressure-low` icons when pressure takes the hero slot.
- **Overhauled Rain page:** Hero treatment for active rain rate (colored by intensity) or today's total, clock-time storm summaries, and a redesigned **`NO RAIN TODAY`** view featuring a 7-day daily rain sparkline + rotating 7-day summary stats (wet days, wettest day, days since last rain, streak, and daily average) alongside `LAST 7 DAYS`, `THIS MONTH`, and `PEAK DAY` (ordinal day + total, or `NONE`).
- **Sensor fault protection (from unreleased v1.6):** Added automatic sanity checks (`STATION CHECK` screen) for invalid temperature (`-40` fault), wind, dew point, humidity, and pressure readings, plus cleaner alert expiration formatting.
- **Safe-zone layouts & HTTP request budgeting:** All pages stay cleanly inside the `x=10..181` safe zone with larger, high-contrast typography, and duplicate API fetches were consolidated and cached (2 uncached requests on dry Rain, 4–5 across a full 3-page cold render) to stay well under GDN's 8-request limit.

---

## Notes

- Panel: **192×32**. The app refreshes about every **15 minutes**.
- Free WU PWS keys are typically limited to about **1,500 calls/day** and **30 calls/minute**. Requests use TTL caching and shared responses across pages to stay well under both WU rate limits and GDN's 8-request render cap.
- Hybrid units (°C with mph) are planned for a future update.
- Not affiliated with Weather Underground or the NWS.

---

## Credits

**SlaterDen** · Built for the [Glance Developer Network](https://glance-led.dev).
