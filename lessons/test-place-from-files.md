# A test place from the files: rojo build + the builder + a localhost file server

**What happened:** in Odyssey 9's stability round, Studio had to test a branch in its own worktree while the person
was away (no desk click for Rojo's Connect) and the real place was someone else's. What worked, start to end, with no
clicks:
1. `rojo build -o <scratch>/places/<branch>-<hash>.rbxl` in the worktree, then open it with `Start-Process` (it opens
   as a local file, no Rojo connection).
2. The map: in Edit mode, through the MCP, `require(game.ServerStorage.Tools.BuildWorld:Clone())` (2 s for the whole
   game here). Compile every script with `loadstring` (never called).
3. Changed a script afterwards? A tiny Node server serves the worktree's `src/` and `tools/` on `127.0.0.1`
   (GET `/f?p=<path>`); in Edit mode the MCP sets `script.Source` from `HttpService:GetAsync(url .. "&t=" .. os.clock())`.
   Server modules load once per Play: stop, pull, play. If Studio refuses `127.0.0.1`, use `localhost` (2026-12-17).
4. Bigger changes: just build a new place from the new commit and open it. Close only that window (by its title).

**Rule:** for branch tests, prefer a place built from the files over a Rojo-served shared place: it needs no clicks,
can't overwrite anyone's place, and the place name carries the commit it was built from. The localhost server is for
small edits between builds. Never call this a test of the published place (saves, ids, permissions differ).
Related: [rojo-check-source-before-playtest](rojo-check-source-before-playtest.md), [mcp-compile-check](mcp-compile-check.md).
