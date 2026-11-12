# During Play, the MCP's screen capture can show an old frame

**What happened:** Airplanes, 2026-11-12. In a playtest, `screen_capture` ignored `camera_position` and
`look_at_position`, and after the client's camera was set to Scriptable and pointed elsewhere it still returned the
same old frame (World 1's spawn while the player stood in World 3).

**Fix:** check the play by code instead: parts' positions and sizes from the Client data model, whether moving pieces
move between two reads, whether effects exist (a ParticleEmitter's holder, a rising part). Hand the camera back
(`CameraType = Custom`) after any test that touched it.

**Rule:** don't spend captures retrying in Play. Prove it from code, then tell the person what you never saw, and put
"look at it with your own eyes" on the roadmap.
