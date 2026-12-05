# A whole room's props in one Blender script and one import (Odyssey 9, the fast route)

**What happened:** Odyssey 9, 5-6 Dec 2026. The owner asked for visible production instead of polish loops ("remaining
spacecraft models and props"). Five ship rooms still had furniture made of Roblox parts. In one evening all five got
Blender models, were imported and dressed in the game: Bunks, Med Bay, Storage, Airlock, Lower deck. That was 4-15k
triangles per room, about 45 minutes per room from script to "looked at in Studio". No bakes and no texture painting.

**How it works:**
- **One Python script per room** builds every prop from shared helpers (`Odyssey9/art/ship/_lib/propmesh.py`: box,
  cylinder, tube, torus, sphere, polygon plate, turned box, cushion, sheet). Coordinates are the game's own (Roblox
  studs, x right, y up, front -Z). A helper turns them into Blender's, so sizes come straight from the room builder.
- **One MeshPart per look:** each mesh is named `<Prop>_<Look>` (`MedBed_Sheet`, `PodHatch_Steel`). In Roblox one placer
  module (`tools/RoomArt`) maps the look to the game's own kit materials (MaterialVariants and colours). So every room
  shares one palette and nothing is baked. UVs are box-projected at the kit's tile size.
- **One import per room:** a single .glb holds all of the room's props, with a Root at the origin. The pack step makes
  a Folder of Models (one per prop, `WorldPivot = Root.CFrame * CFrame.Angles(0, math.pi, 0)` to undo the importer's
  half turn), saved as `assets/<Room>Art.rbxm`.
- **The Dress<Room> builder places the art over the old blocks:** the block becomes `Transparency = 1` and keeps its
  collision, so walking, cover and tests don't change. Art parts don't collide. Where the art is bigger than the block,
  add an invisible collider. Every art branch keeps the old Roblox parts as the fallback when the pack is missing, so
  the code can merge before the import.
- **A lamp lens is its own MeshPart** (`_LensA`, `_LensB`), so the game hangs its light on it.
- **The review:** a Cycles/OptiX render of all the room's props side by side (about 10 s), then one Studio look per room.

**Traps:**
- **A part's own front can end up turned round inside the model.** A decal on "Front" landed inside a crate. Pick the
  face at runtime: compare the part's `LookVector` with the model pivot's.
- **Left and right look mirrored against the concept.** A prop facing -Z shows its local +X on the viewer's LEFT. Hinges
  built at -X came out on the right; build them at +X. (Gear held by the player is the other way round: its +X is the
  shooter's right.)
- **A compile check doesn't catch a runtime nil:** code that used a constant before the file declared it compiled fine
  and failed on the first real run. Run the Dress script once after every change.
- **An edit script that splits on "\n" and joins with "\r\n" can double the CRs** if its text already had CRLF. Check
  with `file <path>` after the edit.
- **Edit-mode screenshots of a dark room are black.** Raise Lighting.Ambient for the shot, then set it back
  (store the old values in an attribute so a crash can't lose them).
- **Wait for the teammate's "free".** Clicks made while another session was in Play opened nothing, but they could
  have.

Related: [concept-art-to-roblox-rooms](concept-art-to-roblox-rooms.md), [glb-import-faces-backwards](glb-import-faces-backwards.md),
[import-3d-by-desktop-clicks](import-3d-by-desktop-clicks.md), [autonomous-asset-import](autonomous-asset-import.md).
