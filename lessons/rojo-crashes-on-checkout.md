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

**Catching up with `main` while Rojo runs** (from Airplanes): a fast-forward merge also
rewrites the changed files, so it has the same risk. Make Git skip them:
1. `git checkout -b my-branch` (from where you are: nothing is rewritten).
2. `git diff HEAD origin/main -- src` shows what `main` changed in watched files. Make those
   same changes with Edit/Write, so each file matches `main` exactly.
3. `git add` those files, check with `git diff --cached --quiet origin/main -- <files>`.
4. `git merge --ff-only origin/main`: Git keeps every file whose staged copy already matches,
   and only writes the others (docs and anything Rojo doesn't watch).
