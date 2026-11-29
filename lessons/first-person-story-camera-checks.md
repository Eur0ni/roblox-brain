# First person: what a story game's camera must also handle

Odyssey 9 acceptance pass, 2026-11-30. Each one came up in a playtest:
- **A close-up must end when anyone hands the camera back.** A story script set `CameraType = Custom` while a
  close-up ran. The close-up kept going, half-open, with the player locked in place. Rule: each frame, if the camera
  isn't `Scriptable` any more, end the close-up as "interrupted" and go back to the normal view.
- **Seats:** the view keeps its old direction when you sit (you sit staring at a wall). Glide it to the seat's forward
  when `Humanoid.SeatPart` changes. A seat that turns (a centrifuge) should turn the view with it: add the seat's yaw
  change each frame (wrap it to -pi..pi).
- **Server aim assist that turns the body is lost in first person** (the view leads the body). If the server says "hit",
  glide the view to the target instead (0.25 s, only when more than 20° off).
- **ProximityPrompts only show when their part is on screen.** A test that teleports the player beside a prompt must
  also aim the camera at it before pressing E.
- **Studio streaming:** a client-side test only sees streamed parts; check what's there before counting.
