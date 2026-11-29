# First person: the body faces from the camera toward Camera.Focus

**What happened:** Odyssey 9, 2026-11-29. A custom first-person eye point (set after Roblox's camera each frame, a
little ahead of the head so walls don't clip) made the character walk backwards: the body faced the opposite way to the
view, and stayed that way. `Humanoid.CameraOffset` didn't fix it: it is in the body's own frame, so once the body was
turned round the offset pointed the wrong way and kept it there. Setting the offset every frame made it flip-flop.

**Why:** with `RotationType = CameraRelative` (and in first-person lock) the engine turns the body to face from the
camera's position toward `Camera.Focus`. Left alone, Focus is the head. Roblox's own first-person camera sits half a
stud BEHIND the head, so that direction is forwards; move the camera in front of the head and it is backwards.

**Fix:** after placing the camera each frame, write the focus yourself, a couple of studs ahead on the ground plane:
`camera.Focus = CFrame.new(eye + flatLook * 2)`. The body then follows the view at once, from any starting direction
(checked right after teleports and cutscenes). Leave `CameraOffset` at zero.

**How to test by tool:** the engine keeps a look direction you write into `camera.CFrame` (in first-person lock), so a
script can "turn the head"; compare `flatLook:Dot(root.CFrame.LookVector)` (1 = good, -1 = backwards).
