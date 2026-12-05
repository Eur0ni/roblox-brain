# Blender bone animation to a Roblox KeyframeSequence, by script

**What happened:** Tidewright, 2026-12-05. The whale's three clips (Swim, Surface, Dive) were made in Blender on a
10-bone rig. Import 3D brought the skinned mesh and bones in, but no usable animation. Exporting FBX clips and the
Animation Editor's import would have needed many clicks per clip. Instead a script rebuilt each clip as a
KeyframeSequence from the Blender data, and it matched on the first try.

**Fix (the route that worked):**
1. Blender export script: the skinned mesh as GLB **without animations**, and a JSON with every bone's rest frame
   (head, axes as matrix columns, in the export's scale) and every frame's `matrix_basis` per bone (location scaled,
   rotation as a quaternion). Give each rig's bones a **unique prefix** (`Whale_Root`, `compass_1`): Import 3D merges
   bones with the same name across rigs in one file.
2. Import 3D (Rig Type Custom, Scale Unit Stud, pivot at the scene origin), then `scene:PivotTo(CFrame.new())`.
   Import 3D maps Blender (x, y, z) to Roblox (-x, z, y) and may turn a bone about its own length.
3. Serve the JSON from a local static server and read it in **Edit** mode with `HttpService:GetAsync`.
4. For each bone: `q = importedBone.WorldCFrame.Rotation:Inverse() * CFrame.fromMatrix(0, M(ax), M(ay), M(az))` with
   `M(v) = Vector3.new(-v[1], v[3], v[2])`. A Blender pose (location t, rotation B) becomes
   `Pose.CFrame = CFrame.new(q:VectorToWorldSpace(t)) * (q * B * q:Inverse())`.
5. The tree: `Keyframe > Pose "RootPart" (identity) > one Pose per bone, nested like the bones`. Linear easing.
6. Check it on the real rig in a playtest with `KeyframeSequenceProvider:RegisterKeyframeSequence` (no upload), then
   upload each clip once: right-click the KeyframeSequence > Save / Export > Save to Roblox, Creator = the game's owner,
   off sale. Put the ids in the code.

**Check numbers, not only pictures:** every bone head matched to 0.0000 studs and every `q` came out as a half turn
about the bone's own length; that told us the axes were right before any playtest.

**Blender traps on the way:** scaling connected edit bones moves their children: disconnect, transform, reconnect.
An object's `matrix_world` is only right after it is linked to the scene and the view layer is updated. Removed objects
stay in `view_layer.objects` until the update: iterate `scene.objects`.

Code: Tidewright `tools/WhaleImport.luau` (pack + clips) and `art/production/ambient-whale/export_whale_glb.py`.
Related: [[check-an-animation-without-uploading]], [[autonomous-asset-import]], [[import-3d-scene-wrapper]],
[[edit-mode-bones-dont-deform]].
