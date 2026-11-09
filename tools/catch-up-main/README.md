# catch-up-main: merge `main` into your branch without crashing Rojo

`git merge` and `git checkout` swap files in ways that crash a running `rojo serve`, and then
Studio quietly keeps the old code (`lessons/rojo-crashes-on-checkout.md`). This script brings
your branch up to date with `origin/main` while Rojo keeps running:

1. It merges in a separate scratch folder (a git worktree in your temp folder), so nothing in
   the game folder changes yet.
2. It copies each changed file into the game folder by rewriting the same file (no renames), and
   deletes removed files one at a time. Rojo sees ordinary edits.
3. It lets Git fast-forward your branch. Git skips every file that already matches, so it only
   writes files Rojo doesn't watch.

Plain PowerShell (Windows PowerShell 5.1 is fine), nothing to install.

## Use
From the game folder, on your branch, with everything committed:
```powershell
powershell -ExecutionPolicy Bypass -File ..\roblox-brain\tools\catch-up-main\catch-up-main.ps1
```
- **Conflicts:** it stops and prints the scratch folder. Fix the files there, then
  `git -C <scratch> add -A` and `git -C <scratch> commit --no-edit`, and run the script again
  with `-Scratch <scratch>`.
- `-Target <ref>` merges something other than `origin/main`.
- Afterwards, check one changed script's `Source` in Studio, then `git push`.

Tested (Airplanes, 2026-11-09): 24 files written, 1 deleted, a conflict fixed in the scratch
folder and finished with `-Scratch`, and twice on the live game with `rojo serve` running, with no
crash.
