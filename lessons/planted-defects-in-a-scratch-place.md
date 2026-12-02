# Planting a defect in a scratch place: change the Source in Edit, run, put it back, prove it

**What happened:** Odyssey 9, 2026-12-02, checking the LightBridge fix. Three planted defects proved the five new spec
tests:
- `release` without the give-back: 1 test failed;
- no give-back when not allowed: 4 failed;
- the bridge's own colour taken for the game's: 4 failed.

**How:**
1. Use a place made with `rojo build` that Rojo doesn't serve. Never a synced place: Rojo would overwrite it.
2. In Edit, keep the original Source in `_G` (it survives between `execute_luau` calls).
3. Replace one line with `gsub`. Check that the count is 1 and that `loadstring` still compiles.
4. Play, run the tests (`runTests`), read which ones fail, then stop.
5. Plant the next defect **from the original**, not from the previous defect.
6. At the end, put the `_G` original back and prove it:
   - no planted marker is left;
   - the length equals the file's length minus its CR count (`rojo build` turns CRLF into LF).

**Rule:**
- Never save or publish that place while a defect is in it.
- Report which test caught each defect. A defect no test catches is a missing test.

Related: [a-test-with-no-checks-is-a-skip](a-test-with-no-checks-is-a-skip.md),
[chained-stages-hide-later-defects](chained-stages-hide-later-defects.md).
