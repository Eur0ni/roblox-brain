# See-through texture layers on a big sea part cost GPU, one full screen each

**What happened:** Tidewright, 2026-12-06. The board sea (one 2048-stud Plastic part) got two seamless `Texture`
layers for a moody look (a mottle at 82 % see-through and a long swell at 94 %) plus a shallow tint and a foam
picture under each of 21 islands (42 Decals). Studio Play held 60 fps either way, but the render GPU time went from
4.1-4.4 ms to 7.2-7.4 ms (+70 %, Intel HD 520). A cost split in one playtest (destroy one piece after another on the
client, 15 s of frames each) gave: swell 1.25 ms, mottle 1.37 ms, all 42 shore Decals together 0.20 ms. Lanes, rings
and textured islands in the same build cost nothing measurable.

**Why:** a see-through layer on a part that fills the screen is drawn over most of the screen again; the cost follows
covered pixels, not the picture size. Small Decals round the islands cover few pixels, so they are cheap.

**Also:** a layer strong enough to see streaked at grazing angles (the low seats), so the swell had to sit at 94 %
see-through, where it showed nothing. Dropping it gave 1.25 ms back with no visible change.

**Rule:**
- At most one see-through Texture on a part that fills the screen (sea, sky plane, fog card). Put the look in the part
  colour, the one layer and small local Decals.
- Measure each layer by itself with the render GPU time (see [[studio-fps-cap-hides-cost]]), not the frame time.
- Tune a layer from the lowest camera angle first: if it only stops streaking near invisible, drop it.

**Also (Q24, the same day):** new opaque sea tiles laid just above the old sea part still cost ~0.3 ms GPU *more*
than before, because the old part was drawn under them over the whole screen. Hiding the old part on the client
(`LocalTransparencyModifier = 1`, restored when the tiles go) made the new sea ~1 ms *cheaper* than the old look
(4.5 vs 5.5 ms). Anything fully covered by a new layer: hide it, don't leave it under.

Related: [[hide-a-scene-on-the-client]], [[foliage-cards-measure-overdraw]], [[render-memory-follows-pixels]], [[edge-effects-need-a-full-screen-layer]].
