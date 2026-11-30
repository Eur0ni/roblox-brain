# Models only the map builder uses still reach every phone if they sit in ReplicatedStorage

**What happened:** Airplanes, 2026-11-21. Rojo put all of `assets/` into `ReplicatedStorage.Assets`, so the map
builder (Edit mode) could find its models. But everything in ReplicatedStorage is sent to every player as they join.
The boss arenas' scenery (708 different meshes) was downloaded on every join although the built arenas already waited
in ServerStorage until a fight; the lane props and gates (2,000+ pieces) came along too. In all, half of the meshes a
phone got from ReplicatedStorage were never used by the running game.

**Fix:** a tiny server module that runs first in the server's start script and moves the builder-only folders into
ServerStorage (`src/server/BuilderAssets.luau` in Airplanes). Edit mode keeps them where Rojo puts them, so the
builder still works. Before moving one, grep `src/` for every reader: a folder the client reads (pet, plane, egg and
boss models, which also draw UI pictures) must stay.

**Also (Snow Day Shovelers, 2026-11-30):** 56 of 57 props moved (474 meshes every phone got at join); one stayed
because a client effect reads it (`BuilderAssets.CLIENT_PROPS = { Snowman = true }`, plus a spec that nothing else is
left). Content a player unlocks later (collectibles) goes per player instead: `per-player-assets-in-playergui`.

**Measure, don't guess:** count the different `MeshId`s per folder and how many of them are NOT already in the
Workspace map: those are the real extra download. (Props looked big, but the map used the same meshes; the arenas'
708 were all extra.)

Related: `count-triangles-before-placing-many`, `part-count`.
