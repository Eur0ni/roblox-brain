# A contact sheet of a code-driven avatar move: clone the character, one copy per frame

**What happened:** Airplanes (2026-11-17). A throw driven by code can't be scrubbed like a timeline, and one screenshot
per frame is slow and costly. `screen_capture`'s camera position is ignored in a playtest, and the game's own camera
scripts snapped a Scriptable camera back to the player.

**Fix:** in the playtest, on the Client through the MCP:
1. Make the avatar plain first (Server: `Humanoid:ApplyDescriptionReset(HumanoidDescription.new())` with flat colours)
   so nobody's real avatar is in the pictures, then re-attach the held item.
2. `character.Archivable = true` (and on its descendants), clone it once per frame, delete scripts in the clone,
   anchor its HumanoidRootPart, line the copies up (a row across the screen for a view from behind, a row along the
   facing for a side view).
3. Pose each copy with one `PreSimulation` connection setting every joint's `Transform` from the module's pure
   `sample(phase, t)` function (require a `:Clone()` of the module).
4. Hold the camera with `CameraType.Fixed` and set its CFrame in `RenderStepped` every frame; then `screen_capture`.
5. Measure too: each copy's hand, head and feet in HumanoidRootPart space tell you more than the picture (hand height
   at the release, feet sinking under the ground).
Then check the real thing: hold the real button with `user_mouse_input` and record the hand every Heartbeat.

**Rule:** for a code-driven pose, one picture of all key frames side by side plus the measured numbers, from the
game's own camera angle first.
