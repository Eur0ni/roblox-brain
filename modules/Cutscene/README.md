# Cutscene: plays a camera and props made in Blender

Plays the Luau table that [tools/blender-anim](../../tools/blender-anim/) (`animkit.export_tracks`) writes: a camera
(with its field of view and hard cuts), props and bones, and events from Blender's timeline markers. No Animation
asset, so nothing to upload, own or publish. Background and the things around a cutscene (skip button, HUD, who sees
it): [animation/cutscenes.md](../../animation/cutscenes.md).

## Install
Copy `Cutscene.luau` to `src/client/`. Put exported cutscenes in `src/shared/Cutscenes/`.

## Use (on the client)
```lua
local Cutscene = require(script.Parent.Cutscene)
local data = require(ReplicatedStorage.Shared.Cutscenes.BossIntro)

local handle = Cutscene.play(data, {
	origin = arena.Center.CFrame, -- where Blender's Origin empty is in the map
	targets = { Gate = arena.Gate, Claw = boss.Claw }, -- track name -> part or model
	onEvent = function(name, value) -- Blender's timeline markers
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
| `onEvent`, `onDone` | Markers; the end (`skipped` is true after `stop`) |

`handle:stop()` stops where it is. `handle:stop(true)` jumps to the end first. `handle:time()` is the seconds
played. `Cutscene.sample(data, "Gate", seconds)` gives one track's pose at any time, for your own use.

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
and the HUD back. Not yet in a published game, on a phone or with several players.
