# Check what gets saved on leave in Studio: kick the player, read the offline store

**What happened:** Snow Day Shovelers, 2026-11-25. Saving had to be tested ("leave and rejoin, nothing lost") in an
unpublished test place, where ProfileStore keeps saves in an in-memory mock (`datastores-in-studio`). A player can't
rejoin a Studio playtest.

**How:** in the playtest, `player:Kick()` from the Server side. The server keeps running and `PlayerRemoving` ends the
session, which writes to the mock. A Studio-only dev command reads it back:
`ProfileStore.New(DataTemplate.STORE_NAME, DataTemplate.TEMPLATE):GetAsync("Player_" .. userId).Data`. The mock is
shared by store name, so a fresh `ProfileStore.New` sees it (only from the game's own required ProfileStore module, so
through DevTools, not from the MCP's separate VM). Compare it with `getData` taken just before the kick.

**Limit:** this checks the save on leave, not the load on join (Reconcile, attributes set from saved values). That
needs a published place with Studio API access, or a real server.

**Rule:** test the leave-save in Studio this way. Write the rejoin test as an open to-do for a published place.
