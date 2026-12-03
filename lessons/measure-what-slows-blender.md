# Before blaming the laptop: measure what slows a Blender render

**What happened:** Tidewright, 2026-12-03, on the second laptop (i7-6600U, 2 cores and 4 threads, 7.9 GB RAM, Intel HD
520). Renders felt slow and memory was tight, and the guess was "not enough RAM". A sampler next to real jobs said
otherwise:
- CPU 93-108% busy for the whole render (100% = full speed at base clock; on mains power, no throttling); Blender
  itself about 83% of all CPU, the rest other apps.
- Blender used 340-610 MB with 1.2-1.7 GB free and no paging; disk idle after the 3 s scene load.
- Start-up and scene building were about 6 s of an 85 s job: batching shots in one Blender run saves little.
- Capping the AO and Bevel mask rays at 2 saved only 8%: not worth the risk to the look.
- The same lantern shots render 20-45% faster with the baked texture set than with the procedural recipe (image
  lookups are cheaper than layers of noise and Voronoi; the Bump node evaluates its height graph three times).
- A richer wall recipe (triplanar Voronoi rubble) took a wall close-up from 4.6 to 9.2 minutes and a three-quarter
  view of the house from 123 to 180 s at the same quality (28 samples, 1280 x 800). Blender peaked at 1.1 GB.

So the limit was shading cost on a 2-core CPU, and the HD 520 cannot render Cycles at all (no CUDA, OptiX, HIP or
oneAPI device). Memory only limits the big scenes (a whole ship, a harbor layout, a 21-island board).

**What helps:**
- Previews: fewer samples and a smaller resolution percentage, and close-ups only where the change is. Never a
  cheaper asset (simpler geometry or recipe) to save render time.
- Final material renders at full quality, in sequential memory-guarded jobs, only for the views that changed.
- `render_device()` in the shared material library picks a GPU when the machine has one, so the same job list runs
  on a desktop with a graphics card unchanged.
- Sampling on Windows: `Get-Counter` paths are translated on non-English Windows (they failed silently on a Czech
  system). The CIM classes `Win32_PerfFormattedData_Counters_ProcessorInformation`, `..._PerfOS_Memory` and
  `..._PerfDisk_PhysicalDisk` have the same names everywhere. Tidewright's `art/production/tools/hwmon.ps1` does it.

**Rule:** before changing a workflow "for the hardware", run one real job with a sampler beside it, and write down
CPU, clock, Blender's memory, free memory, paging and disk. Fix what the numbers show.
**Where the expensive renders go:** the scripts fall back to the CPU, so the same job file runs on Jakub's main
laptop (GTX 1650, CUDA and OptiX in Cycles; 6 cores) for final bakes and big scenes, with no game open
([jakubs-laptop](jakubs-laptop.md)).
