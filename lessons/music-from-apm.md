# Pick music from APM, and give bosses their own track

**What happened:** Airplanes' first background track, "Playtime" (happy and bouncy), was called
"genuinely the worst" by the team (2026-11-09). They wanted chill lo-fi, with dramatic music for
boss fights. A Creator Store search for "lofi" gives mostly `DistrokidOfficial` uploads: some are
named after films and games, and any of them can disappear.

**Fix:** search with `search_asset` (`assetType: "Audio"`, `scope: "creator_store"`, `priceFilter:
"free"`, `verifiedCreatorsOnly: true`) and keep only **`APMOfficial`** results: Roblox licenses APM
for every game, so they play in any copy. `MarketplaceService:GetProductInfo` (in the Server or Edit
VM) gives the description: genre, length, mood. A "Bed Version" has no lead melody, so it suits
background music. Picks we used:
- Calm lo-fi: "Sunset Chill (Bed Version)" `9046862941`. Others from the same album: "Poolside"
  `9046863253`, "City Lights" `9046863579`, "Violet Clouds" `9046864489`.
- Boss fights: "Edge Of Extinction" `9043171470` (orchestra, choir, drums, 160 s). Others:
  "Battleground" `9048541013`, "Empire At War" `1839417412`.

Switch tracks on the client from the player attribute that says they're in the fight: tween the calm
track's volume to 0 and pause it, start the boss track from 0 and tween it up (1.5 s, Sine), then
the other way round afterwards. Put both tracks in the "Music" SoundGroup, so the Settings slider
still works.

**Rule:** ask the genre first (calm lo-fi suits simulators and AFK play). Claude can't hear a track,
so put 2-3 other ids in a comment beside it and have someone listen once.
