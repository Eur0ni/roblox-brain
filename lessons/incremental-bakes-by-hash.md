# A small texture fix re-ran a 35-minute bake: rebake only what changed, by content hash

**What happened:** Odyssey 9, ANVIL, 2026-12-01. One beard colour correction took about three hours. Measured from the
session log: 76 minutes were waiting on bakes, and every full bake (35 min on the CPU) spent 32 minutes re-baking suit
maps that had not changed. Four full bakes ran in that round.

**Fix:** `game_anvil.py -- rebake` (Odyssey9 `art/crew_v2/anvil/`). Each texture set has two bake groups (body,
hair). `textures/bake_manifest.json` keeps a hash of each group's inputs: its game-mesh faces, its UVs, its sculpt
pieces and the source of the material code that colours it. A rebake recomputes them and bakes only the changed
groups into the existing maps (other islands keep their pixels). The beard fix: 3.6 minutes; nothing changed: 7 s.

**Rule:** hash every input a baked map depends on, and rebake per group. A UV change of the body rebakes the whole set
(islands may have moved): never reuse a map whose mesh or UVs changed ([bake-reuse-breaks-when-neighbours-change](bake-reuse-breaks-when-neighbours-change.md)).
When shared material code changes but a character's output can't (new options with his old defaults), say so and
re-record that character's hashes (`rebake baseline`); the detector rightly can't tell.
