# Running a 2-player test (Server & Clients) without the person

**What happened:** Grass game, 2026-11-22. The brief asked for a test with several players. The MCP's play tool only
starts a one-player test, but Studio's own buttons can be pressed with `tools/desk-click/screen.ps1`, and the MCP then
reaches every window.

**How:**
1. Studio in front. The mode box at the top left (it says "Test"): click it, choose **Server & Clients**.
2. A player count box appears next to the play button: click the number, `type "^a"`, `type "2"`, `type "{ENTER}"`.
3. Press the blue play button. A server window and two player windows open (one Studio process each; give them
   about 20 seconds). `list_roblox_studios` lists each as its own id with no name; `get_studio_state` tells them apart
   ("Focused DataModel: Server" is the server window). DevTools works in the server window's Server side; each player
   window has its own Client side.
4. To stop: the play tool's stop on the server id doesn't close them. Bring the edit window to the front and press the
   red stop button next to play. Then set the mode box back to **Test**, or the next MCP play starts three windows.

**Before stopping** (Snow Day Shovelers, 2026-11-25): read the server window's Output (`get_console_output` on its
id) first: stop closes the windows and their Output with them. The ids that answered: the server answers on its Server
side, each player window on its Client side; try both sides on each id to tell them apart.

**A late joiner can't be added this way:** the toolbar during the run has no add-player button. Start with 1 player,
dig, and ask the person how to add one, or write the check as an open to-do.

**Also:** in these windows `Stats.DataReceiveKbps` reads 0 (Studio doesn't count its own loopback): count your own
remote bytes. Test players have UserIds -1, -2 (allow 0 and below for dev tools in Studio only).

**Only when the person is away from the computer** (Snow Day Shovelers, 2026-11-25): they switched to Chrome between
the screen picture and the click, and the click landed on a Chrome tab. If they're at the PC, ask them to start it
(three clicks), then drive the windows from the MCP.

**Rule:** two-player checks (does player 2 see player 1's change, the same state on both) can be run without the
person. It opens three more Studio windows: on a weak laptop ask first. Related: `mcp-movement-from-client`.
