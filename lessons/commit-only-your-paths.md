# Commit only your own files

**What happened:** Airplanes (2026-11-14). Several Claude sessions worked in the same folder on the same branch.
`git add .gitignore && git commit` also committed two file renames another session had staged (`git mv`, half-done
stand work). Pushed, the branch had code that needed files under their old names. It was fixed with a follow-up commit
built from a temporary index (`GIT_INDEX_FILE`, `commit-tree`, `update-ref`), so the other session's staged work stayed.

**Fix:** `git commit` takes everything in the index, not only what you just added.

**Rule:** before committing, `git status --short` and look at the first column (staged). Commit only your files:
`git commit -m "..." -- <path> <path>` (new files: `git add <path>` first). Never `git add -A` or `git commit -a` in a
shared folder. Something staged or changed that isn't yours: leave it alone, and mention it once.

**Untracking a file (Odyssey 9, 2026-12-01):** `git rm --cached x.blend1` then `git commit -- <folder holding x>` put the
file straight back: a commit with paths takes those paths from the working folder. Commit the removal on its own:
check `git diff --cached` shows only that deletion, then `git commit -m "..."` without paths, and add the pattern to
`.gitignore` first.
