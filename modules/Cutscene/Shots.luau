--!strict
-- Builds a cutscene from a list of camera shots written as numbers, no Blender: the same table Cutscene.luau plays.
-- For a tour of straight camera moves (fly down a lane, along a row of things, up to a statue), where the numbers come
-- from the game's own config. A new place of the same kind then gets its cutscene by itself.
-- Everything is in studs from the `origin` you give Cutscene.play, in Roblox's directions.
-- First used for Airplanes' new-world tour (prototypes/world-intro, 2026-11-16).

local Shots = {}

export type Shot = {
	time: number, -- seconds this shot lasts
	from: Vector3, -- the camera's place at its start and end
	to: Vector3,
	lookFrom: Vector3, -- the point it looks at, at its start and end
	lookTo: Vector3,
	fov: { number }?, -- field of view at its start and end (up and down, like Roblox's). Default 70, 70
	ease: ((s: number) -> number)?, -- how it moves, 0..1 -> 0..1. Default Shots.smooth
	start: number?, -- filled in by build: the second it starts
}
export type Event = { time: number, name: string, value: string }

-- Slow at both ends (what Blender does between two keys).
function Shots.smooth(s: number): number
	return s * s * (3 - 2 * s)
end

-- Fast at first, settling at the end: for the last shot, into the player's own camera.
function Shots.arrive(s: number): number
	return 1 - (1 - s) ^ 3
end

-- Speeds up over the first `a` of the shot, keeps one speed, slows down over the last `b`: a fly-by.
function Shots.cruise(a: number, b: number): (number) -> number
	local top = 1 / (1 - a / 2 - b / 2)
	return function(s: number): number
		if s < a then
			return top * s * s / (2 * a)
		elseif s > 1 - b then
			return 1 - top * (1 - s) * (1 - s) / (2 * b)
		end
		return top * (s - a / 2)
	end
end

local function easeOf(shot: Shot): (number) -> number
	return shot.ease or Shots.smooth
end

-- The second a shot's camera is `lead` studs before `spot` along one axis ("X", "Y" or "Z"): the moment to set off
-- what the camera is passing (a name, a pop, a hit). Needs `start`, so call it after Shots.times or Shots.build.
function Shots.passes(shot: Shot, axis: string, spot: number, lead: number?): number
	local a, b = (shot.from :: any)[axis] :: number, (shot.to :: any)[axis] :: number
	local goal = spot + (if b > a then -(lead or 0) else (lead or 0))
	local ease = easeOf(shot)
	local low, high = 0, 1
	for _ = 1, 30 do
		local mid = (low + high) / 2
		local at = a + (b - a) * ease(mid)
		if (b > a and at < goal) or (b < a and at > goal) then
			low = mid
		else
			high = mid
		end
	end
	return (shot.start or 0) + shot.time * (low + high) / 2
end

-- Fills in every shot's `start` and returns the whole length. Call it before working out event times.
function Shots.times(shots: { Shot }): number
	local t = 0
	for _, shot in shots do
		shot.start = t
		t += shot.time
	end
	return t
end

-- The table Cutscene.play takes: one "Camera" track with a hard cut at the start of every shot after the first.
-- rate: samples a second (default 30). Keep every shot's time a multiple of 1 / rate, so a cut is always a sample.
function Shots.build(shots: { Shot }, events: { Event }?, rate: number?)
	local perSecond = rate or 30
	local length = Shots.times(shots)
	local count = math.floor(length * perSecond + 0.5) + 1
	local cf: { number }, fov: { number }, cuts: { [number]: boolean } = {}, {}, {}
	local current = 1
	for i = 0, count - 1 do
		local time = i / perSecond
		while current < #shots and time >= (shots[current + 1].start :: number) - 1e-6 do
			current += 1
			cuts[i + 1] = true -- this sample starts a new shot: the player never blends across it
		end
		local shot = shots[current]
		local e = easeOf(shot)(math.clamp((time - (shot.start :: number)) / shot.time, 0, 1))
		local frame = CFrame.lookAt(shot.from:Lerp(shot.to, e), shot.lookFrom:Lerp(shot.lookTo, e))
		local axis, angle = frame:ToAxisAngle()
		local half = math.sin(angle / 2)
		table.insert(cf, frame.X)
		table.insert(cf, frame.Y)
		table.insert(cf, frame.Z)
		table.insert(cf, axis.X * half)
		table.insert(cf, axis.Y * half)
		table.insert(cf, axis.Z * half)
		table.insert(cf, math.cos(angle / 2))
		local views = shot.fov or { 70, 70 }
		table.insert(fov, views[1] + (views[2] - views[1]) * e)
	end
	local sorted = table.clone(events or {})
	table.sort(sorted, function(a, b)
		return a.time < b.time
	end)
	return {
		rate = perSecond,
		count = count,
		length = length,
		tracks = { Camera = { cf = cf, fov = fov, cuts = cuts } },
		events = sorted,
	}
end

return Shots
