# Discovery and launch: how players find a game

Docs: `production/discovery`, `discovery-faq`, `production/publishing/kids-and-select`, `publish-games-and-places`,
`thumbnails`, `experience-icons`, `experience-genres`, `production/promotion/content-maturity`, `ads-manager`,
`search-ads`, `experience-events`, `production/localization/automatic-translations`, `production/analytics/acquisition`.

## 1. The Kids and Select gate (read first for any kids' game)
- A newly released game reaches **only age-checked players 16+**.
- Roblox Kids = ages 5-8, Roblox Select = 9-15. To reach them, the game's **owner** needs:
  1. ID verification (a face age check if under 18) and 2-Step Verification.
  2. The full **Maturity & Compliance questionnaire** with a Minimal or Mild result. Moderate reaches Select and 16+ only.
     Without it, the game is restricted for everyone.
  3. 2 months of Roblox Plus/Premium, **or** a refundable 1,000 Robux fee.
  4. An evaluation: **100 unique plays by highly engaged, age-checked players within 60 days** (Roblox's docs on
     2026-11-23; they said 250 on 2026-11-12). Highly engaged = enough account age, playtime in the game and a purchase
     anywhere on Roblox in the last 60 days; "evaluated hourly". Plus a safety review. Progress: Creator Hub > the game >
     **Manage audience**. A separate **expedited review** costs a refundable 50,000 Robux (docs, 2026-11-23).
- Questionnaire tips: answer for the most extreme content. Creepy NPCs or ominous music = mild fear; bodies vanishing at
  0 health = mild violence. Declare paid random items (eggs, crates) and confirm the game respects
  `PolicyService` `ArePaidRandomItemsRestricted`. Retake it whenever an update changes an answer.
- **Do this:** the owner does the ID check, 2FA and fee early; plan the first weeks around the 100 engaged players
  (Ads Manager's "Qualify for Kids and Select" goal looks for exactly them and stops by itself at the threshold).
- **Ads are how a new game reaches the gate, but only engaged players who stay count.** +1 Paper Planes ran ads at
  launch for it: 31 counted from 1,239 players in 3 days, about $2 of ads each; 73% were 21+ and most left in minutes.
  Log the count with the time, test one ad goal at a time, and fix the first minutes before the ads
  (`lessons/ads-for-the-kids-gate.md`, [ads-what-we-learned.md](ads-what-we-learned.md)).

## 2. How Home recommends games
- "Recommended for You" has two steps: **retrieval** (needs just a few plays from anywhere: ads, search, friends, links)
  and **ranking** (uses only players who came organically from Recommended for You).
- Most important signals: **play-through rate** (impressions → plays), **first-play bounce** (left within 60 s, or
  61-180 s: bad), **play days per player** (D1, D2-7, D8-28), **playtime per player** (capped at 60 min a day).
- Next: days played **with friends** (joins, invites, private servers), qualified sessions, days with spending, Robux
  spent per player.
- All are per-player averages: small games aren't punished. New games get signals at once and are retested daily; no
  penalty for a weak start. After an update Roblox "explores" new players and "expands" if they stay.
- Genre isn't a ranking signal, but a wrong genre brings players who bounce.
- Ads don't hurt ranking, but ad players don't count for Recommended for You (its impressions can dip while players rise).
- **Reduced reach** for: giveaway or "Robux!" titles, pictures or text that don't match the game, copied titles or
  visuals, keyword spam. A Creator Dashboard banner says if you're affected.
- **Do this:** a great first 60 seconds (one clear first action, a reward right away), reasons to come back on day 2 and
  later, and friend play (invites, private servers).

## 3. Thumbnails and icons
- **A custom thumbnail is required** to appear in Home recommendations.
- Thumbnails: 16:9, 1920x1080, under 3 MB, up to 10. Keep the bottom clear (the player count covers it). Video thumbnails
  (3 uploads a month): real gameplay, no voice-over, no music with lyrics, no "free UGC" claims.
- **Thumbnail personalization:** turn on 2-5 Home thumbnails; each is tried on random players, then each player group
  gets the one that works best for it. +8.5% qualified play-through on average (up to +50%). The Thumbnail Performance
  table (impressions, qualified plays, playtime, PTR, winning group) fills in after a few hours. Keep several active;
  make new ones with each big update, then leave them alone.
- Icon: 512x512, must still read at 150x150. No A/B testing for icons.
- **Do this:** 4-5 clearly different thumbnails at launch (the core action, a boss, a world, pets), personalization on.
- **The look:** cartoon, like the popular simulator thumbnails, not in-game renders; see
  [thumbnails-cartoon-not-renders](../lessons/thumbnails-cartoon-not-renders.md). A cinematic "GFX action" type to test
  against them, with the testing routine (2-5 active, about 7 days between changes, keep the winner, mix types):
  [templates/thumbnail-gfx-prompt.md](../templates/thumbnail-gfx-prompt.md).

## 4. The game's page
- Name: keep it stable (renaming loses search), no repeated words, at most 1-2 emoji.
- Description: say what the game is in the first sentence; honest keywords, no keyword lists.
- Genre and subgenre: can change only once every 3 months (a simulator: Simulation → Incremental Simulator).
- **Automatic translation:** Localization → Settings → turn on text capture and "Use Translated Content", pick languages.
  Names, descriptions and in-game text get translated; search understands every supported language.

## 5. Ads (Ads Manager)
- Campaigns show on Home ("Sponsored") and in search. Goals (docs, 2026-11-23): **Plays** (the most players),
  **Qualify for Kids and Select** (highly engaged age-checked players whose sessions count toward the Kids/Select
  threshold; stops by itself once reached; older notes called it Engagement), (limited) **Earnings**.
- +1 Paper Planes, same finished days: Plays about 3 cents a player, Qualify for Kids and Select about 11.5 cents (2-4
  times as much), its players no longer in the game. Whether it counts more players per dollar isn't proven: run one
  goal at a time ([ads-what-we-learned.md](ads-what-we-learned.md)).
- Bidding is automatic: set a daily or lifetime budget. Up to 10 thumbnails per campaign, compared for you.
- Ad credits: by card (18+) or from Robux (13+). Review takes about 24 h, then a 24 h "Learning" phase; plays show within
  48 h. Watch impressions, CTR, plays, **cost per play**, playtime, earnings.
- Ad links can carry launch data (`Player:GetJoinData()`) for a welcome reward.
- **How to spend it, step by step** (test thumbnails with $10 ads first, then one long daily campaign):
  [ads-step-by-step.md](ads-step-by-step.md).

## 6. Launch and updates
- Before release: invite up to 10 testers. Then a **weekend public test** with "Exclude from recommendations" on, to
  measure D1 and session time before the real launch.
- Updates: small ones every 1-2 weeks, big ones every 2-3 months. **Update announcements**: 60 characters, once every 3
  days (they reach under-13s who opted in). Restart servers with "Restart only outdated servers".
- **Experience Events:** up to 10 at a time, with a thumbnail and "Notify me". 1,000 sign-ups within 7 days gets onto the
  Trending Events chart. Submit 7+ days ahead for Off-Platform Featuring.
- Badges: 5 free a day, then 100 Robux each. No docs say badges help discovery.
- Experience notifications reach only players 13+ who opted in, and need 100 visits first.
