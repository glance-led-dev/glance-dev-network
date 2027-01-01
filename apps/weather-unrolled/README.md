# Weather Unrolled

Created by scottkle · Weather · 192×32 SCROLL · No API key needed

The next 24 hours drawn as one moving scene. The Scroll's own motion is the timeline: later hours arrive from the right, so watching the display is like watching the day pass.

![Weather Unrolled in Pittsburgh, a dry day with rain arriving in the evening](preview/whole-scroll.png)

## What it shows

**The opening card.** A quick answer to "what is today like?" It shows the town, a weather picture, the high and low on colored tiles, and a short headline such as RAIN FROM 7PM, SNOW 5" BY 8AM or DRY ALL DAY. When the Weather Service has an active alert, the top strip turns the alert's official color and names it.

**The 24-hour scene.** Three joined pages start at the current hour:

- The sky moves from night to dawn to day and back, with the real sunrise, sunset and moon (in tonight's phase).
- Clouds thicken with cloud cover. Rain and snow appear only when the chance is real.
- A small town skyline sits along the bottom. It follows the seasons and collects snow during a snowfall.
- A temperature band runs underneath. Its colors are fixed, so a given color always means the same temperature, from deep blue in the cold to red in the heat.
- A few short labels mark what matters most: the high and low, feels-like temperature, gusts, fog, snow and ice totals, and alerts.

## How to read it

| You see | It means |
| --- | --- |
| No rain or snow drawn | Less than a 40% chance |
| Light, scattered rain or snow | A 40% to 69% chance |
| Heavy, steady rain or snow | A 70% chance or higher |
| Pink rain or ice pellets | Freezing rain, sleet or a wintry mix, anything slippery |
| Slanted rain and white streaks | Wind: rain tilts from 25 mph, streaks appear with gusts of 30 mph or more |
| Dark clouds with lightning bolts | Thunderstorms possible |
| Gray haze along the ground | Fog |
| ▲ and ▼ tags on the band | The day's high and low, at the hour they happen |
| FEELS 18° | The wind chill or heat index differs noticeably from the air temperature |
| 5" BY 8AM | Expected snow (or ice) total by that time |
| Colored strip above the hours | A Weather Service warning, watch or advisory, in its official map color, over the hours it covers |

Leaves, bare branches and snow on the ground follow the season for your location, so a winter scene in Phoenix stays green while Minneapolis is white.

**Holidays.** From December 1 through January 6, colored lights line the rooftops after dark and the pine trees stay lit all night. On New Year's Eve, fireworks fill the sky from 11 PM to 1 AM around MIDNIGHT. Both follow your local date, come back every year and appear on the timeline ahead of time, so the fireworks scroll by during the day on December 31.

Other holidays get their own touches, also on your local date and every year:

- **Valentine's Day (February 14).** Hearts float across the sky, and after dark the roof lights turn pink and red.
- **St. Patrick's Day (March 17).** Shamrocks grow along the ground, with green, gold and white roof lights after dark.
- **Easter.** Pastel eggs and bunnies appear in daylight. The date is worked out for each year.
- **Fourth of July.** Flags stand in the grass during the day, and red, white and blue fireworks fill the sky from 9 PM to midnight.
- **Halloween (October 31).** Pumpkins sit along the ground and glow after dark, the roof lights turn orange and purple, and bats fly past the moon when it's up.

**Characters.** In daylight, a small figure sometimes shows up to match the weather, never more than one per page:

- A snowman after 3 inches or more of snow, once the snow stops.
- Someone shoveling after 2 inches or more of snow, once the snow stops.
- Someone with an umbrella during steady rain.
- A beach umbrella and chair on a hot, mostly sunny day of 85° or more.
- A kite on a dry, breezy day with gusts of 20 to 35 mph.
- A dog out for a walk on a dry, pleasant day from 60° to 78° with light wind.

## Sample scenes

These two use made-up weather on a real town, to show what storms look like:

![Sample winter storm: snow, a winter storm warning and a wind advisory](preview/sample-winter-storm.png)

![Sample severe storm: a severe thunderstorm warning and a tornado watch](preview/sample-severe-storm.png)

A real forecast with a dense fog advisory in Merced, California:

![Fog in Merced, California](preview/fog-merced.png)

## Settings

- **ZIP code.** A 5-digit U.S. ZIP code. ZIP+4 also works.
- **Units.** Fahrenheit or Celsius. In Celsius, gusts show in kilometers per hour.
- **Town name (optional).** Replaces the town name that comes with the ZIP code, for example to show a neighborhood. Long names are hidden rather than cut off.

## When something is wrong

Instead of a blank or broken display, the app shows a clear card with what to do, and a quiet night skyline on the other pages.

![The ZIP not found card](preview/error-zip.png)

- NO ZIP CODE YET, ZIP SHOULD BE 5 NUMBERS or ZIP NOT FOUND: check the ZIP code in the settings.
- NO FORECAST FOR THIS ZIP: the Weather Service has no forecast grid there. Try a nearby ZIP code.
- WEATHER SERVICE IS DOWN, TOWN LOOKUP IS DOWN or FORECAST RUNNING LATE: nothing to fix. The app tries again on its own.
- If the newest forecast is more than 6 hours old, the card says FORECAST FROM and the time, so you know the picture may be stale.

## What's new in 0.3.0

- **Weather characters.** A snowman, someone shoveling, someone with an umbrella, a beach umbrella, a kite and a dog now appear in daylight when the weather fits.
- **Holiday touches all year.** Valentine's Day, St. Patrick's Day, Easter, the Fourth of July and Halloween each get their own decorations, roof-light colors or fireworks.

The rest of the scene is unchanged.

## What's new in 0.2.0

- **Holiday lights.** From December 1 through January 6, colored bulbs line the rooftops after dark and the pine trees stay lit all night.
- **New Year's fireworks.** Fireworks fill the sky from 11 PM to 1 AM around MIDNIGHT on New Year's Eve, and scroll by on the timeline during the day on December 31.
- **Easier-to-read MIDNIGHT.** When an alert changes color partway through the word, MIDNIGHT now sits on one patch of the more serious alert's color instead of being split between two.

Both holiday touches follow your local date and return every year. The rest of the scene is unchanged.

## Limits

- United States only. All data comes from the National Weather Service. Some territories, such as Guam, are not found by the ZIP lookup.
- The scene covers 24 hours, but the last half hour fades into the edge of the display.
- Chances, totals and alert times are the Weather Service's forecast, refreshed about every 20 minutes. They can change.

## Data sources

- Forecast and alerts: [National Weather Service API](https://www.weather.gov/documentation/services-web-api) (api.weather.gov)
- ZIP code to location: [Zippopotam.us](https://zippopotam.us)
- Sunrise, sunset and moon phase are calculated in the app.
