# Map builders: run them twice, count the instances

**What happened:** Odyssey 9, 2026-11-30. A room dresser (`DressCorridor`) added a fresh copy of each door's face
decal every time it ran: after a month of reruns the Med Bay and hatch doors carried 23 identical decals per face (88
extra instances). The same dresser had a rule "move the corridor-side keypad onto the jamb" that assumed every door
sits in a side wall; on the one door across the corridor's end the side came out as 0 and both keypads were thrown 6
studs into mid-air ("the floating keypad").

**Fix:** a builder that adds things must first remove what it added before (destroy the old decals with the same
texture, or tag and clear). Check: run the builder twice in Edit and compare `#workspace.X:GetDescendants()`: the
second run must add nothing. Any placement rule that reads "which wall" from a sign must handle the case where the sign
is 0 (an end wall) instead of silently using it.
