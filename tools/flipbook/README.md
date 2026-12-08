# flipbook: short gameplay recordings from timed Studio screenshots

For review clips when there is no screen recorder or ffmpeg (lesson: `lessons/recordings-without-a-video-tool.md`).

1. Capture frames during a playtest. Real time, without touching the screen:
   `powershell -File bgclip.ps1 -outDir cap -seconds 60 -title "*MyGame*"` (about 10 frames a second, writes
   start.txt and times.txt), then cut by the times the play script printed:
   `node cut_clips.js cap none clips kraken=19:34:11.000-19:34:40.000 ...` (prints the frame rate for step 3).
   Or any loop that saves the Studio window every 0.5-1 s, named by Unix ms, then step 2.
2. Write a list file (one frame path per line, forward slashes) and resize, cropping off the Studio chrome:
   `powershell -File resize.ps1 -listFile list.txt -outDir frames -width 1280 -quality 85`
   (crop defaults: x 10, y 175, 1738 x 842 of a maximized 1936 x 1096 Studio window; pass -cx -cy -cw -ch otherwise).
3. MP4 with Blender's own FFmpeg (light; on the 8 GB laptop run it through the memory watchdog):
   `blender -b --factory-startup --python frames_to_mp4.py -- frames out.mp4 4`
4. Optional HTML flipbook with captions (frames inside, one file):
   `node build.js frames out.html "Title" 3 labels.json` where labels.json maps `"0000.jpg"` to a caption.
