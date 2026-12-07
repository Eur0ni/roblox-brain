# Park pooled skinned rigs under the map; don't take them out of the world

**What happened:** Tidewright Q28, 7 Dec 2026. The ambient wildlife reused rigs from a pool, but showed and hid them
with `model.Parent = folder / nil`. Per-part timers (`os.clock` laps round each system in the RenderStepped update,
reported as the slowest part of each frame) showed every spike came from those parent changes: about **2.5 ms per
skinned body** (Roblox's own work, inside the script's time): 5.3 ms when a dolphin pod came back into view, 4.9 ms
when one ended, 7-12 ms when a gull colony appeared, once 88 ms. Decorating a fresh island copy all at once
(particle emitters, a boat clone) cost 32 ms during fast camera moves.

**Fix:**
- Rigs enter the world **once**, while the match loads (prewarm: clone, rig, `PivotTo(PARK)`, parent). A rig not in use
  is moved to `CFrame.new(0, -2000, 0)` and stays parented; "show" moves it back. Make enough ahead (the biggest group).
- Anything else created for a newly visible thing goes into a **work queue** drained with a time budget per frame
  (0.8 ms), not all in the frame it appears.
- Keep the per-part lap timers in the dev stats: they turned "5-13 ms spikes somewhere" into a named list in one run.

After: the slowest ambient frame over pods, six islands and a whale visit was 3.3 ms (was 5-88 ms).

Related: [[pooled-emitter-moves-its-part]], [[preload-can-return-before-shared-meshes]].
