# Moving the character from the server fights the client

**What happened:** walk tests with server-side `Humanoid:MoveTo` jittered and failed, because the
client owns its character's physics.

**Rule:** for walk tests, move the character from the Client side of the playtest (or teleport it
with `PivotTo`). MCP playtests have one player; for two players, start Server & Clients with desktop
clicks yourself (`server-and-clients-from-the-mcp`).
