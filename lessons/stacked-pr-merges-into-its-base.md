# A pull request stacked on another branch merges into that branch, not main

**What happened:** Snow Day Shovelers, 2026-11-25. PR #5 (core loop) had the base `gameplay/snow-grid`, because it was
built on PR #4, a draft. The person merged #3 and #5 and said "#3, #4, #5 are merged". #5 had gone into the snow-grid
branch, and #4 (a draft, which GitHub won't merge) was still open, so `main` had neither. A merge of `main` into #4
also hit a conflict in `docs/DESIGN.md`.

**Fix:** check `gh pr list --state all` before building on "it's merged". When an earlier PR is still open, make the
new branch from its branch, merge `main` into that branch yourself (your own branch, so it's normal work), push, and
check that `gh pr view <n> --json mergeable` says `MERGEABLE`. Then the person only has to press merge. Give the next PR
the base `main`: until the earlier one is merged it shows both, but merging it can never land somewhere unexpected.

**It happened again the same day:** the next task began "Pull main (#4 and #8 merged)" and neither was: #4 was still
a draft. The new branch was built on #8 instead, and the report said so first. When a person says "merged", check
before pulling, and put "not in main yet: click Ready for review on #4, then merge" at the top of the report.
It happened a third time ("#4, #8, #9 merged"): the stack grew to 4 PRs. And a fourth ("#12, #13 merged"): both still
open, so #14 went on #13. After the second time, offer in one line to
merge them yourself if the person says so ("say: merge #4, #8, #9"), instead of only explaining the buttons again.

**Rule:** stacked PRs get the base `main` and a first line saying which PR they include. Never say something is "in
main" without checking. A draft PR has to be marked "Ready for review" before anyone can merge it: say so in the
report.
