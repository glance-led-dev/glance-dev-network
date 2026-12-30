# NFL Drive Tracker

Live NFL scores for a 192x32 Glance SCROLL. No API key needed.

- Score, quarter and clock, down and distance, and who has the ball
- Yards to the end zone, in red inside the 20
- A field drawn at one pixel per yard: white line = ball, yellow line = first down
- Finals and upcoming kickoffs fill in when fewer than three games are live

**Settings:** favorite team, all games or my team only, kickoff time zone, and a DEMO screen with made-up games.

Scores come from ESPN's public scoreboard feed, which is undocumented and could change.

## Publish

1. Change `author` in `manifest.yaml` to your name or GitHub username.
2. Fork and clone https://github.com/glance-led-dev/glance-dev-network and put this folder in `apps/`.
3. In the repo, run `pip install -e .`
4. During a game, run `gdn studio apps/nfl-drive-tracker` and check the scores against a broadcast.
5. Run `gdn submit apps/nfl-drive-tracker`, which opens the pull request page.
