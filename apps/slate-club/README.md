# Slate Club

A read-only GLANCE Scroll companion for members of The Slate Club. It cycles a combo summary followed by its individual selections, current progress, and selection statuses. It never places or changes wagers.

## Pair your device

1. Sign in to [Slate Club](https://the-slate-club.goodlyjasmine256.chatgpt.site/) and open **The Board**.
2. Tap **Connect GLANCE** and generate a pairing key. Copy the key.
3. In GLANCE Setup, add Slate Club and paste it into **Slate Club pairing key**. Save.
4. Keep the key private. Each member generates their own key. Use **Disconnect** in the Board to revoke it; generating a replacement also revokes the old key.

The display refreshes every five minutes. Eight frames fit in each render; longer boards continue through subsequent refreshes. A first sync can take until the next refresh. Pending or unavailable stats are not inferred from a stale reading.

## Privacy

The GLANCE API key input is encrypted by GLANCE; the integration sends it as a request header to an HTTPS endpoint. The key is read-only and controls only that member's own opted-in display feed. Slate Club does not provide account identifiers, stakes, payouts, notes, images, or group tickets to this integration. Selection names and statuses are processed by GLANCE for display; do not share your key. Revocation stops future API responses but does not instantly erase frames already cached on a device.

Slate Club is a recordkeeping tool, not a sportsbook. The app does not offer wagering functionality.
