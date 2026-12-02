# A module-level run token doesn't stop old timers: copy it into each timer

**What happened:** Odyssey 9's story parts guarded delayed work with `alive() = ctx.token() == myToken`, where
`myToken` is set in `start()`. When a part was started again while an old `task.delay` was pending, `start()` set
`myToken` to the new token, so the old timer passed the check and acted on the new run. Seen in Studio: an old lift-off
timer jumped a freshly restarted launch straight to the next part. The parts that used a small `after()` helper were
immune.

**Fix:**
```lua
local function after(seconds: number, fn: () -> ())
	local my = myToken -- the token of the run that asked
	task.delay(seconds, function()
		if ctx and ctx.token() == my then fn() end
	end)
end
```
Long loops (a watcher, a countdown, a seek round) take `local my = myToken` at their start and check that.

**Rule:** a "still the same run?" check must compare against the token the timer or loop took when it started, never
against a variable that the next run overwrites. Restarting a part (dev jumps, PLAY AGAIN, tests) is how it shows.

**The client side of the same bug (2026-12-02):** the END OF CHAPTER 1 card (black screen, camera held, a red light, a
key binding for PLAY AGAIN) only cleaned up when its own button was pressed. After any other exit (a dev jump, a test,
another player's PLAY AGAIN on a shared server) it stayed for good, and its `BindAction` on ButtonA sank the controller's
jump. Fix: give every long client sequence a token and **one** cleanup function (`stopX()`) that undoes everything it
changed; its own button calls it, and so does the part-change handler; a new start calls it first. Check "still mine?"
after each wait inside the sequence, or a later step puts the screen back up.
