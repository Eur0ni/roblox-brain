# Hold-to-repeat actions: the client sends down and up, the server sets the pace

**What happened:** Snow Day Shovelers, 2026-11-25 (shovelling). Players tap or hold to dig, and every tool has its own
swing pace plus a paid 25% speed-up.

**How:** one remote, `Swing(holding: boolean)`: true when the button goes down, false when it's let go (the client
keeps one flag for mouse, touches and R2 together, and sends false when the window loses focus). The server keeps
`holding[player]`. On true, if no loop is running for the player, it starts one: act, wait `tool.swingEvery / speed`,
repeat while still held. A tap (down, then up) is exactly one action. Fast tapping can't beat the pace, because a
second press during the wait just continues the same loop. A `RateLimit` on the remote only stops spam; it doesn't
set the pace. Wrap each action in `pcall`, or one error leaves the loop flag stuck forever. The action reads
everything from the server (character position and facing, the equipped tool), never from the client.

**Rule:** for any held action (dig, mine, spray, shoot), send the press and release, not each hit. The server's loop
is the rate check. Module code: Snow Day Shovelers `src/server/Shovel/ShovelService.luau` and
`src/client/ShovelController.client.luau`.
