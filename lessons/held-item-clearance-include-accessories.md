# A held item's clearance check must include the character's accessories

**What happened:** Odyssey 9, 2026-12-04. ANVIL's carbine was checked at 100 / 115 / 125 % before its size was fixed.
The check froze each pose (ready, move, aim, fire, recover) at 8 points and measured how deep the carbine went into
his body parts (UpperTorso, Head, arms). The result was "recover: nothing inside" at every size. A teammate looking
at the recover picture saw the carbine lying against his **beard**, with the muzzle prongs at his nose. The beard is
an Accessory, not a body part, so the check never looked at it. Headsets, hair and helmets are accessories too.

**Fix:** test the held item against everything on the character except the item itself: the body parts **and** every
accessory's Handle (`character:GetDescendants()`, all `BasePart`s outside the item). Accessory handles are often
`CanQuery = false` (see `overlap-check-misses-canquery-off`), so walk them and compare instead of trusting a spatial
query. Then look at one picture per pose. The picture caught it.

**The other way round: boxes overstate.** In the same round an IV stand's bounding box went 0.8 studs into a wall
and into a bed's box, and `GetPartsInPart` with the stand's mesh reported both. A grid of rays against the real mesh
(Include filter = the prop; set `CanQuery` true for the test if needed) found **nothing** past the wall face or inside
the beds, and the picture agreed. Part boxes are bigger than rounded bodies too, so "0.3 studs inside the torso box"
is often a shoulder touch, not a pass-through. Compare with the item at its original size (100 %): if the number is
the same there, it comes from the animation, not the change you are checking.

**Rule:** a clearance check names what it measured ("body parts only"). For anything held or worn, include the
accessories. Before calling something stuck inside, confirm the box result with rays against the mesh, then one picture.
