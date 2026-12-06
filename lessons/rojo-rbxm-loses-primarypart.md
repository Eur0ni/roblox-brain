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

**Fourth case (Odyssey 9, 2026-12-06): a pack saved again while Rojo runs.** The Earth art packs (a Folder with a Model
`Set` whose PrimaryPart is `Root`) were saved again from Studio with new meshes. The files kept `PrimaryPart` (read
from their PROP chunks), but Rojo's live reload gave Studio `PrimaryPart = nil`, the loader used placeholders, and
BuildWorld's log said "0 art parts" for two areas with no error. In that session: `Set.PrimaryPart = Set.Root`, build
again. After every pack save, read the builder's log for "placeholder" or "0 art parts".

**Fourth trap (the file never had one):** in Odyssey 9, five exported `.rbxm` files (CentrifugeArt, LineupArt,
PlaneExtArt, LeakPipeRepair, SpaceArt) had no PrimaryPart in the file at all, read straight from the binary. Rojo
wasn't the cause there. The loader returned its empty fallback Model, so the keypads were built with no housing.
Every exported set has a child named `Root`, so `AssetLoader.find` now sets `PrimaryPart` from it when missing.
Name the root part the same in every export, and restore from that name.

**Fifth case (Odyssey 9, 2026-12-07): the joints of a rig.** A rigged creature saved as `assets/Kies/Kie.rbxm`
(Motor6Ds + WeldConstraints for the extra meshes). First the server crashed on `SetNetworkOwner` of a nil PrimaryPart.
Then, after a live re-sync of the file, every WeldConstraint came in with Part0/Part1 nil and the welded meshes fell
through the floor; plain Welds lost their parts the same way. Fix that survives: every joint carries a string attribute
`P0` with its Part0's name, its Part1 is always its parent, and the code that clones the model relinks any nil one by
name (Odyssey 9 `src/server/Deck/KieModel.luau`). Give every joined part a unique name.
