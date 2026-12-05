# DevTools:Invoke takes the player before the arguments

**What happened:** Tidewright, 2026-12-05. A playtest called `DevTools:Invoke("timers", 300, 10, 4)` and
`DevTools:Invoke("scenario", "helpfort")`. The timers came out shifted (orders 10 s instead of 300) and the scenario
command answered with its usage text, so a test ran for a minute with no match. The hook is
`OnInvoke(command, player, ...)`: the first value after the command is the player.

**Fix:** always pass the player (or `nil` for the first player): `DevTools:Invoke("scenario", player, "helpfort")`,
`DevTools:Invoke("timers", player, 300, 10, 4)`. Print every DevTools answer in the test and read it before trusting
the rest of the run.

**And it can look like a game bug (6 Dec):** `Invoke("startMatch", "6")` passes the text "6" as the player, so
`MatchService.start({ "6" })` seats a fake human whose "player" is a string. The first private AI line to that seat
failed in `PactService` with "Unable to cast value to Object" (`FireClient` got text), and the error was reported to
the rules owner as a game bug for a day. The same match started with the real player: 0 errors in 11 turns. Before
reporting an error from a dev-command test, re-run it with the arguments checked. A one-line guard in the hook helps:
`assert(player == nil or (typeof(player) == "Instance" and player:IsA("Player")), "the second value is the player")`.

Related: [[dev-preview-by-workspace-attribute]].
