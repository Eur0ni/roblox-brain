# "Save to File" remembers the wrong folder

**What happened:** a model was saved twice into an old project's `assets` folder, because
Studio's Save to File window opens where it was last used. The game kept loading the old,
broken model, and it looked like the fix didn't work.

**Fix:** copy the file into the game's `assets/` folder (or save again there).

**Rule:** when asking the user to Save to File, give the full folder path to paste into the
address bar. If a fix "didn't work", first check the file's time in `assets/`.
