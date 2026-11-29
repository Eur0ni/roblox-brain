# Documenting a map so an AI artist can redesign it (without moving the gameplay)

**What happened:** on 2026-11-28 (Odyssey 9) Jakub wanted ChatGPT to redesign every room to match a new HUD concept,
without breaking the gameplay geometry. The job was an inventory of every area, plus pictures and one brief per room.
Result: `Odyssey9/art/briefs/environments/` (README with 16 briefs, plans, 41 shots, one sheet per brief), done in one
pass and about 45 tool calls in Studio.

**What worked:**
- **Read the builders first, then measure in Studio.** The builder scripts give names and intent; one `execute_luau`
  in Edit mode that walks each map model and returns every colliding part's world box (`[name, x1, z1, x2, z2, y1, y2]`,
  rounded to 0.5, rotation-safe through `CFrame.RightVector/UpVector/LookVector` times half sizes) gives the exact
  footprints (about 18 KB of JSON for five maps). Prompts and props built at runtime are not in the place: get their
  spots from the config (`Config/Chapter1` had every one).
- **Shoot in a playtest, not in Edit.** Runtime lighting (Earth daylight versus ship darkness), crew NPCs and runtime
  props only exist in Play. Use the story's dev jump (`DevTools part X`) per area, so each area is in its real state.
- **One camera rig for the whole pass:** a Client `BindToRenderStep` at `RenderPriority.Last + 10` reads a CFrame and a
  FOV from Workspace attributes and also disables every PlayerGui ScreenGui each frame (the game turns them back on).
  Then every shot is "set attribute, wait 0.5 s, `screen_capture`": two calls. Move the character into the room with a
  Server `PivotTo` so there's a 5-stud person for scale.
- **Per room: entrance view, opposite-corner view, one close-up.** Plus one **top-down cutaway** per map: hide ceilings
  and anything above Y 10.5 with `LocalTransparencyModifier = 1` (Client side, playtest only, nothing saved), disable the
  SurfaceGuis (signs still draw when their part is hidden), raise `Lighting.Ambient` for that one shot, and look straight
  down with `CFrame.lookAt(eye, target, Vector3.new(0, 0, -1))`: then +X is right and **+Z is down** on screen.
- **Draw the plans in the same orientation** (+X right, +Z down) with Node + sharp (SVG), from the exported boxes: walls,
  furniture, door colours by kind, numbered markers in category colours with a legend, a 10-stud scale bar. Plans that
  match the photos stop the artist from mirroring rooms.
- **Label every brightened or cutaway shot as such** in its file name (`_brightened`, `_cutaway`); keep one "as in game"
  dark shot too, or the artist designs for light the player never sees.
- **One sheet per brief** (plan + photos, file names printed on them) and briefs that repeat a short style line, so each
  works alone; send the art direction first in one chat. A private Artifact page with a Copy button per brief made it
  easy to feed ChatGPT from a phone.

- **Editor shots instead of a playtest** (the user is gaming or Play is busy): point the Edit camera (CameraType Scriptable, CFrame + Focus), set the game's own lighting by hand for that area (daylight values, a dark-zone light plus a stand-in SpotLight for the flashlight), put everything back and save. **Turn the Select tool's Snap off first** (open_plugin BuilderTools TogglePivotSnap): it draws white tick-marked snap lines on whatever surface sits under the mouse pointer, at the same screen spot in every shot. Turn it back on after. Same-angle comparison sheets (concept above, Roblox below) are what ChatGPT reviews best.

**What the pass also caught:** a real bug (walkway lamp posts standing inside a dark training hall), an unlit planet that
showed black through the "big window", a green airlock light flooding a whole room, Neon light panels staying white in
a power cut. Shooting every room from two sides finds what a play-through misses.

**Watch out:** don't promise another session a Studio window "after my pass" if your permission settings may refuse
closing it (Odyssey 9: the close was denied, so the user had to close it by hand). Say "it will be free; you or Jakub
close it".

Related: [watching-effects-in-a-playtest](watching-effects-in-a-playtest.md), [ui-pictures-from-screenshots](ui-pictures-from-screenshots.md).
