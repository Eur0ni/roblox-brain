# A local declared below the function that uses it is a nil global

**What happened:** Airplanes, 2026-11-19. Settings got a new choice, `local flightAngle`, written above the new row's
code but *below* `save()`, which sends it to the server. `save()` compiled fine and sent `nil` every time: inside it,
`flightAngle` was a global, not the local further down. The button showed SIDE, the server kept FRONT. No error
anywhere, and `loadstring` compile checks passed.

**Fix:** declare the local above every function that reads it. When a playtest shows "the screen changed but the server
didn't", read the attribute the server sets and check the order of the locals first.

**Why it slips through:** Luau (like Lua) resolves a name when the function is compiled. A later `local` doesn't reach
back. `--!strict` type checking in an editor would flag the unknown global, but Studio's runtime and a `loadstring`
check don't.
