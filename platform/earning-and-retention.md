# Earning and retention: designing for Roblox players

Docs: `production/game-design/*` (core-loops, onboarding, onboarding-techniques, monetization-foundations,
contextual-purchases, subscription-design, liveops-essentials, season-pass-design), `creator-rewards`,
`production/monetization/*` (passes, developer-products, subscriptions, price-optimization, regional-pricing,
paid-random-items, rewarded-video-ads, immersive-ads, roblox-plus), `production/promotion/*` (invite-prompts,
referral-system, experience-notifications, share-links, experience-events).

## 1. Onboarding (the first minutes = D1 retention)
- Three goals: teach the essentials, get to the fun fast, leave them wanting more.
- Low early thresholds so the first level-ups come quickly; free starter items or currency; short, mid and long goals
  always visible; end the first session with a **moment of joy** (a celebration).
- Teach with pictures, not words: bouncing arrows, glowing trails, in-world signs, one highlighted button. Teach a feature
  only when the player first meets it. **Timed hints:** only for players slower than most (most find a button in 10 s:
  highlight it at 11 s, once).
- Kids: younger players like exploring and being with friends more than competing; many don't read; most are on phones
  (mobile first); single-player games struggle.

## 2. How Roblox pays creators (not only purchases)
- **Premium (engagement-based) payouts ended on July 24, 2025.** Replaced by **Creator Rewards**:
  - **Daily Engagement:** 5 Robux per "Active Spender" (spent $9.99+ on Roblox in 60 days) who plays 10+ minutes in a
    day, if yours is one of the first 3 games they launch that day.
  - **Audience Expansion:** 35% of a new (or lapsed) player's first $100 of purchases over 60 days, if they came through
    your **share link**, a direct link or a search for your game's name, and played 10+ min. Needs 100+ average daily
    players for those 60 days and an ID-verified account.
  - Banned: encouraging alt accounts, bots.
- **Roblox Plus:** subscribers get 10-20% off in-game purchases and Roblox pays the difference. Prompt it with
  `MarketplaceService:PromptRobloxSubscriptionPurchase` (check `Player.HasRobloxSubscription`): 250 Robux a month for 3
  months per player who subscribes through your game.
- **Do this:** make daily sessions last 10+ minutes (rewards that run past 10 min), give TikTok/YouTube their own share links.

## 3. Selling (game passes, developer products, subscriptions)
- **Don't:** pay-to-skip timers (unpopular), fake discounts (always "on sale", restarting countdowns, fake low stock),
  pushy words for minors ("GET IT NOW", "LAST CHANCE": use "View item", "Open shop"). Players downvote games whose selling
  they dislike.
- **Tourists** (try many games) want instant-effect items; **locals** (regulars) want long-term value (a season pass).
- **Contextual offers:** the right item at the right moment, with time to finish the purchase screens; never stack
  pop-ups; offer matching pairs together (x2 Power + x2 Wins). **Starter packs, offer windows, bundles, timers and
  honest discounts have their own page:** [offers-and-starter-packs.md](offers-and-starter-packs.md).
- **Prices come from Roblox, never typed in code:** `GetProductInfoAsync(id, Enum.InfoType.GamePass / Product)`,
  `GetDeveloperProductsAsync`. Typed prices are wrong for Roblox Plus subscribers and regional prices. The Dynamic Price
  Check tool in Creator Hub finds hard-coded prices.
- Grant only in `ProcessReceipt` (never `PromptProductPurchaseFinished`); a correct ProcessReceipt also lets Roblox sell
  "Listed" products outside the game.
- **Roblox's Shop button:** turn it on in Creator Hub (off by default). `MarketplaceService:RankProductsAsync` /
  `RecommendTopProductsAsync` give personal picks (once per join: strict limit). Passes priced 50-800 Robux can be
  featured on the Buy Robux page.
- **Subscriptions:** from 49 Robux (or $2.99-14.99 local), you get 70% (local currency: 100% from month 2), one price
  change per 60 days, no tiers that exclude each other.
- **Managed Pricing** (since 2026-06-15, Creator Hub → Monetization → Managed Pricing) joined price optimization and
  regional pricing: new games and new items are in it by default (any item can be taken out). Price tests run by
  themselves at least every 90 days, with a notice 7 days before, only from ~60,000 transactions in 30 days. Regional
  prices are 30-100% of the base price; typed-in prices must be fixed first.
- **Roblox's own discounts** (a test, widened to passes and products on 2026-09-09): Roblox offers some players a
  discount on our items and pays the difference; we earn on the full price. Nothing to set up; the Shop button helps.
