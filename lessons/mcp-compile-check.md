# Check that changed scripts compile before a playtest

**What happened:** on 2026-11-15 (Airplanes) Claude changed `AssetLoader` (a module every plane goes through) while the
owner was in his own playtest, so no test could run. A typo there would have broken his next Play. An offline Luau
compiler wasn't available (downloading one was blocked), and reading the diff again is not a check.

**Fix:** in Edit mode the Studio MCP can compile a script's text without running it:
```lua
local fn, err = loadstring(script.Source, script.Name)  -- fn = it compiles; err = the line and the mistake
```
Run it over every script you changed (10 scripts take one call), and in the same call look for a line you just wrote in
each `Source`, which also proves Rojo synced it. Never call `fn`: this is a syntax check, not a way round the sandbox
(see `mcp-capability-blocks-tools`). It does not find type or runtime mistakes: the playtest still does that.
The Edit side isn't there while a playtest runs, so do it before Play, or wait for the owner to stop.

**Rule:** after editing Luau, compile-check the changed scripts in Edit mode before any playtest, yours or the owner's.
