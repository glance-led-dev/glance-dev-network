# Parcel Arrivals

Shows the packages arriving today from your [Parcel](https://parcel.app) app account.
Unofficial: not affiliated with Parcel.

## Set up

1. You need Parcel Premium.
2. Sign in at [web.parcelapp.net](https://web.parcelapp.net) and create an API key.
3. Paste it into **Parcel API key** and choose your **time zone**.

Leave the key blank to see sample packages, labelled DEMO.

## What it shows

- **Truck, amber:** out for delivery, with the time window if the carrier gave one.
- **Box:** expected today.
- **Red mark:** a missed delivery or another problem due today.
- **Check, green:** delivered today.
- **NONE TODAY:** nothing due, plus the next package with a known date.

With more than three packages it shows two and a "+N MORE" count.

## Good to know

- Parcel allows 20 reads an hour per key. This app reads every 15 minutes, so it uses 4.
- It only reads your deliveries. It never adds or changes anything.
- Package names appear on the panel exactly as they are named in Parcel, in capitals.
- A package without an expected date appears once it is out for delivery.
