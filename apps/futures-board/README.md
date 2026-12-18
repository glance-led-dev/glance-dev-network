# Futures Board

Two futures contracts, one per page: front-month price (the hero), the day's
percent move, the move in points, and the contract name.

- **Contracts:** ES, NQ, YM, RTY, CL, NG, GC, SI, HG, ZN, ZB, 6E, BTC (pick two in settings; defaults ES and CL)
- **Data:** Yahoo Finance spark endpoint, continuous front-month (`ES=F`, `CL=F`, …). No API key. Quotes are delayed.
- **Move:** versus the prior session's close/settlement.
- **Refresh:** 300 s, with one HTTP request per refresh for both pages.
- **Width:** 64x32 (Glance LED V2). Draws a wider layout with full contract names at 128+.
