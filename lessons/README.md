# Lessons

Every mistake we made and how we fixed it. One short note per file: what happened, the fix, the
rule. Add a new note when something costs us time, and add it to this list.

## Rojo, Git and files
- [bring-a-copied-repo-back](bring-a-copied-repo-back.md): a side repo that began as an exact copy comes back with one `git diff --binary` applied on a branch; check the tree hashes match first
- [rojo-crashes-on-checkout](rojo-crashes-on-checkout.md): `git checkout` or `sed -i` crash `rojo serve`; catch up with `main` with `tools/catch-up-main`
- [rojo-parallel-edits](rojo-parallel-edits.md): several quick edits to one file at once crash `rojo serve`; edit the same file one at a time
- [stale-pr-duplicate-code](stale-pr-duplicate-code.md): merging an old pull request can leave code in twice; read the diff after
- [rojo-new-files-need-restart](rojo-new-files-need-restart.md): new folders in the project file need a restart
- [props-rbxm-empty-copy](props-rbxm-empty-copy.md): saving Props from Studio can save an empty copy
- [binary-files-dont-merge](binary-files-dont-merge.md): one person per `.rbxm` at a time
- [git-head-zeroed-by-crash](git-head-zeroed-by-crash.md): "not a git repository" (or "bad config line 1") after a crash: zeroed `HEAD`/refs/config, rewrite them from `logs/HEAD` and `FETCH_HEAD`
- [loose-pack-may-be-unsaved](loose-pack-may-be-unsaved.md): a pack folder in Workspace may be the only copy of an import; compare with `Assets` before deleting
- [save-the-place](save-the-place.md): the map must be rebuildable from `tools/`; remind to Ctrl+S
- [roadmap-commits](roadmap-commits.md): roadmap-only edits go straight to `main`
- [rojo-rbxm-loses-primarypart](rojo-rbxm-loses-primarypart.md): restore PrimaryPart (and other Refs) in code: the part holding the pivot, not the biggest, and never a moving piece with its own hinge pivot
- [rojo-check-source-before-playtest](rojo-check-source-before-playtest.md): "connected" is not "this change is in Studio": read the script's Source for a marker before a test
- [heredoc-eats-backslashes](heredoc-eats-backslashes.md): a regex written through a Git Bash heredoc lost its backslashes; write files with the Write tool and look at the number
- [crash-mid-git-blanks-files](crash-mid-git-blanks-files.md): a crash during checkout or pull leaves the index, the branch ref and working files as zeros; the six repair steps, and push before switching branches
- [rojo-connect-with-a-desktop-click](rojo-connect-with-a-desktop-click.md): the person is away: open the place, start Rojo, and press Connect and Accept with `tools/desk-click/screen.ps1` (a screen picture and a click)
- [rojo-second-game-port](rojo-second-game-port.md): a new game starts from `rojo build -o place.rbxl`; Rojo offers the other game's port 34872: dismiss, type this game's port, read the project name before Accept

