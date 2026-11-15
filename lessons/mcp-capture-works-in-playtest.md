# The MCP's screen capture works during a playtest, and without the window in front

**What happened:** Airplanes (2026-11-15). To look at new leaderboards, Claude brought Studio to the front and took a
Windows screenshot. The picture was the owner's own screen: he was in the middle of another game. The MCP's
`screen_capture` needed none of that: called during a playtest it returns the running game's picture, even with
Studio behind other windows.

**Fix:** aim the camera from code (a scripted camera on the Client, e.g. a film tool's still shot), then call
`screen_capture`. Check that texts fit by reading `TextFits` on the labels instead of squinting.

**Rule:** never screenshot the desktop or pull Studio to the front to look at something: the person may be using the
computer. `screen_capture` in a playtest is enough. (ViewportFrames still come out empty: see
[mcp-capture-no-viewports](mcp-capture-no-viewports.md).)
