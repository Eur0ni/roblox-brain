# Get client numbers into the MCP log through a test RemoteEvent

**What happened:** Tidewright, 2026-12-05. Frame times, memory and counts of decorative objects only exist on the
client, and client prints never reach the MCP's playtest log. A TextLabel plus screenshots worked, but cost a picture per
reading.

**Fix:**
1. In Edit mode, add a temporary LocalScript (the probe) to `StarterPlayerScripts` (scripts can't set `Source` during a
   playtest, so add it before Play). It waits for `ReplicatedStorage.StageEReport`, collects numbers each 5 s and
   `FireServer`s one line.
2. The playtest's server script (`run_script_in_play_mode`) creates that RemoteEvent first and prints every line it
   gets. Now the client numbers sit in the MCP result next to the server's marks.
3. Remove the probe before saving the place (or save before adding it).

What the probe can read: `RenderStepped` dt (median, p95, worst), `Stats:GetTotalMemoryUsageMb()`,
`Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture ...)`, `Stats.PrimitivesCount`, and any counter a
client module exposes (`BannerWindLive.counts()`). `Stats.RenderCPUFrameTime` / `RenderGPUFrameTime` read 0 from a
script: use the MicroProfiler for those.

Code: Tidewright `test/studio/StageEProbe.client.luau`.
Related: [[studio-fps-cap-hides-cost]], [[mcp-capture-works-in-playtest]].
