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

## Vertex colours come in almost black

**What happened:** Airplanes Target 5 (a three.js export) coloured each piece per corner
(`COLOR_0`: the body had 5 rock colours, the lava piece 2) instead of one material per piece.
Studio kept the vertex colours, but as the file's raw linear values, so they render almost black
(`#1c1a20` came in as `#020203`). The imported parts showed plain grey, and a Neon part can glow
in one colour only, so painting them by hand wasn't possible either.

**Fix:** `tools/prep-glb` splits a piece whose vertex colours hold real colours into one piece per
colour (`Body_1_C_1c1a20`, `Body_2_C_2b2930`, ...) and drops `COLOR_0`. Grey vertex colours
(R = G = B) are only shading (Target 2's) and are left alone. To see what a file holds, read its
`meshes[].primitives[].attributes`: `COLOR_0` there means vertex colours.

**Rule:** keep the original `.glb` in `models/src/`, never next to the prepped one in
`models/out/<name>/`. The user imported the original twice by mistake (it sat in the same
folder): it came in grey and 2.7 studs tall. In the import steps, name the exact file to pick.

## Or keep the vertex colours: write them as sRGB numbers

**What happened:** Tidewright Q24 (2026-12-06), a sea in four tiles with deep, coastal-shelf and shallow colours
painted per corner (`COLOR_0`), exported from Blender with the colours in linear values as glTF asks. Imported
through Studio's 3D Importer, the tiles drew black.

**Why:** Studio reads the numbers in `COLOR_0` as if they were already sRGB. Linear values are much smaller numbers,
so dark sea colours land near black.

**Fix:** in the exporter, convert each colour to sRGB before writing it (`c <= 0.0031308 ? 12.92c :
1.055c^(1/2.4) - 0.055`), and do any mixing in linear first. The re-imported tiles matched the Blender colours.
When a smooth colour gradient matters (water, ground), this is better than splitting by colour.

## Image-less and Overlay parts come in grey (Tidewright Q26, 6 Dec 2026)
Pines exported with their needle images imported fine, but the trunk (colour only, no image) came in Studio grey,
and the needle core's SurfaceAppearance uses AlphaMode Overlay, which shows the part's own Color where the image is
see-through: grey again. The trees looked white. **Fix:** set Material and Color for those parts in the builder (the
same table the game already uses for that material, e.g. dark green under needles, brown bark).
