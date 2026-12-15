# AI Model Leaderboard

The 15 highest-scoring AI models on the
[Artificial Analysis Intelligence Index](https://artificialanalysis.ai/evaluations/artificial-analysis-intelligence-index),
one card per model, scrolling past three to a page.

Pages: `intro`, `ranks_1_3`, `ranks_4_6`, `ranks_7_9`, `ranks_10_12`, `ranks_13_15`

## One card per model

Artificial Analysis scores every reasoning setting separately — `GPT-6.3 Astra (Max)`,
`GPT-6.3 Astra (Low)` and so on. This app folds those together and keeps only the
best-scoring setting, so the 15 cards are 15 different models.

## Logos

Each card shows its maker's mark as 11x11 pixel art to the left of the model name:
Anthropic, OpenAI, Google (Gemini), Meta, MiniMax, Kimi, Alibaba, Z AI, xAI, DeepSeek,
Amazon and Mistral. A maker without a mark shows its name in gray under the model instead.

## Setting it up

1. Sign in at **<https://artificialanalysis.ai>** and open **API key management**.
2. Create a key and paste it into **Artificial Analysis API key**.

Without a key the app shows a dated snapshot labelled **DEMO**.

## Free key limits

- **100 requests per 24 hours**, shared by every key on your account.
- One refresh costs one request per 200 models listed (about two today). At the
  6-hour refresh that is roughly 8 requests a day.
- The free tier covers the models list this app reads; other endpoints return 403.

## Settings

| setting | what it is |
|---|---|
| **Artificial Analysis API key** *(credential)* | Free key from artificialanalysis.ai. Without one the app shows a dated DEMO snapshot. |

## Screens

| state | what the panel shows |
|---|---|
| no key | the DEMO snapshot |
| key rejected | API KEY REJECTED / CHECK THE KEY IN SETTINGS |
| daily limit | DAILY LIMIT REACHED / FREE KEYS ALLOW 100 A DAY |
| API down | LEADERBOARD UNREACHABLE / TRYING AGAIN NEXT REFRESH |

Data: [Artificial Analysis](https://artificialanalysis.ai/) — attribution is required by
their API terms and is shown on the intro page.
