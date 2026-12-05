# Compose board pieces for the camera of every seat, and check what the game code pins down

**What happened (Tidewright, 6 Dec 2026):** board v4 turned every island's harbor toward the bay's middle, because
that is where the game rests ships (`BoardView.berth`). But each player's strategy camera stands on the side of their
own home, looking in (yaw = atan2(home.x, home.z), and it never turns). So every player saw their own home from
behind, its cliff side: a "camera score" of 0.08 out of 1. The owner asked for every island to be composed for the
real gameplay camera.

**Fix that worked:**
- Read the camera code first: per seat, where the camera stands and where it starts (here: 0.6 x the home's position,
  600 studs). Earlier board renders used a made-up framing; the real start view looked different.
- Turn each piece toward the weighted cameras that see it closest: own player x3 for a home, others by
  exp(-distance / 160). Then add a per-piece offset of 10-40 degrees, so neighbours never repeat and harbors read in
  three-quarter view. Mirror every second piece of a kind. Mean score 0.27 -> 0.73; centres, lanes and rings untouched.
- Render from at least two seats. Seat 1 looked straight into the render sun (a big glare on the water), and the far
  side of the board shows backs from any seat: say so, don't hide it.

**Trap: the game pins things the art does not see.** Ships rest at a berth computed in game code, and order arrows
are straight berth-to-berth lines. Turning the art moved the docks away from those berths. From an art branch, don't
edit the game. Put the art berth (the harbor mouth, kept 25 degrees or more off every lane) and the fort point in a
manifest, and list the game changes as decisions for integration. Check what already copes: Tidewright's sailing
already rounds an island into any berth; the arrows would cross islands.

**Also:** a test scene's sea plane must reach past the farthest camera. A 1,200-stud plane showed its edges in the
600-stud view, so look at the four corners of every render.

**Rule:** for strategy-board art, compose for each seat's real camera (numbers from the code), score it, and render
from two seats. Before turning anything, find every position the game code computes from the old layout (berths,
arrows, markers, tap targets) and record the new ones next to them.
Related: `judge-art-from-the-game-camera`, `art-must-not-show-a-false-game-state`.
