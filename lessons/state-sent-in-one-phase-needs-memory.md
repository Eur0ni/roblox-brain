# Marks built from one phase's data vanish in the next phase: remember them on the client

**What happened:** Tidewright Q28, 7 Dec 2026. The "contested" zigzag ring shows on islands where moves bounced in the
last Tide, built from the server's event list. A deterministic dev scenario (two scripted bounces) plus a probe that
printed the marks and the events at every phase showed the zigzag during the Tide and the Report, then **gone in the
order phase**: the server sends that phase with an empty event list, so the mark disappeared exactly when the player
plans around it. Every earlier check had looked during the Tide.

**Fix:** a small pure function `remember(memory, match, turn, events)`: new events replace the list; no events in the
same match and turn keep the last list; anything else clears it. A spec covers the sequence the scenario produced.

**Check like this:** for any mark driven by server state, probe it at **every phase** of a scripted turn, not only
where you expect to see it.

Related: [[commit-only-your-paths]].
