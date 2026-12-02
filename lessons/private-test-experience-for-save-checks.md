# Real save checks: a new private experience, then Studio and the Roblox Player

**What happened:** Odyssey 9, 2026-12-02. The save checks had to run on real DataStores and real servers without any
risk to the real game's saves.

**Setup:**
- **Create:** Studio → File → Publish As → "Create new experience". Never "Update existing experience".
- **Private by default.** After publishing Roblox says "ready to test! Only available to you and your collaborators".
  Press Done, not Invite or Release.
- **Isolated.** Its DataStores start empty: `DataStoreService:ListDataStoresAsync()` returned none.
  - A second place inside the real experience would share the real DataStores: not isolated.
- **Owner:** the same creator as the game's assets, so the meshes load.
- **The publish dialog** has Team Create (cloud autosave) and Data Sharing (Roblox AI training) on by default. Decide,
  and tell the owner what you chose.
- **Saving in Studio:** Experience Settings → Security → "Enable Studio Access to API Services"
  ([datastores-in-studio](datastores-in-studio.md)).

**Studio Play against it:**
- **Real DataStores:** ProfileStore prints "Roblox API services available - data will be saved".
- **`game.JobId` is `""` in Studio,** so ProfileStore's session lock between servers can't show there.
- **Kicking the only player ends the Studio play session.** Read what was saved from Edit with `GetAsync` on the
  profile key: `MetaData.ActiveSession` is null once the session is released
  ([saving-test-by-kick-in-studio](saving-test-by-kick-in-studio.md)).
- **DataStore permissions over the MCP:** reads worked. A write (`UpdateAsync`) failed with
  "502 ... Access forbidden": that needs the MCP permission `universe-datastores.objects:update`. Ask the owner; don't
  write through game code instead.

**A live server, from the desktop:**
- **Joining:** `Start-Process "roblox://experiences/start?placeId=<id>"` opens the Roblox Player straight into the
  private place, as the logged-in owner.
- **A second launch** rejoins in the same window. That checks a quick rejoin on one PC; two devices still need a
  person.
- **An interrupted save:** `Stop-Process` on `RobloxPlayerBeta` mid-part, then rejoin after a minute.
- **Leaving normally didn't work by click:** Alt+F4 shows Roblox's "New to the Roblox App" dialog (Close / Back to
  Home). Its buttons didn't take synthetic clicks while the game held the mouse in first person. End the process
  instead.
- **No MCP on a live server:** read the result on the screen (objective, HUD), and later read the DataStore from
  Studio.

**Rule:**
- Run every save check in its own private experience.
- Use Studio for most checks; use the Player for a new server, an interrupted save and quick rejoins.
- Two-device session locks and airplane mode need a person with a phone.
