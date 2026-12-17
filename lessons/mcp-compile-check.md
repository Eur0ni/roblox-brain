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

**When Rojo isn't running** (Airplanes, 2026-11-18: the owner starts Rojo himself, and a global Luau install was
blocked), Studio still has the old `Source`. Serve the files read-only to Studio instead: a 10-line Node script in the
scratchpad that answers `GET /src/...` and `/tools/...` from the repo, bound to `127.0.0.1`, exiting by itself after
15 minutes, run in the background. In Edit mode, `HttpService:GetAsync("http://127.0.0.1:<port>/src/server/X.luau")`
then `loadstring(text, path)` checks each file. (Tidewright, 2026-12-17: on that Studio `HttpService` refused every
`http://127.0.0.1:<port>` request but `http://localhost:<port>` worked; if one is refused, try the other.) The one exception to "never call `fn`": a module of pure maths that
touches no Instance and changes nothing (a boss's poses) may run with a stub `script`/`require` (`setfenv`), called
over its whole timeline to look for nil maths and NaN. It reaches nothing the sandbox guards, so it's a test, not a
way round it.

**Rule:** after editing Luau, compile-check the changed scripts in Edit mode before any playtest, yours or the owner's.

**Luau has no tuple types (Tidewright, 2026-11-27):** `local specs: { { string, number, () -> () } } = {...}` is a
parse error ("Expected '}' ... got ','"), so the whole HUD script failed to load. The compile check caught it before a
playtest. Write `{ { any } }` and say in a comment what each slot holds.
