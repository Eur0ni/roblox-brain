# Store sounds are too loud and often ripped: process CC0 files instead

**What happened:** Claude chose boss sounds from the Creator Store by name (Airplanes, 2026-11-05).
The user said every one was super loud, the roar almost squeaked and the punches were weak. Many
results were also ripped from other games (their descriptions say so), and Claude can't listen.

**Fix:** download CC0 files (OpenGameArt's "100 CC0 SFX" packs, its "gorilla sounds", kenney.nl),
check the licence on each page, and process them with `ffmpeg`:
- **Measure instead of listening:** `-af volumedetect` gives the peak and average. Run it again with
  `highpass=f=2000` for squeak and `lowpass=f=300` for weight. A low thud has almost nothing above
  2000 Hz.
- **Make it bigger:** pitch down with `asetrate=<rate*0.72>,aresample=44100`, plus `bass=g=5:f=140`.
- **Match the loudness:** raise or lower each file so its average is about -24 dB, then
  `alimiter=limit=0.5:level=disabled` for the peaks. Then a volume of 0.5-0.8 in the game is calm.
- **Whooshes:** filtered noise works, and there's no licence to check:
  `anoisesrc=d=0.8:c=pink`, `highpass`, `lowpass`, and `afade` in and out.

**Also:** check `Sound.TimeLength` in a playtest (it stays 0 in Edit mode). One "thunder strike" was
18 seconds long and would have piled up. Attacks sent with `FireAllClients` reach every screen, so
only play their sounds when the camera is in that arena. Keep the source files in the repo with a
README of where each came from.

**Rule:** say plainly that Claude can't hear them, and have someone listen once. Measuring catches
loudness and squeak, not whether a sound fits.
