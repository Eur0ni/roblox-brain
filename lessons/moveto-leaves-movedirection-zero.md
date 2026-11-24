# Humanoid:MoveTo leaves MoveDirection at 0: anything that waits for "the player is walking" never fires

**What happened:** Grass game, 2026-11-24. A scripted player for a pacing test walked with `Humanoid:MoveTo` and the
game's "Auto" cutting on (it cuts while the player walks). It crossed the whole field at full speed and cut nothing:
Auto checks `Humanoid.MoveDirection`, and MoveTo walks the character without setting it (it read 0, 0, 0 at 16 studs
a second).

**Fix:** steer with `Humanoid:Move(direction)` instead, from a render step bound right after Roblox's own controls
(`RunService:BindToRenderStep("Pilot", Enum.RenderPriority.Input.Value + 2, ...)`); from anywhere else the controls
overwrite it with zero every frame. MoveDirection is then set like a real player's. A ready script: the Grass game's
`tools/playtest/pilot.luau`.

**Rule:** a scripted test player moves the way a real one does (Move, not MoveTo) whenever the game reacts to
"walking". Check that it cut, collected or scored something in its first minute. Related:
`moveto-stops-after-8-seconds`, `time-the-first-minutes`.
