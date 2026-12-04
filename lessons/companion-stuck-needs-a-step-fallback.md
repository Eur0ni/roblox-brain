# A step that waits for a companion to arrive needs a "no progress" fallback

**What happened:** Odyssey 9, 2026-12-02 (Studio retest). The step "Let ANVIL into the Med Bay" finishes when the
companion walks in. He had been left in Engineering behind a shut keypad hatch. He only opens a shut keypad door when
the player is near its far side, and the player was waiting in the Med Bay. He stood still in "follow" for 6+ minutes:
a soft-lock. The step's existing fallback only covered him being lost or gone, not alive and stuck.
- Reached with dev jumps plus a respawn. The exact route a real player takes there was not reproduced, so how often it
  happens is unknown; a soft-lock is worth closing anyway.

**Fix (inside that step only):**
- While someone waits at the goal, track his nearest distance to it. If he hasn't come a stud closer for 12 s
  (`Vents.STUCK_TIME`), put him back at a known good spot (his reset: the Bunks, following), from where the route's
  doors are ones he can open.
- Not while he's grabbed or reviving someone (those have their own timers).

**Checked:**
- A live stage teleports him behind the shut hatch with the player in the Med Bay, and waits for the step to finish
  (it did, inside the 52 s allowed).
- A planted defect (the fallback switched off) made that stage fail.

**Rule (general):**
- Every "wait until the NPC reaches X" step gets a progress watchdog: distance not shrinking for N seconds while the
  player waits at X, then a recovery to a spot with a known clear route.
- Watch progress, not position: an NPC can be "following" and still never arrive.
- Test it by putting the NPC somewhere it can't path from (behind a closed door), not only by losing it.

Related: [follower-path-to-the-floor-nearby](follower-path-to-the-floor-nearby.md),
[status-line-must-match-the-recovery](status-line-must-match-the-recovery.md).
