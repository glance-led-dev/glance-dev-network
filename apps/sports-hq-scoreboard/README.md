# Drew sports HQ · Scroll Studio demo

This catalogue candidate is a demo with labelled sample data. It contains no credentials, no live endpoint and no Sleeper data. See ASSET_SOURCES.md for artwork provenance.

The three cards are one scene. Auto can change scenes at each 120-second refresh. Live sports receive an equal turn while the active lineup is stable, and team and league profiles alternate within each sport. A fresh confirmed touchdown, goal or try can take the next refresh. Game Day starts within 24 hours; events within three hours receive extra turns when nothing is live. Out-of-date or missing inputs never become invented results or headlines.

The catalogue manifest exposes only Coverage. The Mac review build also exposes scenario fixtures for testing; their names are not runtime profiles.

The optional normalized feed supports schema 1 or 2, a generation timestamp, events, schedules and standings. It can carry confirmed NFL game-day and scoring notes, F1 race/qualifying/sprint sessions, and cycling stage profiles, group sizes, rider names, gaps to the group ahead, jerseys and results. A suitable approved feed must be connected before live use.

The official SDK checks were run for the 192 × 32 Scroll Studio. A physical device trial and Glance review are still pending.

### Optional Vikings live detail
The normalized event may carry `drive_summary` (confirmed, observed_unix, team, start_yard_team, start_yard_line, plays, yards), `latest_play` (confirmed, occurred_unix, clock, headline, detail), and `game_stats` (confirmed, observed_unix, teams keyed by team code, including passing_yards, rushing_yards, first_downs, turnovers, total_yards, possession_seconds and sacks). The drive must match the current possession. Stale or missing values stay unknown. Live stats compare teams in away/home order; scoring alerts still take the next refresh.
For final games, optional `touchdown_scorers` (confirmed, observed_unix, teams keyed by team code, with list of name and count) alternates with verified team stats on Card 2. Card 3 alternates division and playoff standings. In offseason, optional `nfl_draft` (confirmed, observed_unix, year, round, picks containing pick and team) supplies draft order when no announced schedule is available.

### Latest review updates
Game Day for Derby and England accepts UK-confirmed broadcasters via `matchup.uk_tv`; NFL and college remain US-TV only. Soccer `goal_scorers` and rugby `rugby_scores` contain confirmed timestamped rows (team, player, minute, optional stoppage, kind, id). NBA `nba_leaders` compares confirmed player category leaders. Cycling calendar entries may include a bounded elevation profile, stage distance/ascent and confirmed GC; road groups include adjacent gaps, rider counts and jerseys. The break-to-peloton total is derived only from a complete group chain.

Wider NFL and college football: recent final scores (up to eight days), next fixtures, league tables, and live red-zone/recent-scoring/other-game views. `league_tables` is keyed by sport and can contain confirmed AFC/NFC or college conference rankings. `league_offseason` may carry a confirmed season start and recent verified news, not inferred from an arbitrary fixture. Dedicated favorite-team games can take over the next refresh for fresh significant scores; other league scores appear on the wider scoring card. No live news, scoring or statistics provider is connected in this demo.

### Revised F1 and sport signatures
F1 race entries optionally carry confirmed `starting_grid`, `drivers_standings`, and `constructors_standings` blocks with observed_unix and ranked rows (driver/team name, short code, points if applicable). Race positions may include `gap_leader_ms` or `laps_down`; qualifying positions may include `qualifying_gap_ms` (milliseconds to fastest), and `session_clock` provides confirmed time remaining. Missing qualifying gaps are not inferred from race gaps; weather accepts confirmed, timestamped air_c, track_c, rain and rain_chance_pct. Confirmed `f1_calendar` provides upcoming races. `f1_offseason` contains the confirmed next-season opener and final previous-season champions. Matching bundled champion media is shown only for its identified team/driver and season; no unrelated portrait is substituted. All example feed values are labelled DEMO. Static historical champion and opener examples are sourced in ASSET_SOURCES.md.

The Lakers upcoming-fixtures card displays eight fixtures per page, sorted by start time, with opponent marks and UK timings. The followed-team scoring alerts use static hero graphics for Minnesota touchdowns and Derby and England football goals, followed by the confirmed play details and updated score. They do not use native GIF playback.

The public demo rotation includes receiving, rushing and return touchdowns, Vikings field goals, Derby and England football goals, and England rugby tries. Rugby penalties and conversions do not trigger celebrations. Retro sprite art is original and designed for the native 192 × 32 layout; the full-height detail graphics remain static.
