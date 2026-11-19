# A crash while Git saves can zero its files: "not a git repository"

**What happened:** Airplanes, 2026-11-13. The laptop restarted at 02:42 while Git was committing. Next morning
`git status` said "fatal: not a git repository", though `.git` was there. `.git/HEAD` was 44 bytes of zeros, and so
were the new branch's ref, its remote ref and both their logs. The objects were all fine.

**Fix:**
1. Find the files: every small file in `.git` changed near the crash time that holds only zero bytes.
2. `tail .git/logs/HEAD`: its last line names the branch and the commit (the last column is the message).
3. Write `ref: refs/heads/<branch>` into `HEAD` and the commit hash into the zeroed branch ref. Delete the zeroed
   remote ref and its log (the next `git fetch` brings them back). Write one line back into the zeroed branch log.
4. `git fsck --no-dangling` should print nothing; then `git status` and `git fetch`.

**Also `.git/config`** (Airplanes-Updates, 2026-11-19, a crash at 02:21 right after a merge): 1,078 bytes of zeros.
Every Git command then says "fatal: bad config line 1 in file .git/config". Rename the zeroed file (keep it), write a new
one: `[core]` as in another clone on the same PC, the remotes' URLs from `.git/FETCH_HEAD` and `logs/HEAD`
("clone: from ..."), the remote names from `refs/remotes/*`, and a `[branch]` block (remote + merge) for each branch in
`refs/heads`. Then `git fsck --no-dangling --connectivity-only` and `git fetch --all`.

**Rule:** don't re-clone or reset when Git says "not a git repository" after a crash: look for zeroed files in `.git`
first. The working tree is untouched. Push early on a PC that crashes, so the last commit is on GitHub too.
