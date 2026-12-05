# Replacing a material in Blender: set the slot by index, then assert what is used

**What happened:** Tidewright, 2026-12-03. The banner script baked a procedural cloth material (`Banner_Cloth_Proc`)
into game maps, then meant to put the baked material (`Banner_Cloth`) on the cloth before saving. The swap looped
over the slots and replaced a slot only when its material's name matched an expected name. The cloth slot already
held `Banner_Cloth_Proc`, which matched nothing, so it was never replaced. Every saved file kept the procedural bake
source, and for a day the "baked texture" previews and stills showed the art-pack picture through the source material,
not the bake. For the placed emblems that drew the emblem too large and too far out. The baked maps themselves were
right; the previews just never used them.

**How it was found:** a v2 Workbench preview came out grey. A five-line inspect script (each mesh's slots, its image
nodes, which node is active) showed the procedural material still on the cloth.

**Fix:** set the slot by its index from the script's own slot list
(`ob.data.materials[MATS.index("Glass")] = mat`), then assert the result before saving:

```python
used = [m.name for m in ob.data.materials]
assert "Banner_Cloth" in used and "Banner_Cloth_Proc" not in used, used
```

**Rule:** after any material swap that a review picture depends on, assert by name which materials the saved object
uses. A preview that looks right is not proof: the source material can look almost the same as its bake. When a
script saves a file for review, keep a small inspect script next to it (`inspect_stageb.py` in Tidewright's banners).

**The other way round (Tidewright, 2026-12-03):** a layout builder gave every piece the whole shared slot list
(Stone, Dressed, Roof, ... Ground), with its faces on one slot. A dressing script set `materials[0]` on the hill, and
the hill stayed plain white in the render: its faces use the Ground slot, not slot 0. Replace the slot whose material
name matches (or the one `polygon.material_index` points at), never "the first slot".

**Use it on purpose (Tidewright, 2026-12-05):** `polygon.material_index` survives a bmesh join and a boolean, so a
builder can tag each part before joining (`figkit.tag_parts(parts, [("Beak", 2), ("Eye", 3)])`: every face of a part
whose name starts with the prefix gets that slot). The material script later reads the slots instead of guessing
parts from normals or positions.
