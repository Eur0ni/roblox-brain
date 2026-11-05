# Rojo loses a model's PrimaryPart from .rbxm files

**What happened:** in Airplanes, custom plane models saved as `assets/Planes/<id>.rbxm` came into
Studio through Rojo with `PrimaryPart = nil`. The loader only accepted models with a
PrimaryPart, so it quietly fell back to the brick placeholder. It only looked fine at first
because an older, hand-placed copy was still in the place.

**Fix:** when a custom model has no PrimaryPart, pick it in code. Example: `custom()` in Airplanes
`src/shared/AssetLoader.luau`:
1. the part holding the pivot (`PivotOffset ~= CFrame.identity`): ModelImport puts the pivot and
   the attachments on the PrimaryPart, so this finds the same part;
2. otherwise the biggest BasePart (by volume).

**Second trap (the biggest part isn't always the body):** "biggest part" alone was the first fix.
Airplanes Target 4's glowing ice and Target 5's lava are bigger than their bodies, so the loader
took the glow piece. It had no PivotOffset, so `PivotTo` placed the model by the middle of the
glow piece and the target stood half in the ground. It showed up only after a Rojo restart (until
then Studio still had the PrimaryPart from the import).

**Third trap (a custom pivot doesn't always mean the root):** Airplanes' World 2 targets have moving pieces
with their pivots set on their hinges (a jaw, a petal). The "part holding the pivot" rule would have picked any
of them, and placed the whole model by that hinge. Caught by reading the loader before the real import, then
checked on a small fake import: moving pieces are named `__Rig<Name>`, and the loader skips them. If you give
pieces their own pivots, exclude them from the root search by name.

**Rule:** never rely on Ref properties (PrimaryPart, ObjectValue.Value, constraint attachments
across files) surviving a Rojo-synced `.rbxm`. Restore them in code from something that does
survive (the pivot, an attachment, a name), not from a guess like size. Test in a fresh session
(restart `rojo serve`, no hand-placed copies in the place).
