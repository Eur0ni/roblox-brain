# PowerShell traps in our offline tools

**What happened:** writing `tools/prep-glb` (Windows PowerShell 5.1), two bugs cost time:
1. `[math]::Max(0, [math]::Min(1, $v))` rounded `$v` to 0 or 1. With whole numbers PowerShell
   picks `Math.Min(int, int)` and turns `$v` into an int. Every colour came out pure blue
   (`#0000ff`) or white (`#ffffff`).
2. A `-Palette` parameter stopped working after a `$palette = @()` line further down: PowerShell
   variable names ignore case, so both are the same variable.

**Fix:** `[math]::Min([double]1.0, $v)`; rename the list to `$paletteColours`.

**Rule:** in PowerShell maths, write `0.0` / `1.0` (or cast to `[double]`). Never give two
variables names that differ only in case, and never reuse a parameter's name. Also: `"$var:"`
in a string is a parse error (drive syntax), write `"${var}:"`. Test number output once on a
Czech/German Windows: `-join` and `Format-Table` print decimal commas, but `ConvertTo-Json` and
`[double]::Parse(..., InvariantCulture)` don't.

**Also (2026-11-15, Airplanes balancing):** the case trap again, three times in one model: a loop counter `$k` wiped a
table `$K`, a `$boosts` list clobbered the script's `[string]$Boosts` parameter (the list became the text "1 1.2 1.35"),
and then `$number *= $boosts[0]` multiplied by the CHARACTER '1', whose code is 49: every max level jumped ~85 levels.
Prefix a tool's own variables (`$rbScale`, `$capFactors`) and grep the script for the name in any case first.

**Also (2026-11-09, `tools/catch-up-main`):** a function that returns a list with one item hands
back the item itself, not a list. `(Get-Lines)[0]` on one path gave `C`, the path's first letter.
Wrap the call: `@(Get-Lines)[0]`, `@(Get-Lines).Count`.

**Also (2026-11-09, Airplanes):** `gh pr create --body $body` with a here-string that has `"quotes"`
inside breaks into "unknown arguments": Windows PowerShell 5.1 passes quotes to native programs
wrongly. Write the text to a file and use `--body-file` (`git commit -F` for commits).
Worse with commits (2026-11-15): when `git commit -m @'...'@` fails like this, its files stay staged, and the next
`git add x; git commit` in the same command takes them all under the wrong message. Use `-F` from the start.

**Also (2026-12-04, Tidewright):** from Git Bash, `powershell -File tool.ps1 -Only a,b` hands the script ONE string
"a,b", so a `[string[]]$Only` filter matched nothing and the tool quietly built nothing. And `powershell -Command "& .\tool.ps1"`
can fail on the execution policy. Run such tools from the PowerShell tool directly, or pass
`-Command "& .\tool.ps1 -Only @('a','b')"` with `-ExecutionPolicy Bypass`.

**Zips (Tidewright, 2026-12-04):** Windows PowerShell 5.1 `Compress-Archive` writes backslashes into zip paths, which
some unzippers turn into one flat folder. `tar.exe -a -c -f out.zip <folder>` (built into Windows 10) writes forward
slashes.

**Also (2026-12-05, Tidewright Blender jobs):** from Git Bash, `powershell -NoProfile -Command "& .\tools\blendrun.ps1 ..." > /dev/null 2>&1`
ran nothing, and with the output thrown away nothing said so. The job log on disk was the previous run's, so two rounds of
"results" were stale and looked like the fix had no effect. Run PowerShell scripts with the PowerShell tool, keep the runner's
own status line visible, and before trusting a log check that it has a field or a time from this run.
