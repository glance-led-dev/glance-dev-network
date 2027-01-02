# What's Next?

The next event on your calendar **today**: when it starts and what it is. One
screen. It never shows tomorrow or next week, and it says **ALL DONE** once
today's events are over.

## What the colors mean

| color | meaning |
|---|---|
| blue | more than an hour away (also used for all-day events) |
| amber | starts within the hour |
| orange | starts in 15 minutes or less |
| pink | happening now |
| green | done for today, or nothing scheduled |

## Setting it up

The app needs your calendar's private iCal (`.ics`) link.

**Google Calendar** (on a computer): Settings (gear) > pick your calendar on the
left > *Integrate calendar* > copy **Secret address in iCal format**. If it is
missing on a work or school account, your administrator controls it.

**Your calendar stays private.** Do not turn on "Make available to public", and do
not use the *Public address in iCal format* listed above the secret one. On a
private calendar the public address does not work (the panel says BAD LINK, USE
SECRET), and on a shared one it may show only "Busy".

**Apple iCloud**: at icloud.com/calendar, click the share icon beside the
calendar > turn on **Public Calendar** > copy the link. Apple has no separate
secret address: anyone who has this long link can view the calendar.

**Outlook**: Settings > Calendar > *Shared calendars* > **Publish a calendar** >
choose "Can view all details" > copy the **ICS** link.

Then paste it into **Secret calendar link** and **delete `https://` (or `webcal://`)
from the front**, so it begins like this:

    calendar.google.com/calendar/ical/you%40gmail.com/private-.../basic.ics

Glance separates settings with colons, so a link that still has `https:` is cut
off there. The panel says FIX LINK if that happens. If a link containing an
underscore `_` is not accepted, type `*` in place of each underscore.

Anyone with this link can read your calendar, so treat it like a password.
Google's **Reset** button next to the address cancels the old link.

## Good to know

- **All-day events** never push aside an event with a start time. They appear
  when nothing else was scheduled; after timed events end, the count shows under
  ALL DONE. Set *All-day events* to HIDE to leave them out.
- An event stays up for its first 15 minutes, then the next one takes over. If
  another event starts within 15 minutes, that one shows right away. The last
  event of the day stays until it ends, and then the panel says ALL DONE.
- **Repeating events**, edited or deleted occurrences, and events made in other
  time zones are handled. Invitations you declined are skipped (Google primary
  calendars).
- The panel checks every 5 minutes, the fastest Glance allows for an app with a
  typed-in setting. Some calendar services are slower to update their own link.
- **Very large calendars.** Glance reads only the first 2 MB of a calendar file.
  A bigger one (usually many years of events) still works, but events past that
  point are missing from the panel. If you notice one missing, use a smaller
  calendar that holds only what you want on the panel.
- One calendar per copy. Add the app again for a second calendar.
