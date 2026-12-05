# One decorative event for every player, with no server change: the server clock in watches

**What happened:** Tidewright, Q22-Q23, Dec 2026. The board's whale was meant to be the same on every screen. The plan
needed two new match-state values from the rules owner (a seed and the match's start time). Until he added them, each
client used the moment **it** first saw the match, so a late joiner or a reconnect saw another whale. The owners
called out the report that said both "every player sees the same whale" and "two values are still needed".

**Fix (no server change):** what every client already shares is the server's clock
(`workspace:GetServerTimeNow()`) and the match number. `WhaleSchedule` (Tidewright
`src/client/Match/Whale/WhaleSchedule.luau`, offline tests in `art/production/ambient-whale/controller`):
- server time is cut into **watches** of 600 s; watch k has its own whale, seed = f(match, k), clock from k x 600;
- the brain is frame-rate independent and has `atTime(config, t)` (a late joiner winds it on from 0);
- at a boundary the old whale keeps the sea **until it is under water** (at most 34 s; the hand-over limit is 40 s), then
  the new watch's whale takes over (it starts under water), so nothing ever vanishes in sight;
- a client arriving inside that window replays the old whale from the boundary in 0.1 s steps to agree with the others.

**Checked:** offline, two clients at 60 and 24 fps that started minutes apart and a late joiner agree across a
boundary; 40 boundaries x 5 join moments; the hold never runs out over 300 watches. Studio Play: the running whale and
a fresh computation agreed within 0.1 stud at 7 checks. Two real clients still need Studio's Clients and Servers test.

**Use it for:** any decorative, deterministic thing everyone should see the same (birds, a passing ship, weather
gusts). Not for anything the rules depend on: those stay on the server.

Related: [[join-time-on-server-time]].
