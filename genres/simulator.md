# Simulators (throw / train / rebirth games)

What we learned making Airplanes (a paper-plane throwing simulator, 2026-11). Add to it with the next simulator.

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
