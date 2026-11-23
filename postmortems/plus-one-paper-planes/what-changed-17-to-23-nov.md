# What changed from "we're ready" (17.11) to today (23.11)

From `git log` of the live game (`Zrzy69/Airplanes`, folder `RobloxGames/Airplanes`) and the update folder
(`Zrzy69/Airplanes-Updates`, World 4 and later), 2026-11-17 to 2026-11-23.

## What "ready" meant on 17.11
- **The release wipe** was made (branch `gameplay/launch-wipe`, new store names `_v2`; Jakub: "we just need to wipe data
  once before publish"), to merge right before the release publish.
- A **second folder** was opened for World 4 and later: "a fix for players now goes in the first, new work in the second".
- World 1's new lane props were in (Jakub: "its beautiful"). The release was set for **Friday 20.11**.
- Still open on the launch checklist (`Airplanes/docs/LAUNCH.md`): the balancing pass, a two-player test, the sound
  ids, the wipe, the map rebuild, Make public. The phone test was Studio's device view ("was good").
- **Advised in our own docs and not done:** a weekend public test with "Exclude from recommendations" to measure D1 and
  session time first (`docs/ANALYTICS.md` part 4.7); D1 and session time at the middle of similar games before buying
  ads (part 3); plan the first weeks around the Kids/Select engaged players (part 4.1).
- The tests in the docs had been played on the owners' accounts, which have Auto Throw for free and the group pet
  (+60%): as far as the docs show, nobody had felt the first minutes as a stranger (`lessons/test-as-a-new-player-not-an-owner.md`).

## The size of it
- Live game: **36 pull requests, 131 commits**, 10,278 lines added and 753 removed in `src/` and `tools/`. The Luau in
  `src/` went from 219 files / 42,467 lines to 255 files / 50,530 lines.
- Update folder: World 4 (Time Rift, the Chrono Rex, 12 pets, 4 eggs, 5 targets, planes 31-40, a clock tower, catapults),
  World 5 (Music Land, the Maestro Mantis, planes 41-50), daily quests, the Thanksgiving event, the game's own translations (18 languages), worlds that
  load on demand: about 25,000 more lines. Released 2026-11-23 13:00 CET.

## Day by day

Who each change was for: **NEW** = a new player's first 10 minutes. **FEEL** = how every throw looks and sounds.
**LATER** = the middle and end of the game (reached by 16% or fewer). **OWNERS** = the team's own tools. **MONEY** =
Robux offers. **PAGE** = marketing, the page, update hype. **MEASURE** = analytics.

### 17.11 evening to 20.11 afternoon: before the release publish

| Date | Pull request | What | For |
|---|---|---|---|
| 17-18.11 | #170, #171 | Biome gates as models: World 1's 8 gates, then Worlds 2 and 3 | FEEL, LATER |
| 18.11 | #173 | Throw feel: camera zoom and kick while charging, a PERFECT sound, gate chimes and bursts, vibration, the PERFECT streak with flames and milestones | FEEL |
| 18.11 | #174 | NEW BEST STREAK shows once per streak | FEEL |
| 19.11 | #175 | A boss for each world on one 15-minute clock | LATER |
| 19.11 | #178 | Jakub's 19.11 list: new-world tours show the boss arena; a 4th leaderboard (BEST STREAK); World 1's last 3 stages a third cheaper; the Titan's items 30% weaker; World 2 about 2h 10m; landmarks behind each world's targets (twice, v2 in 1-stud bricks); World 2's lane props remade in Blender; walls along the lane sides | LATER |
| 19.11 | #179 | The plane camera: FRONT or SIDE in Settings, a one-time window after 5 minutes; the Throw camera switch removed | FEEL |
| 19.11 | #181 | The BEST STREAK board shows your own best | LATER |
| 20.11 00:49 | #182 | The new-world popup, no popup for a new target, quieter unlock sounds, Auto Throw off when you leave the sand; **the loading screen at sunset with flying planes** | FEEL, NEW |
| 20.11 10:28 | #183 | **The Plane Shop cheapest first**; World 1's target 2 with the first rebirth (3m 20s instead of 6m); the camera 30% further back; the shop in a part per world, the Robux planes in the Store and a PREMIUM part | NEW, MONEY |
| 20.11 11:48 | #184 | A boss fight no longer ends the PERFECT streak | FEEL |
| 20.11 13:10 | #185 | Egg-only models in the egg pop-up and gifts | FEEL |
| 20.11 15:14 | #161 | **The release wipe** merged; the release published | |

**12 feature pull requests in the last 3 days before launch; 1 and a half were for a new player's first minutes.**

### 20.11 after the publish (launch day)

| Time | Pull request | What | For |
|---|---|---|---|
| 15:59 | #186 | An owner's DEV Robux plane stays after leaving | OWNERS |
| 18:10 | #187 | **A faster first load:** boss arenas load only for a fight; the loading screen waits for the sky and the body | NEW |
| 20:39 | #188 | **A free first egg**, cheaper eggs, egg signs, a one-time free pet window | NEW |
| 21:04 | #189 | The boss box opens by itself after a win | FEEL |
| 22:01 | #190 | Pet wings and tails move in one piece; the streak waits for the next throw | FEEL |
| 23:02 | #191 | Planes of a locked world can't be bought (Robux planes too) | LATER |
| 01:01 | #192 | The Backpack's plane badge skips locked worlds | LATER |

### 21.11: the first data (433 players in 24 hours, 25% left after 5 minutes)

| Pull request | What | For |
|---|---|---|
| #193 (14:53) | **Launch findings** (`docs/LAUNCH_FINDINGS.md`): the funnel read in the real order. Analytics for loading, the first throw, boss losses and leaves, the World 2 card, every Robux prompt and offer. **The spawn faces the sand; every throw flies at least 40 m (the first flew 0 m); plane 2 at 3 Wins; the first time reward at 2:00 (was 10:00); a first boss 2-7 minutes in; a rookie shield; "Run out of the RED"; a goal line while saving for plane 2; the World 2 card says how far; the AUTO brick purple with its price (it looked locked); a line to the Robux egg; the Store wiggles once; a lighter download (4,699 > 2,453 meshes on the client)** | NEW, MEASURE, MONEY |
| #194 (16:28) | **The Gorilla every 6 minutes; World 1 in 25 minutes** (was over an hour), its planes, eggs, targets and stages repriced onto one clock; a vibration switch; the Lucky Wheel no longer opens by itself; the Origami Egg 25 Wins | NEW |

### 22.11

| Pull request | What | For |
|---|---|---|
| #196 | **The Starter Pack** (99 Robux: x2 Power, x2 Wins, Auto Throw, a pet; 15 minutes of play) and offer cards | MONEY |
| #197 | Boss words only for the players in the fight | FEEL (a bug) |
| #198 | Owners can gift x2 Power or x2 Wins for ever | OWNERS |
| #199 | Auto Throw never touches the PERFECT streak | LATER |
| #200 | An update countdown board by every World Portal | PAGE |
| #201, #202 | The thumbnail brief and 12 image prompts | PAGE |

### 23.11: the update

| Where | What | For |
|---|---|---|
| live #203 | The update board's text drawn smaller for phones | PAGE |
| live #204, #205, #206 | ADMIN events in every server, owner announcements with a [DEV] tag, admin x2 boosts as server events | OWNERS |
| update | **World 4** (Time Rift, the Chrono Rex) and **World 5** (Music Land, the Maestro Mantis), new pets, eggs, targets and 20 planes, Robux planes 599 and 699 | LATER, MONEY |
| update | **Daily quests** (3 a day) and a new free gift window; **the Thanksgiving event** (a quest: talk to the Turkey, beat any 3 bosses; the Turkey pet; World 1 in autumn) | NEW and LATER (the quest needs 3 boss wins) |
| update | **The game's own translations** for 18 languages (Roblox's automatic translation was already on); worlds load on demand (less to download) | NEW |
| page | Renamed "[🦃 THANKSGIVING] +1 Paper Planes", a Thanksgiving thumbnail and icon | PAGE |

