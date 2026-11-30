# Far SurfaceGuis aren't drawn: keep a picture backdrop within ~450 studs

**What happened:** Odyssey 9, 2026-11-30. Jupiter was a 6 x 3 grid of SurfaceGui tiles (LightInfluence 0, 1024 px
each) on a flat screen 300 studs outside the Galley window, cut from one wide Blender render. The centre tiles showed;
the outer ones never did (`ImageLabel.IsLoaded` stayed false even while on screen, though
`ContentProvider:GetAssetFetchStatus` said Success and `SurfaceGui.MaxDistance` was 0). The night side ended in a hard
vertical edge. Tiles about 510 studs from the camera drew; about 630 did not. Moving one tile to half the distance
(half the size, same angles) loaded it instantly.

**Fix:** scale the whole screen toward the eye point it was rendered from: every tile's position from the eye times k,
its size times k. The view from that eye is identical. At 120 studs out the farthest tile is ~430 studs from any spot
in the room and all 18 draw. The cost is a little parallax (about 5 degrees across a 20-stud room instead of 2).

**Rule:** for picture backdrops on SurfaceGuis, place them so that every tile's centre stays under ~450 studs from
anywhere the camera can be. Check with `IsLoaded` on each ImageLabel while it is on screen, not with PreloadAsync.
