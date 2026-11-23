# Postmortem: +1 Paper Planes (Airplanes), November 2026

Why our paper plane simulator did not take off in its first days, measured against the game that did: "+1 Paper
Plane" (now "[W10] +1 Plane Throw"). Written 2026-11-23, the evening of the day the big update (Worlds 4 and 5,
Thanksgiving) came out, from the Creator Dashboard, Ads Manager, the game's docs and Git history, Roblox's public data,
and Zrzy69's own ad notes. Checked again the same night: every number says where it comes from, and what is a guess
says so.

**Read this first when making the next game, before launch and before buying ads.**

| File | What's in it |
|---|---|
| [our-numbers.md](our-numbers.md) | Every number from our Creator Dashboard and Ads Manager (2026-11-23): sources, funnel, retention, playtime, ages, money, ads, the Kids/Select count hour by hour |
| [the-leader.md](the-leader.md) | The game that worked, "+1 Plane Throw": its timeline, badge funnel, passes, codes, name tags, thumbnails |
| [side-by-side.md](side-by-side.md) | The two games in one table, row by row |
| [what-changed-17-to-23-nov.md](what-changed-17-to-23-nov.md) | Everything we changed from "we're ready" (17.11) to today, day by day, and who each change helped |
| [launch-checklist.md](launch-checklist.md) | What we do differently next time: a launch checklist for a simulator |
| [platform/ads-what-we-learned.md](../../platform/ads-what-we-learned.md) | How Roblox ads really behave: billing, pacing, the learning phase, reporting delays, creatives (Zrzy69's notes) |

---

## The game in one paragraph

A Roblox "+1" simulator about throwing paper planes, made by Jakub, Zrzy69 and Vojta with Claude from 2026-11-02.
Owned by the ZAZR group, universe 10774392663. Public on Friday 2026-11-20 with 3 worlds, 34 planes, pets, eggs, items,
3 bosses with their own arenas and cutscenes, rebirths, time rewards, a wheel, leaderboards and a PERFECT streak.
About 50,000 lines of Luau in the live game, and about 25,000 lines added in the update folder 3 days later.

## The result after 3 days public

- **2,173 visits, 10 favourites, 7 likes.** 3-4 players online when checked. The leader: 5.2 million visits.
- **96% of new players came from paid ads** (1,187 of 1,239). Home brought **0** players (14 views on Home in a week).
- **Players were adults:** 73% of this month's players were 21+ (67% on launch day), 99.7% were 16+, 0.1% under 13.
- **About 25% still playing after 5 minutes.** A new player's session: 5.8 minutes.
- **Day-1 return: 5.2% (Nov 20 players), 1.5% (Nov 21 players).**
- **16% reached the first rebirth, 3.5% reached World 2** (last 7 days). The leader: **about 85% and 36%** of all its
  players (81% and 41% in its last day).
- **740 Robux** from 4 payers (0.31%), most of it from two big spenders.

Three days is early: the leader needed 27 days to reach Roblox's charts. But the numbers already say what's wrong.

---

## Why it didn't take off (most important first)

### 1. Kids couldn't see the game yet, and the ads could only bring players 16+
A new game reaches only age-checked players 16+ until Roblox lets it reach Kids (5-8) and Select (9-15). The owner did
every step (ID, 2-step verification, the questionnaire, the refundable publishing fee) except the last one: **"Reach
100 highly engaged players" (31 of 100 on 2026-11-23 18:00)**. The ads were bought for exactly that: a new game can't
find those players any other way. Roblox counts a player only with enough account age, playtime in the game and a
purchase anywhere on Roblox in the last 60 days (Roblox's docs). Two campaigns ran: a **Plays** one (from launch,
$15 a day, still running on 23.11) and a **"Qualify for Kids & Select"** one (21.11 00:30 to 22.11 about 11:00). For
the same days the Plays ads cost about **3 cents a player**, the Kids & Select ones about **11.5 cents** (2-4 times as
much), and their players didn't stay longer. Overall it took **about $2 of ads per counted player**. Nobody can tell
yet which campaign brought the 31: both ran together at first, and the count updates hours late.
Meanwhile the game could only be shown to 16+ players, mostly adults, and a "+1" simulator with eggs and big numbers is
made for kids 9-15. That probably explains much of the 5-minute drop and the 1-5% day-1 return.
**Lessons:** [ads-for-the-kids-gate](../../lessons/ads-for-the-kids-gate.md),
[compare-ads-fairly](../../lessons/compare-ads-fairly.md).

### 2. Three of four new players left within 5 minutes, before the first rebirth
The leader's first rebirth is the end of its tutorial: **about 85% of its players get it.** Ours came at about 3:00
and **16% got it.** On launch day a new player spawned looking away from the sand, the first throw flew 0 m, two
instructions pointed opposite ways, the first gift came at 10:00, the first boss 0-15 minutes in, and a phone downloaded
every world (27,000 parts, 7,500 meshes) before it could move. All of that was found and fixed on 21.11, **after** real
players showed it (`Airplanes/docs/LAUNCH_FINDINGS.md`). As far as the docs show, nobody had played the first 5 minutes
as a stranger on a real phone before launch, and there was no weekend test with "Exclude from recommendations".
**Lesson:** [launch-measures-the-first-five-minutes](../../lessons/launch-measures-the-first-five-minutes.md).

### 3. Home never picked the game up
Home's ranking learns only from players who came from Home, and judges them by play-through, first-play bounce, days
played and playtime. With 96% ad players, a 75% five-minute drop, 14 Home views in a week and 0 plays from Home, there
was nothing for it to learn from. Search brought 5 players; someone typing "+1 paper plane" probably found the leader
first, since our name, "+1 Paper Planes", was one letter from its name ("+1 Paper Plane") while we built and launched.
Our best ad also used the same kind of three-panel level ladder as its thumbnail. Roblox says it lowers reach for
copied titles or visuals; we didn't see a warning about it, but looking like a copy of a known game doesn't help.

### 4. Lots of game, but most players never saw it
The leader is train, throw, eggs, planes, worlds, rebirth, offline training. That's all, and its early worlds are
short: about 4 in 10 of its players reach World 2. Ours had bosses, items, boxes, cutscenes, a wheel, four
leaderboards, a streak, landmarks, gifts and admin events, and World 2 took over an hour at launch (25 minutes since
21.11). **84% of players never saw a rebirth; 96.5% never saw World 2.** On 23.11, 3 days after launch, we shipped
Worlds 4 and 5. They reach almost nobody yet. In the 6 days from "ready" to today we added about 35,000 lines of code
(both folders together), mostly for the middle and the end of the game.
**Lesson:** [ship-a-small-loop-then-a-world-a-week](../../lessons/ship-a-small-loop-then-a-world-a-week.md).

### 5. No cheap first purchase
The leader's passes: **x2 Power 3 Robux**, x2 Wins 29, Auto Throw 29, a premium training area 79, an "OP" one 499.
Ours: Auto Throw 129, Power and Wins steps from 49, Robux planes 200-1,199, slots 200, the Starter Pack 99 (since 22.11).
A 3-Robux pass is a first purchase almost anyone with Robux can make. But money is the smallest problem here: few stay
long enough to buy (0.31% paid; ten sales in the first two days, mostly from two big spenders on one server).

### 6. Nothing pulled players back or brought their friends
The leader: **a code list in the description** (new codes with every world: eggs and 15-minute x2 potions), "Like and
favourite the game!", **a badge for every world**, a group of **249,000 members**, offline training, and the newest
world or holiday in the title ("[W5]", "[🎃]", "[W7]", "[W10]"). Ours at launch: no codes, no badges, no
like/favourite line, a group of 62, a group gift (the Golden Kite Fox) and a friend bonus. Favourites per visit: the
leader 2.8%, ours 0.46%. Daily quests and the first event (Thanksgiving) came only with the update of 23.11.

### 7. The page's thumbnails promised things that aren't in the game, and the best ad wasn't on the page
Our 6 page thumbnails on 2026-11-23: Thanksgiving, "1 / 1M / ∞ WINS", a lava monster, "1 MINUTE > 2 HOURS", "LEGENDARY
PLANES" and the Mistlands. "∞ WINS" can't be reached, planes have no rarity ("legendary" is a pet word), and our own
thumbnail brief says the lava monster doesn't match the Fire Gorilla. The Thanksgiving one shows the avatar **wearing a gold crown** (our rule:
no crowns). The best ad, "1 / 50K / 90M WINS" (2.9% clicked), isn't on the page at all. A click that finds a
different game bounces, and Home counts the bounce. The leader shows two simple, true pictures: an avatar throwing a
big red plane, and a level ladder.

