# Room screenshots for an audit: Play mode, held camera, HUD off

**What happened:** Odyssey 9, 2026-11-30. Edit-mode screen captures of the Earth maps came out black: their daylight
is set by the client when the player arrives (per-part lighting), not in Edit. Deck rooms in Edit were also darker
than in the game.

**How:** start Play, jump to the right story part with the dev command (so its lighting runs), move the player near
the spot (streaming), then on the client bind a render step at `Enum.RenderPriority.Last.Value` that sets
`Camera.CFrame` every frame, disable the ScreenGuis, wait a second and capture. Dark-by-design places (ducts): take the
shot from the player's own view with the helmet light on, and say so on the label. A spot that comes out black or
shows a wall is usually outside the room's floor: read the floor parts' extents first.
Also learned: a ProximityPrompt only shows while its part is on screen; a test that teleports beside a prompt must aim
the camera at it before pressing E.
