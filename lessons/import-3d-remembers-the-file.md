# Import 3D brings back the old version of a file it already imported

**What happened:** in Airplanes (2026-11-17) a gate model was rebuilt in Blender to fix a flickering strip and imported
again from the same path, `art/gates/w1_gates.glb`. Studio showed the same flicker. Measuring the imported meshes in
Studio (a strip 10 studs deep instead of 11, a pillar half a stud off-centre) matched the OLD file exactly, byte sizes
aside: Studio had reused its earlier import of that path from the same session. Two other imports that day were simply
the wrong file (an older `w1_suburbs.glb` and a T-rex `.glb` next to it), and one file was imported three times,
leaving two unfinished grey copies at spawn.

**Fix:** after every rebuild, import a copy with a name Studio hasn't seen this session (`w1_gates_v3.glb`, not
committed), or restart Studio first. Before finishing an import, check it by numbers: the expected children (one
model per biome), and one size that the change was meant to alter. Delete superseded `.glb` files from the folder so
only one file can be picked, and count `Scene` models in the Workspace before running the finishing script.

**Rule:** a re-import is only the new file once a measurement says so. New name per rebuild, one importable file per
thing in the folder, and check the Workspace for extra `Scene` copies.
