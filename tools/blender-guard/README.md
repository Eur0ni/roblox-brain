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
- Run it with the shell tool's background option for long bakes and keep working (`work-ahead-during-bakes`). Don't
  leave the session idle with a background job on a low-memory laptop: Claude Code may stop it (`jakubs-laptop`).
- Lesson: `blender-while-a-game-runs`.

## run_jobs.ps1: a list of jobs, resumable

Tidewright's batch runner (`art/production/tools/blendrun.ps1` there). A jobs file returns `@{ Name; Group; Dir; Args; Out }`
entries; the runner skips jobs whose outputs exist (images must open), waits for free memory, runs one Blender at a
time, stops it if free memory falls under `-StopFreeMB`, and writes one line per job to `review/render-ledger.csv`.

```powershell
powershell -ExecutionPolicy Bypass -File run_jobs.ps1 -Jobs jobs.ps1 -Only groupA,jobB [-Force] [-NewerThan "2026-12-04 18:00"] [-Blender <exe>]
```

- `-NewerThan` re-runs every job whose outputs are older than that time and skips the ones already redone: a stopped
  batch resumes where it stopped. `-Force` re-runs everything named.
- Finds Blender by itself (newest under Program Files), or `-Blender`, or `TIDEWRIGHT_BLENDER`; set the root and
  ledger paths at the top for another project.
- Before trusting a GPU: Tidewright's `tools/gpu_check.py` lists the Cycles devices Blender sees, the graphics memory
  (nvidia-smi) and times one test scene on CPU and GPU.
