# Testing low graphics leaves Studio on low

**What happened:** in Airplanes (2026-11-11), a low-quality test set `settings().Rendering.QualityLevel` to Level 1
through the MCP. Afterwards Studio was on "Automatic" instead of the Level 21 it had before, and the person's
playtests looked lowest-quality; the in-game Graphics slider didn't help (it only moves in Manual mode).

**Fix:** set `settings().Rendering.QualityLevel` back to the exact value read before the test (Edit side).

**Rule:** before changing any Studio setting for a test, read it and write the value down; restore that value
in Edit mode when done, check it, and tell the person what you changed. Never leave it on Automatic unless it was.
