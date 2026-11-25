# Per-player gates and doors: local copies on each client, and the server sends trespassers back

**What happened:** Snow Day Shovelers, 2026-11-25. Each street has a solid gate in the square. A street opens for a
player by date and by their own progress, so the same gate must stop one player and let their friend through.

**First try (replaced the same day):** collision groups, all on the server: one group per gate (`Gate<n>`), one per
"open up to k" level (`Open<k>`) that doesn't collide with gates up to k, set on every character part. It worked, but
it used 2 groups per gate of Roblox's 32 and still didn't stop a cheat (a client can move its character anywhere).
The person asked for the simpler way below.

**How (Snow Day Shovelers `client/GateController.client.luau` + `server/Streets/StreetService.luau`):**
- At start the server moves the map's gate models from the workspace to `ReplicatedStorage.Gates.<n>`, so nobody
  shares a real gate.
- Each client clones the gates still shut for it into its own folder (`workspace.MyGates`), reading one attribute
  (`StreetsOpen`), and destroys a copy when its street opens. A local part collides with the local character, so the
  gate stops only that player. Before the attribute arrives, treat every gate as shut.
- The server is still the boss: twice a second it finds the street each player stands on and sends anyone on a
  street that isn't open for them back in front of its gate, with a toast. Digging there is refused too
  (`server-checks-teleports`).

**Tested:** the local gate stopped a new player (x 57.1); deleting it on the client and walking in got them sent
back within 0.5 s; with the street open the copy was gone and they walked in and stayed.

**Rule:** a door that opens per player = a local copy on each client for the look and the bump, plus a server
position check for the rule. No collision groups needed. The gate's look stays the artist's model (it's what gets
copied).
