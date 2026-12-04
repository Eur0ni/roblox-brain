# Background Blender renders: Cycles on the real GPU, and no black metal

**What happened:** Odyssey 9, 3-4 Dec 2026. Prototype renders from `blender --background` took about 10 minutes a
frame and came out grainy and dark. On a laptop with two GPUs, background EEVEE runs on the weak integrated one (AMD
iGPU), not the NVIDIA card. Separately, the first vent renders were pure black: the panels were fully metallic and the
world was black, so a metal surface had nothing to reflect.

**Fix:**
- Render with Cycles and pick the NVIDIA device by hand: OptiX first, then CUDA. About 1 minute a frame on a GTX 1650,
  denoised, 24-32 samples. The helper (paste into each script and call it before rendering):
  ```python
  def fast_render(scene, samples=32):
      scene.render.engine = "CYCLES"; scene.cycles.samples = samples; scene.cycles.use_denoising = True
      prefs = bpy.context.preferences.addons["cycles"].preferences
      for kind in ("OPTIX", "CUDA"):
          try: prefs.compute_device_type = kind
          except TypeError: continue
          prefs.get_devices()
          if any(d.type == kind for d in prefs.devices):
              for d in prefs.devices: d.use = d.type == kind
              scene.cycles.device = "GPU"; print("[render] Cycles on", kind, flush=True); return
      print("[render] Cycles on the CPU", flush=True)
  ```
  Watch the log for the "[render] Cycles on OPTIX" line; "on the CPU" means the GPU setup failed.
- Dark rooms: give the world a soft colour (a stand-in for Roblox's Ambient, e.g. 0.03, 0.028, 0.027) and keep
  painted or galvanised steel at metalness 0.55-0.6, not 1.0. Put each lamp's light just under its cage, not inside it,
  or the room renders flat.

**Rule:** for scripted previews, call `fast_render()` and check the device line. When a render is all black, look for
fully metallic surfaces against a black world (and for a world volume: [eevee-world-volume-goes-black](eevee-world-volume-goes-black.md)).
