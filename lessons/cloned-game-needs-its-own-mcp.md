# A cloned teammate's game has no Studio MCP until it's added for its folder

**What happened:** Snow Day Shovelers, 2026-11-25. Zrzy69 cloned Jakub's repo next to the other games and asked for the
snow grid with a Studio and phone test. The Studio MCP is set up per folder (in `~/.claude.json`), and the session
had started in the `RobloxGames` folder, which has no MCP. So Claude could write and check the code but not play it.
Only the `roblox-new-project` skill adds the MCP (its step 6), and a clone never goes through that skill.

**Fix:** after cloning a game: `wally install`, then from inside the game folder
`claude mcp add Roblox_Studio -- cmd.exe /c 'cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat'` (the user may have to run it:
auto mode blocked it), then restart Claude **inside the game folder**. Until then, check the logic offline
(`test-a-module-offline-with-the-luau-cli`) and open the pull request as a draft that says what isn't played yet.

**Rule:** before starting a playtest task, check the MCP tools are there (the tool list has `Roblox_Studio`). If they
aren't, say so in the first reply, so the restart happens before the work and not after it.
