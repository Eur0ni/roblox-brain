# three.js .glb files: a hidden scale and an "AuxScene" wrapper

**What happened:** the Airplanes Target 2 came from three.js's GLTFExporter. Its top node had a
matrix that scaled everything by 0.008, so an import came in tiny (0.2 studs) and grey. After
import, the model wasn't in `Workspace.Scene` but in `Workspace.AuxScene` (three.js's name for
the exported scene), so ModelImport, which only looked for `Scene`, didn't unwrap it. Studio also
adds a `<piece>_Node` model around each MeshPart.

**Fix:** `tools/prep-glb` drops a plain scale on the top node and sets the size itself
(`-Scale`). ModelImport treats `AuxScene` like `Scene`, and goes through all descendants, so
the `_Node` models don't matter.

**Rule:** before importing an own .glb, read its JSON (the first chunk): check the top node's
`matrix`/`scale`, the piece names, the materials and the triangles. Measure the brick size from
the vertices (the stud spacing) before picking a scale.
