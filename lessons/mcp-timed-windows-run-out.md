# MCP playtests: a timed window runs out between tool calls

**What happened:** Odyssey 9, 2026-11-27. Testing "a Kie grabs the Commander, you have 20 s to flash it". Each MCP
call (execute_luau, keyboard input, reading state) takes a few seconds, and a few calls to look, aim and press took
over 20 s: the window closed, the run reset, and the test looked like "the flash did nothing". Meanwhile the hunting
enemy kept grabbing the test player during waits, which reset the run again and again.

**Fix:**
- Do the wait-and-act in **one** execute_luau: loop until the state you need (`grabbed` and `holding`), then aim the
  player in the same call, and send the key in the very next call.
- A dev command that fakes a state (`grabCommander` set his state with no Kie holding him) can't test what reacts
  to the real thing (the flash looks for a Kie). Check what a dev command really sets before trusting a result.
- Rules with a timer are what the `.spec` tests are for (inject the time). The live playtest is for feel; when the
  enemy keeps resetting the run, stop chasing it and hand that one moment to the person to play by hand.
- The brain's DevTools hook is `Invoke(command, player, ...)`: pass `nil` as the player
  (`DevTools:Invoke("openDoor", nil, "bunks")`), or the first argument is silently taken as the player.
