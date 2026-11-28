# Blender characters into the game as R15 rigs (and every player in a uniform)

**What happened:** Odyssey 9, 2026-11-28. Six script-built crew characters (`Odyssey9/prototypes/crew/build_crew.py`)
had to become walking R15 rigs in the game, and every player had to play in the crew's space suit with their own
face. Four traps cost time:
- **A Humanoid tints visible body parts.** With the coloured pieces as the R15 parts themselves (a MeshPart named
  `LeftUpperLeg` and so on), the left arm and leg drew peach, whatever their `Color` (blue didn't show either). Taking
  the Humanoid out fixed the look; a BodyColors made it worse (it repainted the real colours).
- **`Humanoid:BuildRigFromAttachments()` makes no Motor6Ds in Edit mode**, even on plain parts in the Workspace.
- **Save to File by desktop clicks failed**: with the Explorer at the screen edge (a second screen beside it) the
  right-click menu never opened; it opened only after shrinking the Studio window, and then the person moved windows.
- **The laptop crashed three times that day** (0.8 GB free with Studio and a game open), losing an unsaved build once.

**What worked (Odyssey9 `tools/CrewImport.luau`, `src/shared/CrewRig.luau`, `src/server/Deck/RookieSuit.luau`):**
- **Export:** one `.glb` for all characters, every piece joined per (R15 part, colour) and named
  `<ID>__<Part>__<kind>_<hex>` (kind C plastic, F fabric, M metal, N neon, G glass + alpha); about 16k triangles a
  character (Decimate); shader-only patterns turned into geometry first. Three tiny marker cubes per character (origin,
  one stud to its left, one up) undo the turn the insert adds, exactly. Joint positions go out as a generated Luau
  table. Upload through Open Cloud (the folder must be approved for MCP uploads once).
- **Rig:** each R15 part is an **invisible box** round its pieces, and every coloured piece is welded to it under a
  name that isn't a body part (`LeftUpperLeg_C_E8E4DA`). Rig attachments at the exported joints, Motor6Ds made by hand
  (standard names, living in the part they move), so Roblox's default animations play. A `CrewRig.repair(model)` puts
  joints, welds and PrimaryPart back from names and attachments on every copy (Rojo can drop refs:
  `rojo-rbxm-loses-primarypart`).
- **No Save to File at all:** `InsertService:LoadAsset(<the uploaded pack>)` works in Edit mode from the MCP, so a
  builder script (`CrewImport.build()`, called by BuildWorld) rebuilds the rigs into `ServerStorage.Crew`, and the
  place keeps them like the map. Rebuildable from the repo plus one asset id; nothing for the person to click.
- **Players in a uniform:** on spawn, `humanoid:ApplyDescription()` with a copy of their description that keeps Head,
  Face, HeadColor and Hair/Eyebrow/Eyelash accessories, and sets body parts to 0 (blocky), scales to 1, body type and
  proportions 0, no Shirt/Pants/T-shirt, other accessories dropped. Then weld suit pieces (each stores its `Limb` and
  `LimbOffset` as attributes) to the limbs, hide the covered body parts (their corners poke through), and put the
  display name on the tag with a SurfaceGui. The suit came from a crew member's pieces resized limb by limb onto the
  measured blocky body, so no Blender run was needed while memory was short. Anything hung on the head (a flashlight)
  is moved over if the head gets swapped.

**Rule:** visible character pieces never carry a body part's name; make the Motor6Ds yourself; build own models into
the place from an uploaded asset with a builder script instead of asking for Save to File; on this laptop, check free
memory before opening Blender next to Studio. Related: `model-packs-by-open-cloud`, `mcp-cant-save-to-file`,
`script-built-heads-decals-and-hair`, `jakubs-laptop`.
