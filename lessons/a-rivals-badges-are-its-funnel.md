# A rival's badges are its funnel

**What happened:** we wanted to compare +1 Paper Planes with the game that worked ("+1 Plane Throw"), but its analytics
are private. Its badges aren't: Roblox's public badge data says how many players earned each one, all time and in the
last day. Its badges are Welcome, First Rebirth and one per world, so they gave its funnel: of the 2.39 million players with its
Welcome badge, 85% got First Rebirth and 36% World 2 (those badges were made the same day, so the shares are fair). Ours: 16% and 3.5%. Our game had **no badges at all**, so nobody could read
ours the same way, and players had no badge to chase.

**Rule:**
- Before designing a genre game, run `tools/rival-stats/rival-stats.ps1 <placeId>` on its 2-3 biggest games: the badge
  funnel ("past day" column), the passes and prices, the group size, the description's codes, the update dates.
- Give our own games the same badges from day 1: Welcome, First Rebirth (or the genre's first big step), one per world.
  Roblox gives 5 free badges a day.

Related: `tools/rival-stats/`, `postmortems/plus-one-paper-planes/the-leader.md`.
