# One texture set for a whole character starved the face: Roblox keeps PBR maps at 1024 at most

**What happened:** Odyssey 9, ANVIL, 2026-12-01. A single shared 1024 texture set for 15 MeshParts left the face, the
NSEA lettering and the emblem blurry. Baking at 2048 doesn't help: reading the uploaded maps back
(`AssetService:CreateEditableImageAsync`) showed every SurfaceAppearance map stored at 1024 x 1024.

**Fix:** three texture sets (Head, Torso = Upper + LowerTorso, Limbs), each its own atlas. Head and torso baked at
2048 and shrunk to 1024 (Cycles bakes have no anti-aliasing, so the shrink cleans the edges). A side-by-side at
2048 / 1024 / 512 and 1024 / 256: colour and normal need 1024 (512 loses stitching and emblems); roughness and
metalness at 256 look the same as 1024, so they ship at 256.

**Rule:** plan texture space per R15 part group, not per character; budget 1024 for colour and normal, 256 for
roughness and metalness, and check by reading a map back from Roblox.
