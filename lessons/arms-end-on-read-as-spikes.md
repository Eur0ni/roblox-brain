# Curling arms pointed at the camera read as spikes: lay the body across the view

**What happened:** Tidewright, 2026-12-17 (Q29). The Kraken's arms were posed as arches (up, over, tip curling back
into the water). In the game they read as straight spikes: the body faced the bay's middle, which is where the
strategy camera looks from, so every arch was seen end-on, flattening it into a stick. Also only the main arm ever
broke the surface: the other arms' rest angles differed by up to 50 degrees, so the same pose numbers left some arms
under water.

**Fix:**
- Turn the body so it lies along the coast (perpendicular to the camera's usual line of sight): the arches are seen
  from the side, where their curve reads.
- Give poses relative to each arm's own rest elevation (measure it from the rig: joint 1's angle above level), so one
  "HIGH" pose makes the same shape on every arm.
- Check the rig's sign conventions before posing: here the body's forward is -Z, positive yaw turns left and positive
  pitch is nose up; one wrong sign turns an arch into a hook pointing at the camera.

**Check:** look at stills from the camera's real direction, not a side render in Blender. An arm that reads as an arch
in profile and a stick from the camera needs the body turned, not a bigger curl.
