# Store Goal Board (64x32)

Five screens, one subject each, flipping in a loop.

| Screen | Shows |
|---|---|
| sales | Combined sales since midnight, order count, progress to your daily goal |
| store1, store2 | Each store's sales and orders today |
| year | The yearly goal and days left; with a feed, revenue against an even pace (white line) |
| bigday | A rocket carrying today's sales to $100K; with a feed, a flag marks your best day so far |

With nothing filled in it shows DEMO numbers.

## Option 1: a sales feed (recommended)

Host a small HTTPS address that answers a GET request with today's totals:

```json
{
  "stores": [
    {"name": "Store One", "icon": "bag", "sales": 5240.10, "orders": 81},
    {"name": "Store Two", "icon": "bag", "sales": 2415.00, "orders": 39}
  ],
  "ytd": 930400,
  "best_day": 24310
}
```

- Plain dollar numbers. `ytd` counts from January 1 of the goal year; `best_day` is the
  biggest combined day so far. The first two stores get their own screen; all are added up.
- `icon` is `bag`, `notebook` or `incense`.
- Check the `Authorization: Bearer <feed key>` header and answer 401 when it is wrong.
- Answer within 4 seconds and do not redirect.

Type the address without `https://`, then the key.

## Option 2: Shopify tokens

Only for stores that already have a non-expiring Admin API token with the `read_orders`
scope (custom apps made in the Shopify admin before 2026). Newer Shopify apps get tokens
that expire within a day, and a panel cannot renew them: use a feed instead.

Enter the store handle (the part before `.myshopify.com`) and the token. Sales are orders
placed since midnight in the chosen time zone, including shipping and tax, in the store's
own currency. Test and cancelled orders are left out; later refunds are not subtracted.
Two stores can read 1,000 orders each per day; past that the number gets a `+`. No customer
details are requested.

Refreshes every 5 minutes.
