# Hex colours in Blender come out washed out

**What happened:** the first preview of Airplanes' Spirit Blossom trees (2026-11-11) looked pale and greyish. The
script turned `"ff8cc6"` into 0..1 numbers and gave them straight to `obj.color` and the material's Base Color.
Blender reads those as linear colours, so every colour came out lighter and greyer than the hex.

**Fix:** convert sRGB to linear first:
`v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4` for each channel.

**Rule:** any Blender script that takes hex colours converts them to linear. The colour in the piece's name
(`C_<hex>`) stays the plain hex, because Roblox's importer paints from the name, not from the material.
