# A monster that opens some doors and not others

**What happened:** Odyssey 9's Kie (2026-11-26) had to open "keyhole" doors on its way but never "keypad" doors, so
closing a keypad door behind you is how you hide. Pathfinding treats every closed door as a wall, so the Kie could not
plan a path through a keyhole door at all. After the first fix it opened a door and then stood still for 3 seconds:
its path was computed while the door panel was still sliding, the computation failed, and the "new path every 8 s"
timer made it wait.

**Fix:**
- Put a `PathfindingModifier` with `PassThrough = true` (Label "KeyholeDoor") inside each door the monster may open.
  Paths go straight through them; doors without one block paths like walls, so a target behind them gives `NoPath`
  and the monster gives up and wanders on.
- Each step, check "is a closed keyhole door within 6.5 studs, and does the line to my next waypoint pass within
  3.5 studs of its centre". Then stop, play the unlock sound, open it after 1 s, wait 0.5 s for the panel to slide,
  and path again.
- A failed path retries in about a second, never after the full repath interval.
- Doors close by themselves but first check their doorway with `GetPartBoundsInBox` for anything with a Humanoid
  (players and the monster), so they never close on someone.

**Rule:** decide per door in the map (a tag + a modifier) what the monster can open, and make the monster's own step
loop open it. Every path failure gets a quick retry. Code: Odyssey 9 `src/server/Deck/Kie.luau` and `Doors.luau`.
