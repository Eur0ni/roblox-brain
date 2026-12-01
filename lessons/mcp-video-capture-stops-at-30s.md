# The MCP's video capture stops at 30 seconds, and needs Studio in front

**What happened:** Odyssey 9, 2026-11-30 and 12-01. A demonstration of a 70-second repair was filmed with the Studio
MCP's `video_capture`. Four things cost takes:

- **Every recording that ran long was 30.0 seconds** (30.02, 30.03, 30.10), with status "completed" and no warning.
  The rest of the take was simply not there.
- **A list of mouse actions takes longer than its waits add up to.** About 95 actions with 13 seconds of waits ran
  past 30 seconds. Lists of 40 to 60 actions with 150 ms steps came out at 19 to 27 seconds.
- **With Studio behind another window the film was 5 frames a second and the MCP's key presses never arrived**
  (`InputBegan` did not fire; a whole take showed the character standing still). `screen_capture` still works there,
  input and smooth video do not.
- **With a game running beside Studio**, even in front, the close-up ran at 16 frames a second: fine to show the
  order of things, not for judging feel or for a frame-rate number.

**Fix:** film in pieces of one or two steps, each under about 25 seconds: `video_capture` start, one input call,
`video_capture` stop, then read the game's state to see that the take did what it should before filming the next.
Bring Studio to the front first (`tools/desk-click/screen.ps1 front "<place>"`). Copy each file out of Roblox's
`tmp-capture-storage` folder straight away, check its length with `ffprobe`, look at a contact sheet
(`ffmpeg -i clip.mp4 -vf "fps=1,scale=592:-1,tile=5x4" -frames:v 1 sheet.jpg`) and join the pieces with ffmpeg's
`concat` filter (70 seconds at 1280 wide came to 1.2 MB with `-crf 27`).

**More (2026-12-01):** each simulated mouse action costs about 0.3 s on top of its wait, so a 60-step drag round a
handwheel took about 20 s of film. Film the one gesture you want to show by mouse, and the repetitive steps in a clip
of their own through the game's hold-key path (a Studio-only dev hook): five steps took 15 s. Opening a close-up from
`execute_luau` doesn't work at all (the MCP resets the camera type when the call ends: `mcp-resets-camera-type`):
press its key with `user_keyboard_input`.

**Rule:** plan a Studio film as clips of at most 25 seconds; never trust a take you have not looked at; say in the
review when a film was made beside a running game.
Related: [studio-fps-capped-in-background](studio-fps-capped-in-background.md),
[mcp-capture-works-in-playtest](mcp-capture-works-in-playtest.md), [mcp-resets-camera-type](mcp-resets-camera-type.md).
