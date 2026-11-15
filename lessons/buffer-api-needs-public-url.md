# Posting videos through Buffer's API: a public address, ten waiting posts, an owner's declaration

**What happened:** Airplanes (2026-11-15) scheduled its short videos on TikTok, Instagram and YouTube through
Buffer's API (GraphQL at api.buffer.com, a personal API key; docs: developers.buffer.com/llms.txt).

**What to know:**
- **No upload**: a video is passed as a public https address that Buffer fetches when the post goes out. A public
  GitHub repository with GitHub Pages switched on serves `video/mp4` at a stable address
  (`gh api -X POST repos/<owner>/<repo>/pages -f "source[branch]=main" -f "source[path]=/"`). Ask before making
  anything public.
- **The free plan holds 10 scheduled posts per channel** ("Scheduled posts limit reached"): schedule the first ten,
  top up as posts go out, and give the owner a calendar reminder.
- YouTube needs a title, a `categoryId` (20 = Gaming) and **made for kids: yes or no**. That is the channel owner's
  legal declaration: ask, don't pick.
- Instagram: `metadata: { instagram: { type: reel, shouldShareToFeed: true } }`. Times are UTC.
- The key lives in a git-ignored file (`*.token`); read it in the script, never print it. If the owner pastes it into
  the chat, save it, don't repeat it, and tell them they can make a new one.
- Keep a file of what was scheduled, so running the tool twice never posts twice.
- A trending in-app sound can't be added through Buffer: the music has to be in the file, so it must be royalty-free.

**Rule:** nothing is posted or scheduled without the owner's yes for that step; check with a read-only query first.
