# three.js .glb files: hidden scale, moved pieces, marker nodes, "AuxScene"

**What happened:** the Airplanes Target 2 came from three.js's GLTFExporter. Its top node had a
matrix that scaled everything by 0.008, so an import came in tiny (0.2 studs) and grey. After
import, the model wasn't in `Workspace.Scene` but in `Workspace.AuxScene` (three.js's name for
the exported scene), so ModelImport, which only looked for `Scene`, didn't unwrap it. Studio also
adds a `<piece>_Node` model around each MeshPart.

Target 3 (also three.js) had no scale on the top node, but the points themselves were tiny (one
brick = 0.008 units, the whole target 0.19 units tall). Its loose splash bricks were pieces with
their own move and tumble (a `matrix` on each node), several sharing one mesh, and the bullseye
was an empty `HitPoint` node with a position. prep-glb refused all of these ("has its own
move/turn/scale").

**Fix:** `tools/prep-glb` drops a plain scale on the top node and sets the size itself
(`-Scale`). It builds each moved/turned piece's transform into its own copy of the mesh (so
shared meshes stay right), and turns an empty, only-moved node (like `HitPoint`) into that
`Point_` marker. ModelImport treats `AuxScene` like `Scene`, and goes through all descendants,
so the `_Node` models don't matter.

**Rule:** before importing an own .glb, read its JSON (the first chunk): check the top node's
`matrix`/`scale`, every node's transform, the piece names, the materials and the triangles.
Measure the model's height from the accessors' min/max and pick `-Scale` from the height you
want in studs (Airplanes: every target about 16.5 studs tall, Target 3 needed `-Scale 88`),
not from a fixed bricks-per-unit guess. If a saved model is already the wrong size, a per-model
scale number that the loader applies (`Model:ScaleTo`, see [scaleto-is-relative](scaleto-is-relative.md)) fixes it
without a re-import.
