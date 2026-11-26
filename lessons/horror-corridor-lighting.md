# Horror corridors: white walls blow out under Future lighting

**What happened:** Odyssey 9's ship deck (2026-11-26) had white wall panels (226, 228, 224), a ceiling light every
16 studs (PointLight brightness 1.1, range 22) and default exposure. The first playtest picture was bright and
washed out, like a hospital, not a horror ship.

**Fix (it read as scary right away):** off-white walls (178, 182, 182), a cold blue light (150, 190, 255), brightness
0.55 and range 17, a light only every 27 studs so there are dark gaps between pools of light, `Lighting.Brightness = 0`,
`ClockTime = 0`, `Ambient` about (22, 25, 32) and `ExposureCompensation = -0.4`. The player's flashlight (a SpotLight
in the head, brightness 2.2, range 42) is then worth turning on. While the monster hunts, clients tween every
`DeckLight` to emergency red (255, 60, 45) and back to blue over 2 s.

**Rule:** for a dark interior, start from these numbers, not from white parts and default lights, and look at one
picture from player height before building more.
