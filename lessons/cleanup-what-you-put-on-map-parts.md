# A part's cleanup only takes its own folder: destroy what you put on the map's parts

**What happened:** Odyssey 9's vents part made its prompts with a helper that kept them in a list. `stop()` destroyed the
part's own folder (which took most prompts with it) and cleared the list. But "Kick the grate" sat on `VentExit`, a part
of the map, not of the folder. Every start of the part added one more: after two test runs WorldIntegrity found two
identical prompts on the grate. Any restart (a retry after being caught, PLAY AGAIN) would have stacked them in play.

**Fix:** a `clearPrompts()` that calls `:Destroy()` on everything in the list, then clears it, used by both `start()`
and `stop()`. A live test starts the part twice and counts the prompts on the map part: exactly 1. Put back the old line
and that stage fails ("expected 1, got 3").

**Rule:** anything a feature adds to the map's own parts (prompts, attachments, lights, highlights, attributes,
connections) must be removed by name or by reference when the feature stops. `table.clear` on your list removes
nothing from the world. A "start it twice" test finds it.
Related: [stale-timers-pass-a-module-token](stale-timers-pass-a-module-token.md), [chained-stages-hide-later-defects](chained-stages-hide-later-defects.md).
