# Studio's texture memory counter can't measure one model

**What happened:** Odyssey 9, 2026-12-01. `Stats:GetMemoryUsageMbForTag(GraphicsTexture)` before and after spawning a
character gave +5.3 MB, +3.5 MB, +1.0 MB and +0.0 MB in different sessions of the same place; baselines started 5 MB
apart (43.0 and 48.1), because Studio keeps textures it loaded earlier. The mesh counter was steady (+1.9 to +2.1 MB).

**Rule:** don't report a per-model texture number from Studio. Report what is solid (the map sizes Roblox stored,
the pixel count, mesh memory) and measure texture memory on the device (Developer Console) in a test build.
