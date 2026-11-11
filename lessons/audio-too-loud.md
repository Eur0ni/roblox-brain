# Keep audio quiet: one place for every level, hums only up close

**What happened:** in Airplanes (2026-11-11), with the PC at 100%, joining blasted the music at full volume and the
portal hum was "unbearable". Music played at 0.4 from the first second, every sound picked its own volume (up to 0.8),
and the Rift hum was 0.5 and still heard 160 studs away.

**Fix:** every level in one module (`modules/SoundLevels`): music 0.1 (boss music 0.13), each one-shot multiplied by
0.55, the music starting silent and fading in over 6 s. Groups Master → Music / Effects / Ambient (the Sounds slider
turns Effects and Ambient). Looped world sounds (hums, idle loops) through one helper: volume 0.06-0.2,
`InverseTapered` roll-off, gone by 25-40 studs. Saved slider values keep working: 100% now means the quieter level.

**Rule:** start quiet: music about 0.1, one-shots 0.2-0.4, loops under 0.2 and heard only within 40 studs. Never
start music at full volume: fade it in. Put every looped sound on a part with a short `RollOffMaxDistance`, never in
SoundService. Test at 100% system volume before calling audio done.
