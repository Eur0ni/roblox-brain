# Render memory follows the pixels, not the scene

**What happened (Tidewright island kit, 5-6 Dec 2026, an 8 GB laptop):** a batch of ten full-quality Cycles renders
(1600 x 900, 24 samples, OpenImageDenoise) was stopped by Claude Code for low memory after six. The render ledger
showed why: every full render peaked at the same **1,458 MB**, whatever the scene (four small islands, about 35k
triangles); the same shots at half size and 8 samples peaked at **about 600 MB**. The pixel buffers and the denoiser
take the memory, not the geometry. With 2.2 GB free at the start, free memory fell to 600-900 MB during each render;
the seventh met a busier machine.

**Rule:**
- Read the ledger's peak per job (`review/render-ledger.csv` from `blendrun.ps1`) before planning a batch: the peak is
  nearly constant for one resolution, so it predicts the next render.
- Iterate on half-size previews (about 600 MB, 30 s); render full size only for the review set.
- Start a full render only when free memory is the peak plus a margin (we used 2.4 GB free and 3.5 GB commit free for
  a 1.46 GB peak), one at a time, with the watchdog (`-StopFreeMB 600`).
- Run long renders in the foreground, job by job: Claude Code may stop a background shell when memory runs short
  while the session is idle, and then it must not be restarted without the person's say.
- Do not lower the resolution or denoiser settings of a set that is half done: the review compares the pictures.
- **The stop takes every background job with it**, local servers too (Tidewright Q28, 7-8 Dec: twice, with Studio, a
  browser and Steam open beside Blender). Ask the person before closing their apps; once they said "close whatever you
  need", closing Studio, the browser and the launcher before the Blender chain let it finish, and Studio was rebuilt
  afterwards from files ([[check-a-saved-place-against-the-commit]]).