### 8. We may have arrived late in the wave (the weakest reason)
The leader was made on 2026-09-26, reached the charts on 2026-10-23 and passed 1,000 players at once on 2026-11-05; the
most anyone recorded at once was 4,873. When we checked (Monday 2026-11-23, US afternoon) it had about 300. We went
public on 2026-11-20. One reading on a weekday afternoon isn't a trend: look at a chart history before trusting this.
What is clear: it kept growing with a world a week, and we had one big update in 3 days.

---

## What helped (keep it)
- **The throw itself works:** at least 87% of players threw, 68% levelled up, 61% bought a plane, 56% got a pet.
- **Friends:** Roblox's conversion rate from seeing the game to playing it was 26% through friends (search 1.7%, Home
  0%). Friend play is the strongest door we have.
- **Players who came back played 26.8 minutes a session**, 4.6 times as long as new ones (5.8). Careful: they are few,
  and the team is among them.
- **Fast fixes from data:** a day after launch the funnel was read in the real order, every cause was found in the
  code, and 13 fixes were tested and merged the same day
  ([onboarding-funnel-counts-later-steps](../../lessons/onboarding-funnel-counts-later-steps.md)).
- **The number-climb ad worked:** "1 / 50K / 90M WINS" was clicked by 2.9% of 75,766 viewers, the best of our seven.
- **Zrzy69 logged the Kids/Select count with the time.** That log is the only way to see what the ads did
  (`our-numbers.md`).

