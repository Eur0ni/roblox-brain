# A builder pressed twice builds half the world twice

**What happened:** on 2026-11-17 (Airplanes, World 4) the rebuild command `MapBuilder.world("world4")` was pressed three
times in the Command Bar. A build takes a few seconds and calls `task.wait()` between pieces (so Studio doesn't freeze),
so the second press started while the first was still building. It deleted what the first had built so far, then both
went on building: the end of the world (four eras, the lane's end, the Rift, the background, the barrier) stood twice.
Nothing errored, and it was saved into the place.

**The fix:** a builder that yields refuses a second press while it runs. A module-level flag doesn't work (every press
`require`s a fresh `:Clone()`), so mark the map itself, with the wall-clock time (`os.clock` restarts with Studio, and a
saved mark from an old session would block for ever):

```lua
local since = map:GetAttribute("BuildingSince")
if type(since) == "number" and os.time() - since < 300 then
	return "Still building: wait for its 'built' message, then try again."
end
map:SetAttribute("BuildingSince", os.time())
local ok, result = pcall(buildWorld, ...) -- pcall can yield in Luau
map:SetAttribute("BuildingSince", nil)
if not ok then error(result, 0) end
```

A crashed build lets go after 5 minutes by itself.

**How to spot it:** count the map's pieces by name after a build (`map:GetChildren()`, names that appear twice), and say
"press it once and wait for the built line" in the build's how-to.
