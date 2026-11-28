# Script-built stylized heads: decals, hair and beards that break

**What happened:** Odyssey 9, crew round 4 (2026-11-28): six stylized R15 crew built by one Blender script
(`Odyssey9/prototypes/crew/build_crew.py`), the follow-up to `stylized-heroes-realistic-monsters`. The first render
looked fine from far away, and four things broke up close:
- **Name tags showed as "( )".** A tag made as one flat face (an n-gon outline) and pressed onto the round chest kept
  a flat middle, which sank behind the curved suit. Only the two rounded ends stuck out.
- **Hair locks sank into the head.** Locks grown from one root point under the beanie went straight down while the
  round head bulged out below the hat, so only the curled tip poked through: a brown dot by the eye that read as a mole.
- **A beard of spheres read as blisters.** Round "frizz" lobes on the front of a spade beard looked like spots.
- **One wide flat ribbon of fringe read as a folded sheet**, and dark noise patches in the hair colour read as stains.

**Fix:**
- Build any decal wider than about 0.2 studs from a subdivided shape (`sbox_bm(size, 0.3, n=8)`), so every vertex
  follows the surface when it's pressed on. Small text on it can stay as it is, pressed a little further out.
- Hair that runs along a head: ray-cast the head's surface for every point of the lock and offset from that point
  (`curl_locks` in the script), never from one root point.
- Beards: long tapered clumps (tubes) that flow down and gather at the point; round lobes only along the outline.
- Fringes: 3 or 4 narrow, pointed locks fanning from a side part, plus one short lock the other way. Keep the hair's
  colour noise to near tones (dark patches look like dirt).
- Text as a mesh: `bpy.data.meshes.new_from_object()` on a FONT object (if that comes back empty, link the object and
  use `scene.view_layers[0].depsgraph`), then map font (x, y, z) to (x, -z, y) so it faces -Y.

**Rule:** render a strip of face close-ups and one turned close-up before the full sheet; decals, hair and beards are
where script-built characters break, and the line-up is too small to show it. Bonus from the same round: identical
twins read apart at a glance when one is built as the other's mirror image (fringe over the other eye).
