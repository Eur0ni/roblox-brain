# Commit the Blender source in the same commit as the import

**What happened:** Odyssey 9. On 2026-11-29 the corridor's A0 module was re-baked and re-imported. The commit had the
new textures and the game's `assets/Corridor.rbxm`, but not `corridor_kit.blend` / `corridor_pbr.blend`. They stayed
"modified" in the main folder for 3 days, in no commit at all. A crash, a `git checkout -- .` or a lost folder would
have left the in-game corridor with no matching source. A later audit compared every blend on disk with
`git log --all --find-object=<hash>` and found them.

**Fix:** backed up without touching anyone's folder or branch: a temporary index (`GIT_INDEX_FILE`), `git read-tree`
on the branch, `git hash-object -w --no-filters` for each file, `git update-index --cacheinfo`, `git write-tree`,
`git commit-tree`, `git branch preserve/...`, push. The files on disk stay as they are. The 100 MB export was not
copied: its script makes it again from the blend.

**Rule:** an import commit carries its source (.blend, scripts, maps) or names the commit that does. Before any big
audit or merge, check that every modified .blend on disk exists in some commit.
