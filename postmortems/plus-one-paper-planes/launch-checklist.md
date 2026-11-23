# Launch checklist for a simulator (what +1 Paper Planes taught us)

Go through it before setting a release date, and again before pressing Make public. **Bold items block the launch.**
The numbers to beat come from the leader of our genre ([the-leader.md](the-leader.md)).

## 1. Before building: is the genre still growing?
- [ ] Run `tools/rival-stats/rival-stats.ps1` on the 2-3 biggest games of the genre: the badge funnel, the passes and
      prices, how often a new world comes (badge dates). For players online, use a chart history site (RoMonitor Stats,
      newtoplay), not one reading.
- [ ] If the leader is clearly shrinking, plan to launch in weeks, not months, or pick a different idea.
- [ ] Have a person play the leader for 15 minutes with a stopwatch: seconds to the first action, the first reward, the
      first rebirth, the second world; every pop-up and price. That's the bar for our first 15 minutes.
- [ ] Search Roblox for our name. **Nothing within a letter or two of a bigger game** (ours, "+1 Paper Planes", was one
      letter from "+1 Paper Plane", so searchers probably found that game first).

## 2. The audience gate (Roblox shows a new game only to players 16+)
- [ ] **The owner's ID check, 2-step verification, the content questionnaire and the publishing fee (or 2+ months of
      Roblox Plus/Premium): done in week 1**, not launch week.
- [ ] **A plan for "Reach 100 highly engaged players"** (Roblox's docs: 100 unique plays by highly engaged, age-checked
      players in 60 days; the count is on Creator Hub > the experience > Manage audience). Highly engaged = enough
      account age, playtime in our game and a purchase anywhere on Roblox in the last 60 days. Until it's done, the
      game is shown only to players 16+.
- [ ] **Ads are how to get them.** Ours: about $2 of ads per counted player. Per player, the "Qualify for Kids & Select"
      goal cost 2-4 times as much as Plays for the same days, and which one counts more players per dollar isn't
      known: run one goal at a time, 2 days each ([ads-for-the-kids-gate](../../lessons/ads-for-the-kids-gate.md)).
      The Kids & Select campaign stops by itself at 100.
- [ ] **Log the count with the date and time, 2-3 times a day, and what was running.** It's the only way to see what
      the ads did. Compare ads only over the same finished days ([compare-ads-fairly](../../lessons/compare-ads-fairly.md)).
- [ ] **The first 5 minutes fixed before the ads** (section 3): a player needs playtime to count, so the longer players
      stay, the fewer ad players it takes. Add friends and family 16+ who really play.
- [ ] Write down every ad's goal, budget and dates next to its results. How ads behave (billing, pacing, the learning
      phase): [platform/ads-what-we-learned.md](../../platform/ads-what-we-learned.md).

## 3. The first 5 minutes (the part that decides everything)
- [ ] **Played as a stranger**: a fresh save, not an owner account (owners get free passes and the group pet), on a
      real phone over Wi-Fi, by someone who has never seen the game.
- [ ] **Timed** with a scripted new player (`lessons/time-the-first-minutes.md`): the first action in under 10 s, the
      first reward and the first upgrade in the first minute, something new every minute.
- [ ] **The first big reset (rebirth) is the end of the tutorial**, guided, in about 90 seconds. The leader: about 85%
      of its players rebirth. Ours at about 3:00: 16%.
- [ ] **The second world is minutes away** for an average player (the leader: about 4 in 10 of its players reach World
      2). Depth comes as more short worlds, not as one long one.
- [ ] One instruction at a time, pointing where the player is already looking (our spawn faced away from the sand).
- [ ] A small first download: StreamingEnabled, or worlds and models that load on demand (ours sent 27,000 parts and
      7,500 meshes before a phone could move).
- [ ] **A weekend public test with "Exclude from recommendations"** before the real launch: read the 5-minute retention,
      the new-player session time, D1 and the funnel (in the real order: `lessons/onboarding-funnel-counts-later-steps.md`).
      Our launch numbers to beat: about 25% still playing at 5 minutes, 5.8-minute sessions, 1.5-5% D1.

## 4. Pull-back, built in from day 1 (all cheap)
- [ ] **Badges**: Welcome, First Rebirth, one per world (5 free a day, so make them over a couple of days). They also
      show anyone the game's funnel.
- [ ] **Codes** in the description (2-3 at launch, new ones with every update): an egg, a 15-minute x2.
- [ ] **"Like and favourite the game!"** in the description.
- [ ] Offline progress (the leader: "Keep training while you're offline!"), a daily reward or quests, a group gift.
- [ ] Friend play: a friend bonus and invite rewards (friends were our best door: Roblox's conversion rate through
      friends was 26%, through search 1.7%).

## 5. Money
- [ ] **A tiny first purchase**: the leader's x2 Power costs 3 Robux, Auto Throw 29. The first purchase is the hard one.
- [ ] Bigger items later in the ladder; nothing random in a pack; every rule in `platform/offers-and-starter-packs.md`.
- [ ] Money is the last problem: few pay in a game they leave after 5 minutes.

## 6. The page
- [ ] 2-5 thumbnails that show **only what is in the game** (no "∞", no rarity we don't use, no creature that doesn't
      match ours), one idea each, bright, cartoon, the bottom clear. **No crowns** (our Thanksgiving one had one).
- [ ] The best ad picture is on the page too (ours, "1 / 50K / 90M WINS", wasn't).
- [ ] Ads show what a new player gets (World 1, a free event pet), not late content.
- [ ] The description matches the build of today (ours still said "3 worlds" after the update gave 5).
- [ ] A tag for the newest world or the holiday in front of a name that stays the same ("[W7] +1 ..."), one tag at a
      time and only for what is live.
- [ ] Don't copy the leader's look so closely that players think we are it.

## 7. Launch week
- [ ] **Freeze new end-game content.** Work only on what the funnel says: the first minutes.
- [ ] Day 1, 3 and 7: read where players came from, their ages, the 5-minute retention, the new-player session, D1, the
      first-rebirth %, the second-world %, the payer %, and the Kids/Select count. Write them in the game's docs with
      the date and time.
- [ ] Ship small updates often (a world a week), each with new codes and a new title tag. Not two worlds at once on day 3.
