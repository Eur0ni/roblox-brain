# Studio's 60 fps cap hides what a feature costs

**What happened:** Tidewright, 2026-12-05. The integrated build (21 art islands, cosmetics, a whale with particles,
banner wind) was measured in Studio Play with the art on and off over the same camera path. Both runs: median 16.7 ms,
95th percentile 17.9-18.6 ms. It looked free, but the cap (60 fps, 16.7 ms) only shows that both stay under it.

**Fix / how to read it:**
- Report Studio frame times as "holds 60 fps on this machine", never as "costs nothing".
- Compare what the cap doesn't hide: parts (`Stats.PrimitivesCount`: +900 here), texture and mesh memory, particle
  and animation memory, and spikes (worst frame per 5 s).
- For a real per-feature cost (the "about 5 % frame time" kind of budget) use an uncapped measure: the MicroProfiler
  (Ctrl+F6, needs a person at the screen) or a mid-range phone with the Developer Console.
- Same camera path, same match settings, on and off in separate playtests, so the two runs are comparable.

**Uncapped, without a person (Tidewright, 2026-12-06):** a test LocalScript reads `Stats.RenderCPUFrameTime` and
`Stats.RenderGPUFrameTime` (seconds) every frame (`RunService.RenderStepped`) for 15 s (~900 frames) and sends the
median and p95 through the test remote. These are not capped. Identical rows (on, off, on again) repeated within
0.2 ms GPU and 0.6 ms CPU on an Intel HD 520, enough to see a 1.2 ms layer. For a **cost split**, destroy one piece
after another on the client in the same playtest (by name) and measure after each: one playtest, one camera, no
reload. Example: [[see-through-sea-layers-cost-gpu]]. Keep Studio in front ([[studio-fps-capped-in-background]]).

**Also:** the first 5-10 s of a playtest are loading (worst frames of 1-2 s); start measuring after the match starts.

Related: [[client-numbers-through-a-test-remote]], [[render-memory-follows-pixels]].
