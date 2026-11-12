# Tutorials: places in 3D, buttons on the screen

**What happened (Airplanes, 2026-11-12):** the first guide to the throw spot was a dotted path plus a big gold arrow on
the screen pointing the way. Jakub: "one arrow isn't a tutorial", and he couldn't tell if the screen arrow meant
something in the world or in the UI.

**Fix (what Roblox's own tutorial course and popular games do):**
- **A place in the world is shown in 3D:** neon chevrons flowing along the ground from the player to the place (or a Beam
  with an arrow texture between an attachment on the character and one at the place), a 3D arrow floating beside the
  player and turned towards the place (it says "turn round" without any screen arrow), and at the place a bobbing, spinning
  3D arrow over a glowing pad with its name. The words go in one task bar at the top ("📍 Walk to the sand").
- **A button is shown on the screen:** an arrow next to the button pointing at it, plus a speech bubble.
- One tip at a time, each at the moment it matters, each saved once done. Hide everything while a menu is open.
- Neon makes colours lighter: a pale gold looked white on sunny ground. A deep orange-gold (255, 150, 0) reads well.

**Traps:** a line starting with `;(x :: T).Prop = v` as the *first* statement of a function is a parse error ("Expected
identifier... got ';'"), and a client module that fails to load stops the whole client script after it. Assign through a
local instead. Some reveal windows keep a "Backdrop" child Visible inside a hidden window: check every ancestor.

Code: `Airplanes/src/client/Tutorial.luau`.
