# LightingStyle and Technology can't be set by game scripts

**What happened:** in Airplanes' graphics pass (2026-11-11) the client set `Lighting.LightingStyle = Realistic`
inside a `pcall`, and nothing changed: the light stayed Soft and no error showed. The `pcall` hid
"lacking capability PluginOrOpenCloud". `Lighting.Technology` is the same (the MCP can't even read it).

**Fix:** set both in the map builder (Command Bar or the MCP in Edit mode both have the rights), save the place,
and have the game set only the rest (time, ambient, effects, Environment scales, ShadowSoftness) on start.

**Rule:** never put LightingStyle or Technology in runtime code or a live tuning panel. When a property write is
wrapped in `pcall`, `warn` the error, so a blocked write is never silent.
