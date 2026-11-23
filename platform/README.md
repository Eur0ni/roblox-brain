# The Roblox platform: what Roblox itself teaches creators

Notes from Roblox's official creator docs (create.roblox.com/docs, the Creator Hub "learn" material), read in full on
2026-11-12 for Airplanes. These are facts about Roblox, true for every game. Re-check numbers that look old: Roblox
changes programs often (Premium payouts ended in 2025, for example). Tip: any docs page has a plain version if you
add `.md` to its address, and `https://create.roblox.com/docs/llms.txt` lists them all.

| File | Read it when |
|---|---|
| [analytics.md](analytics.md) | adding funnels, economy and custom events; reading the dashboard and benchmarks; A/B tests |
| [discovery-and-launch.md](discovery-and-launch.md) | before launch: how Roblox recommends games, the Kids/Select gate, thumbnails, ads, the questionnaire |
| [earning-and-retention.md](earning-and-retention.md) | designing onboarding, rewards, Robux items, invites, notifications, events and updates |
| [offers-and-starter-packs.md](offers-and-starter-packs.md) | a starter pack, an offer window (pop-up), a bundle, a sale or timer, a pass free trial; what makes a deal honest (read 2026-11-22) |
| [ads-step-by-step.md](ads-step-by-step.md) | before paying for ads: $10 thumbnail tests (2%+ CTR, 4%+ for kids), then one daily-budget Plays campaign for 1-2 weeks; why ad players' numbers look bad (a developer's method from a video, 2026-11-23, not Roblox's docs) |

**The five things that matter most** (for a kids' game):
1. **A new game reaches only age-checked players 16+.** Reaching Kids (5-8) and Select (9-15) takes the owner's ID check
   and 2FA, the full Maturity & Compliance questionnaire, a refundable fee, and 250 plays from engaged 16+ players in 60
   days (the dashboard asked for 100 in November 2026). Plan the launch around it from day one
   ([discovery-and-launch.md](discovery-and-launch.md)). Ads (the "Qualify for Kids & Select" goal) are how a new game gets there:
   +1 Paper Planes' first 1,239 players gave only 31 ([the postmortem](../postmortems/plus-one-paper-planes/)).
2. **Home recommendations rank on per-player averages:** play-through rate, first-play bounce (leaving in 1-3 min),
   come-back days (D1, D2-7, D8-28), playtime (capped at 60 min a day), days played with friends, spending.
3. **Measure from the first published build:** the onboarding funnel shows where new players quit. Use
   `modules/Analytics` (nothing is sent from Studio, only from a published game's server).
4. **A custom thumbnail is required** to be recommended at all; turn on thumbnail personalization with 2-5 of them.
5. **Kids' monetization rules:** real discounts only, calm button words ("View item", not "BUY NOW"), prices read from
   Roblox (never typed in code), odds shown for anything random bought with Robux.
