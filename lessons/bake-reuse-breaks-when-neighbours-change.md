# A re-used bake no longer fits when the module's mesh changed, even if "nothing" changed

**What happened:** Odyssey 9, 2026-11-29. The corridor kit's bake script re-uses finished texture sets (so a stopped
bake can carry on). Later the doorway module shrank from 16 to 14 studs and a mirrored doorway joined the end of the
run. Only the doorway modules were re-baked. In Roblox, module A0 looked grungy and dark on both walls (pipe and
cable patterns where clean ivory panels should be), while A2, which used the same texture images, looked right.

**Why:** the bake joins each module's parts and strips faces hidden by the neighbouring modules before Smart UV
Project. A0 used to end the run (next to an end rib); now the new doorway follows it. Different neighbours, different
hidden faces, a different unwrap, and the old images no longer matched. A2's neighbours hadn't changed, so its
(identical, older) unwrap still matched. A0 and A2 even shared one Structure set to save memory, which only works
while their unwraps are identical.

**Fix:** delete the module's texture sets and bake it again; never share a Structure set between variants (export
script comment); after any change to the run (a module's length, order, or a new module), re-bake every module whose
neighbours changed, not only the one you edited.

**Rule:** a baked texture belongs to one exact mesh. Re-use finished sets only when the mesh is byte-for-byte the
same. When in doubt, compare in Roblox: the same images on two parts that look different means the unwraps differ.
