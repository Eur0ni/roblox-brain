# Dry-run a whole stack of branches without checking anything out

**What happened:** Odyssey 9, 2026-12-02. Eight branches (stacked and side by side) had to go into `main` for a test
build. Several sessions were working in their own worktrees, and `git checkout` in a shared folder crashes Rojo. Each
branch merged clean into main on its own. Merged in order, two conflicts appeared: a roadmap paragraph, and 7 texture
PNGs that two branches had committed in different versions under the same path.

**Fix:**
- `git merge-tree --write-tree A B` merges in git's memory. Exit code 1 plus `--name-only` lists the conflicts.
- `git commit-tree <tree> -p A -p B` makes the merge commit for the next step. Chained branch by branch, this gives a
  temporary `integration/...` branch with no checkout.
- A conflicted text file is resolved into a temporary index (`GIT_INDEX_FILE`, `read-tree`, `update-index --cacheinfo`,
  `write-tree`).
- Binary conflicts take one side with `-X ours` / `-X theirs`, after checking by hash which version each branch has.
  Here the "old" PNGs were byte-identical to the other branch's `_v1` copies, and the other branch's bake never loaded
  them.
- Then list the files whose merged version matches no single branch: those need a reading, the rest came from one
  branch.

**Rule:** test the merge order before asking for merges. Report both "alone into main" and "in the full stack". Run the
test suite on the integration branch, the closest thing to the final main.
