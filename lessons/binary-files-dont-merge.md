# Git can't merge model files

**What happened:** `Props.rbxm` got merge conflicts twice when both people changed props.

**Fix:** back up our new props in Studio, `git merge origin/main`, take theirs
(`git checkout --theirs assets/Props.rbxm`), let Rojo load it, add our props back from the
backup, save Props, check the file, commit the merge.

**Rule:** only one person changes a binary file (`.rbxm`, `.rbxl`) at a time. Write that into
the game's "who works on what".
