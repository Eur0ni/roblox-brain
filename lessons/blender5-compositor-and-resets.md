# Blender 5 scripts: the compositor moved, and resets break cached materials

**What happened:** Airplanes' thumbnail scripts (2026-11-13/14, Blender 5.2) failed in two ways. `scene.node_tree`
and `scene.use_nodes` don't exist any more, so the bloom code crashed. And a script that renders several pictures
in a row (`bpy.ops.wm.read_factory_settings` before each) crashed on the second one with "StructRNA of type
Material has been removed": a module kept a dict of materials from the first picture.

**Fix:**
- The compositor is a node group now: make `bpy.data.node_groups.new(name, "CompositorNodeTree")`, give it an Image
  output socket (`tree.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")`), link
  Render Layers -> Glare -> `NodeGroupOutput`, set `scene.compositing_node_group = tree` and
  `scene.render.use_compositing = True`. The Glare node's options are inputs now (`Type`, `Quality`, `Threshold`,
  `Size` 0..1, `Strength`), not properties.
- Clear every cache of Blender data (materials, meshes) right after a reset.
- Also new in 5.x: the Array modifier's fixed offset is `constant_offset_displace`.

**Rule:** in Blender 5 scripts, set up the compositor as a node group, and never keep Blender data across
`read_factory_settings`. Working code: `Airplanes/prototypes/marketing/icon_settings.py` (`bloom`).
