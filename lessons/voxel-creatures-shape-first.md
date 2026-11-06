# Voxel creatures: get the shape right first, and show pictures before any import

**What happened:** Airplanes' Fire Gorilla took three builds. The first looked like a big block with orange stripes, the second had
the body right but a face like a hog. Claude called the first one good and asked for an import. The person only saw the problem in
the game, after spending the time on Import 3D, and had lost trust in "this is it" by then. Their reference picture had
shown what was missing all along.

**Fix:**
- **Outline first.** Write down what makes the animal that animal, then build only that, in plain colours, and look from the front
  and the side. A gorilla: a hump higher than its head, the head low and forward, huge forearms wider at the bottom, fists on
  the ground, small legs behind. No detail rescues the wrong outline.
- **Bricks small enough for the face.** 0.9 studs was too coarse for a face; about 0.55 worked.
- **Faces decide what animal it is.** A long pale muzzle with nostrils at its end reads as a pig, whatever the body does. Copy the
  proportions of the reference's face, not a description of it. Write what went wrong in a comment in the model's script, so a later change doesn't bring it back.
- **Texture from the material, not drawn on.** Lava painted as lines looks like stripes. Stones that stand out from each other, with
  lava only in some of the seams between them, look like cracked rock. All the seams at once looks like a grid.
- **Check in the real light.** Colours that looked right in a midday render went almost black in the arena's red evening: make dark
  rock lighter than feels right. Also try Bloom, which can wash the brightest Neon out to white.

**Rule:** compare the render with the reference side by side and say what still differs. Give the person the render to look at and wait for their OK
before asking for an import. An import costs them minutes; a picture costs seconds. Don't call a model finished: they decide that.
