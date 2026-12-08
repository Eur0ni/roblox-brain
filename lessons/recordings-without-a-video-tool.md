# Short gameplay recordings without a video tool: Blender's FFmpeg

**What happened:** Tidewright, 2026-12-05. The owner asked for "short gameplay recordings" for the milestone review. The
second laptop has no ffmpeg and no screen recorder we can drive, and Studio's own recorder needs clicks.

**Fix:**
1. Capture timed screenshots of the Studio window during the playtest (a background PowerShell loop, one frame every
   0.5-1 s, named by Unix ms; the test script prints `MARK` times to line frames up with events).
2. Crop off the Studio chrome and resize (System.Drawing, one PowerShell run for all frames).
3. Encode with Blender's built-in FFmpeg, in the background: the sequence editor with one image strip, H.264 MP4,
   even width and height. Light: ~0.5 GB, 20-40 s for 50-90 frames. On the 8 GB laptop run it through the memory
   watchdog like any Blender job.
4. Optional: a self-contained HTML flipbook (frames as base64, play / pause / speed, captions from the MARK times) for
   reviewers who want to step frame by frame.

**A moving subject (Tidewright whale, 2026-12-06):** a test LocalScript camera bound at `RenderPriority.Last + 6`
follows the model and sends a line with the Unix-ms time whenever its playing animation tracks change (told apart by
`track.Length`). The server test script changes the zoom on those lines; the screenshot loop runs on its own clock
(Unix-ms file names), and the frames are picked by the reported times. Two surfacings of a rare animal took one
4-minute playtest. A "hide the HUD" test mode does not survive the game rebuilding its HUD: check the frames.

**Real time (Tidewright Q28, 2026-12-08):** `tools/flipbook/bgclip.ps1` grabs the Studio window with `PrintWindow`
in a tight loop (9-11 frames a second on the 8 GB laptop) without bringing it to the front, so the person's screen is
untouched, and writes `start.txt` (the wall clock of frame 0) beside `times.txt`. The play script prints
`[view] name HH:mm:ss.SSS` lines; `cut_clips.js` cuts the capture into clips and stills by those times and prints the
frame rate to give `frames_to_mp4.py`, so the MP4 plays at real speed. Two traps:
- **Do not capture while the machine is busy** (a Blender encode in the background): PowerShell started 3-4 s late
  and the grabs came late too (6 fps), so every still showed the next view. Before `start.txt` the start time was
  guessed; now it is measured, but a busy capture is still thrown away and repeated.
- **Check a sheet of the stills against their labels** before they go in a review: a one-view shift is easy to miss.

Tools: `tools/flipbook/` (bgclip.ps1, cut_clips.js, resize.ps1, frames_to_mp4.py, build.js).
Related: [[mcp-capture-works-in-playtest]], [[render-memory-follows-pixels]], [[small-animals-at-strategy-zoom]].
