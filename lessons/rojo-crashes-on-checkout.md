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
