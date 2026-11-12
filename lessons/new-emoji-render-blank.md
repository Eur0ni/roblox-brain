# New emoji show as blank in Roblox text

**What happened:** emoji newer than Unicode 12 (the ladder, the headstone and most of that newest
block) rendered as nothing in TextLabels.

**Rule:** use older emoji only, or real icon images. Check new emoji in a playtest.

**Old symbols too (Airplanes, 2026-11-12):** "➤" (U+27A4) and "⬇" (U+2B07) drew nothing in FredokaOne, even though
`TextBounds` said 42x100: TextBounds can't tell you a glyph is missing, only a look (screenshot) can. For an arrow,
build it from Frames instead: a rounded bar plus two bars at ±45° meeting at the tip, each with a UIStroke, inside a
holder Frame with a UIAspectRatioConstraint; turning the holder's Rotation turns the pieces with it, and it works in a
BillboardGui too.
