# Simulators (throw / train / rebirth games, and bag loops)

What we learned making Airplanes (a paper-plane throwing simulator, 2026-11). Add to it with the next simulator.

## What the leader of the "+1" genre does (read first)
From our launch postmortem ([postmortems/plus-one-paper-planes](../postmortems/plus-one-paper-planes/)), measured
against "+1 Plane Throw" (5.2M visits in 2 months) with `tools/rival-stats`:
- **A tiny loop:** train (also offline), throw, Wins, eggs, planes, worlds, rebirth. No bosses or items.
- **The first rebirth ends the tutorial:** about 85% of its players rebirth (ours: 16%).
- **Short worlds:** about 36% of its players reach World 2, 41% in its last day (ours: 3.5%).
- **One new world a week**, the newest in the title ("[W5]", "[W7]", "[W10]"), new codes each time.
- **Cheap doors:** x2 Power 3 Robux, x2 Wins 29, Auto Throw 29, paid training areas 79 and 499.
- **Pull-back:** codes (eggs, 15-minute x2 potions), a badge per world, "Like and favourite the game!", a 249,000-member
  group, offline training.
- Our extras (bosses, items, cutscenes, boards, a streak) were good, but 84% of players left before the first rebirth
  and never saw them. Add systems after the first 10 minutes keep players, not before.

## Rewards
- **Admin events ("admin abuse")** (Jakub, 2026-11-16): the owners' DEV menu has its own ADMIN tab whose buttons give
  something to **everyone in the server**, with a message that says who did it: x2 Wins, x2 Power or both for 5 more
  minutes (every press adds time, the same boost the wheel gives, capped at an hour), a wheel spin, "Wins rain" and
  "Power rain" sized to each player (so many throws in their own best stage), the boss now. Reuse the existing boost
  and reward code: then the HUD timers, the saving and the multipliers already work. Keep the owner's own shortcuts in
  a separate, short DEV tab; anything rarely used stays a typed command.
- **Gifts:** players give Robux items to friends in the server (`lessons/gifting-a-game-pass.md`).
- **A reward wheel beats a plain box.** Time rewards give a few *gift boxes* (2 per 2-hour cycle); a box opens a
  12-slice wheel. The server picks the slice by chance and pays it; the client only spins to it (about 4 s, ease-out,
  a tick per slice) and then shows a "YOU GOT!" card with the prize's picture, what it is and its chance. Each slice
  shows only its picture and its chance in %; a list beside the wheel says what every prize is (real numbers that grow
  with the player, like the time reward cards) and its chance. Jakub liked seeing the chances.
- **Prizes:** Wins and Power (grown with the player), short x2 boosts (5 min, a 10-min jackpot of both; they count down
  only while playing and stack to an hour; timer chips under the level bar), and the cheap old items as the rare slices.
  The better items come only from bosses. Show an item's bonus ("+25% Wins") in the YOU GOT card, not on the wheel.
- A DEV "Gift box" button that gives one spin makes the wheel quick to test.

## Rebirths
- **Keep the count small** (about 50 for the whole game, each a big jump: x13 → x16 … x801 → x847), not a thousand
  presses of +1. Airplanes went from about 1,040 to 50 with the same pace and bonus: `lessons/fewer-rebirths-higher-peaks.md`
  (a log curve over the old counts, max levels that keep the time, stages that need more Power).
- The rebirth window says the jump ("x321 ➡ x351 Power") and the next unlock ("Next unlock: Target 2 at 41 rebirths").

## Eggs and Robux
- Every egg has its own pets (no pet in two eggs), 3-4 each, chances adding to 100. Its model matches its world
  (misty eggs in a misty world).
- **A Robux egg must be worth buying anywhere in its world:** on average about 1.3x that world's best Wins egg, and its
  worst pet better than that egg's most common one. When the last Wins egg beat the Robux egg, a player paying late in a
  world would have felt cheated. Paid random items: show every pet and its exact % before buying, block where
  PolicyService says so.
- A Robux-only plane is a multiplier on top of your best plane (x1.25), never a skip of the whole game.
- **A starter pack** suits a simulator well (the first purchase is the hard one): one offer for new players, once, on
  a HUD button with a real countdown, 99-299 Robux, 2-5 fixed things that matter in the first hour (a timed x2, a
  named pet, a trail). Never an egg in it. Everything about offers and pop-ups: `platform/offers-and-starter-packs.md`.

## Making features noticed
- **Never remove the only thing that shows a feature exists.** The friend bonus pill shows "+0%" too, so players learn
  that friends give more Wins; on phones it moves (the jump button owns the bottom right), it doesn't go.
- When a big step is ready (MAX level → rebirth), the button for it pulses (a UIScale 1 → 1.14, sine, looping).

