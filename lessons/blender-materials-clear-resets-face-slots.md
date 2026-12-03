# Rebuilding a mesh's material list after writing faces back puts every face on slot 0

**What happened:** Tidewright, 2026-12-03. `apply_bakes.py` re-mapped five approved houses onto shared texture sets.
In a bmesh it set each face's `material_index` (wall set, trim, slate, detail atlas ...), then did
`bm.to_mesh(me)`, then `me.materials.clear()` and appended the new set materials. Every face ended up on slot 0
(the trim strip): the comparison renders showed a house wrapped in damp-band stones, with shutters and the door in
stone. The report gave it away: `per_set: {"TRIM": 5458}`, every triangle on one set.

**Why:** in Blender 4+ `material_index` is a generic face attribute. Clearing a mesh's materials resets or drops it,
so the indices the bmesh just wrote are gone.

**Fix:** put the new slot list on the mesh first, then write the faces:

```python
me.materials.clear()
for s in sets_used:
    me.materials.append(set_material(s))
bm.to_mesh(me)          # the face indices now survive
bm.free()
```

**Check every time:** after a re-material, count triangles per material and print them. One material holding
everything means the indices were lost; also see [blender-material-slot-by-index](blender-material-slot-by-index.md).
