# Waiting for CharacterAppearanceLoaded can hang for good (deferred signals)

**What happened:** in Odyssey 9 the space suit was put on in `CharacterAdded` after
`player.CharacterAppearanceLoaded:Wait()`. After a respawn the player stayed in their own clothes for the rest of the
run. With deferred signals the event can fire before the spawned thread reaches `:Wait()`, and then it waits forever.
It only showed on respawns, not on the first spawn, so normal testing missed it.

**Fix:** ask instead of waiting for the event:
```lua
local t0 = os.clock()
while not player:HasAppearanceLoaded() and os.clock() - t0 < 10 do
	task.wait(0.1)
end
if player.Character ~= character or not character.Parent then return end
```

**Rule:** with deferred signals, never `:Wait()` on an event that may already have fired. Poll the state it reports,
with a time limit, then check the character is still the current one. Test every spawn-time feature after a respawn,
not only on the first spawn.
Related: [head-swapped-after-spawn](head-swapped-after-spawn.md), [phone-first-load](phone-first-load.md).
