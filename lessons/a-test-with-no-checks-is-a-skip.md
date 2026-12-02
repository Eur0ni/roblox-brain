# A test case that makes no check is a skip, not a pass

**What happened:** Odyssey 9, 2026-12-02. Seven specs began with `if not map then return end` ("needs BuildWorld"). In a
place without the map, every one of them was counted as a **pass**. A broken or missing Earth map would show a green
run. One more case checked its rules only with `error()`, never with `expect`, so a counter couldn't tell it ran at all.

**Fix:** the TestRunner counts the `expect` calls each case makes. A case that finishes with zero checks is reported
`[SKIP] ... | no checks ran`, and the summary says "n skipped". `t.skip(reason)` skips on purpose, with a reason. The
`error()`-only case got one real `expect` at the end. Each new world check also got a planted-defect self-test: a
copy of the problem built in ServerStorage (a second Spawn, a wall on the spot) that the check must catch.

**Rule:** a test that can't fail proves nothing. Count checks per case, and show skips. Give every new check one
planted defect it must catch before trusting its green.
