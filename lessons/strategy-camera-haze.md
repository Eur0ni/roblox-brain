# A high strategy camera needs a thinner haze than the lobby

**What happened:** Tidewright, 2026-11-28/29. The owner saw "a bad view sometimes": in a match only the island names
(BillboardGuis) showed, over brown darkness, with no islands and no sea. The strategy camera looks 500-900 studs
across the board; the place's moody Atmosphere (Density 0.28, Haze 1.2), right for the lobby, turned everything that
far into fog. Fog turns added +0.15 on top. First suspects were wrong: graphics quality (a test had left Studio's
quality on level 2), mesh RenderFidelity and Model LevelOfDetail changed nothing in the edit view. The Studio **edit
viewport** blurs and cuts off everything past about 500 studs from the camera (islands became smudges, one was cut in
half, lanes stopped at a line), which hid the real cause for an hour. In a playtest every island drew.

**Fix:** one client module owns Atmosphere.Density (`Match/Haze.luau`): `Haze.match(true)` when the strategy camera
starts thins it to 0.14, `false` puts the place's own value back; the fog view adds its +0.08 through it. Every
island and lane read from the start camera.

**Rule:** a camera that looks hundreds of studs needs its own, thinner haze; change Density in one place only (a lobby
value, a match value, a fog extra). Judge anything far away in a **playtest**, never from the edit viewport. A Decal on
one huge flat part still shows when far models don't (a painted board under the islands is a good fallback).
Related: `far-objects-in-fog`.
