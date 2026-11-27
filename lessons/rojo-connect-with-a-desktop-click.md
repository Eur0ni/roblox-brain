# The person is away and Rojo isn't connected: press Connect with a desktop click

**What happened:** Airplanes, 2026-11-16. Jakub was out and said to carry on. Studio had to be opened, `rojo serve`
started and the Rojo plugin's Connect pressed. The Studio MCP can't press plugin buttons (its mouse only works in a
playtest, its capture shows only the 3D view), which is why `rojo-not-connected-mirror` copies the edits in by hand.
A desktop click does it properly.

**How:** `tools/desk-click/screen.ps1` (PowerShell, nothing to install):
1. Open the place: `Start-Process "<place>.rbxl"`. Start Rojo in its own window:
   `Start-Process rojo.exe -ArgumentList serve -WorkingDirectory <project> -WindowStyle Minimized`.
2. Show the plugin's panel from the MCP (Edit): `game:GetService("PluginGuiService")["Rojo 7.7.1"].Enabled = true`.
3. `screen.ps1 front "<place name>"` brings Studio to the front (Windows only allows that right after a key press,
   so the script taps Alt first), `screen.ps1 shot out.png 0.6` takes a picture of the screen. Read it, find the red
   Connect button, multiply its place by 1/0.6, `screen.ps1 click x y`. Rojo then shows its list of changed scripts:
   shoot again and click Accept.
4. Check in Studio that a changed script's `Source` has the new text (`rojo-check-source-before-playtest`).

**Mind:** this takes the person's screen and steals the front window from whatever is open (a game too). Only when
they said to go on without them, and say afterwards what was opened. In a PowerShell script a parameter `$B` and a
local `$b` are the same variable (names ignore case): that bug cost a run.

**After a crash (Tidewright, 2026-11-27):** reopening the place shows "Auto Recovery File Found" first: click Ignore
(the code is in Git, the map in the saved place; never Review, which opens a second copy). Rojo's panel may remember
another project's port and pop up "Project X is serving... Connect?": Dismiss that, click the port box, Ctrl+A, type
the game's port, then Connect and Accept. With several Studios open, check the window title before clicking.