## Settings players want
- Music and Sounds sliders, Low quality (no shadows/bloom/sun rays, a third of the particles), **Others' pets** and
  **Others' planes** (hide them on my screen: clutter and frame rate in full servers; keep boss-fight throws visible),
  **Boss alerts** (no JOIN banner; the timer pill stays and tapping it still shows the banner).
- A setting with its own main-screen button (the tutorial Guide) doesn't need a row in Settings too.

## Map
- Training targets are solid: an invisible collision box per target (85% of its bounding box, so nobody bumps into air),
  checked against the pads in front of them. Planes fly on the clients without physics, and the camera ignores invisible
  parts, so throws and the camera don't change.

## Phones
- See [DeviceLayout](../modules/DeviceLayout/) and the lesson [phone-layout-and-preview](../lessons/phone-layout-and-preview.md):
  simulators have lots of side buttons, and phones need their own layout from the start.

## Bag loops (cut / rake / clean games)
From the Grass game's step 2 (2026-11-22): cut grass → the bag fills → walk to a container → money per cell → upgrades.
- **Numbers that hit the usual targets** (first full bag 20-30 s, first upgrade within 1-2 minutes, something new
  every minute): a 300-cell first bag at about 19 cells a second (a 5-stud cut strip at walk speed 16), money 1 a
  cell, the first Speed level 450 and the first Bag level 600. Scripted players: full bag 0:16, first money 0:19, first
  upgrade 0:48, a bigger bag 1:46-2:16. Measure it: `lessons/time-the-first-minutes.md`.
- **The server owns the bag.** It cuts only what fits and the device predicts the same cells in the same order. The
  meter shows the server's count plus the device's own cuts of the last round trip, so it moves on every snip.
- **Containers on every edge, placed from the field's size** (one per 64 studs of edge, none in front of the spawn),
  each cutter going to the nearest: 10 bots never put more than 2 at one bin. A zone empties when you walk in, not
  every check (`lessons/deposit-zone-empties-on-entry.md`). The server checks the zone itself; no remote.
- **BAG FULL** big at the top, an arrow pill that turns toward the nearest container, and a soft light over it. The
  same arrow and a purple light point at the shop when an upgrade becomes affordable, until the shop has been seen.
- **Emptying should feel good:** bits of grass fly in arcs into the bin, the pile in the bin bumps, a rustle, then the
  money counts up with a pop, a "+300" and a coin sound.
- **Upgrades as data:** `Values` per level and `Costs`, plus one effect hook per id, so a new upgrade kind (tools) is
  one entry and one hook. Keep all player data in one module with the save module's calls from day one.
- **Watch the shared field:** many cutters clear a small field fast and the last scattered cells keep a round from
  ending. Grow the field with the server, and end or point at the last patches.

## A shared round and a wheel (Grass game, step 3, 2026-11-22)
- **Health per tuft, not only a bigger field:** the grid byte is each cell's health; each cut takes the tool's damage
  off and is one unit in the bag. Give every cell a **cooldown** (0.35 s): without it overlapping cut capsules take 3-4
  stages off in one walk-over and holding still strips a patch 10 times a second. With it, a walk over is one cut and
  every player cuts about the same units a second on any field, so rarity changes the round's length and the
  multiplier alone decides pay per minute.
- **Field size from the number of cutters, in fine steps** (96 / 128 / 144 / 160 / 192 / 224 / 256 studs for 1, 2, 3,
  4, 5-6, 7-8, 9+): three coarse steps put 1 and 4 cutters on the same field, 4x apart in time. Pick it only between
  rounds. Rarer fields: more health on a smaller field (side x 0.82 / 0.75), so they last a little longer, not 3x.
  Build the lawn and hedge for the largest field, so a smaller next field never leaves anyone off the map.
- **The end of a round:** from 90% the last patches glow (a tint, soft lights over the biggest 16x16 blocks, the
  arrow to the nearest); at 97% a sweep cuts the rest, every bag empties and pays by itself, then the completion reward
  for everyone who cut a quarter of a new player's bag (scaled by their own bag and the rarity), the wheel, the next
  field grows in: about 12 s in all. Test bots must chase the last grass too, or rounds look twice as long as they are.
- **The wheel from Frames:** each slice filled with thin spokes (a see-through bar the wheel's width with its top
  half coloured), white edge lines and pegs, radial labels that flip on the left half, a pointer that kicks per slice,
  ease-out over 5 s and 5 turns. The server picks a slice (equal chances: the slices ARE the odds, 6/3/1 of 10) and
  a start time in server time; every device spins to it from `GetServerTimeNow()`. The result big with confetti
  (Frames with simple physics), a whoosh and a chime, then the field takes its new look. Code:
  Grass-game `src/client/Wheel.luau`, `Confetti.luau`.
