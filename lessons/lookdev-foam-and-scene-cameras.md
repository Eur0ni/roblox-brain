# Look-dev water foam from AO needs "only local" off; scene cameras must not stand in a house

**What happened:** Tidewright, 2026-12-03, the assembled spawn harbor (Cycles look-dev).
- **Foam:** the water shader drew foam and lighter shallows from an Ambient Occlusion node on the sea plane: water near
  a wall, rock, pile or hull is partly hidden from the sky. The shared node helper creates AO with `only_local=True`,
  which only sees its own object, so the sea saw nothing and had no foam. With `only_local = False` a foam line
  appeared at every contact. Make it lacy with two noises, and add a second, wider and sparser ring a little farther
  out.
- **Black mirror water:** roughness 0.045 and faint bumps made the harbor read as black glass from above. Roughness
  about 0.075 with noise, bump strength 0.6 over 0.28 m, and a lighter deep colour (#1b3236 to #24403f) read as coastal
  water.
- **Cameras:** a "hillside" shot placed by coordinates rendered black (inside a back-row house), then a roof (blocked
  line of sight). What worked: put the camera on the terrain itself. Raycast the hill mesh for the ground height, add
  eye height, and look along the slope with the houses behind the camera.
- **Close-up honesty:** star-rimmed needle pads read as real pines from the street and the sea, but as flat star
  leaves at arm's length. Show that picture as a known weakness. The next step is needle cards with an alpha texture,
  and in Roblox, Terrain grass with decoration for the hill.

**Also:** a look-dev water and sky do not export. In Roblox they become Terrain water (or a textured mesh with a foam
strip along the quay) and Sky/Atmosphere settings matched to the renders. Say so in the review notes.
