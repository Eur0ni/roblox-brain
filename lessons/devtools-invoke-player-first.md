# DevTools:Invoke takes the player before the arguments

**What happened:** Tidewright, 2026-12-05. A playtest called `DevTools:Invoke("timers", 300, 10, 4)` and
`DevTools:Invoke("scenario", "helpfort")`. The timers came out shifted (orders 10 s instead of 300) and the scenario
command answered with its usage text, so a test ran for a minute with no match. The hook is
`OnInvoke(command, player, ...)`: the first value after the command is the player.

**Fix:** always pass the player (or `nil` for the first player): `DevTools:Invoke("scenario", player, "helpfort")`,
`DevTools:Invoke("timers", player, 300, 10, 4)`. Print every DevTools answer in the test and read it before trusting
the rest of the run.

Related: [[dev-preview-by-workspace-attribute]].
