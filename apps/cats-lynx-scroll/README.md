# CATS LYNX Trains (Charlotte)

Live LYNX Blue Line and CityLYNX Gold Line trains at your Charlotte station,
from CATS's open realtime feed. No key.

## Settings

| setting | what it is |
|---|---|
| **Station** | Your stop, with its line: `7TH ST (BLUE)`, `GATEWAY STATION (GOLD)`. Blue Line stations are listed south to north, Gold Line stops east to west. CTC/Arena is listed once per line because the Blue Line platform and the Gold Line stop are separate. |
| **Direction** | `BOTH` shows both ways. `NORTH / WEST` is toward UNC Charlotte on the Blue Line and toward French St on the Gold Line; `SOUTH / EAST` is toward I-485/South Blvd and toward Sunnyside. At an end of the line only one way departs, so the app shows that one. |
| **View** | `MY STATION` (the default) is everything below, built around your station. `WHOLE BLUE LINE` or `WHOLE GOLD LINE` drops the home station and shows the whole line instead. |

## What the pages show

- **Next train**: with `BOTH`, a two-row platform sign: an arrow and the
  last stop for each direction, the next train's minutes large, then the two
  after it. With one direction, the line's vehicle (a light-rail car for
  Blue, a streetcar for Gold) and the minutes as one
  big number, the clock time it arrives, and the next two. A train running
  5 or more minutes behind its timetable has its minutes in amber, and the
  single-direction screen says how late it is in place of the clock time.
- **Line map**: the whole line as a strip, every stop a white tick and yours
  a block in the line's colour. Trains are arrows above the track (one way)
  and below it (the other): white while they are still coming to you, amber
  if late, gray once they have passed.
- **Trains**: the next three trains to your station, each with the end of
  the line it runs to, where it is now (`AT 25TH ST`, or `NEXT CARSON` when
  it is between stops) and its minutes. A train still to start shows where it
  starts (`AT I-485` when it is waiting there, `FROM` when it is on its way
  out to the end of the line, or when its trip starts part-way along).
- **Service**: CATS's current alerts for your line. With none posted, amber
  `DELAYS` when a train is running 5 or more minutes late, otherwise
  `GOOD SERVICE`.

With **View** set to a whole line, there is no home station:

- **Live map**: the line as a strip with both ends named, every train an
  arrow pointing the way it is going, late trains in amber, and the count.
- **To one end**, then **to the other end**: every train heading that way,
  nearest the end of the line first, each with the stop it is at or heading
  to, and how late it is if 5 or more minutes. Four fit; the header gives
  the full count.
- **Service**, as above.

Overnight the pages say so in green and give the first train from your
station.

## How the minutes are worked out

CATS's own predictions are published in a file too large for a Glance app
to read, so the app works them out the way a platform countdown sign does.
CATS's vehicle feed gives every train's GPS position. The app places each
train on its line and counts the minutes to your stop. A train running late
shows late, because the count starts from where the train actually is.

Three things, all measured from a day of recorded train positions, keep
the count close to when trains really arrive:

- **Real running times.** Trains don't spread their time the way the
  timetable does. Gold Line trains run each stretch faster than scheduled,
  then wait at CTC/Arena. The app counts with the measured times.
- **Holds.** CATS holds an early train at its timepoints (every Blue Line
  stop, and CTC/Arena on the Gold Line) until its scheduled time. So the app
  never counts a train past one of those stops sooner than its own timetable
  lets it leave.
- **Real departures.** Trains leave the end of the line about a minute after
  the timetable says (Gold 1-1.5 min). Trains that haven't started toward
  you yet, parked at the end or still heading out to it, are counted from
  their next departure, moved by that delay.
- **First trains of the day.** Some early trips start part-way along the
  line (Gold from CTC/Arena at 6:06, Blue from Parkwood at 4:53). Their
  trains often join the feed late, so until one shows up the app counts
  on the timetable.

**How late a train is** comes from the trip it reports in the feed, compared
with that trip's timetable: exact while the trip is current. A delay
doesn't change the count, which already starts from where the train is,
but it says the count is less certain: a train that is stuck keeps showing
the same minutes until it moves, while its lateness grows. Trains report
nothing while waiting to start, laying over at the end, or running back to
the yard, so they are never called late.

The page refreshes every minute. A Glance frame doesn't count down while
it's on screen, so a slower refresh would leave "5 MIN" showing when it's
really 3.

## Limits

- The timetables are copied from CATS's schedule file, which currently runs to
  February 1, 2027. After that the app falls back to the last weekday,
  Saturday and Sunday timetables it knows until it is regenerated
  (`CATS/tools/build_tables.py`).
- The measured times come from weekdays in December 2026. The Blue Line's
  are used only with the timetable they were recorded under (running to
  December 18); later Blue timetables use CATS's own times, still with holds.
  Regenerating them needs a new recording (`CATS/tools/capture_positions.py`).
- A few short trips that turn back mid-line are counted as if they ran to
  the end.
- Lateness needs the trip in the baked timetable. After CATS publishes a new
  schedule, until the tables are regenerated, no train is shown as late.
