# A passing test for a fix needs one control run with the fix switched off

**What happened:** in Odyssey 9 (Dec 2026), ANVIL the companion got stuck again and again on props the path-finder
can't see. The fix: after 3 stuck checks in a row (2.5 s apart) he catches up out of sight. The live test (a wall the
path-finder is told to ignore, with a `PathfindingModifier` set to `PassThrough`) passed twice, after 9.9 s and 10.1 s.
But the game already had an older rule that catches him up after 10 seconds with no path, and 9.9 s looked like that rule,
not the new fix.

**The control:** in a scratch place built from the branch (no Rojo connected, never saved), the fix's constant was
set to 999 in the script's Source in Edit mode and the same test was run. He stayed behind the wall for the whole 25 s
and the test failed. So the pass really came from the new fix.

**Rule:** when a fix's test passes and the game has another mechanism that could cause the same result (a timer, a
fallback, a retry), run the test once with the fix switched off. Fail without it, pass with it, and only then call it
tested. Do the switch-off in a throwaway built place, never in a Studio that Rojo serves.
