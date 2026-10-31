# With streaming on, teleports drop players through the floor

**What happened:** players teleported far away (a VIP hall, a cellar) fell, because their client
hadn't loaded the floor there yet.

**Fix:** `player:RequestStreamAroundAsync(position)` before moving them. A big area far away can
be one Atomic model (`ModelStreamingMode = Atomic`) so it streams in whole.

**Rule:** every teleport goes through one helper that streams first.
