# The first value from the server is not a change

**What happened:** Airplanes, 2026-11-21. The Lucky Wheel window opens by itself when the player's spins go up (a new
gift box). The client remembered the count when the screen was made (`known = spins()`), but the server sends the saved
count as an attribute only once the player's data has loaded, a moment later. So for anyone with an unused spin the
count went "from 0 to 1" on every join and the wheel opened every time they reconnected.

**Fix:** the first number to arrive only sets the count (`known` starts as nil while the attribute is nil); only a
later rise opens the window. The button that shows the saved spins is unchanged.

**Rule:** UI that reacts to "it went up" (a popup, a NEW! tag, a sound, a window that opens by itself) must treat the
first value it gets from the server as where things stand, not as news. Test it by joining with the thing already
saved (spins, boxes, an unlocked world), not only by earning it in a playtest.
