--!strict
-- Plays a cutscene made in Blender: the camera, props and bones that tools/blender-anim (animkit.export_tracks) wrote
-- as a table of samples. No Animation asset and no upload, so nothing to own, publish or wait for.
--   * It runs on the clock, not on frames, so it stays in time with AnimationTracks and sounds started with it.
--   * The camera is taken over (Scriptable) and given back when it ends or is stopped, whatever happens.
--   * Props keep the place and facing they have in the map: only the motion comes from Blender (place = "start").
-- Run it on the client (it uses RenderStepped). The server tells every client to start; it never moves anything.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Cutscene = {}

export type Track = { cf: { number }, fov: { number }?, cuts: { [number]: boolean }? }
export type Event = { time: number, name: string, value: string }
export type Data = { rate: number, count: number, length: number, tracks: { [string]: Track }, events: { Event }? }
export type Options = {
	origin: CFrame?, -- where the Blender origin (the Empty) is in the map. Default: the world origin
	targets: { [string]: PVInstance }?, -- track name -> the part or model it moves
	exact: { [string]: boolean }?, -- true: put the thing exactly on the Blender pose (its front at -Z, same pivot)
	camera: string | boolean?, -- the track that drives the camera. Default "Camera" when there is one; false = none
	cameraOffset: ((time: number) -> CFrame)?, -- added to the camera each frame, in its own space: a shake
	holdCamera: boolean?, -- true: leave the camera on its last frame (you give it back yourself with handle.release)
	speed: number?, -- 1 = as made
	offset: number?, -- start this many seconds in (the server said when it started; a screen that hears it late joins in step)
	loop: boolean?,
	-- Timeline markers from Blender, and their time. skipped = true: stop(true) is firing everything still to come at
	-- once, so set what the event leaves behind (a gate open, a boss in place) but play no sound and no effect.
	onEvent: ((name: string, value: string, time: number, skipped: boolean) -> ())?,
	onDone: ((skipped: boolean) -> ())?,
}
export type Handle = {
	playing: boolean,
	time: (self: Handle) -> number,
	stop: (self: Handle, toEnd: boolean?) -> (), -- toEnd: jump to the last frame and fire the events still to come
	release: (self: Handle) -> (), -- give the camera back (only needed with holdCamera)
}

local counter = 0

-- The pose of one track at `time` seconds (blended between its two nearest samples), and its field of view.
function Cutscene.sample(data: Data, trackName: string, time: number): (CFrame, number?)
	local track = data.tracks[trackName]
	assert(track, `no track "{trackName}" in this cutscene`)
	local at = math.clamp(time * data.rate, 0, data.count - 1)
	local index = math.min(math.floor(at), data.count - 2)
	if data.count < 2 then
		index = 0
	end
	local alpha = at - index
	if track.cuts and track.cuts[index + 2] then
		alpha = 0 -- the next sample starts a new shot: hold this one, never sweep the camera across the map
	end
	local cf = track.cf
	local a = index * 7
	local first = CFrame.new(cf[a + 1], cf[a + 2], cf[a + 3], cf[a + 4], cf[a + 5], cf[a + 6], cf[a + 7])
	local pose = first
	if data.count >= 2 and alpha > 0 then
		local b = a + 7
		pose = first:Lerp(CFrame.new(cf[b + 1], cf[b + 2], cf[b + 3], cf[b + 4], cf[b + 5], cf[b + 6], cf[b + 7]), alpha)
	end
	local fov: number? = nil
	if track.fov then
		local low = track.fov[index + 1]
		local high = track.fov[math.min(index + 2, data.count)]
		fov = low + (high - low) * alpha
	end
	return pose, fov
end

