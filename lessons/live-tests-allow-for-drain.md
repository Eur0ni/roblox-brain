# A live test that reads a draining value allows for the time it waited

**What happened:** Odyssey 9, 2026-12-02. A live test fired one flash (cost 40) and expected the battery to read
exactly 60. The light drains 1.2/s while it's on and recharges 2.5/s while it's off. By the time the test read the
value it was 59.3 or 60.6, so it failed once and passed once.

**Fix:**
- Compare within a tolerance worked out from the rate and the longest wait: about 0.5 s × 2.5/s, so ±1.5.
- Keep the tolerance well below the size of the event, so the real failure still fails: a flash that didn't fire
  reads about 100, not 60.
- If the value can't drift, stop it: turn the light off or hold the timer in the test.

**Rule:** a value that changes every frame is checked as "about X, give or take the drift". Write down the rate × the
wait behind the tolerance, and check that the event you're testing is far bigger than the drift.
