# "Save to File" remembers the wrong folder

**What happened:** a model was saved twice into an old project's `assets` folder, because
Studio's Save to File window opens where it was last used. The game kept loading the old,
broken model, and it looked like the fix didn't work. In Airplanes it happened every time: on
Jakub's PC, Save to File always lands in `C:\Users\jakub\Documents\MyRobloxGame\assets` (he
said every model is saved there).

It also happens inside the right `assets` folder: in Airplanes (2026-11-11) the new trees went
into `assets/Portals/` instead of `assets/Props/`, because the last model saved was a portal.
Nothing broke, so it was silent: the map builder didn't find the trees and built the old
placeholders again, and the person said "I don't see them in the game".

**Fix:** move or copy the file into the right `assets/<Folder>/` yourself (or save again there).

**Rule:** when asking the user to Save to File, give the full folder path to paste into the
address bar (down to the subfolder, e.g. `...\Airplanes\assets\Props`). When they say "done",
check right away that the file is where the code looks for it (search for it by name and time)
and move it there yourself, before rebuilding or playtesting. If a fix "didn't work" or a new
model "doesn't show", first check the file's place and time in `assets/`.
