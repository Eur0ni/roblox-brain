# Roblox swaps the character's Head after it spawns: things on the head die with it

**What happened:** in Odyssey 9 the helmet flashlight (a SpotLight on an Attachment in the Head) was gone after every
spawn: no light, no FLASH, and the training step "turn on your flashlight" could never finish. It was on the live game
too. Roblox replaces the `Head` part right after `CharacterAdded` (dynamic heads), and again when
`Humanoid:ApplyDescription` runs (our suit). Whatever the script had put on the first head was destroyed with it.

**Fix:** put the light on every new head: `character.ChildAdded` → `if child.Name == "Head" then task.defer(ensure,
character, child)`, plus the head that's there at the start. `ensure` keeps one mount and removes extra copies (a mover
that also carries the old mount over must skip a head that already has one, or the light shines twice).

**Rule:** never parent anything to the Head once at spawn and trust it to stay. Follow `ChildAdded` for "Head", keep
it idempotent (one of each), and test it with a planted old copy of the script: the test must fail on the old code.
Related: [appearance-loaded-event-race](appearance-loaded-event-race.md).
