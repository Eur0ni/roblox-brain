# blender-guard

Runs a headless Blender job at BelowNormal priority and stops it if the PC's free **commit** memory falls under a
limit, so a big build or bake can never take Studio or a running game down with it. Prints the job's peak memory and
the lowest free memory seen.

```powershell
& "<brain>\tools\blender-guard\run_guarded.ps1" -BlendArgs "-b --factory-startup -t 3 --python my_script.py -- args" `
  -Log "$env:TEMP\job.log" -MinFreeMB 600
```

- `-t 2` or `-t 3` in the Blender arguments keeps cores free for the person.
- Blender's own messages go to `-Log` (and `-Log` + `.err`); print with `flush=True` to see progress while it runs.
- Run it with the shell tool's background option for long bakes and keep working (`work-ahead-during-bakes`).
- Lesson: `blender-while-a-game-runs`.
