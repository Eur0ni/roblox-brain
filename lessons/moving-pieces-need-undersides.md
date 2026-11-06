# A model standing on the ground: moving pieces still need undersides

**What happened:** Airplanes' Fire Gorilla was built with the brick kit's `FLOOR_Z = 0`, which saves triangles by leaving out every
face on the ground. In the first fight it lifted its fists and you could see right through them from below. Every render had looked fine,
because a render shows the model at rest.

**Fix:** don't set `FLOOR_Z` on a model whose bottom layer moves. It cost hardly any triangles (still about 23,000), because the faces merge. The import
had to be done again.

**Rule:** `FLOOR_Z` is only for things that never leave the ground. Before calling a rigged model done, test it mid-move from a low camera, not only at rest.
