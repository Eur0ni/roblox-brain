# Blender renders on an 8 GB laptop (and other apps open)

**What happened (Tidewright, Dec 2026):** a batch of Cycles renders of small props on the full textured ship was
killed by Claude Code when the laptop ran short of memory while the session was idle. About 1.4 GB was really free
(browsers, Discord, other Claude sessions), and every job loaded the whole ship with all its textures and cosmetics.

**What works:**
- **One Blender at a time, through a runner** that checks free memory before each job, watches the process every
  2 s, stops only *that* Blender before Windows gets critical, keeps a ledger (status, seconds, peak MB) and skips
  outputs that already exist and open as images. One job per shot: short jobs save their result at once and a stop
  costs one picture, not the batch. Run them in the foreground in batches under 10 minutes; an idle session with a
  background render is what gets reaped. (Tidewright `art/production/tools/blendrun.ps1`.)
- **Light review scenes.** Cut the big model down once (bisect away everything outside the view, drop LOD and
  cosmetic collections, purge, relink textures) and save it: a stern close-up went from the whole ship to 14k
  triangles and 630 MB peak. Keep one full-model view for proportions.
- **Cap image textures in Cycles previews:** `scene.cycles.texture_limit_render = "512"`. Don't call
  `image.reload()` on images whose paths are already right: it forces them all to load.
- **Validate textures before a batch:** one cheap frame (8 samples, 40% size) and look at it for magenta.
- **Geometry reviews in Workbench** (seconds, under 500 MB); Cycles only for material pictures, about 28 samples
  with denoising, 4 bounces. Glass plus crevice/edge-wear shaders (AO, Bevel) multiply cost in close-ups: lower the
  bounces and the AO/Bevel samples. EEVEE ran on an Intel HD 520 via OpenGL, but shader compiles made it no faster.
- Many detailed procedural materials in one scene can double Cycles memory: split swatch boards.

**Two traps found on the way:**
- `image.pixels` runs **bottom row first** (like UV V). Reading it top-down flips anything you detect in a picture.
- An exact boolean cut leaves the new edges round an opening **unmarked**: smooth shading then blends across the
  90-degree reveals and walls show light/dark smears. Re-run `mesh.set_sharp_from_angle()` after every cut.
