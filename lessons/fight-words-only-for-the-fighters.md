# Players outside a boss fight read the fight's words

**What happened:** Airplanes (2026-11-22, live game). While some players fought a boss in its arena, 2,000 studs
away, players at the targets saw "GROUND SMASH!" in their sky. The server sends every attack to every client
(`FireAllClients`), and each client drew the attack's name over the boss in a BillboardGui with `AlwaysOnTop = true`,
a size in pixels and no `MaxDistance`. Such a label shows through every wall, at its full size, from anywhere in the
place. Looking for it turned up four more leaks of the same kind:

- the "-40" over a fighter who was hit (the same kind of label),
- a ScreenGui word in the middle of the screen (TICK... TOCK!): a ScreenGui has no place in the world at all,
- a "JUMP!" label parented to **the local player's own** character, so it sat over every player's head,
- a sign over the boss with `MaxDistance = 400`, safe only because the arena is far away.

The sounds had been guarded from the start (`if the camera is in the arena`); the words were forgotten.

**Fix:** one question, asked before any word is drawn: `watching()` = I'm a fighter (the player's attribute) **or**
my camera is inside an arena (the entrance cutscene, a world's tour, a film tool). Helper modules get it through the
shared kit (`kit.watching`). The name tag also got a `MaxDistance`.

**Rule:** when an event goes to every client, everything it shows on the screen needs a "who is this for" check on the
client: words, screen flashes, shakes, sounds. A BillboardGui with `AlwaysOnTop` always gets a `MaxDistance`. Nothing
is ever parented to the local player's character without checking where that player is. When one leak is found, search
the same feature for the others (`BillboardGui`, `ScreenGui`, `AlwaysOnTop`, `LocalPlayer.Character`): here it was five.

**Test:** two players (Test tab, Clients and Servers), one in the fight and one outside looking towards it. One
player can't see this bug.
