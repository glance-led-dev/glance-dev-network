# Office Day Board

Business board for your office: appointments today, next
appointment, callbacks waiting, and a countdown to the tax deadline.

## Settings

- **Firm name / Appointments today / Next appointment / Calls needing
  callback / Tax deadline** — manual values shown on the panel. Enter the
  next appointment with a dash (`9-30 AM`); Glance settings cannot carry
  a colon.
- **Live feed (optional)** — host/path of a JSON endpoint you control,
  without `https://` (the app adds it), e.g. `example.com/board.json`.
  It must return JSON like:

  ```json
  {"appointments_today": 12, "next_appointment": "9:30 AM", "callbacks": 3}
  ```

  Any field may be omitted; omitted fields fall back to the manual
  settings. The board refreshes every 5 minutes. If the feed is
  unreachable, manual settings show with a small amber dot by the date.
- **Feed key (optional)** — sent as the `X-Board-Key` header when fetching
  the feed, so your endpoint can reject requests without it. Generate any
  long random string and check for it server-side. Never put credentials
  for other systems (calendars, CRMs) in this app — keep those on your
  own server and expose only the counts above.
