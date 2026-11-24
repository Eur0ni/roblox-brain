# Make a repeated action feel great: layers per hit, all pooled, scaled per tool

**What happened:** Grass game, 2026-11-24. Cutting is the whole game, done thousands of times a round. The scissors
went from "hold to cut" to one snip per click, with every cut given more feel, and it had to stay cheap on phones.

**What we built (all on the player's own device, numbers in one config table, scaled per tool):**
- **Sound:** 3-4 variations, never the same twice in a row, random pitch; a texture layer under it (a rustle); a
  different, deeper sound for the hit that finishes something (a crunch). Fast machines skip the per-hit sound and
  only add the "finish" one every 0.25-0.3 s, or the sound turns into a machine gun.
- **The object reacts:** a tiny pop up, then the drop with a tilt that straightens (only the CFrame, in the same
  per-frame BulkMoveTo as everything else that moves).
- **Bits fly out** from a fixed pool (160 parts); more for a finishing hit and with the streak; a couple fly to the
  player's back (the bag) and vanish there.
- **Numbers:** "+n" merged every 0.25 s, not one per hit; bigger and gold with the streak.
- **The meter:** squishes on every gain (wider and flatter, springing back), flashes and pops when full.
- **Camera:** a shake for a few frames and a FOV punch of 1-2 degrees, back in 0.15 s; stronger on a finishing hit.
  Add the punch on top of the camera's FieldOfView and take back exactly what you added, so it never fights another
  script setting the FOV. A controller's small motor for 0.06 s.
- **A rhythm reward (a streak):** hits within 0.6 s of each other build it; the crosshair grows and turns gold, the
  sound rises, and at full it's a little stronger. The server counts its own streak from when hits arrive (with some
  slack) and decides the strength.
- **The tool in first person:** a wind-up (opens wider, draws back), the snap, a recoil.

**Cost, measured:** a 512 field with 10 tractor bots and the player hitting 4 times a second: the same FPS as before
(152), the grass script 0.04 ms a frame, at most 69 bits in the air.

**Rule:** for the action players repeat most, layer sound variation, an object reaction, particles, a merged number,
the meter and a small camera kick, each pooled and set per tool in config. A streak for rhythm is cheap and adds a
goal. Changing how the base action works changes every number tuned on it: `size-by-power-count-damage`.
Related: `thousands-of-moving-parts`, `see-a-sound-with-getwaveform`, `playtest-the-feel`.
