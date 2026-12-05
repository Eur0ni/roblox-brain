# Data appended from another laptop's .blend keeps that laptop's texture paths

**What happened:** Tidewright board v3 (2026-12-04). The ships, appended from the shared ship .blend, rendered bright
pink in Cycles (pink = a missing image). One texture path in the ship file still pointed at a folder on the main
laptop (another user name), so it was found on the main laptop and nowhere else. The same render also used 1.9 GB at
1400 x 1400 (Cycles on the CPU with the OpenImageDenoise denoiser; 0.6 GB at 40% size), with 420 MB left on an 8 GB
laptop.

**How:**
- After `bpy.data.libraries.load(...)`, check every image: if `bpy.path.abspath(im.filepath)` does not exist, search
  the library's folder for a file of the same name, set the path and `im.reload()`; print what was fixed or missing
  (Tidewright `art/production/islands/build_board_v3.py`).
- Look at a small preview before the full renders: a pink object means a missing image.
- On a laptop with 8 GB, review renders at 1280 x 720: Cycles memory here grew about 1 GB per megapixel. If a job
  gets near the memory guard, stop the batch yourself and render the rest smaller, instead of letting the guard kill
  it.

**Rule:** repair foreign image paths right after appending, and look for pink in the first preview.

**Also (Tidewright, 2026-12-05):** a cut-down scene was saved into another folder with `//textures/...` relative
image paths. Every render from the new file printed "Failed to load 40 image files" and showed pink. After relinking,
store each image path as absolute (`os.path.normpath(bpy.path.abspath(img.filepath))`) before saving a scene
somewhere else.
