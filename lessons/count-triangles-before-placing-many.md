# Count the triangles before a model stands in the map hundreds of times

**What happened:** a far-away background of plain stacked bricks (about 1,200 parts) was replaced
by brick sculptures from Blender: 72 models of 2,000 to 3,200 triangles each. Each one was checked
("under 3,300 triangles, about the same as the last pack"). The builder then stood one in every
slot of two rows round three worlds: 257 models, 1,758 mesh parts, about 680,000 triangles, with
StreamingEnabled off. It looked great in Studio's editor. Published, it "lagged bad" on the
owner's laptop.

**How it was found:** Studio could not measure it (a Studio window in the background doesn't
draw, so the render stats stand still). The owner's own test did: one command switched the
background off, he published, and the lag was gone.

**Fix:** one sculpture a stage on each side, in the near row only; every other shape and the whole
far row are stacked bricks again. The sculptures ask for the engine's simpler versions
(`RenderFidelity = Performance`, which only Studio may set: the builder does it). The Low quality
setting takes them off that player's screen (a tag the client reads).

**Rule:** the budget is per map, not per model: triangles x how many times it stands. Work that
number out before the builder runs, and compare it with what stood there before. Give anything
decorative an off switch (one builder command, and the Low quality setting), so the test "is it
this?" takes a minute. Checking a new look in Studio's editor says nothing about frame rate: it
has to be played in the published game, on the weakest machine there is.
