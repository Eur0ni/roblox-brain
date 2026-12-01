# In a Studio playtest, a slow client frame slows the server too

**What happened:** Odyssey 9 (2026-12-01): reproducing a client/server timing race (see
[client-turned-ride-release](client-turned-ride-release.md)). Busy-waiting 0.25-0.5 s on the client, at the start and
at the end of the ride, never changed the outcome. In a Studio playtest the server and the client share one process,
so a stalled client frame stalls the server's clock just as much.

**Fix:** reproduce the race with a test-only delay where a real network would put it.
- In a throwaway checkout (a detached git worktree, never the branch), add
  `task.wait(player:GetAttribute("TestSpinDelay") or 0)` at the top of the client handler, serve it with Rojo, and
  restart the playtest (Rojo doesn't change scripts that are already running).
- A 0.25 s late client reproduced the reported 29.6 studs at once.
- Run the same delayed ride on the fixed code.
- Remove the line before committing, and run the final check without it.
- Measure the margin too: how long after the client's event the server's change arrived (here +55 ms, one frame).
  A margin of one frame is a bug waiting for a real network.

**Rule:** Studio playtests hide timing races between server and client. Test them with an injected client delay
(and on a real server through a private test build), never by making frames slow.
