# Studio MCP calls sent together run one after the other

**What happened:** Grass game, 2026-11-22, a Server & Clients test. To count what a player receives while the
server samples the containers, both `execute_luau` calls (server window and player window, each waiting 100 s) were
sent in one message. They ran one after the other: the player's 100 s started when the server's ended, on an almost
bare field, and counted 1 emptying instead of 24. A "fire on the server, listen on the client" check sent together
saw 0 events for the same reason. Two more hangs the same day: `Players.PlayerAdded:Wait()` and
`player.CharacterAdded:Wait()` at the top of a call wait forever when the player or character is already there (the
call was moved to the background after 120 s and had to be stopped).

**Fix:** start the measuring loop with `task.spawn` in a short call that returns at once, keep the result in an
attribute (`workspace:SetAttribute("CountResult", ...)` on that side), then do the other window's work, then read
the attribute with a third call. Use `player.Character or player.CharacterAdded:Wait()`, and look at
`Players:GetPlayers()` before waiting for a new player.

**Rule:** one MCP call at a time is the honest model. Anything that must overlap runs inside the game (`task.spawn`)
and reports through an attribute. Related: `server-and-clients-from-the-mcp`.
