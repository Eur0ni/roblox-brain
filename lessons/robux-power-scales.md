# Anything sold for Robux that adds power must grow with the player

**What happened:** Airplanes, 2026-11-13. The owner made the Skeletal Pteranodon (plane #31, x10,000 Power, stronger than
the best Wins plane at x7,500) Robux only. Sold like that, a brand-new player could pay once and skip the whole game, and
its boss damage was the best too (boss damage came from the plane's number in the list).

**Fix:** its multiplier is "x1.25 on top of the best plane you own" (`Gains.planeMultiplier`, with the player's owned
planes passed to every power formula), and its boss damage is your best plane's, also +25%. One rule for every number it
touches: the first version gave boss damage a different rule than Power, and the report told the owner "the same" (the
playtest caught it). It's always the best plane you have, but never a shortcut. Robux eggs' pets are never stronger than
their world's best Wins egg's.

**The item follows the pass:** granting the plane into saved data on purchase meant a refunded pass kept the plane. Now
the plane is removed when the pass attribute turns false (PassService only changes a saved pass when Roblox answers, so an
API outage never takes a paid item away), and a player flying it gets their best other plane back.

**Rule:** before selling anything that changes Power, Wins or damage, check it against the best thing a player can earn at
every stage. Prefer a bonus on top of what they have (a %), not a fixed number, and use the same rule for every number it
changes. Anything a pass gives must follow the pass. Say the choice in the report, so the owner can overrule it.
