# Catch-up for late and casual players: old content gets easier, and it keeps stepping after the last drop

**What happened:** Snow Day Shovelers, 2026-11-25. A new street opens every 3 days and each one is sized for about a
17-minute session alone. The economy simulator (`simulate-the-economy-before-launch`) showed a casual player
(15 minutes a day) alone never finished a street from the 5th one on, never reached the 1,000,000-coin tool, and a
regular player starting on 20 Dec needed 8 days to reach the newest street.

**The fix:** once newer streets have opened, an older street's fresh snow starts at 70%, then 50%, then 30% of its
depth (`Config/Streets` `CATCH_UP`, `Streets:depthAt(id, now)`). The newest street keeps its full depth. Two details
made it work:
- **Keep stepping after the last drop.** The first version counted only newer streets, so the finale never had a
  newer street: it stayed full forever and the casual target still missed. After the last drop the steps go on at
  the drop rhythm (every 3 days).
- **Scale the finish bonus with the depth, keep the price per snow.** Prices still make sense, and an easy old round
  pays for the work it is, so nobody farms old streets for full bonuses.

Decide the depth at each refill (not once per server), so a long-running server picks up the next step. The result:
casual alone finished every street by the season's end and bought the big tool on 3 Jan; a 20 Dec starter reached the
newest street in 2 days; regular and paid numbers moved by under 0.05x.

**The rule:** in a game with timed content drops, give old content a catch-up step every drop (and after the last one),
scale its rewards with the work, and add late starters and casual-alone players to the simulator's targets.
