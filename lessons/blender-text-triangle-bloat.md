# Blender text and curves are triangle bombs: lower their resolution before meshing

**What happened:** Odyssey 9 comms station (2026-12-04). The export refused the antenna mast station: 14,492 triangles
over the 12,000 device budget. One warning placard was 5,568 triangles and a scope trace curve 5,040: Blender draws
every letter curve with 12 steps by default, and a bevelled curve gets bevel rings on top.

**Fix:** before `new_from_object`, set `obj.data.resolution_u = 3` on FONT and CURVE objects and `bevel_resolution` to
1 or less. Letters still read round at stud scale. The station went to 6,320.

**Rule:** count triangles per object (`calc_loop_triangles` on the evaluated mesh) when a budget fails. Labels and
cables are usually the reason, not the shapes you modelled.
