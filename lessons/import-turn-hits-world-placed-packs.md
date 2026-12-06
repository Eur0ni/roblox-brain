# The importer's 180° turn also hits world-placed packs (forest chunks, roads, building kits)

**What happened (Odyssey 9, Earth valley, 6 Dec 2026):** one Import 3D brought a whole valley pack: 38 forest chunks
(thousands of trees per mesh, each tree already at its height on the slope), the roads and pads, and a building kit.
The placer put every mesh back at its recorded centre. Three things looked wrong in the review shots, and all three
were the same cause (`glb-import-faces-backwards`): each MeshPart came in turned 180° about **its own centre**.
- Forest: a chunk covering a slope was mirrored across its middle, so trees of the high side hung over the low side
  (up to 110 studs in the air) and others were buried 50 deep.
- Roads and pads: mirrored, so the parked cars stood on grass and the gate road stopped short of the gate.
- Buildings: hangar and warehouse doors faced the back fence.
Nobody noticed at import because symmetric things (fence sections, barriers, round tanks) look the same turned.

**How it was found:** reading the meshes' real vertices in Studio (Edit or Server, not a playtest client):
`AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId))`, scale each vertex by `Size / MeshSize`, put it
through the part's CFrame, and compare with the terrain height (`editablemesh-preview-from-blender`). Turned back by
180°, every chunk's lowest points sat 2-4 studs into the ground, as built.

**Fix:** in the placer, multiply by `CFrame.Angles(0, math.pi, 0)` after the part's own rotation for world-placed
meshes (`CFrame.new(at) * part.CFrame.Rotation * TURN_BACK`), and add 180° to the yaw of kit models that have a front.
Or turn the content in Blender before export (`stage.face_roblox_front`).

**Also:** a template's pivot at the bottom centre of its box is off the real foot for anything asymmetric (a street
lamp's box centre is 1 stud out along its arm). Place such props from a measured feature: put the clone down, read
where a known part landed (the lamp's lens), turn and slide it from that. This also makes the turn question go away.

**Rule:** after any Import 3D of a pack, check one asymmetric mesh of every kind (a sloped forest chunk, a road with a
junction, a building with a door) against where it should be before placing the rest.

Related: `glb-import-faces-backwards`, `editablemesh-preview-from-blender`, `import-leftovers-float-in-the-map`.

**Still true in the December 2026 Studio (Tidewright Q26):** after Import 3D the MeshParts reported Orientation
(0, 0, 0), not (0, 180, 0), yet the meshes were still turned: without the turn-back the terrain's flat pads sat under
the wrong houses; with it, heights matched Blender at every test point. Don't trust the reported Orientation; check
one asymmetric mesh.
