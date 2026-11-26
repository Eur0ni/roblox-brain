# A 30-minute soak test from the MCP: samplers that outlive the call, and a screen that must stay awake

**What happened:** SnowDayShovelers, 2026-11-26. A leak hunt needed server and client memory every minute for 30
minutes while fake diggers worked (`stress 1800`) and the test player was teleported between the streets every 20 s.
1. A thread started with `task.spawn` inside `execute_luau` keeps running after the call returns, in the Server and the
   Client side alike. So each side got a sampler that adds one line a minute to an attribute (`ServerStorage` /
   `workspace`), read once at the end. No game code was added.
2. In Studio, `Stats:GetTotalMemoryUsageMb()` and the `LuaHeap` tag are the whole Studio process (LuaHeap about
   950 MB with the plugins, swinging ±25 MB with garbage collection), the same number on both sides. Only trends of
   the tags tell anything: Instances, Signals, PhysicsParts, GraphicsParts, GraphicsTerrain, TerrainVoxels, Gui, plus
   `#workspace:GetDescendants()` and the game's own part count.
3. After about 20 minutes without a key press, Windows turned the screen off and Studio stopped drawing: the client's
   `RenderStepped` gave 0 frames from minute 16 (the server's frame time dropped to the 240 FPS cap at the same
   minute). Memory still looked flat, but the client half measured nothing visual.

**Fix:** log the client's frames per minute next to memory, so a stalled client shows as 0, not as a flat line. Wake
the screen with a key press (`tools/desk-click/screen.ps1 front "<place>"` taps Alt) and keep it on during the run:
a hidden PowerShell calls `SetThreadExecutionState(0x80000003)` (continuous + display + system), sleeps the run's
length, then `SetThreadExecutionState(0x80000000)`; it ends by itself. Only while the person is away and said to go on.

**Rule:** a soak is a trend: warm up 3-4 minutes, then every tag and instance count must stay flat. Something that
rises, check whether it's bounded (fill everything again and see it come back down) before calling it a leak.
