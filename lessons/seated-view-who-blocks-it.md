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

**Not proven yet:** which layout the game keeps (the owner picks from the pictures). Real poses, restraints and console
clearances come after that.

**Rule:**
- For seated first-person scenes, measure the view share and overlaps in code before any art.
- The R15 sit pose is wider than it looks.
- A reclined seat needs the camera to follow the body, not the world.
