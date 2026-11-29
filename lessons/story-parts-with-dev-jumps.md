# A story chapter: one manager, one module per part, a dev jump to every part

**What happened:** Odyssey 9's Chapter 1 (2026-11-28, built in one day, about 12 parts: cold open, training, launch,
flight, the incident, six missions, the ending). It stayed testable because every part could be reached in seconds.

**The pattern (`src/server/Chapter1/Story` there):**
- `Config.PARTS = { ... }` in play order. A part's module has `start(ctx)`, `stop()`, and optionally `spawnCFrame()`
  (where a respawn goes), `skip()` (the SKIP key in its cutscene) and `devStep()` (finish the current step).
- The manager's `go(part)` stops the old part, bumps a **token**, sets `Workspace:SetAttribute("Part", ...)` for the
  clients, and starts the new one. Every delayed callback checks the token first (`after(seconds, fn)`), so nothing from
  an old part fires late. The next part is always `PARTS[index + 1]`: adding a mission means one name in the list.
- `ctx` gives every part the same few tools: `say(lineKey)`, `objective(text)`, `send(player?, kind, data)` (one remote
  for every cutscene/card), `place(player, cf)`, `freeze(player, on)`, `guide(position)` (a light beam on the next thing).
- DevTools (Studio only): `part <Part>` jumps anywhere, `ch1step` finishes one step. A chained test then walks the whole
  chapter in two minutes: jump to the first part, `ch1step` in a loop, log every part change. That run found the
  hand-off bugs no single-part test did.
- Reusing an existing system's map (the deck run) without its rules: give it a **hold** switch (held: no enemy wake-up,
  no respawn on reset, no win condition) and a `begin()`; held = false is exactly the old behaviour.

**Rules:** a dev jump must put the world in the state the part expects (the player on that map, the companion there or
parked). Tests that need a state (a companion standing on the map) fail when run during a part without it: run them
from a part where it holds, and say so next to the test command.
Related: [one-clock-for-every-date-rule](one-clock-for-every-date-rule.md), [streaming-teleport](streaming-teleport.md).
