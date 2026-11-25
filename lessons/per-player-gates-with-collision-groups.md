# Per-player gates and doors from the server: collision groups

**What happened:** Snow Day Shovelers, 2026-11-25. Each street has a solid gate in the square. A street opens for a
player by date and by their own progress, so the same gate must stop one player and let their friend through. The
usual trick (the client sets `CanCollide = false` on its own copy) needs client code, and that was the other
person's files.

**How:** collision groups, all on the server. Streets open in order, so a player's state is one number, `StreetsOpen`.
- Each gate's parts go into `Gate<n>`. The groups `Open2`..`Open12` are made once; `Open<k>` doesn't collide with
  `Gate2`..`Gate<k>` (`PhysicsService:CollisionGroupSetCollidable(open, gate, id > k)`). Players with only street 1 open
  stay in `Default`, which collides with every gate.
- On `CharacterAdded`, when `StreetsOpen` changes, and on the character's `DescendantAdded`, set every BasePart's
  `CollisionGroup` to `Open<k>`. The property replicates, so the client's own physics lets them through.
- `IsCollisionGroupRegistered` before `RegisterCollisionGroup`.
Tested: a shut gate stopped the walk at the gate (x 57.1); after the street opened the same walk went on to x 87.5.

**Limits:** Roblox allows 32 groups. N gates use about 2N; with progress that isn't in order you'd need one group per
combination, so then use the client trick. How the gate looks (open or shut for each player) is still the UI's job: it
reads the same attribute.

**Rule:** for a door that opens per player, put the rule on the server with one collision group per level. Write the
group count in the design doc so nobody runs out.
