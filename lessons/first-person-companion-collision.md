# First person: make NPC companions solid for the player only

**What happened:** Odyssey 9, 2026-11-30. The player could walk straight into ANVIL (the companion) and see the inside
of his mesh. On purpose, the server put the companion and the players in two collision groups that never collide: no
shoving in doorways, simple path-finding. In third person nobody noticed.

**Fix:** keep the server as it is. Tag the companion and standing NPC models (`CollectionService`, e.g. `CrewBody`).
Each client gives every tagged model an invisible upright cylinder (Part, Shape Cylinder, turned 90 degrees round Z),
welded to its root, in the **Default** collision group, `Massless`, `CanQuery`/`CanTouch` false, no bounce and no
friction (`PhysicalProperties.new(0.7, 0, 0, 100, 100)`). It's made on the client, so it only stops that player's own
character; the server, the NPC's path-finding and other players never see it. Switch it off while the player is
downed or seated and while the companion is rescuing them (he must reach them).

**Measured:** eye stops 1.9 to 2.1 studs from his centre, never inside; when the companion is forced to walk through
the player he pushes them gently (in a doorway they end up inside the room, not stuck); rescue still works.
