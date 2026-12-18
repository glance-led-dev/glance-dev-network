# Pokemon TCG Card Prices

Follow your own Pokémon cards on the panel: one card per screen with its
Cardmarket price in euros (ungraded), the 1-day and 7-day change, and a small
price line. Three more screens show the market as a whole:

- **Top Movers**: your cards that moved most over 7 days (1 day until a week of
  history exists).
- **Trending**: Cardmarket cards worth €30 or more whose recent price sits
  furthest above their 30-day average.
- **Falling**: the same, furthest below.

Prices come from Cardmarket's free daily price guide, so they change once a
day. No account or API key is needed.

## Choosing your cards

Open the app's settings in the Glance phone app and fill in **Cards**: up to 15
cards, separated by semicolons (`;`). Write each card as its name and card number:

    Umbreon V TG22; Sylveon VMAX 212 Evolving Skies; Charizard 4 Base Set

- If the same number exists in more than one set, add the set name
  (`Charizard 4 Base Set`).
- A Cardmarket product id also works (`275577`). Ids are short, which helps
  when a long list no longer fits in the field.
- Only single cards are supported, not sealed products.
- Leave the field empty to see the default list.

The panel shows five cards at a time. With more than five, it moves on to the
next five every 5 minutes.

A card you just added shows **ADDING CARD** while it is looked up; its price
appears a few minutes later.

| On the panel | Meaning |
| --- | --- |
| `ADDING CARD` | New card, being looked up. Wait a few minutes. |
| `ADD NUMBER` | Write the card number after the name. |
| `ADD SET NAME` | That name and number exist in several sets. Add the set. |
| `NOT FOUND` | Check the spelling and the number. |
| `NO PRICES / TRY LATER` | The price server can't be reached right now. |
| `7D --` | Not a week of history yet for this card. |

**Card layout** switches between B (one name row, big price) and C (two name
rows, smaller price). The colored bar on the left of each card follows its
energy type.

## Data

A small server reads Cardmarket's daily price guide each morning and keeps a
short price history, which is where the 1-day and 7-day changes come from.
Typed cards are matched to Cardmarket with [TCGdex](https://tcgdex.dev). The
app only sends the card names you typed; nothing else about you or your panel.
