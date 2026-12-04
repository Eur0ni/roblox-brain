# Neon lamps a stud from the eye bloom into one blob: draw them unlit

**What happened:** in Odyssey 9 (4 Dec 2026), a weapon's four green charge lamps showed as separate green squares in
the inspection view, but in first person they became one blue-cyan smear. The art was fine: the game's own code
painted the lamps cyan `Neon` at runtime.

**Why:** Neon glows (bloom) by an amount that doesn't shrink with distance. A viewmodel sits about one stud from the
camera, so the glow of four small lamps merged into one shape and washed out their colour.

**Fix:** no Neon. Each lamp part gets a dull housing colour and a `SurfaceGui` on its two big faces with
`LightInfluence = 0`, a dark rim frame and an inner square frame (0.72 of the face) in the lamp colour. On and off just
change that frame's colour (on RGB 96, 214, 112; off RGB 34, 58, 40, so empty lamps still show where they are). They
read as separate segments at any distance and don't light the room. Code: Odyssey 9 `src/shared/WeaponModel.luau`
`setLamps`.

**Rule:** small indicator lights that the player sees close up (viewmodel, a held tool, a close-up panel) are unlit
`SurfaceGui` frames, not Neon. Keep Neon for things seen from a few studs away. Check indicators in the real first-
person view, not only in an inspection view.
