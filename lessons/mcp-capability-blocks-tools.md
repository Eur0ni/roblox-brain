# The Studio MCP can be blocked from game tools and builders

**What happened:** on 2026-11-05 (Airplanes), `require(game.ServerStorage.Tools.MapBuilder:Clone())`
and `ServerStorage.DevTools:Invoke(...)` both failed from the MCP's code tool: "The current thread
cannot require 'MapBuilder' since 'MapBuilder' has an additional value for the Capabilities
property: Network". These calls worked in earlier sessions. Claude then handed the map rebuild to
the user, who was annoyed: the map could have been checked and tests run without them.

**Fix:** this is Roblox's sandbox, so don't try to trick it (no `loadstring` of the source). Use
what the MCP may still do. All of these worked:
- **Press the game's own buttons:** `user_mouse_input` with an `instance_path` such as
  `LocalPlayer.PlayerGui.Hud.DevPanel.Buttons.bossFightNow.Body.Text`. A Studio-only DEV panel in
  the game gives the MCP a way to run dev commands.
- **Read and change instances directly:** in Edit mode, Workspace can be read and changed. In play,
  on the Server side, `character:PivotTo(cf)` holds a character in place for a test.
- **Watch from the Client side:** log what appears in an effects folder, and read parts' positions.
- **Pass results between sides:** set an attribute on Workspace on the Server side, and read it on
  the Client side.

**Rule:** before handing a step to the user, look for an allowed way to do it. A real rebuild by the
builder still needs the Command Bar, so give the user the exact line only when nothing else works.
Give every game a DEV panel as well as DevTools.
