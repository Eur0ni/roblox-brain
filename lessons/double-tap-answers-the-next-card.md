# A double tap on Agree also agreed to the NEXT offer

**What happened:** Tidewright, 2026-11-30, a Studio test of the phone HUD. Two pact offers were waiting. Two taps on
Agree 80 ms apart: the first answered offer 1; the server replied within a few ms (Studio), offer 2's card opened in
the same place, and the second tap landed on ITS Agree. The player agreed to a pact they never read. A guard that
drops a second answer to the SAME offer id didn't help: it was a different offer.

**Fix:** one small pure gate per card (`AnswerGuard.card(0.6)`, tested offline):
- after an answer, the next queued card waits 0.6 s before it opens;
- a card that just opened ignores taps for 0.6 s;
- `answer()` returns whether it really sent, so the card only closes on a real answer (a dropped stray tap leaves it).
Both HUDs (PC card and phone card) share the one gate. The re-test: one pact, the next card opened about 1 s later.

**Rule:** any queue of confirm cards (offers, trades, invites, rewards) must not open the next card under the finger
that answered the last one. Test it with two items queued and a double tap or double click, in Studio, where the
server is fastest.
