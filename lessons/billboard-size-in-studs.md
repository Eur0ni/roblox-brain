# A BillboardGui sized in pixels didn't show on a plane model

**What happened:** Airplanes' flap preview (2026-11-12) put "OLD flap" / "NEW flap" labels on two plane models: a
BillboardGui with `Size = UDim2.fromOffset(220, 50)`, `AlwaysOnTop`, `StudsOffsetWorldSpace = (0, 6, 0)`, parented to
the model's root MeshPart. It existed and was Enabled, but never showed in Studio captures. Moving it to PlayerGui with
an Adornee didn't help either.

**Fix:** what the game's working labels do: size in studs, `UDim2.fromScale(9, 2.2)`, and `LightInfluence = 0`. Then
it showed at once.

**Rule:** size world labels in studs (`fromScale`) with `LightInfluence = 0`, like the target labels. If a billboard
"isn't there", try that before anything else.
