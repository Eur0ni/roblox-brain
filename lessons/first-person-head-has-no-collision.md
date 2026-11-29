# First person: the head may not collide, so add a head guard

**What happened:** Odyssey 9, 2026-11-30. After blocking every decoration with "solid for the player" blocks
(`first-person-needs-solid-art`), a walk test still put the camera inside 23 of 71 decorations: monitors, shelves,
an airlock wheel, all hanging at head height. In the rig only `HumanoidRootPart`, `UpperTorso` and `LowerTorso`
collide. The head doesn't (custom heads and suits often lose it), and the torso's collision ends 0.7 studs under a
first-person eye. So the head walked under or into anything that starts above chest height, and a jump in a low duct
put the eye above the ceiling.

**Fix:** on the client, add an invisible box round the eye to your own character: `Massless`, `CanQuery`/`CanTouch`
false, welded to the root, covering from the torso's top to just above the eye (1.3 x 1.3 x 1.1 inside a 2 x 1 body).
It's made on the client, so it stops only that player. Switch its `CanCollide` off while sitting, downed or dead, or it
shoves you in seats and when lying down. After it: 0 of 56 walks ended with the lens inside the art.

**Check first:** list the character's parts with `CanCollide = true` before trusting first-person collision.
