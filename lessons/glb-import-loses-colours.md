# Roblox's 3D importer drops plain material colours

**What happened:** an own model (a three.js export, 940 parts, about 300k triangles) imported
grey and far too heavy.

**Fix:** `tools/slim-glb` joins pieces by material, simplifies them, and names each piece after
its colour (`C_<hex>`, `Glass_<hex>_<alpha>`, `_glow`). After importing, paint each `C_` piece
with `Color3.fromHex`, make `_glow` pieces Neon, and add one invisible "Collider" box.

For brick models (studs), use `tools/prep-glb` instead: it writes the colours into the names
(`C_<hex>`, `Neon_<hex>`) without simplifying, so the studs stay sharp. The model must be light
already (about 10,000 triangles: low-sided studs).

**Rule:** slim every own .glb before asking the user to import it (each import costs them a round
trip). Compare with one screenshot.
