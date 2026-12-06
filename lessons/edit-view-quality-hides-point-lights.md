# Edit-mode pictures come out black: point lights are off at the Edit graphics level

**What happened:** Odyssey 9, 2026-12-06. A pose row far above the map and a Kie stand-in in a dark room were lit with
PointLights (brightness 0.9, then 2.5) for Edit-mode `screen_capture`s. Every shot was black except Neon parts. An
hour earlier the same kind of light had worked. `settings().Rendering.EditQualityLevel` read `Level01`: at that
level Studio's edit viewport draws no dynamic lights at all, however bright. Bringing Studio to the front changed
nothing.

**Fix:** don't touch the person's Studio settings. For the shot, raise `Lighting.Ambient` and `OutdoorAmbient`
(e.g. 150,140,132 and 110,106,104), keep the old values in a variable, capture, and set them back exactly (read
them back to check). Say in the report that the picture used flat edit light. For the real look (point lights,
bloom, the game's grading), capture in a playtest instead.

**Rule:** a black Edit-mode capture with only Neon showing means the edit quality level, not your lights. Use a
temporary ambient bump and restore it, or capture in Play. Related: `edit-mode-captures-and-graphics-memory`.
