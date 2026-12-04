# Testing low graphics leaves Studio on low

**What happened:** in Airplanes (2026-11-11), a low-quality test set `settings().Rendering.QualityLevel` to Level 1
through the MCP. Afterwards Studio was on "Automatic" instead of the Level 21 it had before, and the person's
playtests looked lowest-quality; the in-game Graphics slider didn't help (it only moves in Manual mode).

**Fix:** set `settings().Rendering.QualityLevel` back to the exact value read before the test (Edit side).

**Rule:** before changing any Studio setting for a test, read it and write the value down; restore that value
in Edit mode when done, check it, and tell the person what you changed. Never leave it on Automatic unless it was.

**Measuring at several levels** (Odyssey 9, 2026-12-02):
- `QualityLevel` can only be set from Edit: in Play the MCP says "Edit datamodel is not available in Play mode". So
  run one Play session per level, and visit the same spots in each.
- Automatic resolved to level 1 in a playtest on Jakub's laptop.
- `EditQualityLevel` is a separate setting (the editor's own). Read it, but leave it alone unless you changed it.
- Studio Play runs the server and the player in one process: its frame rate is a desktop ceiling, not a client or
  phone number.
