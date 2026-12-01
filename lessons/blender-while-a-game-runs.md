# Blender work while the person plays a game: CPU renders and a memory watchdog

**What happened:** Odyssey 9, 2026-12-01. Jakub played Kingdom Come while ANVIL's game mesh was built. Blender's
Workbench previews (GPU) crawled from about 1 second to 4 minutes a picture, and free RAM was 0.2-1.2 GB with Studio
open as well; earlier the laptop had crashed when memory ran out.

**Fix:**
- Previews and bakes with **Cycles on the CPU** (`-t 3`, 8 samples plus the denoiser for clay previews): steady while
  the game holds the graphics card. A transparent-film PNG gives the picture and the outline mask in one render.
- Every heavy run through `tools/blender-guard/run_guarded.ps1`: BelowNormal priority, and it stops Blender if free
  **commit** memory (not just free RAM) drops under the limit. The ANVIL builds peaked at about 0.5-0.9 GB.
- `print(..., flush=True)` in the script, or a redirected log shows nothing until the end.

**Rule:** while a game runs: CPU rendering, a few threads, the memory watchdog, and check free commit memory first.
Related: `blender5-compositor-and-resets`, `compare-renders-in-one-sheet`.
