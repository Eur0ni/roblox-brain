# Test a server module's logic offline with the Luau CLI when Studio can't be reached

**What happened:** Snow Day Shovelers, 2026-11-25. There was no Studio MCP (`cloned-game-needs-its-own-mcp`), but the
new SnowGrid (depth buffer, clearing a circle of tiles, encoding change batches, snowfall) had to be checked before the
pull request.

**Fix:**
- Download the official `luau-windows.zip` (`gh release download -R luau-lang/luau --pattern luau-windows.zip`) into
  the scratchpad. Nothing gets installed. `luau-compile --null file.luau` checks syntax (exit 0 = fine).
- `luau.exe` has no `io` library, so a small Node script pastes the module's source into the test as a long string
  (`[=====[ ... ]=====]`). The test runs it with `loadstring` + `setfenv` and stand-ins: `game:GetService` returns
  tables, `require` returns the config or a fake remote that records `FireClient`/`FireAllClients`, and `Vector3` and
  `CFrame` are translation-only metatables. `buffer` is built in.
- Loops (`task.spawn` + `task.wait`): make `task.wait = coroutine.yield` and `task.spawn` start a coroutine. Each
  `coroutine.resume` then runs one tick of the loop, so "send now" and "snowfall now" can be stepped by hand.
- Assert on exact results: the 13-tile circle for radius 2, clipping at the grid's corner, no batch when nothing
  changed, decoding the bytes that were "sent".

**Rule:** no Studio is no reason to ship untested logic. Run the real module file with stand-ins, and say plainly
in the pull request what still needs Studio (looks, two players, phones).
Related: `mcp-separate-vm`, `cloned-game-needs-its-own-mcp`.
