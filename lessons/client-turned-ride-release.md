# A ride that turns only on the rider's screen: let go after it is home, and step out on the client

**What happened:** Odyssey 9, the training centrifuge (2026-12-01). The arm and its seat turned only on the rider's
screen (smooth there); the server held the rider in an anchored Seat that never moved. The client added up the
angle frame by frame and stopped 0.4 turn past the platform, then snapped home on its own 8 s timer. The server let go
(destroyed the SeatWeld) on its own 8 s timer. When the release landed first, the rider stood where the pod was on
their screen, 29.7 studs out in the yard, because the client owns its character's position. In Studio the release
came only 55 ms after the snap, so it worked almost always there and failed for players whose screen started late.

Second trap, found while fixing it: the server destroyed the weld and `PivotTo`'d the character to the exit in the
same frame, but the rider ended up standing on top of the seat. The server's move was lost while the strap came off
and the client took the character back.

**Fix:**
- Turn the arm by a closed form of time (`angle(t)`), with a whole number of turns, so it slows onto its platform
  at any frame rate.
- The client tells the server "home" (with the ride's id).
- The server lets go only after **its own** timer **and** that word, or after a grace time. A message can't shorten
  the ride.
- The server sends the exit spot. The **client** steps its own character there once its seat is gone.
- Block jumping on the client while strapped in: `SetStateEnabled(Jumping, false)`, turned back on when let go.
- Death, leaving or a part change ends the ride without finishing the step, and unstraps the rider before anything
  else moves them (a strapped-in character drags the anchored seat along).
- The code is in Odyssey 9: `src/shared/CentrifugeRide.luau` and `Chapter1/Training.luau` `spin`.

**Rule:** when something moves only on one client, that client decides when it has arrived. The server waits for its
word (with a timeout) before changing anything that depends on it. A character the client owns is moved by that
client: the server sends where, the client does the move.
Related: [client-motion-drift](client-motion-drift.md), [studio-solo-one-process](studio-solo-one-process.md).
