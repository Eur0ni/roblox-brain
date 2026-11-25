---
name: roblox-playtest
description: Roblox projects only. Use when playtesting a Roblox game through the Roblox Studio MCP - starting and stopping play, driving the game with DevTools dev commands, moving the character, reading the Output for errors, and taking screenshots. Not for non-Roblox projects.
---

# Playtest with the Studio MCP

## Before you start
1. Rojo is running and connected. If you changed `default.project.json` or added folders,
   restart `rojo serve` and ask the user to reconnect.
2. Check that the newest code is in Studio: read the Source of one script you changed and look
   for a line you just wrote. (If Rojo crashed, Studio silently runs old code.)
2b. In Edit mode, compile every script you changed: `loadstring(script.Source, script.Name)` gives the function, or nil
    and the mistake. Never call it. Lesson: `mcp-compile-check`. And `workspace:GetChildren()` should hold only the map
    (imported packs left there float in the game: `import-leftovers-float-in-the-map`).
3. Studio window in front (screenshots and RenderStepped effects stop when it's minimized).
4. If the user is playing, don't stop their playtest: wait for Edit mode.
5. Building in Edit mode: `require(game.ServerStorage.Tools.BuildWorld:Clone())` (always
   `:Clone()`, or `require` returns the old cached version). Remind the user to save (Ctrl+S).
   If the MCP gets "cannot require ... Capabilities", it can't run the builder (Roblox's sandbox:
   don't trick it). Check whether the place already has the change, change Workspace directly for
   a test if that's enough, and give the user the Command Bar line only when nothing else works.

## Run it
1. Start play (server + one player) with the MCP's play tool.
2. Wait until the player's data has loaded (e.g. an attribute the game sets on load).
3. Drive the game through **DevTools**, on the server side. The MCP's code runs in its own Luau
   VM, so requiring game modules gives empty copies; DevTools reaches the real ones:
   ```lua
   local p = game.Players:GetPlayers()[1]
   local dev = game.ServerStorage.DevTools
   print(dev:Invoke("help"))               -- every command
   print(dev:Invoke("addCoins", p, 5000))  -- whatever the game has
   ```
   The game's commands are listed in its CLAUDE.md. Missing one? Add it to the game
   (`DevTools.register`) instead of hacking state from the MCP.
   **If `Invoke` fails with "cannot invoke ... Capabilities"**, press the game's DEV panel instead:
   `user_mouse_input` with `moveTo` + an `instance_path` (for example
   `LocalPlayer.PlayerGui.Hud.DevPanel.Buttons.someButton.Body.Text`), then `mouseButtonClick`. Find
   the buttons by listing the PlayerGui from the Client side. To check a result, watch instances
   from the Client side, or set an attribute on Workspace on the Server side and read it on the
   Client side. Lesson: `mcp-capability-blocks-tools`.
4. Moving the player: from the **client** side (server `Humanoid:MoveTo` fights client physics),
   or `character:PivotTo(cf)` after `player:RequestStreamAroundAsync(pos)` when streaming is on.
   To hold a character in one spot for a test (behind cover, say), loop `PivotTo` on the Server side.
   To walk, call `Humanoid:Move(dir)` every frame from `RunService:BindToRenderStep(name,
   Enum.RenderPriority.Character.Value + 1, ...)`: a Move every 0.1 s from a loop is undone by Roblox's controls and
   barely moves (`moveto-leaves-movedirection-zero`). Date-based features: fake the date with the game's `setDate`
   (`one-clock-for-every-date-rule`).
5. Read the Output: every error and warning since play started. Fix errors before anything else.
   Known harmless noise is listed in the game's DESIGN.md "known issues".
6. Screenshots: only when a visual result matters, at most one per room, from player height.
   In Play the screenshot tool ignores its camera position: hold the camera with `BindToRenderStep` on the Client side.
   For fast effects, fly a slow copy in a circle. Lesson: `watching-effects-in-a-playtest`.
7. Stop play when done.

## What one playtest can't check
- Only one player: features for two or more (trading, visiting, leaderboards between players)
  need the user: Test tab → Clients and Servers → 2 players.
- Saving: needs a published place with "Enable Studio Access to API Services" (otherwise
  ProfileStore uses a mock and nothing is kept).
- Real Robux: use DevTools `buyProduct` / `setPass`; Studio test purchases once ids exist.
- Phone performance: ask the user to try the device emulator or a real phone.

## Report
Tell the user simply: what you tested, what worked, what failed (with the Output line), what you
fixed, and what they should try themselves.