## What to do now in this game (for the owners to decide)
1. **Keep going for the 100 highly engaged players (31 at 23.11 18:00).** Which ad goal brings counted players more
   cheaply is not known: run one goal at a time, 2 days each, and write down the count with the time 2-3 times a day
   ([ads-for-the-kids-gate](../../lessons/ads-for-the-kids-gate.md)). The Plays campaign ends 26.11. Roblox also
   offers an **expedited review** for a separate, refundable 50,000 Robux (Roblox's docs, 2026-11-23); that's money,
   so it's only the owners' choice. Reaching 100 is a chance, not traffic: Roblox then tries the game on small groups
   of younger players and keeps sending them only if they stay. So do step 2 at the same time.
2. **Make the first rebirth the end of the tutorial**, within about 90 seconds, guided step by step. Aim for 60%+ of
   players reaching it (the leader: about 85%). Then World 2 for most players inside 10-15 minutes.
3. **Read one clean week** of the funnel and the 21.11 events (Loaded, First release, Boss left, Robux offer seen) from
   2026-11-24, so the old and new builds don't mix.
4. **Badges:** Welcome, First Rebirth, one per world (5 free a day). Players like them, and they're how anyone can see a
   game's funnel (see `tools/rival-stats`).
5. **Codes in the description**, new ones with every update (an egg, a 15-minute x2), and "Like and favourite!" in it.
6. **A tiny first purchase** (3-29 Robux), like the leader's x2 Power at 3.
7. **One small world a week** with a "[W6]"-style tag in the title, instead of big drops.
8. **Thumbnails that are true:** remake the Thanksgiving one without the crown; replace "∞ WINS" and "LEGENDARY PLANES";
   put the best ad ("1 / 50K / 90M WINS") on the page. Ads show what a new player gets (World 1, a free event pet), not
   Worlds 4-5. **Fix the description:** it still says "3 different worlds" and "bosses every 15 minutes".
9. **Pause end-game work** (World 6, new bosses) until the first 10 minutes keep players.

## How this was found
- Our numbers: Creator Dashboard (Retention, Engagement, Acquisition, Demographics, Funnels, Monetization, Launch health,
  Manage audience) and Ads Manager, read 2026-11-23 between 20:00 and 23:30 CET. Details and how to read them again:
  [our-numbers.md](our-numbers.md).
- Zrzy69's notes (with his Claude, 2026-11-23): the ad numbers for the same finished days, the Kids/Select count hour
  by hour, launch-day ages and countries, the sales, billing and pacing:
  [platform/ads-what-we-learned.md](../../platform/ads-what-we-learned.md).
- Roblox's docs, read 2026-11-23: the Kids/Select rules (100 highly engaged players in 60 days, the 50,000 Robux
  expedited review) and Ads Manager (goals, reporting delays, billing).
- The leader: Roblox's public web data read with [tools/rival-stats](../../tools/rival-stats/) (badges, passes, visits,
  votes, group), newtoplay.com's chart history, code guides (mrguider, urgametips, ggrecon), its two thumbnails and icon.
  We could not play it or see its private analytics.
- Our history: `git log` of `Zrzy69/Airplanes` and `Zrzy69/Airplanes-Updates` from 2026-11-17, `docs/LAUNCH_FINDINGS.md`,
  `docs/ANALYTICS.md`, `docs/LAUNCH.md`, `docs/thumbnails/THUMBNAIL_BRIEF.md`.
- Claude got the ad comparison wrong twice on the same night before Zrzy69's notes set it straight:
  [compare-ads-fairly](../../lessons/compare-ads-fairly.md).
