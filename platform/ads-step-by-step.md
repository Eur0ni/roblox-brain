# Ads step by step: test thumbnails for $10, then one long campaign

**Source:** CallMeDogey, "How To Advertise Your Roblox Games" (YouTube, 2026-11-21, https://youtu.be/59tHOudTZdw),
watched 2026-11-23. **One developer's method, not Roblox's docs.** He says several of his games passed 1M visits on
under $200 of ads each, and one got about 300k visits from $5. Forge AI (forgegui.com) sponsors the video and about a
quarter of it is ads for it; we make thumbnails with Gemini ([templates/thumbnail-gfx-prompt.md](../templates/thumbnail-gfx-prompt.md)),
which does the same job. Ads cost money: only the owners run them ([zero-spend-on-dashboards](../lessons/zero-spend-on-dashboards.md)).

**The plan in short:** $10 test ads until a thumbnail gets 2%+ CTR (4%+ for a kids' game) → those thumbnails on the
game's page → one Plays campaign on a daily budget for 1-2 weeks (200-300 ad credits, about 10,000 visits) → don't
judge the game by ad players → fix the first minutes.

## The idea
An ad doesn't make a game big. It brings the first plays that get the game into Home's "retrieval"
([discovery-and-launch.md](discovery-and-launch.md) part 2); after that the thumbnail and the game decide. The settings
(goal, audience, how long, how much) matter much less than the thumbnail's click rate.

## 1. Test thumbnails with $10 ads
- Goal **Plays**, audience **untouched**, budget **Lifetime, 10 ad credits ($10 = 10 credits), 2 days**: the least
  Ads Manager allows.
- Read **CTR** (click rate: clicks out of impressions). Aim for **2% or more**; a kids' game can reach **4-5%**. A
  thumbnail near 1% after about 7 credits: stop it and make a new one. His rocket game: three thumbnails at 1.2-1.8%,
  stopped; the next one 2.5%. A kids' game of his: 4.2%, and almost 5%.
- Why it pays: 250k impressions at 4.2% is about 10,500 clicks; at 1% about 2,500. The same money, 4x the players.
- Ads Manager puts most of a campaign's money on the thumbnail it thinks wins (on his screen one got 22,768
  impressions, the other two about 1,300 each). If two thumbnails look close, give each its own $10 campaign.
- The tests alone gave his new game its first ~1,000 visits, and Home began showing it before any big campaign.

## 2. The real campaign
- The winning thumbnails, goal **Plays**, audience untouched, **Daily budget, at least 7 days, 2+ weeks if you can**.
  He says Home now reads 28 days of signals instead of 7, so a long steady campaign beats a short burst. Lifetime
  budgets only for the 2-day tests.
- He usually spends **200-300 ad credits** on a game. A goal: about **10,000 visits from ads**; by then Home usually
  starts recommending the game. A good game gets there sooner, a weak one later.
- **A kids' game:** he splits it **half Plays, half Engagement** ("Qualify for Kids & Select") to open the game to
  under-16s, and thinks Plays alone reach the engaged-player count anyway. **Our launch can't settle it:** both goals
  ran together, and 1,187 ad players gave 31 of the 100 in three days (about $2 of ads each). Whether the gate's own goal does better is not
  proven yet: test the two goals one at a time, 2 days each, and write down how much the count rises
  ([ads-for-the-kids-gate](../lessons/ads-for-the-kids-gate.md)).

## 3. Put the winners on the game's page
The thumbnails that won the tests become the game's own thumbnails (personalization on, 2-5 of them): those are what
Home shows the players it tries the game on. On Home, aim for a **play-through rate of 2%, better 3-4%**. His new
game showed 0.51% from 197 impressions: too few to judge. Keep testing the page's thumbnails as in
[templates/thumbnail-gfx-prompt.md](../templates/thumbnail-gfx-prompt.md) part 4.

## 4. Don't judge the game by ad players
Ad players come from all over Roblox because a thumbnail caught them, so their numbers are low. His game, by where
players came from: **from ads, 3% came back the next day and played about 4.5 minutes; from Home, 11% came back and
played about 7 minutes longer.** Roblox ranks only on Home players ([discovery-and-launch.md](discovery-and-launch.md)
part 2), so read D1, playtime and the funnel **by source** (Analytics → Acquisition), and only take the totals seriously
once most players come from Home.

## 5. The game does the rest
"The better your game is, the less you have to spend." The onboarding funnel shows where new players leave; fix the
first minutes before the big campaign ([launch-measures-the-first-five-minutes](../lessons/launch-measures-the-first-five-minutes.md)).
Another developer puts it as three checks before any ad money: do they click, do they stay, do they come back tomorrow
([the-market-in-late-2026.md](the-market-in-late-2026.md)).

## Next to our own numbers (+1 Paper Planes, 2026-11-20 to 22)
- 3,274 clicks from 120,739 views (Ads Manager, 2026-11-23): **2.7% clicked**, the best picture 2.9%. Over his 2% floor, under the 4-5% a kids' game can reach. A
  round of $10 thumbnail tests first could have bought more players for the same money.
- 1,187 players from ads, and 3 of 4 left within 5 minutes: as he says, ad players' numbers look bad. Read our D1 and
  playtime by source before deciding the game is weak.
- More in [postmortems/plus-one-paper-planes](../postmortems/plus-one-paper-planes/).
