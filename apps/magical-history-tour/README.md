# Magical History Tour
**Version 0.1.0. Independent fan app for the Glance Scroll.**
This is a complete native GDN source project, not an official Beatles product. No audio, lyric text, album covers, official logos, API keys, or subscription needed.

## What's inside
8 rotating pages: History, Hits, Album, Facts, Members, Discover, Quiz and Answer.
133 entries, including album-anniversary repeats and question/answer pairs:
- 22 historical events/album anniversaries
- 28 historic US/UK chart-hit track entries (some were double A-sides)
- 13 album releases from the official catalogue (including Magical Mystery Tour)
- 14 fact cards
- 4 member cards
- 40 song discoveries
- 12 trivia pairs

A daily UTC index changes each page's content; the history page prioritizes a matching month/day, otherwise a historical card. The quiz question and answer use the same date/index. In All mode the sign rotates the eight different categories (including paired question and answer). Choose a category in the Content setting to show eight cards from that category, or four paired questions/answers in Trivia mode. Member mode repeats the four members. The hourly rendering interval is separate from the hardware's playlist/page rotation timing.

## Preview on Windows
1. Extract the ZIP. It contains a folder named `magical-history-tour`.
2. Install Glance's official SDK on the PC you use for your Scroll, following https://glance-led.dev/docs/getting-started/install/ .
3. Copy `magical-history-tour` into the SDK repository's `apps` folder. Keep the name unchanged.
4. Open Glance Dev Studio (double-click `studio.bat` in the repository), open **Magical History Tour**, and use Save & Render / Validate. You can also run the following in the SDK folder:
   ```powershell
   python -m gdn validate apps/magical-history-tour
   python -m gdn preview apps/magical-history-tour
   ```
5. Verify the real sign's readability. No installation to hardware, account sign-in, or catalog submission has been performed.

## Put it on the actual sign
- **Native catalog app:** Glance Dev Studio's Validate & Submit opens a public GitHub pull request for Glance's review, after your approval. Once merged, the app becomes available in the catalogue. Do not publish until you have reviewed the app name, author alias, content and applicable fan-content guidelines. Documentation: https://glance-led.dev/docs/publish/submit/
- **Private test without catalog review:** The exported 192×32 PNGs can be displayed individually through GLANCE Setup → Apps → Private Apps → +. Supply the direct HTTP URL for a PNG hosted on a LAN server or approved hosting. The app needs one entry per frame and treats the image and URL as public. Do not use a chat attachment URL or the preview GIF as the device URL. For a full daily-changing private display, the server must update the eight PNGs from the native renderer; it is not already hosted. Documentation: https://glance-led.dev/docs/private-apps/

## Edit or verify content
`content.json` is the human-readable source catalogue (with per-entry references). The matching `DATA` literal in `app.star` is the actual on-device rendering content. When changing content, update both. Titles and chart facts are historical metadata; rankings are historical chart achievements, not live streaming charts. The US/UK release conventions vary by format, so dates are labeled according to the official album catalogue. Trivia and factual summaries are original wording.

## Testing
`test_layout.py` runs the native GDN scene generation across all category settings, 40 days and each documented event date. It checks text glyph support, 192×32 bounds, overlapping text boxes, and exact title preservation. Run it with the SDK environment active (e.g. `python apps/magical-history-tour/test_layout.py`).
Native PNGs were generated locally by the Glance SDK and reviewed at enlarged scale; a representative anniversary and filtered trivia mode were separately rendered. Physical screen test and vendor approval remain outstanding.
