# Cutscene: plays a camera and props made in Blender

Plays the Luau table that [tools/blender-anim](../../tools/blender-anim/) (`animkit.export_tracks`) writes: a camera
(with its field of view and hard cuts), props and bones, and events from Blender's timeline markers. No Animation
asset, so nothing to upload, own or publish. Background and the things around a cutscene (skip button, HUD, who sees
it): [animation/cutscenes.md](../../animation/cutscenes.md).

## Install
Copy `Cutscene.luau` to `src/client/`. Put exported cutscenes in `src/shared/Cutscenes/`.
For a cutscene written as numbers, without Blender, copy `Shots.luau` too (below).

## Use (on the client)
```lua
local Cutscene = require(script.Parent.Cutscene)
local data = require(ReplicatedStorage.Shared.Cutscenes.BossIntro)

local handle = Cutscene.play(data, {
	origin = arena.Center.CFrame, -- where Blender's Origin empty is in the map
	targets = { Gate = arena.Gate, Claw = boss.Claw }, -- track name -> part or model
	onEvent = function(name, value, time, skipped) -- Blender's timeline markers
		if skipped then return end -- Skip fires everything still to come at once: play none of it
		if name == "Sound" then Sounds.play(value) end
	end,
	onDone = function(skipped) hud.Enabled = true end,
})

skipButton.Activated:Once(function()
	handle:stop(true) -- jump to the end: props on their last pose, the events still to come fire
end)
```

| Option | What it does |
|---|---|
| `origin` | The CFrame in the map that stands for Blender's Origin. Default: the world's middle |
| `targets` | The parts or models to move, by track name. Tracks without a target are skipped |
| `exact = { Gate = true }` | Put that thing exactly on Blender's pose (its front at -Z, the same pivot). Without it a thing keeps the place and facing it has in the map and only the motion is used, which is what you want nearly always |
| `camera` | The camera's track name. Default `"Camera"` when the file has one; `false` = leave the camera alone |
| `holdCamera` | Stay on the last frame; give the camera back yourself with `handle:release()` |
| `cameraOffset = function(time) return CFrame end` | Added to the camera every frame, in the camera's own space. For a shake: small `CFrame.Angles` from `math.noise`, fading out after a "Shake" event (the README's example below) |
| `speed`, `loop` | 1 = as made; a loop fires its events every round |
| `offset` | Start this many seconds in: for a scene everyone plays from a moment the server named (`Workspace:GetServerTimeNow()`), pass `now - startedAt`. Events before it fire at once |
| `onEvent`, `onDone` | Markers; the end (`skipped` is true after `stop`). `onEvent`'s 4th argument is true for the events `stop(true)` fires at once: set what they leave behind (a gate open), but play no sound and no effect. Without that check a skip played four sounds on top of each other |

`handle:stop()` stops where it is. `handle:stop(true)` jumps to the end first. `handle:time()` is the seconds
played. `Cutscene.sample(data, "Gate", seconds)` gives one track's pose at any time, for your own use.

## A cutscene from a shot list (`Shots.luau`, no Blender)
For a tour of straight camera moves, where the places come from the game's config: write the shots as numbers and
build the same table at run time. A new place of the same kind then gets its cutscene by itself.
```lua
local Shots = require(script.Parent.Shots)
local shots = {
	{ time = 3.8, from = Vector3.new(0, 10, 24), to = Vector3.new(0, 21, -2318), -- fly the lane
		lookFrom = Vector3.new(0, 12, -80), lookTo = Vector3.new(0, 20, -2388), fov = { 74, 60 }, ease = Shots.cruise(0.2, 0.15) },
	{ time = 1.6, from = eggs[1] + Vector3.new(22, -1, -6), to = eggs[4] + Vector3.new(19, 0.5, -8), -- along the eggs
		lookFrom = eggs[1], lookTo = eggs[4], fov = { 55, 55 } },
}
Shots.times(shots) -- fills in each shot's start, so event times can be worked out
local events = { { time = Shots.passes(shots[1], "Z", gateZ, 40), name = "Stage", value = "2" } } -- 40 studs before the gate
local handle = Cutscene.play(Shots.build(shots, events), { origin = CFrame.new(world.Origin), onEvent = ... })
```
A shot moves the camera and the point it looks at in straight lines, with an ease: `Shots.smooth` (slow at both
ends), `Shots.cruise(a, b)` (speed up, one speed, slow down: a fly-by), `Shots.arrive` (settle at the end: the last
shot, into the player's own camera). Every shot after the first starts with a hard cut. Keep each shot's time a
multiple of 1/30 s. A curved path, or anything a prop does, still wants Blender.

## A camera shake
```lua
local shakes = {} -- { at = cutscene time, amp = strength }
Cutscene.play(data, {
	cameraOffset = function(t)
		local amount = 0
		for _, shake in shakes do
			local since = t - shake.at
			if since >= 0 then amount += shake.amp * math.exp(-since * 1.5) end -- fades over about 2 s
		end
		if amount < 0.01 then return CFrame.identity end
		local angle = math.rad(3) * amount -- 3 degrees at full strength: clear, not sickening
		return CFrame.Angles(angle * math.noise(t * 14, 1.7), angle * math.noise(t * 14, 9.3), angle * 0.5 * math.noise(t * 11, 4.4))
	end,
	onEvent = function(name, value, at) -- a Blender marker "Shake:1" or "Shake:0.35"
		if name == "Shake" then table.insert(shakes, { at = at, amp = tonumber(value) or 1 }) end
	end,
})
```

## Good to know
- It runs on the clock, not on frames, so it keeps time with sounds and AnimationTracks started with it.
- The camera is set to Scriptable and given back (type, place, field of view) when it ends or is stopped.
- It runs after Roblox's own camera step (`BindToRenderStep`, Camera + 1). On the server it uses Heartbeat and never
  touches a camera, but don't: move props on each client, the server only says "start".
- A thing moved by a track must be anchored (or not simulated), like everything we move from code.
- Call `handle:stop()` when the player's character is removed mid-scene, so `onDone` puts the HUD back.

## Tested
In Studio (Edit mode), 2026-11-16: events on time, a prop back on its start after a full play, a skip to the end, a
loop at double speed, a hard cut with no sweep, the camera given back. And in a real playtest (Airplanes' Titan
entrance, a 4-second camera with one cut): 45 frames a second, the camera exact on every frame, a skip, the camera
and the HUD back. `Shots.luau` and the `skipped` argument: tested in Studio on 2026-11-16 (a built camera exact
against the pose worked out by hand, the cut on the right sample, `passes` exact; a skip marks only the events still
to come), and the builder it came from played Airplanes' new-world tour in a playtest (9.9 s, five shots).
Not yet in a published game, on a phone or with several players.
