# Pictures from a playtest: check the eye before each shot, and save hidden state once

**What happened:** Odyssey 9, 2026-12-02, comparison pictures of three seat layouts (a POV, a view from above and a
section per layout, from one Play session).
- **The camera didn't follow a re-seat.** After rebuilding the cabin and seating the player in a new seat, the game's
  first-person camera stayed where the old seat had been. The "POV" pictures came from inside another character's head
  (the crew member now sitting there). It only followed again after the camera type was set back (`Custom`).
- **The HUD stayed hidden.** A second version of the hide/restore helper, defined mid-session, recorded the
  already-hidden HUD as its normal state. Restoring then kept it hidden.
- **The player's own body stayed visible** after an outside view forced it visible, so one POV was from inside the
  player's own head.

**Fix:**
- Before every POV picture, check on the Client side: the camera is within 0.5 studs of the player's head, and it looks
  the expected way. Here: eye to head 0.30, look (1, 0, 0). Reset the camera after every re-seat or teleport.
- One hide/restore helper for the whole session. Restore known values, not recorded ones: own body
  `LocalTransparencyModifier = 1` in first person, every frame while shooting.
- Make all three POVs the same way (here the HUD was hidden in all three, and the sheet says so).

**Rule:**
- Assert the camera's place in code before each picture; don't trust that the game camera caught up.
- Look at each picture once, small, before calling the sheet done: a wrong frame is obvious at a glance.

Related: [screenshot-needs-visible-studio](screenshot-needs-visible-studio.md),
[seated-view-who-blocks-it](seated-view-who-blocks-it.md).
