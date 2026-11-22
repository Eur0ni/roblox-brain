# Attributes set together can arrive in any order: act once the whole set is there

**What happened:** Grass game, 2026-11-22, the wheel between rounds. The server set `WheelSlice`, then `WheelStartAt`
(server time), then `RoundPhase = "wheel"`. Each device opened the wheel when `RoundPhase` changed and read the start
time. The first spin worked; the second showed the result at once with no spin: the phase change arrived before the
new start time, so the device used the last spin's time, five minutes old, and thought the spin was over.

**Fix:** listen to every attribute of the set (`RoundPhase`, `WheelSlice`, `WheelStartAt`), and on any change look at
all of them: open only for a start time not seen before and recent enough (an old one is the last spin's; wait for
the new one). A late joiner gets the same check and joins the spin where it is.

**Rule:** never assume replicated values set one after another arrive in that order. Either send them together in one
remote call, or make the receiver wait until the values belong together (a fresh timestamp or a round number in
each). Related: `mcp-calls-run-one-at-a-time`.
