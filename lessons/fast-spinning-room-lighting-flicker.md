# A room that spins fast flickers from Roblox's lighting: use "ride lighting"

**What happened:** on 2026-12-06 (Odyssey 9) the centrifuge pod (a small room on an arm, 1.25 turns a second, turned
on the client) "glitched" during the ride: the ceiling flipped grey/white, a white patch jumped across the door, a
dark smudge jumped round a corner. We fixed a guide column standing in the pod and a z-fight in the pod mesh, and a
spin test showed fewer jumps, so it was called solved. The owner still saw it in the review video and reopened it.
Recorded in a REAL ride and measured frame by frame, the cause was the lighting, not the geometry:
1. **The sun.** Sunlight through the window and door glass lands on a different wall every frame when the room turns
   15-25 degrees between frames. With only the sun's Brightness at 0, the ceiling's jumps went 60 -> 0.
   (Turning sun *shadows* off doesn't show this: the sun still lights whatever face turns toward it.)
2. **The lighting grid.** Roblox shades outdoor/sky light in world-space cells that update over several frames. Walls
   moving ~120 studs a second leave a dark smear trailing behind them (sharp and clean at rest). Moving
   `OutdoorAmbient` into `Ambient` and `EnvironmentDiffuseScale` to 0 took the corner from 33 jumps to 0.

**Fix ("ride lighting", on the rider's client only, scaled by spin speed):** fade `Brightness` (the sun) to 0, lerp
`Ambient` toward the old `OutdoorAmbient` and `OutdoorAmbient` to black, fade `EnvironmentDiffuseScale` to 0, and fade
in a PointLight (no shadows) on the room's own ceiling lamp so it doesn't go dark. Full from ~60% of top speed, nothing
changes at rest. Save the values at the start and put them back at the end; if something else changed a value during
the ride, leave it. Result: 0 jumps on every surface during the spin.

**How to measure it (not by eye):**
- Ride the real thing: the game's own prompt/DevTools path and camera. Don't change the client camera first (a leftover
  `BindToRenderStep` camera hold or a `CameraType` reset broke first person twice): restart Play instead.
- `video_capture` the ride, then per zone (crop a plain wall, never a window: the outside moves for real)
  `ffmpeg -i ride.mp4 -vf "crop=W:H:X:Y,tblend=all_mode=difference,signalstats,metadata=print:key=lavfi.signalstats.YAVG:file=-" -f null -`
  and count frames whose mean change is over ~12. Same zones, same seconds, before and after.
- Find the cause by switching one thing off at a time in the same real ride (sun, outdoor light, env light).

**Rules:** a spin test is not the real ride. If the problem still shows in the review material, it is not fixed;
"fewer jumps" is not "gone". Phones and low graphics levels light differently: check them separately.
