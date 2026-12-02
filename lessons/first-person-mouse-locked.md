# First person locks the mouse: give computer players a key that frees it

**What happened:** Grass game, 2026-11-22. The camera is `LockFirstPerson`, so the mouse sits locked in the middle
of the screen. Jakub, on a computer, could not click a single button on the debug panel (or switch the camera to
third person, which would have freed it: that switch is a button too).

**Fix:** Left Alt, pressed on its own, toggles a hidden `TextButton` with `Modal = true` (1x1, see-through, in its own
ScreenGui). While a visible GuiButton has Modal on, Roblox does not lock the mouse; hide it and the mouse locks
again. Alt with another key (Alt+Tab, Alt+F4) or a click does not toggle. A panel button says "Alt: free the mouse".
Not Right Alt: on Czech and other keyboards it is AltGr.

**Trap:** while Modal frees the mouse, `UserInputService.MouseBehavior` still reads `LockCenter` (the camera script
keeps setting it). Code that aims with the pointer when the mouse is free must check your own "mouse free" flag too,
or it keeps aiming at the middle of the screen.

**Test with the MCP:** press the key with `user_keyboard_input`, then `user_mouse_input` moveTo a button by
`instance_path` and click. Locked, the pointer snaps back to the middle and the click does not land; free, it does.
The tool's x/y skip the top bar: `GetMouseLocation()` reads 58 pixels lower.

**Menus (the same day, the upgrade shop):** give the menu's close button `Modal = true`. While the menu is open the
mouse is free; when it closes the mouse locks again, with no key. Put that button over the window with a higher
ZIndex, or it hides behind it. FredokaOne has no "✕": the button looked empty; write "X".

**Missed one (Odyssey 9, 2026-12-02):** every window freed the mouse, but the END OF CHAPTER 1 card's PLAY AGAIN
button didn't: on a computer it couldn't be clicked (only Enter, with no hint, or a controller worked). Tests can't see
this; a real click can: `user_mouse_input` moveTo the button by `instance_path` and click. With the mouse locked the
pointer stays in the middle and nothing happens. After a fix, sweep the client: every `TextButton`/`ImageButton` that
can show in first person needs `Modal` or the game's own cursor-free request while it shows (touch-only buttons don't).

**Rule:** every first-person game needs a way for mouse players to reach its buttons (a key, or Modal on while a menu
is open). Related: `mcp-click-by-path`.
