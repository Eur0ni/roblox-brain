# Fix a baked area mesh without a rebake: patch it in Blender and keep its box

**What happened:** Odyssey 9, 2026-12-06. Small art faults in big baked area meshes (old extinguisher cylinders inside a
props mesh, holes beside a door frame, z-fighting faces in a pod) would each have cost a full rebake and re-import of the
area. Patching the mesh instead took minutes each.

**How:**
- Open the area's `_pbr.blend`, change only the islands or faces at fault in a small script, export that one object.
  Remove islands by vertex count + box centre (`art/earth/patch_islands.py`); move faces a few hundredths for a z-fight
  (`art/earth/centrifuge/patch_pod_zfight.py`); add faces for a gap (`art/earth/drill/patch_door_corners.py`).
- New faces on a TILING texture get UVs from a plane fitted to the neighbouring faces' UVs (least squares on (z, y) -> u,
  v; check the fit error is ~0, or the faces aren't one planar tiling). Unique bakes can't take new faces this way.
- Assert the mesh's bounding box didn't change: then the swap in Studio is "new MeshPart, same CFrame and properties,
  move the SurfaceAppearance over", with no repositioning (the importer centres a mesh on its box).
- Save the area's `.rbxm` from a uniquely named workspace copy, re-run the placer, and check from the player's camera.
