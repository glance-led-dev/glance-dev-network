# Store Goal Board (64x32)

Five screens, one subject each, flipping in a loop.

| Screen | Shows |
|---|---|
| sales | Combined sales since midnight, order count, progress to your daily goal |
| store1, store2 | Each store's sales and orders today |
| year | The yearly goal and days left in the year; with a feed, revenue against an even pace (white line) |
| bigday | Best day so far against $100K (today's sales until a feed is set) |

## Setup

1. **Store handle**: the part before `.myshopify.com`. Do not paste `https://`.
2. **Access token**: a read-only Shopify Admin API token with only the `read_orders`
   scope. Create an app in the [Shopify Dev Dashboard](https://dev.shopify.com) for your
   own store and get a non-expiring offline token. Client-credentials tokens expire
   after 24 hours and the panel cannot renew them.

Leave the store fields blank to see DEMO numbers.

## How sales are counted

Orders placed since midnight in the chosen time zone, including shipping and tax, in the
store's own currency. Test and cancelled orders are left out. Later refunds are not
subtracted. With two stores it reads up to 1,000 orders per store per day; past that the
number gets a `+`. No customer details are requested.

Refreshes every 5 minutes.

## Optional revenue feed

Year-to-date and best-day revenue need more order history than a panel app can read, so
they come from a small feed you host over HTTPS. It must answer a GET request with:

```json
{"ytd": 930400, "best_day": 24310}
```

Plain dollar numbers, all stores combined, `ytd` counted from January 1 of the goal year.
Check the `Authorization: Bearer <feed key>` header and answer 401 when it is wrong.
Answer within 4 seconds and do not redirect. Leave the feed blank and the year screen
shows the goal and the days left, and the big day screen uses today's sales.
