# Sunken mortar in a Voronoi rubble wall: test the cell centre, not only the edge

**What happened:** Tidewright, 2026-12-03. The harbor's random-rubble wall (triplanar Voronoi stones, mortar in the
gaps) showed sharp light "shards" between the stones in close-ups: thin pointed slivers where three cells met and
where a tiny cell sat between big ones. The mortar mask was built only from Voronoi distance-to-edge, so a small cell
became all edge, and its spalled (chipped, sunken) area turned into a bright splinter.

**The fix:** decide per stone, from its own centre:
- Voronoi F1 also gives the cell's **Position** output. Scale it back to the texture space and feed it to a second
  Voronoi: its distance at the centre is one random number per stone (`deep` = this stone sits back).
- Round the spall with `min(distance_to_edge, 0.6 - F1_distance)`, so it fades towards the corners instead of
  running out into points.
- Multiply the gap mask by `deep` and by that rounded distance. Small cells now read as small stones or pinning
  stones, not shards.

**Rule:**
- In any Voronoi-based mask (stones, cobbles, tiles, scales), an edge-only test makes slivers wherever cells are
  small. Base the per-stone choices on the cell centre (F1 Position), and round the shapes with F1 distance.
- Check the fix on a crop of the worst spot, the same crop before and after (`find-a-blotch-before-fixing`).
- The same day, the dressed stone (sills, quoins, plinth) read as wood: a "tooling" wave plus vertical rain streaks
  made parallel stripes. Stone wants mottling at two sizes, specks, pits and chipped edges, and very few streaks.
