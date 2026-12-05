# Two monitors: a screenshot's x is not a click's x

**What happened:** Odyssey 9, 2026-12-06. Rojo had to be reconnected with a desktop click. The PC has two monitors and
the PRIMARY one (where Studio was) is on the RIGHT: Windows puts the left monitor at x -1920..-1 and the primary at
0..1919. The desk helper's screenshot covers the whole virtual screen from its left edge, so the Connect button showed
at picture x 3748, but a click at 3748 was clamped to the right edge (1919) and landed on a browser. Three clicks were
wasted, and the browser jumping to the front looked like someone using the PC.

**Fix:**
- Read the layout first: `[System.Windows.Forms.Screen]::AllScreens` (each monitor's Bounds) and
  `SystemInformation.VirtualScreen`. Screen x = picture x + VirtualScreen.Left (here picture x - 1920).
- Before a click, check the window under the point: `WindowFromPoint` + `GetAncestor(…, 2)` and its title. Click only
  if it's the window you mean.
- After a click, if a different window came to the front, check the cursor position before blaming a person.
- A crop rectangle that runs past the picture's edge makes GDI+ say "Out of memory": clamp the rectangle.
