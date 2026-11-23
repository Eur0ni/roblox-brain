# Postmortem: +1 Paper Planes (Airplanes), November 2026

Why our paper plane simulator did not take off in its first days, measured against the game that did: "+1 Paper
Plane" (now "[W10] +1 Plane Throw"). Written 2026-11-23, the evening of the day the big update (Worlds 4
and 5, Thanksgiving) came out, from the Creator Dashboard, the game's docs and Git history, and Roblox's public data.

**Read this first when making the next game, before launch and before buying ads.**

| File | What's in it |
|---|---|
| [our-numbers.md](our-numbers.md) | Every number from our Creator Dashboard (2026-11-23): sources, funnel, retention, playtime, ages, money, ads |
| [the-leader.md](the-leader.md) | The game that worked, "+1 Plane Throw": its timeline, badge funnel, passes, codes, name tags, thumbnails |
| [side-by-side.md](side-by-side.md) | The two games in one table, row by row |
| [what-changed-17-to-23-nov.md](what-changed-17-to-23-nov.md) | Everything we changed from "we're ready" (17.11) to today, day by day, and who each change helped |
| [launch-checklist.md](launch-checklist.md) | What we do differently next time: a launch checklist for a simulator |

---

## The game in one paragraph

A Roblox "+1" simulator about throwing paper planes, made by Jakub, Zrzy69 and Vojta with Claude from 2026-11-02.
Owned by the ZAZR group, universe 10774392663. Public on Friday 2026-11-20 with 3 worlds, 34 planes, pets, eggs, items,
3 bosses with their own arenas and cutscenes, rebirths, time rewards, a wheel, leaderboards and a PERFECT streak.
About 50,000 lines of Luau in the live game, and about 25,000 more in the update folder 3 days later.

## The result after 3 days public

- **2,173 visits, 10 favourites, 7 likes.** About 3 players online at a time. The leader: 5.2 million visits.
- **96% of new players came from paid ads** (1,187 of 1,239). Home recommendations brought **0**.
- **73% of players were adults (21+), 99.7% were 16+.** Under 13: 0.1%.
- **25% still playing after 5 minutes.** A new player's session: 5.8 minutes.
- **Day-1 return: 5.2% (Nov 20 players), 1.5% (Nov 21 players).**
- **16% reached the first rebirth, 3.5% reached World 2** (last 7 days). The leader: **81%** and **41%**.
- **740 Robux** from 4 payers (0.31%).

Three days is early: the leader needed 27 days to reach Roblox's charts. But the numbers already say what's wrong.

---

## Why it didn't take off (most important first)

### 1. Kids couldn't see the game yet, and few ad players counted toward opening it to them
A new game reaches only age-checked players 16+ until Roblox lets it reach Kids (5-8) and Select (9-15). The owner did
every step (ID, 2-step verification, the questionnaire, the refundable fee) except the last one: **"Reach 100 highly
engaged players" (31 of 100 on 2026-11-23)**. The ads were bought for exactly that: a new game can't find those
players any other way. But **only 31 of our 1,239 players counted.** A player counts only if they're an age-checked
16+ account with real playtime and a purchase anywhere on Roblox in the last 60 days, and 3 of 4 of ours left within
5 minutes. Meanwhile the game could only be shown to 16+ players: 73% of ours were 21 or older. A "+1" simulator with
eggs and big numbers is made for kids 9-15, so most of them tried it and left, which explains much of the 5-minute
drop and the 1-5% day-1 return. Two campaigns ran: a **Plays** one (from launch, $15 a day, still running on 23.11: $0.080 a
play) and a **"Qualify for Kids & Select"** one (21.11 00:30 to 22.11 about 11:00: $0.115 a play). Zrzy69's timed log
of the count (9, 15, 19, 26, 27, 31 from 21.11 to 23.11) shows it rose just as fast after Kids & Select was paused:
the plain Plays ads bring about 10 counted players a day, about $1.50 each.
**Lesson:** [ads-for-the-kids-gate](../../lessons/ads-for-the-kids-gate.md).

