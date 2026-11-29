# Balance sound volumes by measured loudness (you can't hear them, and the recordings differ 50x)

**What happened:** Tidewright, 2026-11-28. Five Pro Sound Effects sounds got volumes by feel: water 0.12, far gulls
0.03, a hand bell 0.4, horns 0.3. Measured, the bell's strike peaks at 371 and the horns at 43, so at the lock the
bell would ring about ten times louder than anything else; the gull recording peaks at 6, so at 0.03 it was silent.

**How to measure:** on the Client side of a playtest, play each sound at Volume 1 (silence the game's loops first),
sample `Sound.PlaybackLoudness` every Heartbeat for its length, keep the average and the peak. **PlaybackLoudness is
the recording's own loudness: it ignores `Volume`** (a loop at 0.12 still read 52). So what a player hears is about
loudness x Volume (x the game's effects level for one-shots). Pick the heard peak you want for each role and solve
for Volume.

**Tidewright's numbers** (average / peak at volume 1): water lap 8 / 52, gulls 2 / 6, brass hand bell 10 / 371,
tugboat horn (0.85x) 7 / 43, the same slowed to a foghorn (0.6x) 4 / 44, paper rustle 6 / 40. Chosen heard peaks: a
bed of ~6 (water), UI ~8, event horns ~12, the lock bell ~20 (a signal, not a jolt).

**Rule:** before any sound ships, measure every one this way and set volumes from the numbers; write the numbers next
to the volumes. A sharp strike (bells, hits) needs a much lower volume than a sustained sound. Related:
`audio-too-loud`, `count-how-often-a-sound-plays`, `sounds-process-cc0`.
