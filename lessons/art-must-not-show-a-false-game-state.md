# Art must not show a game state that is not true

**What happened (Tidewright, 6 Dec 2026):** a review asked for a more prominent fort on the great port islands, and
the island kit built a full bastioned fort into every great port. But in the game a fort is a gameplay piece
("Fort: 6 coin, on an island you own: +1 defence. One per island"). On the board, a permanent fort would tell every
player that the three great ports are defended when they are not. It was caught only when the kit went onto the
21-island board and `docs/DESIGN.md` was searched for "fort".

**Fix:** split the model into what is always true and what the game state switches:
- the great port's **keep with its flag** stays: the island's landmark, always there;
- the fort's **walls, gate, guns and barracks** are separate objects per island (and per LOD) that the game shows
  only when a fort has been built there. The keep's base goes down to the pad, so it stands right with or without the
  walls.
The showcase render can still show the full fort; the board ships the split.

**Rule:** before art adds anything that looks like a game mechanic (forts, walls, cannons, banners, flags in a
colour, ships, ruins, gold), search the design doc for it. If it is a gameplay piece or state, it must be its own
object the game turns on and off, never baked into the base model. Strategy games live on what the board tells the
player at a glance: decoration that looks like a unit or a bonus is a bug. Decorative boats near islands stay small
and mastless for the same reason (nothing may read as a player's ship).