### 2. Three of four new players left within 5 minutes, before the first rebirth
The leader's first rebirth is the end of its tutorial: **81-85% of its players get it.** Ours came at about 3:00 and
**16% got it.** On launch day a new player spawned looking away from the sand, the first throw flew 0 m, two
instructions pointed opposite ways, the first gift came at 10:00, the first boss 0-15 minutes in, and a phone downloaded
every world (27,000 parts, 7,500 meshes) before it could move. All of that was found and fixed on 21.11, **after** real
players showed it (`Airplanes/docs/LAUNCH_FINDINGS.md`). Nobody had played the first 5 minutes as a stranger on a phone
before launch, and there was no weekend test with "Exclude from recommendations".
**Lesson:** [launch-measures-the-first-five-minutes](../../lessons/launch-measures-the-first-five-minutes.md).

### 3. Home never picked the game up
Home's ranking learns only from players who came from Home, and judges them by play-through, first-play bounce, days
played and playtime. With 96% ad players, a 75% five-minute drop and 0 plays from Home, there was nothing good for it to
learn. Search brought 5 players: anyone who typed "+1 paper plane" found the leader first. Our name, "+1 Paper Planes",
was one letter from its name ("+1 Paper Plane") while we built and launched, and our best ad used its three-panel
level ladder (ours: "1 > 50K > 99M"). Roblox says it
lowers reach for copied titles or visuals; we saw no banner about it, but it doesn't help to look like a copy of the
game players already know.

### 4. Lots of game, but most players never saw it
The leader is train, throw, eggs, planes, worlds, rebirth, offline training. That's all, and every world is short:
41% of today's new players reach World 2. Ours had bosses, items, boxes, cutscenes, a wheel, four leaderboards, a
streak, landmarks, gifts and admin events, and World 2 took over an hour at launch (25 minutes since 21.11). **84% of
players never saw a rebirth; 96.5% never saw World 2.** On 23.11, 3 days after launch, we shipped Worlds 4 and 5. They
reach almost nobody yet. In the 6 days from "ready" to today we added about 35,000 lines of code (both folders
together), mostly for the middle and the end of the game.
**Lesson:** [ship-a-small-loop-then-a-world-a-week](../../lessons/ship-a-small-loop-then-a-world-a-week.md).

### 5. No cheap first purchase
The leader's passes: **x2 Power 3 Robux**, x2 Wins 29, Auto Throw 29, a premium training area 79, an "OP" one 499.
Ours: Auto Throw 129, Power and Wins steps from 49, Robux planes 200-1,199, slots 200, the Starter Pack 99 (since 22.11).
A 3-Robux pass is a first purchase almost anyone with Robux makes, and a player who paid once pays again. But money is
the smallest problem here: nobody stays long enough to buy (0.31% paid), and adults with no reason to stay won't.

### 6. Nothing pulled players back or brought their friends
The leader: **a code list in the description** (new codes with every world: eggs and 15-minute x2 potions), "Like and
favourite the game!", **a badge for every world**, a group of **249,000 members**, offline training, and a new world in
the title every week ("[W5]", "[🎃]", "[W7]", "[W10]"). Ours at launch: no codes, no badges, no like/favourite ask, a
group of 62, a group gift (the Golden Kite Fox) and a friend bonus. Favourites per visit: the leader 2.8%, ours 0.46%.
Daily quests and the first event (Thanksgiving) came only with the update of 23.11.