## The tally (the live game's 32 feature pull requests)

| For | Pull requests |
|---|---:|
| FEEL (looks, sounds, camera, small fixes) | 10 |
| LATER (worlds 2-3, bosses, boards, locks) | 7 |
| NEW (a new player's first 10 minutes) | 5 (one before launch) |
| OWNERS (dev and admin tools) | 5 |
| PAGE (update board, thumbnails) | 4 |
| MONEY | 1 (and parts of #183 and #193) |

The update folder's work was almost all LATER: two worlds that 96.5% of players hadn't reached the start of
(World 2), plus the quests, the event and the languages.

## The verdict
- **Before launch, the effort went to feel and depth.** The throw feel, gates, camera and popups help every throw, so
  they weren't wasted. But in the last three days only the Plane Shop order and the loading screen were about the
  first minutes, and nobody timed those minutes as a stranger on a phone.
- **The first-minute fixes came after real players showed the problem** (the free egg 5 hours after the publish, the 13
  fixes the next day). That routine was good. It would have been better before launch, from a weekend test.
- **The 13 fixes didn't move the first rebirth** in the first mixed week (17.8% in the first 24 hours, 16.1% over 7
  days), probably because the biggest cause wasn't in the game: 99.7% of the players were 16+ and 73% were adults.
- **On day 3 the biggest update went to the end of the game.** Worlds 4 and 5 took about 25,000 lines, for an audience
  where 3.5% reached World 2. The leader adds one small world a week.
- **Owners' tools took as many pull requests as the first 10 minutes** (5 and 5). They're useful (gifts, admin
  events), but they don't keep a single new player.
