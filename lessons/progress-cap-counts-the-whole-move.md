# Server-capped progress: count the time since the move started, not the time since the last message

**What happened:** Odyssey 9's electrical panel repair (2026-12-01) sends small amounts of progress while you drag a
part, and the server capped each message at `maxRate * (time since the previous message)`. In a Studio playtest a
held push went 0.81, then back to 0.03: the network delivered messages bunched up, the second of two near-together
messages counted for almost no time and its progress was thrown away. The client then ran more than 0.12 ahead of the
server, re-synced down to the server's number, and (because a carried part that isn't held drops back) the part fell
out of the hand. On a phone with a worse connection it would happen all the time. The pipe repair has the same rule.

**Fix (PanelRepairState):**
- Keep what the client has asked for (`wanted`, each message capped at half an action) apart from what is accepted.
- Accepted progress = `min(wanted, maxRate * (now - startedAt + HEAD_START))`, with `startedAt` the first message of
  this move and `HEAD_START` about 0.2 s (the first message carries work done before it was sent). Messages that arrive
  together just wait for the clock; nothing is lost.
- It is just as safe: the whole move can never be faster than `maxRate`, and each action still needs its `minTime`.
- The client re-syncs down only for a big gap (0.45 of an action), never while it has finished the action locally;
  then it keeps saying "done here" (a small top-up every 0.1 s) until the server agrees, even after you let go.

**Rule:** a rate cap on a stream of client messages must be measured over the whole move, not message to message.
Test it: four messages at the same server time, then one 0.4 s later, must finish an action whose `maxRate` allows it.
Related: [added-up-progress-stops-short-of-one](added-up-progress-stops-short-of-one.md),
[drag-a-part-along-its-path](drag-a-part-along-its-path.md).
