# A test that assumes today's date breaks when the calendar moves on

**What happened:** Snow Day Shovelers, 2026-12-07. `runTests` had passed 113 of 113 on 4 Dec. Three days later, with no
code change, 2 failed: "expected 11, got 8". Two `SnowGrid.spec` tests checked Cocoa Court's full depth and had a
comment "today (before 5 Dec): full again". On 5 Dec a newer street opened, the catch-up rule made old streets
shallower, and the tests' "today" was no longer true. It looked like the map change under test had broken the snow.

**Fix:** each of those tests sets its own date through the game's clock (`Clock.setOffset(BEFORE_DROPS - os.time())`,
a constant at the top of the spec) and puts the offset back to 0 at the end.

**Rule:** a test never reads the real date. Any test that touches a date rule (unlocks, catch-up, daily resets, events)
sets the clock first and resets it after. When tests fail on a branch that did not touch that system, run them on
`main` in your head first: check whether a date in the game's config has passed since the last green run.
