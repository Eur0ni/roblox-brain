# Judge new map props as a whole stage, not one model

**What happened (Airplanes, 2026-11-17):** World 1's lane props were plain boxes, so the first
prototype was one nice new model per stage (a house, a boat, a rocket...). The answer: "it should be
more than one model, look at how world 2 and 3 stages look and add more stuff". Single models on a
grey floor said nothing about how a stage would feel; the richer worlds had 5 to 8 kinds of things per
stage, spread over the whole width, on the water and in the sky.

**Fix:** a set per stage (5 to 7 hero models plus small fill pieces: bushes, rocks, cloud puffs), and
the prototype pictures were whole stage scenes rendered in Blender from a player's eye on the lane:
the runway, sidewalk tiles, fence, the world's own lamps and trees imported from their `.glb`, the
props placed in the game's bands (near band, far band). The same layout table then went into the
map builder, so the game looks like the pictures. Things that showed up only in the scene pictures:
white clouds vanish on a white cloud ground (use pastels with a deeper underside), far things are too
small (1.4x bigger in the far band, like the far trees), and a tall landmark repeated in each half of a
stage (four lighthouses in one view) looks copied (landmarks once per stage).

**Rule:** before making props for a level, look at the best-decorated level in the game and match its
density and variety. Show props in a scene that looks like the game (its ground, lamps, trees, the
camera where the player stands), never as single models only. Pastel or darker undersides when a prop
is the same colour as its ground. Big landmarks once per area.