### 7. Thumbnails promised things the game doesn't have
Of our 6 page thumbnails (the same 6 pictures as the ads): a lava golem (our lava boss is a gorilla), a spooky monster
gate (no such world), "∞ WINS" (can't be reached), "LEGENDARY PLANES" (planes have no rarity) and a "1 MINUTE >
2 HOURS" promise. The new Thanksgiving thumbnail shows the avatar **wearing a gold crown** (our rule: no crowns).
A click that finds a different game bounces, and Home counts the bounce. The leader shows two simple, true pictures: an
avatar throwing a big red plane, and the level ladder.

### 8. We arrived late in the wave
"+1" throwing games had their moment in October and early November. The leader was made on 2026-09-26, reached the
charts on 2026-10-23 and passed 1,000 players at once on 2026-11-05; the most anyone recorded at once was 4,873. On
2026-11-23 it had about 300. We went public on 2026-11-20, when even the leader was past its best. Weekly worlds kept it alive; we had one big
update in 3 days.

---

## What helped (keep it)
- **The throw itself works:** 87% of players threw, 68% levelled up, 61% bought a plane, 56% got a pet.
- **Friends:** 26% of the people who saw the game through a friend pressed Play (through search: 1.7%; through Home:
  0%). Friend play is the strongest door we have.
- **Players who came back played 26.8 minutes a session**, 4.6 times as long as new ones (5.8). Careful: they are few
  (about 2 a day) and include the team.
- **Fast fixes from data:** a day after launch the funnel was read in the real order, every cause was found in the code,
  and 13 fixes were tested and merged the same day. That routine is worth keeping
  ([onboarding-funnel-counts-later-steps](../../lessons/onboarding-funnel-counts-later-steps.md)).
- **The best ad worked:** "1 / 50K / 99M" got a 2.7% click rate on 60,510 views.

## What to do now in this game (for the owners to decide)
1. **Keep going for the 100 highly engaged players (31 now), with ads that find them.** "Highly engaged" = an
   age-checked 16+ real account with real playtime and a purchase anywhere on Roblox in the last 60 days. The Plays
   campaign alone brings about 10 a day (about $1.50 each; Kids & Select added nothing visible), so keep it: at that
   pace the last 69 take about 7 days, and it ends 26.11, so it needs a few more days (about $108 in all at $15 a
   day; the owners' call). Keep logging the count with the time. Do step 2
   alongside it: the longer players stay, the more of them count. Roblox also offers a refundable fee to speed
   up the review: that's money, so it's only the owners' choice.
2. **Make the first rebirth the end of the tutorial**, within about 90 seconds, guided step by step. Aim for 60%+ of
   players reaching it (the leader: 81%). Then World 2 for most players inside 10-15 minutes.
3. **Read one clean week** of the funnel and the 21.11 events (Loaded, First release, Boss left, Robux offer seen) from
   2026-11-24, so the old and new builds don't mix.
4. **Badges:** Welcome, First Rebirth, one per world (5 free a day). Players like them, and they're how anyone can see a
   game's funnel (see `tools/rival-stats`).
5. **Codes in the description**, new ones with every update (an egg, a 15-minute x2), and "Like and favourite!" in it.
6. **A tiny first purchase** (3-29 Robux), like the leader's x2 Power at 3.
7. **One small world a week** with a "[W6]"-style tag in the title, instead of big drops.
8. **Thumbnails that are true:** remake the Thanksgiving one without the crown; replace the golem, the monster gate and
   the "∞ WINS" one. **Fix the description:** it still says "3 different worlds" and "bosses every 15 minutes".
9. **Pause end-game work** (World 6, new bosses) until the first 10 minutes keep players.

## How this was found
- Our numbers: Creator Dashboard (Retention, Engagement, Acquisition, Demographics, Funnels, Monetization, Launch health,
  Manage audience), read 2026-11-23 between 20:00 and 21:00 CET. Details and how to read them again: [our-numbers.md](our-numbers.md).
- The leader: Roblox's public web data read with [tools/rival-stats](../../tools/rival-stats/) (badges, passes, visits,
  votes, group), newtoplay.com's chart history, code guides (mrguider, urgametips, ggrecon), its two thumbnails and icon.
  We could not play it or see its private analytics.
- Our history: `git log` of `Zrzy69/Airplanes` and `Zrzy69/Airplanes-Updates` from 2026-11-17, `docs/LAUNCH_FINDINGS.md`,
  `docs/ANALYTICS.md`, `docs/LAUNCH.md`, `docs/thumbnails/THUMBNAIL_BRIEF.md` (the ad results).
