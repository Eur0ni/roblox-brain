# Watching a video someone sends: captions first, Gemini for the rest

**What happened (2026-11-23):** Jakub added a Google AI Studio key (the `GEMINI_API_KEY` environment variable) for the
video skill (the `claude-video-vision` MCP; skills `watch-video` and `video-perception`) and sent a 13-minute YouTube
video about Roblox ads. A first test on a short YouTube video passed but proved nothing about the key: **when a YouTube
video has captions, the skill uses YouTube's captions and never calls Gemini.** The key was proved with a 6-second
local clip with speech and no captions (Windows' speech voice through `System.Speech`, then ffmpeg), which Gemini
wrote down word for word. The 13-minute 1080p video's analysis took over 2 minutes and finished in the background.

**Rule:**
- Test the key with a **local file with no captions**, never a YouTube video. `video_setup` (backend `gemini-api`)
  only checks that ffmpeg, yt-dlp and the key are there, not that the key works.
- Videos over 30 s: `video_analyze` first (scene changes, silence, transcription). The whole talk is in its
  transcript. Then `video_watch` only the parts where the screen matters (dashboards, numbers, thumbnails) with
  `segments` at about 0.1 fps, 1024 px wide so the numbers can be read, `skip_audio` (the transcript is already there)
  and `view_sample` about 12.
- A creator's tutorial is one person's experience, and often sponsored: separate the advice from the ad, and set every
  number against our own (`postmortems/`) before it goes into the brain. Example:
  [platform/ads-step-by-step.md](../platform/ads-step-by-step.md).
