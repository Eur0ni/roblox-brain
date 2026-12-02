# Measure how much a seated crew blocks the first-person view before building seats

**What happened:** Odyssey 9's launch capsule, 2026-12-02. With upright seats in rows, the Commander in the seat ahead
filled **55%** of the player's seated first-person view (all the crew: 64%). Nobody had measured it before the art
was planned.

**How to measure (general):**
- **View share:** cast 64 x 36 rays from the eye at a level gaze, with your own body hidden as the game hides it.
  Count the hits per character.
- **Overlaps:** `GetPartsInPart` on every body part of every seated rig, in Roblox's R15 sit animation, placed the way
  the game seats them.

**Numbers** (project-specific: this cabin, these rigs):
- **Reclined couches** (50°, two rows of three) dropped the Commander's share to 2.1%, 5.9% or 7.3%, depending on where
  the player sits.
- **The R15 sit pose holds the arms out.** The Commander was 5.2 studs wide that way:
  - 3-stud columns gave 224 overlaps (arms into neighbours, feet into heads);
  - 4.8-stud columns gave 0;
  - a strapped-in pose with the arms in might allow about 4 (an estimate from the arm reach; no such pose was built
    or measured).

**The first-person camera in a reclined seat:**
- A camera rule of "eye = root + world up" put the eye 1.62 studs off, over the chest.
- Fix: in a seat tilted back more than 10°, go along the body's own up instead. Result: 0.21 studs from the head;
  upright seats unchanged (0.000).
- Test both seat types.

**The console in front (measured the same evening):**
- A stand-in the size of the game's console (1.1 studs deep at the front wall, 1.15-2.4 high, a 0.6-deep toe-kick)
  against the same couches: the front row's feet reach 1.75 forward of the couch point, so they **touch or enter it in
  every layout** (gaps 0.00-0.21; the Commander's feet inside it, three couch pans overlapping it).
- The cure is either the front row about 0.5 further back, or a console raised with open foot space (or a shallow
  panel). The art side found its own console at least as deep, so it gets redesigned for recline either way.
- Measure it with the same sample-points-to-box code as the overlaps, per row, before the seat art.

**Not proven yet:** which layout the game keeps (the owner picks from the pictures). Real poses and restraints come
after that.

**Rule:**
- For seated first-person scenes, measure the view share and overlaps in code before any art.
- The R15 sit pose is wider than it looks.
- A reclined seat needs the camera to follow the body, not the world.
