# Studio MCP in a playtest: the mouse's y starts under the top bar, `_G` is kept, RenderStepped wins

Three small things from Airplanes, 2026-11-16:

- **Mouse coordinates are the HUD's, not the picture's.** `user_mouse_input` x/y are measured like a GuiObject's
  `AbsolutePosition` in a normal ScreenGui: from under Roblox's top bar. A point read off a screen capture needs
  `y - GuiService:GetGuiInset().Y` (58 in Studio). A click that misses a button lands on the game: on a "click to
  throw" screen it threw a plane. Safer: `instance_path` (also with spaces and emoji in the name), or read the
  button's `AbsolutePosition + AbsoluteSize / 2` with `execute_luau` and click exactly that.
- **A 3D target (a key on a model): `camera:WorldToScreenPoint(part.Position)`**, which also starts under the top
  bar. `WorldToViewportPoint` counts the bar: Odyssey 9's keypad test clicked key 4 instead of key 1, 58 pixels low.
- **`_G` survives between `execute_luau` calls** in the same playtest and datamodel. Define a long helper once
  (`_G.overlapCheck = function() ... end`) and call it with one line afterwards, instead of sending 80 lines each time.
- **You can't hold a GuiObject visible against the game from outside.** A `BindToRenderStep` at `Last + 1` loses to a
  script that sets the property in `RunService.RenderStepped` (those run after every bound step). For a picture of a
  short-lived thing, make the moment longer in the game instead: slow the flight (`flightSlow`) so two triggers come
  3 seconds apart, throw from the server, and capture straight after.
- A list in a ScrollingFrame: set `CanvasPosition` from the Client first, then click the button by `instance_path`.
