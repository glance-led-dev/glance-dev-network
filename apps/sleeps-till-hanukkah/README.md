# Sleeps Till Hanukkah

![Sleeps Till Hanukkah: six sleeps to go](preview/preview.png)

A big menorah, the number of sleeps left, and a Star of David:

    6 SLEEPS
    TIL HANUKKAH

The menorah's candles stay unlit while you wait. When the first night
arrives they light for real, one more each night, right to left, with the
shamash always burning, and the middle of the panel reads `1ST NIGHT`,
`2ND NIGHT`, `3RD NIGHT` and so on over `HAPPY HANUKKAH`. The star turns
gold during the eight nights.

![The fourth night: four candles and the shamash lit](preview/night4.png)

## Settings

- **Count in**: `SLEEPS`, `DAYS` or `NIGHTS`. The word is singular at 1.
- **Accent color**: colors the Star of David and the words `TIL HANUKKAH`
  and `HAPPY HANUKKAH` (blue by default). The number stays white.
- **Time zone**: the city nearest you, so the count rolls over at your
  midnight rather than at UTC midnight. Daylight saving is handled.

## How the date works

Hanukkah has no fixed Gregorian date (it starts on 25 Kislev), so the app
carries a table of first-night dates for 2025-2050. After 2050 it reuses
the table 19 years at a time, which stays within a day of the real date.
There is no network call, so the panel always has something to show.

The count only changes at midnight, so the panel refreshes twice a day.
