# A crash in the middle of a git command blanks files: how to repair it

**What happened:** Airplanes, 2026-11-16. The laptop crashed during `git checkout main` + `git pull`. After the
restart git said "index file corrupt" and "your current branch appears to be broken". Every file written in the
seconds before the crash had the right size but was all zero bytes: `.git/index`, `.git/refs/heads/main`,
`.git/ORIG_HEAD`, the last lines of `.git/logs/HEAD`, and 167 working files of the branch being checked out.
Nothing was lost, because everything had been pushed.

**Repair (in this order):**
1. Copy the damaged files somewhere first.
2. `git rev-parse origin/main` still works: write that id (and a newline) into `.git/refs/heads/main`.
3. Strip the NUL bytes from `.git/logs/HEAD` and `.git/logs/refs/heads/main` (`tr -d '\0'`).
4. Delete `.git/index` and `.git/ORIG_HEAD`, then `git read-tree HEAD` (rebuilds the index, touches no file).
5. `git status` now lists the damaged working files as modified. Check they really are all zeros (not somebody's
   work), then `git checkout HEAD --pathspec-from-file=list.txt` for exactly those.
6. `git fsck --full` must come back clean. Then look for blank files outside git among files written that day.

**Rules it gave:** push before any branch switch on a machine that crashes; after any crash run `git status` before
anything else; scan for blank files in ONE PowerShell process (a bash loop over thousands of files ran the laptop out
of processes: "fork: Resource temporarily unavailable"). See also `after-a-crash-read-the-session-log`.
