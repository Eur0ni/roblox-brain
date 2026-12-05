# A big texture sharpens only once it is on screen: hide the first second of a cut

**What happened:** Odyssey 9, 2026-12-06. The space montage cut from the rocket straight to a close Earth (4096 maps).
On a fresh visit the first second showed a white Earth (maps preloaded only 9 s ahead), and after the preload moved to
boarding, still a blurry one. Moving the camera twice as far didn't help: two seconds later the same view was sharp.
`ContentProvider:PreloadAsync` downloads the asset, but Roblox sends the full-size version to the GPU only once the
object is drawn big on screen. Also: a freshly uploaded image shows as white for a few minutes while Roblox processes
it; `PreloadAsync` status checks from the MCP said "Failure" even for working images, so they prove nothing.

**Fix:** preload when the part that leads to the scene starts (boarding), hold black 0.6 s at the cut and fade up over
1 s while the camera already moves, and keep the camera far enough out for the size Roblox serves (about 1024).

**Rule:** for a cut onto a close, big-textured object, preload early and cover the first ~1 s (a dip to black, a flash,
a fade). Don't judge a new upload in the first minutes. Related: `soft-alpha-compresses-to-blocks`.
