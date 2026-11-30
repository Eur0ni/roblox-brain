# A physical close-up in first person (a keypad you press): the traps

**What happened:** Odyssey 9, 2026-11-30. The Med Bay door got a real Blender keypad you press in first person: E,
the camera glides to it (`FirstPerson.focus`), you press the 3D keys with the mouse, a finger, the keyboard or a
gamepad, and the camera glides back. It worked on the first build, but the playtest found six problems:

1. **Escape can't be taken.** Roblox keeps Escape for its own menu; binding it with ContextActionService does
   nothing. Fix: close the close-up when `GuiService.MenuOpened` fires, so closing the menu puts you back in first
   person. Leave with E (the interact key, bound while the close-up is open), gamepad B and an on-screen BACK.
2. **Backspace left the close-up.** The close-up's own exit was bound to Backspace at the default priority, so
   deleting a digit closed everything. Fix: while the keypad is open, bind Backspace at
   `Enum.ContextActionPriority.High` to "delete a digit" and sink it.
3. **The HUD covered the object.** The objective banner sat right over the keypad's lamps. Fix: hide the HUD panels
   (objective, companion card, hints) while the close-up is open and give them back in the cleanup.
4. **Subtitles covered the bottom keys.** Framing the object higher worked on a PC but left phone keys at 38 points.
   Final answer: the object sits in the middle (phones: as big as it takes for 44-48 point key rows, at most 92% of
   the height) and subtitles move into the strip beside it while the close-up is open (`Subtitles.dock(width)`); on
   narrow strips they use a plain plate ([hud-kit-frames-have-limits](hud-kit-frames-have-limits.md)).
5. **MCP clicks hit the wrong key.** `WorldToViewportPoint` counts the top bar; `user_mouse_input` doesn't. Use
   `camera:WorldToScreenPoint(key.Position)` for 3D targets ([mcp-mouse-y-and-kept-globals](mcp-mouse-y-and-kept-globals.md)).
6. **The first click after closing Roblox's menu did nothing.** That happened while the close-up stayed open under
   the menu: Roblox takes the mouse back and the first click only frees it again. With the close-up closing on
   `MenuOpened` (point 1) it always restarts clean: reopen, first click on BACK or a key lands, one activation.
   Test this with Studio as the front window: with Studio behind another window the MCP's Escape does not open the
   menu at all.
7. **Two keypads of one door on different walls:** "the nearest keypad" picked the far side's. Pick the one whose face
   looks toward the player, then the nearest.

**What worked, keep it:**
- Touch targets are invisible parts the size of each key's whole grid cell (`CanQuery = true`, everything else in the
  model `CanQuery = false`); clicks and taps ray-test them with `camera:ScreenPointToRay(input.Position)` (both skip
  the top bar). The visible keys keep their size.
- The key's own mesh moves in and out (a short tween), with a click, an amber blink, and lamps for the states (amber
  typing, red DENIED, green OPEN). Wrong codes clear after a beat; nothing is sent again until the server answers.
- The server code didn't change: the same remote, distance check, rate limit and unlock. The client only swaps
  how you type.
- A Studio-only Workspace attribute hook (`DevKeypad` = "open:medbay", "press:5", "pad:1,0", "padA", "leave") drives
  the gamepad path and every key from the MCP without a controller; it writes the state back to another attribute.
- Test list that caught all of this: open, wrong and right code, every input, cancel with each leave key, reopen,
  die mid-code, the object's other side, phone preview with a subtitle on screen.

**Rule:** for any 3D close-up minigame: leave on E, B, BACK and `MenuOpened`; bind keys the close-up uses at High
priority; hide the HUD; frame the object above the subtitle band on every device; make touch cells the whole grid
cell. Reference code: Odyssey9 `src/client/Deck/PhysicalKeypad.luau`, `tools/HeroKeypad.luau`,
`src/shared/KeypadLayout.luau`. Related: [first-person-mouse-locked](first-person-mouse-locked.md),
[mcp-resets-camera-type](mcp-resets-camera-type.md).
