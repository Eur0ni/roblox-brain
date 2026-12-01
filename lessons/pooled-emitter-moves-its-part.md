# A pooled emitter must move its part, not just its attachment; and white powder vanishes on white snow

**What happened:** Snow Day Shovelers, 2026-12-02, a dig effect: one ParticleEmitter on an Attachment, kept for the whole
game in a hidden Part parked at y = -500; each scoop set `attachment.WorldPosition` to the hit and called `Emit()`. Nothing
ever showed, with no error. Roblox decides whether to draw an emitter from where its **part** is: the part was off
screen, so its particles were never drawn, even though they were born on screen. A test emitter whose part sat next to
the camera showed at once.

Two more traps on the way:
- **The hit point was inside the snow.** The server sent the dig at the character's root (waist height), and the
  Terrain snow there was deeper, so the puff was born under its surface. Read the snow's height from the voxels around
  the hit (`Terrain:ReadVoxels`, the top voxel's fill) and start the effect on top.
- **White on white is invisible.** A white powder puff lit like the snow was the snow's exact colour. A puff a little
  *brighter* than the lit snow reads (Color white, `LightInfluence` 0.4, `Brightness` 2.2, `LightEmission` 0.15); a
  bluish-grey one looked like dust.

**Rule:** for a pooled emitter, move its part (`part.CFrame = CFrame.new(hit)`) before `Emit()`; check the effect's spawn
height against the snow or ground it should come out of; and give white particles a little more brightness than the
white world behind them. Related: `juice-a-repeated-action`, `before-after-screenshot-sheets`.
