# A skinned R15 character from Blender: what the Importer wants and what it makes

**What happened:** Odyssey 9, 2026-12-01: ANVIL's soft beard (one mesh bending between the Head and UpperTorso
joints) was proven in an isolated test place. First try worked, after reading Roblox's current docs.

**Build it like this** (Odyssey 9 `art/crew_v2/anvil/export_proto.py`):
- 15 meshes named `<Part>_Geo` (`Head_Geo`, `UpperTorso_Geo`...), one material each, each under 20,000 triangles.
- One armature: `Root` > `HumanoidRootNode` > `LowerTorso` > `UpperTorso` > `Head` and the arms; `LowerTorso` > legs.
  `Root` and `LowerTorso` heads at 0,0,0 (move the model so the game's Root joint is the origin); bones at the joint
  positions, roll 0. No weights on `Root` or `HumanoidRootNode`; at most 4 bones per vertex.
- Rigid parts: every vertex 1.0 on its own bone. A soft piece (the beard): vertices on two bones by height. It can sit
  inside another part's mesh: bones carrying R15 names become the normal R15 joints, so it bends with them.
- FBX: Apply Scalings FBX Units Scale, forward -Z, up Y (the character faces +Z in the file), no leaf bones, no baked
  animation, deform bones only. Flat colours travel as vertex colours.

**Import** (File > Import, desktop clicks if Open Cloud asset scopes are off: `import-3d-by-desktop-clicks`): the
Importer picks Rig Type **R15**, Joint Upgrade by itself; set Scale Unit **Stud** and check the size it shows.

**What it makes:** a Model with an R15 Humanoid, a HumanoidRootPart, the 15 MeshParts (named without `_Geo`), all
skinned, 15 **AnimationConstraint** joints with the R15 names (not Motor6Ds), BallSocket and NoCollision constraints,
facing -Z. It also adds a 2D **face Decal** on the Head: delete it.

**Testing it:** those joints move only in Run/Play, through `Transform` (`animation-constraint-joints`); a Transform set
on the server is not sent to players, so hold a test pose from the CLIENT in PreSimulation. Roblox's default
walk/run/sit animations played correctly. Cost: nine walking ANVILs (75k triangles each) added about 0.7 ms GPU and
2.6 MB mesh memory, no frame time we could measure: triangles are the thing to watch for phones, not the skinning.

**Rule:** a skinned R15 character: `_Geo` meshes, the R15 bone tree from 0,0,0, FBX -Z/Y, Import with R15 + Stud,
delete the face Decal, test joints from the client. Related: `animation-constraint-joints`,
`import-3d-by-desktop-clicks`, `characters-one-first-in-clay`.