- **Free trials for passes** (from 2026-12-02, off unless switched on per pass): one session with the pass, then "Buy".
  Our pass code must not save anything permanent from ownership first (`lessons/pass-free-trials-need-live-checks.md`).

## 4. Paid random items (eggs, crates bought with Robux)
- Show every outcome and its exact % before buying, adding up to 100%; a lone (i) icon isn't enough (needs a "Details"
  or "Info" label). Also covers luck boosts and items bought with Robux-bought currency.
- Where `PolicyService:GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted` is true: offer a free path, a
  fixed shown order, a direct purchase priced at the expected value, hide it, or block it with a message.
- Free boxes need no odds. If trading is ever added, check `IsPaidItemTradingAllowed`.

## 5. Ads inside the game
- **Rewarded video** (6-30 s): the reward must be a dev product worth about 3-10 Robux, never random, always the
  player's choice with the reward shown, never blocking progress. Needs 2,000+ unique visitors a month and an ID-verified
  13+ publisher. API: `AdService:GetAdAvailabilityNowAsync`, `CreateAdRewardFromDevProductId`,
  `ShowRewardedVideoAdAsync`. Simulator target: 13%+ opt in, ~2.8 views a day. Ideas: x2 for 10 min, double offline
  earnings, 10 min auto-play.
- **Immersive ads:** check `AreAdsAllowed` first.

## 6. Friends, invites, notifications
- **Invites:** `SocialService:CanSendGameInviteAsync(player)` (pcall), then `SocialService:PromptGameInvite(player, options)`
  with an `ExperienceInviteOptions` (`PromptMessage`, `InviteUser`, `LaunchData` up to 200 characters). Works from a
  LocalScript.
- **Referrals:** the new player's `Player:GetJoinData().ReferredByPlayerId` (read on the server). Reward **both** players.
  Creator Hub → Engagement → Referral Rewards shows a reward banner (one at a time).
- **Experience notifications:** only players 13+ who opted in. `ExperienceNotificationService:CanPromptOptInAsync()` then
  `PromptOptIn()` (at most once per 30 days). Send through Open Cloud `POST /cloud/v2/users/{id}/notifications`. 1 per
  player per day, 99 characters, the game needs 100+ visits. Personal and actionable ("Your box is ready!"), never ads,
  never required to play.
  **How it's wired (Airplanes, 2026-11-24, `server/Notifications.luau`):** the texts are notification strings made in
  Creator Hub (Engagement > Notifications); the code sends their asset id as `payload.messageId` with
  `source.universe = "universes/" .. game.GameId`, `type = "MOMENT"`, from a game server with `HttpService:RequestAsync`
  and the API key from the experience's Secrets (`HttpService:GetSecret`, used as the `x-api-key` header; HTTP requests
  must be allowed). Roblox's own "Open Cloud" Creator Store module does the same. **There is no "send later":** a timed
  notice ("your offline Power is full") needs a running server at that moment: keep due times in a MemoryStore sorted
  map (sort key = due time) and let every server send the due ones each minute; with few players some come late or
  never. Prompt the opt-in after a good moment (a first rebirth), and only once the strings exist (a wasted prompt waits
  30 days). Keep it behind an On switch and never send from Studio.
- **Offline earnings** (the leading +1 game has offline training): pay a share of the player's own AFK rate for the time
  since their last save (`lastOnline`), capped (8 h, and never past what their current level cap needs, so the rebirth
  stays theirs), held in the save until a "Welcome back!" window's Claim; limit it to the worlds whose pace you're willing
  to change. Tell new players in their first session that it exists.
- Also: `SocialService:PromptLinkSharingAsync` (server), `CaptureService` screenshots + `PromptShareCapture` after a big
  moment, `GroupService:PromptJoinAsync(groupId)` for a group gift, `SocialService:PromptFeedbackSubmissionAsync`.
- Ready-made: the "Engagement Rewards" package (time and daily-streak rewards).
- No in-game "favorite this game" prompt exists (`PromptSetFavorite` is for avatar items).

## 7. Live ops
- New content every 2 weeks to a month, built on existing systems (new pets, planes, maps), under 3 weeks of work each,
  one theme per update, added at the **end** of progression so top players get something.
- Events get their own currency and shop, so the main economy stays safe.
- Season pass: about a month, a week's break between seasons, free and premium tracks, a final reward retired after.
- Experience Events: up to 10; RSVP in game with `SocialService:PromptRsvpToEventAsync(eventId)`
  (`GetUpcomingExperienceEventsAsync` for ids).
