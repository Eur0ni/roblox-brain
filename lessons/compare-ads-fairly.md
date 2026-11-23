# Compare ads fairly: same finished days, one campaign at a time

**What happened:** on 2026-11-23 Claude read +1 Paper Planes' two ad campaigns once in Ads Manager and got the
comparison wrong twice in one night; Zrzy69 (with his Claude) had the right picture.
1. **Different days in one number.** Ads Manager shows money, views and clicks within hours, but plays and playtime up
   to 48 hours late (Roblox's docs). Claude divided the running Plays campaign's whole spend ($47, through 23.11) by its
   plays (591, through 21.11 only): "8 cents a player", so the Kids & Select goal looked only 1.44 times dearer, and
   "48% of its clicks became players against 20%" looked like a win. For the same finished days Plays cost about 3
   cents a player, so Kids & Select was 2-4 times dearer.
2. **One reading picked a winner.** From one reading of the Kids/Select count (31) and the goal's name, Claude called
   Kids & Select "probably the cheaper way" and suggested pausing Plays. One number can't say which of two campaigns
   moved it, and the data already had a hint against it (its players played no longer).
3. **Then the opposite mistake.** Given Zrzy69's six timed readings, Claude concluded "Plays alone did the job",
   forgetting that both campaigns ran together at first and the count updates hours late.

**Rule:**
- Compare campaigns only over the **same finished days**: a custom date range that ended at least 2 days ago. Never a
  running campaign's totals against a paused one's.
- Mark every number as **measured**, **worked out** or **guessed**, and never turn a guess into advice. When the data
  can't tell two causes apart, say "unknown", give the test that would tell, and pick no winner.
- Before saying a guess, look for the evidence against it in the same data.
- A change over time needs readings over time: ask whether anyone logged the number, and start a log (date, time,
  value, what was running) for anything Roblox shows only as "right now".
- To compare two ad goals for the Kids/Select count: one at a time, 2 days each, the count logged 2-3 times a day.

Related: `ads-for-the-kids-gate.md`, `platform/ads-what-we-learned.md`.
