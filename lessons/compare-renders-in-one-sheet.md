# Compare Blender and Roblox in one side-by-side sheet, not shot by shot

**What happened:** Odyssey 9, 2026-11-30. The Galley's Roblox screenshots, taken from the approved Blender cameras,
each looked right on their own, and the first review draft said the room "matches". Put in one sheet (four rows,
Blender left, Roblox right) it was obvious the Roblox room read warmer, brighter and flatter: cream walls instead of
cool grey-ivory, a light ceiling, no bright inner window trim.

**Rule:** for an art review, build the side-by-side sheet first (ffmpeg: scale every picture to one height, hstack each
pair, vstack the rows) and judge colour and contrast from it. Single shots hide colour drift. Match each Roblox shot to
the Blender camera's position, aim and horizontal field of view (Roblox's FieldOfView is vertical: convert with the
viewport's aspect).
