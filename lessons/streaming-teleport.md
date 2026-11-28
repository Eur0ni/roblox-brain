# With streaming on, teleports drop players through the floor

**What happened:** players teleported far away (a VIP hall, a cellar) fell, because their client
hadn't loaded the floor there yet.

**Fix:** `player:RequestStreamAroundAsync(position)` before moving them. A big area far away can
be one Atomic model (`ModelStreamingMode = Atomic`) so it streams in whole.

**Rule:** every teleport goes through one helper that streams first.

**But not for short moves** (Odyssey 9, 2026-11-28): `RequestStreamAroundAsync` can wait several seconds, so a
"caught, back to the start" move 30 studs away happened late and undid a later move. Stream only when the target is far
from where the player stands (we use 300 studs); a short move is already loaded.
