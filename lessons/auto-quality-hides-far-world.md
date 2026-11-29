# A far camera can show a black world in a busy Studio: automatic graphics quality

**What happened:** Tidewright, 2026-11-28. In Play, the strategy camera (600 studs from the bay) showed an almost black
screen with only the always-on-top island names, with the old grey blocks and with the new models alike. Lighting,
parts, meshes and transparency were all fine (checked from the Client side), and the same scene looked right in Edit
mode. Studio's graphics quality is "Automatic" and scripts can't change it ("lacking capability RobloxScript"); on a
busy laptop with a big Play window it drops, and the shortened draw distance leaves a far bay undrawn. In the Device
Simulator (iPhone 16 Pro, and "Average Windows" 1366 x 768) the same match rendered the whole bay.

**What to do:** judge the look in the Device Simulator (set the device in Edit mode before Play, see
`device-simulator-device-first`), or in Edit mode with a camera copied from the game camera. Don't "fix" lighting for
a black big-window view.

**The real risk:** a weak phone on low graphics may draw the same short distance. A game whose camera sits hundreds of
studs from what it shows must be checked on a published test place on a real low-end phone at low graphics before
launch (and, if needed, bring the camera closer or make far things bigger and brighter).

**Rule:** before believing a black or empty far view, try the Device Simulator at a smaller size; then test the
distance on a real phone. Related: `judge-art-from-the-game-camera`, `studio-fps-capped-in-background`.
