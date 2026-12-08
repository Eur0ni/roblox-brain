# Check a saved place against the commit, script by script

**What happened (Tidewright Q28, 8 Dec 2026):** the brief said "verify the saved dev place matches the latest commit".
The place had been built with `rojo build`, then builder scripts, imports and a few scripts synced by hand during
testing (a test probe, a patched module). "I think it's the same" is not a check.

**Fix:**
1. Rebuild instead of patching when you can: `rojo build default.project.json -o Builds/<game>-dev-<batch>.rbxl`, open
   it, run the builders (`BuildWorld`, the dev switches, the close-up builders) and the imports, then save. Everything
   in it then comes from files in git plus named import packs.
2. Remove test-only scripts (probes) before the save; Ctrl+S through the guarded desk script (no call, laptop idle,
   Studio in front), and check the file's time changed.
3. `node tools/place-check/code_manifest.js <repo> <served folder>` writes each script's DataModel path, length and
   byte sum (line endings removed); `tools/place-check/compare.luau` in Studio's `run_code` reads it over local HTTP
   and prints `checked N: differ, missing, extra`. Tidewright: 137 scripts, 0 / 0 / 0 against commit 8700a57.
4. Keep a read-only copy named after the commit: `Builds/Recovery/<game>-dev-<batch>-at-<sha>.rbxl`.

**Trap:** build paths from `Name` parts, never from `GetFullName()` split on dots: `Rules.spec` has a dot in its name,
and the first try reported ten "extra" spec scripts that were fine.

Related: [[desk-clicks-need-a-free-screen]], [[close-only-your-own-studio]].
