# A respawn mid-mission must not strand the player

**What happened:** Odyssey 9's Chapter 1, 2026-11-28. Reading the missions with "what if they press Reset here?" found
two dead ends that no normal playtest hit:
1. The armory's key blaster was a Tool handed out once by a pickup prompt that then disappeared. A respawn empties the
   backpack, so after losing signal in the boss fight there was no gun and no way to get one.
2. ANVIL's suit-cam log puts the player in first person (`player.CameraMode`, a Player property that survives a respawn)
   with a recording overlay (`ResetOnSpawn = false`). A respawn moved them back to the main deck still in first person,
   with the mission waiting for them to reach a door on another floor.

**Fix:** progress lives on the server, and the client-only modes end when the mission's premise breaks:
- remember who took the item (`armed[player] = true`) and give it back whenever they're without it;
- watch the mission's own condition ("on the lower deck") and, when it fails for a second, end the mode (send
  `suitCam false`) and put the step back so it can be replayed.
Tested by setting `Humanoid.Health = 0` from the Server side at each risky step.

**Rule:** for every mission step, ask what a respawn does to it: items given once, camera modes, attributes on the
character (lost) versus on the Player (kept), positions the step assumes. Test it by killing the character mid-step.
Related: [story-parts-with-dev-jumps](story-parts-with-dev-jumps.md).
