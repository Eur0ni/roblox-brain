# Few pictures, and where a Studio capture lands on disk

**What happened:** Airplanes, 2026-11-19. A brief asked for before and after screenshots of every stage, the tour
and more. About 35 captures later (plus desktop pictures for an import) Jakub stopped the work: "u r sending wayy too
many screenshots no need for that many". Every capture shows up in the conversation and costs usage, also the ones
taken "only to check".

**Fix:** check by code and say it in words: count the props per stage, measure how close they come to the lane, read
`Stats.SceneTriangleCount` and `SceneDrawcallCount` from a camera spot, watch a moving thing with a client script
that records where it was (the pterodactyls: "the furthest any got was 10 studs before the gate"). A picture only
where words can't do it, one per finished thing.

**Good to know:** the Studio connection's `screen_capture` saves each picture as a file:
`~/.claude/projects/<project>/<session>/tool-results/mcp-Roblox_Studio-blob-<number>.jpg`. Copy it from there into
the repo when a picture is wanted for a report; no desktop screenshot is needed. In a playtest it shows the running
game (a cutscene: call it a few times in a row, about one picture every 3 seconds).

**Rule:** even when a brief asks for many pictures, take the fewest that answer it (one overview, not eight stages)
and say so. Related: `mcp-capture-works-in-playtest`, `play-capture-stale-frame`, `timed-moments-need-a-burst`.
