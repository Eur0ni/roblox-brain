# Bringing work from a copied repo back into the real one

**What happened:** Airplanes, 2026-11-21/22. World 5 was built in a separate folder and private repo
(AIRPLANES_UPDATE_TWO) whose first commit was an untouched copy of Airplanes-Updates at `0df968a`, so nothing could touch
the real repo while Jakub was away. Then: "put everything into the updates repo since we will release it together and
we can abandon this repo and folder". The two repos share no history, so a merge or cherry-pick doesn't work directly.

**Fix:**
1. Check the copy's first commit has exactly the original's files: `git rev-parse <copy-first>^{tree}` in the copy and
   `git rev-parse <original>^{tree}` in the real repo must print the same hash.
2. Stop any `rojo serve` running in the real folder (a checkout crashes it), then branch there from that commit's
   descendant (`git checkout -b world-5 main`, here `main` hadn't moved).
3. `git diff --binary <copy-first> <copy-branch> > x.patch` in the copy (binary keeps the `.rbxm`, `.glb` and pictures),
   then `git apply --check x.patch` and `git apply x.patch` in the real repo. If the real repo moved on, use
   `git apply --3way`.
4. Commit it as one commit that names the old repo and its commit range, push, open a PR. Point Studio's Rojo at the
   real folder (same port, so the plugin's saved address still works) and fix docs that name the old folder.

**Rule:** a side copy for safe work starts as an exact copy in its own first commit, so it can come back with one diff.
