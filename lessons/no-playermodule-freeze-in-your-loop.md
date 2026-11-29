# No PlayerModule: freeze the player in your own per-frame loop

**What happened:** Odyssey 9, 2026-11-28. Cutscenes had to stop the player walking. Two tries failed:
1. A server `Humanoid.WalkSpeed = 0`. The game's own client script set WalkSpeed every frame (walk/sprint), and the
   local character's physics runs on the client, so the server's 0 never held.
2. `require(PlayerScripts.PlayerModule):GetControls():Disable()`. This Roblox build has **no PlayerModule** in
   PlayerScripts (only the game's scripts and `RbxCharacterSounds`; movement and camera run in the engine). The
   `WaitForChild("PlayerModule")` yielded forever ("Infinite yield possible") and nothing froze.

**Fix:** one condition in the client loop that already owns WalkSpeed: while a player attribute is set (the server sets
`Chapter1Frozen`), hold `WalkSpeed` and `JumpPower` at 0, exactly as it does while downed. The server only flips the
attribute; the client does the freezing.

**Rule:** don't build on PlayerModule (check `PlayerScripts:GetChildren()` first). If a client script writes WalkSpeed
every frame, that script is the only place a freeze works: add the condition there, driven by a server-set attribute.
Related: [story-parts-with-dev-jumps](story-parts-with-dev-jumps.md).
