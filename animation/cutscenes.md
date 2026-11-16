# Cutscenes

A cutscene is a camera that moves by itself, usually with things moving in front of it. Roblox has no cutscene
tool of its own (checked 2026-11-16: only community plugins), and no way to import a camera move. We make the scene in
Blender and play it with our own small player.

## Think first: does the game need it?
- Roblox ranks games by how many new players leave in the first 1 to 3 minutes ([platform](../platform/)). A cutscene
  before the first throw is time the player isn't playing. **Never open the game with one.**
- Good places: a boss arriving, a new world opening, a very rare reward. Moments the player earned.
- **Under 8 to 10 seconds, always skippable**, and nothing the player needs is said only there.
- Shown once per player per moment, not every time (a new world's tour: the first arrival only, a saved flag).

## The simple kind: a few tweens
For "look at the boss, then come back", don't open Blender:
```lua
camera.CameraType = Enum.CameraType.Scriptable
TweenService:Create(camera, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = lookAt }):Play()
-- later: camera.CameraType = Enum.CameraType.Custom
```
Airplanes' film tool (`src/client/Film`) has ready shots: orbit, move, chase, still.

## The full kind: Blender to the game
1. **Block the scene in Blender.** Add an **Empty named Origin** where a known part of the map is (a spawn, the middle
   of an arena), its front at -Y. Everything is saved relative to it, so the same cutscene plays at any arena.
   Put simple boxes where the big things in the map are, at the right size, so the camera has something to frame.
2. **Animate** the camera (location, rotation, lens) and the props. Several cameras with cuts: bind each to a timeline
   marker (Marker, Bind Camera to Markers). Other markers become events: `Boom`, `Sound:roar`.
3. **Look at it:** `animkit.contact_sheet` through the camera.
4. **Export:** `animkit.export_tracks("src/shared/Cutscenes/BossIntro.luau", {"Camera": animkit.SCENE_CAMERA,
   "Gate": gate, "Claw": (rig, "Claw")}, origin=origin_empty, step=2, scale=...)`.
   The file is a Luau table: Rojo syncs it like any module.
5. **Play it** on each client with [modules/Cutscene](../modules/Cutscene/):
   ```lua
   local handle = Cutscene.play(require(Shared.Cutscenes.BossIntro), {
       origin = arena.Center.CFrame,
       targets = { Gate = arena.Gate, Claw = boss.Claw },
       onEvent = function(name, value) ... end, -- sounds, flashes, shakes
       onDone = function(skipped) ... end, -- bring the HUD back
   })
   skipButton.Activated:Once(function() handle:stop(true) end) -- jump to the end
   ```

What the player takes care of: the camera is taken (Scriptable) and given back, it runs on the clock (so it keeps
time with sounds and AnimationTracks started with it), it doesn't blend across a cut, and a skip leaves the world as
if the whole cutscene had played.

## Things in the scene
- **Props and pieces** (a gate, a claw, a plane): a track each. A prop keeps the place and facing it has in the map;
  only the motion comes from Blender. So the prop must stand where frame 1 has it.
- **Characters with bones** (an avatar, a skinned boss): an Animation asset, started the moment the cutscene starts.
  Both run on the clock, so they stay together. For exact moments use an event marker in each.
- **Many rigs acting together:** animate them in one Blender file around the same Origin, export one animation per
  rig, and in the game stand each rig at its place from the Origin before playing.
- **The player's own character** in the scene: stand it on a mark first (`PivotTo`), stop its walking
  (`Humanoid.WalkSpeed = 0`, or anchor the root), give it back after.

## Around the cutscene (the part people forget)
- **Hide the HUD** and bring it back in `onDone`, however it ends.
- **Stop the player's input** for the length of it, and give it back however it ends.
- **A Skip button**, big, bottom right, from the first frame. Skipping must leave everything where the full cutscene
  would: `handle:stop(true)` does that for the tracks; do the same for what your events set off.
- **Black bars** top and bottom say "watch now" without words. Draw them in a full-screen layer
  (`edge-effects-need-a-full-screen-layer`).
- **Everyone, or just me?** A boss entrance is for everyone: the server sends one remote with the start time
  (`workspace:GetServerTimeNow()`), each client plays. A reward reveal is for one player: only that client plays.
- **Nobody at a disadvantage** (Jakub, 2026-11-16: "there is a big difference if someone sees a 6 second cutscene
  or not"). A cutscene at the start of something players compete or fight in plays BEFORE it officially starts:
  an "arrival" step where everyone is in place, nobody can act or be hurt and the clock has not started. Then it
  starts for everyone at the same moment. Skip only gives your own camera back early, never a head start.
- **Someone joins halfway:** skip it for them, or start it at the right time. Never leave them with a frozen camera.
- **The player dies or leaves mid-scene:** `onDone` still has to run. Stop the cutscene when the character is removed.
- **Sounds:** start them from events, not from `task.wait`, so they keep time when a frame is slow.
- **Phones:** no fast spins, nothing important near the edges, and try it on the smallest phone preview.
- With StreamingEnabled on, far parts may not be loaded where the camera flies. (Airplanes has it off.)

## What the first real one taught us
Airplanes, 2026-11-16: a 4-second entrance for the Clockwork Titan (`Airplanes/prototypes/titan-intro/`, a good
file to copy). Two shots: low at its feet rising and looking up, then a cut to a flight over the players' heads.

**Building it**
- **Write the scene in the game's own numbers.** The script holds every point in studs from the arena's middle,
  in Roblox's directions, and one helper turns a Roblox point into Blender's: `R(x, y, z) = (-x, z, y)`. The
  numbers come from the game's config (where the boss stands, where players stand), so there is nothing to measure.
- **The boxes only need the right size and place.** A rough picture from Blender is enough to check the framing;
  the real look comes from the game.
- **Delete Blender's start-up cube, light and camera**, or a cube sits in the middle of the arena.
- **`animkit.set_vertical_fov(camera, degrees)`**: gives the camera Roblox's kind of field of view (up and down) and
  makes it fit by height, so the picture is the same on a wide screen and a phone. Key it for a zoom.
- **`animkit.look_at(camera, empty)`**: move the camera and a point it looks at, never the rotation by hand. The
  horizon stays level by itself.
- **Low and close with a wide angle (80) makes a thing huge;** far with a narrow one (55 to 44) and something small
  in front (the players) shows how big the place is.
- **Start the action just before the cut** (the roar at 1.4 s, the cut at 1.6 s): the cut lands on movement.
- **End looking the way the player's own camera looks**, so giving the camera back isn't a jolt.
- **Use what the model can already do.** The boss had a roar move in code. The cutscene only needs an event
  ("Roar") at the right time; nothing new was animated.

**Testing it without touching the game's code**
- Paste the Cutscene module and the exported table into one MCP call on the **client**, keep them in `_G`, and call
  `play` from later calls. Nothing is added to `src/`, so a prototype can be tried before anyone says yes.
- The MCP can't call the game's own modules (it is a separate VM). To have the boss act in the test, line the
  cutscene up with something the game does by itself (the boss roared every 9 seconds), or use a DEV command.
- **Check the camera every frame** at the very end of the frame (`BindToRenderStep` at `Last`): how far it is from
  `Cutscene.sample` at that time. 0.00 studs means nothing else moves the camera after us.
- After it, check three things by number: `CameraType` is `Custom` again, the field of view is back, and the same
  count of HUD layers is on. Do it again after a skip.

**Pictures for the person**
- Hold one moment on screen: set the camera from `Cutscene.sample(data, "Camera", t)` every frame, hide the HUD,
  and put a small clock in a corner so the picture says which moment it is. Then `screen_capture`.
- A moment that needs the boss mid-move: one MCP call waits until 0.1 to 0.2 s before the moment, the capture is the
  very next call. It landed within 0.1 s.
- Put the pictures in one sheet: `tools/blender-anim/sheet.py`.

**Making it richer** (version 2, after "a very very simple cutscene but a good start")
- **Give it a small story:** asleep, it wakes, it roars. Three beats read better than one, and each beat gets its
  own shot: a slow creep, a close-up of the change, the big action from below, then the wide shot.
- **Look for states the game already has.** The boss had a "wound down" state (slumped, dim, still) and a
  wind-up move. Played in the other order they are "asleep" and "waking". Nothing new was animated.
- **Measure the real model before placing a close shot.** The first try used guessed box sizes and two shots sat
  inside the boss's chest. In a playtest read the model's bounding box and its attachments (the core, the head,
  the mouth) from the arena's middle, and build the stand-in boxes from those numbers.
- **Black bars** (11.5% of the height, top and bottom, sliding in over 0.35 s) say "watch". They also crop the
  picture: frame every shot for the space between them.
- **The name card:** the boss's name in the game's font, fading in with a small settle and a line growing under
  it, 1.5 s after the wide shot starts, on screen for 2 seconds. No stamp or slam.
- **A shake** on the big moment: the module's `cameraOffset` and a "Shake:1" marker (the module's README has the
  code). 3 degrees at most, fading over 2 seconds.
- **Take the name and the bars away before the end** (an "Out" marker 0.45 s before it), or they sit on top of
  the HUD for a moment when it comes back.
- **Markers carry a value:** "Shake:0.35", "Sound:roar". One handler per name in the game.
- Time numbers in the script, not frames: `F(seconds)` gives the frame. Keep every cut on an odd frame when the
  export uses `step=2`, so a cut is always a sample.

**A video for the person** (Jakub, 2026-11-16: pictures were not enough, "show me like a video")
- A cutscene is motion: send a video, not only pictures. Record the Studio window while it plays in a playtest:
  1. Studio in front (`tools/desk-click/screen.ps1 front <title>`); a desktop picture shows where the game's
     picture is on the screen.
  2. Start the recorder in the background, for longer than needed:
     `ffmpeg -f gdigrab -framerate 30 -draw_mouse 0 -offset_x X -offset_y Y -video_size WxH -i desktop -t 24 -c:v libx264 -preset ultrafast -crf 16 raw.mkv`
  3. Play the cutscene, with a few seconds of the normal view before and after.
  4. Find the cuts: `ffmpeg -i raw.mkv -vf "select='gt(scene,0.25)',showinfo" -f null -` prints their times (the
     start of the cutscene, each cut, the return). They also prove the timing: ours were 1.63 s and 4.03 s apart.
  5. Cut 1.5 s before to 1.8 s after, crop the window's border off, scale to 1280 wide, H.264 MP4. 7 seconds
     came to 2.9 MB.
- No sound is recorded this way: say so, or put it on afterwards ("A video with sound" below).
- Roblox's own round button in the top left corner stays on screen; `SetCoreGuiEnabled(All, false)` doesn't hide it.
- Sending a big picture to be shown inline did not reach him; an attachment (a JPG, an MP4) did.

**Sound, and a notch better** (version 3, after "we could make it a notch better tho do some sounds, too")
- **Open on a landmark of the place, then tilt down onto the subject.** The arena had a huge glowing clock tower
  behind the boss: the shot starts on the clock face with the boss a dark shape under it, and the look-at point
  travels from the clock to the boss while the camera creeps in. Find the landmark in Edit mode
  (`GetBoundingBox` of the scenery models, from the place's middle) and add it to the Blender stand-ins.
- **Sounds are markers too:** "Sound:Bell", "Sound:Tick". The game has one table: name -> sound, pitch, volume.
  Timing is then set in the Blender script next to the shots, and a re-export keeps picture and sound together.
- **Silence is a sound.** Ticks that come later and later (0.9, 1.35, 1.95 s) and then nothing for 0.6 s make the
  wake-up land harder than any loud sound before it.
- **Layer the big moment:** the model's own sound (a steam whistle) + a low growl (an animal roar at half speed)
  + a deep boom, with the shake and a burst of the game's own particles on the same marker.
- **Look at a sound file before timing it** (`ffmpeg -i x.ogg -filter_complex showwavespic -frames:v 1 x.png`).
  A "wood knock" had half a second of nothing before the knock; a "bell" was 13 tolls in 18 seconds. Start a
  sound where its hit is (`Sound.TimePosition`) and fade a long tail (tween `Volume`).
- Use sounds the game already has first (its `Sounds` list), pitched down or up: seven of the eight were. Say
  which id is new.
- **Claude cannot hear.** It can check that every sound loaded (`IsLoaded`, `TimeLength`), that each started on
  time, and how loud the mix is (`ffmpeg -af volumedetect`). Whether it sounds good is the person's call: say so.
- **Keep the test code as a file in the prototype folder** (`TestHarness.luau`), not only in an MCP call: it was
  lost once and had to be dug out of the session log.

**A video with sound**
- Try to record the sound first: `ffmpeg -f dshow -i audio="Stereo Mix (Realtek(R) Audio)"` next to the screen
  recording. Check it with `volumedetect`: on Jakub's laptop it was silence (-90 dB), because the sound goes to
  another device. Don't change the person's sound device to fix that.
- Then put the sound on afterwards, from the same files:
  1. In the playtest read each sound's `TimeLength` to 3 decimals.
  2. `node tools/cutscene-video/find_cached_sounds.js <folder> Bell=18.002 Tick=2.549 ...` copies them out of
     Studio's download cache by that length. Sounds the team uploaded are in the game's repo (`art/sounds`).
  3. Mix them onto the video at the markers' times: for each one `asetrate=<rate x PlaybackSpeed>,aresample=48000`
     (Roblox's PlaybackSpeed changes pitch and length together, like this), `volume`, `adelay`, then `amix`
     with `normalize=0`. A script to copy: `Airplanes/prototypes/titan-intro/mix_preview.js`.
  4. Add the sounds the game plays by itself in that moment (read its code for their times), and say what is
     missing (the music was not in the cache as Ogg).
- Tell the person the sound was added afterwards and is not a recording.
- Studio's MCP code cannot fetch from the web or from this computer ("Assistant HTTP permissions are not
  configured"): big test data still has to be pasted. Paste the module and the data in one call, the test code
  in a second, and keep both in `_G`.

**A second and a third one** (Airplanes: the Fire Gorilla and the Storm Cloud, `prototypes/gorilla-intro/`,
`prototypes/storm-intro/`; about an hour each once the first existed)
- **One skeleton, a different story each:** a landmark of its own arena (a clock tower, a lava gorilla mountain,
  a storm temple), how it arrives (it wakes, it drops in, it sinks down), its own signature move (found in its
  moves file: a roar, a chest beat, a grumble), then the wide shot with its name in its own colour.
- **Look at the arena before writing the shots.** Hold a camera view on the client for 9 seconds and grab the
  screen (a 5-second hold was over before the grab had started). That is how the landmarks were found.
- **To bring a boss in, move the whole model on the client** (`PivotTo` every frame, from the `cameraOffset`
  callback since it runs each frame). A limb rig that works from the model's pivot follows by itself. Put it back
  in `onDone` and check by number that it is 0.00 studs from its place.
- **Hide it above the picture, not "behind" something.** Work out the top of the first shot's view at the boss's
  distance. The cloud "inside the storm front" 60 studs up was in the picture from frame 1 and stood in front of
  the lightning bolt; 100 was right.
- **A fall must be seen.** From 140 studs with a squared ease-in the gorilla was a blink. Start the fall just
  above the picture at that moment and ease less (`1 - s^1.5`): about 5 frames in view before it lands.
- **The first take always shows something** (a close-up too close, a thing in the way): make the sheet of 12
  frames from the recording before cutting any video.
- **Blender eases a move between two keys exactly like smoothstep** (`3s² - 2s³`). So the camera table can be
  built in Luau from the shot numbers (from, to, look-at from, look-at to) instead of pasting 7,000 characters:
  check three samples against the exported file (ours matched to 4 decimals). It also lets you change one shot in
  a running playtest; then put the same numbers in the Blender script and export again.
- **Arm the test before the fight starts:** a thread that waits for the boss to appear, then lines the cutscene
  up with the boss's own move. One server call then starts the fight and the recording catches it all.
- In an arena that flashes (far lightning), the scene-change finder reports many false cuts: pick the ones with
  the cutscene's own spacing.
- **An entrance shows off what that boss can do.** The Storm Cloud's first version had one bolt and the cloud
  sinking down. Jakub: "Storm intro is weak we could use his lightnings more and the black clouds more he is
  dry". Bringing the boss in is not enough: before writing shots, list what is special about it in the game (its
  attacks' effects, its weather, its glow) and build the entrance out of those. Version 2: its black storm front
  rolling in and lighting up from inside, six bolts, it comes down out of the dark, lightning charges it.
- **Copy the game's own effects into the test with their real numbers** (read the effect module: sizes, colours,
  timings). The MCP cannot call the game's modules, but a faithful copy shows the person the true look, and in
  the game the cutscene then calls the real ones. Count what the copy left behind in the world afterwards: 0.
- Three loud sounds on one moment ran the video's mix into the limiter (peak -0.3 dB): turn the whole mix down.
- **Say which sounds are the game's own** (a chest thump, a grumble). If the person dislikes one, the fix is in
  the game, not in the cutscene.

**A tour of a place, without Blender** (Airplanes' new-world tour, `prototypes/world-intro/`: the lane's stages,
the eggs, the targets, the Robux plane's stand, 9.9 s; World 2 and World 3 from the same code in about two hours)
- **When every shot is a straight move and the places are in the game's config, write a shot list, not a Blender
  file** (`modules/Cutscene/Shots.luau`): from, to, look-at from, look-at to, field of view, an ease. The table is
  built when it plays, from the world's own numbers, so the next world gets its tour by itself. Blender is for
  curved paths, props that act, and anything that needs a blockout to be judged.
- **One shot per thing, each with one word on screen and one small thing happening:** the stage's name as its gate
  goes by, bricks popping out of each egg, a plane hitting each target as the camera passes it. Time those with
  `Shots.passes` (the second the camera is level with a spot), not by hand.
- **Fire the game's own remote from the test's server call** to get the real effect instead of a copy:
  `Remotes.TargetHit:FireClient(player, player, index, 0, worldId)` made the real planes fly and the real targets
  react. Schedule it from the moment the server starts the scene, minus how long the game's effect takes to land.
- **Arm the test on the game's own remote:** the MCP's client code can listen to `Remotes.X.OnClientEvent` too
  (the remote is an Instance), so the scene starts exactly when the game says "arrived".
- **The MCP can `require` a module that is only data** (the game's config) and gets its own copy: the test then
  reads the same numbers the game uses. Modules that hold state still cannot be reached.
- **The player's camera keeps its old direction through a teleport.** The tour ended with a half turn back into
  it. Put the player's own camera where you want it (behind them) before the scene starts: set `camera.CFrame`,
  wait two frames, read it back. The last shot then always ends in the same view.
- **A thing that circles** (a statue flying round its stand): look at the middle of its circle and back off until
  the whole circle is in the picture. Looking at where it was when you measured framed empty sky.
- **A close shot of a row needs the tallest thing plus its label between the bars:** 27 studs from 20-stud targets
  cut their tops off; 32 studs and a look-at point 3 studs higher fitted.
- **Skip fires every event still to come, at once.** The first skip test played four sounds together. The
  module now tells `onEvent` (4th argument `skipped`): play nothing then.
- **Hide the mouse arrow** (`UserInputService.MouseIconEnabled = false`, and put it back): it is the game's own
  and showed in the recording.
- **Soft sounds: measure the video's mix part by part** (`ffmpeg -ss a -to b -af volumedetect`). A chime at the
  same volume number as the wind was 17 dB under it: some library files are simply quiet.
- **Several library sounds have almost the same length.** Take the cached file whose length rounds to the
  `TimeLength` you read (`find_cached_sounds.js` now says which).
- Ask the map for a few named things, never for every child of a map folder: one such call came back 600 lines.
- **A tour needs time on each thing.** Version 1 gave each stage 0.4 s and each egg 0.4 s; Jakub: "flight and eggs
  are too fast". 0.6 s and more per thing in version 2. When a tour shows many things, make it longer (15 s, shown
  once) before making it faster.
- **Music for "wow, a new place"** (Jakub asked for it): one piece as long as the cutscene carries it better than
  a sound per shot, so drop the chimes when music comes in. Roblox's free APM library has 15- and 30-second cuts
  that end cleanly ("(a 15)", "sting"): search Audio with `audioMinDuration`/`audioMaxDuration`, then **make the
  cutscene exactly as long as the music**. Turn the game's own music down for it and bring it back after.
- **Claude cannot hear music: send the same video with two or three tracks** and let the person pick. Choose the
  candidates by name, length and wave picture (full from the start, or a build), and say that is how.
- **Music fits the place, not the game:** Jakub took the bright piece for the colourful world and asked for "more
  mysterious" in the foggy one. One piece per world, kept in a table by world; a piece longer than the cutscene
  fades over about 1.8 s from the moment the bars leave.
- **Music out of Studio's cache: `tools/cutscene-video/find_cached_music.js`.** APM's newer pieces (ids starting
  90...) are MP3, not Ogg, with their tags kept: title, album, the library's mood words and a description. Find a
  piece by its title (two 15-second cuts were 19 ms apart, so length does not tell them apart), and read the mood
  words: one "mysterious" sting was tagged "Disturbing, Scary" and was left out of a kids' game. Older pieces
  (ids starting 18...) are Ogg without tags: `find_cached_sounds.js` by length.
- A Sound can be loaded in Edit mode (`PreloadAsync`, then `TimeLength`), which also downloads it into the cache,
  but it cannot be played there (`PlaybackLoudness` stays 0). No playtest is needed just to fetch music.
- A quiet piece (peak -8.5 dB where the others had -2) needs its own volume: measure each file first.
- The store search answers a mood in words badly (a search for "magical wonder" returned funk, sport rock and
  Christmas jingles) and its results are long: ask for 15 at most and read the names.

**Before it goes into the game**
- Praise for a video is not the yes. Jakub answered version 2 with "Tuff tuff"; Claude started wiring it in and
  was stopped: "I didnt want u to do that yet". He still had a worry (fairness) and wanted it better first. Wait
  for words that say to put it in the game, and until then keep working on the prototype.

## Putting cutscenes into the game (Airplanes, 2026-11-16: three boss entrances and a new-world tour)
Jakub's yes came as "Yeah do your answer to the boss cutscene and obviously implement world cutscenes". A good
file set to copy: `Airplanes/src/client/Cutscenes/` and `Airplanes/docs/CUTSCENES.md`.

**A scene everyone plays together (a boss's entrance)**
- **Give the fight a phase of its own** ("arriving") between "everyone is in" and "fighting". The server sets it,
  notes the start (`IntroAt`, server time) and waits the scene's length plus a little. Everything that lets a
  player act or be hurt already asked "is the phase fighting?", so nothing else had to change. Check that list
  first (grep the phase's name): throws, attacks, the throw bar, the leave button, the clock.
- **Run the events on the server's clock, not on the camera's.** The camera is one thing (`Cutscene.play` with
  `offset = now - IntroAt`, and no events in its data); the events are a small loop of their own that fires what
  is due by `now - IntroAt`. Then:
  - **Skip = the camera and the HUD come back, the show goes on.** The boss still drops in or wakes on time while
    the player finds their spot, and the fight starts for everyone at the same moment. Nothing to fast-forward.
  - a screen that starts a moment late is in step, and events it missed fire at once, in order.
- **Hook the game's own moves instead of copying them:** one small function each (`BossRig.holdBeat(at)`: its next
  roar comes at that moment; `TitanFx.sleep(until)`: its wound-down state without the sign). Both can be called
  before the model has arrived, because the model replicates a moment after the phase.
- **Cut short:** the player resets, leaves, or the fight is called off. The event loop checks the phase and "am I
  still a fighter" every frame and gives everything back. With nobody left in the arriving phase the server calls
  the fight off without a result.

**The frame round any cutscene (`Stage.luau` in Airplanes)**: one module that takes and gives back, so nothing is
forgotten however it ends: every ScreenGui that was on (remember which), Roblox's own buttons (`GetCoreGuiEnabled`
for each type, then put back only those that were on: setting `All` to true switches on things the game had off),
the controls (`PlayerModule:GetControls():Disable()`), `GuiService.TouchControlsEnabled`, the bars in a full-screen
layer, the words and Skip in a safe-area layer, B on a controller. **Leave the mouse arrow on**: Skip needs it.
Only one stage at a time: opening another closes the one before (a boss fight pulling a player out of a tour).

**A scene for one player, shown once (a new world's tour)**
- The server decides and remembers (a saved table by world, set when it starts), and tells the client with the
  remote it already sends on arrival. Also skip it for someone who had played there before the feature existed
  (a best distance there).
- Fetch its music soon after joining (`ContentProvider:PreloadAsync`), not when it starts, or it begins late.
- Music in the game: play it in the Music sound group and tell the background music to go quiet (one counter and a
  refresh function in the sound module); a piece longer than the scene fades from the moment the bars leave.

**Testing it through the Studio MCP**
- An observer in the MCP's client code that logs, 20 times a second, the phase, the boss's height, whether the
  bars and the HUD are on and the music's volume: one read of the log shows the whole run.
- **Press a button with `user_mouse_input`**: a `wait` of 3800 ms, then `mouseButtonClick` with `instance_path`
  `LocalPlayer.PlayerGui.CutsceneWords.Skip`. `VirtualInputManager` is not allowed there.
- The server call can test fairness: try the DEV throw during the scene and compare the boss's health.
- The observer read `CameraType` as Custom all the way through although the picture showed the cutscene's camera:
  check the camera with a recording or a screenshot, not with that property.
- One player only: two players, a phone and the published game still need a person.

**Git:** the cutscene branch was built on top of another open pull request's branch (switching branches was not
allowed while Rojo ran), so merging it merged that one too. Say so in the pull request and to the person.

## How much text is a cutscene?
One track is about 55 characters per sample. Studio keeps about 200,000 characters in one script. At `step=2` (15
samples a second, blended in between) a camera and four props for 10 seconds is about 41,000 characters. A long scene:
use a bigger step, or split it into shots.

## Other ways people do it (forum)
- A Blender add-on that writes the camera as JSON and plays it one frame at a time with tweens ("Blender to Roblox
  Camera Cutscene Addon", 2025). It hit Roblox's text length limit on long scenes and later switched to setting the
  camera every frame. Its axis turn is Blender's default one, so things face the other way from ours.
- Moon Animator's camera tracks, exported as a list of camera positions and stepped through in the game.
- Camera plugins that work inside Studio: CineCam, Cutscenify, Cinematic Scenes. By hand only.
- A common complaint: camera and character animations drift apart when one counts frames and the other counts time.
  Ours both count time.
