# Fewer rebirths: the cap must keep the time, and the stages must need more Power

**What happened (Airplanes, 2026-11-15):** World 3's last target needed 950 rebirths, about 1,040 by the end, so kids
pressed Rebirth a thousand times. The ask: about 50 rebirths, the same pace, the same Power bonus (x2 → x951). Two
first ideas failed in the balancing model:
1. **Max level = the old max level at the matching old count:** the game got about **7x faster** (World 3's Rift
   8h 33m → 1h 13m). One new rebirth skips the playtime of all the old ones it stands for.
2. **Max level that takes as long as those old cycles:** World 1 matched, but Worlds 2 and 3 came 40-70% early. Without
   resets in between, one long cycle builds far more Power than many short ones (x2-3 in World 1, x10-28 later), so
   throws fly further and the Rifts come early.

**What worked:**
- **A log curve, not a power curve:** `oldToNew(old) = 1 + round(13 x ln(1 + old/25))` (old 1 stays 1). It fits
  "1, 2, 4, 9 at the start, about 50 at the top"; a power curve (`c x old^0.55`) squeezed World 1 into 7 rebirths with
  40-minute cycles.
- **Pin every target's old count exactly** (its new count stands for exactly that old count), and space the old counts
  in between along the curve. Then each target unlocks with the same bonus as before.
- **The bonus of a new rebirth = 1 + the old count it stands for. Its max level = the level whose Power takes as long
  (at this multiplier) as all those old cycles did at theirs**, times a small boost later on (+25-55%): long cycles earn
  a bit faster (longer flights, less hold and wait between throws).
- **Every world's stages need more Power** (x2.5 in World 1, x8 → x25 in World 2, x30 → x60 in World 3, growing inside a
  world), so the distance pace stays. With both, every target and Rift was within 10% of the old times.
- **Keep the first rebirth exactly the old first one** (about 2 minutes: the onboarding hook and its analytics funnel).
- **Existing saves:** convert once in the save's migrate step (a version bump), to the fewest new rebirths whose bonus
  is at least the old one (round up), never below a target they had. Show a one-time "Rebirths upgraded!" window and
  clear the flag only when the client says it was seen.
- **Everything else tied to the count:** a "most rebirths" leaderboard that never goes down needs a fresh store (old
  counts would stay on top for ever); an analytics event logging the count gets a new name; a Robux "skip a rebirth" is
  now worth minutes, not seconds: one product per world (49 / 99 / 149).

**Rule:** when you cut a reset count, check two things in the model, not one: the time between unlocks AND how much
Power a player holds at the same moment (peak Power drives distance and stages). Build a before/after report into the
balancing script (`Airplanes/scripts/balance.ps1 -RebirthReport -BaseConfig old.luau`) and tune until both match.
