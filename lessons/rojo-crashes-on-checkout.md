# rojo serve crashes when watched files vanish

**What happened:** `git checkout` to another branch, and `sed -i` on files in `src/` (it writes
a temp file and renames it), crashed Rojo with "change_processor.rs ... NotFound". Studio then
silently kept the old code, so playtests tested stale scripts. Once it died for no clear reason.

**Fix:** restart `rojo serve` (best in a loop: `while true; do rojo serve; sleep 1; done`) and
have the user click Connect in the Rojo plugin again.

**Rule:** edit files with Edit/Write, never `sed -i` in `src/`. Don't `git checkout` an existing
branch while Rojo runs; for a quick commit on `main`, use a separate `git worktree`.
`git checkout -b new-branch` is fine. Before a playtest, check that a new line really is in the
Studio script's Source.

**Catching up with `main` while Rojo runs** (from Airplanes): a merge or fast-forward also
rewrites the changed files, so it has the same risk. Use `tools/catch-up-main` (2026-11-09): it
merges in a scratch worktree, rewrites each changed file in place (truncate and write, never a
rename), deletes removed files one at a time, stages them, and fast-forwards. Git keeps every
file whose staged copy already matches and only writes the others (docs and anything Rojo
doesn't watch). It took 33 files in one step, where retyping each file with Edit/Write (the old
way) would take dozens of steps. Conflicts are fixed in the scratch folder, never in the game folder.

When you write files in place yourself (Python, PowerShell), open the existing file and truncate
it: Python `open(path, "wb")`, PowerShell `[IO.File]::WriteAllBytes`. `open(path, "r+b")` plus
`write` without `truncate()` leaves the old file's tail behind when the new text is shorter.

**`gh pr merge --delete-branch` is a checkout too** (Airplanes, 2026-11-15): run from the PR's own branch, it deletes
the local branch, so it switches the folder to `main` and pulls. With `rojo serve` running, that swapped 88 files under
Rojo, which then failed on a folder that was new on `main` (`src/first`) and had to be restarted. While Rojo runs, merge
with `gh pr merge <number> --merge` (no `--delete-branch`: nothing local changes), delete the branch on GitHub with
`git push origin --delete <branch>`, and switch folders only after stopping Rojo.
