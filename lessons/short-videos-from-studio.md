# Short videos (TikTok, Shorts, Reels) made in Studio with free tools

**What happened:** Airplanes (2026-11-14/15): 19 vertical videos in two days, filmed in Studio, edited with ffmpeg.
The whole kit is in `Airplanes/tiktok/` and `Airplanes/src/client/Film`; start from `tiktok/README.md`.

**What worked:**
- A Studio-only film tool on the client: scripted camera shots (orbit, move, chase, still), fake players, a batch
  runner, a black "slate" frame between clips so ffmpeg can cut the recording.
- **Film sideways**: roll the camera a quarter turn so the wide Studio window holds a tall picture, then turn it
  upright in ffmpeg: real 1080x1920 instead of a blown-up middle strip. Hide everything flat on the screen meanwhile.
- Studio on the second screen and in front (55-79 fps; 30 on the laptop's panel, 15 in the background). Record with OBS.
- Fast flights: slow the game's flight down (a dev command, x2) and speed the clip up in the edit, or frames repeat.
- The owner's own avatar never in a shot, no game text in clean shots, the game's name on the end card.
- One JSON spec per video and a renderer: hook text from frame 1, a cut every 0.5-1.5 s, 10-12 s long.
- **Music**: royalty-free tracks the owner picks by ear; librosa (`uv run --with librosa`: no Python install needed)
  for tempo, beats and loud parts; start each video in a loud part, the payoff cut on a drop or a hard beat, the other
  cuts on beats; the mix at -14 LUFS. Claude can't hear: the owner has the last word on which track fits.
- Look at frames 300 px wide or more before sending: the owner sees on his phone what a thumbnail hides.

**Rule:** don't start from nothing: copy `Airplanes/tiktok/tools` and `src/client/Film`, and read its README.
