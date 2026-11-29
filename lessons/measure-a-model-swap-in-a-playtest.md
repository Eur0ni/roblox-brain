# Measure a model swap in a playtest: real render stats, a held camera, and the far-away close-up

**What happened:** Tidewright, 2026-11-29, validating a new ship model (v1 vs v2) through the Studio MCP.
1. `SceneAnalysisService:GetTriangleCompositionAsync()` (Client datamodel, in a playtest) gave real triangles and draw
   calls per render pass. Comparing v1 and v2 at the same camera showed v2 costing +58k triangles at a phone view where
   12 board ships could only add ~26k. Removing one model for one measurement found it: the **harbor's close-up
   ship (37k triangles, shadows) still rendered from the match camera, 950 studs away and off screen** (~36k
   triangles, 16 draw calls). Fix: that ship swaps to its light LOD beyond 320 studs.
2. Studio FPS on a busy laptop was useless for comparing (28 and 60 FPS for the same scene a minute apart).
   GraphicsTexture memory didn't move between v1 and v2 either. Triangles and draw calls were the stable numbers.
3. Setting `CurrentCamera.CFrame` from the Client datamodel was overwritten by the player camera. Holding it with
   `RunService:BindToRenderStep("_ReviewCam", Enum.RenderPriority.Last.Value, fn)` worked. Afterwards a
   ProximityPrompt didn't fire on an injected E until the camera was back on `Custom`.
4. `DevTools:Invoke(cmd, ...)` passes the **player first** (`Invoke("timers", player, 900)`); without it the first
   number became the player and the orders phase was set to 8 s.
5. A Workspace attribute set from the Client datamodel changes only that client: perfect for a live A/B switch of
   client-side art without touching the server.

**Rule:** compare art versions by triangles and draw calls from SceneAnalysisService at fixed camera distances (use the
game's own dev camera attributes), never by Studio FPS. When a number is too high, remove one suspect at a time and
measure again: close-up models far from the camera still cost. Give every close-up model a far LOD, not only the
board pieces. Put Studio's graphics quality back to the owner's level afterwards.
