# Device simulator: the MCP hands the camera back after every call, and a close-up closes

**What happened:** testing Odyssey 9's panel repair on the Galaxy A06 in Studio's device simulator (2026-12-01), the
close-up (Scriptable camera) closed every time an `execute_luau` call ended, and also when `screen_capture` ran. A log
of the client showed it: the call ends, 0.08 s later `CameraType` is `Custom` again, then the close-up (which leaves
cleanly when it loses the camera) sends "end". Inside one call the close-up stayed open for 5+ seconds. On the PC
view in the same session it didn't happen. Not a game bug: nothing resets the camera for a player.

**How to get phone pictures of a close-up anyway:**
1. Start a desktop screenshot in the background first, with a delay: `Start-Sleep 7; screen.ps1 shot <file> 1`
   (`run_in_background`), then crop the phone's frame out of it with ffmpeg.
2. In one `execute_luau` call: open the close-up (`prompt:InputHoldBegin()` / `InputHoldEnd()` works from the
   client), trigger what you want on screen (a subtitle), then `task.wait(9)` so the call is still running when the
   picture is taken.
3. Tool calls in one message run one after another, so a second foreground call can't take the picture mid-call:
   it has to be the background one.

**Rule:** in the device simulator, check a camera-owning UI's state inside the same call that opened it, and take its
pictures with a background desktop shot. Measure touch targets in code instead (project each grab box into the
phone's viewport size with the close-up's camera and field of view).
Related: [device-simulator-device-first](device-simulator-device-first.md),
[phone-hud-in-the-device-simulator](phone-hud-in-the-device-simulator.md),
[first-person-story-camera-checks](first-person-story-camera-checks.md).
