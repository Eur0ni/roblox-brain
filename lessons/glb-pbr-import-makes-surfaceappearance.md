# Import 3D turns a .glb's PBR textures into SurfaceAppearances by itself

**What happened:** Odyssey 9, 2026-11-29. The keyhole pressure door (a Blender hero asset) was baked into one texture
set per mesh (colour, normal, roughness, metalness) and exported as one `.glb` with the images inside
(`bpy.ops.export_scene.gltf`, separate roughness and metalness images on a Principled BSDF, a Normal Map node). Import 3D
(Scale Unit Stud) made one MeshPart per Blender object, each with a SurfaceAppearance whose ColorMap, NormalMap,
RoughnessMap and MetalnessMap were all set, and uploaded the images to the account by itself. No upload_image, no
hand-made SurfaceAppearance.

**How to use it:**
- One material per exported mesh: bake every zone of a mesh into one set first (the importer gives one
  SurfaceAppearance per MeshPart). 1024 px per map is Roblox's limit; normals as Blender bakes them (+Y) are right.
- Lights and lamps: export them as their own meshes with no textures and make them Neon in the builder.
- Check by numbers in Studio: every MeshPart's four map properties are non-empty. Then one shot under neutral white
  light (lights white, grade, haze and bloom off, then put back) proves the maps work before judging the look.
- The importer puts the model at the camera's focus with its pivot at the Blender origin ("Set Pivot to Scene
  Origin"), turned so Blender (x, y, z) lands as (-x, z, y) from the pivot (`glb-import-faces-backwards`). Model the
  asset with its pivot where the game needs it (the door: the doorway's bottom centre on the wall's corridor face).
- `SurfaceAppearance.Color` multiplies the colour map hard: (128,132,142) turned a mid-grey frame near black,
  (184,188,200) was a gentle darkening. For a real change of paint, re-bake.
- Right after an import, Studio logs "Asset content representation is being generated" for a minute; wait before
  judging screenshots.

**Related:** `import-3d-by-desktop-clicks`, `import-3d-remembers-the-file` (import a new file name each rebuild),
`rojo-rbxm-loses-primarypart` (it bit again after a Save to File replaced the asset's .rbxm: the builder sets the
PrimaryPart back to its `Root` part before AssetLoader checks it).
