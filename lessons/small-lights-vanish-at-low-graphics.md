# A small local light does nothing at low graphics levels: range 6 or more, tuned at the player's level

**What happened:** Odyssey 9, 2026-11-30. A keypad in a room lit deep red had unreadable key numbers, so it got a work
light while in use: a PointLight 0.6 studs in front of it, range 3, brightness 0.8. At Studio graphics level 1 (the
owner's setting, and what weak phones get) the picture did not change at all: low levels light the world in 4-stud
blocks, and a range-3 light falls between them. Range 8 with brightness 3 flooded the corridor and killed the red
mood. Range 6 with brightness 1.6 lifts the keys and keeps the room.

**Rule:** a light meant to make one small thing readable needs range 6 or more to exist at low graphics levels; tune
its brightness with a capture at the lowest level and one at a high level. Switch it on only where it is needed (a
flag per prop from the builder) and only while it is needed, so approved rooms don't change. A screen drawn with a
SurfaceGui (`LightInfluence = 0`) stays readable in any light and needs no help.
**Better still (2026-12-01):** the owner asked that the light show the keys and the screen, not the room. The lamp
went: each key got its number as a small SurfaceGui (`LightInfluence = 0`) while the keypad is in use. In a blacked-out
training room the keys read clearly and the room stays black; a red-lit room keeps its mood. For equipment the
player reads, light the thing itself before adding a light to the world.
Related: [test-quality-level-restore](test-quality-level-restore.md).
