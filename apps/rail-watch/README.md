# Rail Watch

A window onto a working railway, live. Thirteen public cameras pointed at track,
and the panel shows whichever one the sun is highest over right now.

![Rail Watch](preview/preview.png)

**No account and no API key.** Nothing to set up — add it and it runs.

## The four pages

| Page | What it shows |
| --- | --- |
| **splash** | Who this is. A locomotive, the name, and a semaphore — because a full-bleed photograph of a railway could be anything until you are told what you are looking at. |
| **watch** | One camera full-bleed, with its name, its line and the local time *at the camera*. A chip flags movement on the track since the last refresh. |
| **elsewhere** | A second camera. Left alone it follows the sun too, showing the next best lit after the first page, so the two never show you the same place twice. |
| **board** | The whole roster as a departure board — how many cameras are in light, and the local time at each. |

![splash](preview/splash.png)

![watch](preview/watch.png)

![board](preview/board.png)

## Settings

| Setting | Default | What it does |
| --- | --- | --- |
| Which window | `FOLLOW THE SUN` | Pins the first page to one camera, or lets the sun choose. |
| The other window | `THE NEXT BEST LIT` | The same for the second page. Pin both and they stay put. |
| Clock | `12 HOUR` | The time drawn on the picture is the camera's local time, not yours. |

Cameras are listed by country, so `USA - NORTH FREEDOM` and `SWITZERLAND - BERGUEN`
tell you where you are going before you pick.

## The roster

| Camera | Line | Where |
| --- | --- | --- |
| Le Prese | RhB Bernina | Switzerland |
| Bergün | RhB Albula | Switzerland |
| Realp | Furka | Switzerland |
| Bertsdorf | Zittau steam | Germany |
| Brocken | Harz steam | Germany |
| Porthmadog | Welsh Highland | Wales |
| Cnicht | Welsh Highland | Wales |
| Kyobashi | Keihan Osaka | Japan |
| Portola | Western Pacific | USA |
| Portola Shop | Western Pacific | USA |
| North Freedom | Mid-Continent | USA |
| Coach Shed | Mid-Continent | USA |
| Engine House | Mid-Continent | USA |

Le Prese and Bergün are on the Rhaetian Railway's UNESCO main lines and run an
hourly passenger service all year. The rest are steam and museum lines that run
to a timetable, so they are quiet out of season — the picture is still live, there
is simply less on it.

## Why these thirteen, and not the famous ones

Every camera here answers a plain `GET` with a still JPEG. That one rule rules out
almost every well-known railfan camera in America — Virtual Railfan, Railstream,
Flagstaff, La Plata, Rockville Bridge, the Truckee depot caboose, Galesburg — because
they are live *video*, on YouTube or behind a subscription. Pulling frames out of
those means separating the picture from the player, which is against YouTube's terms
and takes the return away from the small operators who paid for the camera.

## Three things worth knowing

**The crop is chosen per camera.** A 192×32 panel is a 6:1 letterbox, so each camera
gets a focal point saying how far down its frame to take the band. These were measured
by fetching the real band at candidate values and looking at it, not guessed. Six of the
thirteen are off the 55% default — North Freedom sits at 21, because at 55 the band
showed a gravel car park with two parked cars and no railway in it at all.

**A camera can look healthy and be dead.** One Swiss camera answered 200 with a
five-minute-old `Last-Modified` and a real daylight photograph of a village: twenty
distinct colours, sane mean brightness, healthy by every number this app can take.
Opened at full size it is a farewell card, left up after the camera moved to Florida.
No header catches that, which is why every camera here was looked at and not merely
measured. `honest()` rejects frames that are too flat, too dark or too bright for the
sun angle at that place and minute.

**You often cannot see the train, and that is what the chip is for.** On the close
museum cameras a boxcar reads clearly at 192×32. On the distant scenic ones it does
not: a red railcar on the Bernina lakeside leaves no trace in the panel pixels at all.
So movement is read from a block signature between refreshes rather than left to your
eye, and the chip is the only way you would know one had gone past.
