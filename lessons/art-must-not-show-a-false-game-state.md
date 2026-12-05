# Art must not show a game state that is not true

**What happened (Tidewright, 6 Dec 2026):** a review asked for a more prominent fort on the great port islands, and
the island kit built a full bastioned fort into every great port. But in the game a fort is a gameplay piece
("Fort: 6 coin, on an island you own: +1 defence. One per island"). On the board, a permanent fort would tell every
player that the three great ports are defended when they are not. It was caught only when the kit went onto the
21-island board and `docs/DESIGN.md` was searched for "fort".

**First fix (not enough):** keep the keep and its flag as a permanent landmark, and make the walls a separate object.
The owner decided otherwise: a keep with a flag still reads as a fort.

**Fix that was approved (Q19 decision A):**
- No fort part in any base art. The fort site stays natural ground (no levelled plateau that hints at a fort), kept
  clear of buildings and trees. Every island kind gets a site.
- The fort is its own object per detail level, shown only where the game has a fort. Use one architecture
  everywhere, sized to the island, so it is recognised at once. It stands on its own foundation that follows the
  ground: the yard sits just above the highest rock inside, and the masonry goes down to the ground at every corner.
  On a rock in the sea it rises from the shallows, with a water gate and a landing stage.
- The flag gets its own material, so the game can tint it the owner's colour.
- Anything else that reads as defence goes too (a gun battery became a watchtower). Lighthouses and watchtowers stay
  only if they look clearly different: round, conical roof, no flag.

**Rule:** before art adds anything that looks like a game mechanic (forts, walls, cannons, banners, flags in a
colour, ships, ruins, gold), search the design doc for it. If it is a gameplay piece or state, make it its own object
that the game turns on and off. Never bake it into the base model, not even partly. Strategy games live on what the
board tells the player at a glance: decoration that looks like a unit or a bonus is a bug. Decorative boats near
islands stay small and mastless for the same reason (nothing may read as a player's ship).
Related: `compose-board-pieces-for-every-seat`.
