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

Tools: `tools/flipbook/` (resize.ps1, frames_to_mp4.py, build.js).
Related: [[mcp-capture-works-in-playtest]], [[render-memory-follows-pixels]].
