# A screen that shows for 2 seconds: copy it the moment it appears, then take the picture

**What happened:** Grass game, 2026-11-22. The wheel's result (the field's name big, confetti) shows for 2.6 seconds.
Each MCP call takes a few seconds, so starting the event, waiting and then `screen_capture` always arrived after it
was gone (three tries).

**How:** before starting the event, run a short Client-side call that `task.spawn`s a watcher and returns. The watcher
checks every frame or so for the screen (`wheel.Enabled and wheel.Root.Result.Visible`), waits a moment for the
animation to settle, and puts a copy into PlayerGui: `local copy = gui:Clone(); copy.Name = "Freeze";
copy.DisplayOrder = 50; copy.Parent = playerGui`. The copy holds that frame (positions, rotations, confetti) after the
real one closes. Take the picture, then destroy the copy.

**Rule:** for anything on screen shorter than about 5 seconds, freeze a copy from inside the game instead of racing it
with MCP calls. The same watcher also reports when it really appeared, which is how the wheel's "result at once" bug
was found. Related: `mcp-calls-run-one-at-a-time`, `watching-effects-in-a-playtest`.
