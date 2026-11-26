# Working in a Blender that already has someone's unsaved work

**What happened:** for Odyssey 9's crew sheet (2026-11-26) the open Blender held another game's unsaved scene (Snow
Day's truck and houses, about 880 objects), maybe from another Claude session. Clearing the scene or "Save As" would
have lost or moved that work.

**Fix:**
- Build in your own new scene: `bpy.data.scenes.new("O9_CrewProto")`, link objects to `scene.collection`, and never
  change the window's active scene.
- Render that scene without switching to it: `bpy.ops.render.render(write_still=True, scene="O9_CrewProto")`.
- Save only your scene to its own file: `bpy.data.libraries.write(path, {scene}, fake_user=True)` (it brings the
  objects, meshes and materials it uses). The open file keeps its own path and its unsaved work.
- A sheet with two rows (front, then turned 35 degrees): render twice, read both with `image.pixels.foreach_get`
  into numpy, stack them (Blender rows go bottom-up, so the bottom picture comes first) and save one PNG.

**Rule:** look at the open scene first (`get_scene_info`). If it isn't yours, add a scene, render by name and write
only your scene. Script: Odyssey 9 `prototypes/crew/build_crew.py`.