function Cutscene.play(data: Data, options: Options?): Handle
	local opts: Options = options or {}
	local origin = opts.origin or CFrame.identity
	local speed = opts.speed or 1
	local events = data.events or {}

	local cameraTrack: string? = nil
	if opts.camera ~= false then
		local name = if typeof(opts.camera) == "string" then opts.camera else "Camera"
		if data.tracks[name] then
			cameraTrack = name
		end
	end

	-- A prop keeps the place it has in the map: `offset` is what turns the Blender pose into the prop's own pivot.
	local moved: { { target: PVInstance, name: string, offset: CFrame } } = {}
	for name, target in opts.targets or {} do
		assert(data.tracks[name], `no track "{name}" in this cutscene`)
		local offset = CFrame.identity
		if not (opts.exact and opts.exact[name]) then
			local first = Cutscene.sample(data, name, 0)
			offset = (origin * first):ToObjectSpace(target:GetPivot())
		end
		table.insert(moved, { target = target, name = name, offset = offset })
	end

	local camera = Workspace.CurrentCamera
	local saved = nil
	if cameraTrack and camera then
		saved = {
			type = camera.CameraType,
			cframe = camera.CFrame,
			fov = camera.FieldOfView,
			mode = camera.FieldOfViewMode,
		}
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
	end

	local started = os.clock() - math.max(opts.offset or 0, 0) / speed
	local nextEvent = 1
	local connection: RBXScriptConnection? = nil
	local bound: string? = nil
	local handle = { playing = true } :: any

	local function show(time: number)
		for _, item in moved do
			local pose = Cutscene.sample(data, item.name, time)
			item.target:PivotTo(origin * pose * item.offset)
		end
		if cameraTrack and camera then
			local pose, fov = Cutscene.sample(data, cameraTrack, time)
			local world = origin * pose
			if opts.cameraOffset then
				world *= opts.cameraOffset(time)
			end
			camera.CFrame = world
			camera.Focus = world * CFrame.new(0, 0, -20) -- Roblox keeps things near the Focus detailed
			if fov then
				camera.FieldOfView = math.clamp(fov, 1, 120)
			end
		end
	end

	local function fire(upTo: number, skipped: boolean?)
		while nextEvent <= #events and events[nextEvent].time <= upTo do
			local event = events[nextEvent]
			nextEvent += 1
			if opts.onEvent then
				task.spawn(opts.onEvent, event.name, event.value, event.time, skipped == true)
			end
		end
	end

	local function unhook()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		if bound then
			RunService:UnbindFromRenderStep(bound)
			bound = nil
		end
	end

	function handle.release(_self: Handle)
		if saved and camera then
			camera.FieldOfViewMode = saved.mode
			camera.FieldOfView = saved.fov
			camera.CFrame = saved.cframe
			camera.CameraType = saved.type
			saved = nil
		end
	end

	local function finish(skipped: boolean)
		if not handle.playing then
			return
		end
		handle.playing = false
		unhook()
		if not opts.holdCamera then
			handle:release()
		end
		if opts.onDone then
			task.spawn(opts.onDone, skipped)
		end
	end

	function handle.time(_self: Handle): number
		return math.min((os.clock() - started) * speed, data.length)
	end

	function handle.stop(_self: Handle, toEnd: boolean?)
		if not handle.playing then
			return
		end
		if toEnd then
			show(data.length) -- the world ends as if the cutscene had played
			fire(math.huge, true)
		end
		finish(true)
	end

	local function step()
		local time = (os.clock() - started) * speed
		if time >= data.length then
			if opts.loop then
				fire(math.huge)
				started += data.length / speed
				time -= data.length
				nextEvent = 1
			else
				show(data.length)
				fire(math.huge)
				finish(false)
				return
			end
		end
		show(time)
		fire(time)
	end

	show(math.min((os.clock() - started) * speed, data.length))
	if RunService:IsClient() then
		-- After Roblox's own camera step, so nothing moves the camera after us this frame.
		counter += 1
		bound = `Cutscene{counter}`
		RunService:BindToRenderStep(bound :: string, Enum.RenderPriority.Camera.Value + 1, step)
	else
		connection = RunService.Heartbeat:Connect(step)
	end
	return handle :: Handle
end

return Cutscene
