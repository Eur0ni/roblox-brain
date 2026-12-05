# The Luau CLI is missing in a new worktree

**What happened:** Tidewright, 2026-12-05. The offline test runner exited with code 1 and printed nothing in
`Worktrees/dev-integration`. The `luau.exe` it calls lives in `test/offline/bin/`, which is git-ignored, so a new
worktree doesn't have it.

**Fix:** point the runner at the main checkout's copy:
`LUAU=C:/Users/<you>/Documents/RobloxGames/<Game>/test/offline/bin/luau.exe node test/offline/run.js` (the runners read
`LUAU`). Or copy the bin folder into the worktree once. A runner that exits 1 with no output: check the interpreter path
first.

Related: [[test-a-module-offline-with-the-luau-cli]].