## Studio MCP and testing
- [mcp-capture-one-at-a-time](mcp-capture-one-at-a-time.md): parallel `screen_capture` calls hang; take Studio pictures one call after another
- [mcp-play-restart-and-clicks](mcp-play-restart-and-clicks.md): a start right after a stop can stay in Edit; HUD clicks can land on the wrong button, test from code
- [phone-layout-and-preview](phone-layout-and-preview.md): give phones their own HUD layout (stats in the top bar's row, side grids up top, bottom corners and middle free; [DeviceLayout](../modules/DeviceLayout/)) and check it with a DEV phone preview
- [overlap-check-misses-canquery-off](overlap-check-misses-canquery-off.md): `GetPartBoundsInBox` and raycasts skip parts with CanQuery off (decorations); walk the parts and compare boxes, in Edit mode and in a playtest
- [measure-ui-overlaps-in-code](measure-ui-overlaps-in-code.md): layout numbers lie (shadows, depth, pictures sticking up); measure every box's real gap in code
- [dev-menu-owners-only](dev-menu-owners-only.md): DEV menu by UserId from one shared config, server-checked on every dev remote, never on touch screens
- [mcp-separate-vm](mcp-separate-vm.md): drive the game through `ServerStorage.DevTools`
- [contact-sheet-of-an-avatar-pose](contact-sheet-of-an-avatar-pose.md): see a code-driven avatar move: plain avatar, one anchored clone per frame, a Fixed camera set every frame, plus measured hand and feet
- [require-cache-clone](require-cache-clone.md): `require(module:Clone())`; the MCP caches too: parent the renamed clone next to the original
- [screenshot-needs-visible-studio](screenshot-needs-visible-studio.md): Studio must be in front; one capture at a time, they can hang; count `RenderStepped` for a second: 0 = Studio isn't drawing, test the logic from code
- [play-capture-stale-frame](play-capture-stale-frame.md): in Play the capture can ignore the camera and show an old frame; prove it from code
- [mcp-movement-from-client](mcp-movement-from-client.md): move the character from the client; 2-player tests need the user
- [datastores-in-studio](datastores-in-studio.md): publish + API access for saving in Studio
- [mcp-capability-blocks-tools](mcp-capability-blocks-tools.md): the MCP can be blocked from builders and DevTools; click the DEV panel and change instances instead
- [mcp-compile-check](mcp-compile-check.md): in Edit mode, `loadstring(script.Source)` compiles a changed script without running it; do it before every playtest (without Rojo: serve the files read-only on 127.0.0.1)
- [watching-effects-in-a-playtest](watching-effects-in-a-playtest.md): hold the camera with BindToRenderStep, fly a slow copy in a circle; see-through Neon reads as dull bricks, one see-through ball as a bubble
- [import-leftovers-float-in-the-map](import-leftovers-float-in-the-map.md): after Save to File, delete the imported pack Folder from the Workspace or it floats in the game
- [mcp-upload-approved-folders](mcp-upload-approved-folders.md): uploads need an approved folder; sounds belong to the uploader
- [mcp-prompt-test-camera](mcp-prompt-test-camera.md): testing a prompt: stand close and turn the camera to it
- [mcp-upload-image-localhost](mcp-upload-image-localhost.md): `upload_image` refuses Figma links; serve the PNG on localhost for a moment
- [icons-drawn-as-svg](icons-drawn-as-svg.md): draw matching icons as SVG in a Node script, upload them yourself with `open_cloud_invoke`; MCP PreloadAsync always fails
- [tutorial-guides-3d](tutorial-guides-3d.md): tutorials show world places in 3D (chevrons, an arrow beside the player, a marker) and buttons with a screen arrow; never a screen arrow for a world place
- [editablemesh-blocked-in-playtest](editablemesh-blocked-in-playtest.md): local meshes can fail in play in a published place; test effects on plain-part stand-ins, never frame rates. In an unpublished place the MCP's Client side built one: a real-triangle FPS test before the import
- [studio-fps-capped-in-background](studio-fps-capped-in-background.md): exactly 60 FPS (slowest frame ~50) is Studio's background cap; bring it to the front and compare with a sky view before blaming a model
- [server-and-clients-from-the-mcp](server-and-clients-from-the-mcp.md): a 2-player test without the person: mode box → Server & Clients, type the count, play; each window is its own MCP id; stop with the edit window's red button, set the mode back to Test
- [mcp-click-by-path](mcp-click-by-path.md): click by `instance_path` with plain names (no emoji); hold a playtest camera with BindToRenderStep
- [mcp-capture-no-viewports](mcp-capture-no-viewports.md): `screen_capture` leaves ViewportFrames empty; check 3D UI pictures from code
- [test-quality-level-restore](test-quality-level-restore.md): read Studio's QualityLevel before a low-graphics test and put that exact value back
- [mcp-cant-save-to-file](mcp-cant-save-to-file.md): the MCP can serialize a model but not write it to disk (localhost HTTP is blocked); the person does Save to File
- [mcp-capture-works-in-playtest](mcp-capture-works-in-playtest.md): `screen_capture` shows the running playtest without the window in front; never screenshot the person's desktop
- [moving-hits-check-the-swept-piece](moving-hits-check-the-swept-piece.md): a sweep faster than its own width per server check steps over players; test what it passed since the last check, and test attacks at their far edge
- [few-pictures-and-where-they-land](few-pictures-and-where-they-land.md): even when a brief asks for many screenshots, check by code and say it in words; a `screen_capture` is saved under the session's `tool-results` folder
- [mcp-mouse-y-and-kept-globals](mcp-mouse-y-and-kept-globals.md): the MCP mouse's y starts under the top bar (capture y - 58); `_G` survives between execute_luau calls; RenderStepped beats BindToRenderStep, so slow the game for a picture instead
- [effect-picture-from-static-parts](effect-picture-from-static-parts.md): the MCP resets the playtest camera after each call; to see an effect's shape, draw one moment of it as parts in Edit mode with its own math, capture, delete
- [builder-pressed-twice-mixes](builder-pressed-twice-mixes.md): a builder that yields, pressed twice, builds half the world twice; refuse a second press with an `os.time()` mark on the map
- [effects-for-a-chase-camera](effects-for-a-chase-camera.md): round a fast plane, put events ahead (level or beside is out of view), make trails wider than the plane and reaching back to the camera, pools by distance not time, deep gold for Neon; check with flight-camera pictures, not part counts
- [test-as-a-new-player-not-an-owner](test-as-a-new-player-not-an-owner.md): an owner's account has free passes and the group pet; take them away with dev commands before timing a new player, and time with a script that fires the game's own remotes
- [builder-assets-out-of-replicatedstorage](builder-assets-out-of-replicatedstorage.md): models only the map builder reads still reach every phone from ReplicatedStorage; move them to ServerStorage when the server starts, after checking no client reads them; count meshes not already in the map

## Luau and engine traps
- [phone-first-load](phone-first-load.md): a phone loaded 10 s then showed a black sky and no body; keep rarely used parts in ServerStorage, wait for the avatar and sky, and signals are deferred
- [attributes-before-parent](attributes-before-parent.md): attributes before Parent; WaitForChild in new models
- [streaming-teleport](streaming-teleport.md): `RequestStreamAroundAsync` before teleports
- [prompt-inside-prop](prompt-inside-prop.md): prompts inside props never show
- [scaleto-is-relative](scaleto-is-relative.md): scale from `GetScale()`
- [client-motion-drift](client-motion-drift.md): client motion from recorded rest offsets, not the pivot
- [far-objects-in-fog](far-objects-in-fog.md): sky things go on the Sky; in a thick fog nothing past about 100 studs shows (Neon and SurfaceGui pictures too), so a background needs a thinner fog
- [duplicate-lighting](duplicate-lighting.md): the Baseplate template doubles Atmosphere and Bloom
- [new-emoji-render-blank](new-emoji-render-blank.md): Unicode 12 emoji or older; arrow symbols (➤ ⬇) too: build arrows from Frames
- [default-animations](default-animations.md): NPCs rely on Roblox's default animation ids
- [part-count](part-count.md): streaming, non-colliding decor, merged parts
- [animation-constraint-joints](animation-constraint-joints.md): move joints with `Transform` in PreSimulation, never the attachment; every R15 joint's axes; a joint no track drives keeps YOUR last Transform (blend from identity then)
- [held-item-aim-during-a-pose](held-item-aim-during-a-pose.md): a held item points where the forearm points; aim the hold weld's C0 in world space while the move plays
- [scrolling-canvas-in-pixels](scrolling-canvas-in-pixels.md): `CanvasPosition` is in real pixels; measure a real cell
- [primarypart-pivot-beats-worldpivot](primarypart-pivot-beats-worldpivot.md): building a model in code: set `PivotOffset` on the PrimaryPart, not WorldPivot
- [lighting-style-studio-only](lighting-style-studio-only.md): LightingStyle and Technology only from Studio (builder + save); warn in every pcall
- [surfaceappearance-hides-color](surfaceappearance-hides-color.md): copy Color into SurfaceAppearance.Color; no pictures = only a light sheen
- [idle-and-hit-tweens-fight](idle-and-hit-tweens-fight.md): an idle loop and a hit tween on the same value jitter; give them separate channels
- [thousands-of-moving-parts](thousands-of-moving-parts.md): one `BulkMoveTo` a frame for only the moving parts; a wave lets cells in when it reaches them; far parts jump; `BulkMoveMode` has no `FireNoEvents`
- [gui-child-named-like-a-property](gui-child-named-like-a-property.md): a button named "Style" is shadowed by `Frame.Style`; never name a child like its parent's property
- [ordered-datastore-big-numbers](ordered-datastore-big-numbers.md): a leaderboard stores the logarithm (numbers pass 9e18) and shows the best ever (`UpdateAsync` + `math.max`)
- [edge-effects-need-a-full-screen-layer](edge-effects-need-a-full-screen-layer.md): edge glows and flashes need `ScreenInsets = None` or they stop short of the glass on a notched phone; guide bubbles need their own scale by screen; an overlap check for the phone previews
- [clocktime-dusk-goes-black](clocktime-dusk-goes-black.md): `ClockTime` just past 18 is a black night; dusk and sunset at about 17.6-17.8
- [spin-parts-round-a-shared-middle](spin-parts-round-a-shared-middle.md): set loose parts' `PivotOffset` to a shared middle, and a per-part spinner turns them all round it (portal swirls, holograms)

## Models and art
- [judge-props-as-a-stage-scene](judge-props-as-a-stage-scene.md): match the best level's density (5-7 kinds a stage plus fill), show props as a whole stage scene with the world's own trees and lamps, pastels on a same-colour ground, landmarks once
- [creator-store-malware](creator-store-malware.md): free models hide malware; scan everything
- [props-face-minus-z](props-face-minus-z.md): fix facing once in the library
- [moving-groups-one-mesh-per-colour](moving-groups-one-mesh-per-colour.md): an exported moving piece is one mesh per colour; move the group by its name, not per part
- [glb-import-loses-colours](glb-import-loses-colours.md): slim own .glb files and repaint them; vertex colours come in almost black, split them by colour
- [held-models-grip-by-the-tail](held-models-grip-by-the-tail.md): a thick or flapping model can't sit in the fist (the hand ends up inside it): hold it by the tail, in front; look at it, don't trust weld numbers
- [tiny-brick-shapes-read-as-crosses](tiny-brick-shapes-read-as-crosses.md): small brick diamonds, octagons and a pole on a wider layer read as crosses; use blocks and chips (small brick balls too: loosen the ball test for small radii)
- [barrier-on-the-cliffs-tested-with-rays](barrier-on-the-cliffs-tested-with-rays.md): a map barrier is an invisible wall on top of the edge cliffs, cut into lengths (a part can't pass 2,048 studs) and proven with two ray tests
- [count-triangles-before-placing-many](count-triangles-before-placing-many.md): the budget is triangles x how many times a model stands (257 scenery models, 680,000 triangles, lagged the published game); give decoration an off switch and test the published game
- [one-piece-meshes-cant-animate](one-piece-meshes-cant-animate.md): moving parts need separate pieces
- [voxel-creatures-shape-first](voxel-creatures-shape-first.md): outline first, the face decides the animal, lava in the seams; the person OKs a render before any import
- [copy-the-reference-picture-measured](copy-the-reference-picture-measured.md): a picture from the owner is a measured plan: grid-crop it, one scale, the picture's proportions over the game's usual sizes (say the difference), a written detail list, render beside it in the same views; do it the first time
- [concept-sheets-to-brick-models](concept-sheets-to-brick-models.md): an image tool's concept is for the outline, pose and colours; ask for a game render with our own render as the example; fix head sizes and turns with a stamped piece; warm the colours; single-brick lines eat the triangles
- [moving-pieces-need-undersides](moving-pieces-need-undersides.md): no `FLOOR_Z` on a model whose bottom moves; test mid-move from a low camera
- [moderation-safe-art](moderation-safe-art.md): no gore, pentagrams, nooses; brick arrows can read as crosses, a lone knot loop as a noose, a red double-bar gate as a shrine gate, a ball on a pole as a cross, clock hands at ten to two as a face, four or five spokes (sails, blades) as a cross or a star: use three
- [flicker-coplanar-tops](flicker-coplanar-tops.md): flat effects 0.02 over the floor, and overlapping ring pieces with tops at one height, flicker as the camera moves
- [playtest-the-feel](playtest-the-feel.md): check the timing against running speed and that a feature reads as what it is, not only that it runs
- [hidden-pieces-for-hit-effects](hidden-pieces-for-hit-effects.md): cracks and rings as hidden pieces of the model, saved hidden; fit the reaction to how often hits come
- [glb-import-faces-backwards](glb-import-faces-backwards.md): Import 3D turns models 180° (.glb and .obj): turn them before import, or fix a saved .rbxm with rojo build
- [blender-hex-colours-linear](blender-hex-colours-linear.md): convert hex to linear in Blender scripts, or every colour looks washed out
- [eevee-world-volume-goes-black](eevee-world-volume-goes-black.md): a Principled Volume on the World made every EEVEE render black; fake haze with the world colour
- [prop-pose-as-data](prop-pose-as-data.md): a big Blender prop: joints as data, a block-out with a player and the game camera first, renders beside the concept; dark backs for holes, thick teeth, sparse ferns
- [blender5-compositor-and-resets](blender5-compositor-and-resets.md): Blender 5 has no `scene.node_tree` (the compositor is a node group, Glare options are inputs); clear cached materials after `read_factory_settings`
- [blender-matrix-world-needs-update](blender-matrix-world-needs-update.md): objects made in the same script have an identity `matrix_world` until `view_layer.update()`; export markers all landed on the origin
- [blender-action-needs-its-slot](blender-action-needs-its-slot.md): Blender 5 animation scripts: an action given without its slot moves nothing (no error), and `action.fcurves` is gone; use `tools/blender-anim` (`assign`, `fcurves`). All animation and cutscene know-how: [animation/](../animation/)
- [save-to-file-remembers-folder](save-to-file-remembers-folder.md): give the full `assets/<Folder>` path; when they say done, find the file and move it
- [import-3d-scene-wrapper](import-3d-scene-wrapper.md): imports land in `Workspace.Scene`; batch models in one .glb; delete the Workspace copies once saved
- [import-3d-remembers-the-file](import-3d-remembers-the-file.md): re-importing a rebuilt .glb from the same path brought back the old shapes; new name per rebuild, check one size in Studio, one importable file per thing, count `Scene` copies
- [import-3d-by-desktop-clicks](import-3d-by-desktop-clicks.md): Import 3D and Save to File done with desktop clicks, step by step (two screens, the Rojo port, right-click and typing helpers); only while the person is away or says hands off, never Publish or Save to Roblox
- [floor-cut-along-a-diagonal](floor-cut-along-a-diagonal.md): line the tile grid up with the diagonal and cut its tiles into two wedges each; one shared function decides the sides for server, client and map
- [brick-grids-for-turned-copies](brick-grids-for-turned-copies.md): a kit that exports half a model needs a grid symmetric about the turn; small bricks on the big grid's faces; separately built meshes must not share a spot (priority + a cube check)
- [two-dots-read-as-a-face](two-dots-read-as-a-face.md): two equal marks side by side on a round decoration look like eyes; vary size and height, look from the player's camera
- [glowing-rings-from-beams](glowing-rings-from-beams.md): smooth rings from two curved Beams
- [threejs-glb-quirks](threejs-glb-quirks.md): three.js .glb files hide a scale (0.008), move pieces, use marker nodes, and import into `AuxScene`; pick `-Scale` from the height you want
- [ui-pictures-from-screenshots](ui-pictures-from-screenshots.md): cut screenshot UI art along its frame (`tools/cut-card`), check the corners before uploading: upload ids never change
- [palette-names-lie](palette-names-lie.md): read a palette's values, not its names ("Rock" was lavender-blue, "Bark" plum); add a new colour instead of one that only sounds right

- [sounds-process-cc0](sounds-process-cc0.md): store sounds are loud and often ripped; measure and process CC0 files with ffmpeg
- [music-from-apm](music-from-apm.md): music only from `APMOfficial`; our lo-fi and boss picks; crossfade to boss music on the fight attribute
- [audio-too-loud](audio-too-loud.md): music 0.1 with a fade-in, one-shots x0.55, loops quiet; roll-off measured from the camera, not the character (too short = silent); levels in one module
- [finding-licensed-sounds](finding-licensed-sounds.md): plain physical words + `verifiedCreatorsOnly`, keep only `ProSoundEffects`/`APMOfficial`; change pitch to borrow a sound

## Offline tools
- [powershell-traps](powershell-traps.md): `[math]::Min(1, $x)` rounds; names ignore case; `"${var}:"`; `gh --body-file`, not `--body`; `@(...)` round a one-item result
- [balance-script-must-read-everything](balance-script-must-read-everything.md): a script that reads the config by pattern skipped the last item, early-bought locked planes and missed a new rule; print what it read, re-time a world when its pets change
- [studio-map-to-blender](studio-map-to-blender.md): get the real map into Blender by printing parts to the Studio log (820-char numbered lines) and rebuilding them; markers are boxes round their point
- [sharp-runs-in-its-own-order](sharp-runs-in-its-own-order.md): Node's `sharp` runs threshold before blur and keeps only the last blur; `removeAlpha` + `joinChannel` in one chain loses the alpha; one step per chain, and look at the picture
- [creator-dashboard-uploads-by-browser](creator-dashboard-uploads-by-browser.md): the dashboard only takes a thumbnail after its Upload button was pressed (make the file picker harmless first); the game-page tab takes one file at a time, newest on top; read everything back

## Game design
- [bosses-walk-and-hunt](bosses-walk-and-hunt.md): a boss standing on its platform feels stiff; the server walks it after the fighters (attributes), clients follow smoothly with a walk cycle, attacks start where it stands
- [new-boss-new-attack-shapes](new-boss-new-attack-shapes.md): music names on the Rex's sweep, rings and lanes were "the same attacks as dino"; list earlier bosses' shapes first, give the new one shapes none has
- [stage-music-and-the-lobby](stage-music-and-the-lobby.md): a clamped lane distance made the spawn count as stage 1 (non-stop drums); the lobby keeps the calm lo-fi, every target its own sound, every world a tour track
- [pass-items-sync-on-join](pass-items-sync-on-join.md): a thing that comes with a game pass (a Robux plane) must be given on every join, not only at the purchase: a pass bought on the website, a missed purchase event or a dev reset left "paid, but no plane"
- [showpiece-first-pass-is-mid](showpiece-first-pass-is-mid.md): a stand or gate needs a tall silhouette, one centrepiece, accent colours, then layers of detail
- [robux-power-scales](robux-power-scales.md): anything sold for Robux that adds power is a % on top of the player's best, never a fixed top number; one rule for every number; the item follows the pass
- [aim-point-not-hitbox](aim-point-not-hitbox.md): a throw drawn on the client needs an aim point; check how the game decides a hit before adding a part
- [pay-over-time-stops-on-reset](pay-over-time-stops-on-reset.md): pay that comes bit by bit (a flight) must stop when a rebirth resets the stat it was priced with, or the reset starts with a free head start
- [streaks-are-the-odds](streaks-are-the-odds.md): "we keep getting the same item" is usually the odds (a 60% item comes 3 times in a row once in 5 tries); roll it 1,000 times with a dev command before changing the roll
- [most-ever-lives-in-player-data](most-ever-lives-in-player-data.md): a record ("most Power ever") needs its own saved field; working it out from the board's last write drops it on a rebirth
- [spread-prices-keep-cycles](spread-prices-keep-cycles.md): moving when items are bought changes rebirth cycles (they follow what you own); fix cycles with item prices, stage and Rift times with stage Power; run the cycle report too
- [pad-buys-itself](pad-buys-itself.md): touch triggers need an arm delay
- [build-order-nothing-floats](build-order-nothing-floats.md): requirements keep things from floating
- [snapped-heights-sink-props](snapped-heights-sink-props.md): snapping builders change heights; plan in whole plates, place from one constant, measure the built part
- [upgrades-change-the-machine](upgrades-change-the-machine.md): upgrades change the thing itself
- [kid-clear-ui](kid-clear-ui.md): one menu per feature, picture cards, colour states
- [pacing-counts-pets](pacing-counts-pets.md): time the economy with pets, items and passes (no pets, typical, best); they multiply far more than you guess
- [fewer-rebirths-higher-peaks](fewer-rebirths-higher-peaks.md): cutting 1,000 rebirths to 50 at the same pace: a log mapping, max levels that keep the time, stages that need more Power, saves converted once
- [reveal-spoilers](reveal-spoilers.md): don't update the screen behind an egg or box opening
- [ui-rays-need-canvasgroup](ui-rays-need-canvasgroup.md): turned stripes in a rounded box go in a CanvasGroup (ClipsDescendants does not cut them)
- [thumbnails-cartoon-not-renders](thumbnails-cartoon-not-renders.md): game-page thumbnails in the cartoon "+1" look (sunburst, huge subject, outlined words), not in-game renders; one sketch first, new items in each, nothing covering anything, avatars redone with an image AI
- [short-videos-from-studio](short-videos-from-studio.md): TikTok/Shorts/Reels filmed in Studio (sideways camera, slates, fake players), edited with ffmpeg, music on the beat with librosa
- [buffer-api-needs-public-url](buffer-api-needs-public-url.md): Buffer's API takes a public address (GitHub Pages works), holds 10 waiting posts per channel on the free plan; made-for-kids is the owner's call
- [roblox-description-filter](roblox-description-filter.md): a refused description: one tiny text that must pass, then one sentence at a time
- [robux-steps-with-credit](robux-steps-with-credit.md): upgrades bought in order (x2, x4 ... x24): a purchase of any step but the next becomes Robux credit, so nothing is skipped cheaply and nothing is lost
- [pets-one-band-per-world](pets-one-band-per-world.md): every pet of a dearer egg beats every pet of every cheaper egg, or rich players roll the cheap egg for its rare; test the best cheaper pet against the worst dearer one, not averages
- [gifting-a-game-pass](gifting-a-game-pass.md): a gift is a developer product per pass; the receipt saves a spare gift with the buyer first, then hands it over; a given pass needs its own record or the Roblox ownership check switches it off
- [game-length-play-it-dont-guess](game-length-play-it-dont-guess.md): "how long is the game": play made-up players through the real eggs, boss drops and planes instead of guessing a multiplier (the guess said 7h 51m, the play said 5h 47m; boss items were the surprise); check the copy against the old script; change the sim when a rule changes who gets which reward
- [stud-budget-and-big-meshes](stud-budget-and-big-meshes.md): a brick model with `studs: 0` (the budget counts the bricks' triangles too; odd-coloured bricks break faces up) and a mesh over Roblox's 20,000 triangles (draw far models in 2-stud bricks); check `studs` and `biggest` after every export
- [moving-scenery-on-one-beat](moving-scenery-on-one-beat.md): a world whose scenery moves: one beat from the server's clock, hinges on a part (TranslateBy leaves WorldPivot behind), only near the camera, one BulkMoveTo a frame
- [vfx-from-blender-shapes](vfx-from-blender-shapes.md): effect shapes made in Blender as glowing bricks, animated and coloured in Luau (pool, cap, hit recipes), effects that keep up with a fast plane, stage music with a dwell
- [one-model-many-colours](one-model-many-colours.md): TINT placeholder colours recoloured per placement, a few drawn lengths instead of stretching, brick fallback, gates carved clear, a contact sheet before importing
- [studio-signed-out](studio-signed-out.md): "Authentication required to access Asset" on every mesh plus 401 saves = Studio signed out; Sign in, Continue in the already-signed-in browser, never a password
- [timed-moments-need-a-burst](timed-moments-need-a-burst.md): a 3-second cutscene shot is over before `screen_capture` returns: a background burst of desktop pictures named by Unix ms, and a client script that says when the moment began and ended
- [onboarding-funnel-counts-later-steps](onboarding-funnel-counts-later-steps.md): Roblox counts a skipped onboarding step as done, so each number is "this step or any later one"; order the steps as the game plays, read drops in the real order, add early moments as custom events
- [pass-free-trials-need-live-checks](pass-free-trials-need-live-checks.md): Roblox's pass free trials (from 2026-12-02) look like ownership and like a purchase for one session; before switching one on, save nothing permanent from a pass and take "bought" only from `GetPassOwnershipAsync().Owned`
- [count-every-robux-prompt](count-every-robux-prompt.md): the server hears every pass and product prompt close (also LocalScript ones): log "Prompt shown" there and "Bought" from the pass answer or the receipt; an offer in grey with a lock reads as locked

## Working together
- [zero-spend-on-dashboards](zero-spend-on-dashboards.md): never spend money or Robux on the Creator Dashboard or in Studio; what's free, what's his
- [commit-only-your-paths](commit-only-your-paths.md): several sessions in one folder: `git commit -- <paths>`, never `-a` or `add -A`
- [edit-through-script-files](edit-through-script-files.md): bigger edits on Windows go through a Node script file; CRLF files; no Python
- [icons-and-thumbnails-taste](icons-and-thumbnails-taste.md): icons speak for themselves; thumbnails illustrated like the "+1" games; let him do avatar likeness
- [jakubs-laptop](jakubs-laptop.md): it crashes and runs short of memory; Rojo in its own window; Studio fps on the second screen; where files land; Blender renders crawl while a game runs
- [big-batches](big-batches.md): the owner likes big batches and one report at the end
- [sounds-belong-to-the-uploader](sounds-belong-to-the-uploader.md): a teammate's uploaded sounds are silent in the owner's game; upload on the owner's account or share them
- [after-a-crash-read-the-session-log](after-a-crash-read-the-session-log.md): after a crash, the cut-off session's `.jsonl` in `~/.claude/projects/` shows the task and the step it died on; push what survived first, keep checks light
- [first-value-is-not-a-change](first-value-is-not-a-change.md): a window that opens when a count goes up opened on every rejoin, because the saved count arrives after the screen is made; the first value only sets the count
- [shorten-a-world-reprice-it](shorten-a-world-reprice-it.md): a world cut from 2 hours to 25 minutes pays 20x fewer Wins; reprice planes and eggs to about 2 minutes of income each and move unlocks inside it, with a timeline
