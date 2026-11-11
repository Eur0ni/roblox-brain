# Keep audio quiet: one place for every level, hums only up close

**What happened:** in Airplanes (2026-11-11), with the PC at 100%, joining blasted the music at full volume and the
portal hum was "unbearable". Music played at 0.4 from the first second, every sound picked its own volume (up to 0.8),
and the Rift hum was 0.5 and still heard 160 studs away.

**Fix:** every level in one module (`modules/SoundLevels`): music 0.1 (boss music 0.13), each one-shot multiplied by
0.55, the music starting silent and fading in over 6 s. Groups Master → Music / Effects / Ambient (the Sounds slider
turns Effects and Ambient). Looped world sounds (hums, idle loops) through one helper: volume 0.06-0.2,
`InverseTapered` roll-off, gone by 25-40 studs. Saved slider values keep working: 100% now means the quieter level.

**But not too short (same day):** the targets' sounds, cut off at 30-60 studs, were silent unless the camera was
pushed right up to them. Roblox hears 3D sounds from the **camera**, not the character, and a third-person camera sits
15-25 studs behind the player: from a pad to its target that was 40-55 studs. Fix: hits out to 120 studs, idle loops
to 70, full volume up to 30% of that.

**Rule:** start quiet: music about 0.1, one-shots 0.2-0.4, loops under 0.2. Never start music at full volume: fade it
in. Put every looped sound on a part with a `RollOffMaxDistance`, never in SoundService. Set that distance from where
the **camera** is when the player is meant to hear it (camera distance + 20 or more), not from where the character
stands. Test at 100% system volume, from the normal camera, before calling audio done.
