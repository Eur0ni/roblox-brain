# NPCs use Roblox's default animation ids

**Note:** our trick-or-treaters play Roblox's default walk/cheer/sit animation ids. If Roblox ever
changes them, the NPCs slide without animating. Store rigs keep their Humanoids so their clothing
renders (hide their names with `DisplayDistanceType = None`).

**Rule:** if NPCs suddenly stop animating, check the animation ids first.
