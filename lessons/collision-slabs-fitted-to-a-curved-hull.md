# Collision for a curved hull: slabs fitted to the baked skin by rays

**What happened:** Odyssey 9, 2026-12-06. The zero-g aircraft's art had no collision of its own: the old greybox blocks
were it, so you walked through the nose and the tail, and invisible greybox wings and engines stood in the air beside
the fuselage. Box colliders by hand can't follow a fuselage, and a MeshPart's own collision would be precise but heavy
and closes the open crew door unpredictably.

**How:** in Blender, cast rays inward to the fuselage's axis at stations along it (more round the door) and 12 sectors
round it; one thin slab per quad of four hits, its outer face through the hits' mean, the thickness inward. Quads with a
miss (an opening) split finer and then stay open; quads where the real skin dips below the slab (a concave corner) split
finer, and if one still stands out it is left out. Write the slabs as data (position, right, up, size) for a Luau
builder that makes invisible parts. Render the slabs red over the art to check nothing stands out and the openings stay
open. Then switch off the old greybox blocks that no longer match anything you see. Odyssey 9:
`art/earth/zerog/gen_plane_collision.py`, `tools/PlaneCollision.luau` (423 slabs, fine for speed).
