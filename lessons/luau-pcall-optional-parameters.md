# In strict Luau, pcall a closure when the function has optional parameters

**What happened:** Tidewright, 2026-12-06. A spec checked that an unknown island errors:
`pcall(ArtBerths.berth, "X9")`, where `berth(id: string, slot: number?)`. The tests ran, but the `--!strict` type
check failed with "Argument count mismatch": the checker can't match the optional parameter through `pcall`.

**Fix:** `pcall(function() return ArtBerths.berth("X9") end)`. The type check was clean and the test was the same.

**Rule:** in strict code, wrap the call in a closure instead of passing the function and its arguments to `pcall`.
Run the type checker on specs too, not only the tests.

Related: `test-a-module-offline-with-the-luau-cli`.
