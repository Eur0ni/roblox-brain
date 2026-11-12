# Snapped brick heights put props inside the floor

**What happened:** Airplanes' World 3 spawn (2026-11-09) has a lake made with the game's brick
helper from Y -2 to -1. The helper snaps heights to whole 0.4-stud plates, so the 1-stud lake
became 1.2 (three plates) and its top landed at -0.8. The lotus pads were placed on "-1", the
planned top: their top face sat exactly level with the water's, so they flickered and hid. The
code looked right; only measuring the built part showed it.

**Fix:** set the water's top to a whole number of plates (-0.8) and place everything from that
same constant. Things that should grow out of the water (rocks, reeds) start one plate below it.

**Rule:** with a snapping builder, plan every height in whole snap steps, and place props from
one shared "top" constant, not from a number typed again. After a build, read a few real parts'
tops in Studio (`Position.Y + Size.Y / 2`) before trusting the layout. Two faces at the same
height always flicker: lift one by a plate or sink it.

**Checking for floating props:** a raycast that starts inside a part doesn't hit that part. A
"nothing under it" check on a prop sunk into the water reports it as floating. Start the ray
above the prop's bottom by more than it's sunk, or treat those hits as false alarms.
