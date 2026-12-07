# Never more than 2 Studio windows: the person's game and one test copy

**What happened:** Snow Day Shovelers, 2026-12-07. One session opened a new test copy for every job: `HouseKit.rbxl`
(left open from an earlier session), `StationBlockout.rbxl`, then `MittenLaneBlockout.rbxl`, each "left open so you can
look". With the person's own game that made 4 Studio windows, 36 GB of 48 in use, while they also had a game and
Blender running. Zrzy69 made it a rule.

**The rule (Zrzy69):**
- At most 2 Studio windows: the person's own game window and 1 test copy.
- One test copy file for all test work, for example `claude-log/test-copies/TestCopy.rbxl`: close its window,
  `rojo build -o` over the same file, open it again. A new job is not a reason for a new file.
- Close every window you opened when the task ends. Screenshots in the log are what the person looks at, not a
  window left open.
- End every log entry with the list of open Studio windows.

**No memory check (Zrzy69, 2026-12-07, the same evening):** the first version of this rule also said "check the memory
before opening Studio; above 24 GB close something first". With a game, a browser and Discord open the PC sat at
31 GB all evening, none of it Claude's to close, so the check only blocked the work. He removed it: the window
count is the rule.

**How:**
```powershell
Get-Process RobloxStudioBeta | Select-Object Id, MainWindowTitle                 # the open windows
```
Close only a window this session opened (`Stop-Process -Id <its id>`): a test copy has nothing to save, the map is
rebuilt by `BuildWorld`. A window an earlier session left open is the person's to close: on 7 Dec a command that
closed this session's two windows and an older one was refused by Claude Code's auto mode; the same command with
only this session's two went through. Name the leftover window in the report.

Related: `jakubs-laptop`, `branch-in-a-worktree-with-its-own-rojo`.
