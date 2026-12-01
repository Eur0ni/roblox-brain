# A camera hold set through the Studio connection vanished on the next call

**What happened:** Odyssey 9, 2026-12-01. A `BindToRenderStep` that held the camera (and a PreSimulation hold of a
head turn) was set in one execute_luau call; the next call ran and the hold was gone, so screenshots showed the wrong
view. Roughly a third of a round's own working time went to such retries.

**Fix:** a real LocalScript in the test place (`CrewShotCam`) reads Workspace attributes (CamAt, CamLook, CamFov) and
model attributes (NeckYaw, NeckPitch) every frame; one server call (`CrewTest.shot(name, preset)`) places the
model, the stand-in player and the camera, then one screenshot.

**Rule:** anything that must last past one Studio-connection call lives in a script in the place, driven by
attributes. Do the setup and the screenshot back to back, with no other execute_luau in between.
