# Fit seats and consoles to the real seated rigs, placed the way the game places them

**What happened:** Odyssey 9, 2026-12-02, capsule interior in Blender. The first fit used a blocky stand-in body. It
found the front row's knees touching the console and proposed small knee recesses. Then the approved crew models
were seated exactly the way the game seats them. That showed the real problem was bigger and somewhere else:
- **Not only the knees.** ANVIL's belly (x 4.41), his hands (about 4.45) and the boots (4.68) were all inside the
  game's Console part, which starts at 3.8. Knee recesses would not have helped.
- **Every seat had a problem.** At 0.85 scale the knee sits only about 0.7 ahead of the hip, so every crew member's
  shins hung through the game's 2-stud SeatBase block.
- **The crew and the player sit at different heights.** The crew stand on a marker at the seat block's top plus
  sitDrop (-1.5), so their thighs rest at 63.0. The player sits on a Seat part whose top is 63.4. Art cushions made
  for the player's height floated over the crew.

**Fix (`Odyssey9 art/earth/rocket/seated_crew.py`):**
- Load the crew's own source models (`libraries.load` from the crew .blend). Place each one with the game's numbers:
  the import scale about the root, the spawn rule (feet on the marker), the marker at the seat top plus sitDrop, and
  the facing.
- Pose them with the joint positions from the same builder that made the rigs (`CrewJoints.luau`): hips -90,
  knees +90, arms forward. Say clearly that this pose is an estimate of Roblox's sit animation.
- Measure the seated bodies: knee front, toes, soles, belly, hands, head box, arm span. Fit the seat and console to
  those numbers.
- Check every seat: vertex-to-mesh distance between each body and every nearby art piece, headroom rays, whether each
  head can be seen from the player's eye, and which game parts each body crosses.
- Render a "before" with the same crew and cameras, the game's hidden parts drawn as red outline boxes, and
  orthographic side sections clipped beside each seat.

**Rule:** never sign off a seat, console or cockpit on a stand-in body. Seat the real rigs with the game's own spawn,
scale and sit-offset numbers, measure every seat (not just the one you're worried about), and check whether NPCs and
the player sit at the same height. Treat the Blender pose as an estimate and confirm in Studio with the real
animation (GetPartsInPart against the parts).
Related: `blender-characters-to-r15-rigs`, `studio-map-to-blender`, `cutscene-camera-inside-a-ball`.
