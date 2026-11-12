# Big hit effects: hidden pieces of the model, not particles

**What happened:** Airplanes' Ancient Rune Monolith needed glowing cracks across the stone and a spreading ring on every hit. Particle
textures would look flat and turn with the camera, and a ring of flying bricks took about 16 bricks and their tweens on every hit.

**Fix:**
- **Cracks:** several sets of Neon pieces in the model, lying on the stone. A hit shows a random few and fades them with a tween on
  `Transparency`. Random sets make hits look different, and fully transparent pieces aren't drawn.
- **Ring:** one flat MeshPart, shown on a hit and grown with a tween on `Size`. The mesh scales round its own centre, so draw it round
  the bullseye. Keep its size at rest and put it back when the effect stops.
- **Runes that flare:** Neon all the time with a very dark colour, so a tween on `Color` alone goes from dark to bright and back.

**Traps:**
- Set `Transparency = 1` in the import step, so it's saved in the file. Effects only run near the player, so pieces hidden by code
  would show from far away.
- Keep the stone's own faces behind the cracks. If the build hides the faces they touch, the hidden crack leaves a hole.
- Fit the reaction to how often hits come. With a hit every second, "slowly healing" cracks never finish: 0.75 s is the most there is.
  A blinding flash every second also breaks the "glow is not blinding" rule, so hold the brightness back and tell the person.
- A tween on `Color` over a whole group paints all of it one colour: give each colour its own group.

**Rule:** if an effect must sit on the model's surface, build it into the model and hide it. Save the hidden state in the file.
