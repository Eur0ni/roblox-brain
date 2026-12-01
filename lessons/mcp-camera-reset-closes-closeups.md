# The MCP puts the camera type back after a call that changed it, and a close-up closes

**What happened:** testing Odyssey 9's panel repair on the Galaxy A06 in Studio's device simulator (2026-12-01), the
close-up (Scriptable camera) closed every time the `execute_luau` call that opened it ended. A log of the client
showed it: the call ends, 0.08 s later `CameraType` is `Custom` again, then the close-up (which leaves cleanly when it
loses the camera) sends "end". The Output says why: *"The execute_luau changed camera type. Resetting from
Enum.CameraType.Scriptable back to Enum.CameraType.Custom"* (Studio's Assistant). It only resets what the call itself
changed: on the PC view the same close-up stayed open across many calls, because it had been opened with a real E
press (`user_keyboard_input`), not from inside a call. Not a game bug: nothing resets the camera for a player.

**Rules:**
- Open anything that takes the camera (a close-up, a cutscene) with real input (`user_keyboard_input`,
  `user_mouse_input`), not from inside `execute_luau`; then later calls may read and drive it freely.
- Holding the camera for a picture from a call (`BindToRenderStep` + Scriptable) is reset the same way when the call
  ends; take the picture straight after, or re-bind each time.
- If it must be opened from a call (on a phone layout there is no E key to press): do everything inside one call
  (`prompt:InputHoldBegin()` / `InputHoldEnd()` works from the client, then `task.wait(9)`), and take the picture
  with a background desktop screenshot started first (`Start-Sleep 7; screen.ps1 shot <file> 1` with
  `run_in_background`), then crop the phone frame. Tool calls in one message run one after another, so it has to be
  the background one.
- Measure touch targets in code instead of by eye (project each grab box into the phone's viewport size with the
  close-up's camera and field of view).
Related: [device-simulator-device-first](device-simulator-device-first.md),
[phone-hud-in-the-device-simulator](phone-hud-in-the-device-simulator.md),
[first-person-story-camera-checks](first-person-story-camera-checks.md).
