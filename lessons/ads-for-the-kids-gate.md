# Ads for the Kids/Select gate: log the count, and plain Plays ads can do it

**What happened:** Roblox shows a new game only to age-checked players **16+** until it reaches Kids (5-8) and Select
(9-15). The last step is **"Reach 100 highly engaged players"** (Manage audience; 250 in Roblox's docs, 100 on the
dashboard in November 2026). A highly engaged player is an age-checked 16+ account with real playtime and a purchase
anywhere on Roblox in the last 60 days (Roblox's docs). A new game can't find them by itself, so +1 Paper Planes ran two
campaigns from launch (2026-11-20):

| Campaign | Goal | Budget | Ran | Per play (Ads Manager, Nov 20-21) |
|---|---|---|---|---:|
| Launch campaign | **Plays** | $15 a day | 20.11 15:30 to 26.11 | $0.080 (591 plays) |
| Qualify for Kids and Select campaign | **Qualify for Kids & Select** | $16 a day | 21.11 00:30 to 22.11 about 11:00 | $0.115 (127 plays) |

Roblox shows only the count, never who counted or which campaign brought them. Claude first guessed the Kids & Select
goal would be cheaper per counted player (it's made for the gate, and 48% of its clicks became plays against 20%).
**Zrzy69 had logged the count with the time, and it said the opposite:**

| Reading | Count | Running |
|---|---:|---|
| Sat 21.11 9:00 | 9 | both |
| Sun 22.11 7:00 | 15 | both |
| Sun 22.11 12:00 | 19 | Plays only (Kids & Select paused about 11:00) |
| Sun 22.11 18:00 | 26 | Plays only |
| Mon 23.11 4:00 | 27 | Plays only |
| Mon 23.11 18:00 | 31 | Plays only |

Both running: +10 in 27 hours (8.9 a day). **Plays alone: +12 in 30 hours (9.6 a day), about $1.56 a counted player**
at its $15 budget. Pausing Kids & Select didn't slow the count, so it added nothing we could see, and its players
played no longer either (5.2 against 5.1 minutes a play). Nights were slow (+1 from 18:00 to 4:00 Prague time).
Careful: small numbers, and Roblox may add a player to the count some hours after they played.

**Rule:**
- Do the owner's steps (ID check, 2-step verification, questionnaire, fee) in the first week of the project, so the
  gate only waits for players at launch.
- **Ads are how to get the 100, and plain Plays ads can do it.** Ours brought about 10 counted players a day for $15
  (about $1.50 each), as many as with the Kids & Select campaign on top. Don't pay more per play for a goal unless a
  count log shows it moves the count faster.
- **Log the Manage audience count with the date and time, 2-3 times a day, and which campaigns ran.** That log is the
  only way to see which ad works. Change one thing at a time. Check the real spend for each stretch once Ads Manager's
  reports catch up (they ran days behind).
- **Fix the first 5 minutes before the ads** (`launch-measures-the-first-five-minutes.md`): a player who leaves in a
  minute doesn't count, so the longer players stay, the fewer ad players it takes.
- Add friends and family 16+ who really play (and have bought something on Roblox recently).
- Pause the ads at the target. A refundable fee can speed up the review: that's money, so it's only the owners' call.

Related: `platform/discovery-and-launch.md` part 1, `postmortems/plus-one-paper-planes/our-numbers.md`.
