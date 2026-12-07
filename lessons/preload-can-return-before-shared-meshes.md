# PreloadAsync can return while meshes another request asked for are still loading

**What happened:** Tidewright Q28, 7 Dec 2026. Close-up island copies are prepared off screen, preloaded with
`ContentProvider:PreloadAsync({copy})`, and swapped in only after that. A Studio probe that checks
`GetAssetFetchStatus` for every MeshId at the moment of the swap found one copy (G3) with 14 picture-frame meshes still
`Loading` for 0.3 s: another copy had requested the same meshes first, and the preload did not wait for them.

**Fix:** after `PreloadAsync`, collect the copy's unique MeshIds and wait (a frame at a time, with a cap, here 2 s)
until none reports `Loading` or `None`. In the next run every copy appeared with all meshes loaded. Keep the probe:
"what does the island show at the swap, and are its meshes there" is what found the original floating buildings.

Related: [[mcp-preload-reports-false-failures]], [[park-pooled-rigs-dont-unparent]].
