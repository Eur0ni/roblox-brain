# Turn an approved Blender prototype into a game asset with one config, not a rebuild

**What happened:** Odyssey 9 Phase 3 (2026-12-04). The owner approved eight prototypes built with flat procedural
colours (vents, hatches, Med Bay shelf and IV stand, comms station). Rebuilding each one "properly" would have taken a
day per prop and drifted from the approved shapes.

**Fix:** one script (`Odyssey9 art/ship/tools/proto_to_pbr.py -- prop=<name>`) opens the prototype .blend and, from a
small config per prop:
- picks each asset's pieces **by name and region** (object centres in a box; a list of boxes plus `exclude` boxes for
  pieces on a shared border);
- maps every prototype colour to a PBR zone material (paint, steel, rubber...), or to a plain unbaked lens/glass part;
- joins, bakes one set per asset on the GPU, splits the moving groups back out as their own MeshParts;
- exports through the checked GLB exporter and writes `<prop>_assets.json` with the size, origin and **pivots in
  Roblox studs relative to the Root**;
- renders three-quarter, close and first-person shots.
A second tool (`gen_pack_import.js`) turns that JSON into a `pack_import.luau` that builds the Model in Studio right
after Import 3D (PrimaryPart Root, anchored, PivotOffset on every hinge, collision rules).

Small helpers that paid off:
- **borrow**: a piece that only exists in another state of the prototype (a fastener's collar in the "undone" copy)
  can be copied in, moved home and hidden.
- **per-asset cameras** for interiors: an automatic camera outside a duct module only sees the outer walls.

**Rule:** once a prototype is approved, keep its geometry as the source. Production is materials, bake, split, pivots
and an import script, generated from data. Related: [blender-models-for-roblox-checkpoints](blender-models-for-roblox-checkpoints.md), [incremental-bakes-by-hash](incremental-bakes-by-hash.md).
