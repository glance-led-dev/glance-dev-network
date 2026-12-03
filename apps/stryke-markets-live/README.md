# Stryke Markets Live

A 128×32 ticker for Glance Scroll with TOMS market prices, strategy returns, tick volume, HALO trade ideas, and alternating Market News and NewsIQ360.

## Setup

Add **Stryke Markets Live** in Glance Setup. The app uses Stryke Markets’ public TOMS feed and starts automatically. Both fields default to `ALL` and cycle through everything available in the public feed.

- **Markets to show** accepts comma-separated market names or exact TOMS symbols. For example, enter `EUR/USD, GOLD, S&P 500`. This also filters Tick Volume.
- **Strategies to show** accepts comma-separated strategy names or IDs. For example, enter `BITTOOMUCH, COINCRUSHER`.

The ticker refreshes every five minutes. Tick volume counts market-data updates. Strategy returns are shown for the available trailing periods. HALO displays only active ideas, so its page may be empty between publications.
