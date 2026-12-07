# Cadence Feed & Poop

Shows the last bottle feed and last poop logged in Huckleberry.

This app does not talk to Huckleberry directly. It reads from a
**huckleberry-bridge** server that you deploy yourself (e.g. on Google
Cloud Run). The bridge must answer:

    GET <bridge web address>/cadence
    Authorization: Bearer <BRIDGE_TOKEN>

with JSON containing `last_bottle_feed` and `last_poop` objects
(`time_local`, `time_unix`, `ago_minutes`, and `amount_ml` for feeds).

## Settings

- **Huckleberry Bridge Web Address** — your bridge's public URL.
- **Huckleberry Bridge Password (BRIDGE_TOKEN)** — the BRIDGE_TOKEN
  secret you set when deploying the bridge (not your Huckleberry login).
